# Fitly

<img width="1486" height="915" alt="image" src="https://github.com/user-attachments/assets/ab66defd-52c1-452f-aa05-b83225d7057d" />

A modern Rails app for tracking fitness activities — weight lifting, running,
cycling, swimming, walks — on weekly and monthly calendars with configurable,
color-coded blocks per activity type.

- **Rails 8** with Hotwire (Turbo + Stimulus), Propshaft, and import maps
- **SQLite** database, **ViewComponent** UI, **RSpec** test suite
- Rails 8 built-in **authentication** (multi-user; each user's data is scoped)
- Omakase Ruby styling (`rubocop-rails-omakase`)

## Requirements

- Ruby 3.4.7 (pinned in `.ruby-version`; installed here via rbenv)
- A Chrome/Chromium binary for the JS system specs (Cuprite)
- Podman (optional) for the production-like container run

## Getting started (native development)

```bash
bin/setup            # installs gems, prepares the DB, then starts the server
```

`bin/setup` runs `bundle install` and `bin/rails db:prepare` (which loads
`db/seeds.rb`) and then launches `bin/dev`. Pass `--skip-server` to set up
without starting it. To run the server on its own afterwards:

```bash
bin/dev              # starts the Puma server on http://localhost:3000
```

Doing it by hand instead:

```bash
bundle install
bin/rails db:prepare
bin/dev
```

A demo account is seeded in development:

- **Email:** `demo@fitly.test`
- **Password:** `password`

Or click **Create an account** on the sign-in page to register your own user.
Every new account is seeded with a starter set of color-coded activity types
(Weight Lifting, Running, Cycling, Swimming, Walking) that you can rename,
recolor, and add to under **Activity Types**.

## Using the app

- The home page is your **calendar**. Toggle **Month** / **Week** and page
  through time with the arrows; navigation swaps only the grid via a Turbo Frame.
- Click the **+** on any day (or **Log activity**) to record an activity in a
  modal. Saving updates the calendar in place via Turbo Streams.
- Each activity shows as a chip colored by its activity type. Manage types and
  their colors under **Activity Types**.

## Testing

```bash
bundle exec rspec          # model, component, request, and system specs
bin/rubocop                # Omakase style check
```

System specs run headless Chrome through Cuprite and exercise the full Hotwire
flow (sign up → log activity → see the chip appear → navigate the calendar).

## Production-like run with Podman

The Rails-generated `Dockerfile` builds a production image (assets precompiled,
non-root, served by Thruster on port 80). `compose.yaml` wires it up with a
named volume so the SQLite databases under `/rails/storage` persist.

```bash
RAILS_MASTER_KEY=$(cat config/master.key) podman-compose up --build
```

Then open <http://localhost:3000>. Data survives `podman-compose down` / `up`
because it lives in the `fitly_storage` volume. Plain `podman` works too:

```bash
podman build -t fitly .
podman run -d -p 3000:80 \
  -e RAILS_MASTER_KEY=$(cat config/master.key) \
  -v fitly_storage:/rails/storage \
  --name fitly fitly
```

> Note: rootless Podman needs a working OCI runtime (`crun`/`runc`) and a
> compatible storage driver. On some hosts an older `crun` fails to create
> containers (e.g. `mtab symlink: value too large for defined data type`);
> updating `crun` or switching the storage driver resolves it.

## Project layout highlights

- `app/models/calendar.rb` — plain Ruby object that builds the month/week grid
  and preloads activities grouped by day
- `app/components/` — `Calendar::GridComponent`, `Calendar::DayComponent`,
  `ActivityChipComponent`
- `app/javascript/controllers/` — Stimulus `dialog` (modal) and `color_picker`
  (live activity-type preview) controllers
