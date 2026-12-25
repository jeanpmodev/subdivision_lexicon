# SubdivisionLexicon

[![Gem Version](https://badge.fury.io/rb/subdivision_lexicon.svg)](https://rubygems.org/gems/subdivision_lexicon)
[![CI](https://github.com/jeanpmodev/subdivision_lexicon/actions/workflows/release_and_pages.yml/badge.svg)](https://github.com/jeanpmodev/subdivision_lexicon/actions)
[![Ruby](https://img.shields.io/badge/Ruby-%3E%3D%203.2-red.svg)](https://www.ruby-lang.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Pure-Ruby library, CLI (`sublex`), and interactive world map turning ISO 3166-2 subdivision codes into dictionary words, JSON datasets, and SVG cards.

## Official Links

- **Interactive World Map:** https://jeanpmodev.github.io/subdivision_lexicon/
- **RubyGems Package:** https://rubygems.org/gems/subdivision_lexicon
- **API Documentation (RubyDoc):** https://rubydoc.info/gems/subdivision_lexicon
- **Source Code:** https://github.com/jeanpmodev/subdivision_lexicon
- **Security Policy:** https://github.com/jeanpmodev/subdivision_lexicon/blob/main/SECURITY.md
- **Changelog:** https://github.com/jeanpmodev/subdivision_lexicon/blob/main/CHANGELOG.md

## Installation

```bash
gem install subdivision_lexicon
```

## CLI (`sublex`)

```bash
sublex --help
sublex brasil
sublex us
sublex br --json
sublex --list
```

## Ruby API

```ruby
require "subdivision_lexicon"

entries = SubdivisionLexicon.lookup(country: :br)
first = entries.first

puts first.word      # => "ACALMA"
puts first.breakdown # => "AC (Acre) + AL (Alagoas) + MA (Maranhão)"
puts first.meaning

File.write("card.svg", SubdivisionLexicon.to_svg(first))
```

## Governance & Security

- **Type Signatures:** Validated via RBS (`sig/subdivision_lexicon.rbs`)
- **Supply Chain:** Published via RubyGems OIDC Trusted Publishing
- **Funding:** Supported via [PyPkgScore](https://pypkgscore.com)
