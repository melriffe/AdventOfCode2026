# frozen_string_literal: true

require "set"

module Aoc2026
  # Day 6: Obscured Airfield.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # Input lines list a light and its connected neighbors (e.g. "7-8" or
  # "6-9,8"), forming an undirected square grid graph.
  # - Part 1: find the center light — the node minimizing the maximum shortest
  #   path distance to any of the four corner lights (nodes of degree 2).
  # - Part 2: assign local grid coordinates, then use three anchor lights with
  #   known real coordinates to find the real coordinates of light 2026.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - `Hash.new { |hash, key| hash[key] = Set.new }` gives a hash with a default
  #   *block*: touching a missing key creates and stores a new Set for it. This
  #   is the idiomatic Ruby adjacency-list constructor.
  # - BFS with a simple Array and a `head` index avoids O(n) Array#shift cost.
  # - `[x, y]` arrays work naturally as coordinates, and `Hash#values_at` or
  #   arithmetic blocks make coordinate math concise.
  module Day06
    module_function

    def parse_graph(text)
      graph = Hash.new { |h, k| h[k] = Set.new }
      text.lines do |line|
        tokens = line.split(/[-,\s]+/)
        next if tokens.empty?

        from = Integer(tokens.first)
        tokens.drop(1).each do |tok|
          neighbor = Integer(tok)
          graph[from] << neighbor
          graph[neighbor] << from
        end
      end
      graph
    end

    def corners(graph)
      graph.select { |_node, nbrs| nbrs.size == 2 }.keys
    end

    def distances_from(graph, start)
      dist = { start => 0 }
      queue = [start]
      head = 0
      while head < queue.length
        node = queue[head]
        head += 1
        graph[node].each do |nbr|
          next if dist.key?(nbr)

          dist[nbr] = dist[node] + 1
          queue << nbr
        end
      end
      dist
    end

    def center_light(graph)
      corner_dists = corners(graph).map { |c| distances_from(graph, c) }
      graph.keys.min_by { |node| corner_dists.map { |d| d[node] }.max }
    end

    def grid_coordinates(graph)
      corner_list = corners(graph)
      origin = corner_list.first
      origin_dist = distances_from(graph, origin)
      side = origin_dist.values.max / 2
      # The two corners at distance == side from origin are the adjacent ones.
      adjacent = corner_list.select { |c| c != origin && origin_dist[c] == side }
      dist_x = distances_from(graph, adjacent[0])
      dist_y = distances_from(graph, adjacent[1])

      coords = {}
      graph.each_key do |node|
        x = (origin_dist[node] - dist_x[node] + side) / 2
        y = (origin_dist[node] - dist_y[node] + side) / 2
        coords[node] = [x, y]
      end
      coords
    end

    # All 8 rotation/reflection matrices of the square grid, as [[a, b], [c, d]].
    def orientation_matrices
      dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]]
      mats = []
      dirs.each do |(ax, ay)|
        dirs.each do |(bx, by)|
          mats << [[ax, ay], [bx, by]] if (ax * bx + ay * by).zero?
        end
      end
      mats
    end

    def transform(mat, point)
      (rx, ry), (cx, cy) = mat
      x, y = point
      [rx * x + ry * y, cx * x + cy * y]
    end

    def coordinates_of_light(graph, target, anchors)
      local = grid_coordinates(graph)
      origin_id = anchors.keys.first
      origin_real = anchors[origin_id]

      orientation_matrices.each do |mat|
        mx, my = transform(mat, local[origin_id])
        tx = origin_real[0] - mx
        ty = origin_real[1] - my
        place = lambda do |id|
          px, py = transform(mat, local[id])
          [px + tx, py + ty]
        end
        if anchors.all? { |id, real| place.call(id) == real }
          return place.call(target)
        end
      end
      raise "No orientation matches the given anchors"
    end

    def part1(text)
      center_light(parse_graph(text))
    end

    def part2(text)
      graph = parse_graph(text)
      anchors = { 1 => [47, 30], 2 => [29, 59], 3 => [56, 35] }
      coordinates_of_light(graph, 2026, anchors)
    end
  end
end
