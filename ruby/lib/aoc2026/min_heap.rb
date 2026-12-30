# frozen_string_literal: true

module Aoc2026
  # A small binary min-heap over an Array of elements.
  #
  # Learning notes:
  # - Ruby's stdlib has no built-in binary heap, so search algorithms (like A*
  #   and Dijkstra) either use a simple sorted Array or their own tiny heap.
  # - Items are compared with `<=>` via `Comparable` semantics (`<=` on Arrays
  #   works because Array implements `<=>` element by element).
  # - Keeping heap math 0-based (`left = 2*i + 1`, `parent = (i - 1) / 2`) maps
  #   directly onto Ruby's 0-based arrays.
  class MinHeap
    def initialize
      @items = []
    end

    def empty?
      @items.empty?
    end

    def push(entry)
      @items << entry
      sift_up(@items.length - 1)
    end

    def pop
      min = @items[0]
      last = @items.pop
      unless @items.empty?
        @items[0] = last
        sift_down(0)
      end
      min
    end

    private

    def sift_up(index)
      while index.positive?
        parent = (index - 1) / 2
        break if (@items[parent] <=> @items[index]) <= 0

        @items[index], @items[parent] = @items[parent], @items[index]
        index = parent
      end
    end

    def sift_down(index)
      size = @items.length
      loop do
        left = (2 * index) + 1
        right = left + 1
        smallest = index
        smallest = left if left < size && (@items[left] <=> @items[smallest]) < 0
        smallest = right if right < size && (@items[right] <=> @items[smallest]) < 0
        break if smallest == index

        @items[index], @items[smallest] = @items[smallest], @items[index]
        index = smallest
      end
    end
  end
end
