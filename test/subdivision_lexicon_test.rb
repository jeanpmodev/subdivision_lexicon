# frozen_string_literal: true

require "minitest/autorun"
require "json"
require_relative "../lib/subdivision_lexicon"

class SubdivisionLexiconTest < Minitest::Test
  def test_lists_indexed_countries
    countries = SubdivisionLexicon.countries
    assert_includes countries, "BR"
    assert_includes countries, "US"
  end

  def test_lookup_returns_frozen_entries
    entries = SubdivisionLexicon.lookup(country: :br)
    refute_empty entries
    first = entries.first
    assert_equal "BR", first.country
    assert_equal "pt", first.language
    assert first.frozen?
    assert_includes first.breakdown, "("
  end

  def test_lookup_filters_by_segment_length
    entries = SubdivisionLexicon.lookup(country: :br, length: 2)
    assert entries.all? { |entry| entry.segments.size == 2 }
  end

  def test_to_json_outputs_valid_json
    raw = SubdivisionLexicon.to_json(country: :br)
    parsed = JSON.parse(raw)
    assert_equal "BR", parsed["country"]
    assert_kind_of Array, parsed["entries"]
  end

  def test_to_svg_renders_valid_svg_markup
    entry = SubdivisionLexicon.lookup(country: :br).first
    svg = SubdivisionLexicon.to_svg(entry)
    assert_includes svg, "<svg"
    assert_includes svg, entry.word
    assert_includes svg, "</svg>"
  end
end
