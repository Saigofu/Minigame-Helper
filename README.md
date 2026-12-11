# Minigame Helper (All-in-One)

A Warhammer 40,000: Darktide mod that adds on-screen help and optional automation to the game's minigames, and clears the screen while you hold the Auspex. Every feature can be turned on or off in the mod options.

## Features

| Minigame | Help | Automatic mode |
| --- | --- | --- |
| Auspex Scan | Outlines every object that still needs to be scanned, optionally through walls | Scans a target in range and in sight while you aim. It does not move you or your camera |
| Decode Symbols | Highlights the correct symbol on up to three rows ahead | Presses at the right moment |
| Matching (Expeditions) | Highlights the four symbols that match the pattern | Moves the cursor to the match and confirms it |
| Tree Scan | Draws a ring around the node you need | Selects the correct node and confirms it |
| Frequency | Arrows show which way to push the wave | Matches the wave and confirms it |
| Train Balance | Arrows show which way to push the dot | Keeps the dot centred |

Automatic mode is **off by default**.

### Scanner View

While you hold the Auspex, the mod can hide the crosshair, the stamina bar and dodge counter, the ability icons and the buff bar, and dim the subtitles and their background so the scan targets are easy to see. Everything returns as soon as you put the Auspex away.

## Requirements

- [Darktide Mod Loader](https://www.nexusmods.com/warhammer40kdarktide/mods/19)
- [Darktide Mod Framework](https://www.nexusmods.com/warhammer40kdarktide/mods/8)
- Optional: [Auto Mod Loading and Ordering](https://www.nexusmods.com/warhammer40kdarktide/mods/246)

## Installation

1. Install the Darktide Mod Loader and the Darktide Mod Framework.
2. Download this repository (**Code > Download ZIP**) or a release.
3. Copy the `MinigameHelper` folder into your Darktide `mods` folder.
4. Add `MinigameHelper` to `mods/mod_load_order.txt`. This is not needed with Auto Mod Loading and Ordering.

## Options

Open **Options > Mod Options > Minigame Helper (All-in-One)**.

| Option | Default |
| --- | --- |
| Toggle automatic mode key | Unassigned |
| Automatic reaction delay (250 to 1500 ms; not used by Train Balance or Decode Symbols) | 350 ms |
| Highlight colour (orange, white, cyan, magenta, yellow; not used by Auspex Scan) | Orange |
| Highlight opacity (40 to 255; not used by Auspex Scan) | 180 |

Each minigame has its own **Enabled**, help and automatic options. Auspex Scan also lets you choose whether marks show through walls and whether they appear during the whole objective or only while holding the Auspex. Decode Symbols lets you choose how many rows ahead are shown. Scanner View lets you pick which HUD elements are hidden and how visible the subtitles stay (20% of your normal subtitle opacity by default).

## Compatibility

The standalone helpers (Scan, Decode Symbols, Matching, Tree, Frequency and Train) can be installed alongside this mod. A standalone helper steps aside while the same minigame is enabled here.

## Reporting problems

Open an [issue](../../issues) and say which minigame failed. Attach the latest log from `%AppData%\Fatshark\Darktide\console_logs`.

## Disclaimer

This is an unofficial fan-made mod. It is not affiliated with or endorsed by Fatshark or Games Workshop. Use it at your own risk.

## License

[MIT](LICENSE)
