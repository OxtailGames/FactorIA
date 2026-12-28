#include "material_graph_strings.h"

namespace fa::editor {

namespace {

// Split in blocks: MSVC limits one initializer list's size.
Json document_strings() {
    return Json{
        {"title", "Graph"},
        {"no_project", "No project is open."},
        {"nothing_open",
         "Open a material with a graph from the list above, make one with New graph material, or double click a "
         "*.material.json with a graph in the Project panel (docs/SHADERS.md, \"Node graphs\")."},
        {"material", "Material"},
        {"no_materials", "No materials in the project yet. Use New graph material."},
        {"new_kind", "Kind of the new material"},
        {"kind_mesh", "Mesh"},
        {"kind_mesh_tip", "A surface on a 3D model: color, emissive, roughness, alpha and vertex offset."},
        {"kind_sprite", "Sprite"},
        {"kind_sprite_tip", "A 2D sprite or tile: its color and alpha."},
        {"kind_post", "Post"},
        {"kind_post_tip", "A full-screen pass added to a camera's PostProcess."},
        {"new", "New graph material"},
        {"new_tip",
         "material.graph.generate: writes assets/materials/graph.material.json (sprite_graph.material.json for a "
         "sprite, post_graph.material.json for a post pass) with a graph of one output node, and opens it."},
        {"add_node", "Add node"},
        {"add_node_tip", "Search the node library. A right click on the canvas opens the same list at the mouse."},
        {"save", "Save"},
        {"save_tip",
         "material.graph.generate: writes the graph into the material and the shader snippet from it. Ctrl+S in "
         "the canvas."},
        {"nothing_to_save", "Nothing to save: the file and its snippet are up to date."},
        {"fit", "Fit"},
        {"fit_tip", "Shows the whole graph. F in the canvas."},
        {"pictures", "Node pictures"},
        {"pictures_tip", "A small picture of what each node gives, made one per frame for the nodes in sight."},
        {"needs_material", "Open a material first."},
        {"counts", "{nodes} nodes, {links} links"},
        {"unsaved", "unsaved"},
        {"help", "Right click for the node list. Drag from a port to link."},
        {"snippet_hand", "snippet edited by hand"},
        {"snippet_hand_tip",
         "The shader snippet on disk was edited by hand or was not written by a graph. Save asks before it "
         "overwrites it."},
        {"snippet_unreadable", "snippet unreadable"},
        {"snippet_in_sync", "snippet in sync"},
        {"snippet_in_sync_tip", "The shader snippet on disk is the one this graph generates."},
        {"snippet_draft", "not saved yet"},
        {"snippet_other", "snippet: {state}"}};
}

Json question_strings() {
    return Json{
        {"changed_banner", "The file changed outside the editor: Save would overwrite that change."},
        {"reload", "Reload"},
        {"reload_tip", "Reads the file again. The changes made here are dropped."},
        {"start", "Start a graph in this material"},
        {"start_tip", "Starts an empty graph (the output node). The first Save writes the shader snippet from it: the "
                      "material's own \"shader\" is replaced, after you confirm."},
        {"dismiss", "Dismiss"},
        {"changed_title", "The file changed on disk"},
        {"changed_text",
         "{path} was changed outside the editor (or deleted) since this graph was read. Saving now replaces that "
         "change with this graph; a deleted file is written again from this graph and the material's other keys "
         "as they were read. Reload needs the file to exist."},
        {"overwrite", "Overwrite"},
        {"cancel", "Cancel"},
        {"force_title", "Overwrite the shader snippet?"},
        {"force_text",
         "The shader snippet of this material was edited by hand, or was not written by a graph. Saving writes "
         "the snippet again from the graph and the hand edits are lost."},
        {"discard_title", "Discard the graph changes?"},
        {"discard_text", "{path} has changes that are not saved. Opening {next} drops them."},
        {"discard", "Discard and open"},
        {"keep", "Keep editing"}};
}

Json action_strings() {
    return Json{{"duplicate", "Duplicate"},
                {"duplicate_tip", "A copy of the selected nodes, with the links between them."},
                {"copy", "Copy"},
                {"copy_tip", "The selected nodes to the clipboard, with the links between them."},
                {"cut", "Cut"},
                {"cut_tip", "Copy the selected nodes and delete them."},
                {"paste", "Paste"},
                {"paste_tip", "The nodes of the clipboard, into this graph."},
                {"group", "Group"},
                {"group_tip", "A titled frame around the selected nodes."},
                {"comment", "Comment"},
                {"comment_tip", "A note on the selected node. It does not change the shader."},
                {"needs_nodes", "Select nodes first."},
                {"delete", "Delete"},
                {"align", "Align"},
                {"align_left", "Left edges"},
                {"align_center", "Centers"},
                {"align_right", "Right edges"},
                {"align_top", "Top edges"},
                {"align_middle", "Middles"},
                {"align_bottom", "Bottom edges"},
                {"align_spread_x", "Space evenly across"},
                {"align_spread_y", "Space evenly down"},
                {"rename_group", "Rename group"},
                {"delete_group", "Delete group"},
                {"cut_link", "Cut link"},
                {"group_title", "Name of the group"},
                {"comment_of", "Comment of the node"},
                {"menu", "Graph menu"}};
}

Json canvas_strings() {
    return Json{{"canvas", "Nodes of the graph"},
                {"nodes", "Node library"},
                {"search", "Search nodes (noise, mix, time...)"},
                {"other_kinds", "Nodes of other kinds of material"},
                {"types_differ", "{from} does not go into {to}."},
                {"output", "output"},
                {"input", "input"},
                {"param_read", "Parameter it reads"},
                {"texture_read", "Texture it reads"},
                {"no_params", "The material has no parameters yet. Add one in the side panel."},
                {"no_textures", "The material has no textures yet. Add one in the side panel."},
                {"picture_of", "Picture of {node}"},
                {"picture_waiting", "The picture is being made."},
                {"unlinked_reads", "Unlinked, it reads {value}."}};
}

Json side_strings() {
    return Json{
        {"side", "Material properties"},
        {"side_button", "Side panel"},
        {"side_button_tip", "Shows the preview, the parameters, the textures and the code beside the nodes."},
        {"preview", "Preview"},
        {"selection", "Selection"},
        {"params", "Parameters"},
        {"textures", "Textures"},
        {"problems", "Problems"},
        {"code", "Generated code"},
        {"preview_picture", "The material as it is now, drawn by the engine"},
        {"saved_picture", "The material as last saved"},
        {"saved", "Saved"},
        {"current", "Now"},
        {"no_picture", "No picture yet."},
        {"preview_unsupported", "This kind of material has no preview."},
        {"saved_broken", "The saved version does not build."},
        {"saved_compiling", "The saved version is compiling..."},
        {"preview_waiting", "Waiting for the edits to stop..."},
        {"preview_compiling", "Compiling the shader..."},
        {"preview_ready", "Up to date."},
        {"no_renderer", "The editor has no GPU renderer here, so the preview cannot draw."},
        {"preview_behind", "The preview is behind: the graph does not build."},
        {"preview_marked", "Nodes marked red: {n}."},
        {"sprite_note", "A sprite material is drawn on a flat square, with its texture or a grey checker."},
        {"post_note", "A screen effect is drawn as the only pass of a camera over a small 3D scene."},
        {"try_scene", "Try on the scene's camera"},
        {"try_tip", "Adds this effect to the camera of the open scene. Undo takes it off."},
        {"try_dirty", "Save the graph first: the camera runs the saved shader."},
        {"sphere", "Sphere"},
        {"cube", "Cube"},
        {"plane", "Plane"},
        {"model", "Model"},
        {"model_file", "Model file"},
        {"pick_model", "Pick a model. Until then a sphere is drawn."},
        {"no_models", "The project has no .gltf or .glb model."},
        {"animate", "Animate"},
        {"animate_tip", "Turns the shape and draws the preview again every few frames, so a material that moves with "
                        "time can be seen."},
        {"compare", "Compare"},
        {"compare_tip", "Draws the last saved version of the graph beside the current one, with the same shape and "
                        "values."},
        {"compare_never", "This graph was never saved: there is no saved version to compare with."},
        {"select_hint", "Select a node to edit its values."},
        {"nodes_selected", "Nodes selected: {n}."},
        {"reset", "Reset"},
        {"reset_tip", "Back to the default of the node."},
        {"link_a_node", "Link a node to it."},
        {"add_param", "New parameter"},
        {"reset_values", "Reset values"},
        {"reset_values_tip", "Every parameter back to the default of the file, in the preview."},
        {"nothing_to_reset", "The preview shows the defaults already."},
        {"preview_only", "{name} (preview only)"},
        {"reset_param_tip", "Back to the default the file has, in the preview."},
        {"set_default", "Set as default"},
        {"set_default_tip", "Writes this value as the default of the parameter in {path} now. Unsaved changes of the "
                            "graph stay unsaved. Undo takes it back."},
        {"rename", "Rename"},
        {"delete_texture_tip", "Removes the texture from the material. Undo brings it back."},
        {"delete_param_tip", "Removes the parameter from the material. Undo brings it back."},
        {"no_params_yet", "No parameters yet. A parameter is a value each object can set."},
        {"add_texture", "New texture"},
        {"no_textures_yet", "No textures yet. Nodes of type texture read one of them."},
        {"new_name", "New name"},
        {"ok", "OK"},
        {"new_texture", "New texture"},
        {"new_param", "New parameter"},
        {"entry_name", "Name"},
        {"texture_example", "maskMap"},
        {"param_example", "waveHeight"},
        {"entry_name_tip", "A shader identifier, not used by another parameter or texture of the material, without the "
                           "prefix gn_ or fa_."},
        {"sampler", "Sampling"},
        {"sampler_tip", "How the texture is filtered and wrapped: linear or nearest, clamped or repeating."},
        {"type", "Type"},
        {"type_tip", "What the parameter holds: a number, a vector of 2 to 4 numbers, or a color."},
        {"default_value", "Default"},
        {"range", "Range"},
        {"range_tip",
         "A smallest and a largest value: the slider covers them and the default is checked against them."},
        {"min", "Smallest"},
        {"max", "Largest"},
        {"entry_doc", "Description"},
        {"doc_example", "What it does, with its unit"},
        {"entry_doc_tip", "One line for whoever uses the material. An AI reads it too."},
        {"create", "Create"},
        {"no_problems", "No problems."},
        {"problem_count", "Errors: {errors}. Warnings: {warnings}."},
        {"more_problems", "More not listed: {n}."},
        {"no_code", "No code: the graph does not build."}};
}

}  // namespace

Json material_graph_strings() {
    Json graph = document_strings();
    graph.update(question_strings());
    graph.update(action_strings());
    graph.update(canvas_strings());
    graph.update(side_strings());
    return Json{{"editor", {{"graph", std::move(graph)}}}};
}

}  // namespace fa::editor
