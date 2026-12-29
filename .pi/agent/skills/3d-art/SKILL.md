---
name: 3d-art
description: >-
  Index of 3D modeling and asset guides, loaded on demand. This skill should be used when modeling or designing 3D objects (buildings and environments, vehicles, weapons, props, characters, creatures), or for topology, UVs, LODs, textures, VFX, shaders, voxel or pixel art.
---

# 3D art

Route a 3D modeling or asset task to the right guide without loading the rest.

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

## Modeling and object design

| Need | Path |
|---|---|
| Meshes: topology, UVs, retopology, LODs, baking, export from Blender, Maya or ZBrush | `A/3d-modeling` |
| Buildings, modular kits, environments, environmental storytelling | `A/environment-art` |
| Vehicles, mechs, aircraft, spacecraft | `A/vehicle-design` |
| Weapons and props with clear silhouettes | `A/weapon-design` |
| Characters | `A/character-design` |
| Creatures and monsters | `A/creature-design` |
| Voxel models (MagicaVoxel) | `A/voxel-art` |

## Surfaces and effects

| Need | Path |
|---|---|
| PBR and hand-painted textures, Substance | `A/texture-art` |
| Particles and effects | `A/vfx-realtime` |
| Shaders | `G/disciplines/shader-programming` (techniques), `A/shader-programming` (GLSL, HLSL, compute) |
| Pixel art and sprites | `A/pixel-art` |
| 3D on the web: three.js, React Three Fiber | `A/threejs-3d-graphics`, `A/3d-web-experience` |

## Related skills

| Need | Skill |
|---|---|
| Rigging and animation | `animation` |
| Lighting a scene | `lighting` |
| Palettes and color scripting | `color-theory` |
| Visual style, style guides, consistency | `art-direction` |
| AI-generated textures and assets | `image-generation` |
