# Gem Scrum

**What it shows:** A game of one to four over the network: one code base that plays alone, hosts, joins or runs on a dedicated server.

**Read first:** `docs/MULTIPLAYER.md`, `docs/SCRIPTING.md` (`docs.read`, or `factoria docs read <name>`).

Squares on a floor: pick up gems, shove whoever is close, ten gems take the round.

```bash
factoria run                 # a game of one; H hosts it, J joins one on 127.0.0.1:7777
factoria test                # the game of one
factoria export --platform linux --server   # the folder a dedicated server runs from
```

Keys: WASD or the arrows move, Space shoves, H hosts, J joins. To join another machine set the `address` prop of the
`hud` entity to `"<its address>:7777"`.

What to read:

- `scripts/rules.js`: `static runsOn = "server"`. The server makes the players and the gems and decides who took one.
- `scripts/player.js`: runs everywhere. `input` in it is the owner's, so the server and the owner's machine move the
  player with the same code; the owner does not wait for the round trip (`Networked.predict`) and never sends a position.
- `scripts/hud.js`: the two keys, and what a game does when a session ends.
- `prefabs/`: what `Networked` sends of a player and of a gem.
