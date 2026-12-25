# frozen_string_literal: true

require "fileutils"
require "json"

module SubdivisionLexicon
  class SiteBuilder
    # Compiles static JSON datasets, SVG cards, and HTML assets into the target directory for GitHub Pages.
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
