// What the files of the Graph panel share (material_graph_*.cpp). Nothing else includes it.
#pragma once

#include <array>
#include <cstddef>
#include <functional>
#include <map>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "material_graph_panel.h"

namespace fa::editor {

struct MaterialGraphPanel::Input {
    std::string port, type, doc;
    Json fallback;  // the port's default: a number, an array, a built-in value ("$uv") or null
    Json set;       // as written in the node, null: not set
};

struct MaterialGraphPanel::Canvas : toolui::VectorGraphModel {
    struct Node {
        std::string id, type, category, doc, comment;
        std::string refKind, ref;           // "param" or "texture" and the name it reads
        std::vector<Input> values;          // the inputs no link feeds that take a typed value
        std::vector<std::string> problems;  // what the checker and the compiler say about it
        bool picture = false;               // it has a preview in its body
    };
    std::vector<Node> info;  // in the order of `nodes`
    std::map<std::string, std::size_t, std::less<>> byId;
    std::map<std::string, std::string, std::less<>> inputType, outputType;      // of "node.port"
    std::map<std::string, std::vector<std::string>, std::less<>> linkProblems;  // of "from>to"
    std::vector<std::string> params, textures;  // the names the material declares, sorted
    bool pictures = false;

    const Node* find(std::string_view id) const {
        const auto it = byId.find(id);
        return it == byId.end() ? nullptr : &info[it->second];
    }
    void build(const fa::editor::GraphModel& model, const GraphPreview* preview, bool withPictures);
    void make_room_for_pictures();
    // The values of one node alone, while one of them is being dragged.
    void read_values(const fa::editor::GraphModel& model, const std::string& id);
    std::optional<toolui::Text> refuses(const toolui::GraphPort& from, const toolui::GraphPort& to) const override;
};

// How many numbers a port's value has: the array's size, else what the type says.
int graph_value_components(const std::string& type, const Json& value);
// True for an input whose value is a colour (by its name, with 3 or 4 numbers).
bool graph_value_is_color(const std::string& port, int components);
// The number at `i` of a value (a number stands for all of them); 0 when it has none.
double graph_value_at(const Json& value, int i);

}  // namespace fa::editor
