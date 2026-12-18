[Back to the index](../README.md)

# Components: Animation

## Face

Since 0.69.0.

The life of a face: the eyes look at something within limits, the eyelids blink on their own, and the face holds a mood. It drives abstract channels (blinkL, blinkR, browUpL, jawOpen, smile, lookX... docs/animation/ANIMATION_FACES.md) that it writes to what the entity has: the morph targets of its MorphWeights (found by name, with the Oculus, VRM and ARKit aliases), the eye bones of its skeleton (a look-at on `eye_l` and `eye_r` with the limits below), the parameters of its Puppet2D (eyeOpen, browRaise, mouthSmile, lookX, lookY). Every fixed step, after LipSync and before the Puppet2D. A mood moves every channel and the mouth ones (jaw, smile...) give way to the voice while a LipSync on the entity speaks; a blink closes the eyelids on top of the mood. Blink times come from the world's seeded random generator, so a replay blinks at the same moments. docs/animation/ANIMATION_FACES.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `lookAt` | entity |  | Id of the entity the eyes look at (a head or a camera, say). Empty = look at `lookPoint` when `lookAtPoint` is true, else straight ahead. |
| `lookOrigin` | entity |  | Id of the entity the look is measured from for the morph targets and the Puppet2D: the head, an eye or any entity that turns with the face. Empty = this entity. A Face on a character's root (its feet) with no `lookOrigin` sees a target at eye height as always 'up'; point this at the head. The eye bones of a skeleton aim from their own place and ignore it. |
| `lookPoint` | vec3 | `[0.0,0.0,0.0]` | A world point [x, y, z] to look at when `lookAt` is empty and `lookAtPoint` is true. Any point, the world origin included. |
| `lookAtPoint` | bool | `false` | true = when `lookAt` is empty, look at `lookPoint`. false (default) = with no `lookAt` the eyes look straight ahead. |
| `lookWeight` | float | `1.0` | 0..1: how far the eyes follow the target; 0 = straight ahead, 1 = all the way to the limits at most. Range 0.0..1.0. |
| `lookYawLimit` | float | `40.0` | Degrees the eyes may turn sideways from straight ahead; a target further round is looked at as far as this allows. Range 0.0..180.0. |
| `lookPitchLimit` | float | `25.0` | Degrees the eyes may turn up or down from straight ahead. Range 0.0..90.0. |
| `blink` | bool | `true` | true = the eyelids blink on their own, at a random time between `blinkInterval[0]` and `blinkInterval[1]` seconds after the last blink. false = they never do (an animation may still). |
| `blinkInterval` | vec2 | `[2.0,6.0]` | [min, max] seconds between two blinks: [2, 6] by default, each 0 to 3600. The next time is drawn between them from `world.rng()` after each blink, so it is the same on every run of a seed. A pair with min above max, or a NaN, is put right when used (the smaller is the minimum), never an error. Range 0.0..3600.0. |
| `blinkDuration` | float | `0.15` | Seconds one blink takes, from open to closed to open again: 0.15 by default. Range 0.02..2.0. |
| `mood` | string | `"neutral"` | The expression the face holds: neutral, happy, sad, angry, surprised, afraid, disgusted, thinking, or a mood of `moods`. Changing it blends to the new one over `moodBlend` seconds. An unknown name logs one warning with a did-you-mean list and keeps the face as it was. |
| `moodWeight` | float | `1.0` | 0..1: how strongly the mood shows (0.5 = a half-hearted smile for happy). Range 0.0..1.0. |
| `moodBlend` | float | `0.25` | Seconds a change of `mood` or `moodWeight` takes to show in full. 0 = at once. Range 0.0..10.0. |
| `moods` | asset (moods) | `""` | Project-relative path of a *.moods.json (format factoria.moods/1) with moods of your own, each a set of channel weights. A name there wins over a built-in of the same name. Optional. |

## LipSync

Since 0.69.0.

Makes a face speak: it turns the visemes (mouth shapes: sil PP FF TH DD kk CH SS nn RR aa E I O U) of a voice into the mouth of the entity. `visemes` is a *.visemes.json made by audio.visemes (or by hand); the shapes cross-fade as a person's mouth does (at most three at once) and are written every fixed step, after the Animator and before the Puppet2D, to the first target the entity has: the morph targets of its MorphWeights (viseme_aa... when the face has them, else the jawOpen, mouthRound, smile... channels), the mouth parameters of its Puppet2D (mouthOpen, mouthSmile, mouthRound), or the frame of its SpriteAnimator (`frames`). With `source` naming an entity that has an AudioSource, playing that sound starts the track; `time` then follows the engine clock since it started, so the same run always gives the same mouth. `mode` live reads the voice that is playing instead (a sound with no track; presentation only, it can differ between runs). Write `playing` to start or stop it from a script. Face on the same entity keeps the rest of the face (eyes, brows, mood) away from the mouth while a voice speaks. docs/animation/ANIMATION_FACES.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `visemes` | asset (visemes) | `""` | Project-relative path of the *.visemes.json track (format factoria.visemes/1) to play. Empty = no track (mode live needs none). |
| `source` | entity |  | Id of the entity whose AudioSource is the voice. Starting that sound starts the track and the track ends with it; mode live reads that voice. Empty = the track runs when `playing` is set true. |
| `mode` | enum: track \| live | `"track"` | track = follow the *.visemes.json on the engine clock (deterministic, the default). live = read the voice that is playing on `source`, with no track: its loudness and tone choose the mouth, in real time. A live mouth is for presentation: it is not the same on every run and is not for rules or replays. |
| `target` | enum: auto \| morph \| puppet2d \| sprite | `"auto"` | What to write. auto = the first this entity has: MorphWeights (3D faces), Puppet2D, SpriteAnimator. morph = the MorphWeights (targets named viseme_<name>, the Oculus, VRM and ARKit names of docs/animation/ANIMATION_FACES.md, and for a face with only channel targets the jawOpen, mouthRound, mouthWide and smile mix of the visemes). puppet2d = Puppet2D.mouthOpen, mouthSmile and mouthRound. sprite = SpriteAnimator.frame from `frames`. |
| `weight` | float | `1.0` | 0..1: how much of the mouth the voice drives; 0 leaves it to the animation, 1 takes it over. Range 0.0..1.0. |
| `smoothing` | float | `0.04` | Seconds the written values take to follow the visemes (a low-pass on top of the cross-fade of the track): 0 = exactly the track, larger = a softer mouth. 0.04 by default. Range 0.0..1.0. |
| `frames` | json | `{}` | target sprite: an object that maps a viseme name to a frame number of the SpriteAnimator sheet, for example {"sil": 0, "aa": 1, "O": 2, "E": 3}. Any subset: a viseme without a frame uses the nearest one that has (docs/animation/ANIMATION_FACES.md, "Sprite faces"). Empty = the sheet's clips named viseme_<name> (viseme_aa, viseme_PP...). |
| `playing` | bool | `false` | True while the track runs. Set it true to start from the beginning (a track with no `source`); set it false to stop (the mouth closes). It becomes false when the track ends. With a `source` it follows the sound. |
| `time` | float | `0.0` | Runtime state: seconds into the track. Assigning it seeks. Runtime-only (not saved). |
| `viseme` | string | `""` | Runtime state, read-only: the name of the viseme that weighs most now ("sil" when the voice is silent). Read-only. Runtime-only (not saved). |
| `activity` | float | `0.0` | Runtime state, read-only: 0 = silent, 1 = a full sound (1 minus the weight of sil). Face uses it to keep mood off the mouth while a voice speaks; a script can use it to know that someone is talking. Read-only. Runtime-only (not saved). |

