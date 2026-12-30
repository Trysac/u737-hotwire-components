# hotwire-components

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![CI](https://github.com/Trysac/u737-hotwire-components/actions/workflows/ci.yml/badge.svg)](https://github.com/Trysac/u737-hotwire-components/actions/workflows/ci.yml)

Accessible Rails view components for Hotwire: dialog, tabs, inline edit, toast and infinite list, with Turbo and Stimulus

## Problem

Describe in two or three sentences the concrete problem this utility solves, who hits it, and what
they do today without it. Replace this paragraph when the first real feature lands.

## Install

```ruby
# Gemfile
gem "u737-hotwire-components"
```

Until it is published on RubyGems, point the Gemfile at a release tag:
`gem "u737-hotwire-components", git: "https://github.com/Trysac/u737-hotwire-components", tag: "v0.1.0"`. Requires Ruby 4.0 or newer. No
dependencies outside the Ruby standard library.

## Usage

```ruby
require "trysac/hotwire_components"

# normalize trims surrounding whitespace and lower-cases the text.
Trysac::HotwireComponents::Text.normalize("  Hello World ") # => "hello world"

# Blank input is rejected explicitly instead of returning an empty string.
Trysac::HotwireComponents::Text.normalize("   ") # raises Trysac::HotwireComponents::BlankInputError ("input is blank")
```

## Documentation

- [Architecture](docs/ARCHITECTURE.md) and [decisions](docs/decisions/)
- [Testing](docs/TESTING.md) and [security](docs/SECURITY.md)
- [Project record](docs/PROJECT.md) and [stack](docs/STACK.md)
- [Changelog](CHANGELOG.md) and [contributing guide](CONTRIBUTING.md)

## How to verify

Run `make ci` from the repository root. It runs the same gate as the factory and CI, and it must pass before a pull request.

## License

[MIT](LICENSE) (c) 2026 Miguel Gomez
