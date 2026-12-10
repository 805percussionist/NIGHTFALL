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

## Lighting and audio follow-up
Daytime field recordings are muted at the alarm; no chirps play in combat.
The first wave releases four actual pairs over about 65 seconds to carry the
scene through the sunset. The sunset progresses through gold, violet and
blue into night; grounded mist and warm lantern lighting replace the light
shafts. Voice one-shots are sampled unpredictably with pitch and time
variation, not spammed per enemy. Credits: `assets/audio/CREDITS.md` and
`assets/weather/KENNEY-LICENSE.txt`. Light shafts are a layered 2D effect, not
3D volumetrics. Final render/device listening has not happened.

Dawn starts when entering preparation or after beating a wave. Music is audible
at 0s, the first sun rim appears from about 14s, birds gradually join
from 27s, and the cue reaches its normal mix at 52s. Wind and valley fog thin
out while rose-gold shafts give way to clear, cool daylight. Players can deploy immediately; the shelter alarm still takes over.
The game ships with its existing original Lantern Day music. A debug build may
load your own authorized Ogg Vorbis file at `user://licensed_dawn.ogg` at startup.
The Suno Free audition is not bundled, downloaded or streamed by the game.
