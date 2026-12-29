---
name: video-making
description: >-
  Index of video making guides, loaded on demand. This skill should be used when planning, scripting or producing video: production workflow and editing decisions, scripts, explainers, AI video generation, compositing and post-production, AI presenters.
---

# Video making

Route a video task to the right guide without loading the rest.

The library has no guide for editing in a timeline editor (Premiere, DaVinci Resolve, Final Cut).
Say so when a task needs one; `A/video-production` covers editing decisions.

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

## Production

| Need | Path |
|---|---|
| Production end to end: planning, shooting, editing decisions, platform formats | `A/video-production` |
| Scripts, from six-second ads to brand films | `A/video-scriptwriting` |
| Explainer videos | `A/explainer-videos` |

## AI video

| Need | Path |
|---|---|
| AI video: Veo, Runway, Sora, Kling, prompting and limits | `A/ai-video-generation`; `A/text-to-video` for API integration |
| Compositing, upscaling, restoration, polish | `A/ai-visual-effects` |
| AI presenters and avatars | `A/digital-humans` |

## Related skills

| Need | Skill |
|---|---|
| Shot composition and camera work | `cinematography` |
| Lighting | `lighting` |
| Color and grading | `color-theory` |
| Motion graphics and titles | `animation`, `typography` |
| Voiceover, music, sound | `audio` |
| Stills, storyboards, consistent characters | `image-generation` |
| Story structure | `storytelling` |
| The overall look | `art-direction` |
