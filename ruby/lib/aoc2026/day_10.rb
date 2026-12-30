# frozen_string_literal: true

require_relative "min_heap"

module Aoc2026
  # Day 10: Icy Expanse.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # The input has one or more regions separated by blank lines. Each region is a
  # grid with '@' robots, 'S' shelters, '#' walls, '.' open cells.
  # - Part 1: for each region find the minimum total movement cost to assign each
  #   robot to a distinct shelter; return the PRODUCT across regions.
  # - Part 2: each broadcast instruction moves ALL robots simultaneously one
  #   step in the same direction (wall/edge -> stay put). Find minimum broadcasts
  #   to get every robot onto a shelter; return the PRODUCT across regions.
  #
  # Part 1 uses BFS (shortest paths) + assignment search (branch and bound).
  # Part 2 uses A* search over the sorted tuple (Ruby Array) of robot positions.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - Ruby has no built-in binary heap in the stdlib, so we use a tiny custom
  #   `Aoc2026::MinHeap` class (in `aoc2026/min_heap.rb`) for A*'s priority queue.
  # - `Comparable` and `<=>` on Arrays let us compare queue entries cleanly.
  # - Enumerator blocks (`each`, `map`, `all?`) keep BFS and A* loops readable.
  module Day10
    DIRS = [[0, 1], [1, 0], [0, -1], [-1, 0]].freeze # right, down, left, up
    INF = 10**9

    class Region
      attr_reader :rows, :cols, :cells, :robots, :shelters

      def self.parse(text)
        lines = text.lines.map(&:chomp).reject(&:empty?)
        rows = lines.length
        cols = rows.positive? ? lines[0].length : 0
        cells = Array.new(rows * cols, "#")
        robots = []
        shelters = []
        lines.each_with_index do |line, r|
          line.each_char.with_index do |ch, c|
            idx = (r * cols) + c
            cells[idx] = ch
            robots << idx if ch == "@"
            shelters << idx if ch == "S"
          end
        end
        new(rows, cols, cells, robots, shelters)
      end

      def initialize(rows, cols, cells, robots, shelters)
        @rows = rows
        @cols = cols
        @cells = cells
        @robots = robots
        @shelters = shelters
      end

      def passable?(idx)
        cells[idx] != "#"
      end

      def neighbors(idx)
        r, c = idx.divmod(cols)
        result = []
        result << (idx - cols) if r.positive?
        result << (idx + cols) if r < rows - 1
        result << (idx - 1) if c.positive?
        result << (idx + 1) if c < cols - 1
        result.select { |n| passable?(n) }
      end

      # BFS shortest-path distances from start to every cell (nil = unreachable).
      def distances_from(start)
        dist = Array.new(rows * cols)
        dist[start] = 0
        queue = [start]
        head = 0
        while head < queue.length
          cur = queue[head]
          head += 1
          next_dist = dist[cur] + 1
          neighbors(cur).each do |nb|
            if dist[nb].nil?
              dist[nb] = next_dist
              queue << nb
            end
          end
        end
        dist
      end

      def cost_matrix
        robots.map do |robot|
          dist = distances_from(robot)
          shelters.map { |s| dist[s] || INF }
        end
      end

      def minimum_instructions
        raise "More robots than shelters" if robots.length > shelters.length
        costs = cost_matrix
        n = costs.length
        return 0 if n.zero?

        m = costs[0].length
        used = Array.new(m, false)
        best = lambda do |robot, current, bound|
          return bound if current >= bound
          return current if robot == n

          result = bound
          m.times do |col|
            next if used[col]

            nxt = current + costs[robot][col]
            next unless nxt < result

            used[col] = true
            result = best.call(robot + 1, nxt, result)
            used[col] = false
          end
          result
        end

        ans = best.call(0, 0, INF * 2)
        raise "No reachable shelter assignment" if ans >= INF

        ans
      end

      def build_transitions
        DIRS.map do |(dr, dc)|
          table = Array.new(rows * cols) { |i| i }
          rows.times do |r|
            cols.times do |c|
              idx = (r * cols) + c
              nr = r + dr
              nc = c + dc
              if nr.between?(0, rows - 1) && nc.between?(0, cols - 1)
                nidx = (nr * cols) + nc
                table[idx] = nidx if passable?(nidx)
              end
            end
          end
          table
        end
      end

      def nearest_shelter_distances
        dist = Array.new(rows * cols, INF)
        queue = []
        shelters.each do |s|
          dist[s] = 0
          queue << s
        end
        head = 0
        while head < queue.length
          cur = queue[head]
          head += 1
          nd = dist[cur] + 1
          neighbors(cur).each do |nb|
            if nd < dist[nb]
              dist[nb] = nd
              queue << nb
            end
          end
        end
        dist
      end

      def minimum_broadcast_instructions
        start = robots.sort
        return 0 if start.all? { |pos| cells[pos] == "S" }

        transitions = build_transitions
        nearest = nearest_shelter_distances
        heuristic = lambda do |state|
          state.map { |pos| nearest[pos] }.max || 0
        end
        goal = lambda do |state|
          state.all? { |pos| cells[pos] == "S" }
        end

        heap = MinHeap.new
        best = { start => 0 }
        heap.push([heuristic.call(start), 0, start])

        until heap.empty?
          _prio, cost, state = heap.pop
          next unless cost == best[state]

          transitions.each do |table|
            nxt = state.map { |pos| table[pos] }.sort
            ncost = cost + 1
            return ncost if goal.call(nxt)

            if ncost < (best[nxt] || (INF * 2))
              best[nxt] = ncost
              heap.push([ncost + heuristic.call(nxt), ncost, nxt])
            end
          end
        end
        raise "No broadcast solution"
      end
    end

    module_function

    def parse_regions(text)
      text.split(/\n\s*\n/).map(&:strip).reject(&:empty?).map { |block| Region.parse(block) }
    end

    def part1(text)
      parse_regions(text).map(&:minimum_instructions).reduce(1, :*)
    end

    def part2(text)
      parse_regions(text).map(&:minimum_broadcast_instructions).reduce(1, :*)
    end
  end
end
