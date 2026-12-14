# Party Beacon

Party Beacon helps you find your party in **World of Warcraft: Forever**. With friendly player nameplates off, a compass near the top of the screen shows each teammate’s name, direction, and distance. With nameplates on, markers appear above nearby teammates.

[Download on CurseForge](https://www.curseforge.com/wow/addons/party-beacon) · [Report a bug or request a feature](https://github.com/SlyBig/party-beacon/issues)

## Features

- Choose a chevron, diamond, or dot.
- Use a custom color, class colors, or a different color for each party slot.
- Show optional slot numbers that stay with teammates as the roster changes.
- Adjust marker size and height with a live preview.

## Getting started

1. Install **Party Beacon** through CurseForge, or copy the `PartyBeacon` folder into the WoW Forever client’s `Interface/AddOns` directory. For a manual install, check that `Interface/AddOns/PartyBeacon/PartyBeacon.toc` exists.
2. Leave **Friendly Player Nameplates** off to use the compass. Enable them for overhead markers, or select **Always use compass** in Party Beacon to keep the compass in either case.
3. Join a party in the open world and type `/partybeacon` to customize your markers.

| Command | What it does |
| --- | --- |
| `/partybeacon` | Opens the settings panel and live preview |
| `/partybeacon status` | Shows nameplate settings and the current direction or overhead marker count |

## Compatibility

Party Beacon targets **WoW Forever 1.60.1** and supports open-world parties. Compass arrows are relative to your character’s facing, so an upward arrow means straight ahead. Distance is horizontal in yards. The compass hides arrows when positioning data is unavailable. Overhead markers follow the game’s friendly nameplate visibility range. Dungeons, raids, and other instances are outside the supported scope.

## Issues and feedback

Search [GitHub Issues](https://github.com/SlyBig/party-beacon/issues) for an existing report before opening one. For bugs, include your addon version, game version, steps to reproduce, and any Lua error text. If markers are missing, include the output of `/partybeacon status`.

## License

All rights reserved. See the [CurseForge project license](https://www.curseforge.com/wow/addons/party-beacon/license).
