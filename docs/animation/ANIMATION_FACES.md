# Faces: lip sync, eyes and moods

Part of [Animation](../ANIMATION.md): a face that speaks, looks around, blinks and feels, in 3D (morph targets), in 2D (a
`Puppet2D` rig) and on sprite sheets.

Two components do the work and two files feed them:

| What | For |
|---|---|
| `LipSync` component | Turns the visemes of a voice (a `*.visemes.json` track, or the voice that is playing) into the mouth |
| `Face` component | The eyes look at something within limits, blink on their own, and the face holds a mood |
| `*.visemes.json` (`factoria.visemes/1`) | The timed mouth shapes of one voice clip ([The visemes track](#the-visemes-track)) |
| `*.moods.json` (`factoria.moods/1`) | Moods of your own, as weights on the face channels ([Moods](#moods)) |

Every step runs on the game clock, in the fixed step, after the `Animator` and before the `Puppet2D`: `update_animators`,
then `LipSync`, then `Face`, then `update_puppets2d`. The code is `fa/scene/viseme.h` and `fa/scene/moods.h` (names, tables,
the two documents); a track and a mood are read by the game, the commands and the editor through the same parsers.

## Visemes

A viseme is a mouth shape that stands for a group of sounds. The engine uses 15 (the Oculus set):

| Viseme | Sounds | Viseme | Sounds |
|---|---|---|---|
| `sil` | silence, the mouth at rest | `RR` | r |
| `PP` | p, b, m (lips pressed) | `aa` | a as in "father" |
| `FF` | f, v (lip on the teeth) | `E` | e as in "bed", "ee" |
| `TH` | th | `I` | i as in "sit" |
| `DD` | t, d | `O` | o as in "go" |
| `kk` | k, g | `U` | u as in "boot", w |
| `CH` | ch, j, sh | `nn` | n, l |
| `SS` | s, z | | |

Names are case-insensitive when a file is read (`pp` is `PP`) and written as above. A face made by the engine names its
morph targets `viseme_<lowercase>`: `viseme_sil`, `viseme_pp`, `viseme_ff`... `viseme_u`.

## Face channels

A mood, the eyes and the visemes do not name morph targets or puppet parameters; they write 17 abstract channels, and the
channels reach whatever the entity has. A channel's value, as the face writes it, is 0 to 1 except `lookX` and `lookY` (-1 to 1).

| Channel | What it does |
|---|---|
| `blinkL`, `blinkR` | The eyelid closes (1 = shut). Left and right are the character's own |
| `squintL`, `squintR` | The cheek lifts the lower lid (a smile in the eyes, a glare) |
| `browUpL`, `browUpR` | The outer brow rises |
| `browDown` | Both brows are pulled down and together |
| `browInnerUp` | The inner ends of the brows rise (worry, sadness) |
| `lookX`, `lookY` | The eyes turn: `lookX` -1 the character's left, +1 its right (the side of `Puppet2D.headTurn`, in 3D and in 2D; in a front view of a rig the character's right is -x of the drawing); `lookY` -1 down, +1 up |
| `jawOpen` | The jaw drops |
| `smile`, `frown` | The corners of the mouth go up or down |
| `mouthRound`, `mouthWide` | The lips round and push forward (o, u) or stretch sideways (ee) |
| `sneer` | The nose wrinkles and the upper lip rises |
| `cheekPuff` | The cheeks inflate |

The mouth channels are `jawOpen`, `smile`, `frown`, `mouthRound`, `mouthWide` and `cheekPuff`: the ones a voice takes
over while it speaks (see "How LipSync and Face meet").

What each viseme does to the mouth channels (the weight of the viseme times this, summed, clamped to 0..1), so that a face
with only channel targets still speaks:

| Viseme | jawOpen | mouthRound | mouthWide | smile | cheekPuff |
|---|---|---|---|---|---|
| `sil` | 0 | 0 | 0 | 0 | 0 |
| `PP` | 0 | 0 | 0 | 0 | 0.20 |
| `FF` | 0.12 | 0 | 0.15 | 0.10 | 0 |
| `TH` | 0.20 | 0 | 0.10 | 0 | 0 |
| `DD` | 0.25 | 0 | 0.15 | 0 | 0 |
| `kk` | 0.30 | 0 | 0 | 0 | 0 |
| `CH` | 0.15 | 0.55 | 0 | 0 | 0 |
| `SS` | 0.10 | 0 | 0.40 | 0.20 | 0 |
| `nn` | 0.15 | 0 | 0.10 | 0 | 0 |
| `RR` | 0.20 | 0.40 | 0 | 0 | 0 |
| `aa` | 0.80 | 0 | 0.10 | 0 | 0 |
| `E` | 0.40 | 0 | 0.50 | 0.30 | 0 |
| `I` | 0.25 | 0 | 0.70 | 0.40 | 0 |
| `O` | 0.50 | 0.80 | 0 | 0 | 0 |
| `U` | 0.20 | 1.00 | 0 | 0 | 0 |

For a `Puppet2D` the same table gives `mouthOpen` (= jawOpen), `mouthRound` (= mouthRound) and `mouthSmile` (= smile +
0.25 x mouthWide, at most 1).

## Names of the targets

`LipSync` and `Face` find the morph targets of a model by name, ignoring case, so the face of a model made by the engine
(`viseme_aa`, `jawOpen`, `blink_l`...) and an imported one work without a table of yours:

| Drives | Accepted target names |
|---|---|
| a viseme | `viseme_<name>` (engine and Oculus: `viseme_PP`, `viseme_aa`), the bare name (`PP`, `aa`), VRM `aa` `ih` (I) `ou` (U) `ee` (E) `oh` (O) |
| `blinkL`, `blinkR` | `blink_l`, `blink_r`, `blinkLeft`, `blinkRight`, ARKit `eyeBlinkLeft`, `eyeBlinkRight`; `blink` (VRM) closes both |
| `squintL`, `squintR` | `squint_l`, `squint_r`, `squintLeft`, `eyeSquintLeft`, and the right-hand forms |
| `browUpL`, `browUpR` | `browUp_l`, `browUp_r`, `browUpLeft`, `browOuterUpLeft` and the right-hand forms; `browUp` and `browOuterUp` drive both |
| `browDown` | `browDown`, `browDownLeft`, `browDownRight` (all of them drive it) |
| `browInnerUp` | `browInnerUp` |
| `lookX`, `lookY` | `lookRight` / `lookUp` for the positive half, `lookLeft` / `lookDown` for the negative half |
| `jawOpen` | `jawOpen` |
| `smile` | `smile`, `mouthSmile`, `mouthSmileLeft`, `mouthSmileRight` (both drive it) |
| `frown` | `frown`, `mouthFrown`, `mouthFrownLeft`, `mouthFrownRight` |
| `mouthRound` | `mouthRound`, `mouthFunnel`, `mouthPucker` |
| `mouthWide` | `mouthWide`, `mouthStretchLeft`, `mouthStretchRight` |
| `sneer` | `sneer`, `noseSneerLeft`, `noseSneerRight` |
| `cheekPuff` | `cheekPuff` |

The canonical channel names (`blinkL`, `jawOpen`...) are accepted too. Several targets may drive one channel (both
`mouthSmileLeft` and `mouthSmileRight` get the `smile` weight) and one target may drive several channels (`blink`). A face that
has visemes targets uses them, and its channel targets stay for the mood and the eyes; a face that has only channel targets
speaks through the table above. `resolve_face_morphs` in `fa/scene/viseme.h` is the function; it returns, per viseme and per
channel, the indices of the targets, in ascending order.

## The visemes track

`*.visemes.json` (`schemas/visemes.schema.json`, format `factoria.visemes/1`), made by `audio.visemes` from a voice clip or
written by hand:

```json
{
  "format": "factoria.visemes/1",
  "audio": "assets/audio/hello.wav",
  "seconds": 1.2,
  "language": "en",
  "cues": [
    { "t": 0, "viseme": "sil" },
    { "t": 0.08, "viseme": "DD" },
    { "t": 0.16, "viseme": "E", "weight": 0.8 },
    { "t": 0.31, "viseme": "nn" },
    { "t": 0.42, "viseme": "O" },
    { "t": 0.9, "viseme": "sil" }
  ]
}
```

| Key | Meaning |
|---|---|
| `format` | Always `"factoria.visemes/1"`. |
| `audio` | The voice clip it was made from (informative). |
| `seconds` | The length of the clip, 0 to 86400. Every cue is within it (1 ms of slack). |
| `language` | `"en"`, `"es"`... (informative; `audio.visemes` takes at most 32 characters). |
| `cues` | `{t, viseme, weight?}`: at time `t` seconds the mouth is in `viseme`, `weight` 0..1 of the way (default 1). Ascending in `t`, at least one millisecond apart; at most 100 000. |

A cue holds its shape until the next one. Neighbouring cues cross-fade the way a mouth does (coarticulation): the change into a
cue is centred on its `t`: it starts 40 ms before, is half way at `t` and is complete 40 ms after (a smoothstep over
`kVisemeBlendSeconds`, 80 ms), so a mouth moves into a sound slightly ahead of it, as a speaker's does. A first cue at `t` 0
is therefore only half in at 0: start a hand-written track with a `sil` cue, or put the first shape 40 ms in, and leave a
cue's `t` where the sound is at its clearest, not where it starts. `sample_visemes(track, t, weights)` gives the mix at any time: before the first cue
and after `seconds` the mouth is `sil`, at most three visemes are non-zero, no weight is negative and the weights add up to
1 or less (less when a cue's `weight` is under 1: the mouth is partly at rest). A mouth quicker than the blend (cues 10 ms
apart) keeps the three heaviest. The result depends only on the track and the time.

`write_visemes` rounds times, `seconds` and weights to the millisecond and leaves a weight of 1 out. It never writes a file
the reader refuses: a cue that is not finite, is out of order (before the cue kept before it), lands in the same millisecond as
that one, is past 86400 seconds or is the 100 001st is dropped, and `seconds` is raised to the last cue's time when the cues go
beyond it. Reading it again gives the same track.

An error names the file, the JSON pointer, what is wrong and the fix: `hello.visemes.json: /cues/3/viseme 'aaa' is not a
viseme. Did you mean 'aa'? Valid: sil, PP, ...`. A cue that is not after the one before, a time below 0, after the end,
NaN or infinity, a weight outside 0 to 1, an unknown key (with "did you mean"), a missing `seconds` and more than 100 000
cues are errors.

## Making a face that speaks

A model made by the engine gets every target `LipSync` and `Face` use from `model.morph.face` (docs/MODELING.md, "Face morph targets"): run `model.face {detect: true}` and then `model.morph.face`; the names above resolve with no table.

## Making a visemes track

The command `audio.visemes` makes a track from a voice clip in the project (it runs `analyze_visemes`, `fa/audio/visemes.h`, on
the decoded clip):

```json
{"path": "assets/voice/hello.wav", "transcript": "Hello, nice to meet you.", "language": "en"}
```

It writes `assets/voice/hello.visemes.json` next to the clip (`out` chooses another path; an existing file is kept unless
`overwrite` is true; `dryRun` returns the result and writes nothing, and an existing `out` is then only a warning), as one Undo step, and replies with `{path, seconds, cues,
visemesUsed, language, warnings, nextSteps}`. The track's `audio` is the clip's path. The command records a recipe in
`assets.json` (the clip's SHA-256, the transcript and the language), so `project.validate` warns when the clip changed and
`assets.regenerate` makes the track again. Then add a `LipSync` with `visemes` set to the track and `source` to the entity that
plays the clip.

The analysis reads it in 32 ms windows every 10 ms, and measures each window: how loud it is, whether it is a voiced sound
(a pitch), where the energy sits and the two lowest resonances of the mouth (the formants). It finds when somebody speaks
(voice activity, with a hysteresis so a breath is not a word) and takes the loudness and the vowel space from the clip itself,
so a quiet or a small voice works as well as a loud one. Nothing is downloaded and no model is used: on one platform the same
clip gives the same track; across platforms (arm64 and x86, other compilers) the math library can differ in the last digit, so a
time or a weight can land a millisecond or one step of 0.05 apart.

**Without a transcript** every window is classified: a vowel goes to the nearest of `aa`, `E`, `I`, `O`, `U` by its formants (two
vowels share the weight when it is between them), a hiss to `SS`, `CH`, `FF` or `TH` by its brightness, a short burst to `PP`,
`kk` or `DD` by where its energy is, a soft low murmur to `nn` and silence to `sil`. A short silence before a burst is the
closure of that stop. The result is smoothed, a shape shorter than about 50 ms (20 ms for a stop) is absorbed by its neighbour,
and each stretch becomes a cue placed at the middle of the transition into it. Expect the vowels and the open and closed mouth
to follow the voice well, and consonants to be approximate: `RR`, `nn` and `TH` in particular are guessed.
The analysis assumes an adult vowel space and corrects it only a little (about 10% either way, from the median formants of the clip), so
a voice with much higher formants (a child's) may confuse neighbouring vowels; give a `transcript` for such a voice.

**With a transcript** (`transcript` and `language`) the text decides which shapes come and the voice decides when. The text is
turned into phonemes (Spanish by its near-phonemic spelling; English by rules and a list of about 250 irregular words),
cut into syllables, and each syllable is laid on a syllable of the voice (a peak of its low-frequency energy) by a monotonic
alignment that tolerates a syllable the voice did not show and a peak the text does not have. Punctuation asks for pauses
(a comma a short one, a full stop or a line end a long one) and the alignment uses the silences the audio has near them. A
syllable's phonemes are spread inside it: the consonants of its onset before the vowel, the vowel at the peak, a diphthong's
second shape later and the consonants of its coda after. Expect a better mouth than without a transcript, as long as the text
is what is said; when fewer than half of the syllables of the shorter of the two (the text's or the voice's) find a place in the other the
analysis says so in its warnings, and the shapes are still spread evenly over what was heard.

Any other `language` (or none) reads the text with the Spanish-like rules, which are close for most Latin-script languages, and
warns that only `"en"` and `"es"` have rules of their own. Digits, symbols and other scripts are left out with a warning:
write numbers as words.

Every track starts with `sil` at 0 and ends with `sil` where the voice stops, with `seconds` the clip's length and `language`
as asked. A clip with no voice (silence, a very quiet clip) gives only the `sil` cue and an empty clip gives `seconds` 0.

Limits: a clip over 86 400 s (24 hours), a sample rate outside 8000 to 384000 Hz, more than two channels and a transcript over
100 000 bytes are errors that say how to split the work (one clip and one text per line of dialogue is the best size anyway);
so is a clip that would make more than 100 000 cues (the limit of the document). Samples that are NaN or infinite count as
silence. The analysis counts about 256 bytes of memory per 10 ms at its peak and refuses a clip that would need more than
512 MiB (about 5.8 hours of speech).

## Moods

A mood is a name for a set of channel weights. `Face.mood` names one and `Face.moodWeight` says how strongly it shows. Eight
exist in every project:

| Mood | Channel weights |
|---|---|
| `neutral` | none (every channel 0) |
| `happy` | smile 0.8, squintL 0.35, squintR 0.35, browUpL 0.1, browUpR 0.1, browInnerUp 0.1 |
| `sad` | frown 0.7, browInnerUp 0.8, browDown 0.15, squintL 0.15, squintR 0.15 |
| `angry` | browDown 0.9, frown 0.4, squintL 0.4, squintR 0.4, sneer 0.3 |
| `surprised` | browUpL 0.9, browUpR 0.9, browInnerUp 0.7, jawOpen 0.5, mouthRound 0.3 |
| `afraid` | browInnerUp 0.9, browUpL 0.5, browUpR 0.5, jawOpen 0.25, mouthWide 0.5 |
| `disgusted` | sneer 0.9, browDown 0.4, frown 0.5, squintL 0.4, squintR 0.4 |
| `thinking` | browUpL 0.55, browDown 0.2, squintR 0.35, mouthRound 0.25, frown 0.15 |

Your own moods go in a `*.moods.json` (`schemas/moods.schema.json`, format `factoria.moods/1`) that `Face.moods` names; a name
there wins over a built-in of the same name. Names are 1 to 64 characters and not case-sensitive; a
channel that is not named stays 0. A mood's weight is -1 to 1 for every channel. A negative `smile` counts as that much `frown` (and a
negative `frown` as `smile`); on any other channel a negative weight is read as 0, except `lookX` and `lookY`, which are -1 to 1
and add to the look. The face keeps what it writes inside the channel's own range, 0 to 1, or -1 to 1 for `lookX` and `lookY`. Channel names are read ignoring case, and `schemas/moods.schema.json` lists the canonical spelling:

```json
{
  "format": "factoria.moods/1",
  "moods": {
    "smug": { "channels": { "smile": 0.4, "browUpL": 0.6, "squintR": 0.3 } },
    "happy": { "channels": { "smile": 0.5 } }
  }
}
```

**A morph target named like a mood.** A target that is neither a viseme nor a face channel (an expression of an imported
character, such as `happy`) is driven by `Face.mood` when the mood has its name (not case-sensitive): that target shows
the mood at `moodWeight`, moving at most 1 / `moodBlend` per second, and the channels of the built-in mood of that name
are blended out. Such a name needs no `*.moods.json` entry (`relaxed`, `wink`...). A name the entity's moods document
defines is that document's mood instead: its channels drive the face and the target of the name stays off. `neutral`
drives no target.

An unknown mood name is an error with a did-you-mean list of every name that can be used; an unknown channel in a document is
an error at its JSON pointer with the list of the 17 channels. `write_moods` never writes a file the reader refuses: a mood with
an empty or over-long name, one that repeats an earlier name in any case, and those after the 256th are dropped. `mood_lookup(doc, name)` is the lookup, `builtin_moods()` the
presets.

## The LipSync component

Put it on the entity with the face (the one with `MorphWeights`, `Puppet2D` or `SpriteAnimator`).

| Field | Meaning |
|---|---|
| `visemes` | The `*.visemes.json` to play. |
| `source` | The entity whose `AudioSource` is the voice. Playing that sound starts the track, and the track ends with it. Empty: set `playing` to true. |
| `mode` | `track` (default): follow the file on the engine clock, the same on every run. `live`: read the voice that is playing on `source` with no file, in real time. A live mouth is presentation only: it can differ between runs, so keep rules and replays off it. The microphone is not an input. |
| `target` | `auto` (the first of MorphWeights, Puppet2D, SpriteAnimator that the entity has), `morph`, `puppet2d` or `sprite`. |
| `weight` | 0 to 1: how much of the mouth the voice drives. |
| `smoothing` | Seconds the written values take to follow the visemes (default 0.04). |
| `frames` | Sprite faces: viseme name to frame number. |
| `playing` | True while the track runs; set it to start from the beginning or stop. |
| `time` | Runtime: seconds into the track. Assigning it seeks. |
| `viseme`, `activity` | Runtime, read-only: the viseme that weighs most now, and 0 (silent) to 1 (a full sound). |

What it writes:

- `morph`: the weights of the viseme targets of `MorphWeights` (`viseme_aa`...), or, for a face with only channel targets,
  the mouth channels from the table above (`jawOpen`, `smile`, `mouthRound`, `mouthWide`, `cheekPuff`; `frown` is left to the
  mood). A model whose `MorphWeights.names` lists names but no mouth target gets the engine's own `viseme_<x>` names added, since
  `LipSync` cannot see the targets of the model file, only the names of the component; the added names are saved with the scene.
  When `names` is empty (with `weights` or without: weights by index, the model's own order), nothing is added, so no weight
  changes meaning and the renderer keeps reading the model's own names: `LipSync` logs once that the mouth targets must be
  listed in `MorphWeights.names` (an ARKit model loaded with no names never moves `jawOpen` until they are); the same holds for a model
  whose targets are already called `viseme_<x>`: list them, or the mouth does not move).
- `puppet2d`: `mouthOpen`, `mouthSmile` and `mouthRound` of the `Puppet2D` on the entity.
- `sprite`: the frame of the `SpriteAnimator` (see "Sprite faces").

The clock. A track runs on the engine clock, so the same run gives the same mouth. It starts from time 0 when `playing` turns
true, or when the `AudioSource` of `source` starts playing (a sound that ends or is stopped ends the track). A script that
assigns `time` while it runs seeks, and assigning `time` before it starts makes it start there. At the end of the track
`playing` becomes false and the mouth relaxes to `sil`. Setting `playing` to true while it is already true does nothing: set it to
false and then to true to restart. A game with the sound off still runs the track, on the clock. `time` and `playing` are the
only things to read or write: `viseme` and `activity` are written every step.

The mouth. Each viseme's weight follows the track through `smoothing` (an exponential low-pass of that many seconds, 0 = at
once), and at most three visemes weigh in the mouth at once. The written values are the animated ones blended with the voice by
`weight`: LipSync writes after the `Animator`, and a value that is no longer the one LipSync wrote last step (a clip or a script
moved it) is taken as the new base, so a clip that also animates the jaw is overridden in proportion to `weight` while the voice
speaks and gives the mouth back, through `smoothing`, when it ends. A `weight` or `smoothing` that is not a finite number (NaN or
infinity) counts as 0 and 0.04; both are kept in their ranges.

A track that cannot be read is not remembered: the next time the voice starts the file is read again, so a track made later in the
session (`audio.visemes`) plays without a restart. Problems are logged once: a track that cannot be read (the message names the file and the JSON pointer), an entity with none of
the targets, a `source` that is destroyed or has no `AudioSource` (the track then starts with `playing`), a bad `frames` entry.
### Live lip sync

In mode `live` the mouth follows the sound the `AudioSource` of `source` is playing right now, with no visemes file: a voice
made at run time (a text-to-speech line, a sound picked at random, a clip with no track yet). Each fixed step the engine reads
the newest 32 ms of that voice (1536 samples at 48 kHz; the same time at any device rate) from a tap of the mixer, measures them as `audio.visemes` does
(loudness, formants, hiss) and turns them into viseme weights, which then go through `smoothing` and `weight` like a track's.
`playing` is true while the source has a voice that plays and the mouth is at rest otherwise; a new sound of the same
`AudioSource` is followed at once.

- **Latency.** The samples are the block the mixer just made, which still waits in the output buffer of the audio device: what
  you hear now is older than them by the output latency (about 2048 samples, 46 ms, with the default device; the web's audio
  worklet queue is of the same order). So the mouth can run AHEAD of the sound by that latency less the display's own delay,
  and `smoothing` and the 32 ms window add a little lag back. If it looks early, raise `smoothing`; there is no field to delay
  it. Use mode `track` when the mouth has to match the sound exactly.
- **When the mixer stops.** Audio that is paused (`Audio::set_paused`), a stuck callback or a lost or changed output device stop
  new samples from arriving while the game keeps running. A tap that gets nothing new for 100 ms (or two of the device's
  blocks, when they are longer) counts as silence: `playing`
  turns false and the mouth goes to rest, instead of holding the last vowel.
- **Not deterministic.** What a step reads depends on when the audio device mixed its last block, so two runs differ and a
  replay does not show the same mouth. Keep game rules, scripts and recorded checks off a live mouth; use mode `track` for a
  scene that must look the same every run. A headless run (tests, the CLI) mixes on the engine clock, so there it repeats.
- **The voice, not the mix.** The tap takes the voice after its own volume, fades and occlusion and before its pan, bus and
  master volume: a quiet music bus or a muted master does not shut the mouth; a voice faded to 0 does.
- **Limits.** At most 16 voices are tapped at once (two `LipSync`s on the same `source` share one tap); one more voice logs a warning and keeps
  its mouth at rest until a tapped voice ends. The microphone is not an input. If the audio fails to start there is nothing to
  hear and the mouth stays at rest. It works wherever the mixer runs: every platform, the web and headless runs included.

## Sprite faces

A sprite sheet usually has a few mouth frames, not fifteen. `LipSync.frames` maps a viseme name to a frame number of the sheet,
for any subset:

```json
{ "LipSync": { "target": "sprite", "frames": { "sil": 0, "aa": 1, "O": 2, "E": 3 } } }
```

With `frames` empty the sheet's clips named `viseme_<name>` (`viseme_aa`) are the frames. A viseme without a frame uses the
nearest one that has, along a fixed chain; `sil` is the last resort, even when it has no frame either:

| Viseme | Falls back to, in this order |
|---|---|
| `PP` | sil, nn, DD |
| `FF` | TH, SS, DD |
| `TH` | DD, SS, nn |
| `DD` | nn, TH, kk, SS |
| `kk` | DD, nn, CH, aa |
| `CH` | SS, DD, kk, nn |
| `SS` | CH, DD, I |
| `nn` | DD, kk, TH |
| `RR` | O, U, DD |
| `aa` | E, O, I |
| `E` | I, aa |
| `I` | E, aa |
| `O` | U, aa |
| `U` | O, aa |

The frame shown is the one of the viseme that weighs most. While a voice speaks LipSync takes the animator over: it does not
play on its own, the grid is the sheet's (or the animator's) and the frame is written every step; when the voice ends the animator
gets back what it had (its clip, which starts over, or its frames and `playing`). A `frames` entry that is not a viseme name
(with a did-you-mean) or is outside the sheet is logged once and skipped. A sheet clip named `viseme_<name>` shows its first frame. The sprite path is all or nothing: the frame
changes when a viseme wins, and a `weight` between 0 and 1 does not blend frames (only `weight` 0 gives the animator back). If no
viseme has a frame, or the `Sprite` is removed while the voice speaks, the animator is left alone (or given back). If the sprite's
texture or its sheet is reloaded while the voice speaks, the grid and the frames are read again. `viseme_fallback(viseme, presentMask)` in `fa/scene/viseme.h` is the function.

## The Face component

| Field | Meaning |
|---|---|
| `lookAt` | The entity the eyes look at. Empty: `lookPoint` when `lookAtPoint` is on. |
| `lookOrigin` | The entity the look is measured from for the morph targets and `Puppet2D`: the head, or any entity that turns with the face. Empty: the entity of the `Face`. |
| `lookPoint` | A world point to look at when `lookAt` is empty and `lookAtPoint` is on (any point, the world origin too). |
| `lookAtPoint` | Look at `lookPoint` when `lookAt` is empty. Off (default): with no `lookAt` the eyes look straight ahead. |
| `lookWeight` | 0 to 1: how far the eyes follow (0 = straight ahead). |
| `lookYawLimit`, `lookPitchLimit` | Degrees the eyes may turn sideways and up or down. |
| `blink` | The eyelids blink on their own (default true). |
| `blinkInterval` | `[min, max]` seconds between two blinks, default `[2, 6]`, each 0 to 3600. A pair with min above max is put right when used (`face_blink_range`: the smaller is the minimum), not an error. |
| `blinkDuration` | Seconds one blink takes, default 0.15. |
| `mood`, `moodWeight`, `moodBlend` | The expression, how strongly it shows, and the seconds a change takes (default `neutral`, 1, 0.25). |
| `moods` | Optional `*.moods.json` with moods of your own. |

Every fixed step, right after `LipSync`, `Face` works out the 17 channels (the mood, the blink, the look) and writes them
to what the entity has: the `MorphWeights` (targets found by name, [Names of the targets](#names-of-the-targets)), the
`Puppet2D` parameters, the `eye_l` and `eye_r` bones of a skeleton. It writes on top of what a clip or a script left in the
same field, never over it: a morph target a clip holds at 0.3 and a mood that asks for 0.8 of it show 0.3 + 0.8 x 0.7. See
"How LipSync and Face meet" for the rule.

**The mood.** The name is looked up in `Face.moods` first, then in the built-ins (ignoring case). A change of `mood`,
`moodWeight` or of the document starts a blend that arrives in `moodBlend` seconds, in a straight line (0 = at once); the first
step starts at the mood. An unknown name logs one warning with a did-you-mean list and the face keeps the mood it had. A
`moods` document that cannot be read logs one warning and the built-ins stay; the project reads it again when the file changes
on disk.

**The blink.** The first blink comes a random time after the start, drawn between the two ends of `blinkInterval` with the world's
seeded random generator (`world.rng()`), so a replay blinks at the same moments. The next one is drawn when a blink starts and
comes that long after its start (a blink that is still going when the time comes is not interrupted: the next one starts when it
ends). One blink takes `blinkDuration` seconds (0.02 to 2): the lids close and open again along a smooth curve. It closes `blinkL`
and `blinkR` on top of the mood (the lids meet at `1 - (1 - mood)(1 - blink)`); with `blink` off nothing is drawn and the
lids stay as the mood and the animation hold them. A `Puppet2D` multiplies `eyeOpen` by `1 - lids`, so it reaches 0.

**The look.** The target is the position of `lookAt`, else `lookPoint` when `lookAtPoint` is on, else straight ahead. A destroyed
`lookAt`, a point that is not a number and a target at the very position of the face are no target: the eyes return to straight ahead.
The direction is measured from the origin and in the frame of the entity of the `Face`, or of `lookOrigin` when it names one, so a face
turned with its entity looks the right way. Put the `Face` on the head entity, or set `lookOrigin` to it: with the `Face` on a
character's root (the feet), a target at eye height is always above the origin and the morphs and the `Puppet2D` always look up.
The eye bones of a skeleton aim from their own place and need neither.

- 3D (an entity with `MorphWeights`, a `MeshRenderer`, or an `Animator` with a `model` or a skeleton): the entity's +Z is straight ahead and +X is the character's left. The
  yaw is the angle of the target around +Y, the pitch above the horizon; each is clamped by `lookYawLimit` and `lookPitchLimit`
  (a limit of 0 means the eyes do not turn on that axis) and divided by it, so `lookX` is -1 (`lookLeft`) when the target is
  at or past the left limit, +1 (`lookRight`) at the right one, and `lookY` is +1 (`lookUp`) up and -1 (`lookDown`) down. A
  target behind the head is clamped like any other (no flip: a target exactly behind keeps the side the eyes were on).
- 2D (an entity with a `Puppet2D` and no 3D part: no `MorphWeights`, and an `Animator` with 2D clips and no skeleton counts as 2D):
  the target in the entity's own frame (x to the right of the picture, y up), the same limits and the same rule, with the
  character facing the viewer: a target on the entity's +x (the character's left) is a negative `lookX`, one on its -x a positive one.
  `lookX` and `headTurn` agree, so the head turns to the side the eyes look at.
- `lookWeight` scales it (0 = straight ahead). `lookX` and `lookY` follow with a time constant of 0.05 seconds, so the eyes do
  not jump when the target does. A mood's own `lookX` and `lookY` add to it for the morph targets and the `Puppet2D`; with eye
  bones the bones follow the target only, and a mood's `lookX` and `lookY` are not applied to them.
- Morph targets: `lookRight` and `lookUp` get the positive part, `lookLeft` and `lookDown` the negative one. A skeleton with
  eye bones (role `eye` with side `l` and `r`, as `rig.create` makes them; else nodes named `eye_l` and `eye_r`) turns the bones instead, with `solve_look_at`
  inside the same limits and `lookWeight`, at most 720 degrees a second, after IK3D and before the spring bones; the look
  targets of the morphs are then left alone, and the other channels (lids, brows, mouth) still go to the morphs.
- `Puppet2D`: `lookX` and `lookY` are written, and `headTurn` takes a quarter of `lookX` (the head follows the eyes a little, to
  the same side: `headTurn` +1 is the character's right as well). A mood's `lookX` looks to the same side of the character in 3D and in 2D.

**What goes where.**

| Channel | Morph targets | `Puppet2D` |
|---|---|---|
| `blinkL`, `blinkR` | the blink targets | `eyeOpen` = `eyeOpen` x (1 - average of the two lids) |
| `browUpL`, `browUpR`, `browInnerUp`, `browDown` | their targets | `browRaise` += average of the two raises + 0.5 x `browInnerUp` - `browDown` |
| `smile`, `frown`, `mouthWide` | their targets | `mouthSmile` += `smile` - `frown` + 0.25 x `mouthWide` |
| `jawOpen` | its target | `mouthOpen` += `jawOpen` |
| `mouthRound` | its target | `mouthRound` += `mouthRound` |
| `lookX`, `lookY` | the four look targets | `lookX`, `lookY` += the look; `headTurn` += 0.25 x `lookX` |
| `squintL`, `squintR`, `sneer`, `cheekPuff` | their targets | nothing (no parameter) |

A morph target that several channels name takes the largest of them. A target `Face` writes ends at 1 (`pre + value x (1 - pre)`),
a `Puppet2D` parameter stays in its own range. A face that has no target, parameter or eye bone to write logs one warning that
says what to add, and carries on (the check waits until an `Animator` has loaded its skeleton).

## How LipSync and Face meet

Both can write the same targets, so they follow one rule: the mood drives every channel, and the mouth channels (the
six above) are scaled by `1 - activity` of a `LipSync` on the same entity, so a smiling face does not fight the
shape of a vowel and the mouth is the mood's again when the voice stops. The brows, the eyes and the lids are never
taken over. A face without `LipSync` shows the mood on the mouth too.

The order of one step is the animator (clips), `LipSync`, `Face`, `Puppet2D`. A field is written by the one that runs last, and
each one gives back what it wrote before the one that follows it starts: before `LipSync` runs, `Face` puts back the value a
field had when `Face` found it (the clip's or the script's, with `LipSync`'s on top), unless a clip or a script wrote the
field again since, in which case that is the new value. So a value the game sets by script stays the game's, and nothing piles up
step after step. When the `Face` component is removed from an entity that stays (the running engine, `World::on_component_removed`), it
gives back what it wrote the same way: a half-closed blink opens again. The same holds for a removed `LipSync`: the mouth values go
back to what they were and a sprite's animator is given back. Nothing is given back when the whole entity is destroyed, and a world
that runs without the engine's registration (a bare `World`) keeps the last values until a clip or a script writes them. The
3D eye bones are not given back: the next animation pose rewrites them. A copied `Face` starts with fresh state, so two copies draw
their own blink times.

## Puppet2D parameters

`Puppet2D` has three more parameters for faces, `mouthRound` (0 to 1, lips rounded), `lookX` and `lookY` (-1 to 1, the
eyes), all 0 by default. `deformations` key them like `mouthOpen`; see
[Puppet2D](ANIMATION_2D.md#puppet2d-face-and-body-parameters).
