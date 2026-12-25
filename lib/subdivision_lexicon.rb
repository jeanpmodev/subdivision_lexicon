# frozen_string_literal: true

require_relative "subdivision_lexicon/entry"
require_relative "subdivision_lexicon/repository"
require_relative "subdivision_lexicon/svg_renderer"
require_relative "subdivision_lexicon/site_builder"

module SubdivisionLexicon
  class << self
    # Returns the singleton repository instance.
    def repository
      @repository ||= Repository.new
    end

    # Lists all supported country codes.
    def countries
      repository.countries
    end

    # Queries lexical entries for a country, optionally filtering by segment count.
    def lookup(country:, length: nil)
      entries = repository.load_country(country)
      return entries unless length

      entries.select { |entry| entry.segments.size == length.to_i }
    end

    # Exports country entries as a formatted JSON string.
    def to_json(country:, pretty: false)
      payload = { country: country.to_s.upcase, entries: lookup(country: country).map(&:to_h) }
      pretty ? JSON.pretty_generate(payload) : JSON.generate(payload)
    end

    # Generates an SVG visual card for a specific Entry object.
    def to_svg(entry)
      SvgRenderer.render(entry)
    end
  end
end
