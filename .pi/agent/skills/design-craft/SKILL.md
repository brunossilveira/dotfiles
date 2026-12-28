---
name: design-craft
description: >-
  Index of visual, web and product design guides, loaded on demand. This skill should be used when designing or critiquing an interface, website, landing page or product: UI and UX, design systems, typography, color, icons, motion, accessibility, branding and art direction, taste and polish, or product discovery, strategy and prioritization.
---

# Design craft

Route a design task to the right guide without loading the rest.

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

## Visual and interface design

| Need | Path |
|---|---|
| UI: layout, hierarchy, spacing, components | `A/ui-design` |
| UX: flows, research, usability, information architecture | `A/ux-design` |
| Tokens, component libraries, governance | `A/design-systems` |
| Type choice, scale, pairing, readability | `A/typography` |
| Palettes, contrast, color systems | `A/color-theory` |
| Icons | `A/icon-design` |
| Interface motion and transitions | `A/motion-design` |
| Motion graphics, kinetic type | `A/motion-graphics` |
| Inclusive design, WCAG | `A/accessibility-design` (design), `A/accessibility` (implementation) |

## Art direction and brand

| Need | Path |
|---|---|
| Judging quality, polish, what separates good from great | `A/taste-and-craft` |
| Campaign concepts, creative briefs, big ideas | `A/creative-strategy` |
| Directing AI image, video and audio tools into one coherent look | `A/ai-creative-director` |
| Identity systems: logo, color, type, voice | `A/branding` |
| Positioning and differentiation | `A/brand-positioning` |

## Web design

| Need | Path |
|---|---|
| Landing pages that convert | `A/landing-page-design` |
| Scroll-driven storytelling, parallax | `A/scroll-experience` |
| 3D on the web | `A/3d-web-experience` |
| Portfolio sites | `A/interactive-portfolio` |
| Tailwind CSS | `A/tailwind-css` |
| Frontend implementation quality: components, performance | `A/frontend` |

## Product design

| Need | Path |
|---|---|
| Understanding user needs, validating problems and solutions | `A/product-discovery` |
| Vision, bets, strategy | `A/product-strategy` |
| Deciding what to build and in what order | `A/feature-prioritization` |
| Day-to-day product management | `A/product-management` |
| Finding and measuring product-market fit | `A/product-market-fit` |

For page and product copy use the `copywriting` skill.
