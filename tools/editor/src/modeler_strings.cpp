#include "modeler_strings.h"

namespace fa::editor {

namespace {

// Split in blocks: MSVC limits one initializer list's size.
Json frame_texts() {
    return Json{
        {"panel", "Model"},
        {"document", "Document"},
        {"no_documents", "No *.model.json under assets/ (model.create makes one)."},
        {"empty",
         "Open a model document (*.model.json) from the list above, or double click one in the Project panel."},
        {"empty_make", "model.create makes one; model.preview and model.check look at it from outside the editor."},
        {"invalid", "This model document does not load:"},
        {"invalid_fix",
         "Fix it with the Console (model.edit, fs.edit) or an editor, then Reload. model.info lists every problem with "
         "its JSON pointer."},
        {"running", "The game is running: stop it to edit the model."},
        {"save", "Save"},
        {"save_tip",
         "Bakes the .glb next to the document (model.bake). Ctrl+S while this panel has the keyboard.\nEvery edit is "
         "already written to the document; baking is what changes the model the game loads."},
        {"overwrite", "Replace foreign file"},
        {"overwrite_tip",
         "Bake over a .glb that nothing of ours made (no recipe in assets.json). Off: the bake stops with a message "
         "instead."},
        {"reload", "Reload"},
        {"reload_tip", "Reads the file again; the undo steps stay."},
        {"evaluating", "evaluating..."},
        {"cancel", "Cancel"},
        {"side", "Tools"},
        {"side_tip",
         "Shows the parameters, parts, knobs and tools beside the view in place of the tree: the panel is too narrow "
         "for both columns."}};
}

Json tree_texts() {
    return Json{
        {"tree", "New tree"},
        {"tree_tip", "tree.create: a model document with a `tree` node of the preset, its bark and leaf textures, a "
                     "lower level and "
                     "a trunk collider, baked to a .glb. It opens here, and its knobs are the sliders."},
        {"tree_preset", "Kind of plant"},
        {"tree_preset_tip", "The kind of plant: oak, conifer, palm, bush, dead tree or grass tuft."},
        {"tree_seed", "seed"},
        {"tree_seed_tip", "Picks the shapes: the same seed grows the same tree, another seed another one."},
        {"tree_dice", "Dice"},
        {"tree_dice_tip", "Rolls a new seed (the editor's own repeatable generator, 0 to 9999)."},
        {"tree_height", "height m"},
        {"tree_height_tip",
         "Height in metres, 0.05 to 100. 0 leaves it to the preset (oak 6, conifer 9, palm 7, bush 1.2, dead 5, grass "
         "0.5)."},
        {"tree_impostor", "Impostor"},
        {"tree_impostor_tip",
         "Also bakes the impostor atlas (model.bake_impostor, 12 views): the flat picture a far tree is drawn with. "
         "Takes longer."},
        {"tree_create", "Create"},
        {"tree_create_tip",
         "Runs tree.create into a new assets/models/<preset>.model.json (a number is added when the name is taken: "
         "nothing is replaced). It is not an undo step: the new files stay until you delete them."},
        {"tree_growing", "growing {doc}... {seconds} s"},
        {"operations", "Operations"},
        {"no_nodes", "The document has no nodes yet."},
        {"enabled", "Use {node}"},
        {"enabled_tip",
         "Off leaves the node, and everything below it, out of the model (enabled: false in the document)."},
        {"new_op", "Operation to add"},
        {"add", "Add"},
        {"add_tip", "Adds a node of that operation (model.edit add): into the picked group or modifier, else at the "
                    "end of the top "
                    "level. An outline is drawn instead (Draw), at the top level."},
        {"remove", "Remove"},
        {"remove_tip", "Removes the picked node and everything below it (model.edit remove). Undo brings it back."},
        {"check", "Check"},
        {"check_tip",
         "model.check: scale against a 1.8 m figure, flipped normals, open and non-manifold edges, degenerate "
         "triangles, triangles over the platform budgets."},
        {"check_stale", "(from before the last edit)"},
        {"check_clean", "Nothing found."},
        {"findings", "Findings"}};
}

Json view_texts() {
    return Json{
        {"show_model", "Model"},
        {"show_pair", "Before and after"},
        {"view", "View of the model"},
        {"view_tip",
         "Drag to orbit, wheel to zoom. Back faces are dark red: a model that shows red from outside has flipped "
         "triangles."},
        {"eval_error", "The model cannot be evaluated: {error}"},
        {"no_mesh", "No mesh to show."},
        {"preparing", "Preparing..."},
        {"painting", "Painting..."},
        {"shaded", "Shaded"},
        {"wire", "Wire"},
        {"ortho", "Ortho"},
        {"ground", "Ground"},
        {"figure", "Figure"},
        {"figure_tip", "Stands a 1.8 m figure beside the model, to judge its scale (shaded view only)."},
        {"reset_view", "Reset view"},
        {"paint", "Paint"},
        {"paint_tip", "Paint on the model: the left button paints, the right and middle buttons orbit."},
        {"draw", "Draw"},
        {"draw_tip",
         "Draw an outline on a front, side or top view and get an inflated shape (an `outline` node), or edit the "
         "points of the picked one."},
        {"mode_shaded", "Shaded"},
        {"mode_shaded_tip", "The model as the game lights it."},
        {"mode_normals", "Normals"},
        {"mode_normals_tip",
         "The world normal as a colour: flipped or faceted normals show as a colour that jumps or a hard edge."},
        {"mode_uv", "UV density"},
        {"mode_uv_tip",
         "Texels of the base colour texture per pixel: blue is blurry, green is right, red wastes texture."},
        {"mode_overdraw", "Overdraw"},
        {"mode_overdraw_tip", "How many triangles cover each pixel, hidden ones included."}};
}

Json param_texts() {
    return Json{
        {"parameters", "Parameters"},
        {"params_pick", "Pick a node in the tree to edit its parameters."},
        {"params_how",
         "Every change is a model.edit call and one undo step; a slider shows its value in the view while you drag and "
         "writes it when you let go."},
        {"params_gone", "That node is gone."},
        {"reset", "Reset"},
        {"reset_tip", "Takes the field out of the document: back to its default."},
        {"default", "default"},
        {"edit_in_view", "Edit in the view"},
        {"edit_in_view_tip", "Turns Draw on: drag, add and remove the points there."},
        {"not_set", "(not set)"},
        {"json_field_tip",
         "This field is a {type}: change it with model.edit {{\"op\":\"set\",\"target\":\"{target}\",\"values\":{{\""
         "{field}\":...}}}} in the Console."},
        {"not_readable", "(not readable)"},
        {"bound_value_tip", "The value the knobs give now, as the viewport shows it. Change it with the knob (Knobs "
                            "section), or Unbind to "
                            "write this value in the field."},
        {"bound", "{param} <- knob {knob}"},
        {"unbind", "Unbind"},
        {"unbind_tip", "Writes the value the knob gives now in the field: it is a plain value again (one undo step)."},
        {"bind", "bind"},
        {"bind_tip",
         "Points this field at a knob (model.edit bind): it then takes the knob's value, and a knob drag moves it."},
        {"bind_entry", "Which entry of the list:"},
        {"entry_x", "x / 1st"},
        {"entry_y", "y / 2nd"},
        {"entry_z", "z / 3rd"},
        {"entry_w", "4th"},
        {"bind_scale", "scale"},
        {"bind_scale_tip", "A number knob gives knob * scale + offset."},
        {"bind_offset", "offset"},
        {"parts", "Parts"},
        {"part_none", "(none)"},
        {"part_tip", "{triangles} triangles. Drawn in orange in the view."},
        {"no_parts", "No node names a part (give one a `part`)."}};
}

Json knob_texts() {
    return Json{
        {"knobs", "Knobs ({n})"},
        {"knobs_tip",
         "Named values the nodes can use (docs/MODELING.md, \"Knobs\"): one document, a whole family of models."},
        {"no_knobs",
         "No knobs yet. A knob is a named value (a width, a roof slope, a material) that nodes use, so one document "
         "makes a family of models."},
        {"knob_tip_unused", "{doc}\nNothing refers to it yet: bind a parameter to it (the \"bind\" button next to a "
                            "parameter).\nDrag: the "
                            "view follows. Letting go writes the knob's default in the document (one undo step). The "
                            "value of one asset is "
                            "what model.bake {{knobs}} records."},
        {"knob_tip_used", "{doc}\nUsed by {n} reference(s): {first}\nDrag: the view follows. Letting go writes the "
                          "knob's default in the "
                          "document (one undo step). The value of one asset is what model.bake {{knobs}} records."},
        {"knob_remove", "Remove"},
        {"knob_remove_tip",
         "Removes the knob (model.edit remove_knob). Refused while a node uses it: unbind its parameters first. Undo "
         "brings it back."},
        {"knob_new", "+ Knob"},
        {"knob_new_tip",
         "Adds a knob to the document (model.edit knob): a name, a type, its default and a sentence that says what it "
         "changes."},
        {"knob_name", "name (letters, digits, _)"},
        {"knob_type", "Type"},
        {"knob_number", "number"},
        {"knob_switch", "switch (true or false)"},
        {"knob_colour", "colour"},
        {"knob_text", "text"},
        {"knob_default", "Default"},
        {"knob_range", "Limit the range"},
        {"knob_min", "Minimum"},
        {"knob_max", "Maximum"},
        {"knob_on", "default on"},
        {"knob_default_text", "default text (a material or part name)"},
        {"knob_doc", "what it changes (a sentence)"},
        {"knob_add", "Add knob"},
        {"knob_needs", "A knob needs a name and a doc: the sentence people and AIs read to know what it changes."}};
}

Json variant_texts() {
    return Json{
        {"variants", "Variants..."},
        {"variants_tip",
         "Draws several members of the kit from a seed (model.variants): each is its own small document with the knob "
         "values set, and they open as a review sheet to pick one."},
        {"variants_need_knobs", "Variants need knobs: add one above and bind a parameter to it."},
        {"variants_count", "Variants"},
        {"variants_count_tip", "How many variants (1 to {max})."},
        {"variants_seed", "Seed"},
        {"variants_seed_tip", "The same document and seed always draw the same variants."},
        {"variants_vary", "Knobs that vary:"},
        {"vary_switch", "A switch varies only when ticked."},
        {"vary_text", "A text knob with no choices cannot be drawn."},
        {"vary_range", "Drawn between its min and max, or among its choices."},
        {"variants_overwrite", "Replace the files of an earlier run"},
        {"variants_overwrite_tip",
         "Off: a second run stops with a message when <name>.v1.model.json... exist. On: they are written again (a "
         "variant you edited is lost)."},
        {"variants_drawing", "drawing the variants... {seconds} s"},
        {"variants_sheet", "making the sheet... {seconds} s"},
        {"variants_run", "Make variants"},
        {"variants_run_tip",
         "Runs model.variants on the document as it is on disk (every edit is already written), then opens the "
         "variants "
         "in the AI Assistant. Picking one there bakes it as an asset (its knob values go into the recipe) and, unless "
         "\"Keep the other files where they are\" is ticked, moves the other variant documents to the review drop "
         "folder."},
        {"variants_run_none", "Runs model.variants on the document as it is on disk (every edit is already written), "
                              "then opens the variants "
                              "in the AI Assistant.\nTick at least one knob."}};
}

Json paint_texts() {
    return Json{
        {"paint_section", "Paint"},
        {"paint_again", "Try again"},
        {"paint_again_tip", "Reads the model and its painted files again."},
        {"paint_preparing", "Preparing the model for painting (it is evaluated and unwrapped)..."},
        {"paint_first", "The first stroke gives the model its texture, which takes a few seconds."},
        {"paint_hint",
         "Left drag paints. Right or middle drag orbits, wheel zooms. Alt+click picks, Escape cancels the stroke."},
        {"paint_not_in_view", "The brush does not paint the channel in view."},
        {"paint_radius", "Radius"},
        {"paint_radius_tip", "The brush's radius on the surface, in metres."},
        {"paint_hardness", "Hardness"},
        {"paint_hardness_tip", "The part of the radius painted in full; the rest fades out."},
        {"paint_opacity", "Opacity"},
        {"paint_opacity_tip", "How much one stroke covers. Going over a spot again in the same stroke adds nothing."},
        {"paint_eraser", "Eraser"},
        {"paint_eraser_tip", "The ticked channels lose the paint of the layer instead of getting more."},
        {"paint_pick", "Pick value"},
        {"paint_pick_tip",
         "Click the model to take the colour or value the view shows there (Alt+click does the same)."},
        {"paint_channels", "Channels"},
        {"paint_channel_tip", "Paint this channel."},
        {"channel_base", "Base colour"},
        {"channel_roughness", "Roughness"},
        {"channel_metal", "Metal"},
        {"channel_height", "Height"},
        {"channel_emission", "Emission"},
        {"channel_view", "Channel in view"},
        {"paint_symmetry", "Symmetry"},
        {"axis_x", "X"},
        {"axis_y", "Y"},
        {"axis_z", "Z"},
        {"mirror_x_tip", "Every stroke is mirrored across the plane x = 0 of the model."},
        {"mirror_y_tip", "Every stroke is mirrored across the plane y = 0 of the model."},
        {"mirror_z_tip", "Every stroke is mirrored across the plane z = 0 of the model."},
        {"paint_overwrite_tip",
         "Bake over a .glb that nothing of ours made (no recipe in assets.json). Off: the stroke stops with a message "
         "instead."}};
}

Json stencil_texts() {
    return Json{
        {"stencil", "Use a stencil"},
        {"stencil_tip", "A picture projected on the model: strokes reveal it, or Stamp paints all of it."},
        {"stencil_image", "Picture"},
        {"stencil_image_tip", "A picture of the project (type its path, drop it from the Project panel or pick it)."},
        {"takes_picture", "This takes a picture (png, jpg, bmp or tga)"},
        {"stencil_size", "Size"},
        {"stencil_size_tip", "The side of the square the picture is projected to, in metres."},
        {"stencil_rotation", "Rotation"},
        {"stencil_rotation_tip", "Turns the picture around the direction it is projected in, in degrees."},
        {"stencil_tint", "Tint with the colour"},
        {"stencil_tint_tip", "Off: the picture's own colours. On: they are multiplied by the channel's colour."},
        {"stencil_place", "Place"},
        {"stencil_place_tip", "Click the model to put the stencil there, facing out of the surface."},
        {"stencil_stamp", "Stamp"},
        {"stencil_stamp_tip", "Paints the whole picture where it was placed."},
        {"stencil_unplaced", "Not placed yet."},
        {"paint_layers", "Layers"},
        {"paint_new_layer", "name of a new layer"},
        {"paint_add_layer", "Add layer"},
        {"paint_add_layer_tip", "Adds an empty layer above the others and picks it: the next stroke goes there."},
        {"paint_up", "Up"},
        {"paint_up_tip", "Moves the layer up, over the one above it."},
        {"paint_down", "Down"},
        {"paint_down_tip", "Moves the layer down, under the one below it."},
        {"paint_fill", "Fill"},
        {"paint_fill_tip", "Puts the ticked channels on the whole layer (the Eraser clears them)."},
        {"paint_remove", "Remove..."},
        {"paint_remove_tip", "Removes the layer and what is painted on it, after asking. Undo brings it back."},
        {"paint_remove_ask", "Remove the layer '{layer}' and what is painted on it?"},
        {"paint_remove_yes", "Yes, remove it"},
        {"paint_keep", "Keep it"},
        {"paint_layer_opacity", "Layer"},
        {"paint_blend", "Blend"}};
}

Json outline_texts() {
    return Json{
        {"outline", "Outline"},
        {"outline_view", "View"},
        {"outline_view_tip",
         "Where you look from. A new outline is turned to face this view (a drawing in progress keeps it)."},
        {"view_front", "Front"},
        {"view_side", "Side"},
        {"view_top", "Top"},
        {"outline_grid", "Grid"},
        {"outline_grid_tip", "Points land on this grid, in the outline's own plane."},
        {"grid_off", "Off"},
        {"grid_1", "1 cm"},
        {"grid_5", "5 cm"},
        {"grid_10", "10 cm"},
        {"grid_25", "25 cm"},
        {"grid_50", "50 cm"},
        {"grid_100", "1 m"},
        {"outline_frame", "Frame"},
        {"outline_frame_tip", "Centres the view on the outline, or on the model."},
        {"outline_close", "Close"},
        {"outline_close_tip",
         "Closes the drawing and writes it as one undo step (Enter, or a click on the first point)."},
        {"outline_cancel_tip", "Drops the points drawn so far (Escape). Nothing was written yet."},
        {"outline_new", "New outline"},
        {"outline_new_tip", "Lets go of this node, so the next clicks draw another outline."},
        {"outline_hole", "Add hole"},
        {"outline_hole_tip", "Draws a hole inside this outline; close it like the outline."},
        {"outline_remove_hole", "Remove hole"},
        {"outline_remove_hole_tip", "Removes the hole of the picked point, as one step that Undo brings back."},
        {"outline_how",
         "Click or drag draws; the first point or Enter closes. Drag a point to move it, click an edge to add one, "
         "Backspace removes. Right drag pans, wheel zooms, Escape cancels."},
        {"outline_edge_on", "This view sees the outline edge-on: pick another view."},
        {"outline_crosses", "Closing here would make the outline cross itself."},
        {"outline_hole_hint", "Drawing a hole: close it like the outline."},
        {"outline_knob_points", "These points are written with a knob: they are not edited here."}};
}

Json compare_texts() {
    return Json{
        {"compare", "Compare with reference..."},
        {"compare_tip", "Measures how the model's silhouette matches a reference picture seen from the same side "
                        "(model.compare_reference): several numbers, and a picture of where they differ."},
        {"compare_reference", "Reference"},
        {"compare_image_tip",
         "A picture inside the project: a transparent background, or a flat colour, with one shape. It is read and "
         "measured, never imported."},
        {"compare_from", "Seen from"},
        {"compare_from_tip",
         "The side the reference was drawn from. The model is drawn exactly from there (no perspective): no camera is "
         "estimated, so a reference seen from another angle will not match however good the model is."},
        {"cmp_front", "front"},
        {"cmp_back", "back"},
        {"cmp_left", "left"},
        {"cmp_right", "right"},
        {"cmp_three_quarter", "three_quarter"},
        {"cmp_top", "top"},
        {"comparing", "comparing... {seconds} s"},
        {"compare_run", "Compare"},
        {"compare_run_tip", "Runs model.compare_reference on the document as it is on disk (every edit is already "
                            "written). Nothing in the "
                            "project changes."},
        {"compare_run_none", "Runs model.compare_reference on the document as it is on disk (every edit is already "
                             "written). Nothing in the "
                             "project changes.\nPick a reference picture first."},
        {"compare_stale", "The model changed since this comparison: compare again."},
        {"compare_not_measured", "Not measured: {reason}"},
        {"cmp_overlap", "Overlap"},
        {"cmp_overlap_tip",
         "Intersection over union of the two silhouettes once both are scaled to the same height and centred: 100% is "
         "the same shape. It is the share of the union that both cover."},
        {"cmp_model_only", "Model only"},
        {"cmp_model_only_tip",
         "The share of the union that only the model covers (orange in the picture): the model is bigger or wider "
         "there."},
        {"cmp_reference_only", "Reference only"},
        {"cmp_reference_only_tip",
         "The share of the union that only the reference covers (blue in the picture): the model lacks that part."},
        {"cmp_of_height", "{share} of the height"},
        {"cmp_mean", "Outline distance, mean"},
        {"cmp_mean_tip",
         "How far apart the two outlines are on average (each outline pixel to the nearest pixel of the other outline, "
         "in both directions), as a fraction of the silhouette's height. 0% is the same outline."},
        {"cmp_worst", "Outline distance, worst"},
        {"cmp_worst_tip",
         "The largest distance between the outlines: one far-off spike (a missing arm, an extra roof) shows here when "
         "the mean looks fine."},
        {"cmp_region", "overlap {overlap}, outline off by {angle} deg"},
        {"cmp_region_tip",
         "A band of the silhouette's height (0% the top). Overlap is the intersection over union inside the band; the "
         "outline angle is how differently the two outlines run there: 0 degrees is the same direction, 90 is across."},
        {"cmp_both", "both"},
        {"compare_picture", "Difference picture"},
        {"compare_picture_tip",
         "Where the two silhouettes differ, both scaled to one height and centred: orange only the model covers, blue "
         "only the reference, light grey both."}};
}

Json pair_texts() {
    return Json{
        {"before_after", "Before and after"},
        {"compare_glb", "Compare with exported .glb"},
        {"compare_glb_tip", "Before and after: this document as it is on disk on the left, the .glb the last Save "
                            "baked on the right, from "
                            "one camera.\nNothing is written."},
        {"compare_glb_none", "Save bakes the .glb first (there is none next to this document yet)."},
        {"compare_lod", "Compare with LOD 1"},
        {"compare_lod_tip",
         "Before and after: this document on the left, its first level of detail (<name>.lod1.glb) on the right, from "
         "one camera.\nNothing is written."},
        {"compare_lod_none",
         "No <name>.lod1.glb next to the .glb yet: model.generate_lods (or gameReady.lodChain and a Save) writes it."},
        {"before", "Before"},
        {"after", "After"},
        {"takes_model", "This takes a model (.glb, .gltf or *.model.json)"},
        {"pair_go_tip", "Loads both models (a .glb, a .gltf or a *.model.json each) in the background and shows them "
                        "from one camera.\n"
                        "The numbers are the ones assets.compare_models returns. Nothing is written."},
        {"pair_empty",
         "Pick two models and press Compare, or open a model in the Model panel and use its \"Compare with exported "
         ".glb\" or \"Compare with LOD 1\"."},
        {"pair_loading", "loading {before} and {after}..."},
        {"pair_triangles", "Triangles {a} -> {b}"},
        {"pair_vertices", "Vertices {a} -> {b}"},
        {"pair_materials", "Materials {a} -> {b}"},
        {"pair_file", "File {a} -> {b}"},
        {"pair_smaller", "({percent}% smaller)"},
        {"pair_larger", "({percent}% larger)"},
        {"pair_recipe", "(a model document is a recipe: no size saving)"},
        {"pair_numbers_tip",
         "The numbers assets.compare_models returns. A file size is the named file alone: a .gltf's .bin and textures "
         "are not counted, and a *.model.json is the size of the document, not of the model it makes."},
        {"pair_before", "Before: {path}"},
        {"pair_after", "After: {path}"},
        {"pair_view_before", "Before"},
        {"pair_view_after", "After"},
        {"pair_view_tip",
         "Drag to orbit and wheel to zoom: both pictures move together. The camera frames both models, so a model that "
         "shrank shows smaller."}};
}

}  // namespace

Json model_panel_strings() {
    Json model = frame_texts();
    for (Json block : {tree_texts(), view_texts(), param_texts(), knob_texts(), variant_texts(), paint_texts(),
                       stencil_texts(), outline_texts(), compare_texts(), pair_texts()})
        model.update(block);
    return Json{{"editor", {{"model", std::move(model)}}}};
}

}  // namespace fa::editor
