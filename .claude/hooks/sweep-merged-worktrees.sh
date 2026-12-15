#!/usr/bin/env bash
# Removes git worktrees whose pull request merged and that hold nothing unsaved,
# tearing down each one's Next dev stack first.
# Usage: sweep-merged-worktrees.sh <repo-or-worktree-path> [--dry-run]
set -u

repo=${1:?usage: sweep-merged-worktrees.sh <repo-or-worktree-path> [--dry-run]}
dry_run=0; [ "${2:-}" = "--dry-run" ] && dry_run=1
log="$HOME/.claude/hooks/sweep-merged-worktrees.log"

cd "$repo" || exit 1
main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')
[ -n "$main" ] || exit 1

exec 9>"$main/.git/sweep-merged-worktrees.lock"
flock -n 9 || exit 0

say() { [ "$dry_run" = 1 ] && echo "$*"; return 0; }
record() { echo "$(date '+%F %T') $*" >>"$log"; }

# Claude Code locks an agent's worktree as "claude agent <name> (pid N start S)",
# where S is field 22 of /proc/N/stat. Any other lock was set by a person.
lock_is_stale() {
  local pid start
  read -r pid start < <(sed -n 's/^claude agent .* (pid \([0-9]*\) start \([0-9]*\))$/\1 \2/p' <<<"$1")
  [ -n "${pid:-}" ] || return 1
  [ "$(awk '{print $22}' "/proc/$pid/stat" 2>/dev/null)" != "$start" ]
}

merged_at_head() {
  local dir=$1 branch=$2 head=$3 oid
  while read -r oid; do
    [ "$oid" = "$head" ] && return 0
    git -C "$dir" merge-base --is-ancestor "$head" "$oid" 2>/dev/null && return 0
  done < <(gh pr list --head "$branch" --state merged --json headRefOid --jq '.[].headRefOid' 2>/dev/null)
  return 1
}

sweep_one() {
  local dir=$1 head=$2 branch=$3 lock_state=$4 lock_reason=$5 name=${1##*/}
  [ "$dir" = "$main" ] && return
  [ -n "$branch" ] || { say "keep   $name (no branch)"; return; }
  if [ "$lock_state" = locked ] && ! lock_is_stale "$lock_reason"; then
    say "keep   $name (locked: ${lock_reason:-no reason})"; return
  fi
  local changes
  changes=$(git -C "$dir" status --porcelain 2>/dev/null) || { say "keep   $name (git status failed)"; return; }
  [ -z "$changes" ] || { say "keep   $name (uncommitted changes)"; return; }
  merged_at_head "$dir" "$branch" "$head" || { say "keep   $name (no merged pull request at its head)"; return; }

  if [ "$dry_run" = 1 ]; then echo "remove $name [$branch]"; return; fi
  [ "$lock_state" = locked ] && git worktree unlock "$dir"
  if ! git worktree remove "$dir" 2>>"$log"; then record "FAILED $name [$branch]"; return; fi
  # destroy-path chowns a worktree that still exists to the container's uid, which under
  # rootless Docker is a subuid; called after the removal it only tears the stack down.
  [ -x "$main/next/bin/gq-compose" ] && "$main/next/bin/gq-compose" destroy-path "$dir" >/dev/null 2>&1
  record "removed $name [$branch]"
}

dir=""; head=""; branch=""; lock_state=""; lock_reason=""
while IFS= read -r line; do
  case "$line" in
    "worktree "*) dir=${line#worktree } ;;
    "HEAD "*) head=${line#HEAD } ;;
    "branch "*) branch=${line#branch refs/heads/} ;;
    locked) lock_state=locked ;;
    "locked "*) lock_state=locked; lock_reason=${line#locked } ;;
    "") [ -n "$dir" ] && sweep_one "$dir" "$head" "$branch" "$lock_state" "$lock_reason"
        dir=""; head=""; branch=""; lock_state=""; lock_reason="" ;;
  esac
done < <(git worktree list --porcelain; echo)
