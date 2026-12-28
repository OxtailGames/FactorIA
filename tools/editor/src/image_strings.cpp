#include "image_strings.h"

namespace fa::editor {

namespace {

// Split in blocks: MSVC limits one initializer list's size.
Json tool_strings() {
    return Json{{"move", "Move"},
                {"moveTip", "Drag the selected layer (or move the selection by dragging inside it)."},
                {"brush", "Brush"},
                {"brushTip", "Paint on the selected pixels layer. The right button paints with the second colour."},
                {"eraser", "Eraser"},
                {"eraserTip", "Make pixels of the selected layer transparent."},
                {"fill", "Fill"},
                {"fillTip", "Flood an area of similar colour."},
                {"picker", "Pick colour"},
                {"pickerTip", "Take the colour under the pointer."},
                {"rectangle", "Rect"},
                {"rectangleTip", "Select a rectangle. Shift adds, Alt subtracts."},
                {"ellipse", "Ellipse"},
                {"ellipseTip", "Select an ellipse. Shift adds, Alt subtracts."},
                {"lasso", "Lasso"},
                {"lassoTip", "Select a freehand shape."},
                {"polygon", "Polygon"},
                {"polygonTip", "Click points; double-click or Enter closes the shape, Escape cancels it."},
                {"wand", "Wand"},
                {"wandTip", "Select the area of similar colour around the click."},
                {"transform", "Transform"},
                {"transformTip", "Scale, rotate or flip the selection or the whole layer."}};
}

Json view_strings() {
    return Json{{"fit", "Fit"},
                {"fitTip", "Show the whole picture."},
                {"actual", "1:1"},
                {"actualTip", "One picture pixel is one screen pixel."},
                {"zoom", "Zoom"},
                {"grid", "Grid"},
                {"gridTip", "Pixel grid when zoomed in, with a stronger line every {n} pixels."},
                {"tiled", "Tiled"},
                {"tiledTip", "Show the picture repeated, and paint across its edges."},
                {"checker", "Checker"},
                {"checkerTip", "A checker behind the transparent parts."}};
}

Json selection_strings() {
    return Json{{"replace", "Replace"},
                {"add", "Add"},
                {"subtract", "Subtract"},
                {"intersect", "Intersect"},
                {"mode", "Selection"},
                {"modeTip", "What the next selection does to the one there is. Shift adds, Alt subtracts."},
                {"all", "All"},
                {"allTip", "Select the whole picture."},
                {"none", "None"},
                {"noneTip", "Drop the selection."},
                {"invert", "Invert"},
                {"pixels", "Pixels"},
                {"grow", "Grow"},
                {"shrink", "Shrink"},
                {"feather", "Feather"},
                {"tint", "Tint"},
                {"tintTip", "Also tint what is selected."}};
}

Json palette_strings() {
    return Json{{"title", "Palette"},
                {"swatch", "Colour {n} ({colour})"},
                {"swatchTip", "{n}: {colour}. Click to paint with it, right-click for the second colour."},
                {"add", "Add"},
                {"addTip", "Add a colour to the palette."},
                {"edit", "Edit"},
                {"editTip", "Change the chosen colour of the palette."},
                {"left", "Left"},
                {"leftTip", "Move the chosen colour one place to the left."},
                {"first", "It is the first colour."},
                {"right", "Right"},
                {"rightTip", "Move the chosen colour one place to the right."},
                {"last", "It is the last colour."},
                {"remove", "Remove"},
                {"removeTip", "Remove the chosen colour from the palette."},
                {"only", "A palette keeps at least one colour."},
                {"newTitle", "New colour"},
                {"editTitle", "Colour {n}"},
                {"newName", "name (optional)"},
                {"apply", "Apply"}};
}

Json frame_tool_strings() {
    return Json{{"title", "Frames"},
                {"play", "Play"},
                {"stop", "Stop"},
                {"playTip", "Play the animation."},
                {"one", "The document has one frame."},
                {"strip", "Frames"},
                {"frameTip", "Frame {n}, {ms} ms"},
                {"add", "Add"},
                {"addTip", "Add an empty frame after this one."},
                {"duplicate", "Duplicate"},
                {"duplicateTip", "Copy this frame after itself."},
                {"delete", "Delete"},
                {"deleteTip", "Delete this frame (Ctrl+Z brings it back)."},
                {"earlier", "Earlier"},
                {"earlierTip", "Move this frame one place earlier."},
                {"isFirst", "It is the first frame."},
                {"later", "Later"},
                {"laterTip", "Move this frame one place later."},
                {"isLast", "It is the last frame."},
                {"duration", "Duration"},
                {"durationTip", "How long this frame shows."},
                {"onion", "Onion skin"},
                {"onionTip", "Show the frames around this one, faded."},
                {"before", "Before"},
                {"after", "After"},
                {"wrap", "Wrap"},
                {"wrapTip", "The first and last frames are neighbours, as in a loop."}};
}

Json layer_strings() {
    return Json{{"title", "Layers"},
                {"add", "Add"},
                {"addTip", "Add a layer above the selected one."},
                {"duplicate", "Duplicate"},
                {"duplicateTip", "Duplicate the selected layer."},
                {"selectFirst", "Select a layer first."},
                {"remove", "Remove"},
                {"removeTip", "Remove the selected layer (Ctrl+Z brings it back)."},
                {"more", "procedural and svg layers: image.layer.add in the Console"},
                {"none", "The document has no layers."},
                {"hide", "Hide layer"},
                {"show", "Show layer"},
                {"eyeTip", "Show or hide the layer (a change of the document: it is undone with Ctrl+Z)."},
                {"lock", "Lock layer"},
                {"unlock", "Unlock layer"},
                {"lockTip",
                 "Lock the layer: the tools do not paint on it or move it. (Kept for this session only; the document "
                 "has no field for it.)"},
                {"intoItself", "A group cannot go into itself."}};
}

Json art_strings() {
    return Json{
        {"title", "Art tools"},
        {"tip",
         "Turn a rough picture (scaled-up pixel art, a cut-out with a halo, a flat background) into clean art, and "
         "check the result."},
        {"noLayer", "Select a layer first."},
        {"animated", "This document has frames."},
        {"onLayer", "On the selected layer:"},
        {"detect", "Detect pixel grid"},
        {"detectTip",
         "Looks for the grid of a picture that was scaled up (pixel art at 4x, a generator's \"pixel art\") and shows "
         "the cell size, the offset and the confidence (image.detect_pixel_grid). Nothing changes."},
        {"pixelart", "To pixel art (auto)"},
        {"pixelartTip",
         "Finds the grid, snaps the layer to it and makes the palette-exact art in the indexed layer \"pixel art\" "
         "(image.to_pixel_art with pixelSize auto). The layer stays as it was. Ctrl+Z undoes it."},
        {"options", "Pixel grid search"},
        {"optionsTip", "The cell sizes and the confidence the grid search uses."},
        {"smallest", "Smallest cell"},
        {"largest", "Largest cell"},
        {"confidence", "Confidence"},
        {"confidenceTip",
         "A grid that lines up less well than this is reported as not found. Raise the largest cell for a big picture "
         "with few art pixels."},
        {"clean", "Clean edges"},
        {"cleanTip",
         "Takes the halo (the white or dark fringe of a cut-out) out of the layer's edge (image.clean_edges) into a "
         "new layer above it and hides the original. For a change you can still edit, add the cleanEdges effect to the "
         "layer instead (Effects > + Add)."},
        {"cleanAnimated",
         "This document has frames: this action works on one picture. Add the cleanEdges effect to the layer instead "
         "(Effects > + Add): it follows every frame."},
        {"background", "Remove background"},
        {"backgroundTip",
         "Makes the flat background of the layer transparent (image.remove_background) into a new layer above it and "
         "hides the original. For a change you can still edit (tolerance, softness), add the removeBackground effect "
         "to the layer instead (Effects > + Add)."},
        {"backgroundAnimated",
         "This document has frames: this action works on one picture. Add the removeBackground effect to the layer "
         "instead (Effects > + Add): it follows every frame."},
        {"check", "Check art"},
        {"checkTip",
         "Shows the art check of this picture (assets.check_art on its baked PNG): every rule with its verdict, and a "
         "button for the ones that have a fix."},
        {"grid",
         "Grid: cells of {w} x {h} px, offset {x}, {y}, {columns} x {rows} art pixels, confidence {confidence} "
         "({method})."},
        {"snap", "Snap to grid"},
        {"snapTip", "Snaps the layer to this grid and makes the pixel art from it (the same as To pixel art (auto))."},
        {"noPalette",
         "The document has no palette to snap to: give it one first (the palette of the document, or the project's "
         "style palette)."},
        {"noGrid", "No pixel grid found."}};
}

Json inspector_strings() {
    return Json{{"none", "Select a layer to edit it."},
                {"title", "Layer"},
                {"visible", "Visible"},
                {"clip", "Clip to below"},
                {"clipTip", "Draw this layer only where the layer below it is opaque."},
                {"blend", "Blend"},
                {"x", "X"},
                {"y", "Y"},
                {"text", "Text"},
                {"angle", "Angle"},
                {"stops", "{n} stops (edit them with image.layer.set)"},
                {"cels", "{source}  (has cels)"},
                {"inlineSvg", "inline svg"},
                {"editVector", "Edit in Vector panel"},
                {"editVectorTip",
                 "Open this layer's SVG in the Vector panel: pen, nodes, shapes, booleans and layers. Every edit is "
                 "written to the layer; Save in either panel bakes the PNG."},
                {"masks", "{n} mask(s) (edit them with image.layer.set)"}};
}

Json operation_strings() {
    return Json{{"effects", "Effects"},
                {"adjustments", "Adjustments"},
                {"addTip", "Add one to the selected layer."},
                {"close", "Hide the fields"},
                {"open", "Show the fields"},
                {"up", "Move up"},
                {"upTip", "Apply it earlier."},
                {"first", "It is the first one."},
                {"down", "Move down"},
                {"downTip", "Apply it later."},
                {"last", "It is the last one."},
                {"remove", "Remove"},
                {"removeTip", "Remove it (Ctrl+Z brings it back)."},
                {"default", "(default)"},
                {"curveTip", "JSON list. Example: [[0,0],[0.5,0.6],[1,1]]"},
                {"stopsTip",
                 "JSON list. Example: [{{\"at\":0,\"color\":\"#000000\"}},{{\"at\":1,\"color\":\"#ffffff\"}}]"},
                {"none", "None"}};
}

Json check_strings() {
    return Json{{"title", "Art check"},
                {"close", "Close"},
                {"closeTip", "Close the art check."},
                {"again", "Check again"},
                {"againTip", "Runs assets.check_art on this picture again (after you changed it)."},
                {"allFine", "All fine."},
                {"warnings", "Some warnings."},
                {"problems", "Some rules failed."},
                {"counts", "{fail} failed, {warn} warnings, {ok} fine"},
                {"nothing", "No rule applies to this picture."},
                {"ok", "ok: {rule}"},
                {"warning", "warning: {rule}"},
                {"error", "error: {rule}"},
                {"runs", "Runs {command} {args}"}};
}

Json provider_strings() {
    return Json{
        {"inpaint", "Inpaint selection..."},
        {"inpaintTip",
         "Repaint the selection with the image provider (image.inpaint). The result is a new provider layer masked by "
         "the selection."},
        {"generate", "Generate layer..."},
        {"generateTip",
         "Add a picture made by the image provider as a new layer (image.generate_layer), masked by the selection if "
         "there is one."},
        {"selectFirst",
         "Select the part to repaint first (the Rect, Ellipse, Polygon or Wand tool): the picture is made for the "
         "selection and masked by it."},
        {"busy", "A picture is being made; wait for it or cancel it."},
        {"inpainting", "Inpainting... ({seconds} s)"},
        {"inpaintingFor", "Inpainting for '{layer}'... ({seconds} s)"},
        {"generating", "Generating... ({seconds} s)"},
        {"generatingFor", "Generating for '{layer}'... ({seconds} s)"},
        {"cancel", "Cancel"},
        {"dismiss", "Dismiss"},
        {"inpaintTitle", "Inpaint the selection (image.inpaint)"},
        {"generateTitle", "Generate a layer (image.generate_layer)"},
        {"inpaintText",
         "The picture and the selection go to the provider; what comes back is a new provider layer masked by the "
         "selection."},
        {"generateText",
         "The provider makes a picture; it becomes a new provider layer (masked by the selection, if there is one)."},
        {"go", "Make it"},
        {"goTip", "Make the picture. When the estimate above is not free, this click is your approval of that cost."},
        {"needPrompt", "Write what to make first."},
        {"close", "Close"},
        {"pricing", "Working out the price..."},
        {"noEstimate", "No estimate: {why}"},
        {"prompt", "Prompt"},
        {"promptHint", "What to make"}};
}

Json panel_strings() {
    return Json{
        {"name", "Image"},
        {"empty", "No image document is open. Pick one above, or make a new one."},
        {"invalid", "This document does not load: {why}"},
        {"invalidFix", "Fix the file (image.info says what is wrong), then Reload."},
        {"invalidShort", "The document does not load."},
        {"playingNotice", "The game is playing: the image cannot be edited until you stop it."},
        {"playing", "Stop the game to edit the image."},
        {"canvas", "Picture"},
        {"side", "Layers and properties"},
        {"anchor",
         {{"topLeft", "Top left"},
          {"top", "Top"},
          {"topRight", "Top right"},
          {"left", "Left"},
          {"center", "Center"},
          {"right", "Right"},
          {"bottomLeft", "Bottom left"},
          {"bottom", "Bottom"},
          {"bottomRight", "Bottom right"}}},
        {"open", {{"none", "Open..."}, {"name", "Document"}, {"tip", "Open an image document of the project."}}},
        {"new",
         {{"button", "New..."},
          {"tip", "Make a new image document."},
          {"title", "New image"},
          {"path", "Path"},
          {"size", "Size"},
          {"what", "Creates {name} ({size} x {size} px)."},
          {"create", "Create"},
          {"needName", "Give it a name."}}},
        {"save", "Save"},
        {"saveTip", "Save the document and bake its PNG (Ctrl+S)."},
        {"reload", "Reload"},
        {"reloadTip", "Read the document from disk again; unsaved changes are lost."},
        {"baked", "Baked"},
        {"notBaked", "Not baked"},
        {"resize",
         {{"tip", "Change the size of the picture."},
          {"title", "Canvas size"},
          {"width", "Width"},
          {"height", "Height"},
          {"anchor", "Anchor"},
          {"anchorTip", "The side that stays where it is."},
          {"apply", "Resize"},
          {"same", "That is the size it has."}}},
        {"paletteColour", "Palette colour {n}"},
        {"colour", "Colour"},
        {"swap", "Swap"},
        {"swapTip", "Swap the two colours (X)."},
        {"tolerance", "Tolerance"},
        {"size", "Size"},
        {"hardness", "Hardness"},
        {"indexedHard", "An indexed layer paints hard edges."},
        {"opacity", "Opacity"},
        {"smaller", "Smaller"},
        {"smallerTip", "A smaller brush ([)."},
        {"larger", "Larger"},
        {"largerTip", "A larger brush (])."},
        {"contiguous", "Contiguous"},
        {"contiguousTip", "Only what touches the click."},
        {"transform",
         {{"start", "Start"},
          {"ofSelection", "Transform the selection"},
          {"ofLayer", "Transform the layer"},
          {"scaleX", "Scale X"},
          {"scaleY", "Scale Y"},
          {"rotate", "Rotate"},
          {"flipH", "Flip horizontally"},
          {"flipV", "Flip vertically"},
          {"nearest", "Nearest"},
          {"nearestTip", "Keep hard pixels (for pixel art)."},
          {"apply", "Apply"},
          {"cancel", "Cancel"}}},
        {"moveSelection", "Drag inside the selection to move it."},
        {"moveLayer", "Drag to move the selected layer."},
        {"pickHint", "Click to take a colour."},
        {"light",
         {{"on", "Lit"},
          {"onTip", "Light the picture with a normal map layer, as the game would."},
          {"hidden", "{name} (hidden)"},
          {"layer", "Normal map"},
          {"layerTip", "The layer that is the normal map."},
          {"orbit", "Orbit"},
          {"orbitTip", "The light goes around the picture."},
          {"height", "Height"},
          {"strength", "Strength"},
          {"flip", "Flip Y"},
          {"flipTip", "For normal maps whose green channel points down."}}},
        {"status", {{"pointer", "{x}, {y}"}, {"selection", "Selection {w} x {h} at {x}, {y}"}}},
        {"terrain",
         {{"title", "Terrain preview"},
          {"none", "The sheet is not drawn yet: see the document's tileset layer."},
          {"note",
           "Each '#' cell of this shape is a terrain cell; the tile is chosen by its neighbours like Tilemap's terrain "
           "paint does."}}}};
}

}  // namespace

Json image_strings() {
    Json image = panel_strings();
    image["tool"] = tool_strings();
    image["view"] = view_strings();
    image["selection"] = selection_strings();
    image["palette"] = palette_strings();
    image["frames"] = frame_tool_strings();
    image["layers"] = layer_strings();
    image["art"] = art_strings();
    image["insp"] = inspector_strings();
    image["ops"] = operation_strings();
    image["check"] = check_strings();
    image["provider"] = provider_strings();
    return Json{{"editor", {{"image", std::move(image)}}}};
}

}  // namespace fa::editor
