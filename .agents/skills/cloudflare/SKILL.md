---
name: cloudflare
description: >-
  Index of Cloudflare's official guides, loaded on demand. This skill should be used when building, deploying or debugging anything on Cloudflare: Workers, Durable Objects, KV, R2, D1, Queues, the Agents SDK, Sandbox, web frameworks on Workers, the cf and Wrangler CLIs, Turnstile, Email Routing, Cloudflare One and Zero Trust; when choosing a Cloudflare product; when a proxied site shows a Cloudflare error page; or when auditing Core Web Vitals.
---

# Cloudflare

Route a Cloudflare task to the right guide without loading the rest.

## How to use

The guides are Cloudflare's own plugin, checked out under `~/.agents/skill-library/`:

- `C` = `~/.agents/skill-library/cloudflare-skills/skills`

1. Pick the one or two rows below that match the current problem and read `<path>/SKILL.md`.
   Read a second guide only when the first leaves a specific gap.
2. Read a guide's `references/` files only when its `SKILL.md` points to one for the task at hand.
3. Name the guides opened in one short line, then work from them.

The user's request and this repository's instructions take precedence over the guides. Ask before
installing the extra skills or packages a guide suggests. If a path is missing, run
`git -C ~/.dotfiles submodule update --init` and retry.

Cloudflare's APIs, limits and prices change often. Check them against
<https://developers.cloudflare.com/directory/index.md> before relying on a number or a signature.

## Choosing and setting up

| Need | Path |
|---|---|
| Which Cloudflare product fits, error pages, `52x` and 1xxx codes | `C/cloudflare` |
| The `cf` CLI: the default for new projects, and migrating from Wrangler | `C/cf-cli` |
| Projects that still have a `wrangler.jsonc`, `wrangler.json` or `wrangler.toml` | `C/wrangler` |
| Getting an existing app to a working local request | `C/cloudflare-app-bootstrap` |

## Workers

| Need | Path |
|---|---|
| Writing, reviewing or configuring production Workers | `C/workers-best-practices` |
| Local development and debugging | `C/workers-development` |
| CPU and memory profiling of deployed Workers | `C/workers-profiling` |
| Persistent state and coordination | `C/durable-objects` |
| Astro, SvelteKit, React Router, TanStack Start, Nuxt, Hono, SPAs | `C/frameworks-on-cloudflare` |
| Next.js | `C/nextjs-on-cloudflare` |

## Agents and sandboxes

| Need | Path |
|---|---|
| Stateful AI agents with the `agents` package | `C/agents-sdk` |
| Sandbox apps on `@cloudflare/sandbox@next` | `C/sandbox-next` |
| Sandbox apps on the stable package | `C/sandbox-stable` |
| Moving a Sandbox app from stable to next | `C/sandbox-migrate-to-next` |

## Data and platform services

| Need | Path |
|---|---|
| Analytics pipelines, Iceberg tables on R2, R2 SQL (Basin) | `C/basin` |
| Durable logs and streams (K2) | `C/k2` |
| Git-compatible versioned storage (Artifacts) | `C/artifacts` |
| Feature flags (Flagship) | `C/flagship` |
| Sending and routing email | `C/cloudflare-email-service` |

## Security, network and performance

| Need | Path |
|---|---|
| Bot verification with Turnstile | `C/turnstile-spin` |
| Zero Trust: Access, Gateway, WARP, Tunnel | `C/cloudflare-one` |
| Moving to Cloudflare One from another VPN, SWG or SASE vendor | `C/cloudflare-one-migrations` |
| Workers behind a Gateway HTTP Forward action | `C/gateway-workers` |
| Custom UDP filtering for Magic Transit | `C/programmable-flow-protection` |
| Core Web Vitals and Lighthouse audits | `C/web-perf` |
