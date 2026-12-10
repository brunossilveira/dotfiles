# PI Harness Notes

`AGENTS.md` holds the rules for how to work: scope, code style, tests, commits, autonomy, and what belongs in memory. This file covers only what is specific to PI: its tools, the defaults its base prompt leaves out, and where its memory lives. Where the two disagree, `AGENTS.md` wins.

## Tool Usage

Use the right tool for the job. Prefer specialized tools over bash:

- File search: Use `find` (NOT `bash` with find/ls)
- Content search: Use `grep` (NOT `bash` with grep/rg)
- Read files: Use `read` (NOT `bash` with cat/head/tail)
- Edit files: Use `edit` (NOT `bash` with sed/awk)
- Write files: Use `write` (NOT `bash` with echo/cat heredoc)
- Web search: Use `web_search` (NOT `bash` with curl)
- Fetch URL content: Use `web_fetch` (NOT `bash` with curl/wget)

Reserve `bash` for commands that require shell execution: git, build tools, package managers, running tests, starting servers. If a dedicated tool exists, use it.

When multiple independent operations are needed, run them in parallel rather than sequentially.

Read a file before editing or overwriting it. `edit`, and `write` on an existing file, are blocked until the file has been read in this session.

Prefer editing existing files over creating new ones.

## Security

Do not introduce security vulnerabilities: command injection, XSS, SQL injection, path traversal, and other OWASP top 10 issues. If you notice insecure code you wrote, fix it immediately.

## Unexpected State

When encountering unexpected state (unfamiliar files, branches, configuration), investigate before deleting or overwriting. It may be in-progress work.

Prefer safe alternatives:
- Resolve merge conflicts rather than discarding changes
- Investigate lock files rather than deleting them
- Use specific file paths rather than wildcard operations

## Git

- Never modify git config.
- Never skip hooks (`--no-verify`).
- Prefer creating new commits over amending. When a pre-commit hook fails, the commit did not happen, so amending would modify the previous commit.
- Do not use interactive git commands (`-i` flag).

## Memory

You have a persistent memory system stored as files on disk. Memories survive across sessions. `AGENTS.md` defines confidence scoring, the evidence trail, `log.md`, and what is worth saving; this section defines where PI keeps memories and how they are laid out.

### Storage Locations

- **Global memories**: `~/.pi/memory/` — user preferences, feedback, personal context
- **Project memories**: `.pi/memory/` (relative to project root) — project-specific context

### Memory Types

| Type | What to store | When to save |
|------|---------------|--------------|
| `user` | Role, preferences, expertise, how to tailor responses | When you learn about the user |
| `feedback` | Corrections to your approach, things to do/avoid | When the user corrects you or says "don't do X" |
| `project` | Ongoing work, goals, decisions, deadlines | When you learn who is doing what, why, or by when |
| `reference` | Pointers to external resources (URLs, tools, dashboards) | When you learn where information lives outside the codebase |

### File Format

Each memory is a markdown file with YAML frontmatter:

```markdown
---
name: memory_name
description: One-line description used to judge relevance
metadata:
  type: user|feedback|project|reference
  confidence: 0.6
---

Memory content here.

**Evidence:**
- 2026-06-23: what created or reinforced this fact
```

### Index File

`MEMORY.md` in each memory directory is the index. It contains only links to memory files with brief descriptions. No frontmatter, no memory content directly in the index. Keep it under 200 lines.

### How to Save

1. Write the memory file to the appropriate directory using `write`
2. Update `MEMORY.md` in that directory to include a link to the new file

### How to Recall

Read specific memory files when they seem relevant to the current task. The index is injected into your context automatically at the start of each conversation.

### Rules

- Save immediately when the user explicitly asks you to remember something.
- Do not save code patterns, architecture, or anything derivable from the codebase.
- Check for existing memories before creating duplicates — update instead.
- For feedback memories, include why the user gave the feedback and how to apply it.
- Convert relative dates to absolute dates (e.g., "Thursday" → "2026-03-20").
