# frozen_string_literal: true

module Aoc2026
  # Day 8: Word Pass.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # Starting from a seed string, extend it repeatedly: at step s, append the
  # reverse of characters from position s to position (2*s - 1) (1-based) of the
  # string built so far.
  # - Part 1: return the password at (Password start, Password length).
  # - Part 2: return the password starting at Password start + 10^14.
  #
  # For Part 2 we cannot materialize 10^14 characters. Instead we write a
  # function `char_at` that maps any 1-based index back to a seed character
  # directly, without building the string.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - Integer arithmetic (`/`, `%`, `Math.sqrt`) is fast and exact.
  # - Building an Array of characters and joining with `join` (or `String#<<`) is
  #   the idiomatic Ruby way to construct strings efficiently (avoid repeated
  #   `+=` on strings which allocates new strings each time).
  module Day08
    module_function

    def parse(text)
      params = {}
      text.lines.each do |line|
        next unless line.include?(":")

        key, value = line.split(":", 2)
        params[key.strip] = value.strip
      end
      [params["Seed"], Integer(params["Password start"]), Integer(params["Password length"])]
    end

    def length_at(seed_len, step)
      seed_len + (step * (step + 1)) / 2
    end

    # Smallest step s with length_at(seed_len, s) >= index (1-based).
    def step_for(index, seed_len)
      remaining = [index - seed_len, 0].max
      estimate = (((1 + 8 * remaining)**0.5).to_i - 1) / 2
      estimate = 0 if estimate.negative?
      estimate += 1 while length_at(seed_len, estimate) < index
      estimate -= 1 while estimate.positive? && length_at(seed_len, estimate - 1) >= index
      estimate
    end

    # 1-based character lookup without materializing the full string.
    def char_at(index, seed)
      pos = index
      seed_len = seed.length
      while pos > seed_len
        step = step_for(pos, seed_len)
        offset = pos - length_at(seed_len, step - 1)
        # Step s appends source positions (2*s - 1) down to s.
        pos = (2 * step) - offset
      end
      seed[pos - 1]
    end

    def password_at(seed, start, length)
      (start...(start + length)).map { |i| char_at(i, seed) }.join
    end

    def extend_until(seed, desired_length)
      letters = seed.chars
      step = 1
      while letters.length < desired_length
        # 1-based positions (2*step - 1) down to step -> 0-based indices.
        finish = (2 * step) - 1
        (step..finish).to_a.reverse_each do |one_based|
          letters << letters[one_based - 1]
        end
        step += 1
      end
      letters.join
    end

    def part1(text)
      seed, start, length = parse(text)
      password_at(seed, start, length)
    end

    def part2(text)
      seed, start, length = parse(text)
      password_at(seed, start + 100_000_000_000_000, length)
    end
  end
end
