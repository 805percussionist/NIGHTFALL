# Additional infected appearance atlas

**Zombie Woman** and **Zombie Runner** by [Vinish.dev](https://vinish.dev/free-3d-models/zombies), and **Blind Stalker** and **Antler Wraith** by [Vinish.dev](https://vinish.dev/free-3d-models/monsters), are licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Nightfall modifications: posed and rendered from the supplied animated GLBs, cropped and downsampled as an overhead sprite atlas, lightly color-graded and outlined for readability. Original models are not shipped.

The atlas contains 4 rows × 13 frames. Woman and runner are alternate looks on their existing melee archetypes. Blind Stalker uses the original boss slot on waves 20/40; Antler Wraith uses it on waves 30/50. No changes to combat behavior, wave counts, bosses, progress saves, or enemy limits. The original Nightfall atlas is still used on other spawns and the wave-10 boss.

Rebuild with Blender's CPU renderer and Pillow:
```
blender -b -P art/bake_vinish_infected.py -- DIRECTORY_WITH_THE_FOUR_ORIGINAL_GLBS /tmp/nightfall_poses
python art/pack_vinish_infected.py /tmp/nightfall_poses assets/infected/vinish_infected_atlas.webp
```
