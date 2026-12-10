# Nightfall infected atlas

Original project artwork. No third-party sprites, fonts, brushes, or audio are embedded.
`make_infected_atlas.py` generates the layered SVG source. Run from the project root:

```sh
python3 art/make_infected_atlas.py
inkscape assets/infected/infected_atlas.svg --export-filename=assets/infected/infected_atlas.png
```

Commit the runtime PNG; SVG may be regenerated instead of shipped.
The atlas is 936×216 (72 px cells, 13 columns); rows are walker, runner,
and brute. Columns are neutral, 6 gait poses, 3 attack poses, and 3 fall poses.
The blue-green walker sags and drags; the burgundy runner pitches forward
with a scarf and long gait; the rust-and-amber brute has a thick neck,
broad shoulder padding, and a heavy step.

All three face by movement bearing, swing/reach while actually attacking, recoil
and brighten briefly on hits, and play a capped short non-blocking fall on death.
These reactions are presentation only; paths, speed, stats, timing, and wave totals
are unchanged. Single shared runtime texture; no per-infected static assets or nodes.
