# frozen_string_literal: true

require "set"

module Aoc2026
  # Day 9: Peaceful Parlor.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # A board shows traces ('|', '-', 'F', '7', 'L', 'J'), empty cells '.', and
  # fixed cells '#'. Each trace connects two of the four directions:
  # - '|' up/down, '-' left/right
  # - 'F' down/right, '7' down/left, 'L' up/right, 'J' up/left
  #
  # Part 1: deduce '.' cells from neighbors until no more can be deduced, then
  # compute total print time (sum of shape time * position factor).
  # Part 2: ambiguous boards require choosing remaining '.' shapes so that all
  # traces form ONE closed loop. Solve with constraint propagation + backtracking
  # search, pruning any partial assignment that closes a loop early (union-find).
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - Ruby Hashes preserve insertion order, so `DIRECTIONS` iterates deterministically.
  # - Bitmasks with `Integer#[]` or `&` encode sets of candidate shapes compactly.
  # - Keeping the mutable solver state on a class (`LoopRepair`) keeps the
  #   recursive search code focused and easy to follow.
  module Day09
    DIRECTIONS = {
      "up" => [-1, 0],
      "down" => [1, 0],
      "left" => [0, -1],
      "right" => [0, 1]
    }.freeze
    OPPOSITE = { "up" => "down", "down" => "up", "left" => "right", "right" => "left" }.freeze
    CONNECTIONS = {
      "|" => ["up", "down"],
      "-" => ["left", "right"],
      "F" => ["down", "right"],
      "7" => ["down", "left"],
      "L" => ["up", "right"],
      "J" => ["up", "left"]
    }.freeze
    SHAPES = CONNECTIONS.each_with_object({}) { |(tile, dirs), h| h[dirs.sort] = tile }.freeze
    SHAPE_CHARS = ["|", "-", "F", "7", "L", "J"].freeze
    PRINT_TIMES = { "|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13 }.freeze

    SHAPE_BITS = SHAPE_CHARS.each_with_index.to_h { |ch, i| [ch, 1 << i] }.freeze

    DIRECTION_MASKS = begin
      masks = Hash.new(0)
      SHAPE_CHARS.each do |shape|
        CONNECTIONS[shape].each do |dir|
          masks[dir] |= SHAPE_BITS[shape]
        end
      end
      masks.freeze
    end

    # Simple Board value class wrapping a mutable 2D grid of characters.
    class Board
      attr_reader :grid

      def initialize(grid)
        @grid = grid
      end

      def rows
        grid.length
      end

      def cols
        rows.positive? ? grid[0].length : 0
      end

      def tile(r, c)
        grid[r][c]
      end

      def set_tile(r, c, value)
        grid[r][c] = value
      end

      def to_s
        grid.map(&:join).join("\n")
      end
    end

    module_function

    def parse_board(text)
      Board.new(text.lines.reject { |l| l.strip.empty? }.map { |l| l.strip.chars })
    end

    def decided?(mask)
      mask.positive? && (mask & (mask - 1)).zero?
    end

    def bit_index(mask)
      SHAPE_BITS.each { |shape, bit| return SHAPE_CHARS.index(shape) if (mask & bit) != 0 }
      -1
    end

    # +1 index of shape char for a mask
    def shape_for_mask(mask)
      SHAPE_CHARS.each_with_index { |shape, i| return shape if (mask & (1 << i)) != 0 }
      nil
    end

    def neighbor_state(board, r, c, direction)
      dr, dc = DIRECTIONS[direction]
      nr = r + dr
      nc = c + dc
      return nil unless nr.between?(0, board.rows - 1) && nc.between?(0, board.cols - 1)

      tile = board.tile(nr, nc)
      return nil if tile == "#"
      return :unknown if tile == "."

      CONNECTIONS[tile].include?(OPPOSITE[direction])
    end

    def deduce(board)
      changed = true
      while changed
        changed = false
        (0...board.rows).each do |r|
          (0...board.cols).each do |c|
            next unless board.tile(r, c) == "."

            required = []
            possible = []
            DIRECTIONS.each_key do |dir|
              state = neighbor_state(board, r, c, dir)
              possible << dir if state == :unknown
              if state == true
                required << dir
                possible << dir
              end
            end
            shape = required.length == 2 ? SHAPES[required.sort] : nil
            shape ||= possible.length == 2 ? SHAPES[possible.sort] : nil
            next unless shape

            board.set_tile(r, c, shape)
            changed = true
          end
        end
      end
      board
    end

    def total_print_time(board)
      total = 0
      (0...board.rows).each do |r|
        (0...board.cols).each do |c|
          time = PRINT_TIMES[board.tile(r, c)] || 0
          # Puzzle position factor: 1 + row0 + 1000 * col0
          total += time * (1 + r + (1000 * c))
        end
      end
      total
    end

    # Backtracking solver for Part 2.
    class LoopRepair
      def initialize(board)
        @board = board
        Day09.deduce(@board)
        init_cells
      end

      def solve_print_time
        touched = propagate((0...@n).to_a)
        raise "No valid single-loop repair" if touched.nil?

        if @undecided.zero?
          raise "No valid single-loop repair" unless single_loop?

          return current_print_time
        end
        raise "Premature loop in mainboard" unless add_edges_for_all(touched)
        raise "No valid single-loop repair" unless search

        current_print_time
      end

      private

      def init_cells
        @cell_rows = []
        @cell_cols = []
        index_of = {}
        @board.rows.times do |r|
          @board.cols.times do |c|
            next if @board.tile(r, c) == "#"

            index_of[[r, c]] = @cell_rows.length
            @cell_rows << r
            @cell_cols << c
          end
        end
        @n = @cell_rows.length
        @neighbors = Array.new(@n)
        @n.times do |i|
          r = @cell_rows[i]
          c = @cell_cols[i]
          nbrs = {}
          Day09::DIRECTIONS.each do |dir, (dr, dc)|
            j = index_of[[r + dr, c + dc]]
            nbrs[dir] = j if j
          end
          @neighbors[i] = nbrs
        end

        @domains = Array.new(@n, 0)
        @n.times do |i|
          mask = 0
          Day09::SHAPE_CHARS.each do |shape|
            # shape valid only if every direction it connects to exists here
            if Day09::CONNECTIONS[shape].all? { |d| @neighbors[i].key?(d) }
              mask |= Day09::SHAPE_BITS[shape]
            end
          end
          tile = @board.tile(@cell_rows[i], @cell_cols[i])
          mask = Day09::SHAPE_BITS[tile] unless tile == "."
          @domains[i] = mask
        end
        @undecided = @domains.count { |m| !Day09.decided?(m) }
        @uf = Array.new(@n) { |i| i }
      end

      def find_root(x)
        while @uf[x] != x
          @uf[x] = @uf[@uf[x]]
          x = @uf[x]
        end
        x
      end

      def union_cells(a, b)
        ra = find_root(a)
        rb = find_root(b)
        return false if ra == rb

        if ra < rb
          @uf[ra] = rb
        else
          @uf[rb] = ra
        end
        true
      end

      def decrement_undecided(old_mask, new_mask)
        if !Day09.decided?(old_mask) && Day09.decided?(new_mask)
          @undecided -= 1
        end
      end

      def propagate(seeds)
        queue = seeds.dup
        queued = Array.new(@n, false)
        touched = []
        touched_set = Set.new
        seeds.each do |i|
          unless touched_set.include?(i)
            touched_set.add(i)
            touched << i
          end
          queued[i] = true
        end

        head = 0
        while head < queue.length
          cell = queue[head]
          head += 1
          queued[cell] = false
          mask = @domains[cell]
          return nil if mask.zero?

          @neighbors[cell].each do |dir, other|
            opp_dir = Day09::OPPOSITE[dir]
            dir_mask = Day09::DIRECTION_MASKS[dir]
            opp_mask = Day09::DIRECTION_MASKS[opp_dir]
            other_mask = @domains[other]

            new_mask = mask
            new_mask &= ~dir_mask if (other_mask & opp_mask).zero?
            new_mask &= dir_mask if other_mask != 0 && (other_mask & opp_mask) == other_mask
            return nil if new_mask.zero?

            new_other = other_mask
            new_other &= ~opp_mask if (mask & dir_mask).zero?
            new_other &= opp_mask if mask != 0 && (mask & dir_mask) == mask
            return nil if new_other.zero?

            if new_mask != mask
              decrement_undecided(mask, new_mask)
              @domains[cell] = new_mask
              mask = new_mask
              unless touched_set.include?(cell)
                touched_set.add(cell)
                touched << cell
              end
              unless queued[cell]
                queued[cell] = true
                queue << cell
              end
            end

            if new_other != other_mask
              decrement_undecided(other_mask, new_other)
              @domains[other] = new_other
              unless touched_set.include?(other)
                touched_set.add(other)
                touched << other
              end
              unless queued[other]
                queued[other] = true
                queue << other
              end
            end
          end
        end
        touched
      end

      def add_edges_for_cell(index)
        mask = @domains[index]
        return true unless Day09.decided?(mask)

        shape = Day09.shape_for_mask(mask)
        Day09::CONNECTIONS[shape].all? do |dir|
          other = @neighbors[index][dir]
          other < index ? union_cells(index, other) : true
        end
      end

      def add_edges_for_all(cells)
        cells.all? { |i| add_edges_for_cell(i) }
      end

      def choose_variable
        best = -1
        best_size = 7
        @n.times do |i|
          mask = @domains[i]
          next if Day09.decided?(mask)

          size = mask.to_s(2).count("1")
          if size < best_size
            best = i
            best_size = size
            return best if best_size == 2
          end
        end
        best
      end

      def single_loop?
        current = 0
        previous = -1
        count = 0
        loop do
          count += 1
          return false if count > @n

          shape = Day09.shape_for_mask(@domains[current])
          next_dir = Day09::CONNECTIONS[shape].find do |dir|
            @neighbors[current][dir] != previous
          end
          return false if next_dir.nil?

          nxt = @neighbors[current][next_dir]
          return count == @n if nxt == 0

          previous = current
          current = nxt
        end
      end

      def search
        chosen = choose_variable
        return single_loop? if chosen == -1

        mask = @domains[chosen]
        Day09::SHAPE_CHARS.each_index do |bit|
          next if (mask & (1 << bit)).zero?

          saved_domains = @domains.dup
          saved_uf = @uf.dup
          saved_undecided = @undecided

          @domains[chosen] = 1 << bit
          @undecided -= 1
          touched = propagate([chosen])
          if touched
            ok = @undecided.zero? || add_edges_for_all(touched)
            return true if ok && search
          end

          @domains = saved_domains
          @uf = saved_uf
          @undecided = saved_undecided
        end
        false
      end

      def current_print_time
        total = 0
        @n.times do |i|
          shape = Day09.shape_for_mask(@domains[i])
          r = @cell_rows[i]
          c = @cell_cols[i]
          total += Day09::PRINT_TIMES[shape] * (1 + r + (1000 * c))
        end
        total
      end
    end

    def part1(text)
      board = parse_board(text)
      deduce(board)
      total_print_time(board)
    end

    def part2(text)
      LoopRepair.new(parse_board(text)).solve_print_time
    end
  end
end
