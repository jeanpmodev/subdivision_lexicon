# frozen_string_literal: true

if ENV["COVERAGE"]
  require "simplecov"
  require "simplecov_json_formatter"

  SimpleCov.formatter = SimpleCov::Formatter::JSONFormatter
  SimpleCov.start do
    add_filter "/test/"
    track_files "lib/**/*.rb"
  end
end

require "minitest/autorun"
require "json"
require "tmpdir"
require_relative "../lib/sublex"

class SubdivisionLexiconTest < Minitest::Test
  def test_sublex_alias_matches_subdivision_lexicon
    assert_same SubdivisionLexicon, Sublex
  end

  def test_lists_indexed_countries
    countries = Sublex.countries
    assert_includes countries, "BR"
    assert_includes countries, "US"
  end

  def test_lookup_returns_frozen_entries
    entries = Sublex.lookup(country: :br)
    refute_empty entries
    first = entries.first
    assert_equal "BR", first.country
    assert_equal "pt", first.language
    assert first.frozen?
    assert_includes first.breakdown, "("
  end

  def test_lookup_filters_by_segment_length
    entries = Sublex.lookup(country: :br, length: 2)
    assert entries.all? { |entry| entry.segments.size == 2 }
  end

  def test_lookup_returns_empty_array_for_unknown_country
    assert_equal [], Sublex.lookup(country: :zz)
  end

  def test_to_json_outputs_compact_and_pretty_json
    compact = Sublex.to_json(country: :br)
    pretty = Sublex.to_json(country: :br, pretty: true)
    parsed = JSON.parse(compact)
    assert_equal "BR", parsed["country"]
    assert_kind_of Array, parsed["entries"]
    assert_includes pretty, "\n"
  end

  def test_to_svg_renders_valid_escaped_svg_markup
    entry = SubdivisionLexicon::Entry.new(
      country: :br,
      language: :pt,
      word: "ACALMA",
      meaning: "Acalmar & relaxar <teste> \"aspas\"",
      segments: [{ code: "AC", name: "Acre" }, { code: "AL", name: "Alagoas" }]
    )
    svg = Sublex.to_svg(entry)
    assert_includes svg, "<svg"
    assert_includes svg, "ACALMA"
    assert_includes svg, "&amp;"
    assert_includes svg, "&lt;teste&gt;"
    assert_includes svg, "&quot;aspas&quot;"
    assert_includes svg, "</svg>"
  end

  def test_site_builder_generates_static_assets
    Dir.mktmpdir do |tmpdir|
      template_dir = File.join(tmpdir, "site")
      output_dir = File.join(tmpdir, "dist")
      FileUtils.mkdir_p(template_dir)
      File.write(File.join(template_dir, "index.html"), "<html></html>")

      SubdivisionLexicon::SiteBuilder.build(output_dir: output_dir, template_dir: template_dir)

      assert File.exist?(File.join(output_dir, "index.html"))
      assert File.exist?(File.join(output_dir, "data", "index.json"))
      assert File.exist?(File.join(output_dir, "data", "br.json"))
      refute_empty Dir.glob(File.join(output_dir, "svg", "*.svg"))
    end
  end
end
