# frozen_string_literal: true

require "json"

module SubdivisionLexicon
  class Repository
    DATA_DIR = File.expand_path("../../data", __dir__)

    # Returns all supported ISO 3166-1 alpha-2 country codes available in the dataset.
    def countries
      Dir.glob(File.join(DATA_DIR, "*.json")).map { |path| File.basename(path, ".json").upcase }.sort
    end

    # Loads and parses all lexical entries for a given country code.
    def load_country(country)
      file_path = File.join(DATA_DIR, "#{country.to_s.downcase}.json")
      return [] unless File.exist?(file_path)

      raw = JSON.parse(File.read(file_path), symbolize_names: true)
      raw[:entries].map do |item|
        Entry.new(
          country: raw[:country],
          language: raw[:language],
          word: item[:word],
          meaning: item[:meaning],
          segments: item[:segments]
        )
      end
    end
  end
end
