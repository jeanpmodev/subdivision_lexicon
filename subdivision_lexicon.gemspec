Gem::Specification.new do |spec|
  spec.name          = "subdivision_lexicon"
  spec.version       = "0.1.1"
  spec.authors       = ["jeanpmodev"]
  spec.summary       = "Maps ISO 3166-2 subdivision codes into dictionary words."
  spec.description   = "Pure-Ruby library, CLI tool, and static world map generator that turns ISO 3166-2 subdivision codes into dictionary words, JSON datasets, and SVG cards."
  spec.homepage      = "https://github.io"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata = {
    "homepage_uri" => "https://github.io",
    "source_code_uri" => "https://github.com",
    "documentation_uri" => "https://github.com",
    "changelog_uri" => "https://github.com",
    "bug_tracker_uri" => "https://github.com",
    "funding_uri" => "https://github.com",
    "rubygems_mfa_required" => "true"
  }

  spec.files         = Dir["lib/**/*", "sig/**/*", "data/**/*", "bin/*", "LICENSE", "README.md", "CHANGELOG.md", "SECURITY.md"]
  spec.bindir        = "bin"
  spec.executables   = ["subdivision_lexicon", "sublex"]
  spec.require_paths = ["lib"]
end
