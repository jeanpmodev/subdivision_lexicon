# Contributing to SubdivisionLexicon

Thank you for contributing to `subdivision_lexicon`!

## Development Setup

```bash
git clone https://github.com/jeanpmodev/subdivision_lexicon.git
cd subdivision_lexicon
bundle exec rake
```

## Quality Standards

1. **Zero runtime dependencies**: Keep `lib/` strictly dependent on the Ruby standard library.
2. **Static typing**: Update `sig/subdivision_lexicon.rbs` whenever public method signatures change and validate with `rbs validate`.
3. **Tests**: Add Minitest test cases under `test/` for all new features and bug fixes.
