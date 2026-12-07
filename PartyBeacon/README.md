# Party Beacon

Party Beacon is a local-only addon for World of Warcraft: Forever 1.60.1
(interface 16001). An outlined marker follows each nearby teammate in your
outdoor five-player party. It excludes your character, pets, and bystanders.

## Install

1. Put the `PartyBeacon` folder in `World of Warcraft\_forever_\Interface\AddOns\`.
   The `PartyBeacon.toc` file should be directly inside that folder.
2. Restart WoW and enable **Party Beacon** in the AddOns list.
3. Enable **Friendly Player Nameplates** in the game settings. Try **Only Show
   Names** for a simpler view. Turn off the built-in overhead group markers if
   you currently use them.
4. Type `/partybeacon` to open the settings. Join a party in the open world to see
   markers.

## Settings

Choose a chevron, diamond, or dot. Apply a custom color, class colors, or four
distinct party slot colors. Adjust size and height, see the result in the
preview, and reset to the default 16 px cyan chevron at any time. The class
color preview uses your class. Settings are saved across characters.

Enable **Show party numbers** for numbered markers. A teammate keeps their
number and party-slot color while they remain in the party during the session,
even if the game reorders the roster. New teammates get the lowest free slot.

Use `/partybeacon status` or **Show status in chat** to check friendly player
nameplates, the current group scope, how many party nameplates are visible,
and how many can display a marker.

Markers follow the client's friendly nameplate range and any changes the game
makes to that range for your target. Blizzard raid-target icons take precedence.
This release is scoped to open-world five-player parties. Instances and raid
groups skip marker rendering.

## In-game smoke test

- Start solo, then invite a friend. Expect exactly one marker.
- Walk together and apart with no target selected. Check disappearance and return.
- Toggle **Only Show Names** and check placement in each mode.
- Change the shape, color mode, size, and height. Reload and verify they persist.
- Set and remove a raid-target icon on your teammate. Check both transitions.
- Turn on party numbers and party-slot colors. Remove the first numbered
  teammate while another stays. The remaining teammate should keep their
  number and color. Invite a replacement and check that the free slot is reused.
- Run `/partybeacon status` while solo, grouped, and with friendly nameplates
  disabled. Compare the visible count while a teammate walks in and out of range.
- Join and leave groups, enter an instance, and return outdoors. Check for stale
  markers and Lua errors.
