# Dummy App

This Rails app exists to validate the Recording Studio addon template in a real host application.

## What It Covers

- Devise authentication with a seeded admin user
- `Current.actor` wiring for Recording Studio events
- Root workspace and root recording setup
- Recording Studio default layout and FlatPack page chrome
- Mounted `RecordingStudio::Engine` route behavior inside a host app

## Quick Start

```bash
bundle install
bin/rails db:setup
bin/dev
```

Then open the app and sign in with:

- Email: `admin@admin.com`
- Password: `Password`

## Useful Routes

- `/` - dummy app home page and template guidance
- `/recording_studio` - mounted Recording Studio engine
- `/users/sign_in` - Devise sign-in page
- `/up` - Rails health check

## Recording Studio API (dummy-only)

This dummy lets Recording Studio API clients provision so comment JSON tests can run.

- `config.authorize_write` allows a write when an actor is present. `create_root_recording!` calls it before a root exists. Token tests still provision `RecordingStudioApi::*` clients inside `AccessCreationContext`.
- Dummy `RecordingStudioApi` config sets `config.root_type = "Page"`. API 1.26 requires one root type on every API and removed `api_management_authorization_required`. The folder is recorded under the admin-owned page so a folder token uses that Page root.

## Why This App Exists

Use this app to verify the generated addon experience before renaming the gem or copying patterns into another host app. If a layout, route, asset source, or Recording Studio initializer change breaks here, the template likely needs adjustment before reuse.
