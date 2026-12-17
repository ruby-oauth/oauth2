# Changelog

[![SemVer 2.0.0][📌semver-img]][📌semver] [![Keep-A-Changelog 1.0.0][📗keep-changelog-img]][📗keep-changelog]

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog][📗keep-changelog],
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html),
and [yes][📌major-versions-not-sacred], platform and engine support are part of the [public API][📌semver-breaking].
Please file a bug if you notice a violation of semantic versioning.

[📌semver]: https://semver.org/spec/v2.0.0.html
[📌semver-img]: https://img.shields.io/badge/semver-2.0.0-FFDD67.svg?style=flat
[📌semver-breaking]: https://github.com/semver/semver/issues/716#issuecomment-869336139
[📌major-versions-not-sacred]: https://tom.preston-werner.com/2022/05/23/major-version-numbers-are-not-sacred.html
[📗keep-changelog]: https://keepachangelog.com/en/1.0.0/
[📗keep-changelog-img]: https://img.shields.io/badge/keep--a--changelog-1.0.0-FFDD67.svg?style=flat

## [Unreleased]

### Added

- kettle-jem-template-20261025-001 - Duel performance regression guards: the
  Perf workflow compares each pull request, each push to main, and, on a
  schedule, the last release, and `rake duel` compares local changes, with
  the benchmarks in `duel/`.

- kettle-jem-template-20261206-002 - New optional `templates.include` / `templates.exclude` config keys layer durable per-project deviations over the template profile's default entries; both are re-applied on every templating run. Typical use: monorepos that lint at the root can exclude member RuboCop configs (`exclude: [.rubocop, .rubocop.yml, .rubocop_rspec.yml]`) without the profile sync restoring them.

- kettle-jem-template-20261214-001 - Templating now adds new template defaults to `patterns` and `license_eye.dependency_licenses` in `.structuredmerge/kettle-jem.yml`, keeps project-added items, and drops only items the template itself removed (tracked under `config_defaults` in `.structuredmerge/kettle-jem.lock`). Empty `.github/FUNDING.yml` platform values (`open_collective`, `ko_fi`, `liberapay`, `buy_me_a_coffee`) are filled from configured funding values; existing values are never overwritten.

### Changed

- [kc] kettle-jem/template: updated 70 project files since the last release:
  - code and tests (1)
  - configuration (1)
  - dependencies (25)
  - documentation (3)
  - other (12)
  - workflows (28)

- kettle-jem-template-20261203-002 - Updated `CODE_OF_CONDUCT.md` and README
  badges from Contributor Covenant 2.1 to Contributor Covenant 3.0.
- kettle-jem-template-20261203-004 - Development Gemfiles now pass
  `relative_paths: true` to `nomono` (`>= 1.1.20`) so sibling `Gemfile.lock`
  PATH remotes stay relative and checkout-independent.
- kettle-jem-template-20261203-006 - Trimmed generated `AGENTS.md` to ~4k
  characters by removing duplicate sections, a hardcoded local path, and
  IDE-specific tool names.
- kettle-jem-template-20261203-007 - Split non-Linux CI lanes (macOS and
  Windows) out of `.github/workflows/current.yml` into `.github/workflows/platforms.yml`
  (with `fail-fast: false` and `Jitujoshi71/soft-fail`) so macOS runner starvation does not turn the Current MRI badge red.
- kettle-jem-template-20261204-001 - Documented the `autoload` library-loading
  convention and the `kettle-jem`-managed `version.rb` `require_relative` exception in `AGENTS.md`.
- kettle-jem-template-20261204-002 - Gated the `AGENTS.md` `autoload` loading
  guidance on Ruby `>= 3.2` (and single-threaded CLIs), recommending eager `require_relative` (`require` on `< 1.9.2`) for multi-threaded `< 3.2` or TruffleRuby libraries.
- kettle-jem-template-20261206-001 - The modular templating Gemfile now admits `tree_sitter_language_pack` 2.x
  (default requirements `"< 3", ">= 1.16.2"`, was `"~> 1.16", ">= 1.16.2"`), so bundles resolve the TSLP 2.0 alef-generated native binding; TSLP 2.0 requires Ruby >= 3.3, so older Rubies keep resolving 1.x.
- kettle-jem-template-20261207-001 - Documented the changelog and release policy in `AGENTS.md`: user-facing changes require an `## [Unreleased]` entry in `CHANGELOG.md` in the same PR (added via `bundle exec kettle-changelog --add-unreleased-entry`, the only approved method), purely internal changes need no entry, and no release should be proposed or cut when `## [Unreleased]` is empty.
- kettle-jem-template-20261210-003 - Gated `.github/workflows/platforms.yml` pull requests (macOS and Windows) on branch names (`platforms/*`, `macos/*`, `windows/*`, `feature/release*`) or `Release ` PR titles — matching JRuby and TruffleRuby workflows — and documented the branch conventions in `CONTRIBUTING.md`.

- kettle-jem-template-20261212-003 - Update the generated Discord notifier workflow to pin sarisia/actions-status-discord v1.17.0.

- kettle-jem-template-20261215-001 - Default CI platforms to Linux for projects without a platform selection; macOS and Windows can be enabled in kettle-jem configuration.

- kettle-jem-template-20261216-002 - Duel performance regression guards are now enabled by default for `full`-profile gems (opt out with `workflows.duel: false`), seeding a starter `duel/boot_duel.rb` (`duel_process` using `code:` for Duel 0.4.0+) when no `duel/**/*_duel.rb` benchmarks exist yet; existing projects with custom `duel_process` benchmarks should rename `ruby:` to `code:` for Duel 0.4.0.

### Deprecated

- `OAuth2::Client#revoke_token` (and `OAuth2::AccessToken#revoke`) default `token_method: :post_with_query_string` is deprecated and will change to `:post` in v2.2.0 (per RFC 7009). Pass `token_method: :post` (recommended) or `token_method: :post_with_query_string` explicitly to silence the deprecation warning.

### Removed

- kettle-jem-template-20261203-005 - Removed retired Tidelift funding links
  and badges; `SECURITY.md` now directs vulnerability reports to GitHub Private
  Vulnerability Reporting.

### Fixed

- kettle-jem-template-20261204-003 - Replaced safe navigation (`spec&.version`) in `gemfiles/modular/style_local.gemfile` with Ruby 2.0-compatible guard clauses so RuboCop-LTS no longer reports `Lint/Syntax` errors on projects targeting Ruby < 2.3.
- kettle-jem-template-20261207-002 - Direct-sibling dependency blocks in generated `Gemfile`s indent the nomono bootstrap consistently with the enclosing `if` block; previously only its first line inherited indentation and the rest rendered flush-left, producing `Layout/IndentationConsistency` and `Layout/CommentIndentation` findings.

- kettle-jem-template-20261207-003 - Generated `gemfiles/modular/templating.gemfile` aligns the TSLP requirement branch with the project layout style (indented bodies, aligned `else`/`end`, no space inside hash braces).

- kettle-jem-template-20261207-004 - Generated `gemfiles/modular/style_local.gemfile` no longer ends its `local_gem_requirements` hash with a trailing comma (`Style/TrailingCommaInHashLiteral`).

- kettle-jem-template-20261207-005 - Generated `.simplecov` uses `SimpleCov::Configuration.method_defined?(:cover)`, satisfying RuboCop's `Style/ModuleMemberExistenceCheck`.

- kettle-jem-template-20261209-001 - Materialized every Ruby-series bucket and transitive modular gemfile referenced by static modular loaders (`gemfiles/modular/x_std_libs.gemfile`, `gemfiles/modular/rspec.gemfile`, `gemfiles/modular/runtime_heads.gemfile`, etc.), preventing Dependabot `dependency_file_not_found` errors on static `eval_gemfile` scans.

- kettle-jem-template-20261210-001 - Updated `.github/workflows/perf.yml` to pass HEAD's exact version-file Ruby (`steps.baseline.outputs.head_ruby`) to `setup-ruby-flash`, preventing Duel `c.ruby = :version_file` mismatches from floating minor caches or `mise.toml` task lines.

- kettle-jem-template-20261210-002 - Generated env-switched direct-sibling `eval_nomono_gems` wiring into `Appraisal.root.gemfile` (guarded by `!respond_to?(:generator_only)` so Appraisal2 skips it), allowing Bundler updates on `Appraisal.root.gemfile` to resolve unreleased sibling gems when `<FAMILY>_DEV` is set.

- kettle-jem-template-20261212-001 - License links in generated `LICENSE.md` and `README.md` percent-encode spaces in license file names (e.g. `Apache%20Software%20License%202.0.md`); raw spaces made the link target an invalid URI and crashed `rake yard` via `yard-relative_markdown_links`.

- kettle-jem-template-20261212-002 - The generated gemspec packages the RBS signature at `sig/<entrypoint_require>.rbs`, the path kettle-jem writes it to; gems whose name differs from their entrypoint (e.g. `ruby-openid` -> `openid`) no longer silently drop the signature from the package.

- kettle-jem-template-20261212-004 - Refresh the appraisal-root lockfile after templating changes direct sibling wiring so release tooling can find the locked nomono bootstrap gem.

- kettle-jem-template-20261212-005 - Generated `Appraisal.root.gemfile` now declares `gem "nomono"` outside the env-gated direct-sibling block (guarded by `!respond_to?(:generator_only)` and skipped below Ruby 3.2, nomono's own floor), so Bundler keeps nomono registry-locked in `Appraisal.root.gemfile.lock` across rewrites in every env while old-Ruby compatibility lanes can still bundle; previously the first plain-env `bundle` run dropped it and release bootstrap isolation failed with `Cannot isolate Gemfile bootstrap "nomono"`.

- kettle-jem-template-20261212-006 - Generated `Appraisal.root.gemfile` loads `gemfiles/modular/templating.gemfile` under plain Bundler (`bundle check`/`install`/`update`) when `K_JEM_TEMPLATING=true` or `STRUCTUREDMERGE_DEV` is set, not only inside `generator_only`, so unreleased StructuredMerge siblings resolve outside Appraisal generation.

- kettle-jem-template-20261213-001 - `.gitignore` no longer ignores the main `Gemfile.lock`: templating removes legacy `Gemfile.lock`, `/Gemfile.lock`, and `**/Gemfile.lock` rules, because the lockfile must be committed.

- kettle-jem-template-20261213-002 - Direct-sibling Gemfile wiring now covers sibling gems checked out in a directory with a different name (for example the `ruby-openid` gem in `ruby-openid2/`), passing nomono a `subdirs:` map, so the family `*_DEV` variable resolves them locally.

- kettle-jem-template-20261216-001 - `README.md` templating removes a stale duplicate `## 🦷 FLOSS Funding` section (with its dangling `OPENCOLLECTIVE-ORGANIZATIONS:END` marker and duplicate `[kettle-readme-backers]` reference) left by kettle-jem 8.0.0, and separates headings glued to a closing HTML tag so they are recognized.
- kettle-jem-template-20261217-001 - Copyright notices (`LICENSE.md` and related files) collapse author name aliases from kettle-jem's packaged defaults even when this project's `.structuredmerge/kettle-jem.yml` predates them, removing duplicate holder lines for the same person.

### Security

## [2.1.0] - 2026-10-25

- TAG: [v2.1.0][2.1.0t]
- COVERAGE: 98.48% -- 649/659 lines in 16 files
- BRANCH COVERAGE: 93.53% -- 217/232 branches in 16 files
- 90.83% documented

### Changed

- **BREAKING**: `allow_cross_origin_redirects` now defaults to `false`. Cross-origin redirects are blocked before credentials are replayed. Set `allow_cross_origin_redirects: true` explicitly to retain the previous behavior (deprecated).

### Security

- GHSA-cmh8-5q25-68v6 - OAUTH_DEBUG token-request secrets are redacted; see [gh!769][gh!769]. Reported by iamibi.

- [gh!769][gh!769] - Redact secrets in structured token-request debug bodies, expand the default filtered credential keys, and require `auth-sanitizer` >= 0.2.5 by @makssein
- [gh!775][gh!775] - Strip Authorization headers, request bodies, and query parameters from cross-origin redirects by @Huge
- [gh!776][gh!776] - Redact configured sensitive response options from tokenless access-token initialization errors by @Huge

[gh!769]: https://github.com/ruby-oauth/oauth2/pull/769
[gh!770]: https://github.com/ruby-oauth/oauth2/pull/770
[gh!775]: https://github.com/ruby-oauth/oauth2/pull/775
[gh!776]: https://github.com/ruby-oauth/oauth2/pull/776

## [2.0.26] - 2026-10-25

- TAG: [v2.0.26][2.0.26t]
- COVERAGE: 98.48% -- 647/657 lines in 16 files
- BRANCH COVERAGE: 93.48% -- 215/230 branches in 16 files
- 90.83% documented

### Security

- GHSA-cmh8-5q25-68v6 - OAUTH_DEBUG token-request secrets are redacted; see [gh!769][gh!769]. Reported by iamibi.

### Deprecated

- `allow_cross_origin_redirects: true` is deprecated. The default will change to `false` in the next minor release (2.1.0). Set it explicitly to retain the current behavior.

### Added

- kettle-jem-template-20260720-001 - READMEs can now display configured
  corporate sponsor logos.
- kettle-jem-template-20260720-005 - README Support & Community links now
  include RubyForum.
- kettle-jem-template-20260726-001 - Projects now include YARD lint
  configuration and documentation dependencies so documentation issues fail
  before generated docs are refreshed.
- kettle-jem-template-20260727-001 - Spec harness documentation now lists the
  RSpec helpers provided by `kettle-test`.
- kettle-jem-template-20260913-001 - Templating now also surfaces a review
  entry in `dependency_conflicts.resolve` when a direct development
  dependency doesn't support one or more of this project's declared
  `engines:` and has no template-managed modular home (e.g. `sqlite3` on
  `jruby`). Review each entry and pick a resolution per the project's own
  engine support needs.

- kettle-jem-template-20260729-005 - Gemspec metadata now publishes this
  project's RubyForum tag as `mailing_list_uri`, and support docs link to the
  tagged RubyForum community alongside Discord.

### Changed

- [kc] kettle-jem/prepare: updated 25 project files:
  - configuration (1)
  - dependencies (24)

- kettle-jem-template-20260716-002 - Gemspecs now ship fewer repository-only
  files, reducing package noise for downstream packagers.
- kettle-jem-template-20260720-002 - Development Gemfiles now use the released
  `tree_sitter_language_pack` gem 1.13.3 or newer by default.
- kettle-jem-template-20260725-002 - Version specs now use `anonymous_loader` to
  cover `version.rb` without redefining constants, or are removed when version
  specs are not managed for the project.
- kettle-jem-template-20260728-001 - Generated Ruby workflows now use clearer
  setup-ruby-flash planning and can prepare appraisal-only jobs without
  installing the main Gemfile bundle.
- kettle-jem-template-20260801-001 - Generated README gem dashboard links now
  use ClickGems instead of BestGems.

- [kc] kettle-jem/template: updated 84 project files:
  - code and tests (7)
  - configuration (1)
  - dependencies (20)
  - documentation (2)
  - other (20)
  - workflows (34)

### Fixed

- `OAuth2::AccessToken` no longer raises `NoMethodError` when `expires_latency` is set but the token has no known expiry (no `expires_in`/`expires_at`, or `expires_in: 0`), e.g. `client.get_token(params, expires_latency: 30)` against a provider that omits `expires_in` by @iamibi
- [gh!770][gh!770] - Raise token response parse errors when using the deprecated `extract_access_token` option, rather than swallowing them by @dpep

- kettle-jem-template-20260720-003 - StructuredMerge Git diff driver config now
  uses the installed `smorg-rb` driver command.
- kettle-jem-template-20260725-001 - Release pull request branches beginning
  with `feature/release` now run JRuby and TruffleRuby workflows.
- kettle-jem-template-20260726-002 - Generated version files now document their
  version namespace and constants, reducing warning-only YARD lint output.
- kettle-jem-template-20260726-003 - Coverage upload steps now treat Coveralls,
  QLTY, and Codecov as optional, so provider outages do not fail CI when local
  coverage thresholds still pass.
- kettle-jem-template-20260728-002 - Generated RuboCop configs now ignore the
  same `gemfiles/vendor/bundle` tree as `.gitignore`, so vendored dependency
  installs are not reported as project lint debt.
- kettle-jem-template-20260728-003 - Generated dep-heads workflows now run
  TruffleRuby jobs with current RubyGems and Bundler, avoiding setup failures
  before the test suite starts.
- kettle-jem-template-20260728-004 - Generated dep-heads workflows now use the
  setup-ruby Bundler install path for direct appraisal Gemfiles, avoiding rv
  lockfile parser failures on Git and path dependencies.
- kettle-jem-template-20260728-005 - VersionGem bootstrap now creates the
  missing canonical version spec when a project only has shim namespace version
  specs.
- kettle-jem-template-20260729-001 - Generated JRuby 9.4 workflows now use the
  legacy manual bundle install path, avoiding setup-time Bundler full-index
  failures against `gem.coop`.
- kettle-jem-template-20260730-001 - Gemspec package file enumeration now runs
  relative to the gemspec directory, so release package contents stay correct
  even when the gemspec is loaded from another working directory.
- kettle-jem-template-20260801-002 - Generated RSpec helpers now normalize
  managed configuration block bindings structurally, preventing mixed block
  parameter names from producing invalid configuration after a merge.
- kettle-jem-template-20260801-003 - Generated project metadata and
  documentation now normalize configured underscore hostnames to valid
  hyphenated hostnames.
- kettle-jem-template-20260801-004 - Generated organization README logos now
  use GitHub's stable organization avatar endpoint instead of assuming a
  matching Galtzo-hosted asset exists.
- kettle-jem-template-20260802-001 - Devcontainer JSON files now merge as JSONC,
  preserving comments and trailing commas during template updates.

## [2.0.25] - 2026-07-14

- TAG: [v2.0.25][2.0.25t]
- COVERAGE: 100.00% -- 558/558 lines in 15 files
- BRANCH COVERAGE: 97.89% -- 186/190 branches in 15 files
- 88.35% documented

### Added

- Added support for JRuby 10.1 and TruffleRuby 34.0.

### Changed

- Raised the `anonymous_loader` runtime dependency floor to `>= 0.1.3`.
- Raised the `auth-sanitizer` runtime dependency floor to `>= 0.2.3`.
- Retemplated generated project metadata, support documentation, CI workflows,
  binstubs, and development dependency floors with `kettle-jem` v7.0.0.

### Fixed

- Package configured license files in gem release file lists.

## [2.0.24] - 2026-06-18

- TAG: [v2.0.24][2.0.24t]
- COVERAGE: 100.00% -- 558/558 lines in 15 files
- BRANCH COVERAGE: 97.89% -- 186/190 branches in 15 files
- 88.35% documented

### Changed

- Raised the `anonymous_loader` runtime dependency floor to `>= 0.1.1`.
- Raised the `auth-sanitizer` runtime dependency floor to `>= 0.2.2` and
  switched isolated sanitizer loading to the released `anonymous_loader` gem,
  including local workspace wiring for the new runtime dependency.

### Fixed

- Fixed isolated `auth-sanitizer` loading when Bundler standalone setup makes
  `auth_sanitizer/loader.rb` available on `$LOAD_PATH` without adding
  `auth-sanitizer` to `Gem.loaded_specs` or `GEM_PATH`.

## [2.0.23] - 2026-06-13

- TAG: [v2.0.23][2.0.23t]
- COVERAGE: 100.00% -- 562/562 lines in 15 files
- BRANCH COVERAGE: 97.89% -- 186/190 branches in 15 files
- 88.35% documented

### Changed

- Upgraded to snaky_hash v2.0.6 by @pboling
- Refreshed generated GHA workflow action SHA pins by @pboling

### Fixed

- Addressed Reek code-quality checks with targeted cleanup and documented compatibility exclusions by @pboling
- Fixed deprecation warning from MultiXML by @robzolkos

- [gh!733][gh!733] - Fixed head appraisal dependency conflicts and Ruby 2.4 protocol-relative redirect handling by @pboling

[gh!733]: https://github.com/ruby-oauth/oauth2/pull/733

## [2.0.22] - 2026-06-07

- TAG: [v2.0.22][2.0.22t]
- COVERAGE: 100.00% -- 542/542 lines in 15 files
- BRANCH COVERAGE: 100.00% -- 180/180 branches in 15 files
- 88.35% documented

### Changed

- Raised generated development tooling floors to `kettle-dev` >= 2.1.1 and
  `version_gem` >= 1.1.11.
- Raised the runtime dependency floor for `snaky_hash` to `>= 2.0.5`.

### Security

- [GHSA-pp92-crg2-gfv9][GHSA-pp92-crg2-gfv9] Prevent protocol-relative redirect `Location` values from changing request authority, and strip `Authorization` headers from cross-origin redirects by @tonghuaroot and @pboling

[GHSA-pp92-crg2-gfv9]: https://github.com/ruby-oauth/oauth2/security/advisories/GHSA-pp92-crg2-gfv9

## [2.0.21] - 2026-06-06

- TAG: [v2.0.21][2.0.21t]
- COVERAGE: 100.00% -- 525/525 lines in 15 files
- BRANCH COVERAGE: 100.00% -- 174/174 branches in 15 files
- 88.35% documented

### Added

- [gh!730][gh!730] - Alternatives section to README by @jonathangrinstead
- Updates to alternatives section - by @pboling

[gh!730]: https://github.com/ruby-oauth/oauth2/pull/730

- Added conditional `appraisal2-rubocop` Appraisal root loading on modern Ruby
  so generated Appraisal gemfiles are normalized during generation - by @pboling

### Changed

- Raised generated `version_gem` dependency floor to `version_gem` >= 1.1.10 - by @pboling
- Raised the runtime dependency floor for `auth-sanitizer` to `>= 0.2.1` so
  OAuth2 consumers get hash and nested-attribute inspect redaction fixes plus
  downstream RBS duplicate-declaration fixes - by @pboling
- Refreshed generated package metadata, support documentation, CI workflows,
  and development dependency floors from the current kettle-jem template - by @pboling
- Documented the current per-version Ruby, JRuby, and TruffleRuby CI matrix in
  generated README badges and compatibility tables - by @pboling
- Removed the post-install message from the gemspec to keep installs quieter - by @pboling
- Refreshed generated README support badges so Ruby 2.3 is listed as
  supported but untested - by @pboling
- Refreshed generated project metadata from the current kettle-jem template - by @pboling
- Raised development tooling floors to `kettle-dev` >= 2.1.0 and
  `appraisal2` >= 3.1.1 for Appraisal2's split generate/install/update
  command semantics.
- Refreshed generated Appraisal and CI templates to appraisal2-rubocop 0.2.0 - by @pboling

### Removed

- Dropped the obsolete Ruby 2.3 Caboose workflow and its Hashie appraisal
  gemfiles; development tooling now requires Ruby 2.4 or newer, and Ruby 2.4
  coverage is already handled by the standard Ruby 2.4 workflow - by @pboling

### Fixed

- Updated CI workflow maintenance: QLTY uploads now use OIDC and harden-runner
  is pinned to v2.19.4 - by @pboling
- Replaced stale platform CI `rake magic` commands with portable spec commands - by @pboling
- Pinned `multi_xml` below 0.9 for TruffleRuby compatibility - by @pboling
- Marked EOL TruffleRuby 22.3, 23.0, and 23.1 CI as experimental because they can crash inside the interpreter during Bundler setup - by @pboling
- Improved gemspec version loading for older Rubies and isolated load-path
  contexts - by @pboling
- Constrained `json` in TruffleRuby and Ruby 3.2 appraisal bundles so generated
  CI dependency resolution remains compatible with those Ruby targets - by @pboling
- Pinned generated GitHub Actions `actions/checkout` steps to the peeled
  v6.0.3 commit SHA so OSSF Scorecard workflow verification accepts them - by @pboling
- Marked generated EOL TruffleRuby 22.3, 23.0, and 23.1 matrix entries
  experimental so native extension build failures do not fail the whole
  workflow - by @pboling
- Pinned `json` only for EOL TruffleRuby appraisal bundles, matching the
  default `json` gem shipped with each TruffleRuby release instead of
  constraining MRI Ruby appraisal bundles - by @pboling

## [2.0.20] - 2026-05-20

- TAG: [v2.0.20][2.0.20t]
- COVERAGE: 99.62% -- 525/527 lines in 15 files
- BRANCH COVERAGE: 98.88% -- 176/178 branches in 15 files
- 88.35% documented

### Added

- OAuth2::VERSION (Traditional Constant Location) - by @pboling

### Changed

- auth-sanitizer v0.1.3 - by @pboling

### Fixed

- [gh!721][gh!721] Load `auth-sanitizer` through an internal isolated loader so requiring `oauth2` does not add top-level `Auth` or `AuthSanitizer` constants that may collide with downstream applications by @pboling

### Security

[gh!721]: https://github.com/ruby-oauth/oauth2/pull/721

## [2.0.19] - 2026-05-15

- TAG: [v2.0.19][2.0.19t]
- COVERAGE: 100.00% -- 515/515 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 174/174 branches in 14 files
- 89.11% documented

### Added

- [gh!707][gh!707] Add `OAuth2.config[:filtered_label]` to configure the placeholder used for filtered sensitive values in inspected objects and debug logging output by @pboling
- [gh!707][gh!707] Add `OAuth2.config[:filtered_debug_keys]` to configure which key names have their values redacted from debug logging output by @pboling

### Changed

- [gh!707][gh!707] Make inspect-time and debug-log filters snapshot their configuration at initialization time rather than tracking later config changes by @pboling
- [gh!714][gh!714]Refactor sensitive-value filtering to use `auth-sanitizer` while preserving `OAuth2::FilteredAttributes` as a permanent API alias by @pboling

### Removed

- Remove the internal `OAuth2::ThingFilter` and `OAuth2::SanitizedLogger` implementations now provided by `auth-sanitizer` by @pboling

### Security

- [gh!707][gh!707] Redact sensitive values from debug logging output, including Authorization headers and common token/secret fields in headers, query strings, form bodies, and JSON payloads by @pboling
  - NOTE: debug logging has always been, and remains, opt-in. It is turned off by default.

[gh!707]: https://github.com/ruby-oauth/oauth2/pull/707
[gh!714]: https://github.com/ruby-oauth/oauth2/pull/714

## [2.0.18] - 2025-11-08

- TAG: [v2.0.18][2.0.18t]
- COVERAGE: 100.00% -- 526/526 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 178/178 branches in 14 files
- 90.48% documented

### Added

- [gh!683][gh!683], [gh!684][gh!684] - Improve documentation by @pboling
- [gh!686][gh!686]- Add Incident Response Plan by @pboling
- [gh!687][gh!687]- Add Threat Model by @pboling

### Changed

- [gh!685][gh!685] - upgrade kettle-dev v1.1.24 by @pboling
- upgrade kettle-dev v1.1.52 by @pboling
  - Add open collective donors to README

### Fixed

- [gh!690][gh!690], [gh!691][gh!691], [gh!692][gh!692] - Add yard-fence
  - handle braces within code fences in markdown properly by @pboling

[gh!683]: https://github.com/ruby-oauth/oauth2/pull/683
[gh!684]: https://github.com/ruby-oauth/oauth2/pull/684
[gh!685]: https://github.com/ruby-oauth/oauth2/pull/685
[gh!686]: https://github.com/ruby-oauth/oauth2/pull/686
[gh!687]: https://github.com/ruby-oauth/oauth2/pull/687
[gh!690]: https://github.com/ruby-oauth/oauth2/pull/690
[gh!691]: https://github.com/ruby-oauth/oauth2/pull/691
[gh!692]: https://github.com/ruby-oauth/oauth2/pull/692

## [2.0.17] - 2025-09-15

- TAG: [v2.0.17][2.0.17t]
- COVERAGE: 100.00% -- 526/526 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 178/178 branches in 14 files
- 90.48% documented

### Added

- [gh!682][gh!682] - AccessToken: support Hash-based verb-dependent token transmission mode (e.g., `{get: :query, post: :header}`)

[gh!682]: https://github.com/ruby-oauth/oauth2/pull/682

## [2.0.16] - 2025-09-14

- TAG: [v2.0.16][2.0.16t]
- COVERAGE: 100.00% -- 520/520 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 176/176 branches in 14 files
- 90.48% documented

### Added

- [gh!680][gh!680] - E2E example using mock test server added in v2.0.11 by @pboling
  - mock-oauth2-server upgraded to v2.3.0
    - https://github.com/navikt/mock-oauth2-server
  - `docker compose -f docker-compose-ssl.yml up -d --wait`
  - `ruby examples/e2e.rb`
  - `docker compose -f docker-compose-ssl.yml down`
  - mock server readiness wait is 90s
  - override via E2E_WAIT_TIMEOUT
- [gh!676][gh!676], [gh!679][gh!679] - Apache SkyWalking Eyes dependency license check by @pboling

### Changed

- [gh!678][gh!678] - Many improvements to make CI more resilient (past/future proof) by @pboling
- [gh!681][gh!681] - Upgrade to kettle-dev v1.1.19

[gh!676]: https://github.com/ruby-oauth/oauth2/pull/676
[gh!678]: https://github.com/ruby-oauth/oauth2/pull/678
[gh!679]: https://github.com/ruby-oauth/oauth2/pull/679
[gh!680]: https://github.com/ruby-oauth/oauth2/pull/680
[gh!681]: https://github.com/ruby-oauth/oauth2/pull/681

## [2.0.15] - 2025-09-08

- TAG: [v2.0.15][2.0.15t]
- COVERAGE: 100.00% -- 519/519 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 174/174 branches in 14 files
- 90.48% documented

### Added

- [gh!671][gh!671] - Complete documentation example for Instagram by @pboling
- .env.local.example for contributor happiness
- note lack of builds for JRuby 9.2, 9.3 & Truffleruby 22.3, 23.0
  - [actions/runner - issues/2347][GHA-continue-on-error-ui]
  - [community/discussions/15452][GHA-allow-failure]
- [gh!670][gh!670] - AccessToken: verb-dependent token transmission mode by @mrj
  - e.g., Instagram GET=:query, POST/DELETE=:header

### Changed

- [gh!669][gh!669] - Upgrade to kettle-dev v1.1.9 by @pboling

### Fixed

- Remove accidentally duplicated lines, and fix typos in CHANGELOG.md
- point badge to the correct workflow for Ruby 2.3 (caboose.yml)

[gh!669]: https://github.com/ruby-oauth/oauth2/pull/669
[gh!670]: https://github.com/ruby-oauth/oauth2/pull/670
[gh!671]: https://github.com/ruby-oauth/oauth2/pull/671
[GHA-continue-on-error-ui]: https://github.com/actions/runner/issues/2347
[GHA-allow-failure]: https://github.com/orgs/community/discussions/15452

## [2.0.14] - 2025-08-31

- TAG: [v2.0.14][2.0.14t]
- COVERAGE: 100.00% -- 519/519 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 174/174 branches in 14 files
- 90.48% documented

### Added

- improved documentation by @pboling
- [gh!665][gh!665] - Document Mutual TLS (mTLS) usage with example in README (connection_opts.ssl client_cert/client_key and auth_scheme: :tls_client_auth) by @pboling
- [gh!666][gh!666] - Document usage of flat query params using Faraday::FlatParamsEncoder, with example URI, in README by @pboling
  - Spec: verify flat params are preserved with Faraday::FlatParamsEncoder (skips on Faraday without FlatParamsEncoder)
- [gh!662][gh!662] - documentation notes in code comments and README highlighting OAuth 2.1 differences, with references, by @pboling
  - PKCE required for auth code,
  - exact redirect URI match,
  - implicit/password grants omitted,
  - avoid bearer tokens in query,
  - refresh token guidance for public clients,
  - simplified client definitions
- [gh!663][gh!663] - document how to implement an OIDC client with this gem in OIDC.md by @pboling
  - also, list libraries built on top of the oauth2 gem that implement OIDC
- [gh!664][gh!664] - README: Add example for JHipster UAA (Spring Cloud) password grant, converted from Postman/Net::HTTP by @pboling

[gh!662]: https://github.com/ruby-oauth/oauth2/pull/662
[gh!663]: https://github.com/ruby-oauth/oauth2/pull/663
[gh!664]: https://github.com/ruby-oauth/oauth2/pull/664
[gh!665]: https://github.com/ruby-oauth/oauth2/pull/665
[gh!666]: https://github.com/ruby-oauth/oauth2/pull/666

## [2.0.13] - 2025-08-30

- TAG: [v2.0.13][2.0.13t]
- COVERAGE: 100.00% -- 519/519 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 174/174 branches in 14 files
- 90.48% documented

### Added

- [gh!656][gh!656] - Support revocation with URL-encoded parameters
- [gh!660][gh!660] - Inline yard documentation by @pboling
- [gh!660][gh!660] - Complete RBS types documentation by @pboling
- [gh!660][gh!660]- (more) Comprehensive documentation / examples by @pboling
- [gh!657][gh!657] - Updated documentation for org-rename by @pboling
- More funding links by @Aboling0
- Documentation: Added docs/OIDC.md with OIDC 1.0 overview, example, and references

### Changed

- Upgrade Code of Conduct to Contributor Covenant 2.1 by @pboling
- [gh!660][gh!660] - Shrink post-install message by 4 lines by @pboling

### Fixed

- [gh!660][gh!660] - Links in README (including link to HEAD documentation) by @pboling

[gh!660]: https://github.com/ruby-oauth/oauth2/pull/660
[gh!657]: https://github.com/ruby-oauth/oauth2/pull/657
[gh!656]: https://github.com/ruby-oauth/oauth2/pull/656

## [2.0.12] - 2025-05-31

- TAG: [v2.0.12][2.0.12t]
- Line Coverage: 100.0% (520 / 520)
- Branch Coverage: 100.0% (174 / 174)
- 80.00% documented

### Added

- [gh!652][gh!652] - Support IETF rfc7515 JSON Web Signature - JWS by @mridang
    - Support JWT `kid` for key discovery and management
- More Documentation by @pboling
    - Documented Serialization Extensions
    - Added Gatzo.com FLOSS logo by @Aboling0, CC BY-SA 4.0
- Documentation site @ https://oauth2.galtzo.com now complete

### Changed

- Updates to gemspec (email, funding url, post install message)

### Fixed

- Documentation Typos by @pboling

[gh!652]: https://github.com/ruby-oauth/oauth2/pull/652

## [2.0.11] - 2025-05-23

- TAG: [v2.0.11][2.0.11t]
- COVERAGE: 100.00% -- 518/518 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 172/172 branches in 14 files
- 80.00% documented

### Added

- [gh!651](https://github.com/ruby-oauth/oauth2/pull/651) - `:snaky_hash_klass` option (@pboling)
- More documentation
- Codeberg as ethical mirror (@pboling)
    - https://codeberg.org/ruby-oauth/oauth2
- Don't check for cert if SKIP_GEM_SIGNING is set (@pboling)
- All runtime deps, including oauth-xx sibling gems, are now tested against HEAD (@pboling)
- All runtime deps, including ruby-oauth sibling gems, are now tested against HEAD (@pboling)
- YARD config, GFM compatible with relative file links (@pboling)
- Documentation site on GitHub Pages (@pboling)
    - [oauth2.galtzo.com](https://oauth2.galtzo.com)
- [!649](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/649) - Test compatibility with all key minor versions of Hashie v0, v1, v2, v3, v4, v5, HEAD (@pboling)
- [gh!651](https://github.com/ruby-oauth/oauth2/pull/651) - Mock OAuth2 server for testing (@pboling)
    - https://github.com/navikt/mock-oauth2-server

### Changed

- [gh!651](https://github.com/ruby-oauth/oauth2/pull/651) - Upgraded to snaky_hash v2.0.3 (@pboling)
    - Provides solution for serialization issues
- Updated `spec.homepage_uri` in gemspec to GitHub Pages YARD documentation site (@pboling)

### Fixed

- [gh!650](https://github.com/ruby-oauth/oauth2/pull/650) - Regression in return type of `OAuth2::Response#parsed` (@pboling)
- Incorrect documentation related to silencing warnings (@pboling)

## [2.0.10] - 2025-05-17

- TAG: [v2.0.10][2.0.10t]
- COVERAGE: 100.00% -- 518/518 lines in 14 files
- BRANCH COVERAGE: 100.00% -- 170/170 branches in 14 files
- 79.05% documented

### Added

- [gh!632](https://github.com/ruby-oauth/oauth2/pull/632) - Added `funding.yml` (@Aboling0)
- [!635](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/635) - Added `.gitlab-ci.yml` (@jessieay)
- [#638](https://gitlab.com/ruby-oauth/oauth2/-/issues/638) - Documentation of support for **ILO Fundamental Principles of Rights at Work** (@pboling)
- [!642](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/642) - 20-year certificate for signing gem releases, expires 2045-04-29 (@pboling)
    - Gemspec metadata
        - funding_uri
        - news_uri
        - mailing_list_uri
    - SHA256 and SHA512 Checksums for release
- [!643](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/643) - Add `token_name` option (@pboling)
    - Specify the parameter name that identifies the access token
- [!645](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/645) - Add `OAuth2::OAUTH_DEBUG` constant, based on `ENV["OAUTH_DEBUG"] (@pboling)
- [!646](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/646) - Add `OAuth2.config.silence_extra_tokens_warning`, default: false (@pboling)
- [!647](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/647) - Add IETF RFC 7009 Token Revocation compliant (@pboling)
    - `OAuth2::Client#revoke_token`
    - `OAuth2::AccessToken#revoke`
    - See: https://datatracker.ietf.org/doc/html/rfc7009
- [gh!644](https://github.com/ruby-oauth/oauth2/pull/644), [gh!645](https://github.com/ruby-oauth/oauth2/pull/645) - Added CITATION.cff (@Aboling0)
- [!648](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/648) - Improved documentation (@pboling)

### Changed

- Default value of `OAuth2.config.silence_extra_tokens_warning` was `false`, now `true` (@pboling)
- Gem releases are now cryptographically signed, with a 20-year cert (@pboling)
    - Allow linux distros to build release without signing, as their package managers sign independently
- [!647](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/647) - `OAuth2::AccessToken#refresh` now supports block param pass through (@pboling)
- [!647](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/647) - `OAuth2.config` is no longer writable (@pboling)
- [!647](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/647) - Errors raised by `OAuth2::AccessToken` are now always `OAuth2::Error` and have better metadata (@pboling)

### Fixed

- [#95](https://gitlab.com/ruby-oauth/oauth2/-/issues/95) - restoring an access token via `AccessToken#from_hash` (@pboling)
    - This was a 13 year old bug report. 😘
- [#619](https://gitlab.com/ruby-oauth/oauth2/-/issues/619) - Internal options (like `snaky`, `raise_errors`, and `parse`) are no longer included in request (@pboling)
- [!633](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/633) - Spaces will now be encoded as `%20` instead of `+` (@nov.matake)
- [!634](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/634) - `CHANGELOG.md` documentation fix (@skuwa229)
- [!638](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/638) - fix `expired?` when `expires_in` is `0` (@disep)
- [!639](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/639) - Only instantiate `OAuth2::Error` if `raise_errors` option is `true` (@glytch2)
- [#639](https://gitlab.com/ruby-oauth/oauth2/-/issues/639) - `AccessToken#to_hash` is now serializable, just a regular Hash (@pboling)
- [!640](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/640) - `README.md` documentation fix (@martinezcoder)
- [!641](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/641) - Do not include sensitive information in the `inspect` (@manuelvanrijn)
- [#641](https://gitlab.com/ruby-oauth/oauth2/-/issues/641) - Made default JSON response parser more resilient (@pboling)
- [#645](https://gitlab.com/ruby-oauth/oauth2/-/issues/645) - Response no longer becomes a snaky hash (@pboling)
- [gh!646](https://github.com/ruby-oauth/oauth2/pull/646) - Change `require` to `require_relative` (improve performance) (@Aboling0)

## [2.0.9] - 2022-09-16

- TAG: [v2.0.9][2.0.9t]

### Added

- More specs (@pboling)

### Changed

- Complete migration to main branch as default (@pboling)
- Complete migration to Gitlab, updating all links, and references in VCS-managed files (@pboling)

## [2.0.8] - 2022-09-01

- TAG: [v2.0.8][2.0.8t]

### Changed

- [!630](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/630) - Extract snaky_hash to external dependency (@pboling)

### Added

- [!631](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/631) - New global configuration option OAuth2.config.silence_extra_tokens_warning (default: false) fixes [#628](https://gitlab.com/ruby-oauth/oauth2/-/issues/628)

## [2.0.7] - 2022-08-22

- TAG: [v2.0.7][2.0.7t]

### Added

- [!629](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/629) - Allow POST of JSON to get token (@pboling, @terracatta)

### Fixed

- [!626](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/626) - Fixes a regression in 2.0.6. Will now prefer the key order from the lookup, not the hash keys (@rickselby)
    - Note: This fixes compatibility with `omniauth-oauth2` and AWS
- [!625](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/625) - Fixes the printed version in the post install message (@hasghari)

## [2.0.6] - 2022-07-13

- TAG: [v2.0.6][2.0.6t]

### Fixed

- [!624](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/624) - Fixes a [regression](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/623) in v2.0.5, where an error would be raised in refresh_token flows due to (legitimate) lack of access_token (@pboling)

## [2.0.5] - 2022-07-07

- TAG: [v2.0.5][2.0.5t]

### Fixed

- [!620](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/620) - Documentation improvements, to help with upgrading (@swanson)
- [!621](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/621) - Fixed [#528](https://gitlab.com/ruby-oauth/oauth2/-/issues/528) and [#619](https://gitlab.com/ruby-oauth/oauth2/-/issues/619) (@pboling)
    - All data in responses is now returned, with the access token removed and set as `token`
        - `refresh_token` is no longer dropped
        - **BREAKING**: Microsoft's `id_token` is no longer left as `access_token['id_token']`, but moved to the standard `access_token.token` that all other strategies use
    - Remove `parse` and `snaky` from options so they don't get included in response
    - There is now 100% test coverage, for lines _and_ branches, and it will stay that way.

## [2.0.4] - 2022-07-01

- TAG: [v2.0.4][2.0.4t]

### Fixed

- [!618](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/618) - In some scenarios the `snaky` option default value was not applied (@pboling)

## [2.0.3] - 2022-06-28

- TAG: [v2.0.3][2.0.3t]

### Added

- [!611](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/611) - Proper deprecation warnings for `extract_access_token` argument (@pboling)
- [!612](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/612) - Add `snaky: false` option to skip conversion to `OAuth2::SnakyHash` (default: true) (@pboling)

### Fixed

- [!608](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/608) - Wrap `Faraday::TimeoutError` in `OAuth2::TimeoutError` (@nbibler)
- [!615](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/615) - Fix support for requests with blocks, see `Faraday::Connection#run_request` (@pboling)

## [2.0.2] - 2022-06-24

- TAG: [v2.0.2][2.0.2t]

### Fixed

- [!604](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/604) - Wrap `Faraday::TimeoutError` in `OAuth2::TimeoutError` (@stanhu)
- [!606](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/606) - Ruby 2.7 deprecation warning fix: Move `access_token_class` parameter into `Client` constructor (@stanhu)
- [!607](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/607) - CHANGELOG correction, reference to `OAuth2::ConnectionError` (@zavan)

## [2.0.1] - 2022-06-22

- TAG: [v2.0.1][2.0.1t]

### Added

- Documentation improvements (@pboling)
- Increased test coverage to 99% (@pboling)

## [2.0.0] - 2022-06-21

- TAG: [v2.0.0][2.0.0t]

### Added

- [!158](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/158), [!344](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/344) - Optionally pass raw response to parsers (@niels)
- [!190](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/190), [!332](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/332), [!334](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/334), [!335](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/335), [!360](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/360), [!426](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/426), [!427](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/427), [!461](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/461) - Documentation (@josephpage, @pboling, @meganemura, @joshRpowell, @elliotcm)
- [!220](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/220) - Support IETF rfc7523 JWT Bearer Tokens Draft 04+ (@jhmoore)
- [!298](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/298) - Set the response object on the access token on Client#get_token for debugging (@cpetschnig)
- [!305](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/305) - Option: `OAuth2::Client#get_token` - `:access_token_class` (`AccessToken`); user specified class to use for all calls to `get_token` (@styd)
- [!346](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/571) - Modern gem structure (@pboling)
- [!351](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/351) - Support Jruby 9k (@pboling)
- [!362](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/362) - Support SemVer release version scheme (@pboling)
- [!363](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/363) - New method `OAuth2::AccessToken#refresh!` same as old `refresh`, with backwards compatibility alias (@pboling)
- [!364](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/364) - Support `application/hal+json` format (@pboling)
- [!365](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/365) - Support `application/vnd.collection+json` format (@pboling)
- [!376](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/376) - _Documentation_: Example / Test for Google 2-legged JWT (@jhmoore)
- [!381](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/381) - Spec for extra header params on client credentials (@nikz)
- [!394](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/394) - Option: `OAuth2::AccessToken#initialize` - `:expires_latency` (`nil`); number of seconds by which AccessToken validity will be reduced to offset latency (@klippx)
- [!412](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/412) - Support `application/vdn.api+json` format (from jsonapi.org) (@david-christensen)
- [!413](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/413) - _Documentation_: License scan and report (@meganemura)
- [!442](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/442) - Option: `OAuth2::Client#initialize` - `:logger` (`::Logger.new($stdout)`) logger to use when OAUTH_DEBUG is enabled (for parity with `1-4-stable` branch) (@rthbound)
- [!494](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/494) - Support [OIDC 1.0 Private Key JWT](https://openid.net/specs/openid-connect-core-1_0.html#ClientAuthentication); based on the OAuth JWT assertion specification [(RFC 7523)](https://tools.ietf.org/html/rfc7523) (@SteveyblamWork)
- [!549](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/549) - Wrap `Faraday::ConnectionFailed` in `OAuth2::ConnectionError` (@nikkypx)
- [!550](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/550) - Raise error if location header not present when redirecting (@stanhu)
- [!552](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/552) - Add missing `version.rb` require (@ahorek)
- [!553](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/553) - Support `application/problem+json` format (@janz93)
- [!560](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/560) - Support IETF rfc6749, section 2.3.1 - don't set auth params when `nil` (@bouk)
- [!571](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/571) - Support Ruby 3.1 (@pboling)
- [!575](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/575) - Support IETF rfc7231, section 7.1.2 - relative location in redirect (@pboling)
- [!581](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/581) - _Documentation_: of breaking changes (@pboling)

### Changed

- [!191](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/191) - **BREAKING**: Token is expired if `expired_at` time is `now` (@davestevens)
- [!312](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/312) - **BREAKING**: Set `:basic_auth` as default for `:auth_scheme` instead of `:request_body`. This was default behavior before 1.3.0. (@tetsuya, @wy193777)
- [!317](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/317) - _Dependency_: Upgrade `jwt` to 2.x.x (@travisofthenorth)
- [!338](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/338) - _Dependency_: Switch from `Rack::Utils.escape` to `CGI.escape` (@josephpage)
- [!339](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/339), [!368](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/368), [!424](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/424), [!479](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/479), [!493](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/493), [!539](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/539), [!542](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/542), [!553](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/553) - CI Updates, code coverage, linting, spelling, type fixes, New VERSION constant (@pboling, @josephpage, @ahorek)
- [!410](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/410) - **BREAKING**: Removed the ability to call .error from an OAuth2::Response object (@jhmoore)
- [!414](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/414) - Use Base64.strict_encode64 instead of custom internal logic (@meganemura)
- [!469](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/469) - **BREAKING**: Default value for option `OAuth2::Client` - `:authorize_url` removed leading slash to work with relative paths by default (`'oauth/authorize'`) (@ghost)
- [!469](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/469) - **BREAKING**: Default value for option `OAuth2::Client` - `:token_url` removed leading slash to work with relative paths by default (`'oauth/token'`) (@ghost)
- [!507](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/507), [!575](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/575) - **BREAKING**: Transform keys to snake case, always, by default (ultimately via `rash_alt` gem)
    - Original keys will still work as previously, in most scenarios, thanks to `rash_alt` gem.
    - However, this is a _breaking_ change if you rely on `response.parsed.to_h`, as the keys in the result will be snake case.
    - As of version 2.0.4 you can turn key transformation off with the `snaky: false` option.
- [!576](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/576) - **BREAKING**: Stop rescuing parsing errors (@pboling)
- [!591](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/576) - _DEPRECATION_: `OAuth2::Client` - `:extract_access_token` option is deprecated

### Fixed

- [!158](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/158), [!344](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/344) - Handling of errors when using `omniauth-facebook` (@niels)
- [!294](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/294) - Fix: "Unexpected middleware set" issue with Faraday when `OAUTH_DEBUG=true` (@spectator, @gafrom)
- [!300](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/300) - _Documentation_: `Oauth2::Error` - Error codes are strings, not symbols (@NobodysNightmare)
- [!318](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/318), [!326](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/326), [!343](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/343), [!347](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/347), [!397](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/397), [!464](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/464), [!561](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/561), [!565](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/565) - _Dependency_: Support all versions of `faraday` (see [gemfiles/README.md][gemfiles/readme] for compatibility matrix with Ruby engines & versions) (@pboling, @raimondasv, @zacharywelch, @Fudoshiki, @ryogift, @sj26, @jdelStrother)
- [!322](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/322), [!331](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/331), [!337](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/337), [!361](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/361), [!371](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/371), [!377](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/377), [!383](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/383), [!392](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/392), [!395](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/395), [!400](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/400), [!401](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/401), [!403](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/403), [!415](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/415), [!567](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/567) - Updated Rubocop, Rubocop plugins and improved code style (@pboling, @bquorning, @lautis, @spectator)
- [!328](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/328) - _Documentation_: Homepage URL is SSL (@amatsuda)
- [!339](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/339), [!479](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/479) - Update testing infrastructure for all supported Rubies (@pboling and @josephpage)
- [!366](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/366) - **Security**: Fix logging to `$stdout` of request and response bodies via Faraday's logger and `ENV["OAUTH_DEBUG"] == 'true'` (@pboling)
- [!380](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/380) - Fix: Stop attempting to encode non-encodable objects in `Oauth2::Error` (@jhmoore)
- [!399](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/399) - Fix: Stop duplicating `redirect_uri` in `get_token` (@markus)
- [!410](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/410) - Fix: `SystemStackError` caused by circular reference between Error and Response classes (@jhmoore)
- [!460](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/460) - Fix: Stop throwing errors when `raise_errors` is set to `false`; analog of [!524](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/524) for `1-4-stable` branch (@joaolrpaulo)
- [!472](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/472) - **Security**: Add checks to enforce `client_secret` is *never* passed in authorize_url query params for `implicit` and `auth_code` grant types (@dfockler)
- [!482](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/482) - _Documentation_: Update last of `intridea` links to `ruby-oauth` (@pboling)
- [!536](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/536) - **Security**: Compatibility with more (and recent) Ruby OpenSSL versions, Github Actions, Rubocop updated, analogous to [!535](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/535) on `1-4-stable` branch (@pboling)
- [!595](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/595) - Graceful handling of empty responses from `Client#get_token`, respecting `:raise_errors` config (@stanhu)
- [!596](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/596) - Consistency between `AccessToken#refresh` and `Client#get_token` named arguments (@stanhu)
- [!598](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/598) - Fix unparseable data not raised as error in `Client#get_token`, respecting `:raise_errors` config (@stanhu)

### Removed

- [!341](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/341) - Remove Rdoc & Jeweler related files (@josephpage)
- [!342](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/342) - **BREAKING**: Dropped support for Ruby 1.8 (@josephpage)
- [!539](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/539) - Remove reliance on globally included OAuth2 in tests, analog of [!538](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/538) for 1-4-stable (@anderscarling)
- [!566](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/566) - _Dependency_: Removed `wwtd` (@bquorning)
- [!589](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/589), [!593](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/593) - Remove support for expired MAC token draft spec (@stanhu)
- [!590](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/590) - _Dependency_: Removed `multi_json` (@stanhu)

## [1.4.11] - 2022-09-16

- TAG: [v1.4.11][1.4.11t]
- Complete migration to main branch as default (@pboling)
- Complete migration to Gitlab, updating all links, and references in VCS-managed files (@pboling)

## [1.4.10] - 2022-07-01

- TAG: [v1.4.10][1.4.10t]
- FIPS Compatibility [!587](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/587) (@akostadinov)

## [1.4.9] - 2022-02-20

- TAG: [v1.4.9][1.4.9t]
- Fixes compatibility with Faraday v2 [572](https://gitlab.com/ruby-oauth/oauth2/-/issues/572)
- Includes supported versions of Faraday in test matrix:
    - Faraday ~> 2.2.0 with Ruby >= 2.6
    - Faraday ~> 1.10 with Ruby >= 2.4
    - Faraday ~> 0.17.3 with Ruby >= 1.9
- Add Windows and MacOS to test matrix

## [1.4.8] - 2022-02-18

- TAG: [v1.4.8][1.4.8t]
- MFA is now required to push new gem versions (@pboling)
- README overhaul w/ new Ruby Version and Engine compatibility policies (@pboling)
- [!569](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/569) Backport fixes ([!561](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/561) by @ryogift), and add more fixes, to allow faraday 1.x and 2.x (@jrochkind)
- Improve Code Coverage tracking (Coveralls, CodeCov, CodeClimate), and enable branch coverage (@pboling)
- Add CodeQL, Security Policy, Funding info (@pboling)
- Added Ruby 3.1, jruby, jruby-head, truffleruby, truffleruby-head to build matrix (@pboling)
- [!543](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/543) - Support for more modern Open SSL libraries (@pboling)

## [1.4.7] - 2021-03-19

- TAG: [v1.4.7][1.4.7t]
- [!541](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/541) - Backport fix to expires_at handling [!533](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/533) to 1-4-stable branch. (@dobon)

## [1.4.6] - 2021-03-19

- TAG: [v1.4.6][1.4.6t]
- [!540](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/540) - Add VERSION constant (@pboling)
- [!537](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/537) - Fix crash in OAuth2::Client#get_token (@anderscarling)
- [!538](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/538) - Remove reliance on globally included OAuth2 in tests, analogous to [!539](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/539) on main branch (@anderscarling)

## [1.4.5] - 2021-03-18

- TAG: [v1.4.5][1.4.5t]
- [!535](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/535) - Compatibility with range of supported Ruby OpenSSL versions, Rubocop updates, Github Actions, analogous to [!536](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/536) on main branch (@pboling)
- [!518](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/518) - Add extract_access_token option to OAuth2::Client (@jonspalmer)
- [!507](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/507) - Fix camel case content type, response keys (@anvox)
- [!500](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/500) - Fix YARD documentation formatting (@olleolleolle)

## [1.4.4] - 2020-02-12

- TAG: [v1.4.4][1.4.4t]
- [!408](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/408) - Fixed expires_at for formatted time (@Lomey)

## [1.4.3] - 2020-01-29

- TAG: [v1.4.3][1.4.3t]
- [!483](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/483) - add project metadata to gemspec (@orien)
- [!495](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/495) - support additional types of access token requests (@SteveyblamFreeagent, @thomcorley, @dgholz)
    - Adds support for private_key_jwt and tls_client_auth
- [!433](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/433) - allow field names with square brackets and numbers in params (@asm256)

## [1.4.2] - 2019-10-01

- TAG: [v1.4.2][1.4.2t]
- [!478](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/478) - support latest version of faraday & fix build (@pboling)
    - Officially support Ruby 2.6 and truffleruby

## [1.4.1] - 2018-10-13

- TAG: [v1.4.1][1.4.1t]
- [!417](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/417) - update jwt dependency (@thewoolleyman)
- [!419](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/419) - remove rubocop dependency (temporary, added back in [!423](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/423)) (@pboling)
- [!418](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/418) - update faraday dependency (@pboling)
- [!420](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/420) - update [oauth2.gemspec](https://gitlab.com/ruby-oauth/oauth2/-/blob/1-4-stable/oauth2.gemspec) (@pboling)
- [!421](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/421) - fix [CHANGELOG.md](https://gitlab.com/ruby-oauth/oauth2/-/blob/1-4-stable/CHANGELOG.md) for previous releases (@pboling)
- [!422](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/422) - update [LICENSE](https://gitlab.com/ruby-oauth/oauth2/-/blob/1-4-stable/LICENSE) and [README.md](https://gitlab.com/ruby-oauth/oauth2/-/blob/1-4-stable/README.md) (@pboling)
- [!423](https://gitlab.com/ruby-oauth/oauth2/-/merge_requests/423) - update [builds](https://travis-ci.org/ruby-oauth/oauth2/builds), [Rakefile](https://gitlab.com/ruby-oauth/oauth2/-/blob/1-4-stable/Rakefile) (@pboling)
    - officially document supported Rubies
        * Ruby 1.9.3
        * Ruby 2.0.0
        * Ruby 2.1
        * Ruby 2.2
        * [JRuby 1.7][jruby-1.7] (targets MRI v1.9)
        * [JRuby 9.0][jruby-9.0] (targets MRI v2.0)
        * Ruby 2.3
        * Ruby 2.4
        * Ruby 2.5
        * [JRuby 9.1][jruby-9.1] (targets MRI v2.3)
        * [JRuby 9.2][jruby-9.2] (targets MRI v2.5)

[jruby-1.7]: https://www.jruby.org/2017/05/11/jruby-1-7-27.html
[jruby-9.0]: https://www.jruby.org/2016/01/26/jruby-9-0-5-0.html
[jruby-9.1]: https://www.jruby.org/2017/05/16/jruby-9-1-9-0.html
[jruby-9.2]: https://www.jruby.org/2018/05/24/jruby-9-2-0-0.html

## [1.4.0] - 2017-06-09

- TAG: [v1.4.0][1.4.0t]
- Drop Ruby 1.8.7 support (@sferik)
- Fix some RuboCop offenses (@sferik)
- _Dependency_: Remove Yardstick (@sferik)
- _Dependency_: Upgrade Faraday to 0.12 (@sferik)

## [1.3.1] - 2017-03-03

- TAG: [v1.3.1][1.3.1t]
- Add support for Ruby 2.4.0 (@pschambacher)
- _Dependency_: Upgrade Faraday to Faraday 0.11 (@mcfiredrill, @rhymes, @pschambacher)

## [1.3.0] - 2016-12-28

- TAG: [v1.3.0][1.3.0t]
- Add support for header-based authentication to the `Client` so it can be used across the library (@bjeanes)
- Default to header-based authentication when getting a token from an authorisation code (@maletor)
- **Breaking**: Allow an `auth_scheme` (`:basic_auth` or `:request_body`) to be set on the client, defaulting to `:request_body` to maintain backwards compatibility (@maletor, @bjeanes)
- Handle `redirect_uri` according to the OAuth 2 spec, so it is passed on redirect and at the point of token exchange (@bjeanes)
- Refactor handling of encoding of error responses (@urkle)
- Avoid instantiating an `Error` if there is no error to raise (@urkle)
- Add support for Faraday 0.10 (@rhymes)

## [1.2.0] - 2016-07-01

- TAG: [v1.2.0][1.2.0t]
- Properly handle encoding of error responses (so we don't blow up, for example, when Google's response includes a ∞) (@Motoshi-Nishihira)
- Make a copy of the options hash in `AccessToken#from_hash` to avoid accidental mutations (@Linuus)
- Use `raise` rather than `fail` to throw exceptions (@sferik)

## [1.1.0] - 2016-01-30

- TAG: [v1.1.0][1.1.0t]
- Various refactors (eliminating `Hash#merge!` usage in `AccessToken#refresh!`, use `yield` instead of `#call`, freezing mutable objects in constants, replacing constants with class variables) (@sferik)
- Add support for Rack 2, and bump various other dependencies (@sferik)

## [1.0.0] - 2014-07-09

- TAG: [v1.0.0][1.0.0t]

### Added

- Add an implementation of the MAC token spec.

### Fixed

- Fix Base64.strict_encode64 incompatibility with Ruby 1.8.7.

## [0.5.0] - 2011-07-29

- TAG: [v0.5.0][0.5.0t]

### Changed

- *breaking* `oauth_token` renamed to `oauth_bearer`.
- *breaking* `authorize_path` Client option renamed to `authorize_url`.
- *breaking* `access_token_path` Client option renamed to `token_url`.
- *breaking* `access_token_method` Client option renamed to `token_method`.
- *breaking* `web_server` renamed to `auth_code`.

## [0.4.1] - 2011-04-20

- TAG: [v0.4.1][0.4.1t]

## [0.4.0] - 2011-04-20

- TAG: [v0.4.0][0.4.0t]

## [0.3.0] - 2011-04-08

- TAG: [v0.3.0][0.3.0t]

## [0.2.0] - 2011-04-01

- TAG: [v0.2.0][0.2.0t]

## [0.1.1] - 2011-01-12

- TAG: [v0.1.1][0.1.1t]

## [0.1.0] - 2010-10-13

- TAG: [v0.1.0][0.1.0t]

## [0.0.13] - 2010-08-17

- TAG: [v0.0.13][0.0.13t]

## [0.0.12] - 2010-08-17

- TAG: [v0.0.12][0.0.12t]

## [0.0.11] - 2010-08-17

- TAG: [v0.0.11][0.0.11t]

## [0.0.10] - 2010-06-19

- TAG: [v0.0.10][0.0.10t]

## [0.0.9] - 2010-06-18

- TAG: [v0.0.9][0.0.9t]

## [0.0.8] - 2010-04-27

- TAG: [v0.0.8][0.0.8t]

## [0.0.7] - 2010-04-27

- TAG: [v0.0.7][0.0.7t]

## [0.0.6] - 2010-04-25

- TAG: [v0.0.6][0.0.6t]

## [0.0.5] - 2010-04-23

- TAG: [v0.0.5][0.0.5t]

## [0.0.4] - 2010-04-22

- TAG: [v0.0.4][0.0.4t]

## [0.0.3] - 2010-04-22

- TAG: [v0.0.3][0.0.3t]

## [0.0.2] - 2010-04-22

- TAG: [v0.0.2][0.0.2t]

## [0.0.1] - 2010-04-22

- TAG: [v0.0.1][0.0.1t]

[gemfiles/readme]: gemfiles/README.md

[Unreleased]: https://github.com/ruby-oauth/oauth2/compare/v2.1.0...HEAD
[2.1.0]: https://github.com/ruby-oauth/oauth2/compare/v2.0.26...v2.1.0
[2.1.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.1.0
[2.0.26]: https://github.com/ruby-oauth/oauth2/compare/v2.0.25...v2.0.26
[2.0.26t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.26
[2.0.25]: https://github.com/ruby-oauth/oauth2/compare/v2.0.24...v2.0.25
[2.0.25t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.25
[2.0.24]: https://github.com/ruby-oauth/oauth2/compare/v2.0.23...v2.0.24
[2.0.24t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.24
[2.0.23]: https://github.com/ruby-oauth/oauth2/compare/v2.0.22...v2.0.23
[2.0.23t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.23
[2.0.22]: https://github.com/ruby-oauth/oauth2/compare/v2.0.21...v2.0.22
[2.0.22t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.22
[2.0.21]: https://github.com/ruby-oauth/oauth2/compare/v2.0.20...v2.0.21
[2.0.21t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.21
[2.0.20]: https://github.com/ruby-oauth/oauth2/compare/v2.0.19...v2.0.20
[2.0.20t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.20
[2.0.19]: https://github.com/ruby-oauth/oauth2/compare/v2.0.18...v2.0.19
[2.0.19t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.19
[2.0.18]: https://github.com/ruby-oauth/oauth2/compare/v2.0.17...v2.0.18
[2.0.18t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.18
[2.0.17]: https://github.com/ruby-oauth/oauth2/compare/v2.0.16...v2.0.17
[2.0.17t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.17
[2.0.16]: https://github.com/ruby-oauth/oauth2/compare/v2.0.15...v2.0.16
[2.0.16t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.16
[2.0.15]: https://github.com/ruby-oauth/oauth2/compare/v2.0.14...v2.0.15
[2.0.15t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.15
[2.0.14]: https://github.com/ruby-oauth/oauth2/compare/v2.0.13...v2.0.14
[2.0.14t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.14
[2.0.13]: https://github.com/ruby-oauth/oauth2/compare/v2.0.12...v2.0.13
[2.0.13t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.13
[2.0.12]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.11...v2.0.12
[2.0.12t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.12
[2.0.11]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.10...v2.0.11
[2.0.11t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.11
[2.0.10]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.9...v2.0.10
[2.0.10t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.10
[2.0.9]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.8...v2.0.9
[2.0.9t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.9
[2.0.8]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.7...v2.0.8
[2.0.8t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.8
[2.0.7]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.6...v2.0.7
[2.0.7t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.7
[2.0.6]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.5...v2.0.6
[2.0.6t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.6
[2.0.5]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.4...v2.0.5
[2.0.5t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.5
[2.0.4]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.3...v2.0.4
[2.0.4t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.4
[2.0.3]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.2...v2.0.3
[2.0.3t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.3
[2.0.2]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.1...v2.0.2
[2.0.2t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.2
[2.0.1]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v2.0.0...v2.0.1
[2.0.1t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.1
[2.0.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.11...v2.0.0
[2.0.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v2.0.0
[1.4.11]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.10...v1.4.11
[1.4.11t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.11
[1.4.10]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.9...v1.4.10
[1.4.10t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.10
[1.4.9]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.8...v1.4.9
[1.4.9t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.9
[1.4.8]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.7...v1.4.8
[1.4.8t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.8
[1.4.7]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.6...v1.4.7
[1.4.7t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.7
[1.4.6]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.5...v1.4.6
[1.4.6t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.6
[1.4.5]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.4...v1.4.5
[1.4.5t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.5
[1.4.4]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.3...v1.4.4
[1.4.4t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.4
[1.4.3]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.2...v1.4.3
[1.4.3t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.3
[1.4.2]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.1...v1.4.2
[1.4.2t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.2
[1.4.1]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.4.0...v1.4.1
[1.4.1t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.1
[1.4.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.3.1...v1.4.0
[1.4.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.4.0
[1.3.1]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.3.0...v1.3.1
[1.3.1t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.3.1
[1.3.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.2.0...v1.3.0
[1.3.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.3.0
[1.2.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.1.0...v1.2.0
[1.2.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.2.0
[1.1.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v1.0.0...v1.1.0
[1.1.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.1.0
[1.0.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.9.4...v1.0.0
[1.0.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v1.0.0
[0.5.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.4.1...v0.5.0
[0.5.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.5.0
[0.4.1]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.4.0...v0.4.1
[0.4.1t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.4.1
[0.4.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.3.0...v0.4.0
[0.4.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.4.0
[0.3.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.2.0...v0.3.0
[0.3.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.3.0
[0.2.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.1.1...v0.2.0
[0.2.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.2.0
[0.1.1]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.1.0...v0.1.1
[0.1.1t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.1.1
[0.1.0]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.13...v0.1.0
[0.1.0t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.1.0
[0.0.13]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.12...v0.0.13
[0.0.13t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.13
[0.0.12]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.11...v0.0.12
[0.0.12t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.12
[0.0.11]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.10...v0.0.11
[0.0.11t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.11
[0.0.10]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.9...v0.0.10
[0.0.10t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.10
[0.0.9]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.8...v0.0.9
[0.0.9t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.9
[0.0.8]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.7...v0.0.8
[0.0.8t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.8
[0.0.7]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.6...v0.0.7
[0.0.7t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.7
[0.0.6]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.5...v0.0.6
[0.0.6t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.6
[0.0.5]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.4...v0.0.5
[0.0.5t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.5
[0.0.4]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.3...v0.0.4
[0.0.4t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.4
[0.0.3]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.2...v0.0.3
[0.0.3t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.3
[0.0.2]: https://gitlab.com/ruby-oauth/oauth2/-/compare/v0.0.1...v0.0.2
[0.0.2t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.2
[0.0.1]: https://github.com/ruby-oauth/oauth2/compare/311d9f4...v0.0.1
[0.0.1t]: https://github.com/ruby-oauth/oauth2/releases/tag/v0.0.1
