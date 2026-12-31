// The Model panel's model (modeler_model.h): the open model document, its operation tree, the mesh the viewport draws and the undo steps.
// Every edit is a model.edit call; this file builds their arguments from what the user did.
#include "modeler_model.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <fstream>
#include <sstream>

#include "fa/platform/app.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_before_after.h"
#include "fa/tooling/project_fs.h"
#include "inspector_model.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

std::optional<std::string> read_file(const stdfs::path& p) {
    std::ifstream f(p, std::ios::binary);
    if (!f) return std::nullopt;
    std::ostringstream ss;
    ss << f.rdbuf();
    return ss.str();
}

std::uint64_t mix_hash(std::uint64_t h, std::uint64_t v) {
    return (h ^ (v + 0x9e3779b97f4a7c15ULL + (h << 6) + (h >> 2))) * 0x100000001b3ULL;
}

double now_ms() {
    using clock = std::chrono::steady_clock;  // UI timing only: no simulation reads it
    return std::chrono::duration<double, std::milli>(clock::now().time_since_epoch()).count();
}

bool ends_with_(const std::string& s, const std::string& suffix) {
    return s.size() >= suffix.size() && s.compare(s.size() - suffix.size(), suffix.size(), suffix) == 0;
}

// The node at "/nodes/0/children/1" in the document's JSON (nullptr when the path leads nowhere).
const Json* walk(const Json& root, const std::string& pointer) {
    if (pointer.empty() || pointer[0] != '/') return nullptr;
    const Json* at = &root;
    std::size_t i = 1;
    while (i <= pointer.size()) {
        const std::size_t next = pointer.find('/', i);
        const std::string seg = pointer.substr(i, next == std::string::npos ? std::string::npos : next - i);
        if (at->is_array()) {
            if (seg.empty() || seg.find_first_not_of("0123456789") != std::string::npos) return nullptr;
            const std::size_t k = std::stoul(seg);
            if (k >= at->size()) return nullptr;
            at = &(*at)[k];
        } else if (at->is_object()) {
            if (!at->contains(seg)) return nullptr;
            at = &(*at)[seg];
        } else {
            return nullptr;
        }
        if (next == std::string::npos) break;
        i = next + 1;
    }
    return at;
}

Json* walk_mut(Json& root, const std::string& pointer) { return const_cast<Json*>(walk(root, pointer)); }

void collect_rows(const std::vector<ModelNode>& nodes, int depth, const Json& catalog, std::vector<ModelerRow>& out) {
    for (const ModelNode& n : nodes) {
        ModelerRow r;
        r.pointer = n.pointer;
        r.id = n.id;
        r.op = n.op;
        r.part = n.part.value_or(std::string());
        r.depth = depth;
        r.enabled = n.enabled;
        r.childCount = n.children.size();
        if (catalog.is_array())
            for (const Json& o : catalog)
                if (o.value("op", std::string()) == n.op) {
                    r.kind = o.value("kind", std::string());
                    break;
                }
        r.container = r.kind == "group" || r.kind == "modifier" || r.kind == "sdf" || r.kind == "sdf_group" ||
                      !n.children.empty();
        out.push_back(r);
        collect_rows(n.children, depth + 1, catalog, out);
    }
}

}  // namespace

ModelerModel::ModelerModel(std::string projectDir, ModelerCommandFn call)
    : projectDir_(std::move(projectDir)), call_(std::move(call)) {}

ModelerModel::~ModelerModel() {
    if (running_.valid && running_.future.valid()) running_.future.wait();
    for (auto& f : abandoned_) f.wait();
}

void ModelerModel::abandon_job() {
    using std::future_status;
    const auto done = [](const std::future<Evaluated>& f) {
        return f.wait_for(std::chrono::seconds(0)) != future_status::timeout;
    };
    std::erase_if(abandoned_, done);
    // A deferred evaluation never started: it is dropped. One on a thread is left to end on its own.
    if (running_.valid && running_.future.valid() && !done(running_.future))
        abandoned_.push_back(std::move(running_.future));
    // Never more than two evaluations nobody waits for.
    while (abandoned_.size() > 2) {
        abandoned_.front().wait();
        abandoned_.erase(abandoned_.begin());
    }
    running_ = Running{};
}

std::string ModelerModel::title() const {
    const std::size_t slash = rel_.find_last_of('/');
    return slash == std::string::npos ? rel_ : rel_.substr(slash + 1);
}

// ---- the document ----------------------------------------------------------------------------------------------------------------

bool ModelerModel::open(const std::string& rel) {
    close();
    if (!ends_with_(rel, ".model.json")) {
        error_ = "'" + rel + "' is not a model document the panel opens.";
        status_ = error_ + " Open a *.model.json (model.create makes one).";
        return false;
    }
    open_ = true;
    rel_ = rel;
    evalError_.clear();
    const bool ok = load_from_disk();
    request_eval();
    return ok;
}

void ModelerModel::close() {
    abandon_job();
    open_ = false;
    valid_ = false;
    rel_.clear();
    error_.clear();
    status_.clear();
    evalError_.clear();
    checkError_.clear();
    json_ = Json();
    text_.clear();
    doc_.reset();
    build_.reset();
    ++buildRev_;
    builtFor_ = failedFor_ = 0;
    livePointer_.clear();
    liveJson_ = Json();
    liveDoc_.reset();
    wait_ = 0;
}

bool ModelerModel::load_from_disk() {
    doc_.reset();
    livePointer_.clear();
    liveJson_ = Json();
    liveDoc_.reset();
    auto abs = resolve_project_path(projectDir_, rel_);
    if (!abs.ok()) {
        valid_ = false;
        error_ = abs.error().message;
        return false;
    }
    std::error_code ec;
    if (!stdfs::is_regular_file(*abs, ec)) {
        valid_ = false;
        error_ = "'" + rel_ + "' does not exist.";
        json_ = Json();
        stamp_ = compute_stamp();
        return false;
    }
    auto text = read_file(*abs);
    if (!text) {
        valid_ = false;
        error_ = "Cannot read '" + rel_ + "'.";
        return false;
    }
    if (*text != text_) {
        text_ = *text;
        ++docRev_;
        ++rev_;
    }
    auto json = parse_json(text_, rel_);
    if (!json.ok()) {
        valid_ = false;
        error_ = json.error().message + (json.error().hint.empty() ? "" : " " + json.error().hint);
        json_ = Json();
        stamp_ = compute_stamp();
        return false;
    }
    json_ = std::move(*json);
    std::vector<ModelIssue> issues;
    auto d = parse_model_doc(json_, rel_, &issues);
    if (d.ok()) {
        doc_ = std::move(*d);
        error_.clear();
    } else {
        error_ = d.error().message + (d.error().hint.empty() ? "" : " " + d.error().hint);
        if (issues.size() > 1)
            error_ += " (" + std::to_string(issues.size()) + " problems; model.info lists them all.)";
    }
    valid_ = doc_.has_value();
    stamp_ = compute_stamp();
    return valid_;
}

bool ModelerModel::reload() {
    if (!is_open()) return false;
    const bool ok = load_from_disk();
    request_eval();
    return ok;
}

std::uint64_t ModelerModel::compute_stamp() const {
    std::uint64_t h = 1469598103934665603ULL;
    auto abs = resolve_project_path(projectDir_, rel_);
    std::error_code ec;
    if (!abs.ok() || !stdfs::is_regular_file(*abs, ec)) return h;
    h = mix_hash(h, std::uint64_t(stdfs::file_size(*abs, ec)));
    h = mix_hash(h, std::uint64_t(stdfs::last_write_time(*abs, ec).time_since_epoch().count()));
    return h;
}

bool ModelerModel::poll_external() {
    if (!is_open() || compute_stamp() == stamp_) return false;
    load_from_disk();
    request_eval();
    status_ = "Reloaded: the file changed on disk.";
    return true;
}

// ---- the tree and the catalog ----------------------------------------------------------------------------------------------------

const Json& ModelerModel::catalog() {
    if (!catalogLoaded_) {
        catalogLoaded_ = true;
        CommandResult r = call_("model.info", Json::object());
        if (r.ok && r.result.contains("operations")) {
            catalog_ = Json::object({{"operations", r.result["operations"]},
                                     {"commonFields", r.result.value("commonFields", Json::array())}});
        } else {
            catalog_ = Json::object({{"operations", Json::array()}, {"commonFields", Json::array()}});
        }
    }
    return catalog_;
}

const Json* ModelerModel::op_info(const std::string& op) {
    const Json& c = catalog();
    for (const Json& o : c["operations"])
        if (o.value("op", std::string()) == op) return &o;
    return nullptr;
}

std::vector<Json> ModelerModel::fields_of(const std::string& op) {
    std::vector<Json> out;
    if (const Json* o = op_info(op))
        for (const Json& f : (*o)["fields"]) out.push_back(f);
    for (const Json& f : catalog()["commonFields"]) {
        const std::string key = f.value("key", std::string());
        if (key == "position" || key == "rotation" || key == "scale" || key == "align" || key == "part" ||
            key == "material")
            out.push_back(f);
    }
    return out;
}

std::vector<ModelerRow> ModelerModel::rows() const {
    std::vector<ModelerRow> out;
    if (!doc_) return out;
    // The catalog is loaded on first use; a const method cannot load it, so the kind may be empty until the panel asked once.
    collect_rows(doc_->nodes, 0, catalogLoaded_ ? catalog_["operations"] : Json(), out);
    return out;
}

const Json* ModelerModel::node(const std::string& pointer) const {
    if (json_.is_null()) return nullptr;
    const Json* n = walk(json_, pointer);
    return n && n->is_object() && n->contains("op") ? n : nullptr;
}

const Json* ModelerModel::shown_node(const std::string& pointer) const {
    if (!livePointer_.empty() && livePointer_ == pointer && !liveJson_.is_null()) {
        const Json* n = walk(liveJson_, pointer);
        if (n) return n;
    }
    return node(pointer);
}

std::string ModelerModel::pointer_of(const std::string& id) const {
    if (id.empty()) return {};
    for (const ModelerRow& r : rows())
        if (r.id == id) return r.pointer;
    return {};
}

std::vector<std::string> ModelerModel::part_names() const {
    std::vector<std::string> out;
    if (!build_) return out;
    for (const ModelPartInfo& p : build_->parts)
        if (!p.part.empty() && std::find(out.begin(), out.end(), p.part) == out.end()) out.push_back(p.part);
    return out;
}

std::string ModelerModel::part_of(const std::string& pointer) const {
    // Walk down from the top: the nearest node on the path that names a part.
    if (json_.is_null() || pointer.empty()) return {};
    std::string best, at;
    std::size_t i = 0;
    while (i < pointer.size()) {
        const std::size_t next = pointer.find('/', i + 1);
        at = pointer.substr(0, next == std::string::npos ? pointer.size() : next);
        if (const Json* n = walk(json_, at))
            if (n->is_object() && n->contains("op") && n->contains("part") && (*n)["part"].is_string())
                best = (*n)["part"].get<std::string>();
        if (next == std::string::npos) break;
        i = next;
    }
    return best;
}

// ---- undo plumbing -----------------------------------------------------------------------------------------------------------------

ModelerBlob ModelerModel::read_blob(const std::string& rel) {
    auto abs = resolve_project_path(projectDir_, rel);
    std::error_code ec;
    if (!abs.ok() || !stdfs::is_regular_file(*abs, ec)) return nullptr;
    auto data = read_file(*abs);
    if (!data) return nullptr;
    return std::make_shared<const std::string>(std::move(*data));
}

bool ModelerModel::write_blob(const ModelerBlob& blob) {
    auto abs = resolve_project_path(projectDir_, rel_);
    if (!abs.ok()) {
        status_ = abs.error().message;
        return false;
    }
    std::error_code ec;
    fa::fs::note_write(*abs);
    if (!blob) {
        stdfs::remove(*abs, ec);
        return true;
    }
    stdfs::create_directories(abs->parent_path(), ec);
    std::ofstream f(*abs, std::ios::binary | std::ios::trunc);
    if (!f || !f.write(blob->data(), std::streamsize(blob->size()))) {
        status_ = "Cannot write " + rel_ + ".";
        return false;
    }
    return true;
}

ModelerEditOutcome ModelerModel::fail(ModelerEditOutcome out, const std::string& message) {
    out.ok = false;
    out.error = message;
    status_ = message;
    return out;
}

ModelerEditOutcome ModelerModel::run(const std::string& label, const std::function<CommandResult()>& body) {
    ModelerEditOutcome out;
    if (!is_open()) return fail(out, label + ": no model is open.");
    if (!valid_) return fail(out, label + ": the file does not load: " + error_);
    // An evaluation on the worker has its own copy of the document: the command does not wait for it (the same VFS root
    // again writes nothing), and its result is of an older revision.
    collect();
    ModelerBlob before = read_blob(rel_);
    CommandResult r = body();
    if (!r.ok) {
        write_blob(before);  // the command wrote nothing valid; a half-done change would not be an undo step
        load_from_disk();
        return fail(out, label + ": " + command_error_text(r.error));
    }
    out.result = r.result;
    load_from_disk();
    ModelerBlob after = read_blob(rel_);
    const bool same = before == after || (before && after && *before == *after);
    if (!same) {
        ModelerStep s;
        s.id = nextStep_++;
        s.rel = rel_;
        s.label = label;
        s.before = std::move(before);
        s.after = std::move(after);
        out.step = s.id;
        steps_[s.id] = std::move(s);
    }
    status_ = label;
    request_eval();
    return out;
}

Json ModelerModel::edit_args(const std::string& op) const {
    // bake:false: an edit changes the document; the .glb is written by Save.
    return Json::object({{"path", rel_}, {"op", op}, {"bake", false}});
}

// ---- edits -------------------------------------------------------------------------------------------------------------------------

ModelerEditOutcome ModelerModel::set_values(const std::string& pointer, const Json& values, const std::string& label) {
    std::string what = label;
    if (what.empty()) {
        what = "Edit";
        if (const Json* n = node(pointer)) {
            what += " " + (n->contains("id") && (*n)["id"].is_string() ? (*n)["id"].get<std::string>()
                                                                       : n->value("op", std::string("node")));
        }
        if (values.is_object() && values.size() == 1) what += " " + values.begin().key();
    }
    return run(what, [&] {
        Json a = edit_args("set");
        a["target"] = pointer;
        a["values"] = values;
        return call_("model.edit", a);
    });
}

ModelerEditOutcome ModelerModel::add_node(const std::string& parent, const Json& nodeJson, int index,
                                          const std::string& label) {
    return run(label.empty() ? "Add " + nodeJson.value("op", std::string("node")) : label, [&] {
        Json a = edit_args("add");
        a["node"] = nodeJson;
        if (!parent.empty()) a["parent"] = parent;
        if (index >= 0) a["index"] = index;
        return call_("model.edit", a);
    });
}

ModelerEditOutcome ModelerModel::remove_node(const std::string& pointer) {
    std::string what = "Remove node";
    if (const Json* n = node(pointer))
        what = "Remove " + (n->contains("id") && (*n)["id"].is_string() ? (*n)["id"].get<std::string>()
                                                                        : n->value("op", std::string("node")));
    return run(what, [&] {
        Json a = edit_args("remove");
        a["target"] = pointer;
        return call_("model.edit", a);
    });
}

ModelerEditOutcome ModelerModel::set_enabled(const std::string& pointer, bool enabled) {
    // enabled: true is the default, so turning it on removes the field.
    return set_values(pointer, Json::object({{"enabled", enabled ? Json() : Json(false)}}),
                      enabled ? "Enable node" : "Disable node");
}

ModelerEditOutcome ModelerModel::move_node(const std::string& pointer, const std::string& parent, int index) {
    return run("Move node", [&] {
        Json a = edit_args("move");
        a["target"] = pointer;
        if (!parent.empty()) a["parent"] = parent;
        if (index >= 0) a["index"] = index;
        return call_("model.edit", a);
    });
}

ModelerEditOutcome ModelerModel::set_document_field(const std::string& key, const Json& value,
                                                    const std::string& label) {
    return run(label.empty() ? "Edit " + key : label, [&] {
        Json a = edit_args("document");
        a[key] = value;
        return call_("model.edit", a);
    });
}

// ---- knobs -------------------------------------------------------------------------------------------------------------------------

namespace {

bool is_knob_ref(const Json& v) { return v.is_object() && v.contains("$knob") && v["$knob"].is_string(); }

ModelerBinding binding_of(const Json& ref, const std::string& param) {
    ModelerBinding b;
    b.param = param;
    b.knob = ref["$knob"].get<std::string>();
    if (ref.contains("scale") && ref["scale"].is_number()) b.scale = ref["scale"].get<double>();
    if (ref.contains("offset") && ref["offset"].is_number()) b.offset = ref["offset"].get<double>();
    return b;
}

double round6(double v) {
    return std::round(v * 1e6) / 1e6;
}  // a float widened to a double is not a number anyone wrote

Json vec_json(double x, double y, double z) { return Json::array({round6(x), round6(y), round6(z)}); }

const ModelNode* find_model_node_at(const std::vector<ModelNode>& nodes, const std::string& pointer) {
    for (const ModelNode& n : nodes) {
        if (n.pointer == pointer) return &n;
        if (const ModelNode* c = find_model_node_at(n.children, pointer)) return c;
    }
    return nullptr;
}

}  // namespace

std::vector<ModelerBinding> modeler_bindings(const Json& fieldValue, const std::string& key) {
    std::vector<ModelerBinding> out;
    if (is_knob_ref(fieldValue)) {
        out.push_back(binding_of(fieldValue, key));
    } else if (fieldValue.is_array()) {
        for (std::size_t i = 0; i < fieldValue.size(); ++i)
            if (is_knob_ref(fieldValue[i])) out.push_back(binding_of(fieldValue[i], key + "/" + std::to_string(i)));
    }
    return out;
}

std::string modeler_binding_text(const ModelerBinding& b) {
    std::string s = b.knob;
    char buf[48];
    if (b.scale != 1.0) {
        std::snprintf(buf, sizeof buf, " x %.4g", b.scale);
        s += buf;
    }
    if (b.offset != 0.0) {
        std::snprintf(buf, sizeof buf, " %c %.4g", b.offset < 0 ? '-' : '+', std::fabs(b.offset));
        s += buf;
    }
    return s;
}

const std::vector<ModelKnob>* ModelerModel::knobs() const { return doc_ ? &doc_->knobs : nullptr; }

Json ModelerModel::shown_knob_default(const std::string& name) const {
    if (!valid_ || json_.is_null()) return Json();
    const Json& source = livePointer_.empty() ? json_ : liveJson_;
    if (const Json* d = walk(source, "/knobs/" + name + "/default")) return *d;
    return Json();
}

Json ModelerModel::resolved_field(const std::string& pointer, const std::string& key) const {
    const ModelDoc* d = shown_doc();
    if (!d) return Json();
    const ModelNode* n = find_model_node_at(d->nodes, pointer);
    if (!n) return Json();
    if (key == "position") return vec_json(double(n->position.x), double(n->position.y), double(n->position.z));
    if (key == "rotation") return vec_json(double(n->rotation.x), double(n->rotation.y), double(n->rotation.z));
    if (key == "scale") return vec_json(double(n->scale.x), double(n->scale.y), double(n->scale.z));
    if (key == "part") return n->part ? Json(*n->part) : Json();
    if (key == "material") return n->material ? Json(*n->material) : Json();
    if (key == "align") return Json(n->align);
    if (key == "color")
        return n->color ? Json::array({round6(double(n->color->x)), round6(double(n->color->y)),
                                       round6(double(n->color->z)), round6(double(n->color->w))})
                        : Json();
    if (n->params.is_object() && n->params.contains(key)) return n->params[key];
    return Json();
}

ModelerEditOutcome ModelerModel::set_knob(const std::string& name, const Json& values, const std::string& label) {
    return run(label.empty() ? "Edit knob " + name : label, [&] {
        Json a = edit_args("knob");
        a["knob"] = name;
        a["values"] = values;
        return call_("model.edit", a);
    });
}

ModelerEditOutcome ModelerModel::remove_knob(const std::string& name) {
    return run("Remove knob " + name, [&] {
        Json a = edit_args("remove_knob");
        a["knob"] = name;
        return call_("model.edit", a);
    });
}

ModelerEditOutcome ModelerModel::bind_param(const std::string& target, const std::string& param,
                                            const std::string& knob, std::optional<double> scale,
                                            std::optional<double> offset) {
    return run("Bind " + target + " " + param + " to " + knob, [&] {
        Json a = edit_args("bind");
        a["target"] = target;
        a["param"] = param;
        a["knob"] = knob;
        if (scale) a["scale"] = *scale;
        if (offset) a["offset"] = *offset;
        return call_("model.edit", a);
    });
}

ModelerEditOutcome ModelerModel::unbind_param(const std::string& pointer, const std::string& param) {
    ModelerEditOutcome out;
    const Json* n = node(pointer);
    const std::size_t slash = param.find('/');
    const std::string field = param.substr(0, slash);
    if (!n || !n->contains(field))
        return fail(out, "Unbind " + param + ": the node or its field is gone. Pick the node again.");
    const Json resolved = resolved_field(pointer, field);
    if (resolved.is_null())
        return fail(out, "Unbind " + param +
                             ": the panel cannot read the value the knob gives. Write the value with model.edit set "
                             "{\"target\":\"" +
                             pointer + "\",\"values\":{\"" + field + "\": ...}}.");
    Json value = (*n)[field];
    if (slash == std::string::npos) {
        value = resolved;
    } else {
        const std::string index = param.substr(slash + 1);
        const bool digits =
            !index.empty() && index.size() < 6 && index.find_first_not_of("0123456789") == std::string::npos;
        const std::size_t i = digits ? std::stoul(index) : 0;
        if (!digits || !value.is_array() || !resolved.is_array() || i >= value.size() || i >= resolved.size())
            return fail(out, "Unbind " + param + ": that is not an entry of a list the node has.");
        value[i] = resolved[i];
    }
    const std::string what = n->contains("id") && (*n)["id"].is_string() ? (*n)["id"].get<std::string>()
                                                                         : n->value("op", std::string("node"));
    return set_values(pointer, Json::object({{field, value}}), "Unbind " + what + " " + param);
}

Json ModelerModel::variants_args(int count, std::uint64_t seed, const std::vector<std::string>& vary,
                                 bool overwrite) const {
    Json a = Json::object({{"path", rel_}, {"count", count}, {"seed", seed}, {"overwrite", overwrite}});
    if (!vary.empty()) {
        Json names = Json::array();
        for (const std::string& v : vary) names.push_back(v);
        a["vary"] = names;
    }
    return a;
}

// ---- New tree -----------------------------------------------------------------------------------------------------------------------

const std::vector<std::string>& modeler_tree_presets() {
    static const std::vector<std::string> presets = {"oak", "conifer", "palm", "bush", "dead", "grass"};
    return presets;
}

std::int64_t modeler_dice_seed(Rng& rng) { return rng.range_int(0, 9999); }

std::string modeler_free_tree_path(const std::string& projectDir, const std::string& preset) {
    auto taken = [&](const std::string& rel) {
        std::error_code ec;
        return stdfs::exists(fs::path_from_utf8(projectDir) / fs::path_from_utf8(rel), ec);
    };
    for (int n = 1; n < 10000; ++n) {
        const std::string name = n == 1 ? preset : preset + "_" + std::to_string(n);
        const std::string doc = "assets/models/" + name + ".model.json";
        if (!taken(doc) && !taken("assets/models/" + name + ".glb") &&
            !taken("assets/textures/" + name + "_bark.png") && !taken("assets/textures/" + name + "_leaf.png"))
            return doc;
    }
    return "assets/models/" + preset +
           "_10000.model.json";  // never reached in a real project: tree.create then says what exists
}

Json modeler_tree_args(const std::string& path, const ModelerTreeRequest& req) {
    Json a = Json::object({{"path", path},
                           {"preset", req.preset},
                           {"seed", std::clamp<std::int64_t>(req.seed, 0, 2147483647)},
                           {"impostor", req.impostor}});
    if (req.height > 0) a["height"] = std::clamp(req.height, 0.05, 100.0);
    return a;
}

// ---- the live overlay --------------------------------------------------------------------------------------------------------------

void ModelerModel::set_live(const std::string& pointer, const Json& values) {
    if (!valid_ || json_.is_null()) return;
    // A slider held still reports a change every frame when its value is rounded to a step: the same values again change
    // nothing, so the debounce is not restarted and the live picture gets built while the mouse is down.
    if (pointer == livePointer_ && values.is_object()) {
        if (const Json* shown = walk(liveJson_, pointer); shown && shown->is_object()) {
            bool same = true;
            for (auto it = values.begin(); it != values.end() && same; ++it) {
                const auto f = shown->find(it.key());
                same = it.value().is_null() ? f == shown->end() : f != shown->end() && *f == it.value();
            }
            if (same) return;
        }
    }
    Json copy = json_;
    Json* n = walk_mut(copy, pointer);
    if (!n || !n->is_object()) return;
    for (auto it = values.begin(); it != values.end(); ++it) {
        if (it.value().is_null())
            n->erase(it.key());
        else
            (*n)[it.key()] = it.value();
    }
    livePointer_ = pointer;
    liveJson_ = std::move(copy);
    liveDoc_.reset();
    if (auto d = parse_model_doc(liveJson_, rel_); d.ok()) liveDoc_ = std::move(*d);
    ++rev_;
    request_eval();
}

void ModelerModel::clear_live() {
    if (livePointer_.empty()) return;
    livePointer_.clear();
    liveJson_ = Json();
    liveDoc_.reset();
    ++rev_;
    request_eval();
}

Json ModelerModel::eval_source() const { return livePointer_.empty() ? json_ : liveJson_; }

// ---- files -------------------------------------------------------------------------------------------------------------------------

std::optional<Json> ModelerModel::save_args() {
    if (!is_open())
        status_ = "Save: no model is open.";
    else if (!valid_)
        status_ = "Save: the file does not load: " + error_;
    else
        return Json::object({{"path", rel_}, {"overwrite", overwriteOnSave_}, {"force", true}});
    return std::nullopt;
}

ModelerEditOutcome ModelerModel::save() {
    ModelerEditOutcome out;
    const std::optional<Json> args = save_args();
    if (!args) return fail(out, status_);
    collect();
    return saved(call_("model.bake", *args));
}

ModelerEditOutcome ModelerModel::saved(const CommandResult& r) {
    ModelerEditOutcome out;
    if (!r.ok) return fail(out, "Save: " + command_error_text(r.error));
    out.result = r.result;
    status_ = "Baked " + baked_path() + ".";
    return out;
}

std::string ModelerModel::baked_path() const {
    if (!doc_) return {};
    return model_document_output(*doc_, rel_);
}

std::optional<Json> ModelerModel::check_args() {
    checkError_.clear();
    if (is_open() && valid_) return Json::object({{"path", rel_}});
    checkError_ = "No valid model is open.";
    return std::nullopt;
}

Json ModelerModel::check() {
    const std::optional<Json> args = check_args();
    if (!args) return Json();
    collect();
    return checked(call_("model.check", *args));
}

Json ModelerModel::checked(const CommandResult& r) {
    checkError_.clear();
    if (!r.ok) {
        checkError_ = command_error_text(r.error);
        return Json();
    }
    return r.result;
}

// ---- evaluating --------------------------------------------------------------------------------------------------------------------

void ModelerModel::request_eval() { wait_ = debounce_; }

void ModelerModel::start_job() {
    const std::string dir = projectDir_;
    const Json source = eval_source();
    const std::string path = rel_;
    // Fonts and textures are read through the VFS: off the UI thread only while the VFS is already on this project.
    const bool inline_ = !async_ || fs::project_root() != fs::path_from_utf8(dir);
    auto work = [dir, source, path, inline_]() -> Evaluated {
        std::vector<ModelIssue> issues;
        auto doc = parse_model_doc(source, path, &issues);
        if (!doc.ok())
            return {nullptr, doc.error().message + (doc.error().hint.empty() ? "" : " " + doc.error().hint), {}};
        const stdfs::path saved = fs::project_root();
        if (inline_) fs::set_project_root(dir);
        auto built = evaluate_model(*doc, model_project_eval_options(dir));
        // (The texture sizes the UV density view colours by are read here too: the window never reads them.)
        std::map<std::string, std::pair<int, int>> sizes;
        if (built.ok()) sizes = model_texture_sizes(dir, built->data);
        if (inline_) fs::set_project_root(saved);
        if (!built.ok())
            return {nullptr, built.error().message + (built.error().hint.empty() ? "" : " " + built.error().hint), {}};
        return {std::make_shared<const ModelBuild>(std::move(*built)), "", std::move(sizes)};
    };
    running_.future =
        std::async(inline_ ? std::launch::deferred : std::launch::async, [work = std::move(work)]() mutable {
            const AppWakeOnExit wake("model build");
            return work();
        });
    running_.rev = rev_;
    running_.startedMs = now_ms();
    running_.valid = true;
}

void ModelerModel::collect() {
    if (!running_.valid) return;
    if (running_.future.wait_for(std::chrono::seconds(0)) == std::future_status::timeout) return;
    auto [built, error, sizes] = running_.future.get();
    running_.valid = false;
    evalMs_ = now_ms() - running_.startedMs;
    ++evals_;
    if (built) {
        build_ = std::move(built);
        texSizes_ = std::move(sizes);
        builtFor_ = running_.rev;
        ++buildRev_;
        evalError_.clear();
    } else {
        failedFor_ = running_.rev;
        evalError_ = error;
    }
}

bool ModelerModel::busy() const {
    if (running_.valid) return true;
    if (!is_open() || !valid_) return false;
    return builtFor_ != rev_ && failedFor_ != rev_;
}

void ModelerModel::tick() {
    if (!is_open()) return;
    collect();
    if (running_.valid || !valid_) return;
    if (builtFor_ == rev_ || failedFor_ == rev_) return;
    if (wait_ > 0) {
        --wait_;
        return;
    }
    start_job();
}

void ModelerModel::settle() {
    for (int i = 0; i < 400; ++i) {
        wait_ = 0;
        tick();
        if (running_.valid) {
            running_.future.wait();
            continue;
        }
        if (!busy()) return;
    }
}

// ---- the view mode ---------------------------------------------------------------------------------------------------------------------

bool ModelerModel::set_view_mode(ModelViewMode mode) {
    if (mode == viewMode_) return false;
    viewMode_ = mode;
    ++viewModeRev_;
    return true;
}

const std::map<std::string, std::pair<int, int>>& ModelerModel::view_texture_sizes() {
    if (!build_) texSizes_.clear();
    return texSizes_;
}

// ---- undo ----------------------------------------------------------------------------------------------------------------------------

const ModelerStep* ModelerModel::step(int id) const {
    auto it = steps_.find(id);
    return it == steps_.end() ? nullptr : &it->second;
}

std::string ModelerModel::step_document(int id) const {
    auto it = steps_.find(id);
    return it == steps_.end() ? std::string() : it->second.rel;
}

bool ModelerModel::apply_step(int id, bool forward) {
    auto it = steps_.find(id);
    if (it == steps_.end()) {
        status_ = "That model edit is no longer remembered.";
        return false;
    }
    const ModelerStep& s = it->second;
    if (running_.valid) running_.future.wait();
    collect();
    const std::string keep = rel_;
    rel_ = s.rel;  // write_blob writes the file the step belongs to
    const bool ok = write_blob(forward ? s.after : s.before);
    rel_ = keep;
    if (!ok) return false;
    if (s.rel == rel_) {
        load_from_disk();
        request_eval();
    }
    status_ = std::string(forward ? "Redo: " : "Undo: ") + s.label;
    return true;
}

void ModelerModel::retain_steps(const std::set<int>& keep) {
    for (auto it = steps_.begin(); it != steps_.end();) {
        if (keep.count(it->first))
            ++it;
        else
            it = steps_.erase(it);
    }
}

}  // namespace fa::editor
