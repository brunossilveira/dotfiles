# Great Question repository

Read when the worktree is a checkout of the Great Question monorepo (it has
`next/api`, `next/web` and `next/ai`).

## What the VM covers

Only the **Next** apps: `next/api` (Rails), `next/web` (pnpm workspace) and
`next/ai` (pnpm). The VM has Postgres 17, Redis 7, the Temporal dev server and
a headless Chromium for Playwright.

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

`SKIP_COVERAGE=1` matters for any partial API run. Without it SimpleCov
enforces the full-suite coverage minimum and exits non-zero even when every
example passes.

`--maxWorkers=8` matters for the whole web suite (about 4,000 tests, about 90
seconds). At vitest's default the workers exceed the VM's memory and get
killed.

Creating a VM reloads the API test schema when `next/api/db/structure.sql` or
`db/schema.rb` differs from what its database was loaded from. Reload by hand
after either changes during the session (a new migration, a rebase), or when a
spec fails on a missing table or column, before blaming the change.

The VM's environment points `AI_DATABASE_URL` at `gq_ai_development` and
`REDIS_URL` at Redis database 2. The whole `next/ai` suite (about 3,400 tests)
was verified with test-specific values:

    agent-vm exec -- env REDIS_URL=redis://127.0.0.1:6379/0 \
      AI_DATABASE_URL=postgres://gq:gq@127.0.0.1:5432/gq_ai_test pnpm test

## Known failures that are not the VM

The RPC error-path specs in `next/api` (8 of them) fail whenever Next runs
without the host app, in the VM or anywhere else. Treat those
as pre-existing, not as a regression from the change under test.

## Repo-specific behaviour

- The base is keyed on `next/api/Gemfile.lock`, `next/web/pnpm-lock.yaml` and
  `next/ai/pnpm-lock.yaml`. A change to any of them triggers the lockfile
  warning. Schema changes do not; VM creation handles those.
- Worktrees under the main checkout share the base's mount of the repo.
  Worktrees elsewhere get their own mount when their VM is created. Both work
  the same way from the caller's side.
- Repo scripts that make scratch worktrees (the Codex review script among them)
  remove them without `agent-vm rm`. Their VMs are deleted when the next VM is
  created.
