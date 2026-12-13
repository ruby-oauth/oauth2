# AGENTS.md - Development Guide

## Project Overview

RubyGem managed with the [StructuredMerge](https://github.com/structuredmerge/structuredmerge-ruby) toolchain (`kettle-dev`, `kettle-test`, `kettle-jem`).

- **Minimum Supported Ruby:** see the gemspec `required_ruby_version`.
- **Local Development Ruby & Env:** see `mise.toml` (with local overrides in `.env.local`).
- **Modular Gemfiles:** `Gemfile` loads `gemfiles/modular/*.gemfile` via `eval_gemfile`, with `*_local.gemfile` counterparts using `nomono` for local sibling gems when an ENV toggle is set. Never set `BUNDLE_GEMFILE` to a modular gemfile directly.
- **Full layout, executables, coverage vars, & release steps:** see `CONTRIBUTING.md`, `RUBOCOP.md`, and `spec/README.md`.

## Environment & Terminal Rules

- **Always run self-contained commands** with `mise exec` (never rely on a prior `cd` or shell state):
  ```bash
  mise exec -C /path/to/project -- bundle exec kettle-test
  ```
- **`mise trust` recovery:** after editing `mise.toml` or `.env.local`, `mise` may require trust and commands can hang or go silent. Immediately run:
  ```bash
  mise trust -C /path/to/project
  ```
  then rerun the `mise exec` command before debugging anything else.
- Prefer built-in file/search/edit tools over shell commands for reading and editing; reserve the terminal for tests, Bundler, and scripts (for complex commands, write a script under local `tmp/` instead of escaping).

## Development Workflows

### Tests & Coverage
- **Always run specs via `kettle-test`** (captures logs to `tmp/kettle-test/` and prints timing, seed, failures, and SimpleCov summary):
  ```bash
  mise exec -C /path/to/project -- bundle exec kettle-test
  ```
- For targeted/single-file spec runs, disable the hard coverage gate:
  ```bash
  mise exec -C /path/to/project -- env K_SOUP_COV_MIN_HARD=false bundle exec kettle-test spec/path/to/spec.rb
  ```
- **NEVER pipe test output through `head`/`tail`** — inspect full failure output.
- Coverage details: `bin/rake coverage` or `bin/kettle-soup-cover -d` (see `CONTRIBUTING.md` for `K_SOUP_COV_*` env vars).

### Lint & Quality
```bash
mise exec -C /path/to/project -- bundle exec rubocop-gradual
mise exec -C /path/to/project -- bundle exec rake reek
```
See `RUBOCOP.md` for `.rubocop_gradual.lock` policy.

### Template Management (`kettle-jem`)
Use the `kettle-jem` executable (never internal `kettle:jem:*` rake tasks directly):
```bash
# Standard non-interactive install (quiet=true, force=true, allowed=true by default)
mise exec -C /path/to/project -- env K_JEM_TEMPLATING=true kettle-jem install
# Verbose or interactive: add --verbose (or KETTLE_JEM_VERBOSE=true) or --interactive
# Scoped update only (skips finishing steps):
mise exec -C /path/to/project -- env K_JEM_TEMPLATING=true kettle-jem template --only README.md
```

### Local Gem Build & Release
- Cross-repo local build/install (`SKIP_GEM_SIGNING=true` skips the PEM passphrase prompt):
  ```bash
  SKIP_GEM_SIGNING=true gem build *.gemspec && gem install --force *.gem
  ```
- Release: `bin/kettle-pre-release` then `bin/kettle-release` (see `CONTRIBUTING.md`). Only propose or cut a release when `CHANGELOG.md` has at least one entry under `## [Unreleased]`.

## Conventions & Pitfalls

- **Changelog & Releases:** every user-facing change (behavior, public API, CLI, config, dependencies or supported platforms, observable bug fixes) **MUST** add an entry under `## [Unreleased]` in `CHANGELOG.md` in the same PR, using the appropriate Keep a Changelog section (`Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`). **Always update `CHANGELOG.md` via `kettle-changelog`** (the only approved method — never hand-edit `CHANGELOG.md`):
  ```bash
  mise exec -C /path/to/project -- bundle exec kettle-changelog --add-unreleased-entry --section Changed --entry "Describe the user-facing change"
  ```
  Purely internal changes (tests, CI, refactors with no observable effect) need no entry. Releases exist to ship user-facing changes: never propose or cut a release when `## [Unreleased]` is empty, and when an issue or PR calls for a release, ensure the matching `CHANGELOG.md` entry already exists or is added in the PR.
- **Loading (`autoload` vs `require` / `version.rb`):** for gems with `required_ruby_version >= 3.2` (and single-threaded CLIs), prefer `autoload` with `$LOAD_PATH`-relative strings (not `__dir__`) for internal classes and modules; never mix `require_relative` with `autoload` for library code (CRuby Bug #15599). For multi-threaded library gems supporting Ruby `< 3.2` (especially `< 2.0`, where `autoload` was not thread-safe) or TruffleRuby (`truffleruby#2431`), use eager `require_relative` (`require` on Ruby `< 1.9.2`) instead of `autoload`. In all cases, keep `kettle-jem`'s template-managed `version.rb` / `version_gem.rb` loading (`require_relative "<gem>/version"`) as generated.
- **Freeze blocks:** wrap custom code in templated files with `# kettle-jem:freeze` / `# kettle-jem:unfreeze` to preserve it across template runs.
- **Forward compatibility:** all constructors and public API methods accepting keyword arguments **MUST** end with `**options`.
- **Testing:** `spec_helper` is loaded by `.rspec` — never add `require "spec_helper"` to spec files. Use `kettle-test` helpers (`stub_env`, `hide_env`, `block_is_expected`, `silent_stream`, `timecop`), `Dir.mktmpdir` for filesystem tests, and dependency tags (e.g. `:prism_merge`) for optional dependencies.
- **`README.md` is mostly template-managed:** only hand-edit `## 🌻 Synopsis`, `## ⚙️ Configuration`, and `## 🔧 Basic Usage`. All other sections are managed by `kettle-jem` and overwritten on the next template run.
