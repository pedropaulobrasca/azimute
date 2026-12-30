# Azimute

A light, native Windows companion map for Escape from Tarkov, written in [Blood](https://blood-lang.org/).
One small `.exe`: no browser, no server.

- Maps with floors, extracts, transits, bosses, hazards, doors, loot containers and loose loot
- Your position and heading, from the name of the screenshot the game saves
- Quests on the map, a route through the active ones, wiki guides
- Keys: search a key on every map, tick the ones you have, see which are worth having
- Raid brief, raid history, pins, squad sharing, a compact window that can stay on top
- English and Portuguese

## What it reads

Only files the game itself writes: its logs and the names of its screenshots. It does not read the game's
memory, does not inject anything, and sends no input to the game.

## Build

Needs Blood 0.0.26 on Windows and the Visual Studio C++ build tools and LLVM (clang) on the PATH. In a Visual Studio x64 command prompt, in this folder:

```
blood build tnl.main --release -o azimute.exe
blood test
```

Run `azimute.exe` from this folder: it needs `data/`, and keeps its downloads and your settings in `cache/`
and `config.json`.

`tools/mapcheck.blood` draws every map and floor at every zoom and reports the ones that come out empty.

## Credits

- Game data and map calibration: [tarkov.dev](https://tarkov.dev) (MIT, see `data/maps-meta.LICENSE.txt`)
- Map art, downloaded when the app runs: Shebuka, CC BY-NC-SA 4.0
- Quest guides and pictures, downloaded when the app runs: Escape from Tarkov Wiki, CC BY-SA
- The recommended keys were picked by hand with the help of the room tests of [RaidSignal](https://raidsignal.com/best-keys)

Not affiliated with Battlestate Games.
