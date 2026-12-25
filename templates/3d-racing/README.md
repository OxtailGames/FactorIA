# {{PROJECT_NAME}}

A FactorIA 3D racing game: a short circuit, your car against three rivals, start lights, three laps. Everything in it was
made by the engine: the road from a `Spline`, the ground from a `Terrain`, the cars by `vehicle.create`, the textures
and sounds by the generators. Build on it with an AI agent (read `AGENTS.md`) or yourself:

```bash
factoria validate
factoria run
factoria test
factoria call --no-graphics play.auto '{"seconds":150}'
```

## Controls

| Action | Keyboard | Gamepad | Touch |
|---|---|---|---|
| Throttle | W, Up | right trigger, A | GAS |
| Brake, then reverse | S, Down | left trigger, B | BRAKE |
| Steer | A D, Left Right | left stick, D-pad | left stick |
| Handbrake | Space | X, right shoulder | DRIFT |
| Back onto the road | R | Y | RESET |
| Pause | Esc, P | Start | II |
| Restart | Backspace | Back | (pause menu) |

## Files

- `scenes/main.scene.json` the circuit, the four cars (`player`, `rival_blue`, `rival_yellow`, `rival_green`), the
  chase camera, the HUD, the panels and the touch controls
- `scripts/race.js` the rules: lights, laps, times, positions, pause, the results and the saved record
- `scripts/track.js` the circuit as a line (sampled from the `Spline`) and the driver that follows it
- `scripts/autoplay.js` the bot of `play.auto`: it drives your car with the rivals' driver
- `tests/racing.test.js` headless tests of the rules (`factoria test`)

## The rules

- A lap counts when the car has gone round the whole line. The progress only moves while the car is on the road, so
  cutting across the grass or driving backwards gains nothing: the screen says "BACK TO THE TRACK".
- The best lap is saved (`storage` key `bestLap:` and a short name of the circuit's shape) and shown under the time.
  Change the `Spline` of the track and the race starts without a record; the old one stays with the old shape.
- A rival that is stuck for four seconds is put back on the road.

## Change it

| What | Where |
|---|---|
| Laps | `laps` in `scripts/race.js` (or in the `race` entity's Script props) |
| How good the rivals are | `rivals` in `scripts/race.js`: `grip` is how fast a rival takes a bend, `top` its top speed in m/s |
| The circuit | the `points` of the `track` entity's `Spline`; the road, the lines and the barrier follow it |
| A car's handling | the `Vehicle` and `Wheel` components; `factoria docs read vehicles` |
| Your own car model | replace the car's child parts with your model, or run `vehicle.create` on it |

Moving the circuit does not move the gates, the grandstand, the trees or the grid: move those by hand.
