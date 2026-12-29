// The canvas of the Graph panel: what it reads of the graph, the widgets inside the nodes, what the pointer and the
// keys do to the graph, and the popups over it (the node list, the menus, a comment).
#include <algorithm>
#include <cmath>
#include <numeric>

#include "fa/platform/clipboard.h"

#include "editor_strings.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/menus.h"
#include "graph_preview.h"
#include "material_graph_internal.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::Ui;
using toolui::operator""_k;

namespace {

constexpr float kRow = 24.0f, kCommentRow = 20.0f, kPicture = 40.0f, kRowGap = 4.0f;
constexpr double kNodeWidth = 180.0;
constexpr double kNumberWidth = 64.0, kColorWidth = 84.0, kComponentWidth = 44.0;  // of a value in its row
constexpr std::size_t kMaxPictureNodes = 4000;                                     // beyond it no node has a picture
constexpr double kGroupMargin = 24.0, kGroupTitle = 32.0;
constexpr std::size_t kPaletteOthers = 2;  // how many types of another kind the node list explains

// The colour of a port says what kind of value it carries.
Color port_color(const std::string& type) {
    switch (graph_port_class(type)) {
        case 0: return {0.70f, 0.70f, 0.70f, 1.0f};
        case 1: return {0.48f, 0.70f, 0.55f, 1.0f};
        case 2: return {0.78f, 0.72f, 0.45f, 1.0f};
        case 3: return {0.75f, 0.55f, 0.66f, 1.0f};
        case 5: return {0.75f, 0.55f, 0.38f, 1.0f};
        default: return {0.58f, 0.60f, 0.78f, 1.0f};
    }
}

double round4(double v) { return std::isfinite(v) ? std::round(v * 10000.0) / 10000.0 : 0.0; }

std::string member_text(const Json& object, const char* key) {
    if (!object.is_object()) return {};
    const auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// "node.port", split at the last dot.
bool split_end(const std::string& end, std::string& node, std::string& port) {
    const std::size_t dot = end.rfind('.');
    if (dot == std::string::npos || dot == 0 || dot + 1 == end.size()) return false;
    node = end.substr(0, dot);
    port = end.substr(dot + 1);
    return true;
}

// The index in "/graph/nodes/7/..." or "/graph/links/7"; -1 when the pointer is elsewhere.
int index_after(const std::string& pointer, std::string_view prefix) {
    if (!std::string_view(pointer).starts_with(prefix)) return -1;
    int value = 0;
    bool any = false;
    for (std::size_t i = prefix.size(); i < pointer.size() && pointer[i] != '/'; ++i) {
        if (pointer[i] < '0' || pointer[i] > '9' || value > 10'000'000) return -1;
        value = value * 10 + (pointer[i] - '0');
        any = true;
    }
    return any ? value : -1;
}

std::string issue_text(const MaterialIssue& issue) {
    return issue.hint.empty() ? issue.message : issue.message + " " + issue.hint;
}

std::vector<std::string> declared_names(const Json& document, const char* section) {
    std::vector<std::string> out;
    const auto it = document.is_object() ? document.find(section) : document.end();
    if (document.is_object() && it != document.end() && it->is_object())
        for (const auto& [name, value] : it->items()) out.push_back(name);
    std::sort(out.begin(), out.end());
    return out;
}

// What a node shows of an input: a value that is set, or a default that is a number.
bool shown_in_node(const Json& set, const Json& fallback) {
    return !set.is_null() || fallback.is_number() || fallback.is_array();
}

std::string reads_text(const Json& fallback) {
    if (!fallback.is_string()) return {};
    std::string s = fallback.get<std::string>();
    if (!s.empty() && s[0] == '$') s.erase(0, 1);
    return s;
}

toolui::menus::Item menu_item(const Ui& ui, const char* at, const Text& label, std::function<void()> run,
                              bool enabled = true) {
    toolui::menus::Item item = toolui::menus::action(ui.strings().resolve(label), std::move(run), enabled);
    item.key = at;
    item.atName = at;
    return item;
}

}  // namespace

int graph_value_components(const std::string& type, const Json& value) {
    if (value.is_array()) return std::clamp(static_cast<int>(std::min<std::size_t>(value.size(), 4)), 1, 4);
    switch (graph_port_class(type)) {
        case 1: return 2;
        case 2: return 3;
        case 3: return 4;
        default: return 1;
    }
}

bool graph_value_is_color(const std::string& port, int components) {
    return components >= 3 &&
           (port == "color" || port == "albedo" || port == "emission" || port == "rgba" || port == "tint");
}

double graph_value_at(const Json& value, int i) {
    if (value.is_number()) return value.get<double>();
    if (!value.is_array() || i < 0 || static_cast<std::size_t>(i) >= value.size()) return 0.0;
    const Json& item = value[static_cast<std::size_t>(i)];
    return item.is_number() ? item.get<double>() : 0.0;
}

std::optional<Text> MaterialGraphPanel::Canvas::refuses(const toolui::GraphPort& from,
                                                        const toolui::GraphPort& to) const {
    const auto out = outputType.find(from.node + "." + from.socket);
    const auto in = inputType.find(to.node + "." + to.socket);
    if (out == outputType.end() || in == inputType.end() || graph_ports_may_link(out->second, in->second))
        return std::nullopt;
    return Text("editor.graph.types_differ"_k, Json{{"from", out->second}, {"to", in->second}});
}

void MaterialGraphPanel::Canvas::build(const fa::editor::GraphModel& model, const GraphPreview* preview,
                                       bool withPictures) {
    nodes.clear();
    links.clear();
    groups.clear();
    info.clear();
    byId.clear();
    inputType.clear();
    outputType.clear();
    linkProblems.clear();
    pictures = withPictures;
    const Json& document = model.material_json();
    params = declared_names(document, "params");
    textures = declared_names(document, "textures");
    std::string kind = member_text(document, "kind");
    if (kind.empty()) kind = "mesh";

    static const Json none = Json::array();
    const Json& graph = model.graph();
    const auto list = [&](const char* key) -> const Json& {
        const auto it = graph.is_object() ? graph.find(key) : graph.end();
        return graph.is_object() && it != graph.end() && it->is_array() ? *it : none;
    };
    const Json& jn = list("nodes");
    const Json& jl = list("links");

    std::set<std::string, std::less<>> linkedInputs;
    for (const Json& link : jl)
        if (std::string to = member_text(link, "to"); !to.empty()) linkedInputs.insert(std::move(to));

    // The issues by node and by link, in one pass over the report.
    const MaterialGraphReport& report = model.report();
    std::map<int, std::vector<std::pair<bool, std::string>>> nodeIssues, linkIssues;  // warning, text
    const auto sort_out = [&](const std::vector<MaterialIssue>& from, bool warning) {
        for (const MaterialIssue& issue : from) {
            if (const int i = index_after(issue.pointer, "/graph/nodes/"); i >= 0)
                nodeIssues[i].emplace_back(warning, issue_text(issue));
            else if (const int l = index_after(issue.pointer, "/graph/links/"); l >= 0)
                linkIssues[l].emplace_back(warning, issue_text(issue));
        }
    };
    sort_out(report.errors, false);
    sort_out(report.warnings, true);

    std::vector<int> slot(jn.size(), -1);  // of each node of the file, its place in `nodes`
    for (std::size_t i = 0; i < jn.size(); ++i) {
        const Json& node = jn[i];
        const std::string id = member_text(node, "id");
        if (id.empty() || byId.count(id)) continue;
        Node n;
        n.id = id;
        n.type = member_text(node, "type");
        const auto editor = node.find("editor");
        if (editor != node.end()) n.comment = member_text(*editor, "comment");
        const GraphNodeType* type = find_graph_node_type(n.type, kind);
        if (!type) type = find_graph_node_type(n.type);
        toolui::GraphNode drawn;
        drawn.key = id;
        drawn.title = n.type.empty() ? std::string("?") : n.type;
        const Vec2 at = fa::editor::GraphModel::position_of(node);
        drawn.at = {at.x, at.y};
        drawn.row = kRow;
        double widest = kNodeWidth;
        if (type) {
            n.category = type->category;
            n.doc = type->doc;
            n.refKind = type->ref;
            if (!n.refKind.empty()) {
                n.ref = member_text(node, n.refKind.c_str());
                drawn.title += n.ref.empty() ? std::string("  (none)") : "  " + n.ref;
            }
            const auto values_at = node.find("inputs");
            for (const GraphPort& port : type->inputs) {
                toolui::GraphSocket s;
                s.key = port.name;
                s.name = port.name;
                s.color = port_color(port.type);
                const std::size_t row = drawn.inputs.size();
                drawn.inputs.push_back(std::move(s));
                inputType[id + "." + port.name] = port.type;
                if (linkedInputs.count(id + "." + port.name) || graph_port_class(port.type) == 5 ||
                    port.type == "param")
                    continue;
                Input input{port.name, port.type, port.doc, port.defaultValue, Json()};
                if (values_at != node.end() && values_at->is_object())
                    if (const auto v = values_at->find(port.name); v != values_at->end()) input.set = *v;
                if (shown_in_node(input.set, input.fallback)) {
                    const Json& value = input.set.is_null() ? input.fallback : input.set;
                    const int count = graph_value_components(input.type, value);
                    const double field = graph_value_is_color(input.port, count) ? kColorWidth
                                         : count == 1                            ? kNumberWidth
                                                                                 : kComponentWidth * count;
                    drawn.inputs[row].field = field;
                    // An output of the same row keeps room for its name.
                    widest = std::max(widest, toolui::kGraphFieldAt + field +
                                                  (row < type->outputs.size() ? 40.0 : toolui::kGraphPadding));
                }
                n.values.push_back(std::move(input));
            }
            for (const GraphPort& port : type->outputs) {
                toolui::GraphSocket s;
                s.key = port.name;
                s.name = port.name;
                s.color = port_color(port.type);
                drawn.outputs.push_back(std::move(s));
                outputType[id + "." + port.name] = port.type;
            }
        }
        drawn.width = widest;
        if (const auto found = nodeIssues.find(static_cast<int>(i)); found != nodeIssues.end()) {
            drawn.badge = "!";
            for (const auto& [warning, text] : found->second) {
                if (!warning) drawn.outline = toolui::ColorRole::Danger;
                n.problems.push_back(text);
            }
        }
        if (preview)
            for (const PreviewNodeError& e : preview->node_errors()) {
                if (e.node != id) continue;
                drawn.badge = "!";
                drawn.outline = toolui::ColorRole::Danger;
                n.problems.push_back("Line " + std::to_string(e.line) + ": " + e.message);
            }
        // The height of the widgets inside.
        float body = 0.0f;
        int rows = 0;
        const auto add = [&](float height) {
            body += height;
            ++rows;
        };
        if (!n.refKind.empty()) add(kRow);
        if (!n.comment.empty()) add(kCommentRow);
        drawn.body = rows ? body + kRowGap * float(rows - 1) : 0.0f;
        slot[i] = static_cast<int>(nodes.size());
        byId[id] = nodes.size();
        nodes.push_back(std::move(drawn));
        info.push_back(std::move(n));
    }

    for (std::size_t l = 0; l < jl.size(); ++l) {
        toolui::GraphLink link;
        if (!split_end(member_text(jl[l], "from"), link.fromNode, link.fromSocket) ||
            !split_end(member_text(jl[l], "to"), link.toNode, link.toSocket))
            continue;
        const auto from = byId.find(link.fromNode), to = byId.find(link.toNode);
        if (from == byId.end() || to == byId.end()) continue;
        // A node of a type the editor does not know still shows what is linked to it.
        const auto need = [&](std::size_t node, std::vector<toolui::GraphSocket> toolui::GraphNode::* side,
                              const std::string& key) {
            if (!info[node].category.empty()) return;
            std::vector<toolui::GraphSocket>& sockets = nodes[node].*side;
            for (const toolui::GraphSocket& s : sockets)
                if (s.key == key) return;
            toolui::GraphSocket s;
            s.key = key;
            s.name = key;
            sockets.push_back(std::move(s));
        };
        need(from->second, &toolui::GraphNode::outputs, link.fromSocket);
        need(to->second, &toolui::GraphNode::inputs, link.toSocket);
        if (const auto found = linkIssues.find(static_cast<int>(l)); found != linkIssues.end()) {
            std::vector<std::string>& texts = linkProblems[member_text(jl[l], "from") + ">" + member_text(jl[l], "to")];
            for (const auto& [warning, text] : found->second) texts.push_back(text);
        }
        links.push_back(std::move(link));
    }

    if (pictures) make_room_for_pictures();

    for (const fa::editor::GraphModel::Group& g : model.groups())
        groups.push_back({g.id, g.title, {g.x, g.y, g.w, g.h}});
    changed();
}

// A node gets its picture only where the file leaves room under it: a graph laid out close stays readable.
void MaterialGraphPanel::Canvas::make_room_for_pictures() {
    if (nodes.size() > kMaxPictureNodes) return;
    std::vector<std::uint32_t> order(nodes.size());
    std::iota(order.begin(), order.end(), 0u);
    std::stable_sort(order.begin(), order.end(),
                     [&](std::uint32_t a, std::uint32_t b) { return nodes[a].at.y < nodes[b].at.y; });
    // Heights without a picture: a picture grows downwards, so two that keep clear of those keep clear of each other.
    std::vector<double> height(nodes.size());
    double tallest = 0.0;
    for (std::size_t i = 0; i < nodes.size(); ++i)
        tallest = std::max(tallest, height[i] = toolui::graph_node_height(nodes[i]));
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        toolui::GraphNode& node = nodes[i];
        if (node.outputs.empty()) continue;
        toolui::GraphNode with = node;
        with.body = node.body > 0.0 ? node.body + kRowGap + kPicture : double(kPicture);
        const double top = node.at.y, bottom = top + toolui::graph_node_height(with);
        const double left = node.at.x, right = left + node.width;
        bool clear = true;
        auto other = std::lower_bound(order.begin(), order.end(), top - tallest,
                                      [&](std::uint32_t a, double y) { return nodes[a].at.y < y; });
        for (; clear && other != order.end() && nodes[*other].at.y < bottom; ++other) {
            const std::size_t j = *other;
            if (j == i) continue;
            clear =
                !(nodes[j].at.y + height[j] > top && nodes[j].at.x < right && nodes[j].at.x + nodes[j].width > left);
        }
        if (!clear) continue;
        node.body = with.body;
        info[i].picture = true;
    }
}

void MaterialGraphPanel::Canvas::read_values(const fa::editor::GraphModel& model, const std::string& id) {
    const auto found = byId.find(id);
    if (found == byId.end()) return;
    for (Input& input : info[found->second].values) input.set = model.input_value(id, input.port);
}

// ---- The canvas ------------------------------------------------------------------------------------------------------

void MaterialGraphPanel::sync(GraphModel& m) {
    const int compiles = host_->preview ? host_->preview->compiles() : -1;
    if (m.revision() == seenRevision_ && compiles == seenCompiles_) return;
    // While a value is dragged only its node is read again: the rest of the graph is what it was.
    const bool dragged = !editing_.empty() && m.gesture_open() && compiles == seenCompiles_;
    seenRevision_ = m.revision();
    seenCompiles_ = compiles;
    if (dragged) {
        canvas_->read_values(m, editing_.substr(0, editing_.rfind('.')));
        return;
    }
    canvas_->build(m, host_->preview, view_.pictures);
    ++canvasBuilds_;
    if (selectedLink_ &&
        std::find(canvas_->links.begin(), canvas_->links.end(), *selectedLink_) == canvas_->links.end())
        selectedLink_.reset();
}

void MaterialGraphPanel::canvas(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    sync(m);
    if (m.selection() != seenSelected_) {
        seenSelected_ = m.selection();
        selection_.clear();
        for (const std::string& id : seenSelected_) selection_.keys.insert(id);
    }

    toolui::GraphViewProps props;
    props.name = "editor.graph.canvas"_k;
    props.model = canvas_.get();
    props.view = &view_.canvas;
    props.selection = &selection_;
    props.limits.minZoomX = props.limits.minZoomY = kGraphMinZoom;
    props.limits.maxZoomX = props.limits.maxZoomY = kGraphMaxZoom;
    props.body = [this](Ui& inside, std::string_view id) { node_body(inside, *host_, id); };
    props.field = [this](Ui& inside, std::string_view id, std::string_view socket) {
        node_field(inside, *host_, id, socket);
    };
    props.hoverTooltip = [this, &ui](const toolui::GraphHover& hover) { return hover_text(ui, hover); };
    props.layout.grow = 1.0f;
    props.layout.minWidth = 0.0f;
    props.layout.minHeight = 0.0f;
    canvasId_ = ui.child_id("canvas");
    track("gr:canvas", canvasId_);
    if (wantsCanvas_) {
        wantsCanvas_ = false;
        ui.set_focus(canvasId_);
    }
    const toolui::GraphViewResult result = toolui::node_graph(ui, "canvas", props);
    const Rect px = ui.last_rect(canvasId_);
    canvasSize_ = Vec2(px.w, px.h) * (1.0f / ui.scale());
    canvas_result(ui, host, result);
}

Text MaterialGraphPanel::hover_text(const Ui& ui, const toolui::GraphHover& hover) const {
    const Canvas& c = *canvas_;
    std::string out;
    if (hover.socket) {
        const toolui::GraphPort& port = *hover.socket;
        const std::string end = port.node + "." + port.socket;
        const auto& types = port.output ? c.outputType : c.inputType;
        const auto type = types.find(end);
        out = end;
        if (type != types.end()) out += " (" + type->second + ")";
        out += "  " + ui.strings().resolve(port.output ? Text("editor.graph.output"_k) : Text("editor.graph.input"_k));
        if (const Canvas::Node* n = c.find(port.node); n && !port.output)
            for (const Input& input : n->values)
                if (input.port == port.socket && !input.doc.empty()) out += "\n" + input.doc;
    } else if (hover.link) {
        const toolui::GraphLink& link = *hover.link;
        const std::string from = link.fromNode + "." + link.fromSocket, to = link.toNode + "." + link.toSocket;
        out = from + " -> " + to;
        if (const auto found = c.linkProblems.find(from + ">" + to); found != c.linkProblems.end())
            for (const std::string& text : found->second) out += "\n" + text;
    } else if (const Canvas::Node* n = c.find(hover.node)) {
        out = n->id + " (" + n->type + ")";
        if (!n->doc.empty()) out += "\n" + n->doc;
        for (const std::string& text : n->problems) out += "\n" + text;
    }
    return literal_text(std::move(out));
}

void MaterialGraphPanel::node_body(Ui& ui, const MaterialGraphHost& host, std::string_view key) {
    const Canvas::Node* found = canvas_->find(key);
    if (!found) return;
    const std::size_t index = canvas_->byId.find(key)->second;
    const float inner = static_cast<float>(canvas_->nodes[index].width - 2.0 * toolui::kGraphPadding);
    const std::string id = found->id;
    if (!found->refKind.empty()) reference(ui, host, id, found->refKind, found->ref, "gr:ref:" + id, inner);
    if (!found->comment.empty()) {
        toolui::LabelProps p;
        p.text = literal_text(found->comment);
        p.dim = true;
        p.layout.height = kCommentRow;
        p.layout.width = inner;
        p.layout.shrink = 0.0f;
        track("gr:comment:" + id, ui.child_id("comment"));
        toolui::label(ui, "comment", p);
    }
    if (found->picture) {
        wanted_.push_back(id);
        const GraphThumbs::Picture picture = thumbs_.picture(id);
        toolui::Layout row;
        row.direction = toolui::Direction::Row;
        row.height = kPicture;
        row.width = inner;
        row.shrink = 0.0f;
        row.justify = toolui::Justify::Center;
        row.align = toolui::Align::Center;
        ui.row("picture-row", row);
        track("gr:picture:" + id, ui.child_id("picture"));
        if (picture.view) {
            toolui::PictureProps p;
            p.name = Text("editor.graph.picture_of"_k, Json{{"node", id}});
            p.view = picture.view;
            p.size = {float(kGraphThumbSide), float(kGraphThumbSide)};
            p.uv0 = {picture.uv0[0], picture.uv0[1]};
            p.uv1 = {picture.uv1[0], picture.uv1[1]};
            p.layout.width = kPicture;
            p.layout.height = kPicture;
            toolui::picture(ui, "picture", p);
        } else {
            toolui::LabelProps p;
            p.text = picture.why.empty() ? Text("editor.graph.picture_waiting"_k) : literal_text(picture.why);
            p.dim = true;
            p.font = toolui::FontStep::Small;
            p.layout.maxWidth = inner;
            toolui::label(ui, "picture", p);
        }
        ui.close();
    }
}

void MaterialGraphPanel::reference(Ui& ui, const MaterialGraphHost& host, const std::string& node,
                                   const std::string& kind, const std::string& ref, const std::string& name,
                                   float width) {
    const bool param = kind == "param";
    const std::vector<std::string>& names = param ? canvas_->params : canvas_->textures;
    std::vector<toolui::DropOption> options;
    options.reserve(names.size());
    for (const std::string& each : names) {
        toolui::DropOption o;
        o.key = each;
        o.name = literal_text(each);
        options.push_back(std::move(o));
    }
    toolui::DropDownProps p;
    p.name = param ? Text("editor.graph.param_read"_k) : Text("editor.graph.texture_read"_k);
    p.options = options;
    p.value = ref;
    p.enabled = !names.empty();
    p.reason = param ? Text("editor.graph.no_params"_k) : Text("editor.graph.no_textures"_k);
    p.layout.width = width;
    p.layout.height = kRow;
    p.layout.shrink = 0.0f;
    track(name, ui.child_id("ref"));
    const toolui::DropDownResult r = toolui::drop_down(ui, "ref", p);
    if (r.changed && r.value != ref) report(host, host.model->set_ref(node, r.value));
}

void MaterialGraphPanel::node_field(Ui& ui, const MaterialGraphHost& host, std::string_view key,
                                    std::string_view socket) {
    const Canvas::Node* found = canvas_->find(key);
    if (!found) return;
    const std::vector<toolui::GraphSocket>& sockets = canvas_->nodes[canvas_->byId.find(key)->second].inputs;
    const auto at =
        std::find_if(sockets.begin(), sockets.end(), [&](const toolui::GraphSocket& s) { return s.key == socket; });
    if (at == sockets.end()) return;
    for (const Input& input : found->values)
        if (input.port == socket) {
            value_widget(ui, host, found->id, input, "gr:in:" + found->id + "." + input.port,
                         static_cast<float>(at->field));
            return;
        }
}

void MaterialGraphPanel::value_widget(Ui& ui, const MaterialGraphHost& host, const std::string& node, const Input& in,
                                      const std::string& name, float width) {
    const Json& shown = in.set.is_null() ? in.fallback : in.set;
    const bool unset = !(shown.is_number() || shown.is_array());  // it reads a built-in value
    const int count = graph_value_components(in.type, shown);
    const std::string port = in.port;
    Text tip = unset && !reads_text(in.fallback).empty()
                   ? Text("editor.graph.unlinked_reads"_k, Json{{"value", reads_text(in.fallback)}})
                   : described(ui.strings(), "graphInput", node + "." + in.port, in.doc);
    track(name, ui.child_id("value"));
    toolui::Layout field;
    field.width = width;
    field.minWidth = 0.0f;
    field.shrink = 0.0f;

    if (graph_value_is_color(port, count) && !unset) {
        toolui::ColorFieldProps p;
        p.name = literal_text(port);
        p.value = Color(float(graph_value_at(shown, 0)), float(graph_value_at(shown, 1)),
                        float(graph_value_at(shown, 2)), count == 4 ? float(graph_value_at(shown, 3)) : 1.0f);
        p.alpha = count == 4;
        p.hdr = port == "emission";
        p.dropper = host.dropper;
        p.tooltip = tip;
        p.layout = field;
        const toolui::ColorFieldResult r = toolui::color_field(ui, "value", p);
        Json value = Json::array({round4(r.value.r), round4(r.value.g), round4(r.value.b)});
        if (count == 4) value.push_back(round4(r.value.a));
        value_edit(host, node, port, r, value);
    } else if (count == 1) {
        toolui::NumberFieldProps p;
        p.name = literal_text(port);
        p.value = graph_value_at(shown, 0);
        p.mixed = unset;
        p.tooltip = tip;
        p.layout = field;
        const toolui::NumberFieldResult r = toolui::number_field(ui, "value", p);
        const double v = round4(r.value);
        value_edit(host, node, port, r, shown.is_array() ? Json(Json::array({v})) : Json(v));
    } else {
        toolui::VectorFieldProps p;
        p.name = literal_text(port);
        p.count = count;
        for (int i = 0; i < count; ++i) p.values[static_cast<std::size_t>(i)] = graph_value_at(shown, i);
        if (unset) p.mixed = static_cast<std::uint8_t>((1u << count) - 1u);
        p.tooltip = tip;
        p.layout = field;
        const toolui::VectorFieldResult r = toolui::vector_field(ui, "value", p);
        Json value = Json::array();
        for (int i = 0; i < count; ++i) value.push_back(round4(r.values[static_cast<std::size_t>(i)]));
        value_edit(host, node, port, r, value);
    }
}

void MaterialGraphPanel::value_edit(const MaterialGraphHost& host, const std::string& node, const std::string& port,
                                    const toolui::WidgetResult& result, const Json& value) {
    GraphModel& m = *host.model;
    const std::string key = node + "." + port;
    if (editing_ == key) editingSeen_ = true;
    if (result.cancelled) {
        if (editing_ == key) finish_edit(host, false);
        return;
    }
    if (result.committed) {
        if (editing_ == key) {
            if (result.changed) (void)m.set_input_live(node, port, value);
            finish_edit(host, true);
        } else if (result.changed) {
            report(host, m.set_input(node, port, value));
        }
        return;
    }
    if (!result.changed) return;
    if (editing_ != key) {
        finish_edit(host, true);
        if (m.gesture_open()) return;
        m.begin_gesture();
        editing_ = key;
        editingSeen_ = true;
    }
    (void)m.set_input_live(node, port, value);
}

void MaterialGraphPanel::finish_edit(const MaterialGraphHost& host, bool keep) {
    if (editing_.empty()) return;
    const std::string port = editing_.substr(editing_.rfind('.') + 1);
    editing_.clear();
    if (!host.model || !host.model->gesture_open()) return;
    if (keep)
        report(host, host.model->end_gesture(
                         toolui::Text("editor.material_graph_canvas.say.editPort"_k, Json{{"port", port}})));
    else
        host.model->cancel_gesture();
}

void MaterialGraphPanel::report(const MaterialGraphHost& host, const GraphEditOutcome& outcome) {
    if (outcome.ok) refused_ = {};
    if (host.edited) host.edited(outcome);
}

Vec2 MaterialGraphPanel::canvas_to_window(const Ui& ui, double x, double y) const {
    const Rect px = ui.last_rect(canvasId_);
    const toolui::CanvasTransform t = toolui::canvas_transform(view_.canvas, {px.w, px.h}, ui.scale());
    const Vec2 at = t.to_px(toolui::CanvasPoint{x, y});
    return Vec2(px.x + at.x, px.y + at.y) * (1.0f / ui.scale());
}

std::optional<Vec2> MaterialGraphPanel::graph_to_window(const Ui& ui, const std::string& node, const std::string& port,
                                                        bool output) const {
    const auto found = canvas_->byId.find(node);
    if (found == canvas_->byId.end() || canvasId_.empty()) return std::nullopt;
    const toolui::GraphNode& n = canvas_->nodes[found->second];
    if (port.empty()) return canvas_to_window(ui, n.at.x + n.width * 0.5, n.at.y + toolui::kGraphHeader * 0.5);
    const std::vector<toolui::GraphSocket>& sockets = output ? n.outputs : n.inputs;
    for (std::size_t i = 0; i < sockets.size(); ++i)
        if (sockets[i].key == port) {
            const toolui::CanvasPoint at = toolui::graph_socket_at(n, output, i);
            return canvas_to_window(ui, at.x, at.y);
        }
    return std::nullopt;
}

std::optional<double> MaterialGraphPanel::node_bottom(const std::string& node) const {
    const auto found = canvas_->byId.find(node);
    if (found == canvas_->byId.end()) return std::nullopt;
    const toolui::GraphNode& n = canvas_->nodes[found->second];
    return n.at.y + toolui::graph_node_height(n);
}

toolui::CanvasPoint MaterialGraphPanel::view_centre() const {
    const double zoom = view_.canvas.zoomX > 0.0 ? view_.canvas.zoomX : 1.0;
    return {view_.canvas.x + canvasSize_.x * 0.5 / zoom, view_.canvas.y + canvasSize_.y * 0.5 / zoom};
}

// ---- What the canvas asks for ----------------------------------------------------------------------------------------

void MaterialGraphPanel::canvas_result(Ui& ui, const MaterialGraphHost& host, const toolui::GraphViewResult& result) {
    GraphModel& m = *host.model;
    if (result.changed) {
        std::set<std::string> now;
        for (const std::string& key : selection_.keys)
            if (!std::string_view(key).starts_with("group:")) now.insert(key);
        m.select_only(now);
        seenSelected_ = m.selection();
        if (!selection_.keys.empty()) selectedLink_.reset();
    }
    selectedLink_ = result.selectedLink;
    if (result.viewChanged) {
        const double zoom = view_.canvas.zoomX;
        m.set_view(static_cast<float>(zoom), static_cast<float>(-view_.canvas.x * zoom),
                   static_cast<float>(-view_.canvas.y * zoom));
    }

    if (result.move) {
        const toolui::GraphMove& move = *result.move;
        if (move.started) {
            moving_ = true;
            movedNodes_.clear();
            movedGroups_.clear();
        }
        for (const auto& [key, at] : move.nodes) {
            const auto found = canvas_->byId.find(key);
            if (found == canvas_->byId.end()) continue;
            canvas_->nodes[found->second].at = at;
            canvas_->moved_node(found->second);
            movedNodes_[key] = Vec2(static_cast<float>(at.x), static_cast<float>(at.y));
        }
        for (const auto& [key, at] : move.groups)
            for (std::size_t i = 0; i < canvas_->groups.size(); ++i)
                if (canvas_->groups[i].key == key) {
                    toolui::CanvasRect& r = canvas_->groups[i].rect;
                    r.x = at.x;
                    r.y = at.y;
                    canvas_->moved_group(i);
                    movedGroups_[key] = {r.x, r.y, r.w, r.h};
                }
        if (move.cancelled) {
            moving_ = false;
            seenRevision_ = 0;  // the places are read again
        } else if (move.ended) {
            moving_ = false;
            if (!movedNodes_.empty() || !movedGroups_.empty()) {
                const std::size_t count = movedNodes_.size() + movedGroups_.size();
                report(host, m.set_layout(movedNodes_, movedGroups_,
                                          count == 1 ? toolui::Text("editor.material_graph_canvas.say.moveNode"_k)
                                                     : toolui::Text("editor.material_graph_canvas.say.moveNodes"_k)));
            }
        }
        if (!moving_) {
            movedNodes_.clear();
            movedGroups_.clear();
        }
    }

    // A link moved from one input to another is one step: the old one goes and the new one comes, or neither.
    if (result.linked && !result.unlinked.empty()) {
        m.begin_gesture();
        for (const toolui::GraphLink& link : result.unlinked) (void)m.disconnect(link.toNode + "." + link.toSocket);
        const GraphEditOutcome made = m.connect(result.linked->fromNode + "." + result.linked->fromSocket,
                                                result.linked->toNode + "." + result.linked->toSocket);
        if (made.ok) {
            report(host, m.end_gesture(toolui::Text("editor.material_graph_canvas.say.moveLink"_k)));
        } else {
            m.cancel_gesture();
            refused_ = made.error;
            report(host, made);
        }
    } else if (result.linked) {
        const GraphEditOutcome made = m.connect(result.linked->fromNode + "." + result.linked->fromSocket,
                                                result.linked->toNode + "." + result.linked->toSocket);
        report(host, made);
        if (!made.ok) refused_ = made.error;
    } else if (result.unlinked.size() == 1) {
        report(host, m.disconnect(result.unlinked[0].toNode + "." + result.unlinked[0].toSocket));
    } else if (!result.unlinked.empty()) {
        m.begin_gesture();
        for (const toolui::GraphLink& link : result.unlinked) (void)m.disconnect(link.toNode + "." + link.toSocket);
        report(host, m.end_gesture(toolui::Text("editor.material_graph_canvas.say.cutLinks"_k)));
    }
    if (!result.refused.empty()) refused_ = toolui::literal_text(result.refused);

    if (!result.removeNodes.empty() || !result.removeGroups.empty())
        report(host, m.remove_nodes({result.removeNodes.begin(), result.removeNodes.end()},
                                    {result.removeGroups.begin(), result.removeGroups.end()}));

    const Rect area = ui.last_rect(canvasId_);
    const auto pixels = [&](toolui::CanvasPoint p) {
        const toolui::CanvasTransform t = toolui::canvas_transform(view_.canvas, {area.w, area.h}, ui.scale());
        const Vec2 at = t.to_px(p);
        return Rect{area.x + at.x, area.y + at.y, 1.0f, 1.0f};
    };
    if (result.create) open_palette(ui, pixels(result.create->at), result.create->at, result.create->from);
    if (result.context) {
        const toolui::CanvasContext& at = *result.context;
        const std::uint64_t serial = menu_.serial;
        menu_ = Menu{};
        menu_.serial = serial;
        menu_.at = pixels(at.at);
        menu_.point = at.at;
        menu_.key = at.key;
        if (result.contextLink) {
            menu_.kind = Popup::LinkMenu;
            menu_.link = result.contextLink;
        } else if (at.key.empty()) {
            open_palette(ui, menu_.at, at.at, std::nullopt);
        } else if (std::string_view(at.key).starts_with("group:")) {
            menu_.kind = Popup::GroupMenu;
            menu_.key = at.key.substr(6);
        } else {
            menu_.kind = Popup::NodeMenu;
            if (!m.is_selected(at.key)) m.select_only({at.key});
        }
    }
}

// ---- Editing the selection -------------------------------------------------------------------------------------------

void MaterialGraphPanel::delete_selection(const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    std::set<std::string> groups;
    for (const std::string& key : selection_.keys)
        if (std::string_view(key).starts_with("group:")) groups.insert(key.substr(6));
    if (selectedLink_ && m.selection().empty() && groups.empty()) {
        report(host, m.disconnect(selectedLink_->toNode + "." + selectedLink_->toSocket));
        selectedLink_.reset();
        return;
    }
    if (m.selection().empty() && groups.empty()) return;
    report(host, m.remove_nodes(m.selection(), groups));
}

void MaterialGraphPanel::duplicate_selection(const MaterialGraphHost& host) {
    if (!host.model->selection().empty()) report(host, host.model->duplicate(host.model->selection()));
}

void MaterialGraphPanel::copy_selection(Ui& ui, const MaterialGraphHost& host, bool cut) {
    GraphModel& m = *host.model;
    if (m.selection().empty()) return;
    std::string clip;
    if (cut)
        report(host, m.cut(m.selection(), &clip));
    else
        clip = m.copy(m.selection());
    if (!clip.empty()) ui.clipboard().set(clip);
}

void MaterialGraphPanel::paste(Ui& ui, const MaterialGraphHost& host, std::optional<toolui::CanvasPoint> at) {
    const toolui::CanvasPoint where = at ? *at : view_centre();
    report(host,
           host.model->paste(ui.clipboard().get(), Vec2(static_cast<float>(where.x), static_cast<float>(where.y))));
}

void MaterialGraphPanel::align(const MaterialGraphHost& host, const std::string& how) {
    GraphModel& m = *host.model;
    struct Box {
        std::string id;
        double x, y, w, h;
    };
    std::vector<Box> boxes;
    for (const std::string& id : m.selection()) {
        const auto found = canvas_->byId.find(id);
        if (found == canvas_->byId.end()) continue;
        const toolui::GraphNode& n = canvas_->nodes[found->second];
        boxes.push_back({id, n.at.x, n.at.y, n.width, toolui::graph_node_height(n)});
    }
    if (boxes.size() < 2) return;
    double left = boxes[0].x, top = boxes[0].y, right = left, bottom = top, width = 0, height = 0;
    for (const Box& b : boxes) {
        left = std::min(left, b.x);
        top = std::min(top, b.y);
        right = std::max(right, b.x + b.w);
        bottom = std::max(bottom, b.y + b.h);
        width += b.w;
        height += b.h;
    }
    const bool across = how == "spread_x";
    if (across || how == "spread_y") {
        std::stable_sort(boxes.begin(), boxes.end(),
                         [&](const Box& a, const Box& b) { return across ? a.x < b.x : a.y < b.y; });
        const double room = across ? right - left - width : bottom - top - height;
        const double gap = std::max(0.0, room / double(boxes.size() - 1));
        double next = across ? left : top;
        for (Box& b : boxes) {
            (across ? b.x : b.y) = next;
            next += (across ? b.w : b.h) + gap;
        }
    }
    std::map<std::string, Vec2> places;
    for (const Box& b : boxes) {
        double x = b.x, y = b.y;
        if (how == "left") x = left;
        if (how == "right") x = right - b.w;
        if (how == "center") x = (left + right - b.w) * 0.5;
        if (how == "top") y = top;
        if (how == "bottom") y = bottom - b.h;
        if (how == "middle") y = (top + bottom - b.h) * 0.5;
        places[b.id] = Vec2(static_cast<float>(x), static_cast<float>(y));
    }
    report(host, m.set_layout(places, {}, toolui::Text("editor.material_graph_canvas.say.alignNodes"_k)));
}

void MaterialGraphPanel::group_selection(const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    bool any = false;
    double left = 0, top = 0, right = 0, bottom = 0;
    for (const std::string& id : m.selection()) {
        const auto found = canvas_->byId.find(id);
        if (found == canvas_->byId.end()) continue;
        const toolui::GraphNode& n = canvas_->nodes[found->second];
        const double r = n.at.x + n.width, b = n.at.y + toolui::graph_node_height(n);
        left = any ? std::min(left, n.at.x) : n.at.x;
        top = any ? std::min(top, n.at.y) : n.at.y;
        right = any ? std::max(right, r) : r;
        bottom = any ? std::max(bottom, b) : b;
        any = true;
    }
    if (!any) return;
    report(host, m.add_group("Group", {left - kGroupMargin, top - kGroupTitle, right - left + 2.0 * kGroupMargin,
                                       bottom - top + kGroupTitle + kGroupMargin}));
}

// ---- The popups ------------------------------------------------------------------------------------------------------

void MaterialGraphPanel::open_palette(Ui& ui, Rect at, toolui::CanvasPoint point,
                                      std::optional<toolui::GraphPort> from) {
    const std::uint64_t serial = menu_.serial + 1;
    menu_ = Menu{};
    menu_.kind = Popup::Palette;
    menu_.at = at;
    menu_.point = point;
    menu_.from = std::move(from);
    menu_.serial = serial;
    ui.invalidate();
}

void MaterialGraphPanel::palette(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    toolui::PopoverProps props;
    props.name = "editor.graph.nodes"_k;
    props.anchor = canvasId_;
    props.at = menu_.at;
    std::string chosen;
    const auto content = [&] {
        std::string kind = member_text(m.material_json(), "kind");
        if (kind.empty()) kind = "mesh";
        // Dropped from a socket: only what can take that link.
        std::string carried;
        if (menu_.from) {
            const auto& types = menu_.from->output ? canvas_->outputType : canvas_->inputType;
            const auto found = types.find(menu_.from->node + "." + menu_.from->socket);
            if (found != types.end()) carried = found->second;
        }
        const auto fits = [&](const GraphNodeType& t) {
            if (!menu_.from || carried.empty()) return true;
            const std::vector<GraphPort>& ports = menu_.from->output ? t.inputs : t.outputs;
            return std::any_of(ports.begin(), ports.end(), [&](const GraphPort& p) {
                return menu_.from->output ? graph_ports_may_link(carried, p.type)
                                          : graph_ports_may_link(p.type, carried);
            });
        };
        std::vector<toolui::SearchEntry> entries;
        std::set<std::string> listed;
        for (const GraphNodeType* t : m.palette("")) {
            if (!fits(*t)) continue;
            toolui::SearchEntry e;
            e.key = t->type;
            e.name = literal_text(t->type);
            e.section = literal_text(t->category);
            e.detail = described(ui.strings(), "graphNode", t->type, t->doc);
            listed.insert(t->type);
            entries.push_back(std::move(e));
        }
        // What was typed names a node of another kind of material: say so, and what to use.
        std::uint64_t others = 0;
        if (!menu_.query.empty()) {
            std::size_t added = 0;
            for (const GraphNodeType& t : graph_node_library()) {
                if (added >= kPaletteOthers) break;
                if (listed.count(t.type) || find_graph_node_type(t.type, kind) ||
                    toolui::search_rank(t.type, t.doc, menu_.query) < 0)
                    continue;
                std::string why = "Does not work in a " + kind + " material.";
                for (const auto& [k, text] : t.instead)
                    if (k == kind) why += " " + text;
                toolui::SearchEntry e;
                e.key = t.type;
                e.name = literal_text(t.type);
                e.section = "editor.graph.other_kinds"_k;
                e.detail = literal_text(why);
                e.enabled = false;
                e.reason = literal_text(why);
                listed.insert(t.type);
                entries.push_back(std::move(e));
                others = others * 131 + std::hash<std::string>{}(t.type);
                ++added;
            }
        }
        toolui::SearchBoxProps search;
        search.name = "editor.graph.nodes"_k;
        search.placeholder = "editor.graph.search"_k;
        search.entries = entries;
        search.revision = (menu_.serial << 40) ^ (others & 0xffffffffffULL) ^ (std::uint64_t(entries.size()) << 24);
        search.inlineResults = true;
        search.visibleRows = 12;
        search.reset = menu_.serial;
        search.layout.width = 280.0f;
        track("gr:filter", ui.child_id("search"));
        const std::string rows = ui.child_id("search.results") + "/rows/";
        for (const toolui::SearchEntry& e : entries)
            track("gr:add:" + e.key, rows + toolui::menus::escaped_key("o:" + e.key));
        const toolui::SearchBoxResult r = toolui::search_box(ui, "search", search);
        // The keyboard is in the field as soon as the list opens.
        if (menu_.first) ui.set_focus(ui.child_id("search"));
        menu_.first = false;
        if (r.query != menu_.query) {
            menu_.query = r.query;
            ui.invalidate();
        }
        chosen = r.chosen;
    };
    const toolui::PopoverResult result = toolui::popover(ui, "palette", props, content);
    if (!chosen.empty())
        add_from_palette(ui, host, chosen);
    else if (result.closed)
        menu_.kind = Popup::None;
}

void MaterialGraphPanel::add_from_palette(Ui& ui, const MaterialGraphHost& host, const std::string& type) {
    GraphModel& m = *host.model;
    const std::optional<toolui::GraphPort> from = menu_.from;
    const Vec2 at(static_cast<float>(menu_.point.x), static_cast<float>(menu_.point.y));
    menu_.kind = Popup::None;
    wantsCanvas_ = true;
    ui.invalidate();
    if (!from) {
        const GraphEditOutcome added = m.add_node(type, at);
        report(host, added);
        if (added.ok) m.select_only({added.id});
        return;
    }
    // The node and its link are one step.
    m.begin_gesture();
    const GraphEditOutcome added = m.add_node(type, at);
    if (!added.ok) {
        m.cancel_gesture();
        report(host, added);
        return;
    }
    const GraphNodeType* t = m.node_type(added.id);
    const std::string end = from->node + "." + from->socket;
    if (t) {
        const auto& types = from->output ? canvas_->outputType : canvas_->inputType;
        const auto carried = types.find(end);
        for (const GraphPort& port : from->output ? t->inputs : t->outputs) {
            if (carried == types.end() || !(from->output ? graph_ports_may_link(carried->second, port.type)
                                                         : graph_ports_may_link(port.type, carried->second)))
                continue;
            const std::string other = added.id + "." + port.name;
            const GraphEditOutcome made = from->output ? m.connect(end, other) : m.connect(other, end);
            if (made.ok) {
                refused_ = {};
                break;
            }
            refused_ = made.error;
        }
    }
    report(host, m.end_gesture(toolui::Text("editor.material_graph_canvas.say.addNode"_k, Json{{"type", type}})));
    m.select_only({added.id});
}

void MaterialGraphPanel::popups(Ui& ui, const MaterialGraphHost& host) {
    if (menu_.kind == Popup::None) return;
    GraphModel& m = *host.model;
    if (menu_.kind == Popup::Palette) {
        palette(ui, host);
        return;
    }
    if (menu_.kind == Popup::Text) {
        text_popup(ui, host);
        return;
    }
    toolui::PopupMenuProps props;
    props.name = "editor.graph.menu"_k;
    props.where.anchor = canvasId_;
    props.where.rect = menu_.at;
    const Menu menu = menu_;
    const bool nodes = !m.selection().empty();
    if (menu.kind == Popup::NodeMenu) {
        const auto write = [&](const char* at, const Text& label, std::function<void()> run, bool enabled = true) {
            props.items.push_back(menu_item(ui, at, label, std::move(run), enabled));
        };
        write("duplicate", "editor.graph.duplicate"_k, [&] { duplicate_selection(host); });
        write("copy", "editor.graph.copy"_k, [&] { copy_selection(ui, host, false); });
        write("cut", "editor.graph.cut"_k, [&] { copy_selection(ui, host, true); });
        write("delete", "editor.graph.delete"_k, [&] { delete_selection(host); });
        props.items.push_back(toolui::menus::separator());
        write("comment", "editor.graph.comment"_k, [&] { open_text(menu.at, menu.key, m.node_comment(menu.key)); });
        write("group", "editor.graph.group"_k, [&] { group_selection(host); }, nodes);
        std::vector<toolui::menus::Item> how;
        const bool several = m.selection().size() > 1;
        const std::pair<const char*, Text> sides[] = {
            {"left", "editor.graph.align_left"_k},         {"center", "editor.graph.align_center"_k},
            {"right", "editor.graph.align_right"_k},       {"top", "editor.graph.align_top"_k},
            {"middle", "editor.graph.align_middle"_k},     {"bottom", "editor.graph.align_bottom"_k},
            {"spread_x", "editor.graph.align_spread_x"_k}, {"spread_y", "editor.graph.align_spread_y"_k},
        };
        for (const auto& [side, label] : sides)
            how.push_back(menu_item(
                ui, side, label, [this, &host, how_to = std::string(side)] { align(host, how_to); }, several));
        toolui::menus::Item sub = toolui::menus::submenu(ui.strings().resolve("editor.graph.align"_k), std::move(how));
        sub.key = sub.atName = "align";
        props.items.push_back(std::move(sub));
    } else if (menu.kind == Popup::GroupMenu) {
        std::string title;
        for (const toolui::GraphGroup& g : canvas_->groups)
            if (g.key == menu.key) title = g.title;
        props.items.push_back(menu_item(ui, "rename", "editor.graph.rename_group"_k,
                                        [this, menu, title] { open_text(menu.at, "group:" + menu.key, title); }));
        props.items.push_back(menu_item(ui, "delete", "editor.graph.delete_group"_k, [this, &host, menu] {
            report(host, host.model->remove_nodes({}, {menu.key}));
        }));
    } else if (menu.kind == Popup::LinkMenu && menu.link) {
        props.items.push_back(menu_item(ui, "cut", "editor.graph.cut_link"_k, [this, &host, menu] {
            report(host, host.model->disconnect(menu.link->toNode + "." + menu.link->toSocket));
        }));
    }
    for (const toolui::menus::Item& item : props.items)
        if (!item.key.empty())
            track("gr:menu:" + item.key, ui.child_id("menu") + "/" + toolui::menus::escaped_key(item.key));
    const toolui::MenuResult result = toolui::popup_menu(ui, "menu", props);
    // An item may have opened another popup (a comment): that one stays.
    if (result.closed && menu_.kind == menu.kind) {
        menu_.kind = Popup::None;
        wantsCanvas_ = true;
        ui.invalidate();
    }
}

void MaterialGraphPanel::open_text(Rect at, const std::string& key, const std::string& text) {
    const std::uint64_t serial = menu_.serial + 1;
    menu_ = Menu{};
    menu_.kind = Popup::Text;
    menu_.at = at;
    menu_.key = key;
    menu_.text = text;
    menu_.serial = serial;
}

void MaterialGraphPanel::text_popup(Ui& ui, const MaterialGraphHost& host) {
    GraphModel& m = *host.model;
    const bool group = std::string_view(menu_.key).starts_with("group:");
    toolui::PopoverProps props;
    props.name = group ? Text("editor.graph.group_title"_k) : Text("editor.graph.comment_of"_k);
    props.anchor = canvasId_;
    props.at = menu_.at;
    bool done = false;
    const auto content = [&] {
        toolui::TextFieldProps field;
        field.name = props.name;
        field.value = menu_.text;
        field.maxLength = 200;
        field.reportsEdits = false;
        field.layout.width = 240.0f;
        field.reset = menu_.serial;
        track("gr:text", ui.child_id("text"));
        if (menu_.first) ui.set_focus(ui.child_id("text"));
        menu_.first = false;
        const toolui::TextFieldResult r = toolui::text_field(ui, "text", field);
        menu_.text = r.value;
        done = r.submitted;
    };
    const toolui::PopoverResult result = toolui::popover(ui, "textedit", props, content);
    if (done) {
        const std::string key = menu_.key, text = menu_.text;
        menu_.kind = Popup::None;
        wantsCanvas_ = true;
        ui.invalidate();
        report(host, group ? m.rename_group(key.substr(6), text) : m.set_comment(key, text));
    } else if (result.closed) {
        menu_.kind = Popup::None;
        wantsCanvas_ = true;
        ui.invalidate();
    }
}

}  // namespace fa::editor
