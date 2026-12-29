# Multiplayer Player Characters (UMM)

This fork can use UMM-style multiplayer characters as **your player character**
(Boyfriend) during songs.

## Folder layout

Put character folders in the mods folder:

```
mods/multiplayer/characters/<Character Name>/
  character.png     spritesheet
  character.xml     Sparrow atlas (same frame names as the JSON animations)
  healthicon.png    health bar icon (optional)
  left.json         character JSON for the left (opponent) side
  right.json        character JSON for the player (right) side
```

The same layout also works inside a mod folder:
`mods/<ModName>/multiplayer/characters/<Character Name>/`.

`left.json` and `right.json` use the normal Psych character JSON format
(`animations`, `position`, `healthbar_colors`, `scale`, `flip_x`, `taunts`, ...).
The player uses `right.json`; if it is missing, `left.json` (or `character.json`)
is used instead. JSON files with a UTF-8 BOM or trailing commas are accepted.
When **Opponent** play mode (`playOpponent`) is enabled, the selected character
replaces the opponent instead and uses `left.json`.

Character folders can also contain scripts: `<side>.lua` / `<side>.hx`
(`right.*` for the player side, `left.*` for the opponent side) and any other
`.lua` / `.hx` files in the folder (or its `scripts/` subfolder). They are
loaded when a song starts and support normal Lua/HScript callbacks such as
`onCreatePost`, `onUpdate`, `onTimerCompleted` and `onTaunt`. Relative asset
paths built from the script's own folder (`mods/multiplayer/characters/<name>/...`)
work for images, spritesheets and sounds.

## Taunts

If a character JSON has a `taunts` array, keys **1, 2, 3, 4** play the matching
taunt animation (when that animation exists) and call
`onTaunt(number, character)` on loaded scripts with `character` set to
`boyfriend` or `dad`.

If a folder does not have `character.png` / `character.xml`, the `image` field
from the JSON is looked up like a regular character (`images/<image>.xml/png`).

## Selecting a character

Open **Freeplay** and use the **character** button in the bottom bar (between
**changer** and **editor**) to open the player character picker. The picker
lists `Default` and every character found under the multiplayer folders, with
each character's health icon next to its name; choose one with Accept and press
Back to close.

You can also press **Ctrl** in Freeplay to cycle through the list without
opening the picker (**Shift + Ctrl** cycles backwards). The current selection is
shown in the bottom right of Freeplay as `Player: <name> (Ctrl)` and is saved to
the engine save data, so it is remembered between sessions.

While a custom character is active, chart events and scripts that try to
change that character (`Change Character` for the side it is on, or
`changeCharacter()` from a script) are ignored so the selected character stays
for the whole song.

The chosen character replaces Boyfriend in every non-story song (Freeplay,
restarts, retries and replays). Story mode keeps the chart's own player
character. Setting the selection back to `Default` restores the normal
Boyfriend.

## Notes

- Only `singLEFT`, `singDOWN`, `singUP`, `singRIGHT` and `idle` animations are
  required; miss animations are used when the JSON defines them.
- A folder is ignored when its JSON cannot be parsed or when it has neither its
  own atlas nor a resolvable `image`. Parse failures are written to the log.
- Global HScripts now run their top-level code before chart events are pushed,
  so mod scripts can prepare event assets in `onEventPushed` (needed by scripts
  such as Psych's `PlayVideo.hx`).
- Character folders are rescanned every time Freeplay is opened, so new folders
  appear without restarting the engine.
