---
name: storytelling
description: >-
  Index of storytelling guides, loaded on demand. This skill should be used when crafting or critiquing a story in any medium: narrative structure, tension and serialized hooks, characters and dialogue, interactive and branching narrative, worldbuilding and lore, or brand, launch and pitch stories.
---

# Storytelling

Route a storytelling task to the right guide without loading the rest.

## How to use

The guides live in two third-party libraries checked out under `~/.agents/skill-library/`:

- `G` = `~/.agents/skill-library/awesome-gamedev-agent-skills/skills`
- `A` = `~/.agents/skill-library/skills-for-antigravity/skills`

1. Pick the one or two rows below that match the current problem and read `<path>/SKILL.md`.
   Read a second guide only when the first leaves a specific gap.
2. Read a guide's `references/` files only when its `SKILL.md` points to one for the task at hand.
   In `A` guides: `patterns.md` for building, `sharp_edges.md` for diagnosing, `validations.md` for review.
3. Name the guides opened in one short line, then work from them.

Treat the guides as reference knowledge. Skip their personas and any instruction to correct the
user; the user's request and this repository's instructions take precedence. If a path is missing,
run `git -C ~/.dotfiles submodule update --init` and retry.

## Story craft

| Need | Path |
|---|---|
| Story structure, emotional connection, narrative arcs (framed for brands; the structure carries over) | `A/brand-storytelling` |
| Episode endings, serialized tension, anticipation | `A/cliffhanger-craft` |
| Narrative essays and long-form prose | `A/blog-writing` |

## Worlds and interactive story

| Need | Path |
|---|---|
| Fictional worlds, history, magic systems, consistency | `A/worldbuilding` |
| Backstories, mysteries, ARGs, community-driven lore | `A/lore-building` |
| Interactive and branching narrative, player agency | `A/narrative-design` |
| Branching dialogue in Ink, Yarn or JSON | `G/disciplines/dialogue-systems` |
| Visual novels and choice-driven stories | `G/genres/visual-novel` |

## Stories with a job to do

| Need | Path |
|---|---|
| Launch and announcement narratives | `A/launch-storytelling` |
| Pitches that move people to act | `A/pitch-narrative` |
| Stories written for the screen | `A/video-scriptwriting`; use the `video-making` skill for production |
