# Great Question repository

Read when the worktree is a checkout of the Great Question monorepo (it has
`next/api`, `next/web` and `next/ai`).

## What the VM covers

Only the **Next** apps: `next/api` (Rails), `next/web` (pnpm workspace) and
`next/ai` (pnpm), including the whole Next app running in a browser (see
"Run the real app and take screenshots"). The VM has Postgres 17, Redis 7, the
Temporal dev server, a headless Chromium for Playwright, a test database and a
seeded development database.

Not covered, so leave these to CI or the repo's Docker workflow from
`AGENTS.md`:

- The root Rails app: specs, lint and the dev server. Its image needs the
  sidekiq-pro gem credential, which the VM image does not have.
- Root-level tooling: `bin/packwerk check` (fails on a missing gem),
  `bin/ci/quality check` (needs the root app's Ruby) and whole-tree Steep.

The `make` targets in `next/Makefile` call `gq-compose`, so they start a Docker
stack. Run the underlying commands through `agent-vm exec` instead.

## Commands verified in the VM

Run each from the directory shown, inside the worktree.

| What | Directory | Command |
| --- | --- | --- |
| API specs | `next/api` | `agent-vm exec -- env SKIP_COVERAGE=1 bundle exec rspec <files>` |
| AI tests | `next/ai` | `agent-vm exec -- pnpm exec vitest run <files>` |
| Web app tests | `next/web` | `agent-vm exec -- env CI=true pnpm --filter @gq/app exec vitest run --maxWorkers=8 <files>` |
| Reload the API test schema | `next/api` | `agent-vm exec -- env RAILS_ENV=test DISABLE_DATABASE_ENVIRONMENT_CHECK=1 bin/rails db:drop db:create db:schema:load` |
| Reload the development schema | `next/api` | `agent-vm exec -- env RAILS_ENV=development SKIP_TEST_DATABASE=1 DISABLE_DATABASE_ENVIRONMENT_CHECK=1 bin/rails db:drop db:create db:schema:load db:seed` |
| Run an E2E spec with screenshots | `next/web` | see "Run the real app and take screenshots" |

`SKIP_COVERAGE=1` matters for any partial API run. Without it SimpleCov
enforces the full-suite coverage minimum and exits non-zero even when every
example passes.

`--maxWorkers=8` matters for the whole web suite (about 4,000 tests, about 90
seconds). At vitest's default the workers exceed the VM's memory and get
killed.

Creating a VM reloads both API databases when `next/api/db/structure.sql` or
`db/schema.rb` differs from what they were loaded from. Reload by hand after
either changes during the session (a new migration, a rebase), or when a spec
fails on a missing table or column, before blaming the change. Reload the
development schema only for E2E runs. Keep `SKIP_TEST_DATABASE=1`: without
it, Rails in development also reloads the test database. Do not run
`db:migrate` in development to catch up; it rewrites `db/structure.sql`.

The VM's environment points `AI_DATABASE_URL` at `gq_ai_development` and
`REDIS_URL` at Redis database 2. The whole `next/ai` suite (about 3,400 tests)
was verified with test-specific values:

    agent-vm exec -- env REDIS_URL=redis://127.0.0.1:6379/0 \
      AI_DATABASE_URL=postgres://gq:gq@127.0.0.1:5432/gq_ai_test pnpm test

## Run the real app and take screenshots

To show a UI change working, run a full-stack spec from `@gq/e2e` instead of
mounting components on a scratch page. A scratch page has no API, no login and
no saved data, so it proves only that the components render. From `next/web`:

    agent-vm exec -- env E2E_SCREENSHOTS=1 pnpm --filter @gq/e2e exec \
      playwright test tests/<spec>.spec.ts --reporter=line

- Playwright boots the real stack itself: Rails in development mode, the Vite
  app, the marketing site, the AI service and a fake Anthropic server. It
  stops them when the run ends. `tests/smoke.spec.ts` (one test) takes about
  40 seconds.
- Keep `--reporter=line`. The default HTML reporter serves its report after a
  failure, and the command never returns.
- Specs sign in with `loginAs(page, "alice")` from `helpers/auth.ts`, against
  the users in `helpers/seed-users.ts`. The development database is reseeded
  before every run (`SKIP_SEED=1` skips that).
- To capture a screen, use the `test` from `helpers/screenshots.ts` and call
  `capture("<feature>--<state>")` where the page shows the change. Write a
  new spec, or extend the one that covers the page.
- PNGs land in `next/web/packages/e2e/screenshots/<spec>/` on the host. They
  are committed, so a PR shows them as a visual diff. `E2E_SCREENSHOTS=1`
  rewrites every capture in the specs run. Restore with git the ones the
  change did not touch.
- The app is reachable only inside the VM. To look at it, read the PNGs.

Local E2E differs from CI in ways that fail specs a change did not touch:

- CI sets `SEEDER_SYNC=1`; pass it too (`env SEEDER_SYNC=1 …`), or
  `onboarding-flow` times out waiting for the seeder.
- `participant-themes` has only `darwin` screenshot baselines, so on the VM
  it fails and writes `*-linux.png` files into the worktree. Delete them; do
  not commit them.
- After a large run, the reseed in the global setup can fail on data that
  run left behind. Recreate the VM (`agent-vm rm`, then rerun) rather than
  debugging the seed.
- CI retries failed specs twice and local runs do not. Before blaming a
  change for a failure, rerun the spec without the change in a fresh VM.
- When `playwright.config.ts` supports `E2E_SKIP_MARKETING=1`, set it for
  specs other than `marketing-*`: the run is about a quarter faster and uses
  about 1 GB less.

## Known failures that are not the VM

The RPC error-path specs in `next/api` (8 of them) fail whenever Next runs
without the host app, in the VM or anywhere else. Treat those
as pre-existing, not as a regression from the change under test.

## Repo-specific behaviour

- Every `node_modules` folder under `next/web` and `next/ai` lives in the VM.
  On the host they are empty, so JavaScript tooling (tests, type checks,
  lint) runs through `agent-vm exec`.
- The base is keyed on `next/api/Gemfile.lock`, `next/web/pnpm-lock.yaml` and
  `next/ai/pnpm-lock.yaml`. A change to any of them triggers the lockfile
  warning, and creating the VM then runs the install, which takes longer. Schema changes do not: creating a VM reloads both the test and the
  seeded development database when the schema differs.
- Worktrees under the main checkout share the base's mount of the repo.
  Worktrees elsewhere get their own mount when their VM is created. Both work
  the same way from the caller's side.
- Repo scripts that make scratch worktrees (the Codex review script among them)
  remove them without `agent-vm rm`. Their VMs are deleted when the next VM is
  created.
