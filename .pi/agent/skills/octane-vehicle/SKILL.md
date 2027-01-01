---
name: octane-vehicle
description: Guide a new OctaneSaga racer or kart from a game memory through alternative concept images, car-specific upgrade studies, Blender modeling, Unreal integration and turntable review. Use for a fresh vehicle idea, revising a design or resuming an approved racer at any of these stages.
---

# OctaneSaga vehicle

Start at the first unresolved design decision. Keep the scope of the request. A new idea normally needs **images of the stock car first**. A request for a PDF, a video or a critique only needs that deliverable. Use the latest approved references and decisions when resuming.

## Ground the work

Resolve project paths from the directory containing `OctaneSaga.uproject`. Read `AGENTS.md`, `Docs/GameDirection.md`, `Docs/ArtDirection/README.md` (the art bible), `Docs/ArtDirection/VehicleModeling.md` and `Docs/Upgrades.md`. Open the relevant images, including the user's selections and the closest existing racers. In `Docs/ArtDirection/References/Machines/`, use `goldrush-miniature.png` for craftsmanship and `classic-game-tributes.png` and `seven-tributes.jpg` for lineup comparisons. Check the current roster before proposing a silhouette.

Read the relevant SKILL.md files at the stage where they matter. Follow the art bible’s **Art skills** and modeling guide’s **Modeling skills** paths for the local Antigravity guides. If those paths moved, check `~/.agents/skill-library/skills-for-antigravity/skills/`. Use their patterns for creation, validations for review and sharp edges for diagnosis. Give the project rig, approved shapes and factory palette priority.

| Stage | Skills to consult |
| --- | --- |
| Brief and concepts | `game-design`, `art-direction`, `3d-art` for vehicle design, `image-generation` and `imagegen`. Open the local `design`, `concept-art`, `vehicle-design` and `art-consistency` guides. Use `color-theory` and `lighting` for palette and studio comparisons. |
| Upgrades | Revisit the approved sheet, vehicle design and art consistency. Use the progression guide in `game-design` when the request changes mechanics or rewards. |
| Production | `3d-art` with `3d-modeling` and `texture-art`, `animation` with `rigging-animation` for pivots and `animation-systems` for motion. Use shader or VFX guides when those features are involved. |
| Engine and review | `unreal-engine` with the applicable asset, Blueprint or C++ guides. Use `pdf:pdf` for review books, `cinematography`, `lighting` and `video-making` for turntables. |

When a batch is explicitly delegated, give each contributor the same project reading, selected images, stage-specific skills and approval boundaries. Divide by car folder. Keep shared tables, configuration, animation code, imports and builds under one integrator.

## 1. Choose the stock racer

- Identify the moment of play the user remembers and what should make a newcomer want to pick up the toy. If the idea is loose, propose interpretations through the images. Ask only for missing choices that would materially change the direction.
- Give the memory a mechanical role in an original miniature. A machine may have zero or several moving features. Keep each homage local. Goldrush's crest, for example, belongs to Goldrush. Avoid reproducing another game's vehicle, character, emblems or signature asset arrangement.
- Produce actual concept images. Show three distinct silhouettes by default. Present each as a realistic 3D miniature with tangible joints, enamel, metal and rubber. Keep the cockpit ambiguous. Vary stance, proportions, negative space and the way the machine works. Keep camera, scale, neutral studio light, shadows and finish comparable. Make the alternatives easy to identify by letter outside the artwork.
- Show the three-quarter and rear views. Check black thumbnails at about 100 pixels wide against the closest existing silhouette. Check whether the player could judge the contact width and see the next bend. Give one recommendation and a concrete trade-off. Refine only the disputed features using the selected image as the reference.

**Decision one.** Get the user's choice of stock design before developing its upgrades. Keep the chosen proportions, palette, openings, important joints and rear profile consistent. A choice of stock body alone leaves the upgrade designs open.

## 2. Choose the nine upgrades

Use the approved stock image in each study. Preserve a selected row when the user asks to change another. Offer alternative **images** for the upgrade directions before finalizing the sheet. Compare alternatives against the same stock car. Keep the agreed mechanics unless the user explicitly reopens them.

| Category | What the new hardware should explain |
| --- | --- |
| Engine | Pulling out of a turn and catching the leader on a straight |
| Handling | Braking later, turning in and recovering grip |
| Chassis | Carrying speed across bumps, staying planted and clearing a jump |

Show **Stock → I → II → III** for each category from the same angle. Change only that category in each row. Show a combined Level III rear view and a mixed build to catch competing shapes and impossible mounts. Make Level I visibly worth earning, develop it at II and give III a distinctive silhouette.

For each part, identify its mount, what it visibly improves and how the original game memory lives in this specific mechanism. Reject a generic bolt-on that would fit another car unchanged. If a chassis reads as a trim change, explore a functional body shell, protective structure or suspension with clear mounting points. Keep the compact kart proportions where they suit the machine. Check the result with captions hidden.

**Decision two.** Show the images and collect approval for the upgrade set before Blender work. A review PDF is useful for a fleet or several revisions. Keep it optional for a single decision. Respect any explicit production authorization already given and any narrower stopping point. Never infer a design choice from silence.

## 3. Build and prove the approved design

For modeling, import or verification, follow [production.md](references/production.md). Build the editable stock machine, its nine interchangeable assemblies and the playable Unreal child pawn. Keep driving identical at equal progression. Each look can be set back to stock while keeping maximum earned performance. Powers stay separate.

Use the existing synchronized rotating-car comparison for the review format. Pair it with a real Unreal chase view when the car is playable. Distinguish generated concepts, Blender renders and Unreal captures. Report exactly which assets, combinations and driving checks passed and what remains unverified.

## Keep the decisions easy to resume

Keep experiments under `Saved/Previews/<Car>/`. Keep a short `Decisions.md` beside the studies. Record the memory of play, selected image paths and palette, approvals separately for stock, Engine, Handling and Chassis, rejected ideas and the next unresolved choice. Keep stable IDs for the car folder and catalog row once chosen. Carry forward only the adopted references and decisions in the art bible and modeling guide per project conventions. On resuming, look for the selected images in the conversation, the decision note, adopted references and review PDFs. If the selected design is still missing, request that sheet or path before recreating it.
