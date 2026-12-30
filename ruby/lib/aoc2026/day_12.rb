# frozen_string_literal: true

require_relative "min_heap"

module Aoc2026
  # Day 12: Unfathomable Workshop.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # Input describes named "rooms" (e.g. Room "T", Room "t", Room "9", Room "2").
  # Each room has:
  # - a "recursive" grid whose characters name subrooms that expand recursively,
  # - a "plain" grid showing open '.' cells and '#' walls with edge openings.
  #
  # We want the shortest path from the west entrance of room "T" to its east
  # entrance after recursively expanding N times (N = 8 for the full puzzle).
  #
  # Instead of materializing the huge expanded map, we compute shortest-path
  # distances between the four edge ports (N, S, W, E) of each room at each
  # recursion level, memoizing results by [room_name, level]. Level 0 uses BFS on
  # the plain grid; higher levels build a small port-to-port graph from the
  # already-computed distances of the subrooms and run Dijkstra between boundary
  # openings.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - A `Struct` for Room keeps room fields readable (`room.recursive`).
  # - Memoization (`@memo[key] ||= ...`) avoids exponential recomputation in
  #   recursive graph problems.
  # - Dijkstra with a binary min-heap finds shortest paths in weighted graphs.
  module Day12
    DIRECTIONS = %w[N S W E].freeze
    DIRS4 = [[-1, 0], [1, 0], [0, -1], [0, 1]].freeze
    INF = 10**15

    Room = Struct.new(:name, :recursive, :plain)

    module_function

    def parse_rooms(text)
      lines = text.lines.map(&:chomp).reject { |l| l.strip.empty? }
      room_size = 0
      lines.each do |line|
        unless line.start_with?('Room "')
          room_size = line.length
          break
        end
      end
      room_size = 19 if room_size.zero?

      rooms = {}
      i = 0
      while i < lines.length
        line = lines[i]
        if line.start_with?('Room "')
          name = line[6]
          i += 1
          rec = lines.slice(i, room_size)
          i += room_size
          plain = lines.slice(i, room_size)
          i += room_size
          rooms[name] = Room.new(name, rec, plain)
        else
          i += 1
        end
      end
      rooms
    end

    # Return [row, col] of the '.' opening on the given edge, or nil.
    def opening(plain, direction)
      size = plain.length
      case direction
      when "N"
        (0...size).each { |c| return [0, c] if plain[0][c] == "." }
      when "S"
        (0...size).each { |c| return [size - 1, c] if plain[size - 1][c] == "." }
      when "W"
        (0...size).each { |r| return [r, 0] if plain[r][0] == "." }
      when "E"
        (0...size).each { |r| return [r, size - 1] if plain[r][size - 1] == "." }
      end
      nil
    end

    # BFS distances between edge openings on a plain room grid.
    def mundane_distances(plain)
      size = plain.length
      openings = DIRECTIONS.to_h { |d| [d, opening(plain, d)] }
      result = {}
      DIRECTIONS.each do |from_dir|
        start = openings[from_dir]
        dist = Array.new(size * size, -1)
        if start
          q = [start]
          dist[((start[0] * size) + start[1])] = 0
          head = 0
          while head < q.length
            r, c = q[head]
            head += 1
            cur_idx = (r * size) + c
            nd = dist[cur_idx] + 1
            DIRS4.each do |(dr, dc)|
              nr = r + dr
              nc = c + dc
              next unless nr.between?(0, size - 1) && nc.between?(0, size - 1)
              next unless plain[nr][nc] == "."

              nidx = (nr * size) + nc
              next unless dist[nidx].negative?

              dist[nidx] = nd
              q << [nr, nc]
            end
          end
        end
        DIRECTIONS.each do |to_dir|
          goal = openings[to_dir]
          val = nil
          if start && goal
            d = dist[((goal[0] * size) + goal[1])]
            val = d if d >= 0
          end
          result[[from_dir, to_dir]] = val
        end
      end
      result
    end

    def dijkstra(source, adj)
      dist = { source => 0 }
      heap = MinHeap.new
      heap.push([0, source])
      until heap.empty?
        cost, node = heap.pop
        next unless cost == dist[node]

        (adj[node] || []).each do |(nxt, w)|
          nd = cost + w
          if nd < (dist[nxt] || INF)
            dist[nxt] = nd
            heap.push([nd, nxt])
          end
        end
      end
      dist
    end

    def self.room_port_distances(rooms, name, level, memo = {})
      key = [name, level]
      return memo[key] if memo.key?(key)

      rec = rooms[name].recursive
      size = rec.length

      # Subroom distance tables for each cell of the recursive grid.
      sub_dists = {}
      (0...size).each do |r|
        (0...size).each do |c|
          sub_name = rec[r][c]
          d = level.zero? ? mundane_distances(rooms[sub_name].plain) : room_port_distances(rooms, sub_name, level - 1, memo)
          sub_dists[[r, c]] = d
        end
      end

      # Graph nodes are [r, c, port_direction].
      adj = Hash.new { |h, k| h[k] = [] }
      add_edge = lambda do |u, v, w|
        adj[u] << [v, w]
        adj[v] << [u, w]
      end

      # Intra-cell edges: connect ports of the same subroom.
      (0...size).each do |r|
        (0...size).each do |c|
          d = sub_dists[[r, c]]
          present = DIRECTIONS.select { |dir| !d[[dir, dir]].nil? }
          present.each_with_index do |a, i|
            present.drop(i + 1).each do |b|
              w = d[[a, b]]
              add_edge.call([r, c, a], [r, c, b], w) unless w.nil?
            end
          end
        end
      end

      # Inter-cell edges: neighboring cells share open borders at cost 1.
      (0...size).each do |r|
        (0...(size - 1)).each { |c| add_edge.call([r, c, "E"], [r, c + 1, "W"], 1) }
      end
      (0...(size - 1)).each do |r|
        (0...size).each { |c| add_edge.call([r, c, "S"], [r + 1, c, "N"], 1) }
      end

      # Boundary openings of this room (middle opening on each side).
      mid = (size - 1) / 2
      candidates = {
        "N" => [0, mid, "N"],
        "S" => [size - 1, mid, "S"],
        "W" => [mid, 0, "W"],
        "E" => [mid, size - 1, "E"]
      }
      bnodes = candidates.select do |side, node|
        r, c, = node
        !sub_dists[[r, c]][[side, side]].nil?
      end.map { |side, node| [side, node] }

      result = {}
      DIRECTIONS.each do |a|
        DIRECTIONS.each do |b|
          result[[a, b]] = a == b ? 0 : nil
        end
      end

      bnodes.each do |(source_side, source_node)|
        dist_map = dijkstra(source_node, adj)
        bnodes.each do |(target_side, target_node)|
          val = dist_map[target_node]
          next if val.nil?

          existing = result[[source_side, target_side]]
          result[[source_side, target_side]] = val if existing.nil? || val < existing
        end
      end

      memo[key] = result
      result
    end

    def self.part1(text, expansions: 8)
      rooms = parse_rooms(text)
      d = room_port_distances(rooms, "T", expansions)
      ans = d[["W", "E"]]
      raise "No path found" if ans.nil?

      ans
    end
  end
end
