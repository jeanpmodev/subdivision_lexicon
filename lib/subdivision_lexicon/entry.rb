# frozen_string_literal: true

module SubdivisionLexicon
  class Entry
    attr_reader :country, :language, :word, :meaning, :segments

    # Initializes a lexical entry formed by ISO 3166-2 subdivision codes.
    def initialize(country:, language:, word:, meaning:, segments:)
      @country  = country.to_s.upcase
      @language = language.to_s.downcase
      @word     = word.to_s.upcase
      @meaning  = meaning.to_s
      @segments = segments.freeze
      freeze
    end

    # Formats the subdivision breakdown as a human-readable formula string.
    def breakdown
      segments.map { |seg| "#{seg[:code]} (#{seg[:name]})" }.join(" + ")
    end

    # Serializes the entry attributes into a standard Ruby Hash.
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
