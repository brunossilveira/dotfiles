---
name: image-generation
description: >-
  Index of AI image generation guides, loaded on demand. This skill should be used when generating or editing images with AI: prompting Midjourney, Flux, DALL-E or Stable Diffusion, inpainting and ControlNet, upscaling and compositing, keeping characters and style consistent, or building asset pipelines in ComfyUI.
---

# Image generation

Route an AI image task to the right guide without loading the rest.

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

## Guides

| Need | Path |
|---|---|
| Choosing a model and prompting it, including photographic looks | `A/ai-image-generation` |
| Inpainting, outpainting, ControlNet, image-to-image APIs | `A/ai-image-editing` |
| Consistent characters and style across a series | `A/art-consistency` |
| Upscaling, restoration, compositing, polish | `A/ai-visual-effects` |
| Game asset pipelines: ComfyUI, sprites, textures, IP-Adapter | `A/ai-game-art-generation` |
| What the image should look like | use the `art-direction`, `cinematography`, `lighting` and `color-theory` skills |
