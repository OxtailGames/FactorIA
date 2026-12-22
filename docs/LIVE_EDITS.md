# Live edits on a running game

Change a script or a scene on the computer and see it in a game that is already running, without restarting it: the
player stays where you got to.

The game that receives the edits runs in the **development player**, `factoria_player_dev`: the player with a link to
the computer added. The players that games are exported with do not have it. The development player exists for desktop
(Windows, macOS, Linux) and is built from the engine's source; there are no Android or iOS builds of it yet.

## Start

1. Start the server in a FactorIA process that stays alive: the editor, `factoria mcp`, or `factoria session`.

   ```
   factoria session --project mygame
   {"command": "project.live"}
   ```

   The result has `pairingFile` (`mygame/.factoria/live-pairing.json`): the address of the server and the token of this
   project. A one-shot `factoria call` cannot run it, because the server would end with the command.

2. Start the development player with the game and that file:

   ```
   factoria_player_dev mygame --live mygame/.factoria/live-pairing.json
   ```

   Without `--live` it looks for `.factoria/live-pairing.json` in the folder of the game. It may start before the
   server: it tries again every few seconds (from half a second up to 10), and reads the file before each try.

`--headless` runs it without a window, at 60 frames a second, until `--frames N` frames or `game.quit()`.

The player can run its own copy of the game, on this computer or another: what it lacks or has differently arrives when
it connects. What arrives is kept in memory, in front of the game's files; nothing is written to the player's disk, so a
player that is started again receives the differences again.

The development player copies the scripts, scenes, prefabs, tables, locales and data files of its game into memory
before it loads the game, and plays that copy. So when it runs in the same folder as the server, a file you change
reaches it through the link only, also one changed before the link was up. The copy costs one more read of those files
at start and their size in memory, up to 10000 files and 256 MB; assets are not copied.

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
| A prefab (`.prefab.json`) | Used by what is spawned from then on; the instances already in the game do not change |
| A texture, model, sound, material, shader or other asset | **Not sent yet**: `notSent` lists it |
| `factoria.json` | Not sent: `restartNeeded` is true, start the player again |

Files under `tools/`, `tests/`, `build/`, `types/` and `node_modules/`, `*.test.js`, `*.d.ts` and names that start with
a dot are never sent. A scene that does not load is not sent either: the game keeps the last one that did, and
`problems` says why. It is tried again after any other change (the prefab it lacked, for example), and its line leaves
`problems` when it loads.

The server only knows of the deletions it has seen: a file deleted before it started stays in a player that runs its own
copy.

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

## Seeing what happens

`devices.list` returns the players that are connected: `name`, `platform`, `scene`, `state` (`upToDate` or `sending`),
`lastResult` (how many files were applied, whether the scene was `patched` or `reloaded` and why, the entities spawned,
changed and destroyed, and notes) and `scriptErrors` with file and line. Each error has the `seq` of the last batch the
game had applied when it happened (compare it with `lastResult.seq`), and the errors of a file are dropped when a new
version of it is applied.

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
- A release pack or an encrypted pack is never linked, and `factoria_player` (what games ship with) holds none of this
  code.
