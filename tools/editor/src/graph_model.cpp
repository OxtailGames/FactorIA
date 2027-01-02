// The Graph panel's model (graph_model.h): the open material, the graph as edited, what the checker says, the edits and
// their undo steps.
#include "graph_model.h"

#include "editor_strings.h"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <cmath>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/project_fs.h"
#include "inspector_model.h"
#include "fa/toolui/text.h"

namespace fa::editor {

using toolui::operator""_k;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kClipKey = "factoria.graph.clip";

std::string link_end(const std::string& node, const std::string& port) { return node + "." + port; }

bool split_end(const std::string& end, std::string& node, std::string& port) {
    const auto dot = end.find('.');
    if (dot == std::string::npos || dot == 0 || dot + 1 >= end.size()) return false;
    node = end.substr(0, dot);
    port = end.substr(dot + 1);
    return true;
}

// "/graph/nodes/3/inputs/scale" -> 3 for prefix "/graph/nodes/"; -1 when the pointer is not inside that array.
int pointer_index(const std::string& pointer, const std::string& prefix) {
    if (pointer.compare(0, prefix.size(), prefix) != 0) return -1;
    std::size_t i = prefix.size();
    if (i >= pointer.size() || pointer[i] < '0' || pointer[i] > '9') return -1;
    long v = 0;
    while (i < pointer.size() && pointer[i] >= '0' && pointer[i] <= '9' && v < 100000000)
        v = v * 10 + (pointer[i++] - '0');
    if (i < pointer.size() && pointer[i] != '/') return -1;
    return int(v);
}

std::string base_id(const std::string& type) {
    if (type == kGraphOutputNode) return "out";
    std::string s;
    for (char c : type) s += (std::isalnum(static_cast<unsigned char>(c)) ? c : '_');
    return s;
}

std::string strip_digits(std::string s) {
    while (s.size() > 1 && std::isdigit(static_cast<unsigned char>(s.back()))) s.pop_back();
    return s;
}

double round_pos(double v) { return std::round(v * 10.0) / 10.0; }

Json pos_json(double x, double y) { return Json::array({round_pos(x), round_pos(y)}); }

Vec2 pos_of(const Json& node) {
    auto it = node.find("pos");
    if (it == node.end() || !it->is_array() || it->size() < 2 || !(*it)[0].is_number() || !(*it)[1].is_number())
        return Vec2{0, 0};
    return Vec2{(*it)[0].get<float>(), (*it)[1].get<float>()};
}

const Json* find_node(const Json& nodes, const std::string& id) {
    if (!nodes.is_array()) return nullptr;
    for (const Json& n : nodes)
        if (n.is_object() && n.value("id", std::string()) == id) return &n;
    return nullptr;
}

// The material kind of a document ("mesh" when it does not say).
std::string doc_kind(const Json& doc) {
    auto it = doc.find("kind");
    return it != doc.end() && it->is_string() ? it->get<std::string>() : std::string("mesh");
}

// The node type a graph of `kind` means by `type`: the one of the kind (the output node has one per kind), else any of
// that name (a node of another kind that a file holds: the checks report it, the canvas still draws it).
const GraphNodeType* node_type_of(const std::string& kind, const std::string& type) {
    if (const GraphNodeType* t = find_graph_node_type(type, kind)) return t;
    return find_graph_node_type(type);
}

// The graph a new material starts with: the output node with a few of the fields its kind has, set to a flat colour so
// the canvas and the preview show something at once (a sprite's `color` replaces the colour the engine drew); a post
// pass starts as the picture unchanged.
Json starter_graph(const std::string& kind) {
    if (kind == "sprite")
        return Json::parse(R"({
  "version": 1,
  "nodes": [
    { "id": "out", "type": "output", "pos": [320, 0], "inputs": { "color": [1.0, 0.6, 0.2, 1.0] } }
  ],
  "links": []
})");
    if (kind == "post")  // the picture, unchanged: a pass that does nothing yet, and a node to build on
        return Json::parse(R"({
  "version": 1,
  "nodes": [
    { "id": "scene", "type": "post.scene", "pos": [0, 0] },
    { "id": "out", "type": "output", "pos": [320, 0] }
  ],
  "links": [
    { "from": "scene.rgb", "to": "out.rgb" }
  ]
})");
    if (kind == "light") {  // a light function: a warm flat picture to build on
        const Json warm = Json::object({{"color", Json::array({1.0, 0.85, 0.6})}});
        const Json out =
            Json::object({{"id", "out"}, {"type", "output"}, {"pos", Json::array({320, 0})}, {"inputs", warm}});
        return Json::object({{"version", 1}, {"nodes", Json::array({out})}, {"links", Json::array()}});
    }
    return Json::parse(R"({
  "version": 1,
  "nodes": [
    { "id": "out", "type": "output", "pos": [320, 0], "inputs": { "albedo": [0.8, 0.8, 0.8], "roughness": 0.6 } }
  ],
  "links": []
})");
}

// The shader snippet a new material of `kind` writes: sprite templates name theirs *.fragment.glsl, post ones
// *.post.glsl, light function ones *.light.glsl, mesh ones *.surface.glsl.
std::string snippet_path_for(const std::string& stem, const std::string& kind) {
    const char* ext = kind == "sprite"  ? ".fragment.glsl"
                      : kind == "post"  ? ".post.glsl"
                      : kind == "light" ? ".light.glsl"
                                        : ".surface.glsl";
    return "shaders/" + stem + ext;
}

// Where the command put (create) or found (delete) the entry in the file's order; -1 when it said nothing (an older
// command).
int entry_index(const Json& result) {
    if (!result.is_object()) return -1;
    auto it = result.find("index");
    return it != result.end() && it->is_number_integer() ? int(std::clamp<long long>(it->get<long long>(), -1, 100000))
                                                         : -1;
}

}  // namespace

// The graph without what the generator ignores and a save adds ("version", "editor"): two graphs that differ only there
// are one graph.
bool GraphModel::same_graph(const Json& a, const Json& b) {
    if (!a.is_object() || !b.is_object()) return a == b;
    Json x = a, y = b;
    for (Json* g : {&x, &y}) {
        g->erase("version");
        // Where the canvas was looked at is not the graph; comments and groups are.
        auto editor = g->find("editor");
        if (editor == g->end() || !editor->is_object()) continue;
        editor->erase("view");
        if (editor->empty()) g->erase("editor");
    }
    return x == y;
}

bool graph_file_has_graph(const std::string& projectDir, const std::string& rel) {
    auto abs = resolve_project_path(projectDir, rel);
    if (!abs.ok()) return false;
    std::error_code ec;
    const auto size = stdfs::file_size(*abs, ec);
    if (ec || size > (std::uintmax_t(8) << 20)) return false;
    auto text = fs::read_text(fs::path_to_utf8(*abs));
    if (!text.ok()) return false;
    const Json parsed = Json::parse(*text, nullptr, false);
    return !parsed.is_discarded() && parsed.is_object() && parsed.contains("graph") && parsed["graph"].is_object();
}

int graph_port_class(const std::string& type) {
    if (type == "float") return 0;
    if (type == "vec2") return 1;
    if (type == "vec3") return 2;
    if (type == "vec4") return 3;
    if (type == "texture") return 5;
    return 4;
}

bool graph_ports_may_link(const std::string& from, const std::string& to) {
    if (from == "float" || from == "gen" || from == "param" || to == "gen" || to == "param") return true;
    return from == to;
}

GraphModel::GraphModel(std::string projectDir, GraphCommandFn call)
    : projectDir_(std::move(projectDir)), call_(std::move(call)) {}

std::string GraphModel::title() const {
    const auto slash = rel_.find_last_of('/');
    return slash == std::string::npos ? rel_ : rel_.substr(slash + 1);
}

GraphModel::Stamp GraphModel::stamp() const {
    Stamp s;
    auto abs = resolve_project_path(projectDir_, rel_);
    if (!abs.ok()) return s;
    std::error_code ec;
    const auto t = stdfs::last_write_time(*abs, ec);
    if (!ec) s.time = std::int64_t(t.time_since_epoch().count());
    const auto sz = stdfs::file_size(*abs, ec);
    if (!ec) s.size = sz;
    if (!ec && sz <= (1u << 20)) {
        // A file written within the last second may be written again inside the same file-time step: tell by content.
        // So is an older one whose stored stamp has a hash (its time and size still match): poll_external drops that
        // hash once it has been compared, so a file is read for this once, not at every poll.
        const auto age = stdfs::file_time_type::clock::now() - t;
        s.settled = age >= std::chrono::seconds(1);
        const bool sameAsStored = s.time == stamp_.time && s.size == stamp_.size && stamp_.hash != 0;
        if (!s.settled || sameAsStored) {
            auto text = fs::read_text(fs::path_to_utf8(*abs));
            if (text.ok()) {
                std::uint64_t h = 1469598103934665603ull;
                for (const unsigned char c : *text) h = (h ^ c) * 1099511628211ull;
                s.hash = h | 1;  // never 0
            }
        }
    }
    return s;
}

// ------------------------------------------------------------------------------------------------------- document --
bool GraphModel::load_from_disk(bool startGraph) {
    auto abs = resolve_project_path(projectDir_, rel_);
    if (!abs.ok()) {
        error_ = toolui::literal_text(abs.error().message);
        return false;
    }
    auto text = fs::read_text(fs::path_to_utf8(*abs));
    if (!text.ok()) {
        error_ =
            toolui::Text("editor.graph_model.say.cannotRead"_k, Json{{"rel", rel_}, {"why", text.error().message}});
        return false;
    }
    Json parsed;
    try {
        parsed = Json::parse(*text);
    } catch (const std::exception& e) {
        error_ = toolui::Text("editor.graph_model.say.isNotValidJsonFixThe"_k, Json{{"rel", rel_}, {"e", e.what()}});
        return false;
    }
    if (!parsed.is_object()) {
        error_ = toolui::Text("editor.graph_model.say.isNotAMaterialAJson"_k, Json{{"rel", rel_}});
        return false;
    }
    // Everything is checked on locals first: a file that cannot be shown leaves the document that is open untouched.
    Json newGraph;
    Json newSaved;
    auto g = parsed.find("graph");
    if (g != parsed.end() && g->is_object()) {
        newGraph = *g;
        newSaved = *g;
        auto n = newGraph.find("nodes");
        if (n == newGraph.end() || !n->is_array()) {
            error_ = toolui::Text("editor.graph_model.say.hasAGraphWithNoNodes"_k, Json{{"rel", rel_}});
            return false;
        }
    } else if (startGraph) {
        newGraph = starter_graph(doc_kind(parsed));
        parsed["graph"] = newGraph;
    } else {
        error_ = toolui::Text("editor.graph_model.say.hasNoGraphItsShaderIs"_k, Json{{"rel", rel_}});
        return false;
    }
    doc_ = std::move(parsed);
    graph_ = std::move(newGraph);
    savedGraph_ = std::move(newSaved);
    ++savedRevision_;
    stamp_ = stamp();
    conflict_ = false;
    view_ = View{};
    if (graph_.contains("editor") && graph_["editor"].is_object() && graph_["editor"].contains("view") &&
        graph_["editor"]["view"].is_object()) {
        const Json& v = graph_["editor"]["view"];
        auto num = [&](const char* k, float lo, float hi, float d) {
            return v.contains(k) && v[k].is_number() ? std::clamp(v[k].get<float>(), lo, hi) : d;
        };
        view_.zoom = num("zoom", 0.1f, 4.0f, 1.0f);
        view_.panX = num("panX", -1e6f, 1e6f, 0.0f);
        view_.panY = num("panY", -1e6f, 1e6f, 0.0f);
        view_.known = true;
    }
    return true;
}

bool GraphModel::open(const std::string& rel, bool startGraph) {
    if (!ends_with(to_lower(rel), ".material.json")) {
        error_ = toolui::Text("editor.graph_model.say.isNotAMaterialMaterialJson"_k, Json{{"rel", rel}});
        return false;
    }
    auto abs = resolve_project_path(projectDir_, rel);
    std::error_code ec;
    if (!abs.ok() || !stdfs::is_regular_file(*abs, ec)) {
        error_ = toolui::Text("editor.graph_model.say.doesNotExistInTheProject"_k, Json{{"rel", rel}});
        return false;
    }
    if (is_open() && rel == rel_)
        return true;  // already the open document: its edits stay (reload() reads the file again)
    const std::string before = rel_;
    rel_ = rel;
    error_ = {};
    if (!load_from_disk(startGraph)) {
        rel_ = before;  // load_from_disk changed nothing else: the document that was open (and its edits) stays
        return false;
    }
    status_ = {};
    selected_.clear();
    gesture_ = false;
    snippetState_ = "unchecked";
    ++revision_;
    ++contentRevision_;
    refresh_snippet_state();
    return true;
}

GraphEditOutcome GraphModel::create(const std::string& rel, const std::string& kind) {
    GraphEditOutcome out;
    const std::vector<std::string>& kinds = graph_supported_kinds();
    if (std::find(kinds.begin(), kinds.end(), kind) == kinds.end())
        return fail(toolui::Text("editor.graph_model.say.nodeGraphsAreMadeForMaterials"_k,
                                 Json{{"kinds", join(kinds, ", ")}, {"kind", kind}}));
    if (!ends_with(to_lower(rel), ".material.json"))
        return fail(toolui::Text("editor.graph_model.say.mustEndInMaterialJson"_k, Json{{"rel", rel}}));
    auto abs = resolve_project_path(projectDir_, rel);
    if (!abs.ok()) return fail(toolui::literal_text(abs.error().message));
    if (!call_) return fail(toolui::Text("editor.graph_model.say.theGraphPanelHasNoCommand"_k));
    const stdfs::path file = *abs;
    const toolui::Text already =
        toolui::Text("editor.graph_model.say.alreadyExistsOpenItInsteadOr"_k, Json{{"rel", rel}});
    std::error_code ec;
    if (stdfs::exists(file, ec)) return fail(already);
    std::string stem = fs::path_to_utf8(file.filename());
    stem = stem.substr(0, stem.size() - std::string(".material.json").size());
    for (auto it = strayTmp_.begin(); it != strayTmp_.end();) {  // what an earlier create could not remove
        std::error_code gone;
        stdfs::remove(fs::path_from_utf8(*it), gone);
        it = gone ? std::next(it) : strayTmp_.erase(it);
    }
    Json doc = Json::object();
    doc["format"] = kMaterialFormat;
    doc["doc"] = "A material made of nodes: edit it in the Graph panel (Panels > Graph).";
    if (kind != "mesh") doc["kind"] = kind;
    doc["shader"] = snippet_path_for(stem, kind);
    Json graph = starter_graph(kind);
    graph["version"] = kGraphVersion;
    // The snippet the generator will write: noted before, so a failure removes only what this call made. A file of that
    // name is somebody's (a hand-written snippet): the generator would refuse to replace it, so say so before anything
    // is written.
    bool snippetExisted = true;
    stdfs::path snippetFile;
    if (auto sn = resolve_project_path(projectDir_, doc["shader"].get<std::string>()); sn.ok()) {
        snippetFile = *sn;
        snippetExisted = stdfs::exists(snippetFile, ec);
        if (snippetExisted && !stdfs::is_directory(snippetFile, ec))
            return fail(toolui::Text("editor.graph_model.say.alreadyExistsAShaderSnippetWritten"_k,
                                     Json{{"doc", doc["shader"].get<std::string>()}}));
    }
    // Published whole and never over a file: the text goes to a sibling first, then a hard link gives it its name,
    // which fails when the name is taken (even by a file another process made since the check above). A volume without
    // hard links falls back to a look and a rename.
    stdfs::path tmp = file;
    tmp += ".new.tmp";
    if (auto w = fs::write_text(fs::path_to_utf8(tmp), doc.dump(2) + "\n"); !w.ok())
        return fail(toolui::Text("editor.graph_model.say.cannotWrite"_k,
                                 Json{{"rel", rel}, {"why", w.error().message}, {"hint", w.error().hint}}));
    std::error_code link;
    stdfs::create_hard_link(tmp, file, link);
    if (link && link != std::errc::file_exists) {
        link.clear();
        if (stdfs::exists(file, ec))
            link = std::make_error_code(std::errc::file_exists);
        else
            stdfs::rename(tmp, file, link);
    }
    std::error_code rm;
    stdfs::remove(tmp, rm);
    if (!link) fs::note_write(file);
    toolui::Text strayNote;  // said on every way out from here: the file stays until it is removed by hand
    if (rm && stdfs::exists(tmp, ec)) {
        // a file open elsewhere (a virus scanner on Windows): the retry is real at the next create(), which removes
        // what is in strayTmp_ first; this one only says so
        strayTmp_.push_back(fs::path_to_utf8(tmp));
        strayNote = toolui::Text("editor.graph_model.say.theTemporaryFileCouldNotBe"_k,
                                 Json{{"tmp", fs::path_to_utf8(tmp)}, {"why", rm.message()}});
    }
    if (link)
        return fail(two_sentences(
            link == std::errc::file_exists
                ? already
                : toolui::Text("editor.graph_model.say.cannotWrite2"_k, Json{{"rel", rel}, {"why", link.message()}}),
            strayNote));
    auto undo_files = [&] {
        std::error_code e;
        stdfs::remove(file, e);
        if (!snippetExisted && !snippetFile.empty()) stdfs::remove(snippetFile, e);
    };
    const CommandResult made = call_("material.graph.generate", Json::object({{"material", rel}, {"graph", graph}}));
    if (!made.ok) {
        undo_files();
        return fail(two_sentences(toolui::Text("editor.graph_model.say.cannotWriteTheShaderSnippetOf"_k,
                                               Json{{"rel", rel}, {"error", command_error_text(made.error)}}),
                                  strayNote));
    }
    if (!open(rel)) {  // (the document that was open stays: open changes nothing when it fails)
        const toolui::Text why = error_;
        undo_files();
        return fail(two_sentences(why, strayNote));
    }
    status_ = toolui::Text("editor.graph_model.say.madeAndItsSnippet"_k, Json{{"rel", rel}});
    for (auto it = strayTmp_.begin(); it != strayTmp_.end();) {
        std::error_code gone;
        stdfs::remove(fs::path_from_utf8(*it), gone);
        if (!gone) {
            it = strayTmp_.erase(it);
        } else {
            status_ = two_sentences(status_, toolui::Text("editor.graph_model.say.theTemporaryFileCouldNotBe2"_k,
                                                          Json{{"it", *it}, {"why", gone.message()}}));
            ++it;
        }
    }
    return out;
}

std::string GraphModel::new_material_name(const std::string& kind) const {
    const std::string base = kind == "mesh" ? "graph" : kind + "_graph";
    for (int i = 1; i < 1000; ++i) {
        const std::string stem = i == 1 ? base : base + std::to_string(i);
        const std::string rel = "assets/materials/" + stem + ".material.json";
        std::error_code ec;
        bool taken = false;
        for (const std::string& r : {rel, snippet_path_for(stem, kind)}) {
            auto abs = resolve_project_path(projectDir_, r);
            taken = taken || (abs.ok() && stdfs::exists(*abs, ec));
        }
        if (!taken) return rel;
    }
    return std::string();
}

void GraphModel::close() {
    rel_.clear();
    doc_ = Json();
    graph_ = Json();
    savedGraph_ = Json();
    ++savedRevision_;
    error_ = {};
    selected_.clear();
    gesture_ = false;
    conflict_ = false;
    snippetState_ = "unchecked";
    ++revision_;
    ++contentRevision_;
}

bool GraphModel::dirty() const { return is_open() && (savedGraph_.is_null() || !same_graph(graph_, savedGraph_)); }

Json GraphModel::saved_material_json() const {
    if (!has_saved()) return Json();
    Json d = doc_;
    d["graph"] = savedGraph_;
    return d;
}

Json GraphModel::current_param_default(const std::string& name) const {
    if (!is_open()) return Json();
    auto params = doc_.find("params");
    if (params != doc_.end() && params->is_object()) {
        auto p = params->find(name);
        if (p != params->end() && p->is_object()) {
            auto d = p->find("default");
            if (d != p->end() && !d->is_null()) return *d;
        }
    }
    for (const MaterialParam& p : report().material.params)
        if (p.name == name) return p.defaultValue;  // a param with no "default" in the file: the parsed one (zeros)
    return Json();
}

toolui::Text GraphModel::write_param_default(const std::string& name, const Json& value, Json* previous,
                                             bool* written) {
    if (!call_) return toolui::Text("editor.graph_model.say.theGraphPanelHasNoCommand"_k);
    const bool externalPending =
        external_pending();  // an outside change the poll has not seen yet must stay visible to it
    const CommandResult r =
        call_("material.param.set_default", Json::object({{"material", rel_}, {"param", name}, {"value", value}}));
    if (!r.ok) return toolui::literal_text(command_error_text(r.error));
    if (written) *written = r.result.is_object() && r.result.value("written", false);
    if (previous) *previous = r.result.is_object() ? r.result.value("previous", Json()) : Json();
    if (previous && previous->is_null()) *previous = current_param_default(name);
    if (!doc_["params"].is_object() || !doc_["params"][name].is_object()) return {};
    doc_["params"][name]["default"] = value;
    if (!externalPending) stamp_ = stamp();  // the file changed by our own hand: not an external edit
    ++revision_;
    ++contentRevision_;
    ++savedRevision_;
    return {};
}

GraphEditOutcome GraphModel::set_param_default(const std::string& name, const Json& value) {
    if (!is_open()) return fail(toolui::Text("editor.graph_model.say.noMaterialIsOpenInThe"_k));
    Json previous;
    bool written = false;
    const toolui::Text err = write_param_default(name, value, &previous, &written);
    if (!err.empty()) return fail(err);
    GraphEditOutcome out;
    if (!written) return out;  // already the default: nothing was written
    if (!gesture_) {
        GraphStep s;
        s.id = nextStep_++;
        s.rel = rel_;
        s.label = toolui::Text("editor.graph_model.say.setDefaultOf"_k, Json{{"name", name}});
        s.param = name;
        s.beforeValue = previous;
        s.afterValue = value;
        out.step = s.id;
        steps_[s.id] = std::move(s);
    }
    status_ = {};
    return out;
}

// ------------------------------------------------------------------------------------------ params and textures --
std::vector<std::string> GraphModel::entry_readers(bool texture, const std::string& name) const {
    std::vector<std::string> ids;
    const char* key = texture ? "texture" : "param";
    if (!graph_.is_object() || !nodes().is_array()) return ids;
    const std::string kind = doc_kind(doc_);
    for (const Json& n : nodes()) {
        if (!n.is_object()) continue;
        const GraphNodeType* t = node_type_of(kind, n.value("type", std::string()));
        if (t && t->ref == key && n.value(key, std::string()) == name) ids.push_back(n.value("id", std::string()));
    }
    return ids;
}

// The file was changed by one of the material.param.* / material.texture.* commands: take its params, textures and what
// they changed in the graph (`newGraph`, the in-memory graph the command followed) as the editor's own document.
void GraphModel::take_entries_from_file(const Json* newGraph, bool externalPending) {
    auto abs = resolve_project_path(projectDir_, rel_);
    const Stamp before = stamp();
    if (abs.ok()) {
        auto text = fs::read_text(fs::path_to_utf8(*abs));
        const Json parsed = text.ok() ? Json::parse(*text, nullptr, false) : Json();
        if (parsed.is_object()) {
            for (const char* key : {"params", "textures", "graphHash"}) {
                auto it = parsed.find(key);
                if (it != parsed.end())
                    doc_[key] = *it;
                else
                    doc_.erase(key);
            }
            auto g = parsed.find("graph");
            if (g != parsed.end() && g->is_object() && !savedGraph_.is_null()) savedGraph_ = *g;
        }
    }
    if (newGraph) graph_ = *newGraph;
    // The file changed by our own hand: not an external edit. The stamp is the one of the file as it was when it was
    // read here (the same before and after the read); a file written by someone else in between, or before our command,
    // keeps its old stamp and the next poll reports it.
    const Stamp after = stamp();
    if (!externalPending && before == after) stamp_ = after;
    ++savedRevision_;
    touch();
    refresh_snippet_state();
}

toolui::Text GraphModel::run_entry_command(const std::string& op, bool texture, const Json& args, Json* result,
                                           std::vector<std::string>* readers) {
    if (!call_) return toolui::Text("editor.graph_model.say.theGraphPanelHasNoCommand"_k);
    lastNote_ = {};
    const bool externalPending = external_pending();
    Json a = args;
    a["material"] = rel_;
    if (op != "create" && graph_.is_object()) a["graph"] = graph_;
    const CommandResult r = call_(std::string("material.") + (texture ? "texture." : "param.") + op, a);
    if (!r.ok) {
        if (readers && r.error.is_object() && r.error.contains("data") && r.error["data"].is_object() &&
            r.error["data"].contains("nodes") && r.error["data"]["nodes"].is_array())
            for (const Json& id : r.error["data"]["nodes"])
                if (id.is_string()) readers->push_back(id.get<std::string>());
        return toolui::literal_text(command_error_text(r.error));
    }
    if (result) *result = r.result;
    const Json* newGraph = r.result.is_object() && r.result.contains("graph") && r.result["graph"].is_object()
                               ? &r.result["graph"]
                               : nullptr;
    take_entries_from_file(newGraph, externalPending);
    // What the command says besides "done": the snippet it had to write again and could not, and the snippets that
    // still use the old name.
    if (r.result.is_object()) {
        toolui::Text note;
        auto add = [&](const toolui::Text& text) { note = two_sentences(note, text); };
        auto sn = r.result.find("snippet");
        if (sn != r.result.end() && sn->is_object()) {
            const std::string err = sn->value("error", std::string());
            if (!err.empty())
                add(toolui::Text("editor.graph_model.say.theShaderSnippetWasNotWritten"_k,
                                 Json{{"err", std::string(trim(err))}}));
        }
        auto w = r.result.find("warnings");
        if (w != r.result.end() && w->is_array())
            for (const Json& item : *w)
                if (item.is_object()) {
                    std::string text = item.value("message", std::string());
                    const std::string hintText = item.value("hint", std::string());
                    if (!hintText.empty()) text += (text.empty() || text.back() == '.' ? " " : ". ") + hintText;
                    add(toolui::literal_text(text));
                }
        lastNote_ = note;
    }
    return {};
}

GraphEditOutcome GraphModel::add_entry(bool texture, const std::string& name, const Json& spec) {
    if (!is_open()) return fail(toolui::Text("editor.graph_model.say.noMaterialIsOpenInThe"_k));
    if (gesture_) return fail(toolui::Text("editor.graph_model.say.finishTheDragFirst"_k));
    Json args = spec.is_object() ? spec : Json::object();
    args["name"] = name;
    Json result;
    const toolui::Text err = run_entry_command("create", texture, args, &result, nullptr);
    if (!err.empty()) return fail(err);
    GraphStep s;
    s.id = nextStep_++;
    s.rel = rel_;
    s.label = texture ? toolui::Text("editor.graph_model.say.addTexture"_k, Json{{"name", name}})
                      : toolui::Text("editor.graph_model.say.addParam"_k, Json{{"name", name}});
    s.op = "create";
    s.texture = texture;
    s.name = name;
    s.entry = result.is_object() ? result.value("entry", Json()) : Json();
    s.index = entry_index(result);
    GraphEditOutcome out;
    out.step = s.id;
    out.note = lastNote_;
    steps_[s.id] = std::move(s);
    status_ = lastNote_;
    return out;
}

GraphEditOutcome GraphModel::rename_entry(bool texture, const std::string& name, const std::string& newName) {
    if (!is_open()) return fail(toolui::Text("editor.graph_model.say.noMaterialIsOpenInThe"_k));
    if (gesture_) return fail(toolui::Text("editor.graph_model.say.finishTheDragFirst"_k));
    if (name == newName) return GraphEditOutcome{};
    const toolui::Text err =
        run_entry_command("rename", texture, Json::object({{"name", name}, {"newName", newName}}), nullptr, nullptr);
    if (!err.empty()) return fail(err);
    GraphStep s;
    s.id = nextStep_++;
    s.rel = rel_;
    s.label = texture ? toolui::Text("editor.graph_model.say.renameTexture"_k, Json{{"name", name}, {"to", newName}})
                      : toolui::Text("editor.graph_model.say.renameParam"_k, Json{{"name", name}, {"to", newName}});
    s.op = "rename";
    s.texture = texture;
    s.name = name;
    s.newName = newName;
    GraphEditOutcome out;
    out.step = s.id;
    out.note = lastNote_;
    steps_[s.id] = std::move(s);
    status_ = lastNote_;
    return out;
}

GraphEditOutcome GraphModel::delete_entry(bool texture, const std::string& name) {
    if (!is_open()) return fail(toolui::Text("editor.graph_model.say.noMaterialIsOpenInThe"_k));
    if (gesture_) return fail(toolui::Text("editor.graph_model.say.finishTheDragFirst"_k));
    Json result;
    std::vector<std::string> readers;
    const toolui::Text err = run_entry_command("delete", texture, Json::object({{"name", name}}), &result, &readers);
    if (!err.empty()) {
        GraphEditOutcome out = fail(err);
        out.nodes = readers;
        return out;
    }
    GraphStep s;
    s.id = nextStep_++;
    s.rel = rel_;
    s.label = texture ? toolui::Text("editor.graph_model.say.deleteTexture"_k, Json{{"name", name}})
                      : toolui::Text("editor.graph_model.say.deleteParam"_k, Json{{"name", name}});
    s.op = "delete";
    s.texture = texture;
    s.name = name;
    s.entry = result.is_object() ? result.value("entry", Json()) : Json();
    s.index = entry_index(result);
    GraphEditOutcome out;
    out.step = s.id;
    out.note = lastNote_;
    steps_[s.id] = std::move(s);
    status_ = lastNote_;
    return out;
}

toolui::Text GraphModel::apply_entry_step(const GraphStep& s, bool forward) {
    const toolui::Text what = s.texture ? toolui::Text("editor.graph_model.say.textureNamed"_k, Json{{"name", s.name}})
                                        : toolui::Text("editor.graph_model.say.paramNamed"_k, Json{{"name", s.name}});
    // a create is a delete backwards, a delete a create backwards, a rename swaps its names
    std::string op = s.op;
    if (!forward) op = s.op == "create" ? "delete" : s.op == "delete" ? "create" : "rename";
    Json args = Json::object();
    if (op == "create") {
        args = s.entry.is_object() ? s.entry : Json::object();
        args["name"] = s.name;
        if (s.index >= 0) args["index"] = s.index;  // the place it had: the undo of a delete, the redo of a create
    } else if (op == "delete") {
        args["name"] = s.name;
    } else {
        args["name"] = forward ? s.name : s.newName;
        args["newName"] = forward ? s.newName : s.name;
    }
    const toolui::Text err = run_entry_command(op, s.texture, args, nullptr, nullptr);
    if (!err.empty())
        return toolui::Text("editor.graph_model.say.theEditOfCannotBeApplied"_k, Json{{"what", what}, {"err", err}});
    return {};
}

void GraphModel::touch() {
    doc_["graph"] = graph_;
    ++revision_;
    ++contentRevision_;
    for (auto it = selected_.begin(); it != selected_.end();)
        it = find_node(graph_["nodes"], *it) ? std::next(it) : selected_.erase(it);
}

const MaterialGraphReport& GraphModel::report() const {
    // A drag changes the document every frame: the check waits for the gesture to end (begin_gesture made the report
    // current first).
    if (gesture_ && is_open() && reportRevision_ != 0) return report_;
    if (reportRevision_ != revision_) {
        reportRevision_ = revision_;
        ++reportRuns_;
        report_ = is_open() ? check_material_document(doc_, projectDir_, rel_) : MaterialGraphReport{};
    }
    return report_;
}

int GraphModel::node_count() const { return graph_.is_object() && nodes().is_array() ? int(nodes().size()) : 0; }
int GraphModel::link_count() const {
    return graph_.is_object() && graph_.contains("links") && graph_["links"].is_array() ? int(graph_["links"].size())
                                                                                        : 0;
}

int GraphModel::node_index(const std::string& id) const {
    for (int i = 0; i < node_count(); ++i)
        if (nodes()[i].is_object() && nodes()[i].value("id", std::string()) == id) return i;
    return -1;
}

std::string GraphModel::node_id(int index) const {
    return index >= 0 && index < node_count() ? nodes()[index].value("id", std::string()) : std::string();
}

const GraphNodeType* GraphModel::node_type(const std::string& id) const {
    const int i = node_index(id);
    return i < 0 ? nullptr : node_type_of(doc_kind(doc_), nodes()[i].value("type", std::string()));
}

Vec2 GraphModel::position_of(const Json& node) { return node.is_object() ? pos_of(node) : Vec2{0, 0}; }

Vec2 GraphModel::node_pos(const std::string& id) const {
    const int i = node_index(id);
    return i < 0 ? Vec2{0, 0} : pos_of(nodes()[i]);
}

std::vector<GraphIssue> GraphModel::node_issues(const std::string& id) const {
    std::vector<GraphIssue> out;
    const int index = node_index(id);
    if (index < 0) return out;
    const MaterialGraphReport& r = report();
    for (const MaterialIssue& e : r.errors)
        if (pointer_index(e.pointer, "/graph/nodes/") == index) out.push_back({false, e});
    for (const MaterialIssue& w : r.warnings)
        if (pointer_index(w.pointer, "/graph/nodes/") == index) out.push_back({true, w});
    return out;
}

std::vector<GraphIssue> GraphModel::link_issues(int index) const {
    std::vector<GraphIssue> out;
    const MaterialGraphReport& r = report();
    for (const MaterialIssue& e : r.errors)
        if (pointer_index(e.pointer, "/graph/links/") == index) out.push_back({false, e});
    for (const MaterialIssue& w : r.warnings)
        if (pointer_index(w.pointer, "/graph/links/") == index) out.push_back({true, w});
    return out;
}

std::vector<GraphIssue> GraphModel::graph_issues() const {
    std::vector<GraphIssue> out;
    const MaterialGraphReport& r = report();
    auto belongs = [](const MaterialIssue& i) {
        return pointer_index(i.pointer, "/graph/nodes/") >= 0 || pointer_index(i.pointer, "/graph/links/") >= 0;
    };
    for (const MaterialIssue& e : r.errors)
        if (!belongs(e)) out.push_back({false, e});
    for (const MaterialIssue& w : r.warnings)
        if (!belongs(w)) out.push_back({true, w});
    return out;
}

Json GraphModel::input_value(const std::string& id, const std::string& port) const {
    const int i = node_index(id);
    if (i < 0) return Json();
    auto in = nodes()[i].find("inputs");
    if (in == nodes()[i].end() || !in->is_object()) return Json();
    auto v = in->find(port);
    return v == in->end() ? Json() : *v;
}

int GraphModel::link_index_into(const std::string& id, const std::string& port) const {
    if (!graph_.contains("links") || !graph_["links"].is_array()) return -1;
    const std::string to = link_end(id, port);
    for (int i = 0; i < int(graph_["links"].size()); ++i)
        if (graph_["links"][i].is_object() && graph_["links"][i].value("to", std::string()) == to) return i;
    return -1;
}

GraphPortId GraphModel::link_source(const std::string& id, const std::string& port) const {
    const int li = link_index_into(id, port);
    GraphPortId out;
    if (li < 0) return out;
    std::string n, p;
    if (!split_end(graph_["links"][li].value("from", std::string()), n, p)) return out;
    out.node = n;
    out.port = p;
    out.output = true;
    return out;
}

void GraphModel::set_view(float zoom, float panX, float panY) {
    view_.zoom = std::clamp(zoom, 0.1f, 4.0f);
    view_.panX = std::clamp(panX, -1e6f, 1e6f);
    view_.panY = std::clamp(panY, -1e6f, 1e6f);
    view_.known = true;
}

// ---------------------------------------------------------------------------------------------------- selection --
void GraphModel::select(const std::string& id, bool additive) {
    if (node_index(id) < 0) return;
    if (!additive) selected_.clear();
    selected_.insert(id);
}
void GraphModel::select_only(const std::set<std::string>& ids) {
    selected_.clear();
    for (const std::string& id : ids)
        if (node_index(id) >= 0) selected_.insert(id);
}
void GraphModel::deselect(const std::string& id) { selected_.erase(id); }
void GraphModel::select_all() {
    selected_.clear();
    for (int i = 0; i < node_count(); ++i) selected_.insert(node_id(i));
}

// -------------------------------------------------------------------------------------------------------- edits --
GraphEditOutcome GraphModel::fail(const toolui::Text& message) const {
    GraphEditOutcome out;
    out.ok = false;
    out.error = message;
    return out;
}

GraphEditOutcome GraphModel::commit(Json next, const toolui::Text& label, bool strict) {
    if (!is_open()) return fail(toolui::Text("editor.graph_model.say.noMaterialIsOpenInThe"_k));
    if (next == graph_) return GraphEditOutcome{};
    MaterialGraphReport after;
    if (strict) {
        Json doc = doc_;
        doc["graph"] = next;
        after = check_material_document(doc, projectDir_, rel_);
        std::multiset<std::string> had;
        for (const MaterialIssue& e : report().errors) had.insert(e.message);
        for (const MaterialIssue& e : after.errors) {
            auto it = had.find(e.message);
            if (it != had.end()) {
                had.erase(it);
                continue;
            }
            return fail(toolui::literal_text(e.message + (e.hint.empty() ? std::string() : " " + e.hint)));
        }
    }
    GraphEditOutcome out;
    const Json before = graph_;
    graph_ = std::move(next);
    touch();
    if (!gesture_) {
        // The graph just checked is the graph now: it is not checked a second time.
        if (strict) {
            report_ = std::move(after);
            reportRevision_ = revision_;
            ++reportRuns_;
        }
        GraphStep s;
        s.id = nextStep_++;
        s.rel = rel_;
        s.label = label;
        s.before = before;
        s.after = graph_;
        out.step = s.id;
        steps_[s.id] = std::move(s);
    }
    status_ = {};
    return out;
}

std::string GraphModel::unique_id(const Json& list, const std::string& base) {
    const std::string stem = strip_digits(base.empty() ? std::string("node") : base);
    if (!find_node(list, stem)) return stem;
    for (int n = 2; n < 100000; ++n) {
        const std::string id = stem + std::to_string(n);
        if (!find_node(list, id)) return id;
    }
    return stem + "_x";
}

GraphEditOutcome GraphModel::add_node(const std::string& type, Vec2 pos, const std::string& ref) {
    const std::string kind = doc_kind(doc_);
    const GraphNodeType* t = find_graph_node_type(type, kind);
    if (!t) {
        if (const GraphNodeType* other =
                find_graph_node_type(type)) {  // a node of another kind (a 3D node in a sprite graph...)
            toolui::Text why =
                toolui::Text("editor.graph_model.say.theNodeDoesNotWorkIn"_k, Json{{"type", type}, {"kind", kind}});
            for (const auto& [k, text] : other->instead)
                if (k == kind) why = two_sentences(why, toolui::literal_text(text));
            return fail(why);
        }
        return fail(toolui::Text("editor.graph_model.say.thereIsNoNodeTypePick"_k, Json{{"type", type}}));
    }
    if (type == kGraphOutputNode) {
        for (const Json& n : nodes())
            if (n.is_object() && n.value("type", std::string()) == kGraphOutputNode)
                return fail(toolui::Text("editor.graph_model.say.theGraphHasAnOutputNode"_k));
    }
    Json next = graph_;
    if (!next["nodes"].is_array()) next["nodes"] = Json::array();
    Json node = Json::object();
    node["id"] = unique_id(next["nodes"], base_id(type));
    node["type"] = type;
    node["pos"] = pos_json(pos.x, pos.y);
    if (t->ref == "param" || t->ref == "texture") {
        std::string name = ref;
        const MaterialGraphReport& r = report();
        if (name.empty()) {
            if (t->ref == "param") {
                for (const MaterialParam& p : r.material.params)
                    if (!p.implicit) {
                        name = p.name;
                        break;
                    }
            } else if (!r.material.textures.empty()) {
                name = r.material.textures.front().name;
            }
        }
        if (!name.empty()) node[t->ref] = name;
    }
    const std::string id = node["id"];
    next["nodes"].push_back(node);
    GraphEditOutcome out =
        commit(std::move(next), toolui::Text("editor.graph_model.say.addNode"_k, Json{{"type", type}}), false);
    if (out.ok) {
        out.id = id;
        select(id);
    }
    return out;
}

GraphEditOutcome GraphModel::remove_nodes(const std::set<std::string>& ids, const std::set<std::string>& groupIds) {
    if (ids.empty() && groupIds.empty()) return fail(toolui::Text("editor.graph_model.say.nothingIsSelected"_k));
    Json next = graph_;
    Json keptNodes = Json::array();
    bool outputKept = false;
    int removed = 0;
    for (const Json& n : next["nodes"]) {
        const std::string id = n.value("id", std::string());
        if (ids.count(id) && n.value("type", std::string()) == kGraphOutputNode) {
            outputKept = true;
            keptNodes.push_back(n);
        } else if (ids.count(id)) {
            ++removed;
        } else {
            keptNodes.push_back(n);
        }
    }
    int removedGroups = 0;
    if (!groupIds.empty() && !groups().empty()) {
        Json& list = groups_of(next);
        for (auto it = list.begin(); it != list.end();) {
            const bool gone = it->is_object() && it->contains("id") && (*it)["id"].is_string() &&
                              groupIds.count((*it)["id"].get<std::string>()) > 0;
            if (gone) {
                it = list.erase(it);
                ++removedGroups;
            } else {
                ++it;
            }
        }
    }
    if (removed == 0 && removedGroups == 0)
        return fail(outputKept ? toolui::Text("editor.graph_model.say.theOutputNodeStaysEveryGraph"_k)
                               : toolui::Text("editor.graph_model.say.nothingToRemove"_k));
    next["nodes"] = keptNodes;
    Json keptLinks = Json::array();
    if (next.contains("links") && next["links"].is_array())
        for (const Json& l : next["links"]) {
            std::string n1, p1, n2, p2;
            const bool a = split_end(l.value("from", std::string()), n1, p1);
            const bool b = split_end(l.value("to", std::string()), n2, p2);
            if ((a && ids.count(n1) && find_node(keptNodes, n1) == nullptr) ||
                (b && ids.count(n2) && find_node(keptNodes, n2) == nullptr))
                continue;
            keptLinks.push_back(l);
        }
    next["links"] = keptLinks;
    return commit(std::move(next),
                  removed == 1 ? toolui::Text("editor.graph_model.say.deleteNode"_k)
                               : toolui::Text("editor.graph_model.say.deleteNodes"_k),
                  false);
}

GraphEditOutcome GraphModel::move_nodes(const std::set<std::string>& ids, float dx, float dy) {
    if (ids.empty() || (dx == 0.0f && dy == 0.0f)) return GraphEditOutcome{};
    Json next = graph_;
    for (Json& n : next["nodes"]) {
        if (!ids.count(n.value("id", std::string()))) continue;
        const Vec2 p = pos_of(n);
        n["pos"] = pos_json(double(p.x) + dx, double(p.y) + dy);
    }
    return commit(std::move(next),
                  ids.size() == 1 ? toolui::Text("editor.graph_model.say.moveNode"_k)
                                  : toolui::Text("editor.graph_model.say.moveNodes"_k),
                  false);
}

GraphEditOutcome GraphModel::connect(const std::string& from, const std::string& to) {
    std::string fn, fp, tn, tp;
    if (!split_end(from, fn, fp) || !split_end(to, tn, tp))
        return fail(toolui::Text("editor.graph_model.say.aLinkJoinsNodeOutputTo"_k, Json{{"from", from}, {"to", to}}));
    const GraphNodeType* ft = node_type(fn);
    const GraphNodeType* tt = node_type(tn);
    if (!ft) return fail(toolui::Text("editor.graph_model.say.thereIsNoNodeInThe"_k, Json{{"fn", fn}}));
    if (!tt) return fail(toolui::Text("editor.graph_model.say.thereIsNoNodeInThe2"_k, Json{{"tn", tn}}));
    if (fn == tn) return fail(toolui::Text("editor.graph_model.say.aNodeCannotBeLinkedTo"_k));
    const GraphPort* out = nullptr;
    const GraphPort* in = nullptr;
    for (const GraphPort& p : ft->outputs)
        if (p.name == fp) out = &p;
    for (const GraphPort& p : tt->inputs)
        if (p.name == tp) in = &p;
    if (!out)
        return fail(
            toolui::Text("editor.graph_model.say.nodeHasNoOutput"_k, Json{{"fn", fn}, {"type", ft->type}, {"fp", fp}}));
    if (!in)
        return fail(
            toolui::Text("editor.graph_model.say.nodeHasNoInput"_k, Json{{"tn", tn}, {"type", tt->type}, {"tp", tp}}));
    // The same link again (a drag that ends on the input it came from) changes nothing: no undo step.
    if (const int li = link_index_into(tn, tp); li >= 0 && graph_["links"][li].value("from", std::string()) == from)
        return GraphEditOutcome{};
    Json next = graph_;
    Json links = Json::array();
    if (next.contains("links") && next["links"].is_array())
        for (const Json& l : next["links"])
            if (l.value("to", std::string()) != to) links.push_back(l);
    links.push_back(Json::object({{"from", from}, {"to", to}}));
    next["links"] = links;
    return commit(std::move(next), toolui::Text("editor.graph_model.say.linkTo"_k, Json{{"from", from}, {"to", to}}),
                  true);
}

GraphEditOutcome GraphModel::disconnect(const std::string& to) {
    std::string n, p;
    if (!split_end(to, n, p)) return fail(toolui::Text("editor.graph_model.say.nameTheInputAsNodeInput"_k));
    const int li = link_index_into(n, p);
    if (li < 0) return fail(toolui::Text("editor.graph_model.say.nothingIsLinkedInto"_k, Json{{"to", to}}));
    return remove_link(li);
}

GraphEditOutcome GraphModel::remove_link(int index) {
    if (index < 0 || index >= link_count())
        return fail(toolui::Text("editor.graph_model.say.thereIsNoLink"_k, Json{{"index", index}}));
    Json next = graph_;
    next["links"].erase(next["links"].begin() + index);
    return commit(std::move(next), toolui::Text("editor.graph_model.say.cutLink"_k), false);
}

GraphEditOutcome GraphModel::set_input(const std::string& id, const std::string& port, const Json& value) {
    const int i = node_index(id);
    if (i < 0) return fail(toolui::Text("editor.graph_model.say.thereIsNoNodeInThe3"_k, Json{{"id", id}}));
    const GraphNodeType* t = node_type(id);
    if (!t) return fail(toolui::Text("editor.graph_model.say.nodeHasAnUnknownType"_k, Json{{"id", id}}));
    bool known = false;
    for (const GraphPort& p : t->inputs) known = known || p.name == port;
    if (!known)
        return fail(toolui::Text("editor.graph_model.say.nodeHasNoInput2"_k,
                                 Json{{"id", id}, {"type", t->type}, {"port", port}}));
    Json next = graph_;
    Json& node = next["nodes"][i];
    if (value.is_null()) {
        if (node.contains("inputs") && node["inputs"].is_object()) {
            node["inputs"].erase(port);
            if (node["inputs"].empty()) node.erase("inputs");
        }
    } else {
        if (!node.contains("inputs") || !node["inputs"].is_object()) node["inputs"] = Json::object();
        node["inputs"][port] = value;
    }
    return commit(std::move(next), toolui::Text("editor.graph_model.say.setPort"_k, Json{{"id", id}, {"port", port}}),
                  true);
}

GraphEditOutcome GraphModel::set_ref(const std::string& id, const std::string& name) {
    const int i = node_index(id);
    const GraphNodeType* t = node_type(id);
    if (i < 0 || !t) return fail(toolui::Text("editor.graph_model.say.thereIsNoNodeInThe3"_k, Json{{"id", id}}));
    if (t->ref.empty())
        return fail(
            toolui::Text("editor.graph_model.say.nodeDoesNotNameAParam"_k, Json{{"id", id}, {"type", t->type}}));
    Json next = graph_;
    next["nodes"][i][t->ref] = name;
    return commit(std::move(next), toolui::Text("editor.graph_model.say.setRef"_k, Json{{"id", id}, {"ref", t->ref}}),
                  true);
}

GraphEditOutcome GraphModel::set_input_live(const std::string& id, const std::string& port, const Json& value) {
    if (!gesture_) return fail(toolui::Text("editor.graph_model.say.noValueIsBeingChanged"_k));
    const int i = node_index(id);
    if (i < 0) return fail(toolui::Text("editor.graph_model.say.thereIsNoNodeInThe3"_k, Json{{"id", id}}));
    const Json before = input_value(id, port);
    if (before == value) return GraphEditOutcome{};
    Json& node = graph_["nodes"][i];
    if (value.is_null()) {
        if (node.contains("inputs") && node["inputs"].is_object()) {
            node["inputs"].erase(port);
            if (node["inputs"].empty()) node.erase("inputs");
        }
    } else {
        if (!node.contains("inputs") || !node["inputs"].is_object()) node["inputs"] = Json::object();
        node["inputs"][port] = value;
    }
    touch();
    return GraphEditOutcome{};
}

std::vector<GraphModel::Group> GraphModel::groups() const {
    std::vector<Group> out;
    if (!graph_.is_object()) return out;
    const auto editor = graph_.find("editor");
    if (editor == graph_.end() || !editor->is_object()) return out;
    const auto list = editor->find("groups");
    if (list == editor->end() || !list->is_array()) return out;
    std::set<std::string> seen;
    for (const Json& g : *list) {
        if (out.size() >= kGraphMaxGroups) break;
        if (!g.is_object()) continue;
        const auto id = g.find("id"), title = g.find("title"), rect = g.find("rect");
        if (id == g.end() || !id->is_string() || rect == g.end() || !rect->is_array() || rect->size() != 4) continue;
        double r[4] = {0, 0, 0, 0};
        bool numbers = true;
        for (std::size_t k = 0; k < 4; ++k) {
            numbers = numbers && (*rect)[k].is_number();
            if (numbers) r[k] = std::clamp((*rect)[k].get<double>(), -1e6, 1e6);
        }
        Group group;
        group.id = id->get<std::string>();
        if (!numbers || group.id.empty() || !seen.insert(group.id).second) continue;
        if (title != g.end() && title->is_string()) group.title = title->get<std::string>();
        group.x = r[0];
        group.y = r[1];
        group.w = std::max(40.0, r[2]);
        group.h = std::max(40.0, r[3]);
        out.push_back(std::move(group));
    }
    return out;
}

Json& GraphModel::groups_of(Json& graph) {
    Json& editor = graph["editor"];
    if (!editor.is_object()) editor = Json::object();
    Json& list = editor["groups"];
    if (!list.is_array()) list = Json::array();
    return list;
}

std::string GraphModel::node_comment(const std::string& id) const {
    const int i = node_index(id);
    if (i < 0) return {};
    const auto e = nodes()[i].find("editor");
    if (e == nodes()[i].end() || !e->is_object()) return {};
    const auto t = e->find("comment");
    return t == e->end() || !t->is_string() ? std::string() : t->get<std::string>();
}

GraphEditOutcome GraphModel::set_comment(const std::string& id, const std::string& text) {
    const int i = node_index(id);
    if (i < 0) return fail(toolui::Text("editor.graph_model.say.thereIsNoNodeInThe3"_k, Json{{"id", id}}));
    if (node_comment(id) == text) return GraphEditOutcome{};
    Json next = graph_;
    Json& node = next["nodes"][i];
    if (!node.contains("editor") || !node["editor"].is_object()) node["editor"] = Json::object();
    if (text.empty())
        node["editor"].erase("comment");
    else
        node["editor"]["comment"] = text;
    if (node["editor"].empty()) node.erase("editor");
    return commit(std::move(next), toolui::Text("editor.graph_model.say.commentOn"_k, Json{{"id", id}}), false);
}

GraphEditOutcome GraphModel::add_group(const std::string& title, const std::array<double, 4>& rect) {
    if (!is_open()) return fail(toolui::Text("editor.graph_model.say.noMaterialIsOpenInThe"_k));
    const std::vector<Group> have = groups();
    if (have.size() >= kGraphMaxGroups)
        return fail(toolui::Text("editor.graph_model.say.theGraphHasGroupsAlreadyRemove"_k,
                                 Json{{"kGraphMaxGroups", kGraphMaxGroups}}));
    std::string id;
    for (int n = 1; id.empty(); ++n) {
        const std::string candidate = "group" + std::to_string(n);
        if (std::none_of(have.begin(), have.end(), [&](const Group& g) { return g.id == candidate; })) id = candidate;
    }
    Json next = graph_;
    Json entry = Json::object();
    entry["id"] = id;
    entry["title"] = title;
    entry["rect"] = Json::array({std::round(rect[0]), std::round(rect[1]), std::round(rect[2]), std::round(rect[3])});
    groups_of(next).push_back(std::move(entry));
    GraphEditOutcome out = commit(std::move(next), toolui::Text("editor.graph_model.say.addGroup"_k), false);
    if (out.ok) out.id = id;
    return out;
}

GraphEditOutcome GraphModel::rename_group(const std::string& id, const std::string& title) {
    Json next = graph_;
    if (!groups().empty())
        for (Json& g : groups_of(next))
            if (g.is_object() && g.contains("id") && g["id"] == id) {
                g["title"] = title;
                return commit(std::move(next), toolui::Text("editor.graph_model.say.renameGroup"_k), false);
            }
    return fail(toolui::Text("editor.graph_model.say.thereIsNoGroupInThe"_k, Json{{"id", id}}));
}

GraphEditOutcome GraphModel::set_layout(const std::map<std::string, Vec2>& positions,
                                        const std::map<std::string, std::array<double, 4>>& groupRects,
                                        const toolui::Text& label) {
    if (!is_open()) return fail(toolui::Text("editor.graph_model.say.noMaterialIsOpenInThe"_k));
    Json next = graph_;
    if (!positions.empty() && next.contains("nodes") && next["nodes"].is_array())
        for (Json& n : next["nodes"]) {
            if (!n.is_object()) continue;
            const auto at = positions.find(n.value("id", std::string()));
            if (at == positions.end()) continue;
            const Vec2 was = pos_of(n);
            const Json to = pos_json(std::round(double(at->second.x)), std::round(double(at->second.y)));
            if (to[0].get<float>() != was.x || to[1].get<float>() != was.y) n["pos"] = to;
        }
    if (!groupRects.empty() && !groups().empty())
        for (Json& g : groups_of(next)) {
            if (!g.is_object() || !g.contains("id") || !g["id"].is_string()) continue;
            const auto at = groupRects.find(g["id"].get<std::string>());
            if (at == groupRects.end()) continue;
            const std::array<double, 4>& r = at->second;
            g["rect"] = Json::array({std::round(r[0]), std::round(r[1]), std::round(r[2]), std::round(r[3])});
        }
    const bool checked = !gesture_ && reportRevision_ == revision_;
    const std::uint64_t content = contentRevision_;
    const GraphEditOutcome out = commit(std::move(next), label, false);
    if (out.step != 0) {
        contentRevision_ = content;
        if (checked) reportRevision_ = revision_;
    }
    return out;
}

std::string GraphModel::copy(const std::set<std::string>& ids) const {
    Json clipNodes = Json::array();
    std::set<std::string> have;
    for (const Json& n : nodes()) {
        const std::string id = n.value("id", std::string());
        if (!ids.count(id) || n.value("type", std::string()) == kGraphOutputNode) continue;
        clipNodes.push_back(n);
        have.insert(id);
    }
    if (clipNodes.empty()) return {};
    Json clipLinks = Json::array();
    if (graph_.contains("links") && graph_["links"].is_array())
        for (const Json& l : graph_["links"]) {
            std::string n1, p1, n2, p2;
            if (split_end(l.value("from", std::string()), n1, p1) && split_end(l.value("to", std::string()), n2, p2) &&
                have.count(n1) && have.count(n2))
                clipLinks.push_back(l);
        }
    Json clip = Json::object();
    clip[kClipKey] = 1;
    clip["nodes"] = clipNodes;
    clip["links"] = clipLinks;
    return clip.dump();
}

GraphEditOutcome GraphModel::cut(const std::set<std::string>& ids, std::string* clip) {
    const std::string text = copy(ids);
    if (text.empty()) return fail(toolui::Text("editor.graph_model.say.selectNodesOtherThanTheOutput"_k));
    if (clip) *clip = text;
    std::set<std::string> without;
    for (const std::string& id : ids)
        if (node_type(id) && node_type(id)->type != kGraphOutputNode) without.insert(id);
    return remove_nodes(without);
}

GraphEditOutcome GraphModel::paste(const std::string& clipText, Vec2 at) {
    Json clip;
    try {
        clip = Json::parse(clipText);
    } catch (...) {
        return fail(toolui::Text("editor.graph_model.say.theClipboardDoesNotHoldNodes"_k));
    }
    if (!clip.is_object() || !clip.contains(kClipKey) || !clip.contains("nodes") || !clip["nodes"].is_array() ||
        clip["nodes"].empty())
        return fail(toolui::Text("editor.graph_model.say.theClipboardDoesNotHoldNodes"_k));
    Json next = graph_;
    if (!next["nodes"].is_array()) next["nodes"] = Json::array();
    float minX = 1e30f, minY = 1e30f;
    for (const Json& n : clip["nodes"]) {
        if (!n.is_object()) continue;
        const Vec2 p = pos_of(n);
        minX = std::min(minX, p.x);
        minY = std::min(minY, p.y);
    }
    if (clip["nodes"].size() > 500) return fail(toolui::Text("editor.graph_model.say.theClipboardHoldsMoreThan500"_k));
    std::map<std::string, std::string> renamed;
    std::set<std::string> madeIds;
    std::string first;
    for (const Json& n : clip["nodes"]) {
        if (!n.is_object() || n.value("type", std::string()) == kGraphOutputNode) continue;
        const std::string old = n.value("id", std::string());
        Json piece = n;
        // keep the name the node had when it is free, so a paste of one node is "noise" -> "noise2", not "noise_fbm"
        const std::string kept = unique_id(next["nodes"], old.empty() ? base_id(n.value("type", std::string())) : old);
        piece["id"] = kept;
        const Vec2 p = pos_of(n);
        piece["pos"] = pos_json(double(at.x) + (p.x - minX), double(at.y) + (p.y - minY));
        // Its comment goes with it; nothing else of "editor" does.
        std::string comment;
        if (auto e = n.find("editor"); e != n.end() && e->is_object())
            if (auto t = e->find("comment"); t != e->end() && t->is_string()) comment = t->get<std::string>();
        piece.erase("editor");
        if (!comment.empty()) piece["editor"] = Json::object({{"comment", comment}});
        renamed[old] = kept;
        madeIds.insert(kept);
        if (first.empty()) first = kept;
        next["nodes"].push_back(piece);
    }
    if (madeIds.empty()) return fail(toolui::Text("editor.graph_model.say.theClipboardHoldsOnlyTheOutput"_k));
    if (!next.contains("links") || !next["links"].is_array()) next["links"] = Json::array();
    if (clip.contains("links") && clip["links"].is_array())
        for (const Json& l : clip["links"]) {
            std::string n1, p1, n2, p2;
            if (!l.is_object() || !split_end(l.value("from", std::string()), n1, p1) ||
                !split_end(l.value("to", std::string()), n2, p2) || !renamed.count(n1) || !renamed.count(n2))
                continue;
            next["links"].push_back(
                Json::object({{"from", link_end(renamed[n1], p1)}, {"to", link_end(renamed[n2], p2)}}));
        }
    GraphEditOutcome out = commit(std::move(next),
                                  madeIds.size() == 1 ? toolui::Text("editor.graph_model.say.pasteNode"_k)
                                                      : toolui::Text("editor.graph_model.say.pasteNodes"_k),
                                  false);
    if (out.ok) {
        out.id = first;
        select_only(madeIds);
    }
    return out;
}

GraphEditOutcome GraphModel::duplicate(const std::set<std::string>& ids) {
    const std::string clip = copy(ids);
    if (clip.empty()) return fail(toolui::Text("editor.graph_model.say.selectNodesOtherThanTheOutput2"_k));
    float minX = 1e30f, minY = 1e30f;
    for (const std::string& id : ids) {
        if (node_index(id) < 0) continue;
        const Vec2 p = node_pos(id);
        minX = std::min(minX, p.x);
        minY = std::min(minY, p.y);
    }
    return paste(clip, Vec2{minX + 30.0f, minY + 30.0f});
}

void GraphModel::begin_gesture() {
    if (gesture_) return;
    if (is_open()) (void)report();  // what the drag shows is the report of the graph as it was when the drag began
    gesture_ = true;
    gestureBefore_ = graph_;
}

GraphEditOutcome GraphModel::end_gesture(const toolui::Text& label) {
    GraphEditOutcome out;
    if (!gesture_) return out;
    gesture_ = false;
    if (graph_ == gestureBefore_) return out;
    GraphStep s;
    s.id = nextStep_++;
    s.rel = rel_;
    s.label = label;
    s.before = gestureBefore_;
    s.after = graph_;
    out.step = s.id;
    steps_[s.id] = std::move(s);
    gestureBefore_ = Json();
    return out;
}

void GraphModel::cancel_gesture() {
    if (!gesture_) return;
    gesture_ = false;
    graph_ = gestureBefore_;
    gestureBefore_ = Json();
    touch();
}

// ---------------------------------------------------------------------------------------------------------- file --
void GraphModel::refresh_snippet_state() {
    snippetState_ = "unchecked";
    snippetError_.clear();
    if (!is_open() || !call_ || savedGraph_.is_null()) {
        if (is_open() && savedGraph_.is_null()) snippetState_ = "draft";
        return;
    }
    const CommandResult r = call_("material.graph.validate", Json::object({{"material", rel_}}));
    if (r.ok && r.result.is_object() && r.result.contains("snippet") && r.result["snippet"].is_object()) {
        const Json& sn = r.result["snippet"];
        snippetState_ = sn.value("state", std::string("unchecked"));
        if (snippetState_ == "unreadable" && sn.contains("error") && sn["error"].is_string())
            snippetError_ = sn["error"].get<std::string>();  // why: shown as the tooltip of the state
    }
}

Json GraphModel::graph_for_save() const {
    Json g = graph_;
    g["version"] = kGraphVersion;
    if (view_.known) {
        if (!g.contains("editor") || !g["editor"].is_object()) g["editor"] = Json::object();
        g["editor"]["view"] = Json::object({{"zoom", std::round(view_.zoom * 100.0) / 100.0},
                                            {"panX", std::round(view_.panX)},
                                            {"panY", std::round(view_.panY)}});
    }
    return g;
}

GraphSaveOutcome GraphModel::save(bool force, bool overwriteExternal) {
    GraphSaveOutcome out;
    if (!is_open()) {
        out.error = toolui::Text("editor.graph_model.say.noMaterialIsOpenInThe"_k);
        return out;
    }
    if (!call_) {
        out.error = toolui::Text("editor.graph_model.say.theGraphPanelHasNoCommand2"_k);
        return out;
    }
    if (!report().errors.empty()) {
        const MaterialIssue& e = report().errors.front();
        out.error = toolui::Text("editor.graph_model.say.theGraphHasErrorsFixThem"_k,
                                 Json{{"pointer", e.pointer}, {"why", e.message}});
        return out;
    }
    if (!overwriteExternal) {
        // The poll runs every 20 frames and a change can come in between: look at the file now.
        const Stamp now = stamp();
        if (conflict_ || now != stamp_) {
            conflict_ = true;
            stamp_ = now;
            out.externalChange = true;
            out.error = toolui::Text("editor.graph_model.say.changedOnDiskOrWasDeleted"_k, Json{{"rel", rel_}});
            return out;
        }
    }
    if (overwriteExternal) {
        // Overwrite on a file that was deleted: material.graph.generate needs the file to exist, so it is written again
        // from the document as it was read (its own graph replaced by the edited one, which is what Overwrite means).
        // Never when the file is there: that one is replaced by the command.
        auto abs = resolve_project_path(projectDir_, rel_);
        std::error_code ec;
        if (abs.ok() && !stdfs::exists(*abs, ec)) {
            Json again = doc_;
            again["graph"] = graph_for_save();
            if (auto w = fs::write_text(fs::path_to_utf8(*abs), again.dump(2) + "\n"); !w.ok()) {
                out.error = toolui::Text("editor.graph_model.say.cannotWriteAgain"_k,
                                         Json{{"rel", rel_}, {"why", w.error().message}, {"hint", w.error().hint}});
                return out;
            }
            // our own write: without this poll_external reads it as an external change and asks again
            stamp_ = stamp();
            conflict_ = false;
        }
    }
    Json args = Json::object({{"material", rel_}, {"graph", graph_for_save()}});
    if (force) args["force"] = true;
    const CommandResult r = call_("material.graph.generate", args);
    if (!r.ok) {
        const std::string code = r.error.is_object() ? r.error.value("code", std::string()) : std::string();
        if (code == "hand_edited") {
            out.needsForce = true;
            refresh_snippet_state();
            out.state = snippetState_;
        }
        out.error = toolui::literal_text(command_error_text(r.error));
        return out;
    }
    out.ok = true;
    out.state = r.result.is_object() ? r.result.value("state", std::string()) : std::string();
    out.written = r.result.is_object() && r.result.value("written", false);
    // the file now holds the graph with its version and editor keys: that is the graph the editor holds from here on
    // (same_graph ignores them, so the undo steps made before the save still apply)
    load_from_disk(true);
    snippetState_ = "in_sync";
    ++revision_;
    ++contentRevision_;
    status_ = out.written ? toolui::Text("editor.graph_model.say.savedAndItsSnippet"_k, Json{{"rel", rel_}})
                          : toolui::Text("editor.graph_model.say.savedNothingChangedOnDisk"_k, Json{{"rel", rel_}});
    return out;
}

bool GraphModel::poll_external() {
    if (!is_open()) return false;
    const Stamp s = stamp();
    if (s == stamp_) {
        // Compared by content and the file is no longer fresh: nothing can still write it into this file-time step.
        if (s.settled && s.hash != 0)
            stamp_.hash = 0;
        else if (stamp_.hash == 0 && s.hash != 0)
            stamp_.hash = s.hash;  // a fresh file the stored stamp did not hash: keep its content, so no later wildcard
        return false;
    }
    if (dirty()) {
        stamp_ = s;
        conflict_ = true;
        return true;
    }
    const Json before = graph_;
    if (!load_from_disk(false)) {
        // The file lost its "graph" (or cannot be read as a material any more). It is said once: the stamp is now the
        // file as it is, so the next polls find nothing new. The graph held here stays and counts as never saved, so
        // Save writes it back into the file.
        stamp_ = s;
        status_ = toolui::Text("editor.graph_model.say.theGraphShownHereIsThe"_k, Json{{"error", error_}});
        error_ = {};
        savedGraph_ = Json();
        ++savedRevision_;
        snippetState_ = "draft";
        return true;
    }
    if (graph_ != before) {
        selected_.clear();
        touch();
    } else {
        ++revision_;
    }
    refresh_snippet_state();
    status_ = toolui::Text("editor.graph_model.say.theFileChangedOnDiskAnd"_k);
    return true;
}

bool GraphModel::reload() {
    if (!is_open()) return false;
    const bool ok = load_from_disk(false);
    if (ok) {
        selected_.clear();
        gesture_ = false;
        touch();
        refresh_snippet_state();
    }
    return ok;
}

// ----------------------------------------------------------------------------------------------------------- undo --
const GraphStep* GraphModel::step(int id) const {
    auto it = steps_.find(id);
    return it == steps_.end() ? nullptr : &it->second;
}

std::string GraphModel::step_document(int id) const {
    const GraphStep* s = step(id);
    return s ? s->rel : std::string();
}

bool GraphModel::apply_step(int id, bool forward) {
    const GraphStep* s = step(id);
    if (!s) {
        status_ = toolui::Text("editor.graph_model.say.thatGraphEditIsNoLonger"_k);
        return false;
    }
    if (s->rel != rel_) {
        status_ = toolui::Text("editor.graph_model.say.thatEditBelongsToWhichIs"_k, Json{{"rel", s->rel}});
        return false;
    }
    if (gesture_) cancel_gesture();
    if (!s->op.empty()) {  // a param or a texture of the file, made, renamed or deleted
        const toolui::Text err = apply_entry_step(*s, forward);
        if (!err.empty()) {
            status_ = err;
            return false;
        }
        status_ = lastNote_;
        return true;
    }
    if (!s->param.empty()) {  // a param default: the file's value must be the one the step expects
        const Json& expectsValue = forward ? s->beforeValue : s->afterValue;
        const Json& target = forward ? s->afterValue : s->beforeValue;
        if (current_param_default(s->param) != expectsValue) {
            status_ = toolui::Text("editor.graph_model.say.theDefaultOfIsNotWhat"_k, Json{{"param", s->param}});
            return false;
        }
        const toolui::Text err = write_param_default(s->param, target, nullptr, nullptr);
        if (!err.empty()) {
            status_ = err;
            return false;
        }
        status_ = {};
        return true;
    }
    const Json& expects = forward ? s->before : s->after;
    if (!same_graph(graph_, expects)) {
        status_ = toolui::Text("editor.graph_model.say.theGraphIsNotWhatThat"_k);
        return false;
    }
    graph_ = forward ? s->after : s->before;
    touch();
    status_ = {};
    return true;
}

void GraphModel::retain_steps(const std::set<int>& keep) {
    for (auto it = steps_.begin(); it != steps_.end();) it = keep.count(it->first) ? std::next(it) : steps_.erase(it);
}

// ------------------------------------------------------------------------------------------------------ palette --
std::vector<const GraphNodeType*> GraphModel::palette(const std::string& filter) const {
    std::vector<const GraphNodeType*> out;
    const std::string kind = is_open() ? report().kind : std::string("mesh");
    const std::string needle = to_lower(filter);
    for (const GraphNodeType& t : graph_node_library()) {
        if (std::find(t.kinds.begin(), t.kinds.end(), kind) == t.kinds.end()) continue;
        if (!needle.empty() && to_lower(t.type).find(needle) == std::string::npos &&
            to_lower(t.category).find(needle) == std::string::npos && to_lower(t.doc).find(needle) == std::string::npos)
            continue;
        out.push_back(&t);
    }
    return out;
}

}  // namespace fa::editor
