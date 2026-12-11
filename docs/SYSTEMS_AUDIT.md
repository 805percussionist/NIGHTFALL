# Night Shift systems audit — 2026-12-10
Static source review only; no tests executed or APK exported. Preserve existing game.
| Source | Finding | Proposed disposition |
|---|---|---|
| project.godot | Godot 4.5, landscape, GL Compatibility | Keep |
| scripts/compound_meshes.gd | Separate overhead 3D SubViewport, no gameplay/collision | Prototype unified 3D migration; retain current renderer until verified |
| scripts/wave_progression.gd | 50-wave cap, linear count/reward, pack timing | Replace with data-driven director, preserve early encounter pacing where useful |
| scripts/homestead.gd | 50-wave save clamp, 5 building tiers, timed jobs, single cash economy, uncapped damage purchase, fixed patrol posts | Centralize progression, migrate saves, add workforce and tactical AI, balance damage |
| scripts/tower_defenses.gd | Four towers, three tiers, two paid-in-game finishes, invulnerable fixtures | Preserve mechanics and IDs; extend modular progression; evaluate durability rather than mandate |
| scripts/homestead_camera.gd | Camera2D pan/pinch/focus/roof toggle | Preserve touch behavior in 3D prototype |
| scripts/battle_atmosphere.gd | Five rotating weather presets, sunset/dawn state | Keep and expand |
| scripts/soundscape.gd | Layered day/night audio, debug-only authorized cue | Keep, audit licenses and mix |
| tests/test_hud.gd | Smoke assertions for checkpoint, construction, audio, camera, combat | Preserve and rerun; tests not executed here |
| docs/PRODUCTION_100.md | 18 recorded changes | Ledger claims only, not independently rerun |
| docs/ANDROID_PLAYTEST.md | Device validation outstanding; restored web prototype art provenance unresolved | Do not republish unresolved art; maintain export hold |
## Next gates
Complete repository/asset inventory and license review; consolidate blueprint; establish reproducible baseline tests; isolated 3D street prototype with camera, navigation, lighting and Android profiling; then integrate systems. No code deletion authorized by this audit. Civilian life, autonomous defenders, customization and long-term 100-level progression remain core design goals. Full asset inventory, test execution and device checks outstanding.
