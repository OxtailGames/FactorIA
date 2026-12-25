# Push Duel

**What it shows:** A two-player duel that runs the same on both machines: rollback over the network, or two at one keyboard, with one script of rules.

**Read first:** `docs/MULTIPLAYER.md`, `docs/SCRIPTING.md` (`docs.read`, or `factoria docs read <name>`).

Two squares on a platform push each other off. First to three points wins.

```bash
factoria validate                                        # project checks
factoria test                                            # headless tests
factoria run                                             # two at one keyboard; H hosts, J joins
factoria call net.sync_test '{"random":true}' --project . # does a step run twice give the same state?
```

Controls: player 1 moves with A and D and shoves with Space; player 2 with the Left and Right arrows and Enter. A
gamepad each works too. Over the network each machine is one player and may use any of these.

- `scripts/rules.js`: the whole game. It reads `input.player(n)` and nothing else from outside, and keeps what it
  decides with in script fields and components, so it runs unchanged in a rollback match.
- `scripts/online.js`: H hosts a rollback match, J joins the address in its `address` prop (this machine by default).
- `scenes/main.scene.json`: camera, platform, the two fighters, the score and the help line.
- `tests/duel.test.js`: the rules, played at one keyboard. The engine's own tests play it between two engines over a
  delayed, lossy connection and compare the state of every step.
