# Upgrade Guide

## Upgrading to 0.13.0

No schema change in this gem. Comment API responses stay the same JSON.
Recording Studio API `1.31` reads output types from `output_keys` and from
fields. `details_schema` is create and update input only. A field that still
passes `openapi:` raises `ConfigurationError` at boot.

`comment_count` is an integer on the field. `body` and
`author_display_name` are strings on `output_keys` for the comment type and
for the `replies` relationship. The type-level OpenAPI tag stays
`Comments`.

Comment create uses the API create hook. `Idempotency-Key` replay stays on
Recording Studio API. A registered create still replays the first response
for that key without comparing the body.

The dummy pins API `v1.31.0`. Companion pins stay on the `0.12.1` tags.
API `1.31` still allows Recording Studio `>= 7.7.0`, `< 8.0`, Logs
`>= 0.8.0`, `< 2.0`, and the other ranges this dummy already meets. No new
API migration lands after
`20261117000024_add_owner_to_recording_studio_api_api_clients`.

### Upgrade steps

1. Install Commentable `0.13.0`. No Commentable migration.
2. Move `recording_studio_api` to `v1.31.0`. Leave Recording Studio on
   `v7.7.1`, Logs on `v0.8.1`, and the other `0.12.1` companion pins unless
   a later API gemspec raises those floors.
3. Set `config.root_type` to the root recordable type whose keys call this
   API. API `1.26` raises at boot when it is blank, and it removes
   `api_management_authorization_required`. Delete that setting. A token is
   accepted only for the API bound to its access point's root type. The
   dummy binds `Page` and records the folder under a page.
4. Hosts that copied API migration
   `20261117000024_add_owner_to_recording_studio_api_api_clients` do not copy
   another migration for `1.31.0`.
5. API `1.12` and later still raise at boot when
   `config/recording_studio_api.yml` is missing.

## Upgrading to 0.12.1

No schema change in this gem. Dummy and development pins move to the
18 November 2026 Recording Studio tags. The gemspec `recording_studio` range
stays `>= 7.0`, `< 8.0`. Accessible `0.54` and API `1.15` need Recording
Studio `>= 7.7` in the same install.

### Upgrade steps

1. Install Commentable `0.12.1`. No Commentable migration.
2. Move Recording Studio to `v7.7.1` when you take Accessible `v0.54.0` or
   API `v1.15.0`. FlatPack pin is `v0.1.378`.
3. Companion pins: Accessible `v0.54.0`, Trashable `v1.2.0`, Metrics
   `v0.9.1`, API `v1.15.0`, Admin `v2.19.0`, Logs `v0.8.1`, Moveable
   `v6.0.1`, Icons `v0.4.1`.
4. API `1.12` and later raise at boot when `config/recording_studio_api.yml`
   is missing. A minimal file with `shared: {}` is enough to boot.
5. Copy API `1.15.0` migration
   `20261117000024_add_owner_to_recording_studio_api_api_clients` when
   `recording_studio_api_api_clients` has no `owner_type` / `owner_id`.
   Provisioning an API client writes those columns.
6. Hosts moving to Recording Studio 7.7 must run the 7.4, 7.5, and 7.7
   root-index migrations. Recording Studio 7.5 and 7.7, and API 1.4 and
   1.7, require them:
   `add_recording_studio_recordings_root_type_creation_index`,
   `enforce_recording_studio_recording_root_invariant`, and
   `replace_recording_studio_recordings_root_index`.
   Only this repo's dummy app leaves those three out.
7. Hosts with no admin root should stop listing `RecordingStudioApi::AdminApi`
   in `config.recordable_types`. API `1.15` declares that model only when
   `admin_root_recordable_type_names` is non-empty. An empty list plus a
   registered AdminApi raises `MissingRecordableDeclaration` at boot.

## Upgrading to 0.12.0

Commentable no longer ships its own hook registry or service base class.
`CreateComment`, `UpdateComment`, and `DestroyComment` still return an object
with `success?`, `failure?`, `value`, `error`, `errors`, `on_success`,
`on_failure`, and `value!`. That object is
`RecordingStudio::Services::BaseService::Result`. Comment storage, access
rules, API handlers, HTML screens, and notifications stay as they are. No
schema change.

### Upgrade steps

1. Install Commentable `0.12.0`. No Commentable migration. The gemspec
   `recording_studio` range stays `>= 7.0`, `< 8.0`.
2. Delete references to `RecordingStudioCommentable::Hooks`,
   `RecordingStudioCommentable::Services::BaseService`, and
   `RecordingStudioCommentable.configuration.hooks`.
3. Register service hooks on `RecordingStudio.configuration.hooks`. Filter
   on `RecordingStudioCommentable::Services::CreateComment`, `UpdateComment`,
   or `DestroyComment`. `before_service` and `after_service` receive the
   service class. `around_service` receives the service instance.
4. Stop reading `:hooks_registered` from
   `RecordingStudioCommentable.configuration.to_h`.
5. The engine no longer runs `before_initialize`, `after_initialize`,
   `on_configuration`, or model and controller extension blocks.

## Upgrading to 0.11.1

No schema change. Comment rows, notifications, and the HTML screens stay as
they are. Destroy of an already-trashed comment over the API needs Recording
Studio API `0.26.0`, which resolves the route recording before the handler
runs. A trashed recording is 404 unless the handler passes
`include_trashed: true`. Destroy does. Create and update do not.

### Upgrade steps

1. Install Commentable `0.11.1`. No Commentable migration.
2. Hosts that expose comments over the API need `recording_studio_api`
   `>= 0.26.0` (tag `v0.26.0`). That release has no migration. Hosts that
   do not mount the API can stay on their current API gem.
3. Accessible roles stay the same. Destroy still needs `:admin` on the
   comment's parent. A token with no access to that parent still gets 404,
   including when the comment is already trashed.
4. Dummy / development pin Recording Studio API `v0.26.0`. The gemspec
   `recording_studio` range stays `>= 7.0`, `< 8.0`.

## Upgrading to 0.11.0

Commentable requires Recording Studio 7. `root_recording_for` only finds a
root. Creating one goes through `create_root_recording!`. No schema change
in this gem. Hosts still need core's events `root_recording_id` column.

### Upgrade steps

1. Install Commentable `0.11.0` with `recording_studio` `>= 7.0`, `< 8.0`.
   No Commentable migration.
2. Replace root creation that called `RecordingStudio.root_recording_for`
   with `RecordingStudio.create_root_recording!(recordable, actor:)`. Leave
   lookups on `root_recording_for` and handle `nil`.
3. Set `config.authorize_write`. Root creation calls it with `recording`,
   `root_recording`, and `parent_recording` all `nil`. A present actor is
   enough for the dummy. Do not set `allow_unauthorized_writes`.
4. Copy core migration
   `20261114090000_add_root_recording_id_to_recording_studio_events` when
   `recording_studio_events.root_recording_id` is missing, then migrate.
5. Replace `Recording.recording_studio_trashable_kept_sql` with
   `Recording.kept`. Trashable `0.17` removed that SQL helper.
6. Admin `2.16` dropped `config.site_admin_recording_resolver`. Name the
   admin root with `RecordingStudioAccessible.configuration.admin_root_resolver`.
   Screen context uses `RecordingStudioAdmin.configuration.access_recording_resolver`.
7. Dummy / development pins: Recording Studio `v7.0.0`, FlatPack `v0.1.376`,
   Accessible `v0.44.0`, Trashable `v0.17.0`, Metrics `v0.9.0`, API `v0.24.0`,
   Admin `v2.16.0`, Logs `v0.8.0`, Moveable `v5.0.0`, and Icons `v0.2.1`.
   Dummy also pins Puma `8.1.0` and `msgpack` `>= 1.8.7`.

## Upgrading to 0.10.0

No schema change in this gem. Comments are registered on Recording Studio API
as the Comment recordable type. Create and reply go through `CreateComment`
after the API authorizes Accessible `:edit` and `:commentable` on the parent.
Update and destroy stay Accessible `:admin` on the comment's parent. List and
show use `CommentCount.for_recording` and child replies. Authors still have no
edit/delete bypass. Direct `CreateComment` calls keep the previous service
behaviour; the HTML controller still gates create.

### Upgrade steps

1. Install Commentable `0.10.0`. No Commentable migration.
2. Add `recording_studio_api` when hosts should expose comments over the API,
   then run that gem's install and migrations. MCP picks comments up from the
   generic recordable path. Hosts without an admin root should set
   `admin_root_recordable_type_names` to `[]` and still list
   `RecordingStudioApi::AdminApi` in `config.recordable_types` so CI eager-load
   declaration checks match the loaded model.
3. Keep Accessible roles aligned with the UI: `:view` to list/show, `:edit` to
   post or reply, `:admin` to update or destroy.
4. Dummy / development companion pins add Recording Studio API `v0.21.3`, Admin
   `v2.11.0`, Logs `v0.7.3`, Moveable `v4.1.0`, and Icons `v0.2.0`. Recording
   Studio stays `v6.5.0`. This gem still does not ship Admin screens.

## Upgrading to 0.9.0

No schema change. Comment screens use Flatpack's empty state, thread empty
copy, and replies list. The dummy Tailwind file no longer copies Flatpack
color tokens.

### Upgrade steps

1. Install Commentable `0.9.0`. No migration.
2. Delete any host override of
   `recording_studio_commentable/comments/_empty_state`. The engine no longer
   ships that partial. The inbox renders `FlatPack::EmptyState` with
   `chat-bubble-left-ellipsis` and the same empty title and body strings.
3. If a host builds `FlatPack::Comments::Thread` itself, pass
   `empty_description:`. `empty_body:` is not a thread argument, so Flatpack
   kept its own sentence.
4. Reply lists are `FlatPack::Comments::Replies` at depth 1. A reply still
   has no reply action.
5. Dummy / development pin FlatPack `v0.1.359` and rebuild Tailwind. Use
   Flatpack's `tailwind_config.css.tt` (`:root` radii only). Do not redefine
   `--color-fp-*` or point `--color-primary` at those copies. Load
   `flat_pack/variables`. From `app/assets/tailwind/application.css`, a
   `vendor/bundle` `@source` is `../../../vendor/bundle` (the dummy root),
   not `../../vendor/bundle` (`app/vendor`).
6. The gemspec still does not depend on Flatpack. The view APIs used here
   exist from Flatpack `v0.1.341`. This repo locks `v0.1.359`.

## Upgrading to 0.8.0

No schema change. Comment edit and delete now require Accessible `:admin` on
the parent recording. Authors do not get a bypass. Missing Accessible denies
view, post, edit, and delete. Accessible has no `:manage` role.

### Upgrade steps

1. Install Commentable `0.8.0`. No migration.
2. Grant Accessible `:admin` on the parent recording to anyone who should
   edit or delete comments, including people who wrote them.
3. Keep `recording_studio_accessible` loaded. Without it, comment actions are
   denied.
4. Dummy / development companion pins: Recording Studio `v6.5.0`, Accessible
   `v0.24.2`, Trashable `v0.12.3`, Metrics `v0.7.3`. FlatPack stays `v0.1.341`.
   Dummy sets `config.authorize_write` through Accessible `:edit`.
   `AccessCreationContext` applies only to Access rows. Seed owner grants with
   `bootstrap_owner_access!` / `grant_access`. Hosts on core 6.5 need their own
   write gate.

## Upgrading to 0.7.2

No schema change. Development and dummy lockfiles use Rails `8.1.4.1` and the
matching rack, nokogiri, loofah, and rails-html-sanitizer versions.

### Upgrade steps

1. Install Commentable `0.7.2`. No migration.
2. Match the dummy lockfile Rails `8.1.4.1` stack if you pin those gems.

## Upgrading to 0.7.1

No schema change. Comment screens still use Recording Studio default layout.

### Upgrade steps

1. Install Commentable `0.7.1`. No migration.
2. `CommentsFeed::Component::DEFAULT_REPLY_BUTTON_OPTIONS` stays for API
   compatibility.
3. Dummy / development companion pins: FlatPack `v0.1.341`, Accessible
   `v0.24.0`, Trashable `v0.12.2`, Metrics `v0.7.2`. Recording Studio stays
   `v6.3.0`.

## Upgrading to 0.7.0

Commentable works with Recording Studio 6.1 and newer. Dummy and CI pin core
`v6.3.0` and FlatPack `v0.1.329`.

### Upgrade steps

1. Install Commentable `0.7.0` with `recording_studio` `>= 6.1.0`. Run the
   dummy on Recording Studio `v6.3.0` and FlatPack `v0.1.329`. No migration.
2. Leave `config.layout` unset unless this gem's screens should use a
   different layout than `RecordingStudio.configuration.layout`. Accepted
   values are `nil`, `false`, a layout name, or a callable invoked as
   `call(controller:)`.
3. Replace `recording_studio_page_nav` with `content_for :title`,
   `content_for :subtitle`, and `flat_pack_page_nav`. Put page actions on
   `register_page_nav`. `recording_studio_page_nav_right` is available again
   on core 6.1+.
4. Replace FlatPack `Button` `url:` with `href:`. Remove Card `style:`.

Stay on Commentable `0.6.2` if the host is still on Recording Studio 4.

## Upgrading to 0.6.2

No host or schema changes. Comment enablement, services, and screens stay on
the 0.6.0 contract.

Git tag `v0.6.1` already existed for the Trashable `v0.11.0` companion pin
while `version.rb` still said `0.6.0`, so this release is `0.6.2`.

### Upgrade steps

1. Install Commentable `0.6.2`. No migration.
2. Host apps need no code change.
3. Dummy / development companion pins already use Trashable `v0.11.0` from the
   `v0.6.1` tag. Hosts that pin that companion can stay on `v0.11.0`.

## Upgrading to 0.6.1

No Commentable API or schema change. The git tag `v0.6.1` recorded the
Trashable companion pin to `v0.11.0` (#24) without bumping `version.rb`.

### Upgrade steps

1. No Commentable install step was published from `version.rb` for this tag.
2. Hosts that pin `recording_studio_trashable` as an Accessible query-only
   companion can use tag `v0.11.0`.

## Upgrading to 0.6.0

Missing `recording_studio.commentable.*` keys fall back through
`RecordingStudio.t`: loaded `:en` (host English overrides included), then the
caller's `default:`, then the merged gem-shipped English table. This gem
registers `config/locales/en.yml` at boot via
`RecordingStudio::Translation.register_shipped_english`. English output is
unchanged. `en.yml` is byte-identical to 0.5.0.

### Upgrade steps

1. Install Commentable `0.6.0` and `recording_studio ~> 4.7`. No migration.
2. Host apps need no change for English. Prefer `RecordingStudio.t` only for
   this gem's `recording_studio.commentable.*` keys so missing locales keep the
   same fallback. Host or other-namespace keys stay on `I18n.t` / `t` with
   main's `default:` where they had one.
3. Hosts that enable raise-on-missing translations no longer raise for
   gem-shipped `recording_studio.commentable.*` keys looked up through
   `RecordingStudio.t` when loaded `:en` or the gem-shipped table has the key.
   Host overrides in the active locale still win; host `:en` overrides win on
   the loaded-English fallback step.
4. A missing `_html` key with a non-interpolating String caller `default:`
   stays unsafe like view `t`: a plain default with no interpolation is
   returned as a plain (non-html_safe) String, so views will escape it. An
   interpolating String caller `default:` escapes args and returns `html_safe`
   (stricter than view `t`). An Array caller `default:` on a missing `_html`
   key is also marked `html_safe` by `RecordingStudio.t` (stricter than view
   `t`).
5. There is no dependency on `recording_studio_internationalization`.

## Upgrading to 0.5.0

Wave 2 finishes host-overridable copy outside views: controller flash
notices/alerts, composer headings, service error strings, and display labels
passed at render/call sites. Keys stay under `recording_studio.commentable.*`.
English output is unchanged.

### Upgrade steps

1. Install Commentable `0.5.0`. No migration.
2. Copy new `recording_studio.commentable.flashes.*`, `errors.*`, and
   `display.*` keys into host locale files when translating.
3. Hosts override by defining the same nested keys in their own
   `config/locales`. `Comment#author_display_name` still returns the literal
   `"Anonymous"`; the comment partial translates that case via
   `t("recording_studio.commentable.common.anonymous", default: "Anonymous")`.
   `recordable_display_title` still defaults to literal `"Unknown item"`;
   callers pass `missing: t("recording_studio.commentable.display.*", default: ...)`.
   `CommentsFeed::Component::DEFAULT_REPLY_BUTTON_OPTIONS` remains.
4. There is no dependency on `recording_studio_internationalization`.

When a service failure string is added via `errors.add(:base, result.error)`,
`errors.details` carries that translated string in non-English locales
(ActiveModel String error types).

Intentionally left untranslated: comment bodies and other database content,
`recording_studio_recordable label:` / `plural_label:` (class-load DSL),
`Comment#author_display_name` / `recordable_display_title` return values
(translated at render), comment timestamp `strftime` output, generator CLI
text, developer `ArgumentError` / trashable-integration messages, icon/style
tokens, and dummy app views.

## Upgrading to 0.4.0

Static interface copy in this gem's own views, partials, components, and engine
layout now resolves through Rails I18n under `recording_studio.commentable`.
English is the only locale shipped by the gem. Rendered English output is
unchanged.

### Upgrade steps

1. No migration or host code change is required for English.
2. To translate or override the defaults, add keys under
   `recording_studio.commentable` in the host's locale files.
3. There is no dependency on `recording_studio_internationalization`.

Controller flash notices/alerts, service errors, and anonymous author labels
moved to I18n in 0.5.0. Comment bodies and other database content,
caller-provided titles/labels, icon/style tokens, and dummy app views stay
host-owned.

## Upgrading to 0.3.1

No host or schema changes. Comment enablement, services, and screens stay on
the 0.3.0 contract.

If you use Cloud Agents on this repository, rebuild the environment with Draft
off so Build runs `.cursor/install.sh` and loads the fetched skill pack. See
[Cursor skills in Cloud Agents](cursor-skills.md).

## Upgrading to 0.3.0

This release pins Recording Studio 4.2 and switches comment enablement to the core factory.

### What changed

- The host verb is `include RecordingStudio::Capabilities::Commentable.to(**opts)`.
- `.to` wraps `RecordingStudio::Capabilities.include_for(:commentable, **options)`.
- Installing the gem still only registers `:commentable`. It does not enable comments on every recordable.
- Parent rules stay on `recording_studio_recordable`.
- `include RecordingStudioCommentable::Commentable` still works and calls through to `.to`.
- Comment screens use Recording Studio's default layout unless you set `config.layout`.
- Recordables are immutable in Recording Studio 4.x. Without `recording_studio_trashable`, deleting a comment purges that recording (and its comment snapshots) instead of calling `destroy!` on the comment row.

### Upgrade steps

1. Upgrade Recording Studio to `4.2.0` or newer (`~> 4.2`).
2. Run the Recording Studio harden migration if you have not already:

```bash
rails g recording_studio:migrations
rails db:migrate
```

3. Enable comments on each recordable type that should have them:

```ruby
class Page < ApplicationRecord
  recording_studio_recordable label: "Page", root: true

  include RecordingStudio::Capabilities::Commentable.to
end
```

No commentable database migration is required for this release.
