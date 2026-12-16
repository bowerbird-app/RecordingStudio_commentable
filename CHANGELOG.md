# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.13.0] - 2026-12-16

### Changed
- Version `0.12.1` → `0.13.0`.
- Comment API output types follow Recording Studio API `1.31`. `comment_count` is an integer on the field. `body` and `author_display_name` are strings on `output_keys` for the comment type and the `replies` relationship. The OpenAPI tag stays `Comments`. Response JSON is unchanged.
- Comment create uses the API create hook. `Idempotency-Key` replay stays on Recording Studio API.
- Dummy and development apps pin Recording Studio API `v1.31.0`. Recording Studio stays `v7.7.1`. Logs stays `v0.8.1`. Accessible, Trashable, Metrics, Admin, Moveable, Icons, and FlatPack stay on the `0.12.1` tags. API `1.31` still allows those versions.
- The dummy sets `config.root_type = "Page"`. API `1.26` requires one root type per API and removes `api_management_authorization_required`. The folder is recorded under the admin-owned page so folder tokens use that Page root.

### Upgrade notes
- Install Commentable `0.13.0`. No Commentable migration. See [docs/UPGRADING.md](docs/UPGRADING.md).
- Hosts that expose comments over the API need `recording_studio_api` `v1.31.0`. A field `openapi:` hash raises `ConfigurationError` at boot. Declare the type on the field or on `output_keys`.
- Set `config.root_type`. Delete `api_management_authorization_required`.
- API `1.31` adds no migration after `20261117000024_add_owner_to_recording_studio_api_api_clients`.

## [0.12.1] - 2026-11-18

### Changed
- Version `0.12.0` → `0.12.1`.
- Dummy and development apps pin Recording Studio `v7.7.1`, FlatPack `v0.1.378`, Accessible `v0.54.0`, Trashable `v1.2.0`, Metrics `v0.9.1`, API `v1.15.0`, Admin `v2.19.0`, Logs `v0.8.1`, Moveable `v6.0.1`, and Icons `v0.4.1`.
- The gemspec `recording_studio` range stays `>= 7.0`, `< 8.0`.
- The dummy no longer lists `RecordingStudioApi::AdminApi` in `config.recordable_types`. API `1.15` declares that model only when an admin root type is configured, and this dummy has none.
- Dummy copies API `1.15.0` migration `20261117000024_add_owner_to_recording_studio_api_api_clients` so API client provisioning can store `owner_id`.

### Upgrade notes
- Install Commentable `0.12.1`. No Commentable migration. See [docs/UPGRADING.md](docs/UPGRADING.md).
- Hosts that take Accessible `0.54` or API `1.15` need Recording Studio `>= 7.7` in the same change. These pins use `v7.7.1`.
- API `1.12` and later raise at boot when `config/recording_studio_api.yml` is missing. The dummy ships a minimal `shared: {}` file.
- Recording Studio `7.4`, `7.5`, and `7.7` root-index migrations stay out of the dummy.
- Hosts with no admin root should drop `RecordingStudioApi::AdminApi` from `config.recordable_types`. Listing it with an empty `admin_root_recordable_type_names` raises `MissingRecordableDeclaration` at boot on API `1.15`.

## [0.12.0] - 2026-11-16

### Breaking
- `RecordingStudioCommentable::Hooks` is gone.
- `RecordingStudioCommentable::Services::BaseService` is gone.
- `RecordingStudioCommentable.configuration.hooks` is gone.
- `configuration.to_h` no longer includes `:hooks_registered`.
- The engine no longer runs `before_initialize`, `on_configuration`, `after_initialize`, or model and controller extension blocks.

### Changed
- Version `0.11.1` → `0.12.0`.
- `CreateComment`, `UpdateComment`, and `DestroyComment` inherit `RecordingStudio::Services::BaseService`.
- `.call` still returns an object with `success?`, `failure?`, `value`, `error`, `errors`, `on_success`, `on_failure`, and `value!`. That object is `RecordingStudio::Services::BaseService::Result`.
- Those services run `before_service`, `after_service`, and `around_service` on `RecordingStudio.configuration.hooks`. Filter on the service class.
- The gemspec `recording_studio` range stays `>= 7.0`, `< 8.0`.

### Upgrade notes
- Install Commentable `0.12.0`. No migration. See [docs/UPGRADING.md](docs/UPGRADING.md).
- Delete references to `RecordingStudioCommentable::Hooks`, `RecordingStudioCommentable::Services::BaseService`, and `RecordingStudioCommentable.configuration.hooks`.
- Register hooks on `RecordingStudio.configuration.hooks` and filter on the Commentable service class.
- Stop reading `:hooks_registered` from `configuration.to_h`.
- Comment storage, access rules, API handlers, HTML screens, and notifications are unchanged.

## [0.11.1] - 2026-11-16

### Fixed
- Comment destroy on Recording Studio API can reach a comment that is already trashed. API `0.26.0` resolves the route recording before the handler runs, and a trashed recording is missing unless the handler passes `include_trashed: true`. Destroy does. Create and update do not, so those requests still return 404 for a trashed comment.
- Destroy and update read `context.recording`. They no longer look the route id up again.

### Changed
- Version `0.11.0` → `0.11.1`.
- Dummy and development apps pin Recording Studio API `v0.26.0`. The gemspec `recording_studio` range stays `>= 7.0`, `< 8.0`.

### Upgrade notes
- Install Commentable `0.11.1`. No migration in this gem. Comment rows, notifications, and the HTML screens are unchanged.
- Hosts that expose comments over the API need `recording_studio_api` `>= 0.26.0` for destroy of an already-trashed comment. Older API gems still 404 that request before the handler runs.
- Accessible checks are unchanged. Destroy still requires `:admin` on the comment's parent. A token with no access to that parent still gets 404.

## [0.11.0] - 2026-11-15

### Changed
- Version `0.10.0` → `0.11.0`.
- Gemspec requires `recording_studio` `>= 7.0`, `< 8.0`.
- Dummy and development apps pin Recording Studio `v7.0.0`, Accessible `v0.44.0`, Admin `v2.16.0`, API `v0.24.0`, Moveable `v5.0.0`, Trashable `v0.17.0`, Metrics `v0.9.0`, Icons `v0.2.1`, Logs `v0.8.0`, and FlatPack `v0.1.376`.
- Dummy seeds create roots with `RecordingStudio.create_root_recording!(recordable, actor:)`. `root_recording_for` only finds a root.
- Dummy `config.authorize_write` allows a write when an actor is present. `create_root_recording!` calls it with no root yet.
- Dummy comment lists use `Recording.kept`. Trashable `0.17` removed `recording_studio_trashable_kept_sql`.
- Dummy copies core migration `20261114090000_add_root_recording_id_to_recording_studio_events`.
- Dummy pins Puma `8.1.0` and `msgpack` `>= 1.8.7`.

### Upgrade notes
- Install Commentable `0.11.0` with Recording Studio `>= 7.0`, `< 8.0`. No migration in this gem.
- Hosts that created a root with `root_recording_for` call `create_root_recording!(recordable, actor:)` instead. Lookups stay on `root_recording_for` and handle `nil`.
- Set `config.authorize_write`. Root creation calls it with `recording`, `root_recording`, and `parent_recording` all `nil`.
- Copy core migration `20261114090000_add_root_recording_id_to_recording_studio_events` if `recording_studio_events` has no `root_recording_id`.
- Replace `recording_studio_trashable_kept_sql` with `Recording.kept`.
- Admin `2.16` has no `site_admin_recording_resolver`. Name the admin root with `RecordingStudioAccessible.configuration.admin_root_resolver`. Screen context uses `RecordingStudioAdmin.configuration.access_recording_resolver`. This dummy does not mount Admin, so it sets neither.
- Dummy / development pins: Recording Studio `v7.0.0`, Accessible `v0.44.0`, Admin `v2.16.0`, API `v0.24.0`, Logs `v0.8.0`, Moveable `v5.0.0`, Trashable `v0.17.0`, Metrics `v0.9.0`, Icons `v0.2.1`, FlatPack `v0.1.376`.

## [0.10.0] - 2026-11-14

### Added
- Comments are a Recording Studio API recordable type. Create and reply wrap `CreateComment` after Accessible `:edit` and a `:commentable` check on the parent. Update wraps `UpdateComment` (`:admin` on the comment's parent). Destroy wraps `DestroyComment` (`:admin` on the comment's parent, trash). List and show include `comment_count` from `CommentCount.for_recording` and a `replies` children relationship. MCP uses the generic recordable path.

### Changed
- Version `0.9.0` → `0.10.0`.
- Dummy and development apps pin Recording Studio API `v0.21.3`, with Admin `v2.11.0`, Logs `v0.7.3`, Moveable `v4.1.0`, and Icons `v0.2.0` so Bundler can resolve and boot the API gem.
- Dummy `authorize_write` still requires Accessible `:edit` for comments. Inside `AccessCreationContext` it also lets `RecordingStudioApi::*` recordables through so tests can provision tokens. Dummy sets `api_management_authorization_required = false`. Both are dummy-only.
- Dummy registers `RecordingStudioApi::AdminApi` and clears API `admin_root_recordable_type_names` so CI eager-load declaration checks match a comments host with no admin root.

### Upgrade notes
- Install Commentable `0.10.0`. No migration in this gem. Hosts that expose comments over the API should add `recording_studio_api` and run that gem's install and migrations.
- Grant Accessible `:edit` to post comments and `:admin` on the comment's parent to edit or delete them, same as the UI. Authors still have no edit/delete bypass.
- Load `recording_studio_accessible`. Without it, HTML create/edit/delete and API write handlers are denied. Direct `UpdateComment` / `DestroyComment` calls still deny without `:admin`. Direct `CreateComment` is unchanged from `0.8.0`.

## [0.9.0] - 2026-11-14

### Changed
- Version `0.8.0` → `0.9.0`.
- The all-comments empty inbox renders `FlatPack::EmptyState` with the `chat-bubble-left-ellipsis` icon. The hand-built `_empty_state` partial is gone.
- Comment threads pass `empty_description:` to `FlatPack::Comments::Thread`, so the translated empty sentence is the one on screen.
- Reply lists render `FlatPack::Comments::Replies` one level deep. Replies still cannot start another reply.
- The edit composer no longer forces `rounded-xl` on its Flatpack cancel and submit buttons. Those buttons go through `composer.slot`; Flatpack deprecates `composer.actions` for the same slot.
- Dummy Tailwind uses Flatpack's `tailwind_config.css.tt` radii and drops the copied `--color-fp-*` tokens. Dummy and development apps pin FlatPack `v0.1.359`. That pull also moves lockfile `tailwind_merge` to `1.5.6`, `view_component` to `4.24.0`, `minitest` to `6.1.0`, and `irb` to `1.19.0`.
- Dummy Tailwind `@source` paths for the local bundle now start at `test/dummy/vendor`. The previous `../../vendor/bundle` path pointed at `app/vendor`, so Flatpack size utilities (including the empty-state icon's `w-8 h-8`) were never emitted. That path was already wrong on `main`.

### Upgrade notes
- Install Commentable `0.9.0`. No migration.
- Hosts that copied `_empty_state` should render `FlatPack::EmptyState` instead. The partial is not shipped.
- Pass `empty_description:` (not `empty_body:`) if you build a thread yourself. `empty_body:` was ignored.
- Dummy / development pin: FlatPack `v0.1.359`. Rebuild Tailwind. Do not copy `--color-fp-*` into the host Tailwind file. Load `flat_pack/variables` and keep the generator's `:root` radii.
- The gemspec does not gain a Flatpack floor. These view calls exist in Flatpack `v0.1.341` and later. This repo's lockfiles use `v0.1.359`.

## [0.8.0] - 2026-11-06

### Changed
- Version `0.7.2` → `0.8.0`.
- Comment edit and delete go through Accessible `:admin` on the parent recording only. Authors can no longer edit or delete their own comments without that grant. The previous `authorized?(:manage)` check was kept in spirit, but Accessible has no `:manage` role, so that check always denied.
- View, create, edit, and inbox checks deny when `RecordingStudioAccessible` is not loaded (fail closed). The comments button and feed composer follow the same rule.
- Dummy and development apps pin Recording Studio `v6.5.0`, Accessible `v0.24.2`, Trashable `v0.12.3`, and Metrics `v0.7.3`. FlatPack stays `v0.1.341`. This gem does not ship Admin. Dummy `config.authorize_write` delegates to Accessible `:edit`. Seeds bootstrap owner grants; there is no empty-tree allow.
- `UpdateComment` and `DestroyComment` require Accessible `:admin` on the parent recording at the service boundary. Direct service calls deny when HTTP would deny. `CreateComment` and `UpdateComment` pass the given actor into `record` / `revise`.

### Upgrade notes
- Install Commentable `0.8.0`. No migration.
- Grant Accessible `:admin` on the parent recording to anyone who should edit or delete comments, including authors of those comments.
- Load `recording_studio_accessible`. Without it, comment view, post, edit, and delete are denied, including direct `UpdateComment` / `DestroyComment` calls.
- Dummy / development pins: Recording Studio `v6.5.0`, Accessible `v0.24.2`, Trashable `v0.12.3`, Metrics `v0.7.3`.

## [0.7.2] - 2026-11-05

### Changed
- Version `0.7.1` → `0.7.2`.
- Development and dummy lockfiles move to Rails `8.1.4.1`, rack `3.2.8`, nokogiri `1.19.7`, loofah `2.25.3`, and rails-html-sanitizer `1.7.2`.

### Upgrade notes
- Install Commentable `0.7.2`. No migration. Hosts should match those Rails and sanitizer versions.

## [0.7.1] - 2026-11-04

### Changed
- Version `0.7.0` → `0.7.1`.
- Dummy and development apps pin FlatPack `v0.1.341`, Accessible `v0.24.0`, Trashable `v0.12.2`, and Metrics `v0.7.2`. Recording Studio stays on `v6.3.0`.
- The home inbox only lists comments you are allowed to view. Hidden rows no longer show an author, time, or avatar.
- Deleting a comment only flashes success when the delete actually worked.
- `return_to` paths reject backslashes, control characters, and encoded line breaks. Avatar images only use http(s) or relative image URLs.
- Removed the unused commentable layout template and stale template docs. `CommentsFeed::Component::DEFAULT_REPLY_BUTTON_OPTIONS` stays for API compatibility.

### Upgrade notes
- Install Commentable `0.7.1`. No migration.
- Dummy pins: FlatPack `v0.1.341`, Accessible `v0.24.0`, Trashable `v0.12.2`, Metrics `v0.7.2`.

## [0.7.0] - 2026-10-29

### Changed
- Version `0.6.2` → `0.7.0`.
- Runtime dependency is now `recording_studio` `>= 6.1.0`. Dummy and development apps pin core tag `v6.3.0` and FlatPack tag `v0.1.329`. Companion dummy pins are Accessible `v0.22.2`, Trashable `v0.12.0`, and Metrics `v0.7.0` so Bundler can resolve core 6.3.
- Comment screens call `recording_studio_layout` with `configuration.layout`. `UsesDefaultLayout` and a hard-coded default layout path are gone. Layout values go through `RecordingStudio::Layout.accept`.
- Engine and dummy pages set `content_for :title` and `:subtitle`. Back and close use `flat_pack_page_nav`. The all-comments add action uses `register_page_nav`. Dummy sign-out stays in `recording_studio_page_nav_right`.
- FlatPack `Button` `url:` is `href:`. Card `style:` is `border:` / `shadow:`.

### Upgrade notes
- Install Commentable `0.7.0` with Recording Studio `>= 6.1.0` (`tag: "v6.3.0"` in this dummy) and FlatPack `v0.1.329` or newer. Stay on `0.6.2` if you are still on Recording Studio 4.
- Leave `config.layout` unset (`nil`) to follow the host Recording Studio layout, then the shared default. Set a layout name, `false`, or a callable invoked as `call(controller:)`. Blank strings still store as `nil`.
- Replace `recording_studio_page_nav` with `content_for :title` / `:subtitle` and `flat_pack_page_nav`. Put page actions on `register_page_nav`. `recording_studio_page_nav_right` remains for custom right-side HTML.
- Replace FlatPack `Button` `url:` with `href:`. Remove Card `style:`; use `border:` and `shadow:`.

## [0.6.2] - 2026-10-28

### Changed
- Version `0.6.0` → `0.6.2`. Git tag `v0.6.1` already existed (see below).
- Stop tracking SimpleCov `coverage/` and `test/dummy/coverage/` output; ignore both directories.
- README pin table and dummy description match the Gemfile: Recording Studio `v4.7.0`, Trashable `v0.11.0`.
- A few leftover `GemTemplate` / `/gem_template` labels in Copilot/agent/Codespaces setup copy now say Commentable.
- Lockfiles only: `crass` `1.0.7` → `1.0.8` and dummy `net-ssh` `7.3.0` → `7.3.8` (`bundle update <gem> --conservative`). No Gemfile or gemspec pin change.

### Added
- Dummy request coverage for denied comment view, denied edit, and unauthorized destroy flash (existing controller behavior).

### Upgrade notes
- Install Commentable `0.6.2`. No migration. Host apps need no code change.

## [0.6.1] - 2026-10-16

Git tag `v0.6.1` was created on main for the Trashable companion pin to `v0.11.0` (#24). `lib/recording_studio_commentable/version.rb` was still `0.6.0` on that tag, so this changelog entry is retrospective.

### Changed
- Dummy and development Gemfiles pin `recording_studio_trashable` `v0.11.0` (`require: false`; Accessible query-only companion).

### Upgrade notes
- No Commentable API or migration change. Hosts that pin the same companion tag can move Trashable to `v0.11.0`.

## [0.6.0] - 2026-10-14

### Added
- English fallback for shipped `recording_studio.commentable.*` keys when the
  active locale has no translation: call sites use `RecordingStudio.t`, and the
  engine registers `config/locales/en.yml` via
  `RecordingStudio::Translation.register_shipped_english` so fallback comes
  from the loaded English, host overrides included, then the merged gem-shipped
  table
- Behavioral coverage for parity vs `I18n.t`, fallback order, `_html` escaping,
  boot registration, reloader reset, drift guard (no hand-copied English
  `default:`), and real-page deleted-key / boot-override renders

### Changed
- Version `0.5.0` → `0.6.0`.
- Depends on `recording_studio ~> 4.7`.
- Only this gem's `recording_studio.commentable.*` call sites look up copy
  through `RecordingStudio.t` (hand-copied English `default:` removed;
  `en.yml` unchanged). Host or other-namespace keys stay on their original
  `I18n.t` / `t` with main's `default:` where they had one.

### Upgrade notes
- Install Commentable `0.6.0` with `recording_studio ~> 4.7`. No migration.
  English hosts need no change. See [docs/UPGRADING.md](docs/UPGRADING.md).
- Prefer `RecordingStudio.t` only for `recording_studio.commentable.*` keys.
  Host or other-namespace keys stay on `I18n.t` / `t` with main's `default:`
  where they had one.
- A missing `_html` key with a non-interpolating String caller `default:` stays
  unsafe like view `t`: a plain default with no interpolation is returned as a
  plain (non-html_safe) String, so views will escape it. An interpolating String
  caller `default:` escapes args and returns `html_safe` (stricter than view
  `t`). An Array caller `default:` on a missing `_html` key is also marked
  `html_safe` by `RecordingStudio.t` (stricter than view `t`, which leaves
  Array defaults unsafe).

## [0.5.0] - 2026-10-12

### Added
- English Rails I18n keys for controller flash notices/alerts, composer
  headings, service error strings, anonymous author label, and missing-item
  display labels under `recording_studio.commentable.flashes.*`,
  `errors.*`, and `display.*`
- Locale regression: every `lib/**/*.rb` file must not mention
  `i18n.load_path` / `I18n.load_path`. Unit tests seed gem English via
  `I18n.backend.store_translations`
- Render-level literal-English asserts for Add comment / Comment added. /
  Body cannot be blank / Anonymous (alongside `comments_pages_flow_test`
  source greps)

### Changed
- Version `0.4.1` → `0.5.0`.
- Controller notices/alerts, composer titles, and Create/UpdateComment failure
  strings resolve through `t(..., default: <main English>)` (English output
  unchanged).
- Anonymous author copy and missing-item titles translate at render/call sites
  (`_comment` partial / `missing:` args). Public
  `Comment#author_display_name` and `recordable_display_title` keep main’s
  literal English return values (`"Anonymous"`, default `missing: "Unknown item"`).
- When a translated service failure string is added as
  `errors.add(:base, result.error)`, `errors.details` carries that translated
  string in non-English locales (ActiveModel String error types).

### Upgrade notes
See [docs/UPGRADING.md](docs/UPGRADING.md).

## [0.4.1] - 2026-10-09

### Fixed
- Restored `CommentsFeed::Component::DEFAULT_REPLY_BUTTON_OPTIONS` as a
  backward-compatible alias of `DEFAULT_REPLY_BUTTON_STYLE` with `text: "Reply"`
- Corrected the 0.4.0 CHANGELOG Recording Studio pin note to `v4.4.0` (was
  stale `v4.2.2`)
- Removed the engine `i18n.load_path` append so host locale files load after
  the gem and can override English defaults

### Changed
- Version `0.4.0` → `0.4.1`.

## [0.4.0] - 2026-10-09

### Added
- English Rails I18n keys for static interface copy in the gem's own views,
  partials, components, and engine layout (`config/locales/en.yml` under
  `recording_studio.commentable`)

### Changed
- Version `0.3.1` → `0.4.0`.
- Comment screens, feed/composer components, and the engine layout resolve
  static chrome through `t("recording_studio.commentable...")` (English output
  unchanged).
- Bumped Recording Studio pin from `v4.2.0` to `v4.4.0` in `Gemfile` and `test/dummy/Gemfile`
- Bumped `recording_studio_accessible` pin from `v0.6.0` to `v0.11.1` in `Gemfile` and `test/dummy/Gemfile`
- Dummy app now installs Accessible `0.8`–`0.11` migrations (`depends_on`, invitations, string `role`) and seeds grants through `bootstrap_owner_access!` / `grant_access`
- Gem tests restore `Object#stub` for Minitest 6 (pulled in by the Rails patch bump)

### Upgrade notes
See [docs/UPGRADING.md](docs/UPGRADING.md).

## [0.3.1] - 2026-09-02

Cloud Agent install no longer fails a warm environment rebuild. Skills still
fetch at Build. Product comments are unchanged.

### Added
- Cloud Agent boot files matching RecordingStudio_billing v0.9.13:
  `.cursor/environment.json`, `.cursor/install.sh`, `.cursor/fetch-skills.sh`,
  and `.cursor/start.sh`

### Fixed
- `.cursor/install.sh` skips apt, ruby-build, db:prepare, and tailwind when
  Ruby, bundle, and Postgres are already usable. A skippable provision
  failure no longer fails the Build. Fetch-skills always runs last.

### Upgrade notes
- No host or schema changes. Rebuild the Cloud Agent environment with Draft
  off so Build loads the pack.

## [0.3.0] - 2026-08-21

### Added
- Canonical host verb `include RecordingStudio::Capabilities::Commentable.to(**opts)`, a thin wrapper around Recording Studio 4.2 `Capabilities.include_for(:commentable, **options)`
- Option validation stays in this gem; `.to` does not register the capability

### Changed
- Requires Recording Studio `~> 4.2` (Gemfile and dummy pin `v4.2.0`)
- Dummy Page enables comments with `.to`; Folder and Workspace stay off
- Dummy and engine screens use Recording Studio's default layout and Flatpack PageNav
- `include RecordingStudioCommentable::Commentable` remains an alias that calls through to `.to`
- Without `recording_studio_trashable`, deleting a comment purges the recording tree because 4.x recordables cannot be destroyed through Active Record
- CI inherits `.rubocop_todo.yml` for pre-existing style offenses so the suite can run

### Upgrade notes
See [docs/UPGRADING.md](docs/UPGRADING.md).

## [0.1.1] - 2026-04-28

### Changed
- Bumped the dummy app FlatPack dependency from `0.1.2` to `0.1.33` and pinned it by tag in `test/dummy/Gemfile`

## [0.1.0] - 2025-12-04

### Added
- Initial release
- Rails mountable engine structure
- PostgreSQL with UUID primary keys support
- TailwindCSS v4 integration
- GitHub Codespaces devcontainer configuration
- Docker Compose setup with PostgreSQL and Redis
- Install generator for host applications
- Comprehensive README and documentation
- Basic test suite with Minitest

[Unreleased]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.13.0...HEAD
[0.13.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.12.1...v0.13.0
[0.12.1]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.12.0...v0.12.1
[0.12.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.11.1...v0.12.0
[0.11.1]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.11.0...v0.11.1
[0.11.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.10.0...v0.11.0
[0.10.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.7.2...v0.8.0
[0.7.2]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.7.1...v0.7.2
[0.7.1]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.7.0...v0.7.1
[0.7.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.6.2...v0.7.0
[0.6.2]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.6.1...v0.6.2
[0.6.1]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.5.3...v0.6.0
[0.5.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/compare/v0.4.1...v0.5.0
[0.4.1]: https://github.com/bowerbird-app/RecordingStudio_commentable/releases/tag/v0.4.1
[0.4.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/releases/tag/v0.4.0
[0.3.1]: https://github.com/bowerbird-app/RecordingStudio_commentable/releases/tag/v0.3.1
[0.3.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/releases/tag/v0.3.0
[0.1.1]: https://github.com/bowerbird-app/RecordingStudio_commentable/releases/tag/v0.1.1
[0.1.0]: https://github.com/bowerbird-app/RecordingStudio_commentable/releases/tag/v0.1.0
