#!/usr/bin/env bash
set -Eeuo pipefail

# Dotfiles linking script
# Links dotfiles from this repository to their target locations

# Parse command line arguments
DRY_RUN=false
VERBOSE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --verbose|-v)
            VERBOSE=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --dry-run    Show what would be linked without making changes"
            echo "  --verbose    Show detailed output"
            echo "  --help       Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Dotfile linking configuration
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$HOME"

is_osx() {
    [ "$(uname -s)" = Darwin ]
}

# Files to link - whitelist approach
DOTFILES_TO_LINK=(
    # Shell configuration
    "config/alias"
    "config/env"

    # Git configuration
    "config/gitconfig"
    "config/gitignore"

    # Development tools
    "config/ctags"
    "config/ackrc"
    "config/curlrc"
    "config/railsrc"
    "config/default-gems"

    # Claude Code configuration
    ".claude/settings.json"
    ".claude/CLAUDE.md"
    ".claude/statusline-command.sh"

    # PI agent configuration
    ".pi/agent/APPEND_SYSTEM.md"
    ".pi/agent/AGENTS.md"
    ".pi/agent/mcp.json"

    # Codex CLI configuration
    ".codex/AGENTS.md"
    ".codex/hooks.json"

    # OpenCode configuration (shared instructions and commands stay symlinked)
    "config/opencode/opencode.json"
    "config/opencode/cli.json"
    "config/opencode/AGENTS.md"
)

# macOS-only files. On Linux (Omarchy) the shell is bash, the terminal config is
# theme-managed by Omarchy, and tmux/AeroSpace are not used.
OSX_DOTFILES_TO_LINK=(
    "config/zshrc"
    "config/gitconfig.macos"
    "config/tmux.conf"
    "config/aerospace.toml"
)

# Linux-only files (see OSX_DOTFILES_TO_LINK)
LINUX_DOTFILES_TO_LINK=(
    "config/gitconfig.linux"
    "config/starship.toml.tpl"
)

# Directories to link recursively (individual files get symlinked)
DIRECTORIES_TO_LINK=(
    "config/nvim"
    "config/herdr"
    "config/scripts"
)

# macOS-only directories (see OSX_DOTFILES_TO_LINK)
OSX_DIRECTORIES_TO_LINK=(
    "config/alacritty"
    "config/ghostty"
)

# Directories whose immediate children get symlinked individually into an
# existing target directory. Used for skill and PI extension dirs so entries
# managed by others (e.g. Omarchy's ~/.claude/skills/omarchy) survive alongside
# ours and never land inside this repo.
DIRECTORY_CHILDREN_TO_LINK=(
    ".claude/skills"
    ".pi/agent/skills"
    ".pi/agent/extensions"
    # Symlink into .claude/skills — Claude Code and Codex share one skill set
    ".codex/skills"
)

# macOS-only children of DIRECTORY_CHILDREN_TO_LINK. Omarchy ships its own PI
# web tools, header and footer, and PI refuses to start when two extensions
# register the same tool name. The gesso and hacktopus skills drive binaries that
# are installed only on the Mac.
OSX_DIRECTORY_CHILDREN=(
    ".pi/agent/extensions/web.ts"
    ".pi/agent/extensions/ui.ts"
    ".claude/skills/gesso"
    ".claude/skills/hacktopus"
    ".codex/skills/gesso"
    ".codex/skills/hacktopus"
)

# Directories to link as a single symlink (entire directory)
DIRECTORY_SYMLINKS=(
    ".claude/commands"
    ".claude/hooks"
    ".pi/agent/agents"
    ".codex/hooks"
    "config/opencode/commands"
    # .claude/commands re-exposed as skills. Codex dropped custom prompts, and
    # ~/.agents/skills is read by Codex but not by Claude, so these reach Codex
    # without showing up twice in Claude. Linked per skill to leave any
    # externally managed skills in ~/.agents/skills alone.
    ".agents/skills/log-session"
    ".agents/skills/log-session-note"
    ".agents/skills/open-pr"
    ".agents/skills/work"
    ".agents/skills/quick-win"
    ".agents/skills/fix-pr"
    ".agents/skills/correct"
    ".agents/skills/blast-radius"
    ".agents/skills/no-comments"
    ".agents/skills/handoff"
    ".agents/skills/to-tickets"
    # Claude gets these guides from the cloudflare plugin in .claude/settings.json
    ".agents/skills/cloudflare"
    # Third-party skill libraries (git submodules). Outside every harness's
    # skill discovery path on purpose: router skills read from here on demand.
    ".agents/skill-library"
)

log_info() {
    echo "→ $1"
}

log_verbose() {
    if [ "$VERBOSE" = true ]; then
        echo "  $1"
    fi
}

log_dry_run() {
    if [ "$DRY_RUN" = true ]; then
        echo "[DRY RUN] $1"
    fi
}

get_target_path() {
    local relative_path="$1"

    # Handle special cases
    case "$relative_path" in
        .claude/*)
            # Claude config goes to ~/.claude/
            echo "$TARGET_DIR/${relative_path}"
            ;;
        .pi/*)
            # PI agent config goes to ~/.pi/
            echo "$TARGET_DIR/${relative_path}"
            ;;
        .codex/*)
            # Codex CLI config goes to ~/.codex/
            echo "$TARGET_DIR/${relative_path}"
            ;;
        .agents/*)
            # Cross-agent skills go to ~/.agents/
            echo "$TARGET_DIR/${relative_path}"
            ;;
        config/nvim/*)
            # Neovim config goes to ~/.config/nvim/
            echo "$TARGET_DIR/.${relative_path}"
            ;;
        config/opencode/*)
            echo "$TARGET_DIR/.${relative_path}"
            ;;
        config/scripts/*)
            # Scripts go to ~/.config/scripts/
            echo "$TARGET_DIR/.${relative_path}"
            ;;
        config/ghostty/*)
            # Ghostty config goes to ~/.config/ghostty/
            echo "$TARGET_DIR/.${relative_path}"
            ;;
        config/herdr/*)
            # Herdr config goes to ~/.config/herdr/
            echo "$TARGET_DIR/.${relative_path}"
            ;;
        config/gitconfig)
            echo "$TARGET_DIR/.gitconfig"
            ;;
        config/gitconfig.macos|config/gitconfig.linux)
            # Both land on the same path; ~/.gitconfig includes it
            echo "$TARGET_DIR/.gitconfig.os"
            ;;
        config/starship.toml.tpl)
            # Omarchy renders user templates from here on each theme change
            echo "$TARGET_DIR/.config/omarchy/themed/starship.toml.tpl"
            ;;
        config/gitignore)
            echo "$TARGET_DIR/.gitignore"
            ;;
        config/default-gems)
            echo "$TARGET_DIR/.default-gems"
            ;;
        config/*)
            # Other config files get dot prefix of just the filename
            local file_name="$(basename "$relative_path")"
            echo "$TARGET_DIR/.$file_name"
            ;;
        *)
            # Default: add dot prefix
            echo "$TARGET_DIR/.$(basename "$relative_path")"
            ;;
    esac
}

create_symlink() {
    local source="$1"
    local target="$2"
    local relative_path="$3"

    # Ensure target directory is a real directory (not a symlink)
    local target_dir="$(dirname "$target")"
    if [ -L "$target_dir" ]; then
        # Parent is a symlink (e.g. from a previous directory symlink config).
        # Replace it with a real directory so we can create symlinks inside it.
        if [ "$DRY_RUN" = true ]; then
            log_dry_run "Would replace directory symlink with real directory: $target_dir"
        else
            rm "$target_dir"
            mkdir -p "$target_dir"
            log_verbose "Replaced directory symlink with real directory: $target_dir"
        fi
    elif [ ! -d "$target_dir" ]; then
        if [ "$DRY_RUN" = true ]; then
            log_dry_run "Would create directory: $target_dir"
        else
            mkdir -p "$target_dir"
            log_verbose "Created directory: $target_dir"
        fi
    fi

    # Handle existing files/symlinks
    if [ -e "$target" ] || [ -L "$target" ]; then
        if [ -L "$target" ]; then
            local current_link="$(readlink "$target")"
            if [ "$current_link" = "$source" ]; then
                log_verbose "Already linked: $target -> $source"
                return 0  # Already linked correctly
            else
                if [ "$DRY_RUN" = true ]; then
                    log_dry_run "Would remove old symlink: $target -> $current_link"
                else
                    rm "$target"
                    log_verbose "Removed old symlink: $target"
                fi
            fi
        else
            if [ "$DRY_RUN" = true ]; then
                log_dry_run "Would backup existing file: $target -> $target.backup"
            else
                mv "$target" "$target.backup"
                log_verbose "Backed up existing file: $target -> $target.backup"
            fi
        fi
    fi

    # Create the symlink
    if [ "$DRY_RUN" = true ]; then
        log_dry_run "Would create symlink: $target -> $source"
    else
        ln -s "$source" "$target"
        log_info "Linked: $relative_path -> $target"
    fi
}

link_file() {
    local relative_path="$1"
    local source="$DOTFILES_DIR/$relative_path"

    if [ ! -e "$source" ]; then
        echo "Warning: Source file does not exist: $source"
        return 1
    fi

    local target="$(get_target_path "$relative_path")"
    create_symlink "$source" "$target" "$relative_path"
}

link_directory() {
    local relative_path="$1"
    local source_dir="$DOTFILES_DIR/$relative_path"

    if [ ! -d "$source_dir" ]; then
        echo "Warning: Source directory does not exist: $source_dir"
        return 1
    fi

    log_verbose "Linking directory: $relative_path"

    # Find all files in the directory (excluding symlinks)
    while IFS= read -r -d '' file; do
        # Skip if file is a symlink or doesn't exist
        if [ -L "$file" ]; then
            log_verbose "Skipping symlink: $file"
            continue
        fi

        if [ ! -e "$file" ]; then
            log_verbose "Skipping non-existent file: $file"
            continue
        fi

        local file_relative="${file#$DOTFILES_DIR/}"
        local target="$(get_target_path "$file_relative")"
        create_symlink "$file" "$target" "$file_relative"
    done < <(find "$source_dir" -type f -print0)
}

child_linked_on_this_os() {
    local child_relative="$1" osx_only
    is_osx && return 0
    for osx_only in "${OSX_DIRECTORY_CHILDREN[@]}"; do
        [ "$osx_only" = "$child_relative" ] && return 1
    done
    return 0
}

link_directory_children() {
    local relative_path="$1"
    local source_dir="$DOTFILES_DIR/$relative_path"

    if [ ! -d "$source_dir" ]; then
        echo "Warning: Source directory does not exist: $source_dir"
        return 1
    fi

    log_verbose "Linking children of directory: $relative_path"

    local target current_link
    for target in "$TARGET_DIR/$relative_path"/*; do
        [ -L "$target" ] || continue
        current_link="$(readlink "$target")"
        case "$current_link" in
            "$source_dir"/*)
                [ -e "$current_link" ] && child_linked_on_this_os "${current_link#"$DOTFILES_DIR"/}" && continue
                if [ "$DRY_RUN" = true ]; then
                    log_dry_run "Would remove stale symlink: $target -> $current_link"
                else
                    rm "$target"
                    log_verbose "Removed stale symlink: $target"
                fi
                ;;
        esac
    done

    local child
    for child in "$source_dir"/*; do
        [ -e "$child" ] || continue
        local child_relative="${child#$DOTFILES_DIR/}"
        child_linked_on_this_os "$child_relative" || continue
        local target="$(get_target_path "$child_relative")"
        create_symlink "$child" "$target" "$child_relative"
    done
}

link_directory_as_symlink() {
    local relative_path="$1"
    local source="$DOTFILES_DIR/$relative_path"
    local target="$(get_target_path "$relative_path")"

    if [ ! -d "$source" ]; then
        echo "Warning: Source directory does not exist: $source"
        return 1
    fi

    # Create parent directory if needed
    local target_parent="$(dirname "$target")"
    if [ ! -d "$target_parent" ]; then
        if [ "$DRY_RUN" = true ]; then
            log_dry_run "Would create directory: $target_parent"
        else
            mkdir -p "$target_parent"
            log_verbose "Created directory: $target_parent"
        fi
    fi

    # Check if target already exists
    if [ -L "$target" ]; then
        local current_link="$(readlink "$target")"
        if [ "$current_link" = "$source" ]; then
            log_verbose "Already linked: $target -> $source"
            return 0
        else
            if [ "$DRY_RUN" = true ]; then
                log_dry_run "Would remove old symlink: $target -> $current_link"
            else
                rm "$target"
                log_verbose "Removed old symlink: $target"
            fi
        fi
    elif [ -d "$target" ]; then
        if [ "$DRY_RUN" = true ]; then
            log_dry_run "Would backup existing directory: $target -> $target.backup"
        else
            mv "$target" "$target.backup"
            log_verbose "Backed up existing directory: $target -> $target.backup"
        fi
    fi

    # Create the symlink
    if [ "$DRY_RUN" = true ]; then
        log_dry_run "Would create directory symlink: $target -> $source"
    else
        ln -s "$source" "$target"
        log_info "Linked directory: $relative_path -> $target"
    fi
}

SECRETS_FILE="$TARGET_DIR/.secrets/vars"

uses_bash() {
    [ "$(basename "${SHELL:-}")" = bash ]
}

# Ensure ~/.secrets/vars exists (never tracked, never overwritten) and that
# bash sources it. zsh loads it from config/zshrc.
setup_secrets() {
    if [ ! -e "$SECRETS_FILE" ]; then
        if [ "$DRY_RUN" = true ]; then
            log_dry_run "Would create secrets file: $SECRETS_FILE"
        else
            mkdir -p "$(dirname "$SECRETS_FILE")"
            chmod 700 "$(dirname "$SECRETS_FILE")"
            (umask 077 && echo "# export NAME=value" > "$SECRETS_FILE")
            log_info "Created secrets file: $SECRETS_FILE"
        fi
    else
        log_verbose "Secrets file exists: $SECRETS_FILE"
    fi

    uses_bash || return 0

    local bashrc="$TARGET_DIR/.bashrc"
    local source_line='[[ -r ~/.secrets/vars ]] && source ~/.secrets/vars'
    if [ -f "$bashrc" ] && grep -Fqx "$source_line" "$bashrc"; then
        log_verbose "Secrets already sourced in $bashrc"
    elif [ "$DRY_RUN" = true ]; then
        log_dry_run "Would append secrets source line to $bashrc"
    else
        printf '\n# Secrets (not tracked in dotfiles)\n%s\n' "$source_line" >> "$bashrc"
        log_info "Added secrets source line to $bashrc"
    fi
}

setup_bash_aliases() {
    uses_bash || return 0

    local bashrc="$TARGET_DIR/.bashrc"
    local source_line='[[ -r ~/.alias ]] && source ~/.alias'
    if [ -f "$bashrc" ] && grep -Fqx "$source_line" "$bashrc"; then
        log_verbose "Aliases already sourced in $bashrc"
    elif [ "$DRY_RUN" = true ]; then
        log_dry_run "Would append alias source line to $bashrc"
    else
        printf '\n# Dotfiles aliases\n%s\n' "$source_line" >> "$bashrc"
        log_info "Added alias source line to $bashrc"
    fi
}

# Starship (Omarchy's bash prompt) reads the copy Omarchy renders from
# config/starship.toml.tpl, so it follows the current theme's colors.
link_starship_config() {
    is_osx && return 0

    create_symlink "$TARGET_DIR/.local/state/omarchy/current/theme/starship.toml" \
        "$TARGET_DIR/.config/starship.toml" "starship.toml (rendered by Omarchy)"
}

# Main execution
if [ "$DRY_RUN" = true ]; then
    echo "=== DRY RUN MODE - No changes will be made ==="
    echo ""
fi

if [ "$VERBOSE" = true ] || [ "$DRY_RUN" = true ]; then
    echo "Dotfiles directory: $DOTFILES_DIR"
    echo "Target directory: $TARGET_DIR"
    echo ""
fi

if [ "$DRY_RUN" = true ]; then
    log_dry_run "Would check out the skill library submodules"
else
    git -C "$DOTFILES_DIR" submodule update --init
fi

log_info "Linking dotfiles..."
echo ""

if is_osx; then
    DOTFILES_TO_LINK+=("${OSX_DOTFILES_TO_LINK[@]}")
    DIRECTORIES_TO_LINK+=("${OSX_DIRECTORIES_TO_LINK[@]}")
else
    DOTFILES_TO_LINK+=("${LINUX_DOTFILES_TO_LINK[@]}")
    log_verbose "Not macOS: skipping ${OSX_DOTFILES_TO_LINK[*]} ${OSX_DIRECTORIES_TO_LINK[*]}"
fi

# Link individual files
for file in "${DOTFILES_TO_LINK[@]}"; do
    link_file "$file"
done

# Link directories (individual files)
for dir in "${DIRECTORIES_TO_LINK[@]}"; do
    link_directory "$dir"
done

# Link directory children individually
for dir in "${DIRECTORY_CHILDREN_TO_LINK[@]}"; do
    link_directory_children "$dir"
done

# Link directories as symlinks (entire directory)
for dir in "${DIRECTORY_SYMLINKS[@]}"; do
    link_directory_as_symlink "$dir"
done

setup_secrets
setup_bash_aliases
link_starship_config

# Never link editable plugin source into the running OpenCode service.
if [ "$DRY_RUN" = true ]; then
    log_dry_run "Would validate and activate an isolated OpenCode plugin release"
else
    node "$DOTFILES_DIR/config/opencode/deploy-plugin.mjs"
fi

echo ""
if [ "$DRY_RUN" = true ]; then
    echo "✓ Dry run complete - no changes were made"
else
    log_info "✓ Dotfiles linked successfully"
fi
