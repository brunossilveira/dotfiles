# Great Question repository

Read when the worktree is a checkout of the Great Question monorepo (it has
`next/api`, `next/web` and `next/ai`).

## What the VM covers

Only the **Next** apps: `next/api` (Rails), `next/web` (pnpm workspace) and
`next/ai` (pnpm). The VM has Postgres 17, Redis 7 and the Temporal dev server.

The root Rails app is **not** covered yet: it needs the sidekiq-pro gem
credential baked into its image. For root-app specs, lint and the dev server,
use the repo's Docker workflow from `AGENTS.md`.

The `make` targets in `next/Makefile` call `gq-compose`, so they start a Docker
stack. Run the underlying commands through `agent-vm exec` instead.

## Commands verified in the VM

Run each from the directory shown, inside the worktree.

| What | Directory | Command |
| --- | --- | --- |
| API specs | `next/api` | `agent-vm exec -- env SKIP_COVERAGE=1 bundle exec rspec <files>` |
| AI tests | `next/ai` | `agent-vm exec -- pnpm exec vitest run <files>` |
| Web app tests | `next/web` | `agent-vm exec -- env CI=true pnpm --filter @gq/app exec vitest run <files>` |

`SKIP_COVERAGE=1` matters for any partial API run. Without it SimpleCov
enforces the full-suite coverage minimum and exits non-zero even when every
example passes.

The VM's environment points `AI_DATABASE_URL` at `gq_ai_development` and
`REDIS_URL` at Redis database 2. The whole `next/ai` suite was verified with
test-specific values:

    agent-vm exec -- env REDIS_URL=redis://127.0.0.1:6379/0 \
      AI_DATABASE_URL=postgres://gq:gq@127.0.0.1:5432/gq_ai_test pnpm test

## Repo-specific behaviour

- The base is keyed on `next/api/Gemfile.lock`, `next/web/pnpm-lock.yaml` and
  `next/ai/pnpm-lock.yaml`. A change to any of them triggers the lockfile
  warning.
- Worktrees under the main checkout share the base's mount of the repo.
  Worktrees elsewhere get their own mount when their VM is created. Both work
  the same way from the caller's side.
