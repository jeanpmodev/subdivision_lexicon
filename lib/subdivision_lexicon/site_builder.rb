# frozen_string_literal: true

require "fileutils"
require "json"

module SubdivisionLexicon
  # Builds the static website, JSON API endpoints, and SVG cards for GitHub Pages.
  class SiteBuilder
    # Compiles static JSON datasets, SVG cards, and HTML assets into the target directory.
    #
    # @param output_dir [String] destination build directory (e.g., `"dist"`)
    # @param template_dir [String] source directory containing HTML/CSS/JS site templates
    # @return [String] JSON-encoded country entry count index written to `data/index.json`
    def self.build(output_dir:, template_dir:)
      FileUtils.mkdir_p(File.join(output_dir, "data"))
      FileUtils.mkdir_p(File.join(output_dir, "svg"))
      FileUtils.cp_r("#{template_dir}/.", output_dir)

      index = SubdivisionLexicon.countries.each_with_object({}) do |code, acc|
        entries = SubdivisionLexicon.lookup(country: code)
        File.write(File.join(output_dir, "data", "#{code.downcase}.json"), SubdivisionLexicon.to_json(country: code))
        entries.each do |entry|
          File.write(File.join(output_dir, "svg", "#{code.downcase}_#{entry.word.downcase}.svg"), SubdivisionLexicon.to_svg(entry))
        end
        acc[code] = entries.size
      end

      File.write(File.join(output_dir, "data", "index.json"), JSON.pretty_generate(index))
    end
  end
end
