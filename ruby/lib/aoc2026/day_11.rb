# frozen_string_literal: true

module Aoc2026
  # Day 11: Sprawling Warehouse.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # Input is a small "assembly" program updating `acc`, with optional guards:
  #   acc = acc + 48 if acc < 460
  #   acc = 1538 - acc
  # - Part 1: run the program starting from acc = 2026.
  # - Part 2: count how many starting acc values produce final acc = 2026.
  #
  # Part 2 works BACKWARDS from the target: maintain a set of disjoint integer
  # intervals of acc values that will end at the target. Running each instruction
  # backwards maps intervals through the inverse affine function (for the branch
  # where the condition holds) and leaves intervals unchanged (for where it
  # doesn't), then merges overlapping intervals.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - `Struct.new` is Ruby's concise way to define a small data carrier class
  #   with named readers (`instr.left`, `instr.op`, ...).
  # - Regular expressions with capture groups (`MatchData`) parse fixed line
  #   formats cleanly (`line.match(...)`) — Ruby's regex literal `/.../` is idiomatic.
  # - Integer ranges/intervals are easy to manipulate as `[lo, hi]` arrays; Ruby
  #   Integers are arbitrary-precision so huge intermediate values never overflow.
  module Day11
    Instruction = Struct.new(:left, :op, :right, :cond_op, :cond_value)

    NEG_INF = -(10**30)
    POS_INF = 10**30

    LINE_RE = /\A\s*acc = (\S+) ([+-]) (\S+)(?: if acc ([<>]) (-?\d+))?\s*\z/

    module_function

    def parse_program(text)
      program = []
      text.lines.each do |line|
        next if line.strip.empty?

        m = LINE_RE.match(line)
        raise ArgumentError, "Bad instruction: #{line.inspect}" if m.nil?

        program << Instruction.new(m[1], m[2], m[3], m[4], m[5] ? Integer(m[5]) : nil)
      end
      program
    end

    def value_of(token, acc)
      token == "acc" ? acc : Integer(token)
    end

    def condition_holds?(instr, acc)
      case instr.cond_op
      when nil then true
      when "<" then acc < instr.cond_value
      when ">" then acc > instr.cond_value
      else raise ArgumentError, "Unknown condition: #{instr.cond_op.inspect}"
      end
    end

    def run(program, acc)
      program.each do |instr|
        next unless condition_holds?(instr, acc)

        left = value_of(instr.left, acc)
        right = value_of(instr.right, acc)
        acc = instr.op == "+" ? left + right : left - right
      end
      acc
    end

    # Effect of instruction when applied: f(x) = a*x + b, returned as [a, b].
    def affine(instr)
      la, lb = instr.left == "acc" ? [1, 0] : [0, Integer(instr.left)]
      ra, rb = instr.right == "acc" ? [1, 0] : [0, Integer(instr.right)]
      if instr.op == "+"
        [la + ra, lb + rb]
      else
        [la - ra, lb - rb]
      end
    end

    # Preimage of [lo, hi] under f(x) = a*x + b (a is +1 or -1 here).
    def preimage(interval, a, b)
      lo, hi = interval
      a == 1 ? [lo - b, hi - b] : [b - hi, b - lo]
    end

    def cond_interval(instr)
      instr.cond_op == "<" ? [NEG_INF, instr.cond_value - 1] : [instr.cond_value + 1, POS_INF]
    end

    def intersect(a, b)
      lo = [a[0], b[0]].max
      hi = [a[1], b[1]].min
      lo <= hi ? [lo, hi] : nil
    end

    # Parts of `interval` that are NOT in `cut`.
    def subtract_interval(cut, interval)
      lo, hi = interval
      cut_lo, cut_hi = cut
      return [[lo, hi]] if cut_lo > hi || cut_hi < lo

      parts = []
      parts << [lo, [hi, cut_lo - 1].min] if cut_lo > lo
      parts << [[lo, cut_hi + 1].max, hi] if cut_hi < hi
      parts
    end

    def merge_intervals(intervals)
      return [] if intervals.empty?

      sorted = intervals.sort
      merged = [sorted[0]]
      sorted.drop(1).each do |lo, hi|
        last_lo, last_hi = merged[-1]
        if lo <= last_hi + 1
          merged[-1] = [last_lo, [last_hi, hi].max]
        else
          merged << [lo, hi]
        end
      end
      merged
    end

    def count_preimages(program, target)
      current = [[target, target]]
      program.reverse_each do |instr|
        nxt = []
        a, b = affine(instr)
        if instr.cond_op.nil?
          current.each { |iv| nxt << preimage(iv, a, b) }
        else
          cond = cond_interval(instr)
          current.each do |iv|
            # Branch 1: condition held before instruction -> acc was transformed.
            hit = intersect(preimage(iv, a, b), cond)
            nxt << hit if hit
            # Branch 2: condition failed -> acc was unchanged.
            subtract_interval(cond, iv).each { |part| nxt << part }
          end
        end
        current = merge_intervals(nxt)
      end
      current.sum { |lo, hi| hi - lo + 1 }
    end

    def part1(text)
      run(parse_program(text), 2026)
    end

    def part2(text)
      count_preimages(parse_program(text), 2026)
    end
  end
end
