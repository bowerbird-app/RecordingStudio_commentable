# RecordingStudioCommentable

A Rails engine that adds threaded comment feeds to any [RecordingStudio](https://github.com/bowerbird-app/RecordingStudio) recordable. Comments are modelled as child recordings, giving you full revision history, access control, and trash/restore for free.

## Features

- **Opt-in per recordable** — include `RecordingStudio::Capabilities::Commentable.to` on the types that should have comment feeds. Installing the gem does not turn comments on.
- **RecordingStudio-native** — comments are child recordings; create/update/delete go through the `record`/`revise`/`trash` API
- **Access-control aware** — uses `RecordingStudioAccessible` roles (`view`, `edit`, `admin`) on the parent recording; missing Accessible denies. `UpdateComment` and `DestroyComment` use the same Accessible `:admin` gate as the UI.
- **Recording Studio API** — registers `RecordingStudioCommentable::Comment` so JSON clients and MCP can list, show, create, reply, update, and trash comments through the generic recordable path
- **FlatPack UI** — all views built with FlatPack components; no raw HTML needed
- **Service objects** — `CreateComment`, `UpdateComment`, `DestroyComment` encapsulate business logic
- **Service hooks.** `CreateComment`, `UpdateComment`, and `DestroyComment` run on `RecordingStudio.configuration.hooks`. Filter on the service class.

## What's Included

- **RecordingStudio** gem installed and configured
- **Devise** authentication with a pre-seeded admin user
- **Workspace** root recording set up following RecordingStudio's Quick Start pattern
- **FlatPack** UI component library for all views
- **Dummy app** (`test/dummy/`) with a working login screen, Recording Studio default layout, and sample Page (commentable) and Folder (not commentable) recordables. The dummy pins Recording Studio `v7.7.1`, FlatPack `v0.1.378`, Accessible `v0.54.0` (with Trashable `v1.2.0` and Metrics `v0.9.1` query-only companions), Recording Studio API `v1.31.0` (with Admin `v2.19.0`, Logs `v0.8.1`, Moveable `v6.0.1`, and Icons `v0.4.1`), sets `config.authorize_write` to allow a present actor (roots are created with `create_root_recording!`; owner grants are seeded; dummy sets `config.root_type = "Page"`), copies the core events `root_recording_id` migration, runs Accessible audience constraint/rule tables, and seeds grants through `bootstrap_owner_access!` / `grant_access`.

## Installation

Add to your host application's Gemfile:

```ruby
gem "recording_studio_commentable"
```

Run the install generator:

```bash
rails generate recording_studio_commentable:install
rails generate recording_studio_commentable:migrations
rails db:migrate
```

## Setup

### 1. Opt a recordable into comments

Installing this gem registers `:commentable`. It does not enable it. Opt each recordable type in explicitly:

```ruby
class Page < ApplicationRecord
  recording_studio_recordable(
    label: "Page",
    plural_label: "Pages",
    root: true
  )

  include RecordingStudio::Capabilities::Commentable.to
end
```

Parent rules stay on `recording_studio_recordable`. `include RecordingStudioCommentable::Commentable` still works and calls through to the same `.to` path.

### 2. Register the recordable type with RecordingStudio

```ruby
# config/initializers/recording_studio.rb
RecordingStudio.configure do |config|
  config.recordable_types += ["Page"]
end
```

`RecordingStudioCommentable::Comment` is registered by the addon itself as a capability-owned child recordable in
RecordingStudio 4.2.0+. Host apps only need to register their own parent recordable types and declare them with
`recording_studio_recordable(...)`.

### 3. Add the routes

```ruby
# config/routes.rb
# The install generator adds this mount for you.
mount RecordingStudioCommentable::Engine, at: "/commentable"

scope module: :recording_studio_commentable do
  resources :recordings, only: [] do
    resources :comments, only: %i[index new create edit update destroy] do
      collection do
        get :all, path: "all"
      end
    end
  end
end
```

The mounted engine provides internal pages such as `/commentable`, while the host-app `recording_comments_path(recording)` helpers come from the nested `resources :recordings` routes above.

### 4. Link to the comment feed

```erb
<%= link_to "Comments",
      recording_comments_path(recording) %>
```

The `recording` argument must be the `RecordingStudio::Recording` for the item being commented on.

Or render the built-in widget button:

```erb
<%= render RecordingStudioCommentable::CommentsButton::Component.new(
  recording: recording
) %>
```

The widget routes to the full comments page, disables itself when the current actor cannot view comments, and auto-counts top-level comments plus nested replies. Pass `count:` when you already have a precomputed total.

## Access Control

Role checks go through `RecordingStudioAccessible` on the parent recording:

| Action | Required role |
|--------|---------------|
| View comment feed | `view` |
| Post a comment | `edit` |
| Edit/delete a comment | `admin` |

Authors cannot edit or delete their own comments without Accessible `:admin` on the parent. If `RecordingStudioAccessible` is not loaded, those actions are denied. Accessible has no `:manage` role (`view` / `edit` / `admin` only).

When `recording_studio_api` is loaded, this gem registers the Comment recordable type (`index`/`show` `:view`, `create` `:edit` plus `:commentable` on the parent, `update`/`destroy` `:admin` on the comment's parent). Create, reply, update, and destroy wrap the same services as the screens. List and show include `comment_count` (an integer) and child `replies`. `body` and `author_display_name` are strings on the comment and on each reply. Destroy may load a comment that is already trashed (`recording_studio_api` `>= 0.26.0`). Create and update still return 404 for a trashed comment. Accessible `:admin` on the parent is still required to destroy. Hosts on API `1.31` need `config.root_type` set. API `1.26` removed `api_management_authorization_required`.

## Comment Model

```
recording_studio_comments
  id            uuid
  body          text (not null)
  author_type   string (polymorphic)
  author_id     uuid  (polymorphic)
  created_at    datetime
  updated_at    datetime
```

## Service Objects

```ruby
# Create a comment under a recording
result = RecordingStudioCommentable::Services::CreateComment.call(
  parent_recording: recording,
  body: "Great work!",
  author: current_user
)

# Update via the revise pattern
result = RecordingStudioCommentable::Services::UpdateComment.call(
  comment_recording: comment_recording,
  root_recording: root,
  body: "Updated text",
  actor: current_user
)

# Soft-delete (trash) a comment
result = RecordingStudioCommentable::Services::DestroyComment.call(
  comment_recording: comment_recording,
  root_recording: root,
  actor: current_user
)
```

## Configuration

```ruby
RecordingStudioCommentable.configure do |config|
  config.timeout = 5
  config.use_recording_studio_trashable_for_destroy = false
  # config.layout = "application"
  config.rich_text_comments = :toolbar
  config.recordable_display_attributes = {
    "Page" => :title,
    "Event" => :event_name
  }
  config.author_display_attributes = {
    "User" => :full_name,
    "SystemActor" => :display_name
  }
  config.author_avatar_attributes = {
    "User" => :avatar_url
  }
end

RecordingStudio.configuration.hooks.after_service do |service_class, result|
  next unless service_class == RecordingStudioCommentable::Services::CreateComment

  Rails.logger.info(result.success?)
end
```

Leave `config.layout` unset (`nil`) to follow `RecordingStudio.configuration.layout`, then the shared default layout (back and close). Set a layout name, `false`, or a callable invoked as `call(controller:)` when comment pages and the `/commentable` home feed should use a different shell.

## Internationalization

Static interface copy (views, flash notices/alerts, service errors, and
render-site display labels) resolves through `RecordingStudio.t` for this gem's
`recording_studio.commentable.*` keys only. Host or other-namespace keys stay on
their original `I18n.t` / `t` with main's `default:` where they had one. English
is the only locale shipped by the gem. Hosts override by defining the same
nested keys in their own `config/locales`. There is no dependency on
`recording_studio_internationalization`.

When a shipped commentable key is missing in the active locale, fallback comes
from the loaded English, host overrides included, then the gem-shipped table
registered at boot via `RecordingStudio::Translation.register_shipped_english`.
Requires `recording_studio` `>= 7.0`, `< 8.0` (dummy pin `v7.7.1`). A missing `_html` key with a non-interpolating
String caller `default:` stays unsafe like view `t`: a plain default with no
interpolation is returned as a plain (non-html_safe) String, so views will
escape it. An interpolating String caller `default:` escapes args and returns
`html_safe` (stricter than view `t`). An Array caller `default:` on a missing
`_html` key is also marked `html_safe` by `RecordingStudio.t` (stricter than
view `t`).

`Comment#author_display_name` and `recordable_display_title` keep main’s literal
English return values; the comment partial and caller `missing:` args translate
at render. `CommentsFeed::Component::DEFAULT_REPLY_BUTTON_OPTIONS` stays for API
compatibility.

### Upgrading to 0.6.2

1. Install Commentable `0.6.2`. No migration. Host apps need no code change.
2. Git tag `v0.6.1` already existed for the Trashable `v0.11.0` companion pin
   while `version.rb` still said `0.6.0`. See [docs/UPGRADING.md](docs/UPGRADING.md).

### Upgrading to 0.6.0

1. Install Commentable `0.6.0` and `recording_studio ~> 4.7`. No migration.
2. Host apps need no change for English. See [docs/UPGRADING.md](docs/UPGRADING.md).
3. `recording_studio_recordable label:` / `plural_label:` stay English
   (class-load DSL). Comment timestamp `strftime` output, generator CLI text,
   and developer `ArgumentError`s stay English.

Set `config.use_recording_studio_trashable_for_destroy` to `true` only when the host app installs and configures `recording_studio_trashable` and wants comment deletion to call `recording_studio_trashable_trash!` on the comment recording. The default is `false`, which keeps the existing `RecordingStudio` trash or direct-destroy fallback behavior. If this option is `true` and the comment recording does not support `recording_studio_trashable_trash!`, comment deletion now fails with a clear configuration error instead of silently falling back.

Set `config.rich_text_comments` to `false`, `:toolbar`, or `:selection`. `:toolbar` keeps the visible editor toolbar, while `:selection` hides it and uses the selection bubble menu instead. `true` is still accepted as a backwards-compatible alias for `:toolbar`.

## Quick Start (Dummy App)

### GitHub Codespaces (Recommended)

1. Click **Code** → **Codespaces** → **Create codespace**
2. Wait for setup to complete
3. Run:
   ```bash
   cd test/dummy
   bin/rails db:setup
   bin/dev
   ```
4. Open port 3000 — you'll see the login screen

The dummy app includes FlatPack generator output and a pre-seeded Page recordable with comments enabled.

Dummy credentials (`test/dummy/config/credentials.yml.enc`) are encrypted with the shared RecordingStudio_* development master key. Set `RAILS_MASTER_KEY` or put that key in `test/dummy/config/master.key` (gitignored). Keep the encrypted file; do not generate a per-repo dummy key.

### Login Credentials

| Field    | Value             |
|----------|-------------------|
| Email    | admin@admin.com   |
| Password | Password          |

The login form is prefilled with these credentials for fast access.

## Cloud Agent boot

Cloud Agent Builds run `.cursor/install.sh`, then `.cursor/fetch-skills.sh`.
The install hook provisions a cold image. On a warm snapshot it skips apt,
ruby-build, db:prepare, and tailwind when Ruby, bundle, and Postgres are
already usable. If `RAILS_MASTER_KEY` is set, `install.sh` writes gitignored
`test/dummy/config/master.key` so dummy credentials decrypt. Fetch-skills
always runs last. `.cursor/start.sh` starts PostgreSQL on each boot. Rebuild
with Draft off to load a new pack. See
[Cursor skills in Cloud Agents](docs/cursor-skills.md).

## Architecture

### Root Recording Pattern

This template follows RecordingStudio's root recording pattern:

- **Workspace** is the top-level recordable
- A root `RecordingStudio::Recording` wraps the Workspace
- The admin user has root-level admin access via `RecordingStudio::Access`
- `Current.actor` is set from `current_user` (Devise) in `ApplicationController`

### Extending RecordingStudio

To add new recordable types:

1. Create your model (e.g., `Page`, `Comment`)
2. Register it in `config/initializers/recording_studio.rb`:
   ```ruby
   RecordingStudio.configure do |config|
     config.recordable_types = ["Workspace", "YourNewType"]
   end
   ```
3. Leave optional behavior off by default, then opt into capabilities on the specific recordable models that need them:
   ```ruby
   class YourNewType < ApplicationRecord
     include RecordingStudio::Capabilities::Commentable.to
   end
   ```
4. If you want per-device root persistence, wire it explicitly in your controller layer:
   ```ruby
   class ApplicationController < ActionController::Base
     include RecordingStudio::Concerns::DeviceSessionConcern
   end
   ```
5. Create recordings under the root:
   ```ruby
   root_recording.record(YourNewType) do |record|
     record.title = "Example"
   end
   ```

### Capabilities

Comments are off until you enable them on a recordable type:

```ruby
class Page < ApplicationRecord
  recording_studio_recordable label: "Page", root: true

  include RecordingStudio::Capabilities::Commentable.to
end
```

Installing `recording_studio_commentable` registers `:commentable` at boot. It does not enable it.

### FlatPack UI Components

All views use FlatPack ViewComponents. Available components include:

- `FlatPack::Button::Component` — Buttons (`:primary`, `:secondary`, `:ghost`)
- `FlatPack::Card::Component` — Cards (`:default`, `:elevated`, `:outlined`)
- `FlatPack::Alert::Component` — Alerts (`:success`, `:error`, `:warning`, `:info`)
- `FlatPack::Badge::Component` — Status badges
- `FlatPack::Table::Component` — Data tables
- `FlatPack::TextInput::Component`, `EmailInput`, `PasswordInput` — Form inputs
- `FlatPack::Breadcrumb::Component` — Navigation breadcrumbs
- `FlatPack::Navbar::Component` — Navigation sidebar

See the [FlatPack README](https://github.com/bowerbird-app/flatpack) for full documentation.

## Tech Stack

| Component       | Version |
|-----------------|---------|
| Ruby            | 3.3+    |
| Rails           | 8.1+    |
| PostgreSQL      | 16      |
| TailwindCSS     | 4       |
| RecordingStudio | v7.7.1 (pinned in `Gemfile` and `test/dummy/Gemfile`; gemspec `>= 7.0`, `< 8.0`) |
| RecordingStudioAccessible | v0.54.0 (pinned in `Gemfile` and `test/dummy/Gemfile`) |
| RecordingStudioTrashable | v1.2.0 (`require: false`; Accessible query-only companion) |
| RecordingStudioMetrics | v0.9.1 (`require: false`; Trashable resolution companion) |
| FlatPack        | v0.1.378 (pinned in `Gemfile` and `test/dummy/Gemfile`) |
| Devise          | latest  |

## Documentation

For a host-app focused walkthrough of installation, request flow, and service methods, see [docs/RS_COMMENTABLE_GUIDE.md](docs/RS_COMMENTABLE_GUIDE.md). Upgrade notes live in [docs/UPGRADING.md](docs/UPGRADING.md). Cloud Agent boot and the fetched skill pack are in [docs/cursor-skills.md](docs/cursor-skills.md).

The README, [docs/RS_COMMENTABLE_GUIDE.md](docs/RS_COMMENTABLE_GUIDE.md), and the dummy app are the source of truth for the Recording Studio addon workflow.
