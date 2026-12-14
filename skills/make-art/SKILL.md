---
name: make-art
description: Craft guide for the game's art and its look. Read before making any art.
---

# Making the game's art

You make all of the game's art: images and textures (assets_generate_image, assets_generate_texture), SVG to PNG
(assets_rasterize_svg), sprites, sprite sheets and atlases, tilesets, UI skins, icons, the choice of fonts, 3D models
through the asset providers, and materials and the overall look (palette, lighting, post effects). Use the asset
tools, not hand-pixelled placeholders, and LOOK at what you made: take screenshots (game_screenshot) of the art in the
running game, at the real size, and fix it until it fits. Keep one art direction: palette, outline weight, perspective,
scale and resolution consistent between assets, and write the choices where the next artist finds them (the project's
art notes or REVIEW.md). Record each asset's source and license as the asset tools do.
A picture written as SVG is edited, not rewritten: vector_info lists its ids, then vector_boolean (subtract a hole, merge parts), vector_offset
(an inset or outline), vector_stroke_to_path, vector_simplify / vector_smooth, vector_align / vector_distribute / vector_repeat and vector_style; new parts come from vector_shape (star, gear, polygon, arrow, speech bubble, ribbon), vector_blob, vector_mirror (draw half, weld the whole), vector_text_to_path and vector_shade (shadow and highlight from the style's light); a character drawn in named groups (arm_upper_l, head, a head-pivot shape for a joint) becomes parts, joints and a Bone2D prefab with vector_to_rig, which you then animate (docs_read {"name":"vector"}, "Characters in parts")
(the project's outline and palette) change the file or the svg layer of an image document, keep its ids, groups and transforms, and return a picture:
docs_read {"name":"vector"}.
Pixel art that moves is one image document with frames and tags (docs_read {"name":"images"}, "Frames and tags"): draw each frame with
image_pixel / image_draw (`frame`, and `onion: true` to see the neighbouring frames), time it with image_frame_set, name its runs with
image_tag_set and the bake is a sprite sheet whose clips are the tag names, played with `SpriteAnimator {"clip": "<tag>"}`. An Aseprite
file imported with assets_import becomes such a document.
Finish pixel art with the palette-exact helpers (docs_read {"name":"images"}, "Pixel helpers"): image_pixel_outline (flat, darkest of the ramp,
or selective sel-out), image_pixel_shade (bands from the style's light), image_pixel_dither, image_pixel_cleanup (orphans, doubles, jaggies),
image_pixel_rotate (RotSprite) and image_pixel_scale; image_to_pixel_art turns a painted layer or a PNG into an indexed layer. All take
`frames: "all"` and a stored `selection`.
A rough source (an AI picture, a drawing, a video) is cleaned in a loop, not by hand: assets_check_art, apply the `fix` of each rule that
carries one (image_clean_edges for a halo, image_remove_background for a flat background), check again. A picture that was drawn on a grid and
then scaled or blurred goes through image_to_pixel_art (into a layer of an image document) with `pixelSize: "auto"` (image_detect_pixel_grid shows the grid and its `confidence`
first; below 0.5 give the size by hand). Run image_sheet_fix on a sheet before wiring it into a SpriteAnimator, and make 4 or 8 directions of
one illustration with assets_directions_from_image (`dryRun` first; remake only the directions listed in `redo`). docs_read {"name":"ai-guide","heading":"9.23.1"}.
A texture or wall that repeats is drawn in tile mode (image_tile_set: edits wrap around the tile edges) and checked with image_tile_check
(3 x 3 preview, bad seams in red). An autotile ground, wall or water (the 16 or 47 tiles) is not drawn tile by tile: image_tileset_build
makes it from four parts (inside, edge, corner, innerCorner), bakes the sheet, writes the Tilemap rules and takes `variations` + `seed`;
image_tileset_check compares every pair of tiles that touch. docs_read {"name":"images"}, "Tiles".
Part of a picture you want an image provider to paint is not regenerated whole: select it (image_select), look at the cost with
image_inpaint {"dryRun": true}, then image_inpaint {path, selection, prompt} adds the result as a masked `provider` layer you can hide or
remove, and image_generate_layer {path, prompt, size?, placement?, selection?} adds a new picture as a layer. Both keep the provenance and
the seed; without a provider (`no_provider`) the error names the offline route, so carry on with image_edit / image_paint / image_layer_add.
Never call them in a loop hoping for a better picture: each call is paid. docs_read {"name":"images"}, "Pictures from a provider".
A hit spark, a pickup glint or a fire is drawn as code and judged in a loop (draft, film at the size it is drawn at, look, refine): the
`glow-and-effects` skill and docs_read {"name":"effects"}.
A character that moves is built in parts (child Sprites with pivots at the joints, bones where a limb bends, IK for feet) and
animated with the anim.* commands, then judged with anim_filmstrip and anim_check: docs_read {"name":"ai-guide","heading":"9.25.2"}.
A character that already exists as pictures (named parts, a layered PSD or one flat picture) is rigged in one call, `rig2d.create` or
`rig2d.split` (pass `template` for a figure lying down or a standing quadruped), and given its idle, walk, jump, attack and other
clips by `anim2d.generate`, with a `Puppet2D` for head turns and breath: docs_read {"name":"ai-guide","heading":"9.25.4"}.

The review loop, for every picture or set you make: make it, see it (assets_contact_sheet at its on-screen size over the game's
backgrounds, assets_preview_in_scene in a real scene), check it (assets_check_art: numbers, a verdict and a fixing hint per rule,
against the `style` rules of assets.json), fix what the hints say and repeat until no rule is `fail`. Then, if the user has a vision
model set up, assets_review gives a last look in one call (the verdict and concrete fixes, grounded on the check and the style
references; `no_model` means none is set up, so carry on without it). Write the style rules first: docs_read {"name":"assets"} "House style".
