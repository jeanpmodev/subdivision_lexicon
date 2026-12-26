# frozen_string_literal: true

require "json"

module SubdivisionLexicon
  # Reads and parses bundled JSON lexical datasets from disk.
  class Repository
    # Directory containing the bundled ISO 3166-2 lexical JSON files.
    DATA_DIR = File.expand_path("../../data", __dir__)

    # Returns all supported ISO 3166-1 alpha-2 country codes available in the dataset.
    #
    # @return [Array<String>] sorted uppercase country codes
    def countries
      Dir.glob(File.join(DATA_DIR, "*.json")).map { |path| File.basename(path, ".json").upcase }.sort
    end

    # Loads and parses all lexical entries for a given country code.
    #
    # @param country [String, Symbol] ISO 3166-1 alpha-2 country code
    # @return [Array<SubdivisionLexicon::Entry>] parsed entries, or an empty array if unsupported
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
