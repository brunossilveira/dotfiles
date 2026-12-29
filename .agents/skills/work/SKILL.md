---
name: work
description: Work a task end to end — gather context, design the code, implement with TDD, simplify, verify, request adversarial review when risk warrants it, and drive tickets to a merge-ready PR
argument-hint: [ticket id, prompt, or description of the work]
---

Work this task through the phases below, in order, without stopping to ask
whether to continue. Check in only for a real scope decision:

$ARGUMENTS

## 1. Gather context

Do not start editing until you know what the task actually is.

- **Ticket** (an id like `ABC-123` or `#123`, or a tracker URL — Linear,
  GitHub Issues, Jira, etc.): read it with whatever tool reaches that tracker
  (an MCP server, or a CLI like `gh issue view`) — the issue, its description,
  its comments, and any linked document or parent project. If no tool reaches
  it, ask the user to paste it. Take the acceptance criteria literally. Verify
  the ticket's premise against the code and, if relevant, the production
  telemetry (e.g. Datadog via `pup`). If the premise is wrong or already
  solved, draft a ticket comment for the user to approve, and stop.
- **A document or URL**: read it before working from the summary in the prompt.
- **File paths**: read them, plus their callers and their tests.
- **A plain description**: locate the relevant code with direct `rg` searches.
  Delegate only if direct searches fail or the relevant area remains ambiguous.

Then restate, in a few lines: what is being asked, what you will change, and
what "done" looks like as something verifiable. If two readings of the task
would produce materially different work, ask before designing the code.

## 2. Design the code

Before editing, describe the smallest viable code design. Keep it proportional:
one sentence for a local change; a short plan for substantive work. Identify:

- The behavior or invariant and its entry point.
- Which existing or new class/module owns it, and why.
- Changed collaborators, contracts, and data flow.
- The responsibility of each class/module the design adds or grows.
- The focused test boundary that will prove the behavior.

Follow established codebase patterns. Add an interface or abstraction only for
a real boundary, multiple implementations, or isolated volatility — never just
to wrap one use. Reject a design that gives a class a second reason to change or
a separate state cluster. Compare alternatives only when multiple credible
designs have a meaningful trade-off.

If the change would grow a conditional chain or add a second boolean that must
stay in sync with the first, encode the domain in a structure instead: a state
machine, typed model, or lookup table. Keep plain code when its shape is clear,
local, and unlikely to grow.

State assumptions. Ask a concise clarifying question before coding when an
answer would materially change behavior, public API, schema, ownership, or
scope. Otherwise state the assumption and proceed. Do not create a standalone
design document unless the user asks for one.

## 3. Implement with TDD

Write or adjust a focused behavioral test, run it, and confirm it fails for the
expected reason. If it does not, revisit the premise or design instead of
patching blindly. Implement the minimum code needed to make it pass, then run
that focused test green. Repeat in small red-green cycles when the behavior has
multiple increments. Do not run the final test set or linter yet.

For a bug, reproduce it first on the surface where it was reported, then find
the root cause. Reduce the reproduction one input, configuration choice, or
step at a time, keeping only reductions that preserve the reported failure.
Keep the original scenario to replay after the fix. For an intermittent bug,
measure the failure rate under repeatable conditions before and after; for a
performance regression, compare the same workload against a measured baseline.
If no cheap test path exists, use the closest executable check instead of a
brittle test. Keep the failing and passing output for the summary. Revert
anything the evidence refuted.

## 4. Simplify

Invoke the `no-comments` skill once, then the `simplify` skill once. `simplify`
owns both clarity and responsibility placement. Tell it to defer tests and lint
to the final verification phase.

## 5. Final verification

After all edits, run the full local check suite once for every package touched:
typecheck, tests, lint, and diff coverage. Commits before this point need only
the checks that cover them. If a failure requires an edit, rerun the failing
check until it passes, then the full suite once more on the final code.

Then exercise the change the way a user would: run the real command, walk the
flow in the running app, or read back the stored value. Tests show branch
behavior, not that the feature works. Report this check as passed, failed, or
inconclusive; inconclusive or the wrong surface is not a pass.

`done` means verified, not assumed — state anything that remains unverified.
Push only after final verification succeeds.

## 6. Adversarial review when warranted

Spawn the separate Codex reviewer only when:

- The user explicitly requests it, including with `--review`; or
- The change has material risk involving authorization or security, schema or
  data, concurrency, external protocols or backwards compatibility, complex
  logic with important edge cases, or broad cross-component behavior.

Do not treat every code change as material risk. For a localized low-risk
change, skip the reviewer and state why.

When the gate matches, run:

```bash
~/.agents/skills/work/scripts/spawn-review.sh --focus "<one line: what this change is meant to do>"
```

For a risky migration or an authorization or security change, run it a second
time once the first review's findings are settled, and ship only if both passes
are clean. Every other match gets one pass.

Pass `--base BRANCH` for a non-default target. Wait for `DONE_FILE`, then read
`REPORT_FILE`. A non-zero exit or empty report is a failed review; show the log.
Treat findings as claims to verify: rerun each finding's command in
`WORKTREE_DIR` and drop it if the failure does not reproduce or does not break
the intent. Show the user the proven findings, the Unproven section labeled as
unproven, and the count of dropped findings with why. Do not act on them before
the user has seen them. Afterwards run `git worktree remove --force
"$WORKTREE_DIR"`.

## 7. Drive the PR to merge-ready (tickets, or when asked for a PR)

Open the PR with the `open-pr` skill. Then loop until the PR is merge-ready:
wait for CI and bot reviews (e.g. Copilot) with `gh pr checks --watch`, then run
the `fix-pr` skill, which fixes valid comments, pushes, and drafts replies for
the user to approve.

Say a PR can merge only when all of these hold, each checked, not assumed:

- The PR is open and has no merge conflicts with its base.
- Every check's latest run is green, except two acceptable reds: a check that
  also fails on the base branch (prove it with a link to the failing
  base-branch run), and the human-approval Review Policy check.
- Every review thread and review-body finding is fixed, or has a reply the
  user approved.
- The PR description matches the final diff, and its Verification section
  lists runs against the final commit.

If `fix-pr` proposes splitting the PR, each piece must first show its problem
on the base branch (a failing test or a reproduced run) before it carries a fix.

## 8. Close out

If the task came from a ticket, draft an update to its description (not a
comment) with what changed, the decisions made, and any follow-ups, plus each
follow-up as a linked sub-issue, or linked issue if the tracker has no
sub-issues. Show the drafts and write them to the tracker only after the user
approves. If no tool can write to the tracker, put them in your summary for the
user to paste. End with the Goal / Done / Next / Needs you status.

## Briefing subagents

A subagent knows only its prompt. Give it the goal, the done condition, the
files or docs to read, what you have already ruled out, and the exact output
you want back. Keep the scope narrow. For a review, hand it the code, not your
conclusion. Treat what comes back as claims to verify, not findings.
