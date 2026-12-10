# 100-change production pass

Gabe authorized this pass December 10, 2026. Goal: **100 new player-facing or necessary reliability changes for this game**. Baseline: [9a765b2](https://github.com/805percussionist/NIGHTFALL/commit/9a765b2916eaf89a928317af9260f2ab53c6223d).

Count only a unique implemented change with an acceptance check and a verified commit on the active branch. Do not count renamed assets, tests alone, the number of assertions, repeated revisions of the same change, documentation alone, or commits themselves. An unmerged patch is not done. APK exports remain on hold. Preserve this game's identity and all existing approval constraints.

| ID | Change | Result | Evidence | Code |
|---|---|---|---|---|
| 001 | Twin Spark | Tier III Repeater arcs its third hit to another target. | Real targeting and electric feedback tested. | [13013f8](https://github.com/805percussionist/NIGHTFALL/commit/13013f8db9b40865547a439cd5030f9a20abd45e) |
| 002 | Aftershock | Tier III Mortar widens its splash. | Combat radius and impact feedback tested. | [13013f8](https://github.com/805percussionist/NIGHTFALL/commit/13013f8db9b40865547a439cd5030f9a20abd45e) |
| 003 | Cold Snap | Tier III Frost slows nearby enemies. | Chill effect and feedback tested. | [13013f8](https://github.com/805percussionist/NIGHTFALL/commit/13013f8db9b40865547a439cd5030f9a20abd45e) |
| 004 | Lantern Lacquer | Buy and equip an amber cosmetic finish. | Ownership, asset tint and save behavior tested. | [13013f8](https://github.com/805percussionist/NIGHTFALL/commit/13013f8db9b40865547a439cd5030f9a20abd45e) |
| 005 | Moonlit Enamel | Buy and equip a violet cosmetic finish. | Ownership, asset tint and save behavior tested. | [13013f8](https://github.com/805percussionist/NIGHTFALL/commit/13013f8db9b40865547a439cd5030f9a20abd45e) |
| 006 | Repeater feedback | Brass tracer and original click sound. | Bounded impact and audio tests. | This commit |
| 007 | Twin Spark feedback | Actual linked hits get an electric zigzag and distinct cue. | Linked-target and audio checks. | This commit |
| 008 | Mortar feedback | Dashed trajectory, low dust and impact ring. | Localized lifecycle tested. | This commit |
| 009 | Aftershock feedback | Delayed second ring and a deeper cue. | Timing and audio checks. | This commit |
| 010 | Frost feedback | Chill ribbon and ice shards. | Frame and caps tests. | This commit |
| 011 | Cold Snap feedback | Distinct radius and wider icy ripple. | Area and sound cue checks. | This commit |
| 012 | Turret menus above HUD | Placement and finish controls are no longer covered by toolbar siblings. | Verified top input order in tower test. | This commit |
| 013 | South entrance callout | Keep the south label above the resource bar without moving the real path. | Lane and HUD checks passed. | This commit |

| 014 | Prism turret | Charge and sweep more widely and quickly as the tower ranks up; Tier III opens a wide finale. | Sweep geometry, preview, shop, save, and lane regressions passed. | This commit |
| 015 | Spectrum Crossing | Tier II+ Prisms burst at the physical beam intersection once per sweep. | Intersection, nearby foe, and repeat suppression checked. | This commit |

| 016 | Field-event sound pack | Ten volume-balanced cues for repairs, placements, ranks, arrivals, Prism crossings, shield contact, eliminations and losses. | All ten files and real event bindings; mute, cooldown and two-voice priority tested. | This commit |

| 017 | Uploaded walker and runner art | Exact Vinish rigs baked into an overhead sheet for more varied melee silhouettes. | Animated selection, imported atlas, and existing lane checks passed. | This commit |
| 018 | Blind Stalker and Antler Wraith looks | Existing high-wave bosses gain distinct animated readings without introducing new attacks. | Boss slot gating, same damage and route, fall visuals and cue coexistence tested. | This commit |

Next results go here; update the count only after source verification. Do not pad the list to meet a number.
