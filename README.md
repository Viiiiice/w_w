# w_w v2

Script hub for Volt, built on the Sense UI.

- `src/` source, `src/init.luau` is the entry point
- `src/Packages/` Sense, Signal, Trove
- `python build.py` bundles everything into `dist/w_w_v2.lua` (`--watch` to rebuild on save)
- Live in Studio: `python build.py --watch` and `rojo serve`, then Connect in the Rojo plugin (only one project can serve at a time)
