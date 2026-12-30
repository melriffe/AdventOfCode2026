# frozen_string_literal: true

module Aoc2026
  # Day 7: Lava Flows.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # Location instructions place named points in 2D:
  # - `A is at 10606,13707`       -> absolute position
  # - `B is +17,-161 from A`      -> B = A + delta
  # - `D is between E and B`      -> D is the midpoint: 2D - E - B = 0
  # Part 1: coordinates of SHOVEL. Part 2: coordinates of X.
  #
  # We treat each axis (x and y) separately as a small system of linear
  # equations. Each known variable is represented as an affine expression:
  #     constant + sum(coefficient * variable)
  # As each new equation arrives we substitute in what we already know and then
  # eliminate one variable (pivot). Doing Gaussian-style elimination one
  # equation at a time keeps the code compact and exact.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - `Rational` (stdlib, built into Ruby core via `Rational(a, b)` or `n.quo(d)`)
  #   gives exact fractional arithmetic — no floating-point drift.
  # - A small value class (`Affine`) with `+` and `*` operators (`def +`, `def *`)
  #   lets us write expressions using ordinary arithmetic syntax.
  # - Ruby `Struct.new` provides a quick immutable-ish value class; here a class
  #   with methods reads clearly for algebra.
  class Affine
    attr_reader :constant, :terms

    def initialize(constant, terms = {})
      @constant = constant
      @terms = terms
    end

    def self.const(value)
      new(Rational(value), {})
    end

    def self.var(name)
      new(Rational(0), { name => Rational(1) })
    end

    def determined?
      terms.empty?
    end

    def coeff(name)
      terms[name] || Rational(0)
    end

    # Multiplication by a scalar number.
    def *(factor)
      factor = Rational(factor)
      new_terms = {}
      terms.each { |name, c| new_terms[name] = c * factor unless c * factor == 0 }
      Affine.new(constant * factor, new_terms)
    end

    # Addition of two affine expressions.
    def +(other)
      result = terms.dup
      other.terms.each do |name, c|
        sum = (result[name] || Rational(0)) + c
        if sum.zero?
          result.delete(name)
        else
          result[name] = sum
        end
      end
      Affine.new(constant + other.constant, result)
    end

    # Return a copy where `name` has been replaced by `replacement`.
    def substitute(name, replacement)
      factor = coeff(name)
      return self if factor.zero?

      result = replacement * factor
      result = result + Affine.const(constant)
      terms.each do |n, c|
        result = result + (Affine.var(n) * c) if n != name
      end
      result
    end

    # Solve `self == target` for `name` (requires coeff(name) != 0).
    def solve_for(name, target)
      c = coeff(name)
      result = Affine.const((target - constant) / c)
      terms.each do |n, coeff_n|
        result = result + (Affine.var(n) * (-coeff_n / c)) if n != name
      end
      result
    end
  end

  module Day07
    module_function

    def parse_equations(text)
      equations = []
      text.lines.each do |line|
        tokens = line.split
        next if tokens.length < 4

        name = tokens[0]
        if tokens[2] == "at"
          x, y = parse_point(tokens[3])
          equations << [{ name => 1 }, x, y]
        elsif tokens[3] == "from"
          dx, dy = parse_point(tokens[2])
          other = tokens[4]
          coeffs = { name => 1, other => -1 }
          equations << [coeffs, dx, dy]
        elsif tokens[2] == "between"
          a = tokens[3]
          b = tokens[5]
          equations << [{ name => 2, a => -1, b => -1 }, 0, 0]
        end
      end
      equations
    end

    def solve_coordinate(equations, axis)
      env = {}
      equations.each do |coeffs, x_target, y_target|
        target = Rational(axis.zero? ? x_target : y_target)
        total = Affine.const(0)
        coeffs.each do |name, c|
          known = env[name] || Affine.var(name)
          total = total + (known * c)
        end

        keys = total.terms.keys
        if keys.empty?
          raise "Inconsistent location instructions" unless total.constant == target

          next
        end
        # Prefer a coefficient of +/-1 to keep numbers small.
        pivot = keys.find { |k| total.coeff(k).abs == 1 } || keys.first
        replacement = total.solve_for(pivot, target)
        env.each_key { |k| env[k] = env[k].substitute(pivot, replacement) }
        env[pivot] = replacement
      end
      env
    end

    def coordinates_of(equations, name)
      x_env = solve_coordinate(equations, 0)
      y_env = solve_coordinate(equations, 1)
      x_expr = x_env[name] || Affine.var(name)
      y_expr = y_env[name] || Affine.var(name)
      return nil unless x_expr.determined? && y_expr.determined?

      [x_expr.constant.to_i, y_expr.constant.to_i]
    end

    def parse_point(text)
      a, b = text.split(",")
      [Integer(a), Integer(b)]
    end

    def part1(text)
      eqs = parse_equations(text)
      coords = coordinates_of(eqs, "SHOVEL")
      raise "SHOVEL could not be determined" if coords.nil?

      coords
    end

    def part2(text)
      eqs = parse_equations(text)
      coords = coordinates_of(eqs, "X")
      raise "X could not be determined" if coords.nil?

      coords
    end
  end
end
