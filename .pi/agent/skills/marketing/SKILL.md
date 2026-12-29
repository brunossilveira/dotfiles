---
name: marketing
description: >-
  Index of marketing guides, loaded on demand. This skill should be used when planning or critiquing marketing: positioning and messaging, channel choice, go-to-market and launches, campaigns, paid ads and ad creative, trend and real-time content, AI content pipelines, or marketing for a startup, product, app or game.
---

# Marketing

Route a marketing task to the right guide without loading the rest.

The library has no guide for running paid traffic: campaign structure, bidding, budgets, audiences or
tracking pixels in Google, Meta, TikTok or LinkedIn Ads. Say so when a task needs one and work from the
platform's current documentation; the ad guides below cover copy and creative only.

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

The guides quote conversion rates, ROI and benchmarks without sources. Never present those
numbers as fact; look up a current source when a figure matters.

## Strategy

| Need | Path |
|---|---|
| First customers, positioning, picking a channel with few resources | `A/marketing-fundamentals` |
| Marketing for an established product: funnel metrics, channel sequencing, lead scoring, campaign reviews | `A/marketing` |
| Go-to-market motion, channels, launch sequence | `A/go-to-market` |
| Positioning and differentiation | `A/brand-positioning` |
| Honest, self-deprecating positioning | `A/anti-marketing` |

## Ads and campaigns

| Need | Path |
|---|---|
| Ad copy per platform | `A/ad-copywriting` |
| Ad creative at scale: variants, creative testing, ad fatigue | `A/ai-ad-creative` |
| Landing pages that convert | `A/landing-page-design` |
| Creative briefs, adapting assets across channels | `A/creative-communications` |
| AI brand personas and virtual influencers | `A/synthetic-influencers` |

## Content operations

| Need | Path |
|---|---|
| What to publish, for whom, on which channels | `A/content-strategy` |
| Reacting to events and trends within hours | `A/real-time-content` |
| Spotting trends early | `A/ai-trend-alchemy` |
| Reviewing marketing content before it ships | `A/ai-content-qa` |
| Automated content pipelines: approvals, distribution, quality gates | `A/ai-workflow-automation` |

## Related skills

| Need | Skill |
|---|---|
| Search traffic | `seo` |
| Growth loops, referrals, product-led growth | `growth` |
| Tracking, attribution, A/B tests | `analytics` |
| Prices and plans | `pricing` |
| Email campaigns and deliverability | `email` |
| Communities and social platforms | `community` |
| Outreach, CRM, partnerships | `sales` |
| Writing the copy, hooks, posts | `copywriting` |
| Brand, launch and pitch stories | `storytelling` |
| Creative concepts and the overall look | `art-direction` |
