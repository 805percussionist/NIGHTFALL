# NIGHT SHIFT — Foundation blueprint v1.1
Owner direction, 2026-12-10: always follow the blueprint. Freshness and visible evolution are paramount. Preserve existing game and ledger; this document is a design baseline, not a claim of implementation.

## Pillars and acceptance gates
- Freshness: each five-wave block introduces a meaningful formation, modifier, counter or decision; avoid HP-only escalation. Telegraph threats and provide recovery waves.
- Visible evolution: major upgrades change silhouette, attachment, animation or effects plus gameplay; compare before/after at actual mobile scale.
- Combat satisfaction: readable targeting, distinct impact and sound, bounded effects, no obscured threats.
- Strategic freedom: test at least three materially different builds against identical seeds; no mandatory paid counter.
- Atmosphere: global post-apocalyptic tactical survival, industrial technology, supernatural horror and noir. Japanese mountain settlement is the opening location, not a franchise-wide constraint. Recognizable human infected and coherent regional art direction.
- Longevity: 500-wave vision, ten chapters of 50, checkpoints, endless and alternate modes later. First validate 10 then 50; no claim current build supports 500.
- Fair monetization: optional cosmetics and rewarded ads, no paid-exclusive combat power or artificial walls; no forced interruptions.

## Foundation order
1. Audit actual repository systems, asset paths, licenses, rig/scale and mobile cost; distinguish available from imported.
2. Reconcile 50-wave existing campaign with 500-wave design. Preserve existing saves and IDs.
3. Define data-driven tower, enemy, wave and economy schemas; deterministic seed and versioned saves.
4. Prototype wave director: threat budget, formation, lane, modifier, warning, reward; authored bosses and recovery beats.
5. Modular visual tower attachments: barrel, base, armor, sensor, cooling; reuse existing assets first.
6. HUD: five concepts then select one; safe areas, legible labels, collapsible controls, no blocked placement.
7. Validate ten-wave slice, then 50-wave chapter, then expand by tested chapter gates.

## Initial slice proposed targets
Five tower families, five mechanically distinct enemy roles, at least one boss, three viable builds, one visibly evolving base structure, persistent checkpoint. Target 30 FPS minimum on representative Android device; 60 preferred. Measure frame time, memory, crashes, wave clear rate, build diversity, upgrade choices and time to first meaningful unlock. Targets are hypotheses, not measured results.
## Change control
Every batch maps to a pillar and milestone; include asset review, implementation, integration, tests, evidence and changelog. Documentation is not a player-facing change and does not count toward PRODUCTION_100. Keep APK export hold until separately authorized. No purchases without approval.
## Current evidence
project.godot uses 960x540 landscape GL Compatibility and homestead scene. README describes fifty nights. Existing production ledger records Repeater, Mortar, Frost, Prism, cosmetic finishes, sound and enemy art changes; these are ledger claims, not newly rerun tests. Full asset inventory and actual 3D pipeline verification remain open.

## World scope amendment — owner direction
Do not restrict Night Shift to Japanese content. Regional environments may introduce distinct architecture, enemies, equipment, weather and tactical rules. Candidate settings include industrial districts, snowy northern settlements, gothic ruins, desert installations and urban districts. These are proposals, not approved production commitments. Preserve the opening map and existing assets; prioritize the vertical slice before expansion.

## Core loop amendment — settlement survival
Owner direction: alternate defense waves with meaningful base construction, expansion, milestones and quests. Base building is a core pillar, not cosmetic. Loop: defend -> salvage -> build/research -> expand -> prepare -> defend. Between-wave planning is player-paced; no mandatory real-time waits. Construction may visibly progress through work crews and subsequent waves. Buildings must change combat, economy, information or logistics; headquarters gates expansion, workshop enables tower modules, power supports advanced defenses, communications forecasts threats, salvage yard processes rewards. Additional building candidates: barracks, laboratory, medical center, armory, drone hangar, warehouse, watchtower. Expansion unlocks build space and tactical routes with readable tradeoffs; avoid punishing expansion without warning. Quests and milestones teach and reward meaningful choices, not repetitive chores. Proposed initial slice: headquarters, workshop, generator and one expansion milestone, with persistent state and a quest that unlocks a useful tower upgrade. Validate that construction affects subsequent waves, costs and rewards reconcile, save/load preserves progress, and at least two build orders remain viable. Larger building roster is a design target, not implemented. No monetized construction delays.

## Upgrade philosophy — owner direction
Creative, visually meaningful building and equipment upgrades are a core requirement; avoid runaway player power. Prefer horizontal unlocks, branching specializations, tradeoffs and capped additive bonuses over uncapped multiplicative stacking. Example workshop branches: ballistics factory, robotics lab, heavy foundry. Power branches: solar, industrial, experimental reactor. Medical branches: trauma, biological research, rehabilitation. HQ branches: command, industrial, fortress. These are candidates, not implemented or final balance values. Each major upgrade needs a visible change, gameplay benefit, cost, prerequisite and counterplay or opportunity cost. Power, heat, ammunition, staffing and territory constraints should create decisions without excessive micromanagement. Enemy progression introduces telegraphed mechanics and formations, not reactive stat inflation that nullifies earned upgrades. Test identical seeded waves across distinct builds, track effective DPS, survival, resource efficiency and upgrade payback; reject dominant or mandatory branches. Initial prototype: workshop with two viable branches and generator capacity linked to defense, persistent upgrade state and visible before/after. No paid-exclusive power.

## Camera and input — owner direction
Preserve cinematic battlefield immersion and avoid virtual joystick controls for core tower defense. Direct touch: tap selection, drag pan, pinch zoom; proposed 3D orbit and optional cinematic director with tactical overview, ground-level, turret tracking, enemy approach, boss entrance, construction reveal and victory shots. Cinematics must be interruptible, never block critical input or obscure warnings, and support reduced motion and manual return to tactical view. Existing scene is Node2D with Camera2D and mesh components; full 3D orbit requires an architectural prototype, not a claim of current capability. Preserve existing playable camera and simulation during migration. Validate touch conflicts, framing, performance and camera restoration before expanding. Social hub and multiplayer are future options, not current release dependencies.
