#include "vector_strings.h"

namespace fa::editor {

namespace {

// Split in blocks: MSVC limits one initializer list's size.
Json bar_strings() {
    return Json{{"open", "Drawing"},
                {"openNone", "Open a drawing..."},
                {"openNoFiles", "No *.svg in the project yet. Use New."},
                {"openTip", "The drawings (*.svg) of the project. A double click in the Files panel opens one too."},
                {"new", "New..."},
                {"newTip", "A new, empty drawing in assets/."},
                {"newTitle", "New drawing (an empty SVG)"},
                {"newName", "Name"},
                {"newSize", "Size"},
                {"newPath", "assets/{name}.svg, viewBox 0 0 {size} {size}"},
                {"create", "Create"},
                {"replace", "Replace"},
                {"taken", "assets/{name}.svg exists: Replace writes an empty drawing over it."},
                {"save", "Save"},
                {"saveBake", "Save + bake"},
                {"saveTip", "Write the drawing to its file (Ctrl/Cmd+S)."},
                {"reload", "Reload"},
                {"reloadTip", "Read the file again; the undo steps stay."},
                {"toImage", "Image panel"},
                {"toImageTip", "Show the image document this layer belongs to."},
                {"fit", "Fit"},
                {"fitTip", "Show the whole drawing (Home or F on the canvas)."},
                {"actual", "1:1"},
                {"actualTip", "One drawing unit is one pixel."},
                {"zoom", "Zoom"},
                {"zoomTip",
                 "Zoom in percent. The wheel zooms around the pointer; the middle button, Space + drag or Shift + "
                 "wheel pans."},
                {"checker", "Checker"},
                {"checkerTip", "A checker behind the transparent parts."}};
}

Json snap_strings() {
    return Json{
        {"grid", "Grid"},
        {"gridTip", "Snap to a grid of the size set in Snap...; the grid lines show while this is on."},
        {"points", "Points"},
        {"pointsTip",
         "Snap to the nodes, box corners and centres of the other shapes and to the canvas corners and centre. A point "
         "wins over the grid and the guides."},
        {"guides", "Guides"},
        {"guidesTip", "Snap to the guides added in Snap..., and show them."},
        {"snap", "Snap..."},
        {"snapTip", "The grid size and the guides."},
        {"snapTitle", "Snapping"},
        {"gridSize", "Grid size"},
        {"gridSizeTip", "In drawing units."},
        {"guideAt", "Guide at"},
        {"vertical", "Vertical"},
        {"horizontal", "Horizontal"},
        {"guideX", "x = {value}"},
        {"guideY", "y = {value}"},
        {"removeGuide", "Remove"},
        {"removeGuideTip", "Remove this guide."}};
}

Json tool_strings() {
    return Json{
        {"name", "Tools"},
        {"select", "Select"},
        {"selectTip",
         "Click a shape or drag a box to select several (Shift adds), drag to move, drag a handle of the box to scale, "
         "drag outside a corner to rotate. Double click a group to go into it."},
        {"node", "Node"},
        {"nodeTip",
         "Edit the nodes of the selected shape: drag anchors and handles, double click a segment to add a node, double "
         "click a node to switch corner and smooth. Alt while dragging a handle breaks the link between the two."},
        {"pen", "Pen"},
        {"penTip",
         "Click for a corner, drag for a curve, click the first node to close. Enter or a double click ends an open "
         "path, Esc drops it. A click on the end of the selected open path continues it."},
        {"rectangle", "Rectangle"},
        {"rectangleTip", "Drag a box. Shift makes a square, Alt draws from the centre."},
        {"ellipse", "Ellipse"},
        {"ellipseTip", "Drag a box. Shift makes a circle, Alt draws from the centre."},
        {"line", "Line"},
        {"lineTip", "Drag from one end to the other. Shift snaps the angle to 45 degrees."},
        {"shape", "Shape"},
        {"shapeTip", "Drag out a parametric shape (vector.shape): its parameters stay editable in the inspector."},
        {"kind", "Shape"},
        {"newShapes", "New shapes"},
        {"fill", "Fill"},
        {"stroke", "Stroke"},
        {"useStroke", "Line"},
        {"useStrokeTip", "Give new closed shapes an outline. Open paths and lines always have a stroke."},
        {"width", "Width"}};
}

Json action_strings() {
    return Json{
        {"shapes", "Shapes"},
        {"path", "Path"},
        {"arrange", "Arrange"},
        {"style", "Style"},
        {"union", "Union"},
        {"unionTip",
         "vector.boolean union: merge the selected shapes into one path (it keeps the first one's id and style)."},
        {"subtract", "Subtract"},
        {"subtractTip", "vector.boolean subtract: remove the later shapes from the first."},
        {"intersect", "Intersect"},
        {"intersectTip", "vector.boolean intersect: keep what all the shapes cover."},
        {"exclude", "Exclude"},
        {"excludeTip", "vector.boolean exclude: keep what an odd number of shapes cover."},
        {"group", "Group"},
        {"groupTip", "vector.group (Ctrl/Cmd+G)."},
        {"ungroup", "Ungroup"},
        {"ungroupTip", "vector.ungroup (Ctrl/Cmd+Shift+G): the children stay where they are."},
        {"front", "Front"},
        {"frontTip", "vector.reorder front: draw the selection on top."},
        {"back", "Back"},
        {"backTip", "vector.reorder back: draw the selection behind the rest."},
        {"offset", "Offset..."},
        {"offsetTip", "vector.offset: grow or shrink the outline."},
        {"distance", "Distance"},
        {"distanceTip", "Positive grows, negative insets."},
        {"join", "Join"},
        {"round", "round"},
        {"miter", "miter"},
        {"bevel", "bevel"},
        {"square", "square"},
        {"copy", "Keep the original (copy)"},
        {"copyTip", "The outline becomes a new shape and the one selected stays."},
        {"apply", "Apply"},
        {"simplify", "Simplify..."},
        {"simplifyTip", "vector.simplify: fewer nodes within a tolerance."},
        {"tolerance", "Tolerance"},
        {"toleranceTip", "The largest distance the result may be from the outline."},
        {"smooth", "Smooth..."},
        {"smoothTip", "vector.smooth: give the nodes that are not sharp corners smooth handles."},
        {"smoothness", "Smoothness"},
        {"mirror", "Mirror..."},
        {"mirrorTip",
         "vector.mirror: reflect across the middle of the drawing; welded into one path or kept as a copy."},
        {"axis", "Axis"},
        {"axisVertical", "vertical"},
        {"axisHorizontal", "horizontal"},
        {"weld", "Weld into one path"},
        {"weldTip",
         "The line is the middle of the drawing. With an exact line, use vector.mirror `at` in the Console."},
        {"outline", "Outline"},
        {"outlineTip", "vector.stroke_to_path: turn the stroke into a filled outline."}};
}

Json arrange_strings() {
    return Json{{"align", "Align..."},
                {"alignTip", "vector.align: to each other (two or more selected) or to the canvas (one)."},
                {"left", "Left"},
                {"center", "Centre"},
                {"right", "Right"},
                {"top", "Top"},
                {"middle", "Middle"},
                {"bottom", "Bottom"},
                {"distribute", "Distribute..."},
                {"distributeTip", "vector.distribute: equal gaps between three or more shapes."},
                {"horizontally", "Horizontally"},
                {"vertically", "Vertically"},
                {"houseStyle", "House style"},
                {"houseStyleTip", "vector.style: the outline and palette of the project's style (assets.json)."},
                {"toPalette", "To palette"},
                {"toPaletteTip",
                 "vector.style palette: snap fills and strokes to the nearest colour of the project's palette."},
                {"shade", "Shade..."},
                {"shadeTip", "vector.shade: shadow and highlight bands from a light direction."},
                {"light", "Light"},
                {"lightProject", "(project default)"},
                {"depth", "Depth"},
                {"depthTip", "0 = 10% of the shape's smaller side."},
                {"needShapes", "Select {n} or more shapes."},
                {"needSelection", "Select something first."},
                {"nodes", "Nodes"},
                {"addNode", "Add node"},
                {"addNodeTip", "Insert a node in the middle of the segment after each selected node."},
                {"deleteNode", "Delete"},
                {"deleteNodeTip", "Delete the selected nodes (Delete key)."},
                {"corner", "Corner"},
                {"cornerTip", "The handles move on their own."},
                {"smoothNode", "Smooth"},
                {"smoothNodeTip", "The handles stay in one line."},
                {"symmetric", "Symmetric"},
                {"symmetricTip", "The handles stay in one line and equally long."},
                {"break", "Break"},
                {"breakTip", "Cut the path at the first selected node."},
                {"joinNodes", "Join"},
                {"joinNodesTip", "Join two selected ends of open paths (the two ends of one path close it)."},
                {"close", "Close"},
                {"closeTip", "Close the subpath of the first selected node."},
                {"reverse", "Reverse"},
                {"reverseTip", "Run the path the other way."},
                {"needNodes", "Select nodes of one shape."},
                {"needTwoNodes", "Select two nodes of one shape."}};
}

Json side_strings() {
    return Json{{"inspector", "Inspector"},
                {"nothing", "Nothing selected"},
                {"canvasSize", "Canvas {w} x {h}"},
                {"declaredSize", "declared size {w} x {h}"},
                {"unnamed", "{n} elements have no id."},
                {"assignIds", "Give them ids"},
                {"assignIdsTip",
                 "vector.assign_ids: name every shape and group (path, path-2, g...) so scripts and commands can pick "
                 "them by id."},
                {"elements", "{n} elements"},
                {"group", "{name}  (group)"},
                {"shape", "{name}  ({tag})"},
                {"facts", "{nodes} nodes{curves}, {closed}"},
                {"withCurves", ", curves"},
                {"closed", "closed"},
                {"openPath", "open"},
                {"x", "X"},
                {"y", "Y"},
                {"w", "W"},
                {"h", "H"},
                {"flipH", "Flip H"},
                {"flipHTip", "Mirror the selection left to right about its middle."},
                {"flipV", "Flip V"},
                {"flipVTip", "Mirror the selection top to bottom about its middle."},
                {"rotate90", "Rotate 90"},
                {"rotate90Tip", "A quarter turn clockwise about the middle of the selection."},
                {"fill", "Fill"},
                {"stroke", "Stroke"},
                {"none", "none"},
                {"noneTip", "No paint."},
                {"default", "(default)"},
                {"gradient", "A gradient or pattern of the file. Choosing a colour replaces it."},
                {"strokeWidth", "Stroke width"},
                {"strokeWidthTip", "In the element's own units."},
                {"opacity", "Opacity"},
                {"opacityTip", "The element's own opacity (a group's applies to everything in it)."},
                {"fillRule", "Fill rule"},
                {"fillRuleTip", "evenodd leaves holes where subpaths overlap; nonzero fills them."},
                {"nonzero", "nonzero"},
                {"evenodd", "evenodd"},
                {"layers", "Layers"},
                {"noLayers", "The drawing is empty. Pick a tool and draw on the canvas."},
                {"visible", "Visible"},
                {"visibleTip", "Show or hide this element."},
                {"locked", "Lock"},
                {"lockedTip", "A locked element cannot be picked on the canvas."},
                {"newId", "Id"},
                {"thumb", "Fill of {name}"}};
}

Json shape_strings() {
    return Json{{"title", "Shape: {kind}"},
                {"noParams", "This kind has no editable parameters."},
                {"radius", "Radius"},
                {"radiusTipStar", "Distance from the centre to the tips."},
                {"radiusTipGear", "Distance from the centre to the tooth tips."},
                {"radiusTipPolygon", "Distance from the centre to the corners."},
                {"points", "Points"},
                {"pointsTip", "How many tips."},
                {"innerRatio", "Inner ratio"},
                {"innerRatioTip", "The valleys' radius over the tips' radius."},
                {"roundness", "Roundness"},
                {"roundnessTip", "0 sharp corners, 1 fully rounded."},
                {"rotation", "Rotation"},
                {"rotationTip", "Degrees."},
                {"rotationTipStar", "Degrees; -90 points a tip up."},
                {"teeth", "Teeth"},
                {"teethTip", "How many teeth."},
                {"depth", "Depth"},
                {"depthTip", "How tall a tooth is, in drawing units (default 0.2 of the radius)."},
                {"toothWidth", "Tooth width"},
                {"toothWidthTip", "The width of a tooth at its tip, in drawing units (default 0.5 of the pitch)."},
                {"hole", "Hole"},
                {"holeTip", "Radius of the centre hole; 0 for none (default 0.3 of the radius)."},
                {"sides", "Sides"},
                {"sidesTip", "How many sides."},
                {"cornerRadius", "Corner radius"},
                {"cornerRadiusTip", "A true circular fillet at the corners."},
                {"cornerRadiusTipBox", "Rounding of the box."},
                {"shaftWidth", "Shaft width"},
                {"shaftWidthTip", "Width of the shaft."},
                {"headLength", "Head length"},
                {"headLengthTip", "Length of the head."},
                {"headWidth", "Head width"},
                {"headWidthTip", "Width of the head."},
                {"curve", "Curve"},
                {"curveTip", "Bend as a fraction of the length; positive to the right of from -> to."},
                {"width", "Width"},
                {"widthTip", "Width of the box."},
                {"height", "Height"},
                {"heightTip", "Height of the box."},
                {"tailWidth", "Tail width"},
                {"tailWidthTip", "Width of the tail where it leaves the box."},
                {"tailRoundness", "Tail roundness"},
                {"tailRoundnessTip", "0 a sharp tail, 1 a round tip."}};
}

Json status_strings() {
    return Json{{"pointer", "x {x}  y {y}"},
                {"selected", "{n} selected, {w} x {h}"},
                {"zoom", "{n}%"},
                {"times", "read {read} ms, draw {draw} ms"}};
}

}  // namespace

Json vector_strings() {
    Json vector = Json{
        {"title", "Vector"},
        {"canvas", "Drawing"},
        {"empty", "Open a drawing (*.svg) from the list above, or double click one in the Files panel."},
        {"emptyLayer", "An svg layer of an image document opens here from the Image panel (Edit in Vector panel)."},
        {"invalid", "This drawing does not load:"},
        {"invalidFix", "Fix it with the Console (fs.edit, vector.set_path) or an editor, then Reload."},
        {"playing", "The game is running: stop it to edit the drawing."},
        {"playingShort", "Stop the game to edit the drawing."},
        {"invalidShort", "The drawing does not load."}};
    vector["bar"] = bar_strings();
    vector["snap"] = snap_strings();
    vector["tool"] = tool_strings();
    vector["act"] = action_strings();
    vector["arrange"] = arrange_strings();
    vector["side"] = side_strings();
    vector["shape"] = shape_strings();
    vector["status"] = status_strings();
    Json editor = Json::object();
    editor["vector"] = std::move(vector);
    Json out = Json::object();
    out["editor"] = std::move(editor);
    return out;
}

}  // namespace fa::editor
