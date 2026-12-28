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
        {"start_tip",
         "Starts an empty graph (the output node). The first Save writes the shader snippet from it: the "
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
    return Json{
        {"duplicate", "Duplicate"},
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
    return Json{
        {"canvas", "Nodes of the graph"},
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

}  // namespace

Json material_graph_strings() {
    Json graph = document_strings();
    graph.update(question_strings());
    graph.update(action_strings());
    graph.update(canvas_strings());
    return Json{{"editor", {{"graph", std::move(graph)}}}};
}

}  // namespace fa::editor
