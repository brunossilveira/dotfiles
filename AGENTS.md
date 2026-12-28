# AGENTS.md

Personal dotfiles repo. Config files are symlinked to `$HOME` via `link.sh`.

## Dotfiles / config

- These dotfiles run on BOTH macOS and Omarchy (Arch Linux). Never put OS-specific settings (credential helpers, paths, shells, zsh) in shared files. Use per-OS includes or conditionals (see the `link.sh` and git credential notes below).
- Prefer the simplest fix (untrack a file, remove a symlink) over new system-level layers or anything that needs sudo.
- Stay strictly in scope. Do not change aliases or unrelated config unless asked.

## Non-obvious

- `link.sh` uses a **whitelist** — new files must be added to its whitelist array before they'll be linked.
- `link.sh` is OS-aware: entries in the `OSX_*` arrays (zshrc, tmux.conf, aerospace, alacritty,
  ghostty) are skipped on Linux. On Omarchy the shell is bash and Ghostty is theme-managed.
- The Omarchy bash prompt is starship. `config/starship.toml.tpl` is an Omarchy user template
  (linked into `~/.config/omarchy/themed/`), so `{{ accent }}` etc. are filled from the theme on
  every `omarchy theme set` into `~/.local/state/omarchy/current/theme/starship.toml`, which
  `~/.config/starship.toml` symlinks to. Edit the template, then re-set the theme to apply.
- Skill dirs (`.claude/skills`, `.pi/agent/skills`, `.codex/skills`) are linked **per child**, not as
  one directory symlink, so Omarchy's own `omarchy*` skill symlinks survive in place.
- `.pi/agent/extensions` is linked per child for the same reason: Omarchy drops its own `omarchy`
  extension package into `~/.pi/agent/extensions`. Where Omarchy's extensions overlap ours, Omarchy's
  win: `web.ts` (same `web_search`/`web_fetch` tool names, and PI refuses to start on a duplicate tool)
  and `ui.ts` (header and footer) are in `OSX_DIRECTORY_CHILDREN` in `link.sh` and are not linked on
  Linux. Add a new extension there if Omarchy already provides the same thing.
- Git credential helper is OS-specific: `config/gitconfig` includes `~/.gitconfig.os`, which
  `link.sh` points at `config/gitconfig.macos` (osxkeychain) or `config/gitconfig.linux`
  (`gh auth git-credential`). Put other OS-only git settings there, not in `config/gitconfig`.
- `./link.sh --dry-run` to preview changes before applying.
- Secrets live in `~/.secrets/vars` (never tracked, never commit).
- After `brew install <pkg>`, add it to `Brewfile` to persist across machines.
- Neovim uses Lazy.nvim with modular plugin specs in `config/nvim/lua/plugins/`.
- Four agents share one config set: `.claude/` (Claude Code), `.pi/` (PI), `.codex/` (Codex CLI),
  `config/opencode/` (OpenCode V2).
  **Nothing is copied between them — every shared thing is a symlink, so editing the one real file
  updates all four.** Keep it that way when adding anything new.
  Executable plugins are the exception: OpenCode loads validated release snapshots, never editable source.
  - Global instructions: `.agents/AGENTS.md` is the one real file. `.claude/CLAUDE.md`,
    `.codex/AGENTS.md`, and `.pi/agent/AGENTS.md` symlink to it. The `CLAUDE.md` name has to stay:
    Claude Code reads `AGENTS.md` only at project level, never `~/.claude/AGENTS.md`.
  - Project instructions: this file (`AGENTS.md`). There is no root `CLAUDE.md`; Claude Code reads
    `AGENTS.md` because `.claude/settings.json` sets the `cc-plugin-agents-md@builtin` option
    `instructionFiles` to `claude-md-and-agents-md` (the repo's `.claude/CLAUDE.md` would otherwise
    count as a project `CLAUDE.md` and suppress `AGENTS.md`).
  - Skills: `.claude/skills/` is canonical (some entries symlink on into `.pi/agent/skills/`).
    `.codex/skills` symlinks the whole directory, so a new skill reaches Codex automatically.
  - Skill library: `.agents/skill-library/` holds third-party skill collections as git submodules
    (`link.sh` checks them out and links the directory to `~/.agents/skill-library`). No harness
    discovers skills there, so its hundreds of `SKILL.md` files cost no context. Router skills index
    the guides and read them on demand: one per domain (`game-design`, `unreal-engine`, `3d-art`,
    `design-craft`, `copywriting`, `video-making`, `marketing`) and one per craft that serves
    several domains (`storytelling`, `art-direction`, `color-theory`, `lighting`, `cinematography`,
    `typography`, `animation`, `audio`, `image-generation`, `seo`, `growth`, `analytics`, `pricing`,
    `email`, `community`, `sales`). A craft owns its guides and domain routers point to the craft
    skill by name, so the craft triggers without its domain. To expose another guide, add a row to a
    router; never copy or link a library skill into a discovered skills directory.
    Exception: the `cloudflare` router is in `.agents/skills/`, not `.claude/skills/`, because Claude
    installs the same repo as a plugin (`cloudflare@cloudflare` in `.claude/settings.json`), which
    also brings the Cloudflare MCP server. The others register that server separately: PI in
    `.pi/agent/mcp.json`, OpenCode in `config/opencode/opencode.json`, and Codex per machine with
    `codex mcp add`, because its config is untracked. Each one needs its own sign-in per machine.
    Update the libraries with `git submodule update --remote`, then check that every router path
    still resolves.
  - Slash commands: canonical file is `.agents/skills/<name>/SKILL.md`; `.claude/commands/<name>.md`
    symlinks to it. Codex 0.144 dropped custom prompts (`~/.codex/prompts` is dead) and reads
    `~/.agents/skills` instead — which Claude does not read, so they don't list twice in Claude.
  - Hooks: `.claude/hooks/deny-rm-rf.jq` is canonical; `.codex/hooks/` symlinks to it. Both
    harnesses take the same payload and the same `hookSpecificOutput.permissionDecision` reply.
    `verify-on-stop.py` is wired into Codex and OpenCode only, on purpose: Claude checks its own
    work, so there the Stop hook added turns without finding bugs.
  - OpenCode: `config/opencode/AGENTS.md` and `commands` symlink to the shared sources.
    Skills are discovered natively from `~/.claude/skills` and `~/.agents/skills`; do not add
    another skill tree. Its `shared-harness` plugin reads PI's agent prompts and invokes the
    existing jq/Python hooks. Verification is a pre-response reminder, not a blocking Stop hook.
    Memory indexes reuse `.pi/memory/MEMORY.md` (global and project); no new memory store.
    Native web/worktree tools remain native. PI's `.worktreeinclude` and automatic cleanup,
    custom UI, Claude LSP plugins, and app-specific computer-use integrations are not ported.
    Install check tools with `npm ci --prefix config/opencode --ignore-scripts`.
    Validate with `npm --prefix config/opencode run check`; deploy with
    `node config/opencode/deploy-plugin.mjs` (also called by `link.sh`). Deployment stages a
    snapshot, typechecks it, runs adapter and shared-hook tests, then atomically switches the
    live symlink. Failed checks leave the active release unchanged. `--check` validates only.
    Never point `~/.config/opencode/plugins/shared-harness.js` at editable repository source or
    edit files under `~/.local/share/opencode/dotfiles-plugins/`. A pre-response hook previously
    crashed every prompt after an untested live edit; preserve this activation gate.
- PI itself is pinned by the `@earendil-works/pi-coding-agent` version in `.pi/check/package.json`, and
  `install/pi.sh` installs exactly that version (through mise where mise manages `pi`, npm otherwise).
  PI loads extensions with types stripped, so an extension written against an older API loads cleanly
  and then misbehaves. After editing an extension or bumping the pin, install the check tools with
  `npm ci --prefix .pi/check --ignore-scripts` and run `npm --prefix .pi/check run check`: it typechecks
  the extensions against the pinned PI types, runs their unit tests, and loads every repo extension in
  the installed PI under an isolated agent dir with no provider credentials.
  Tests for a top-level extension file go in `.pi/check/tests/`, not beside it: PI loads every top-level
  `.ts` file in the extensions dir as an extension.
- PI runs on subscription plans only. `.pi/agent/extensions/subscription-only.ts` empties the model
  list of every provider that is not signed in with an account and aborts any request to one, so API
  keys and cloud credentials exported in the shell (`OPENAI_API_KEY`, `AI_GATEWAY_API_KEY`, AWS keys)
  never bill a PI turn. Sign in per machine with `pi auth login <provider>` (`openai-codex`,
  `anthropic`, `google-ai-ultra`); credentials stay in the untracked `~/.pi/agent/auth.json`. PI still
  sends a request when a `before_provider_request` handler throws, so that handler aborts first.
- PI packages (`pi-subagents`, `pi-intercom`, `pi-mcp-adapter`, `pi-context-view`) are pinned in
  `install/pi.sh`, which `pi install`s them into the machine-local `~/.pi/agent/settings.json`.
  Subagent role models are tracked in `.pi/agent/subagents.json`, keyed by the parent session's
  provider (`agentOverridesByProvider`). It names only subscription providers, and the reviewer
  always runs on a different provider from the session that wrote the change.
  `install/pi.sh` writes that file over the whole `subagents` key of the machine-local settings:
  edit the tracked file and rerun the script, never the live key. `pi-subagents` matches `model:`
  only by exact ID, so agent files name no model, and a role or provider the file does not list
  inherits the parent session's model.
- Codex follows *directory* symlinks but silently skips a symlinked `SKILL.md` — a skill's
  `SKILL.md` must be a real file or the skill vanishes with no error.
- Codex refuses to run a non-managed hook until it is trusted — run `/hooks` inside Codex after
  a fresh install, otherwise `.codex/hooks.json` silently does nothing.
- `~/.codex/config.toml` is deliberately **not** tracked or linked: Codex rewrites it with
  machine-local state (project trust, hook hashes, app paths), which conflicted between macOS and
  Linux. Each machine keeps its own real file.
- `.claude/settings.json` is tracked, but a git clean filter (`.gitattributes` + `[filter
  "claude-settings"]` in `config/gitconfig`) strips `model` and `modelSettings`, so `/model` and
  `/effort` choices never show as diffs and can't be committed from that file.
