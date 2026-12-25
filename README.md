# SubdivisionLexicon

Pure-Ruby library, CLI tool (`sublex`), and interactive world map that transforms ISO 3166-2 country subdivision codes into dictionary words, structured JSON datasets, and deterministic SVG cards.

## Installation

```bash
gem install subdivision_lexicon
```

## CLI Usage (`sublex`)

```bash
# Display the CLI manual
sublex --help

# Print uppercase words, subdivision breakdown, and meanings
sublex brasil
sublex us

# Export structured JSON
sublex br --json

# List available countries
sublex --list
```

## Ruby Library Usage

```ruby
require "subdivision_lexicon"

entries = SubdivisionLexicon.lookup(country: :br)
first = entries.first

puts first.word      # => "ALMA"
puts first.breakdown # => "AL (Alagoas) + MA (Maranhão)"
puts first.meaning   # => "Princípio espiritual ou essência imaterial do ser humano."

File.write("card.svg", SubdivisionLexicon.to_svg(first))
```
