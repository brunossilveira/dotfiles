#!/usr/bin/env bash
set -Eeuo pipefail

info() { echo "→ $1"; }

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
pi_package="@earendil-works/pi-coding-agent"
pi_version="$(jq -er --arg package "$pi_package" '.devDependencies[$package]' "$repo_root/.pi/check/package.json")"

info "Installing PI coding agent ${pi_version}..."

if mise which pi > /dev/null 2>&1; then
  mise use --global "pi@${pi_version}"
elif [[ "$(pi --version 2> /dev/null || true)" != "$pi_version" ]]; then
  npm install -g --ignore-scripts "${pi_package}@${pi_version}"
fi

installed_version="$(pi --version)"
if [[ "$installed_version" != "$pi_version" ]]; then
  echo "PI ${pi_version} expected, found ${installed_version}" >&2
  exit 1
fi

info "Installing PI packages..."
for package in \
  npm:pi-subagents@0.90.0 \
  npm:pi-intercom@0.19.0 \
  npm:pi-mcp-adapter@7.0.1 \
  npm:pi-context-view@0.8.4; do
  pi install "$package"
done

info "Applying tracked subagent models..."
settings="$HOME/.pi/agent/settings.json"
merged_settings="$(mktemp "${settings}.XXXXXX")"
trap 'rm -f "$merged_settings"' EXIT
jq --slurpfile subagents "$repo_root/.pi/agent/subagents.json" '.subagents = $subagents[0]' "$settings" > "$merged_settings"
mv "$merged_settings" "$settings"

# ~/.pi/agent/AGENTS.md is handled by link.sh — .pi/agent/AGENTS.md is a repo
# symlink to .agents/AGENTS.md, same as .codex/AGENTS.md.
