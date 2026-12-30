# frozen_string_literal: true

# Convenience entry point: `require "aoc2026"` loads all day modules.
#
# Modules are grouped in namespace `Aoc2026` (e.g. `Aoc2026::Day01.part1(text)`),
# which avoids polluting Ruby's top-level constant namespace.
require_relative "aoc2026/input"
(1..12).each do |day|
  require_relative format("aoc2026/day_%<num>02d", num: day)
end
