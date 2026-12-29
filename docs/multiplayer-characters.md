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
(`animations`, `position`, `healthbar_colors`, `scale`, `flip_x`, ...).
The player uses `right.json`; if it is missing, `left.json` is used instead.

If a folder does not have `character.png` / `character.xml`, the `image` field
from the JSON is looked up like a regular character (`images/<image>.xml/png`).

## Selecting a character

Open **Freeplay** and press **Ctrl** to cycle through
`Default` and every character found under the multiplayer folders
(**Shift + Ctrl** cycles backwards). The current selection is shown in the
bottom right of Freeplay as `Player: <name> (Ctrl)` and is saved to the
engine save data, so it is remembered between sessions.

The chosen character replaces Boyfriend in every non-story song (Freeplay,
restarts, retries and replays). Story mode keeps the chart's own player
character. Setting the selection back to `Default` restores the normal
Boyfriend.

## Notes

- Only `singLEFT`, `singDOWN`, `singUP`, `singRIGHT` and `idle` animations are
  required; miss animations are used when the JSON defines them.
- A folder is ignored when its JSON cannot be parsed or when it has neither its
  own atlas nor a resolvable `image`.
- Character folders are rescanned every time Freeplay is opened, so new folders
  appear without restarting the engine.
