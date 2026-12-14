# Party Beacon

Party Beacon is a local-only addon for World of Warcraft: Forever 1.60.1
(interface 16001). It tracks your open-world party using a compass or overhead
markers. It excludes your character, pets, and bystanders.

## Install

1. Put the `PartyBeacon` folder in `World of Warcraft\_forever_\Interface\AddOns\`.
   The `PartyBeacon.toc` file should be directly inside that folder.
2. Restart WoW and enable **Party Beacon** in the AddOns list.
3. Join a party outdoors. Leave **Friendly Player Nameplates** off for the
   compass, or turn them on for overhead markers. Party Beacon never changes
   your nameplate preferences.
4. Type `/partybeacon` to open settings. Select **Always use compass** to keep
   directions visible even with friendly player nameplates enabled.

## Reading the compass

Each teammate has a card near the top of the screen. Up means straight ahead
of your character, even if you rotate the camera separately. Distances are
horizontal yards. **Here** means less than one yard away. **No position**
means the game did not supply comparable coordinates. If facing is unavailable,
the card shows distance alone. Offline teammates have no arrow.

## Settings

Choose a chevron, diamond, or dot for overhead markers. Compass arrows always
use chevrons. Apply a custom color, class colors, or four
distinct party slot colors. Adjust size and height, see the result in the
preview, and reset to the default 16 px cyan chevron at any time. The class
color preview uses your class. Settings are saved across characters.

Enable **Show party numbers** for numbered markers. A teammate keeps their
number and party-slot color while they remain in the party during the session,
even if the game reorders the roster. New teammates get the lowest free slot.

Use `/partybeacon status` or **Show status in chat** to check friendly player
nameplates, group scope, and direction or overhead marker counts.

Markers follow the client's friendly nameplate range and any changes the game
makes to that range for your target. Blizzard raid-target icons take precedence.
This release is scoped to open-world five-player parties. Instances and raid
groups skip marker rendering.

## In-game smoke test

- Start solo with friendly nameplates off, then invite a friend. Expect one card.
- Face your friend, then turn around. Check that the arrow flips from up to down.
- Enable friendly nameplates. Verify the compass gives way to overhead markers.
- Toggle **Always use compass** on and off. Check that only one mode shows at once.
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
