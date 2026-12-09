---
name: pixel-art-rules
description: What makes pixel art read well (outlines, clusters, ramps, shading, dithering, animation timing) and the check for each. Read before drawing or judging it.
---

# Pixel-art rules

Pixel art is judged at the size it is shown, one texel per screen pixel. Every rule below is a means to one end: the
player reads the picture at a glance. `make-art` says how to run the loop; this says what good looks like and how to
check it. `checklist.md` (skills_read with `file`) is the same list as questions, for the critic.

Turn the style on first: `assets.json` `style.pixelArt: true` and a `style.palette` (docs_read {"name":"assets"}, "House
style"). `assets.check_art` then runs `pixelArt.edges` (no half-transparent edge pixels) and `pixelArt.colours` (a small
palette), and the palette rules.

## 1. Readability first
- Silhouette before detail: fill the shape in one flat colour (image.pixel / image.draw on a layer) and ask whether you
  still know what it is. Fix the silhouette before you add a single inner pixel.
- Test at 1x, never zoomed: `assets.contact_sheet` at the on-screen size over the game's backgrounds, and
  `assets.preview_in_scene`. A detail you only see at 4x is not there. The object must stand out from the background
  (value contrast first, hue second).
- Spend pixels where the eye looks: the face, the hands, the thing the player must act on. Leave the rest simple.

## 2. Outlines
- One outline policy for the whole game (weight, colour rule) and written in the style (`style.outline`;
  `assets.check_art` rules `outline.color`, `outline.width`).
- Prefer a coloured outline (a dark shade of the fill's hue) to pure black; black flattens everything but suits a
  strong cartoon look when it is the policy.
- Selective outline (sel-out): the outline takes the colour of what is next to it, lighter on the lit side, so the
  shape breathes. `image.pixel.outline` has `flat`, darkest-of-ramp and selective modes.
- Lines are 1 pixel wide and clean: no doubled pixels at corners (L-shaped steps), no gaps.

## 3. Clusters and noise
- Colour in clusters: a few readable shapes of one colour, not a speckle. A pixel that touches no neighbour of its own
  colour (an orphan) is noise; either grow it into a cluster or remove it.
- Curves go in even steps: runs of 1-2-3 pixels rising or falling smoothly, never 2-1-2-1 wobbles and never a pixel that
  breaks a line (a jaggy).
- `image.pixel.cleanup` removes orphans, doubles and jaggies; run it, then look: it cannot know an eye, a star or a
  sparkle that is meant to be a single pixel.

## 4. Ramps
- Few steps: 3 to 5 colours per material, shared between objects so the palette stays small.
- Hue shift: shadows lean cooler and a little more saturated, lights warmer and less saturated (or the reverse for a
  cold scene); do not just darken and lighten one hue, it goes muddy.
- Each step must be visible: neighbouring colours that differ too little waste a colour and cause banding; at 1x the
  ramp's steps should be told apart.
- `image.palette.generate` makes a ramp with hue shifting (OKLab) from a base colour; `image.palette.list` /
  `image.palette.import` manage the palettes; `assets.check_art` `palette.offShare` finds pixels off the palette, and the
  `value.*` and `saturation.*` rules the contrast and saturation range.

## 5. Banding and pillow shading
- Banding: stripes of colour that follow the outline, one band per step, parallel to the edge. Break them: let the
  shade shape follow the form (a cylinder shades along its length, a ball in a crescent), not the border.
- Pillow shading: light and dark wrapped around the edges and bright in the middle, as if the lit side did not exist.
  Pick one light direction (`style.lightDirection`, usually upper left), and shade the sides facing away from it.
  `image.pixel.shade` makes the bands from the style's light; `assets.check_art` has a light-direction rule.
- Ink-heavy shading (more than 3 tones on a 16 pixel object) is often too much: drop a step.

## 6. Dithering
- Use it to blend two ramp steps on a large surface (sky, ground, a gradient) or to suggest texture, in a regular
  checker or a few ordered patterns; keep one pattern per surface.
- Do not dither small sprites (under about 24 pixels), faces, outlines or anything that moves: at 1x it reads as noise
  and shimmers in animation. `image.pixel.dither` (ordered, from a selection) does it palette-exact.

## 7. Anti-aliasing by hand
- The picture has hard edges: alpha is 0 or 255 (`pixelArt.edges`). Never scale with a smooth filter
  (`image.pixel.scale` scales by nearest neighbour; `image.pixel.rotate` is RotSprite, which rotates without blur).
- Where a long diagonal or a curve against a flat background shows a jaggy, add one pixel of an in-between ramp colour
  at the step (manual AA), only on the inside of the shape and never against a transparent background.
- A picture drawn on a grid and then scaled or blurred is recovered with `image.detect_pixel_grid` and
  `image.to_pixel_art` (`pixelSize: "auto"`), not by hand.

## 8. Animation timing
- Key poses first (contact, down, passing, up for a walk), then in-betweens. Draw the extreme of a motion and the
  frames that sell it; hold a pose a frame longer to give it weight (`image.frame.set` per-frame durations).
- Frame counts that work: idle 2-4, walk 6-8, run 6-8, attack 3-6 (fast anticipation, a held impact frame, a slow
  recovery), jump 3-5, hit and death 3-6. A loop returns to its first pose exactly, so the last frame is not a copy of
  the first.
- Smears: one frame that stretches along the motion (a swing, a dash) replaces many in-betweens; use it for 1-2 frames
  only.
- Subpixel motion: pixel art cannot move half a pixel, so fake it by shifting the interior colours of the shape (the
  highlight, the hair, the limbs) while the outline stays put, and keep the whole object on whole-pixel positions in the
  game; a body that glides at fractional positions shimmers.
- Keep the silhouette and the baseline steady between frames: `image.sheet_fix` aligns frames, `assets.preview_sheet`
  and the sheet checks report a loop seam (the last frame too far from the first) and size or baseline jumps, and
  `onion: true` on `image.pixel` shows the neighbouring frames while you draw.

## The loop
Draw the silhouette, add the ramps, shade, outline, clean up; then `assets.check_art`, `assets.contact_sheet` at 1x,
fix, check again. Judge by the checklist: a picture passes when every item is either met or a deliberate choice you can
name.
