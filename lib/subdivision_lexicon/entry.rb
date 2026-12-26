# frozen_string_literal: true

module SubdivisionLexicon
  # Immutable value object representing a dictionary word formed by concatenating
  # ISO 3166-2 administrative subdivision codes.
  class Entry
    # @return [String] uppercase ISO 3166-1 alpha-2 country code
    attr_reader :country

    # @return [String] lowercase ISO 639-1 language code
    attr_reader :language

    # @return [String] uppercase dictionary word formed by the subdivision codes
    attr_reader :word

    # @return [String] human-readable definition or gloss of the word
    attr_reader :meaning

    # @return [Array<Hash{Symbol => String}>] ordered list of subdivision code/name pairs
    attr_reader :segments

    # Initializes an immutable lexical entry formed by ISO 3166-2 subdivision codes.
    #
    # @param country [String, Symbol] ISO 3166-1 alpha-2 country code
    # @param language [String, Symbol] ISO 639-1 language code
    # @param word [String] dictionary word composed of subdivision codes
    # @param meaning [String] definition or meaning of the word
    # @param segments [Array<Hash{Symbol => String}>] ordered subdivision segments (`:code` and `:name`)
    def initialize(country:, language:, word:, meaning:, segments:)
      @country  = country.to_s.upcase
      @language = language.to_s.downcase
      @word     = word.to_s.upcase
      @meaning  = meaning.to_s
      @segments = segments.freeze
      freeze
    end

    # Formats the subdivision breakdown as a human-readable formula string.
    #
    # @return [String] formatted breakdown (e.g., `"AC (Acre) + AL (Alagoas) + MA (Maranhão)"`)
    def breakdown
      segments.map { |seg| "#{seg[:code]} (#{seg[:name]})" }.join(" + ")
    end

    # Serializes the entry attributes into a standard Ruby Hash.
    #
    # @return [Hash{Symbol => Object}] dictionary representation of the entry
    def to_h
      {
        country: country,
        language: language,
        word: word,
        meaning: meaning,
        breakdown: breakdown,
        segments: segments
      }
    end
  end
end
