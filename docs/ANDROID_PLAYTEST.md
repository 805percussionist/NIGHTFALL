# Nightfall playtest status

The existing native Godot project remains the Android target. The restored
Nightfall 50 ZIP contains the single-file **web** prototype, not a native
project. It informed patrol, perimeter, construction and camera behavior.
Its embedded third-party art was not republished: provenance is unresolved.

## This pass
- Combat uses a bottom-center status plate and peripheral wave, weather and
  enemy counts. Side and bottom controls link to live camera, rooftop toggle,
  medical, perimeter, patrol, construction and upgrades.
- The title has a new campaign and continue. Preparation and completed-wave
  checkpoints preserve currency, progress and damage; a midwave exit loads
  the previous preparation. Report shows rewards, spending, net, time and
  damage. Construction progresses during combat.
- The homestead is centered at default camera position. Layered hills,
  lanterns, cedar groves and supply props fill the approaches. Every deploy
  starts at sunset, fades to night, and cycles clear, mist, rain, wind and
  heavy rain. Hostiles have moving silhouettes, role colors and health marks.
- Native SVG assets: original Nightfall plate, tinted Lucide line icons
  (license is bundled at assets/hud/LUCIDE-LICENSE.txt).

## Build gate
Android Actions is manually dispatched so project commits do not export a
build before the backlog is reviewed. The new workflow provisions the
Android SDK first. No successful Android export or phone playtest in this pass.
Outstanding: final character art, finalized audio, visual/touch checks on a
handset, full campaign balancing and remaining backlog verification.
