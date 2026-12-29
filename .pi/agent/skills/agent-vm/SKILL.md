---
name: agent-vm
description: This skill should be used when running a repository's tests, database tasks or service-backed scripts from a git worktree on a machine that has the `agent-vm` CLI, which gives each worktree its own disposable microVM with the repo's databases and dependencies already installed. Reach for it before starting a per-worktree Docker or compose stack, when tests need Postgres, Redis or other services, when a UI change needs proof in the real running app (browser tests, screenshots) rather than a scratch harness page, and when removing a worktree, since its VM must be removed too.
---

# agent-vm

`agent-vm` gives every git worktree its own microVM. The VM runs the
repository's services (databases, queues, workflow engines) and has its
dependencies installed; the worktree's files stay on the host. Edit files
normally with whatever tools are at hand, and send only the commands that need
the services or the installed toolchain through the VM.

Each VM is a copy-on-write branch of a frozen, pre-seeded **base** VM, so a new
one is ready in about a second and starts with an empty test database already
loaded. The worktree is mounted inside the VM at the **same absolute path**, so
paths in test output, stack traces and generated files map one to one onto the
host.

## Check it applies

    command -v agent-vm && agent-vm ls

- No `agent-vm` on the PATH: this machine has no VM setup. Use the
  repository's documented way of running things instead.
- `agent-vm ls` lists bases with the repo path in the WORKTREE column. A base
  for this repository means the VM route is ready.
- No base for this repository: the repo is not set up for VMs. Use its usual
  workflow, and mention to the user that `agent-vm base build` would set it up
  (it builds an image with Docker and takes a few minutes, so ask first).

Then read the repository's own notes on what runs in the VM, if any exist in
`references/` (for example `references/great-question.md`). A repo may support
only part of its tree.

Done when: the repo has a base, and the commands about to run are ones its
notes say the VM supports.

## Run commands

    agent-vm exec -- <command> [args...]

- Runs in the VM that belongs to the worktree containing the current
  directory, **in the same directory**. `cd` on the host first; do not put
  `cd` inside the command.
- Creates the VM on first use (about a second, plus any dependency installs the
  base lacks). No separate setup step is needed.
- `-w <path>` targets another worktree. `AGENT_VM_TIMEOUT=2h` raises the
  per-command limit (default 60m).
- The exit code, stdout and stderr come back unchanged, so pipe and test them
  as with a local command.
- Wrap shell syntax explicitly: `agent-vm exec -- bash -c 'a && b | c'`. A
  bare `&&` or `|` runs on the host.
- Environment: pass variables with `agent-vm exec -- env NAME=value <cmd>`.
  Host environment variables do not cross into the VM.

The services listen on `127.0.0.1` *inside* the VM. Host processes cannot reach
them, so run anything that talks to the database through `exec` too. Do not
also start the repository's Docker or compose stack for the same worktree;
that duplicates what the VM already provides and is what this setup replaces.

Files a command writes inside the worktree (coverage, snapshots, screenshots,
generated code, lockfile changes) appear on the host immediately. Anything
written elsewhere in the VM stays in the VM.

**Proving a UI change.** If the repo notes say its browser tests run in the
VM, show the change in the real app that way: run a browser spec that signs in
against the VM's database and saves screenshots into the worktree, then read
the images. A component mounted on a scratch page with fixture data has no
backend, login or persistence behind it, so it proves only that it renders.

## Lifecycle

| Situation | Command |
| --- | --- |
| Create or refresh a worktree's VM explicitly | `agent-vm new [worktree]` |
| See VMs, their state and memory | `agent-vm ls` |
| Remove the VM of a worktree being deleted | `agent-vm rm <worktree>` |
| Find VMs whose worktree is already gone | `agent-vm gc` (dry run) |
| Rebuild the base after dependency changes | `agent-vm base build` |

**Removing a worktree.** Run `agent-vm rm <worktree path>` whenever deleting a
worktree, before or after `git worktree remove`; it works on a path that no
longer exists. A leftover VM keeps holding memory. Some harnesses do this
automatically through a hook; doing it by hand as well is harmless (it reports
`no VM for …` and exits 1).

Scripts and tools that make scratch worktrees (review scripts, bisect helpers)
usually remove them with plain `git worktree remove`, which no hook sees.
Creating any VM deletes the VMs whose worktree is gone, so such leftovers last
only until the next one is made. When writing such a script, still have it
call `agent-vm rm` next to `git worktree remove`, so the memory comes back at
once.

**Cleaning up.** `agent-vm gc` only lists. `agent-vm gc --yes` deletes every
listed VM, including ones other sessions may have left; run it only when the
user asked for cleanup.

VMs are disposable: their databases hold test data only, and the source of
truth is the worktree on the host. Recreating one takes about a second, so
treat a VM as short-lived: create it for a verification, remove it with the
worktree. All VMs share one resource cap, at most half the host's memory and
three quarters of its CPU, so several can run at once without starving the
host, but each one running takes from the same budget.

## When something goes wrong

- **`no seeded base for … run: agent-vm base build`**: see "Check it
  applies".
- **Warning that the base was seeded from other lockfiles**: the worktree's
  dependency lockfiles differ from the base's. Commands still work; the first
  run installs the difference over the network and is slower. Suggest
  `agent-vm base build` to the user if it keeps happening.
- **Tests fail on a missing table or column**: the test database has an older
  schema than the worktree. Repos whose setup supports it reload the schema
  when a VM is created, but not when it changes afterwards, for example after
  writing a migration or rebasing onto one. Reload it in this VM (the repo
  notes give the command) and rerun.
- **A test runner is killed** (exit code 137, `Killed`, or a worker that dies
  without output): the VM has a memory cap, and runners size their worker pools
  from the CPU count. Lower the worker count and rerun.
- **`replacing …: it is stopped`** on stderr: the VM stopped (a host reboot,
  for example) and lost its mounts, so `exec` replaced it with a fresh one
  before running the command. Expected; state from earlier runs is gone.
- **`exec` dies with `connection closed` and the VM shows `stopped`**: all
  VMs together hit their shared memory cap and the kernel stopped this one.
  The cap protects the host; it is not a fault in the command. Check
  `agent-vm ls` for other heavy VMs, then rerun (the next `exec` makes a fresh
  VM). If it recurs, run less at once or lower the runner's worker count.
- **`only … GB free …, and a VM needs … GB left`**: the host disk is too full
  to start a VM. Tell the user; do not delete files to make room.
- **A command fails only in the VM**: compare against a passing run on the
  default branch in a fresh VM (`agent-vm rm` then `agent-vm exec -- …`)
  before blaming the change. State from an earlier run (database rows, caches)
  persists inside a VM until it is removed.
- **High memory in `agent-vm ls` right after a test run**: expected. Guest
  memory returns to the host within about half a minute of the run ending.

Use the `smolvm` CLI underneath only to diagnose `agent-vm` itself. Machines
made by hand lack the labels `agent-vm` uses to find, list and clean them up.
