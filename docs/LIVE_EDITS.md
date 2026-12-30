# Live edits on a running game

Change a script, a scene or an asset on the computer and see it in a game that is already running, without restarting
it: the player stays where you got to. The tools you already use can also read and drive that game
([Commands on a device](#commands-on-a-device)).

The game that receives the edits runs in a **development app**: your game with the player that has a link to the
computer added. The players that games are exported and published with do not have it. There is one for Android, one for
iOS and one for this computer (Windows, macOS, Linux).

## On a phone, a simulator or an emulator

Connect an Android phone with USB debugging on, or an iPhone that trusts this computer, or start an emulator or an iOS
simulator yourself. Then either:

- in the editor, **Panels > Devices** and **Run on this device** (docs/EDITOR.md, "Devices"); or
- one command, in a FactorIA process that stays alive (the editor, `factoria mcp` or `factoria session`):

  ```
  factoria session --project mygame
  {"command": "devices.deploy", "args": {"platform": "android"}}
  ```

`devices.deploy` does, in this order: starts `project.live` when it does not run, exports the game as a development app
(`project.export` with `live: true`, into `mygame/build/live`), builds it, installs it, puts the pairing file in the
app's private folder, launches the app and waits until it has connected. It returns the device's `devices.list` entry and
the `steps` it took. From then on, save a file and the game on the device changes. The next run of the same command
builds and installs again; you only need it for what is not sent live (`factoria.json`, native settings, a new engine, an
asset over the limits below).
One deploy of a project runs at a time: a second one, from the same or another process, is refused while it does.

| Argument | |
|---|---|
| `platform` | `android` or `ios`; the platform of the device when left out |
| `device` | An adb serial, a UDID, or an iOS device's name. Needed when several are attached; `devices.list` shows them in `attached` |
| `lan` | The device reaches the computer over the network instead of the cable. An iPhone needs it |
| `headset` | Android: `quest`, `pico` or `androidxr` for that headset's app, `none` for the phone app; `export.android.headset` of `factoria.json` when left out ([Android headsets](EXPORTING.md#android-headsets)) |
| `dryRun` | Only check what an export checks and return the steps (needs `platform`); no device is asked for anything |

It needs what an export to that platform needs ([Exporting](EXPORTING.md)): for Android the Android SDK and a JDK
(`factoria setup android`), for iOS a Mac with Xcode, and for an iPhone a signing team.

**Android.** The app is the debug build of your game, under the same application id, so it replaces a debug export that
is installed and keeps its saves; nothing is uninstalled or cleared. It draws with OpenGL, also when the game asks for
Vulkan, and has the INTERNET permission. `adb reverse` carries the link over USB (and to an emulator); when the cable is
pulled and put back it is set again while the computer's server runs, and the app connects on its own. With `lan` the app
also gets the computer's network addresses.

**iOS simulator.** It reaches the computer at 127.0.0.1; the pairing file is written into the app's Documents folder.

**iPhone.** Always over the network (`lan: true`), with both on the same one. iOS asks once whether the app may find
devices on the local network: allow it. The pairing file is copied with `xcrun devicectl device copy to` (Xcode 15 or
newer).

The pairing token is never an argument of a program and never part of the exported project or the app: it travels as
file content.

### By hand

`factoria export --platform android --live` (or `ios`) writes the development app's project, built like any export.
`live` goes with a debug export of Android or iOS only, and never with `--release`, `export.protect` or a packed game.
The app looks for `factoria-live-pairing.json` in its private folder (Android: `files/`; iOS: `Documents/`) before each
try; copy `mygame/.factoria/live-pairing.json` there under that name. On Android the computer is reached with
`adb reverse tcp:<port> tcp:<port>`, the port of the pairing file.

## On this computer

1. Start the server in a FactorIA process that stays alive: the editor, `factoria mcp`, or `factoria session`.

   ```
   factoria session --project mygame
   {"command": "project.live"}
   ```

   The result has `pairingFile` (`mygame/.factoria/live-pairing.json`): the address of the server and the token of this
   project. A one-shot `factoria call` cannot run it, because the server would end with the command.

2. Start the development player, `factoria_player_dev` (next to `factoria` in the download), with the game and that file:

   ```
   factoria_player_dev mygame --live mygame/.factoria/live-pairing.json
   ```

   Without `--live` it looks for `.factoria/live-pairing.json` in the folder of the game. It may start before the
   server: it tries again every few seconds (from half a second up to 10), and reads the file before each try.

`--headless` runs it without a window, at 60 frames a second, until `--frames N` frames or `game.quit()`.

## How the link behaves

The player can run its own copy of the game, on this computer or another: what it lacks or has differently arrives when
it connects. What arrives is kept in memory, in front of the game's files; nothing is written to the player's disk, so a
player that is started again receives the differences again.

The development player copies the scripts, scenes, prefabs, tables, locales and data files of its game into memory
before it loads the game, and plays that copy. So when it runs in the same folder as the server, a file you change
reaches it through the link only, also one changed before the link was up. The copy costs one more read of those files
at start and their size in memory, up to 10000 files and 256 MB; assets are not copied. To know which assets the device
already has, an exported development app carries the list of their hashes, made at export; a player that runs a project
folder hashes its assets on a thread of its own while the game runs.

The player drops a link on which it has heard nothing for 60 seconds (the server sends a ping every 10) and dials again,
so a computer that went to sleep or left the network is noticed. A long load in the game does not count as silence.

Calling `project.live` again keeps the server as it is, unless `lan` or `port` asks for something else: then it restarts
and the players connect again. `project.live {"stop": true}` stops it.

## What arrives

| You change | In the running game |
|---|---|
| A script (`.js`, `.mjs`), or a `.json`, `.txt` or `.csv` data file | The behaviours that come from it or import it are made again: entities and components stay, a behaviour's own fields start over and `onStart` runs again |
| The scene that is running | A patch (below), or the scene is loaded again |
| Another scene | Used the next time the game loads it |
| A table (`.table.json`) or a locale (`locales/`) | Reloaded, as `factoria run` does |
| A prefab (`.prefab.json`) | Used by what is spawned from then on, and by the instances already in the game where they still had the old values ([below](#prefabs)) |
| A texture, model, sound, font, material, shader or other asset | Read again by the running game ([below](#assets)) |
| `factoria.json` | Not sent: `restartNeeded` is true, start the player again |

Files under `tools/`, `tests/`, `build/`, `types/` and `node_modules/`, `*.test.js`, `*.d.ts` and names that start with
a dot are never sent, with one exception: `scripts/autoplay.js` and what it imports (also from `tests/` or `tools/`)
travel over the link for [play.auto on a device](#playauto-on-a-device), and exports still leave them out. A scene that does not load is not sent either: the game keeps the last one that did, and
`problems` says why. It is tried again after any other change (the prefab it lacked, for example), and its line leaves
`problems` when it loads.

The server only knows of the deletions it has seen: a file deleted before it started stays in a player that runs its own
copy.

### Assets

The computer sends the file you saved, as it is, and the game reads it as it reads it in the project folder. Where the
exported development app holds something made of that file (a compressed texture, a picture inside an atlas, a `.qoa`
in place of a `.wav`), the file that arrives is used instead, for that path only. A material travels with its shader
compiled on the computer for the graphics API of the device; a shader that does not compile is not sent and `problems`
says why. A deleted asset is deleted on the device too.

The device reads an asset before it takes it. A picture, sound, model, font or JSON file that does not decode leaves the
old one in place, and `problems` and `scriptErrors` name the file.

An asset over 4 MB travels in pieces, so scripts and scenes do not wait for it. Limits: 128 MB for one asset, 10000
assets, and 256 MB for all the link keeps in the device's memory, of which assets may take at most 192 MB: the other
64 MB stay for scripts, scenes and data. An asset that is edited again counts once. A file that does not fit is listed
in `notSent` or `problems`, the link stays up, and it needs a new `devices.deploy`. An app built before this needs one
too: `notSent` says so.

### Prefabs

The definition is reloaded, and each instance already in the game takes what you changed where it still had the value the
old definition gave it: a field the scene overrode or the game changed keeps its value. Components added to the prefab
are added, and removed ones are removed if nothing had changed them. An instance does not gain or lose children:
`lastResult.notes` says so.

### Scene patches

The computer compares the scene it sent before with the new one and sends only the difference: entities added, removed,
renamed or moved to another parent, fields of components changed, components removed, scene settings. **What the game
moved and your edit did not touch keeps its value**: move a wall in the editor while you play and the player stays where
it is.

Give entities an `id`: that is how the two sides name the same entity. When a patch cannot say the change, the scene is
loaded again (what the game had changed is lost) and `lastResult.reason` says why. That happens when:

- an entity without an `id` is added (one that a prefab names under an added instance can be patched), or entities
  without one are no longer where they were;
- an entity is added or removed **before** one without an `id`: those are numbered in the order the file is read, so its
  number changes and it cannot be told apart (give it an `id`);
- the order of the top-level entities changes, or one is added anywhere but at the end: a running game keeps the order it
  created them in, which is the order it draws them in;
- two entities declare the same `id`;
- an entity changes the prefab it is an instance of, or stops being one;
- a component field is removed from the file (the patch has no value to write);
- the scene's `origin` changes;
- the patch would be too large for one message.

## Commands on a device

With `project.live` running and a game linked, the commands that read or change the running game take a `device`
argument: an `id` or `ref` of `devices.list`, or `"any"` when exactly one is linked. The command then runs in that game,
with the same arguments, the same result (plus `device`) and the same errors.

```
{"command": "game.state", "args": {"device": "any"}}
{"command": "scene.set_component", "args": {"device": "any", "id": "player", "component": "Transform", "value": {"position": [3, 1, 0]}}}
{"command": "game.screenshot", "args": {"device": "any", "keep": "phone"}}
```

The commands: `audio.log`, `game.click`, `game.input`, `game.logs`, `game.pause`, `game.render_stats`, `game.resume`,
`game.screenshot`, `game.state`, `game.state_hash`, `game.step`, `net.info`, `net.stats`, `play.auto`,
`render.frame_graph`, `render.output`, `render.supports`, `scene.destroy`, `scene.get_entity`, `scene.list_entities`,
`scene.set_component`, `scene.set_components`, `scene.set_element`, `scene.spawn`, `script.errors`, `script.eval`, `ui.state` and
`world.stream_status`. None of them writes a project file, and the device runs no other name, whatever the computer
asks. What they change lives in the running game only.

The caller needs the capabilities the command needs on this computer. A command waits 15 s for the game to run a frame
and take it (an app in the background or stopped in a native debugger runs none), then 60 s for the answer, more for
many frames. It can be cancelled; what the device had already started has happened. An answer of more than 4 MB is
refused: ask for less.

`game.screenshot` brings the picture back and writes it where the local command writes it, on this computer. Nothing is
written on the device, and an app in the background cannot take one.

A device's answer is data: no path or file name in it makes the computer open or attach a file, and a session with a
picture that is not a plain name inside its folder is refused. The computer holds at most 128 MB of answer files under
way at once, over all devices; a command past that fails with `busy`.

In the editor, a command with `device` sent from the Console or by the AI assistant runs off the window's thread, so the
editor keeps responding and Stop works. It edits nothing in the editor's scene: no undo step and no unsaved mark.

### play.auto on a device

The bot plays the game that is open on the device, from what it shows, or from the start of its scene (`scene`, or the
current one) with `restart: true`, and `seed` then seeds the world. It takes `seconds`, `stuckSeconds`, `bot`, `seed`,
`screenshots` and `closeUps`; `speed` can only be 1. It ends when the game ends, after `seconds` of game time, when the
call is cancelled or when the link is lost; the device then gives the input back to the player. The session is written on
this computer under `.factoria/sessions/`, for `play.report`; a cancelled run or a lost link writes none.

It is not the headless run: the game plays in real time with whatever frame rate the device reaches, and without
`restart` it starts from wherever the game was, so the same `seed` does not repeat it. The session has no replay command.
While it plays, a person touching the screen changes what happens.

## Seeing what happens

`devices.list` returns the players that are connected: `name`, `platform`, `scene`, `state` (`upToDate` or `sending`),
`lastResult` (how many files were applied, whether the scene was `patched` or `reloaded` and why, the entities spawned,
changed and destroyed, and notes) and `scriptErrors` with file and line. Each error has the `seq` of the last batch the
game had applied when it happened (compare it with `lastResult.seq`), and the errors of a file are dropped when a new
version of it is applied. A player that `devices.deploy` paired also has `ref`, the id of its device. When the caller has
the process capability, `attached` lists the phones, emulators and simulators that are attached and not connected, with
their `state` (`ready`, `unauthorized`, `offline`, `noPermissions`, `unpaired`), and `attachedProblems` a missing `adb`
and what a query could not answer. The command does not wait for `adb` and `xcrun`, which can take seconds: they are
asked aside and the answer is kept 5 s. The first call says `attachedPending: true` with an empty list, and an older list
comes with `attachedAgeSeconds` while a new one is asked: call again a moment later.

A script error on the player does not stop the game: fix the file and save. The player's log and errors also arrive in
the log of the process that serves, with the category `device`.

## Security

- The server listens on **127.0.0.1** only. `project.live {"lan": true}` listens on the network, so a player on another
  computer can connect; it needs the publish capability. Use it on a network you trust: the link is authenticated, **not
  encrypted**, so someone on that network can read what travels.
- The player dials the computer and never listens. It accepts nothing before the computer has proved that it holds the
  project's token, and each side proves it without sending it (HMAC-SHA256 over random numbers of both). Every message
  after that carries a code and a counter: an altered, repeated or reordered one ends the link.
- The server refuses requests with an `Origin` header (web pages) and with a `Host` that is not its own address, and
  limits connections, failed proofs, memory and the device's log.
- The token is in the project's `.factoria/` folder, readable by its owner only, is the same across restarts, and is in
  no log and no command result. Whoever has the pairing file can read and be sent the project's files: share it like a
  password. Delete it to get a new token the next time the server starts.
- Whoever holds the token can also run the [commands on a device](#commands-on-a-device) in a linked game, `script.eval`
  included: any code in that game's script engine.
- A release pack or an encrypted pack is never linked, and `factoria_player` and the libraries games ship with hold none
  of this code. A release export refuses a development player given with `--player`.
- A development app is for your own devices: do not publish it.
