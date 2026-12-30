# frozen_string_literal: true

require "pathname"

module Aoc2026
  # Shared helper for reading Advent of Code exercise inputs.
  #
  # Learning notes:
  # - This mirrors the Smalltalk AocInput>>contentsOfFile: helper and the
  #   Python aoc2026.input module.
  # - We resolve paths relative to the repository root (two levels up from this
  #   file: ruby/lib/aoc2026/input.rb -> repo root). That means tests can be run
  #   from ruby/ or from the repo root and still find `data/day_01.data`.
  # - Pathname is a convenient stdlib wrapper around filesystem paths.
  module Input
    module_function

    def repo_root
      Pathname.new(__dir__).join("../../..").expand_path
    end

    # Read a UTF-8 text file from the repository root.
    #
    # `relative_path` uses the same convention as the Smalltalk code, e.g.
    # "data/day_01.data".
    def read_text(relative_path)
      repo_root.join(relative_path).read(encoding: "UTF-8")
    end
  end
end
