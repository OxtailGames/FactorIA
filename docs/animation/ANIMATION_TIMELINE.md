# Animation: timelines

Part of [Animation](../ANIMATION.md): `*.timeline.json` documents, one clock for a trailer or a cut-scene.

## Timeline documents

A `*.timeline.json` file (`format` `factoria.timeline/1`, `schemas/timeline.schema.json`, asset type `timeline`) puts several tracks on ONE
time line: entity and camera animation, text cards, fades, sounds, music, events for scripts and a few commands. The `Timeline` component
(`path`, `autoplay`, `loop`, `speed`; `playing`, `time` and `duration` are runtime state, never saved) names the file to play (the component exists; the system that plays it comes with the runtime package). Everything is
data, so a trailer is a file an AI or a person can read, diff and fix.

```json
{
  "format": "factoria.timeline/1",
  "doc": "The trailer.",
  "duration": 20,
  "tracks": [
    {"kind": "property", "name": "camera move", "entity": "cam", "component": "Transform", "field": "position",
     "keys": [{"t": 0, "value": [0, 0, 10]}, {"t": 10, "value": [20, 0, 10], "interp": "quadOut"}]},
    {"kind": "animation", "name": "hero", "entity": "hero",
     "items": [{"at": 1, "clip": "walk", "speed": 1.5, "loop": true}]},
    {"kind": "card", "name": "titles",
     "items": [{"at": 2, "duration": 4, "text": "Coming 2027", "fadeIn": 1, "fadeOut": 1,
                "style": {"size": 0.1, "color": "#ffcc00", "align": "left"}, "position": [0.1, 0.5]},
               {"at": 8, "duration": 3, "words": [{"t": 0, "text": "Find"}, {"t": 1, "text": "the"}, {"t": 2, "text": "light"}]}]},
    {"kind": "fade", "name": "fades", "items": [{"at": 0, "duration": 2, "from": 1, "to": 0}, {"at": 18, "duration": 2, "from": 0, "to": 1}]},
    {"kind": "sound", "name": "sfx", "items": [{"at": 3, "sound": "assets/sfx/whoosh.wav", "volume": 0.5}]},
    {"kind": "music", "name": "score", "items": [{"at": 0, "music": "assets/music/theme.song.json", "fadeIn": 2, "fadeOut": 3}]},
    {"kind": "event", "name": "cues", "items": [{"at": 12, "name": "title_shown", "data": {"scene": 2}}]},
    {"kind": "command", "name": "shakes", "items": [{"at": 5, "command": "feel.shake", "args": {"amount": 0.5}}]}
  ],
  "markers": [{"t": 10, "name": "drop"}]
}
```

Top level: `format`, `duration` (seconds, above 0, up to 3600), `tracks` (up to 64), `doc` and `markers` (`{t, name}`, named points of the time line).
Every track has a `kind`, an optional unique `name` (default: the kind and its index) and `muted` (a muted track does nothing and stays in the file).

| kind | what it holds |
| --- | --- |
| `property` | `entity`, `component`, `field` and `keys`: ONE reflected field animated like a clip track of a `*.anim.json` (`t`, `value`, `interp` linear / step / bezier / an easing). |
| `animation` | `entity` and items `{at, clip, entity, speed, loop}`: starts an animation clip on an entity. |
| `card` | items `{at, duration, text, style, position, fadeIn, fadeOut, words}`: text on screen. |
| `fade` | items `{at, duration, color, from, to}`: a full-screen fade. |
| `sound` | items `{at, sound, volume, bus}`: a one-shot sound. |
| `music` | items `{at, music, volume, fadeIn, fadeOut, duration}`: a music file or a `.song.json`; no `duration` plays until the timeline ends. |
| `event` | items `{at, name, data}`: a game event; a script listens with `world.on(name, ...)`. |
| `command` | items `{at, command, args}`: a command from the list below. |

- **Cameras** are property tracks on the camera entity (`Transform.position`, `Camera.fov`, `Camera.orthoSize`): there is no separate `camera` kind.
- **`entity`** is an entity id, or the names of entities below the one that has the `Timeline`, joined with `/` (`"rig/arm"`); `""` or no
  `entity` is the entity that has the Timeline. An animation item's own `entity` wins over its track's.
- **Cards**: `style` has `size` (a fraction of the screen height, so every resolution frames the same), `color`, `font`, `align`
  (`left`, `center`, `right`) and `background`; `position` is the anchor as fractions of the screen from the top left (default
  `[0.5, 0.85]`). A card is shown from `at` up to, not including, `at + duration`; `fadeIn` and `fadeOut` are linear ramps of its opacity.
  With `words`, each word appears `t` seconds after the card's `at` and stays; `text` may be left out (it is the words joined with a space)
  and, when both are given, must say the same.
- **Fades** run from `from` to `to` (0 clear, 1 the full colour) and then hold `to` until the next fade, so a fade to black stays black.
- **Commands** are limited to: `feel.shake`, `feel.hitStop`, `feel.flash`, `feel.knockback`, `feel.squash`, `feel.spawn`, `feel.sound`,
  `audio.bus`, `audio.snapshot`, `audio.music`, `feel.fade`, `vfx.play` and `ui.caption`: a timeline file cannot write files or change a
  player setting. To run your own code use an `event` item and a script that listens for it.
- **Overlaps**: items of one fade track, or one music track, may not overlap (two colours, two songs at once: use a second track); cards may.

### When an item fires

Items without a length (animation, sound, music start, event, command) fire when their `at` is in the window `(time, time + dt]` of a step: at the END of a step,
exactly once however the steps are cut. The first step of a play also includes time 0, so an item at `0` starts with the timeline. A seek
fires nothing. A timeline that loops fires `(time, duration]` and then `[0, rest]` when a step crosses the end, so an item at `0` fires
again on each lap (at most 16 laps per step); one that does not loop stops at `duration` and sets `playing` to false. The same document at the same
steps does the same on every run, which is what lets a recording be exactly what a player sees.

### Errors

A file with a problem is an error that names the file, the JSON pointer and the fix, and every problem is listed, for example
`/tracks/3/items/0/duration: a card needs `duration` above 0` or `/tracks/6/items/1/at: this music starts at 5.00 s, while the music at /items/0 plays until ...: one track plays one song at a time`.
Unknown keys get a "did you mean" and, when the key belongs to another kind of track, say which. Entities are checked against a scene (`timeline_check_entities`), not when the file is read.

## Playing a timeline

A `Timeline` component names the document (`path`) and plays it: `autoplay` starts it when the scene starts, `playing` and `time` show where it
is (the same fields are written by the commands below), `loop` repeats it and `speed` scales its clock (`time.scale` and a paused game
stop it too; a `speed` outside 0.05 to 20 is clamped to it, and 0 does not pause: set `playing` to false). The engine advances every
playing Timeline once per FIXED step, after the animators, the effects, the sprite animators and the particles of that step (so a track
wins over a clip that animates the same field) and before the scripts hear the events of the step, so the same timeline at the same steps
does the same on every run and platform. The document is read when the timeline starts and again when its file
changes on disk; a problem in a track (an entity that does not exist, an animation clip it does not have) is logged once with the track and
the fix and that track is skipped, the rest keeps playing. A Timeline on an entity that is not active in the hierarchy does not advance and shows nothing: its cards, fades and music go until the
entity is active again.

What each kind of track does while it plays:

- **Property tracks** write the sampled value into the component field every step (the camera's moves are property tracks on the Camera).
- **Animation items** start the clip on the entity's `Animator` or `SpriteAnimator` with the item's `speed` and `loop`.
- **Sound items** play the sound on the item's `bus` with its `volume`; **music items** start the song when the item begins,
  retune its volume along `fadeIn` and `fadeOut`, and stop it when the item ends (or when the timeline ends or stops). Each Timeline has
  its own music: a `.song.json` plays on a player of its own, while music files share the mixer's one music track, so the Timeline that
  starts a file last owns it. The mixer starts music only from its beginning, so a seek or `from` into the middle of a music item starts
  the song from its first bar. While the timeline does not advance (`playing` false, `time.scale` 0, a paused game) its music is silenced
  and it comes back when the timeline plays again; sounds already playing finish. A Timeline whose entity is destroyed or whose scene
  is reloaded stops its music.
- **Event items** send a game event named after the item, with the item's `data` plus `timeline` (the entity's id) and `time`: a script
  hears it with `world.on("name", (data) => ...)`. When a timeline that does not loop reaches its end, the engine sends `timeline.ended` with
  `{id, path, time}`.
- **Command items** call the allowed commands above; one that fails is logged once and the timeline goes on.
- **Cards and fades** are drawn by the engine as an overlay: entities of their own (roots of the scene, not children of the Timeline
  entity, so the Timeline may sit on the camera or any moving entity) with a screen-space `Text` (a card; its `size` is a fraction of the
  screen height) or a full-screen `Panel` (a fade) on layers 5000 and up, made and removed as the timeline needs them. A card whose style has
  a `background` (a colour with alpha above 0) gets a `Panel` one layer below its text, centred on the text's box with a margin of 0.4
  font sizes at the sides and 0.2 above and below, drawn with the card's opacity. The overlay entities are marked as spawned by script, so
  `scene.save` does not write them; they are what a recording shows. They are removed when the timeline stops or its entity is destroyed
  or the scene is reloaded.

The commands: `timeline.play {entity? | path?, from?, loop?}` (a `path` without `entity` plays on the Timeline that already has that path or
makes an entity called `timeline` for it; a file with a problem is an error with the JSON pointer and nothing is created),
`timeline.stop {entity?}` (without `entity`: every Timeline; the cards, fades and music go, what the property tracks wrote stays and no
`timeline.ended` is sent), `timeline.seek {t, entity?}` (the tracks show that time at the next step; nothing in between fires, and the
cards and fades of that time appear) and `timeline.state {entity?}` (`{timelines: [{id, path, playing, ended, time, duration, loop, speed}],
count}`). With two or more Timeline entities, `entity` says which one. In a script: `timeline.play("assets/timelines/intro.timeline.json")`,
`timeline.play(entity, {from: 2, loop: true})`, `timeline.stop()`, `timeline.seek(1.5)` and `timeline.state()` (import `timeline` from
`"factoria"`).

### Recording a timeline

`factoria run --headless --timeline assets/timelines/intro.timeline.json --record-video out.avi` plays the document from the first frame
and records it. Without `--frames` the run lasts as long as the timeline (its length in fixed steps at the Timeline's `speed` and the game's
`time.scale`, plus a step to show the last picture) and ends when it has ended; a timeline that loops never ends, so such a run lasts one lap,
and `--frames` says more. The files named by `--timeline` and the entities of its tracks are checked
before the first frame; a problem is an error with the JSON pointer and nothing is recorded. The report has `timeline: {path, duration, ended}`.
A recording follows the fixed step, so the same project gives the same frames on every run.

