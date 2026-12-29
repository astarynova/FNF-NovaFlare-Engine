# Video Events

This fork adds built-in video chart events to NovaFlare Engine so mods and charts can play videos during a song without extra scripts.

## Built-in events

| Event | Default layer | What it does |
| --- | --- | --- |
| `Play Video` | Over the HUD | Covers the stage, notes and HUD with a full-screen video while the song keeps playing. |
| `Bg Video` | Behind the characters | Plays above the stage background and behind Girlfriend, Dad, Boyfriend and the HUD; notes stay visible. |
| `Stop Video` | - | Stops the current video and removes its backdrop. |

Event names are matched loosely, so `PlayVideo`, `playVideo`, `BG Video`, `BgVideo`, `Background Video`, `Video`, `Start Video`, `Play Cutscene`, `Play Movie`, etc. also work.

### Values

- **Value 1**: video file name or path. Put the file in the mod's `videos/` folder, `mods/videos/`, `assets/shared/videos/`, or the engine's `assets/videos/`.
  - The `.mp4` extension is optional; `.webm`, `.mov`, `.mkv`, `.m4v` and `.avi` are also tried.
  - Existing extensions, `videos/` / `assets/videos/` prefixes and quotes copied from other engines are handled.
  - Video lookup is case-insensitive on Android/Linux/macOS.
- **Value 2** (optional):
  - A number from `0` to `1` sets the video volume (`0.5`, `mute`).
  - `loop` repeats the video until it is replaced, stopped, or the song ends.
  - `skip` lets the player hold Accept to skip the video.
  - `bg` / `background` / `behind` / `false` plays behind the characters; `hud` / `overlay` / `front` / `true` plays over the HUD.
  - Combine options with commas or spaces, e.g. `loop, skip, 0.5`.

Examples:

| Value 1 | Value 2 | Result |
| --- | --- | --- |
| `intro` | *(blank)* | Plays `videos/intro.mp4` over the HUD, volume 1. |
| `cutscene.mp4` | `bg, 0.5` | Plays behind the characters at half volume. |
| `loop` | `bg, loop, mute` | Loops a muted background video until stopped. |

Video events pause with the pause menu and stop automatically on Game Over, song end, restart, or `Stop Video`. Built-in videos are scaled to fit the game screen and centered, and videos started by Psych-style scripts (`FlxVideo`) are kept scaled to the screen too.

## Mod compatibility

- Mods that ship their own video event scripts (`custom_events/Play Video.lua`, `scripts/PlayVideo.hx`, etc.) get the first chance: the script runs, and if it starts a video (with `startVideo()` or its own `FlxVideo`) that video plays. If the script is missing, fails, or does not start any video, the built-in event plays about 50 ms later.
- Global HScripts execute their top-level code before chart events are pushed, so `onEventPushed` runs for scripts such as Psych's `PlayVideo.hx` (which creates the `FlxVideo` and pause background there).
- If a video event's file cannot be found, the event logs `Video event "<name>": video not found: <value>` (and shows it in the debug text overlay when scripts are available). Video lookup also checks every folder in `mods/` as a last resort when the song's mod folder does not contain the file.
- `startVideo` from Lua and HScript stops the previous video cleanly, including the built-in event backdrop.
- HScript compatibility imports now map `hxcodec.flixel.FlxVideo`, `hxvlc.flixel.FlxVideo`, `hxvlc.flixel.FlxVideoSprite`, `objects.VideoSprite` and `VideoSprite`.
- `VideoSprite` exposes `play()` for scripts written against Psych Engine 1.0.4.

## Chart editors

`Play Video`, `Bg Video` and `Stop Video` are listed in the default event dropdowns of both NovaFlare's chart editor and the Psych 1.0.4 chart editor.
