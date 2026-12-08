# Party Beacon

Party Beacon is a **World of Warcraft: Forever** addon that helps you spot nearby party members while questing. It draws a small outlined marker above each visible teammate’s friendly nameplate and skips your own character.

[Download on CurseForge](https://www.curseforge.com/wow/addons/party-beacon) · [Report a bug or request a feature](https://github.com/SlyBig/party-beacon/issues)

## Features

- Choose a chevron, diamond, or dot.
- Use a custom color, class colors, or a different color for each party slot.
- Show optional slot numbers that stay with teammates as the roster changes.
- Adjust marker size and height with a live preview.

## Getting started

1. Install **Party Beacon** through CurseForge, or copy the `PartyBeacon` folder into the WoW Forever client’s `Interface/AddOns` directory. For a manual install, check that `Interface/AddOns/PartyBeacon/PartyBeacon.toc` exists.
2. Enable **Friendly Player Nameplates** in the game settings.
3. Join a party in the open world and type `/partybeacon` to customize your markers.

| Command | What it does |
| --- | --- |
| `/partybeacon` | Opens the settings panel and live preview |
| `/partybeacon status` | Shows nameplate settings and visible teammate information in chat |

## Compatibility

Party Beacon targets **WoW Forever 1.60.1** and supports open-world parties. Markers follow the game’s friendly nameplate visibility range. Dungeons, raids, and other instances are outside the supported scope.

## Issues and feedback

Search [GitHub Issues](https://github.com/SlyBig/party-beacon/issues) for an existing report before opening one. For bugs, include your addon version, game version, steps to reproduce, and any Lua error text. If markers are missing, include the output of `/partybeacon status`.

## License

All rights reserved. See the [CurseForge project license](https://www.curseforge.com/wow/addons/party-beacon/license).
