Gem::Specification.new do |spec|
  spec.name          = "subdivision_lexicon"
  spec.version       = "0.1.0"
  spec.authors       = ["jeanpmodev"]
  spec.summary       = "Maps ISO 3166-2 subdivision codes into dictionary words."
  spec.description   = "Pure-Ruby library, CLI tool, and static world map generator that turns ISO 3166-2 subdivision codes into dictionary words, JSON datasets, and SVG cards."
  spec.homepage      = "https://github.com/jeanpmodev/subdivision_lexicon"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata = {
    "homepage_uri" => spec.homepage,
    "source_code_uri" => spec.homepage,
    "documentation_uri" => "https://jeanpmodev.github.io/subdivision_lexicon",
    "bug_tracker_uri" => "#{spec.homepage}/issues",
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md",
    "funding_uri" => "https://github.com/sponsors/jeanpmodev",
    "rubygems_mfa_required" => "true"
  }

  spec.files         = Dir["lib/**/*", "sig/**/*", "data/**/*", "bin/*", "LICENSE", "README.md", "CHANGELOG.md"]
  spec.bindir        = "bin"
  spec.executables   = ["subdivision_lexicon", "sublex"]
  spec.require_paths = ["lib"]
end
