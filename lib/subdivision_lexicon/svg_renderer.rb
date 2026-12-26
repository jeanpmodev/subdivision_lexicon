# frozen_string_literal: true

module SubdivisionLexicon
  # Renders deterministic dark-themed SVG share cards for lexical entries.
  class SvgRenderer
    # Renders a deterministic SVG card displaying the word, segment blocks, and definition.
    #
    # @param entry [SubdivisionLexicon::Entry] the lexical entry to visualize
    # @return [String] complete SVG XML document string
    def self.render(entry)
      blocks = build_blocks(entry.segments)
      <<~SVG
        <svg xmlns="http://www.w3.org/2000/svg" width="600" height="220" viewBox="0 0 600 220">
          <rect width="600" height="220" rx="12" fill="#0f172a"/>
          <text x="28" y="42" fill="#38bdf8" font-family="monospace" font-size="14" font-weight="bold">#{escape(entry.country)} · #{escape(entry.language.upcase)}</text>
          <text x="28" y="86" fill="#f8fafc" font-family="sans-serif" font-size="34" font-weight="bold">#{escape(entry.word)}</text>
          #{blocks}
          <text x="28" y="185" fill="#94a3b8" font-family="sans-serif" font-size="14">#{escape(entry.meaning[0, 75])}</text>
        </svg>
      SVG
    end

    # Builds SVG badge elements for each subdivision code segment.
    #
    # @param segments [Array<Hash{Symbol => String}>] ordered subdivision segments
    # @return [String] concatenated SVG `<rect>` and `<text>` elements
    def self.build_blocks(segments)
      segments.each_with_index.map do |seg, idx|
        x = 28 + (idx * 78)
        <<~BLOCK
          <rect x="#{x}" y="106" width="68" height="36" rx="6" fill="#1e293b" stroke="#38bdf8"/>
          <text x="#{x + 34}" y="129" text-anchor="middle" fill="#f8fafc" font-family="monospace" font-size="15" font-weight="bold">#{escape(seg[:code])}</text>
        BLOCK
      end.join
    end

    # Escapes XML special characters to prevent malformed SVG output.
    #
    # @param text [Object] input value to sanitize for XML text nodes
    # @return [String] XML-escaped string
    def self.escape(text)
      text.to_s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;").gsub('"', "&quot;")
    end
  end
end
