# Nightfall combat effect textures

`spark_05.png` and `smoke_04.png` come from [Kenney's Particle Pack 1.1](https://kenney.nl/assets/particle-pack), by Kenney Vleugels, licensed under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). The pack's license is reproduced in `../weather/KENNEY-LICENSE.txt`. These copies were cropped and downsampled to a maximum 128 pixels per side. Nightfall's animation, tint and placement are original.

## Unity Labs flipbooks

`unity_labs_flipbooks.webp` contains frames from eleven supplied [Unity Labs Paris sequences](https://unity.com/blog/engine-platform/free-vfx-image-sequences-flipbooks), published by Thomas Iché under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).

| Source | Nightfall use |
| --- | --- |
| WispySmoke03b | moving mist below the ridge |
| WispySmoke01 | moving mist along the roadside verge |
| WispySmoke02 | short dust cloud when the perimeter gives way |
| WispySmoke03 | thin chimney smoke at the homestead |
| Flame03 | small animated lantern flames |
| Flame02-temperature | tinted main hearth light |
| FireBall03 | small, fast breach flash under the dust |
| Cloud01–04 | four overhead cloud shapes that move and change with weather |

The runtime atlas uses 24 frames per effect and padded 48 px tiles. The original ZIPs and HDR files are not shipped. Run `python art/import_unity_flipbooks.py path/to/*-flipbooks.zip` with the supplied archives to rebuild it.
