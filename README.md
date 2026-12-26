# Sublex (`subdivision_lexicon`)

[![Gem Version](https://img.shields.io/gem/v/sublex?color=cc342d&logo=rubygems&logoColor=white)](https://rubygems.org/gems/sublex)
[![CI](https://github.com/jeanpmodev/subdivision_lexicon/actions/workflows/release_and_pages.yml/badge.svg)](https://github.com/jeanpmodev/subdivision_lexicon/actions/workflows/release_and_pages.yml)
[![codecov](https://codecov.io/gh/jeanpmodev/subdivision_lexicon/branch/main/graph/badge.svg)](https://codecov.io/gh/jeanpmodev/subdivision_lexicon)
[![Ruby](https://img.shields.io/badge/Ruby-%3E%3D%203.0.0-cc342d?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![RBS Typed](https://img.shields.io/badge/RBS-Typed-007ec6?logo=ruby&logoColor=white)](https://github.com/jeanpmodev/subdivision_lexicon/tree/main/sig)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://github.com/jeanpmodev/subdivision_lexicon/blob/main/LICENSE)
[![RbPkgScore Pilot](https://img.shields.io/badge/RbPkgScore-1000%2F1000%20Pilot-00e5ff?logo=shield&logoColor=white)](https://pypkgscore.com)

Pure-Ruby library, CLI (`sublex`), and interactive world map turning ISO 3166-2 subdivision codes into dictionary words, JSON datasets, and SVG cards.

## Official Links

* **Interactive World Map:** https://jeanpmodev.github.io/subdivision_lexicon/
* **RubyGems Package:** https://rubygems.org/gems/sublex
* **API Documentation (RubyDoc):** https://rubydoc.info/gems/sublex
* **Source Code:** https://github.com/jeanpmodev/subdivision_lexicon
* **Security Policy:** https://github.com/jeanpmodev/subdivision_lexicon/blob/main/SECURITY.md
* **Changelog:** https://github.com/jeanpmodev/subdivision_lexicon/blob/main/CHANGELOG.md

## Installation

```bash
gem install sublex
```

Or add it to your `Gemfile`:

```ruby
gem "sublex", "~> 0.1.1"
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
require "sublex"

entries = Sublex.lookup(country: :br)
first = entries.first

puts first.word      # => "ACALMA"
puts first.breakdown # => "AC (Acre) + AL (Alagoas) + MA (Maranhão)"
puts first.meaning

File.write("card.svg", Sublex.to_svg(first))
```

*(Backward-compatible namespace `require "subdivision_lexicon"` / `SubdivisionLexicon` is also supported.)*

## Governance, Quality & Supply Chain

* **Zero Runtime Dependencies:** Pure Ruby standard library only — zero transitive attack surface.
* **Type Signatures:** Validated in CI via RBS (`sig/subdivision_lexicon.rbs`).
* **Supply Chain Provenance:** Published directly from GitHub Actions via RubyGems OIDC Trusted Publishing with MFA enforced.
* **Reference Benchmark:** Pilot repository for the `rbpkgscore.com` Ruby ecosystem audit standard.
