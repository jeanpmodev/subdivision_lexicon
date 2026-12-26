# frozen_string_literal: true

require_relative "subdivision_lexicon/entry"
require_relative "subdivision_lexicon/repository"
require_relative "subdivision_lexicon/svg_renderer"
require_relative "subdivision_lexicon/site_builder"

# Pure-Ruby library and dataset engine that maps ISO 3166-2 administrative
# subdivision codes into dictionary words, JSON datasets, and SVG cards.
#
# @example Lookup lexical entries for Brazil
#   entries = Sublex.lookup(country: :br)
#   entries.first.word #=> "ACALMA"
module SubdivisionLexicon
  class << self
    # Returns the memoized singleton repository instance.
    #
    # @return [SubdivisionLexicon::Repository] the default dataset repository
    def repository
      @repository ||= Repository.new
    end

    # Lists all supported ISO 3166-1 alpha-2 country codes in uppercase.
    #
    # @return [Array<String>] sorted array of two-letter country codes
    def countries
      repository.countries
    end

    # Queries lexical entries for a country, optionally filtering by segment count.
    #
    # @param country [String, Symbol] ISO 3166-1 alpha-2 country code (e.g., `:br`, `"US"`)
    # @param length [Integer, nil] optional exact number of subdivision segments
    # @return [Array<SubdivisionLexicon::Entry>] matching immutable lexical entries
    def lookup(country:, length: nil)
      entries = repository.load_country(country)
      return entries unless length

      entries.select { |entry| entry.segments.size == length.to_i }
    end

    # Exports all lexical entries for a given country as a JSON string.
    #
    # @param country [String, Symbol] ISO 3166-1 alpha-2 country code
    # @param pretty [Boolean] whether to format the JSON output with indentation
    # @return [String] serialized JSON payload containing country and entries
    def to_json(country:, pretty: false)
      payload = { country: country.to_s.upcase, entries: lookup(country: country).map(&:to_h) }
      pretty ? JSON.pretty_generate(payload) : JSON.generate(payload)
    end

    # Generates a deterministic SVG visual card for a lexical entry.
    #
    # @param entry [SubdivisionLexicon::Entry] the lexical entry to render
    # @return [String] valid SVG XML markup
    def to_svg(entry)
      SvgRenderer.render(entry)
    end
  end
end
