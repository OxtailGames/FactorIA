// model.paint.stroke, model.paint.layer and model.paint.info: painting on a model (docs/modeling/MODELING_EDITING.md,
// "Painting"). The kernel is model_paint.cpp, the maps the bake derives model_paint_bake.cpp. A command checks everything it
// was asked before writing, and puts back every file it changed when a later step fails. The end of the file is what a
// live paint tool uses (fa/tooling/model_paint_session.h): it shares the readers above, so a preview and a command agree.
#include <algorithm>
#include <array>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_game_ready.h"
#include "fa/scene/model_select.h"
#include "fa/scene/model_texture.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_paint.h"
#include "fa/tooling/model_paint_session.h"
#include "fa/tooling/project_fs.h"
#include "model_eval_cache.h"
#include "model_paint_bake.h"
#include "model_texture_bake.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

namespace stdfs = std::filesystem;

constexpr const char* kStroke = "model.paint.stroke";
constexpr const char* kLayerCommand = "model.paint.layer";
constexpr const char* kInfo = "model.paint.info";
constexpr std::size_t kChannels = std::size(kPaintChannels);
constexpr std::size_t kMaxLayerName = 64;

// The recorder of the thread (PaintRecorder), which a command that succeeds tells what it changed.
thread_local PaintRecorder* tlsRecorder = nullptr;

// ---- arguments -----------------------------------------------------------------------------------------------------------

std::vector<std::string> channel_names() {
    std::vector<std::string> out;
    for (const PaintChannel c : kPaintChannels) out.push_back(paint_channel_name(c));
    return out;
}

std::string model_path_arg(const char* command, const Json& a) {
    const std::string arg = tooling_detail::arg_string(a, "path", true);
    auto norm = fs::normalize_checked(arg);
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/") || !ends_with(to_lower(*norm), kModelDocSuffix))
        arg_error(command, "/path", "'" + arg + "' is not a model document under assets/.",
                  "Model documents look like \"assets/models/door.model.json\".");
    return *norm;
}

float number_arg(const char* command, const Json& v, const std::string& pointer, double lo, double hi) {
    const double n = v.is_number() ? v.get<double>() : std::nan("");
    if (!(n >= lo && n <= hi))
        arg_error(command, pointer, std::format("expected a number from {} to {}.", lo, hi),
                  "Give a number in that range.");
    return float(n);
}

float number_or(const char* command, const Json& a, const char* key, float def, double lo, double hi) {
    const auto it = a.find(key);
    return it == a.end() || it->is_null() ? def : number_arg(command, *it, std::string("/") + key, lo, hi);
}

Vec3 vec3_arg(const char* command, const Json& v, const std::string& pointer) {
    if (!v.is_array() || v.size() != 3) arg_error(command, pointer, "expected [x, y, z].", "Metres in model space.");
    Vec3 out;
    out.x = number_arg(command, v[0], pointer + "/0", -kPaintMaxCoordinate, kPaintMaxCoordinate);
    out.y = number_arg(command, v[1], pointer + "/1", -kPaintMaxCoordinate, kPaintMaxCoordinate);
    out.z = number_arg(command, v[2], pointer + "/2", -kPaintMaxCoordinate, kPaintMaxCoordinate);
    return out;
}

std::vector<Vec3> points_arg(const char* command, const Json& a, const char* key) {
    std::vector<Vec3> out;
    const auto it = a.find(key);
    if (it == a.end() || it->is_null()) return out;
    const std::string pointer = std::string("/") + key;
    if (!it->is_array()) arg_error(command, pointer, "expected a list of [x, y, z].", "[[0, 0.5, 0.5]]");
    if (it->size() > std::size_t(kPaintMaxPoints))
        arg_error(command, pointer,
                  std::format("{} entries are more than the {} of one stroke.", it->size(), kPaintMaxPoints),
                  "Send the stroke in pieces.");
    out.reserve(it->size());
    for (std::size_t i = 0; i < it->size(); ++i)
        out.push_back(vec3_arg(command, (*it)[i], pointer + "/" + std::to_string(i)));
    return out;
}

// What goes on each channel.
struct Paint {
    std::array<std::optional<PaintValue>, kChannels> value;
    bool any() const {
        return std::any_of(value.begin(), value.end(), [](const auto& v) { return v.has_value(); });
    }
};

std::size_t channel_arg(const char* command, const std::string& name, const std::string& pointer) {
    const auto c = parse_paint_channel(name);
    if (!c)
        arg_error(command, pointer, "unknown channel '" + name + "'.",
                  "Channels: " + join(channel_names(), ", ") + "." + did_you_mean(name, channel_names()));
    return std::size_t(*c);
}

// `paint`, `erase` and `opacity`. With a stencil and neither: the picture itself on the base colour.
Paint paint_args(const char* command, const Json& a, bool stencil) {
    Paint out;
    const float opacity = number_or(command, a, "opacity", 1.0f, 0, 1);
    if (const auto it = a.find("paint"); it != a.end() && !it->is_null()) {
        if (!it->is_object())
            arg_error(command, "/paint", "expected {channel: value}.", "{\"base\": \"#c03020\", \"roughness\": 0.3}");
        for (auto p = it->begin(); p != it->end(); ++p) {
            const std::size_t c = channel_arg(command, p.key(), "/paint/" + p.key());
            PaintValue v;
            v.opacity = opacity;
            v.grey = paint_channel_is_grey(PaintChannel(c));
            if (v.grey) {
                const float g = number_arg(command, p.value(), "/paint/" + p.key(), 0, 1);
                v.color = {g, g, g, 1};
            } else {
                const Color colour = colour_arg(command, p.value(), "/paint/" + p.key());
                v.color = {colour.r, colour.g, colour.b, colour.a};
            }
            out.value[c] = v;
        }
    }
    if (const auto it = a.find("erase"); it != a.end() && !it->is_null()) {
        if (!it->is_array()) arg_error(command, "/erase", "expected a list of channels.", "[\"base\"]");
        for (std::size_t i = 0; i < it->size(); ++i) {
            const std::string pointer = "/erase/" + std::to_string(i);
            const Json& name = (*it)[i];
            if (!name.is_string()) arg_error(command, pointer, "expected a channel name.", "[\"base\"]");
            const std::size_t c = channel_arg(command, name.get<std::string>(), pointer);
            if (out.value[c] && !out.value[c]->erase)
                arg_error(command, pointer, "the channel '" + name.get<std::string>() + "' is both painted and erased.",
                          "Leave it out of `paint` or out of `erase`.");
            PaintValue v;
            v.opacity = opacity;
            v.erase = true;
            v.grey = paint_channel_is_grey(PaintChannel(c));
            out.value[c] = v;
        }
    }
    if (!out.any() && stencil) {
        PaintValue v;
        v.opacity = opacity;
        out.value[std::size_t(PaintChannel::Base)] = v;
    }
    if (!out.any())
        arg_error(command, "", "nothing to paint.", "Give `paint` ({\"base\": \"#c03020\"}) or `erase` ([\"base\"]).");
    return out;
}

PaintMask mask_args(const char* command, const Json& a) {
    PaintMask out;
    if (const auto it = a.find("parts"); it != a.end() && !it->is_null()) {
        if (!it->is_array()) arg_error(command, "/parts", "expected a list of part names.", "[\"body\"]");
        for (std::size_t i = 0; i < it->size(); ++i) {
            if (!(*it)[i].is_string())
                arg_error(command, "/parts/" + std::to_string(i), "expected a part name.", "[\"body\"]");
            out.parts.push_back((*it)[i].get<std::string>());
        }
    }
    if (const auto it = a.find("faces"); it != a.end() && !it->is_null()) out.faces = *it;
    return out;
}

PaintStencil stencil_args(const std::string& projectDir, const Json& s) {
    if (!s.is_object())
        arg_error(kStroke, "/stencil", "expected an object.",
                  "{\"image\": \"assets/decals/logo.png\", \"position\": [0, 0, 0.5], \"size\": 0.3}");
    check_arg_keys(kStroke, s, "/stencil", {"image", "position", "normal", "size", "rotation", "depth", "maxAngle"});
    PaintStencil out;
    const auto image = s.find("image");
    if (image == s.end() || !image->is_string())
        arg_error(kStroke, "/stencil/image", "expected the path of a picture of the project.",
                  "\"assets/decals/logo.png\"");
    const std::string rel = image->get<std::string>();
    auto path = resolve_project_path(projectDir, rel);
    std::error_code ec;
    if (!path.ok() || !stdfs::is_regular_file(*path, ec))
        arg_error(kStroke, "/stencil/image", "'" + rel + "' is not a file of the project.",
                  "Make a picture first (assets.generate_texture, image.create) and name its path.");
    auto loaded = load_image(*path, project_import_limits(projectDir));
    if (!loaded.ok()) arg_error(kStroke, "/stencil/image", loaded.error().message, loaded.error().hint);
    out.image = std::move(*loaded);
    const auto position = s.find("position");
    if (position == s.end()) arg_error(kStroke, "/stencil/position", "it is missing.", "[0, 0, 0.5]");
    out.position = vec3_arg(kStroke, *position, "/stencil/position");
    if (const auto n = s.find("normal"); n != s.end() && !n->is_null()) {
        if (n->is_string()) {
            bool found = false;
            std::vector<std::string> names;
            for (const auto& [name, v] : model_named_directions()) {
                names.push_back(name);
                if (name == n->get<std::string>()) {
                    out.normal = v;
                    found = true;
                }
            }
            if (!found)
                arg_error(kStroke, "/stencil/normal", "'" + n->get<std::string>() + "' is not a direction.",
                          join(names, ", ") + " or [x, y, z]." + did_you_mean(n->get<std::string>(), names));
        } else {
            out.normal = vec3_arg(kStroke, *n, "/stencil/normal");
        }
        if (!(length(out.normal) > 1e-6f))
            arg_error(kStroke, "/stencil/normal", "it is the zero vector.", "[0, 0, 1] or \"front\".");
    }
    const auto size = s.find("size");
    if (size == s.end()) arg_error(kStroke, "/stencil/size", "it is missing.", "Metres: 0.3 or [0.4, 0.25].");
    if (size->is_array() && size->size() == 2) {
        out.size = {number_arg(kStroke, (*size)[0], "/stencil/size/0", 1e-4, kPaintMaxRadius),
                    number_arg(kStroke, (*size)[1], "/stencil/size/1", 1e-4, kPaintMaxRadius)};
    } else {
        const float side = number_arg(kStroke, *size, "/stencil/size", 1e-4, kPaintMaxRadius);
        out.size = {side, side};
    }
    out.rotation = number_or(kStroke, s, "rotation", 0, -360, 360);
    out.depth = number_or(kStroke, s, "depth", 0, 0, kPaintMaxRadius);
    out.maxAngle = number_or(kStroke, s, "maxAngle", 75, 0, 180);
    return out;
}

// ---- files ---------------------------------------------------------------------------------------------------------------

std::optional<std::string> bytes_of(const std::string& projectDir, const std::string& rel) {
    auto path = resolve_project_path(projectDir, rel);
    if (!path.ok()) return std::nullopt;
    return tooling_detail::read_file(*path);
}

// The files a command may write, as they were: to put them back when a step fails, and to say which ones changed.
class Journal {
public:
    explicit Journal(std::string projectDir) : dir_(std::move(projectDir)) {
        manifest_ = bytes_of(dir_, assets::kManifestFile);
    }
    // `source`: somebody's work (a document, a layer's picture), which the undo of a paint tool must not overwrite.
    void keep(const std::string& rel, bool source = false) {
        if (rel.empty()) return;
        const auto [at, added] = seen_.try_emplace(rel, files_.size());
        if (!added) {
            files_[at->second].source = files_[at->second].source || source;
            return;
        }
        ProjectRootGuard root(dir_);
        files_.push_back({rel, bytes_of(dir_, rel), assets::entry(rel), source});
    }
    // What changed, added to what earlier commands under the same recorder did.
    void record(std::vector<PaintFileChange>& out) const {
        ProjectRootGuard root(dir_);
        for (const File& f : files_) {
            std::optional<std::string> now = bytes_of(dir_, f.rel);
            Json entry = assets::entry(f.rel);
            if (now == f.before && entry == f.entry) continue;
            std::shared_ptr<const std::string> after;
            if (now) after = std::make_shared<const std::string>(std::move(*now));
            const auto known =
                std::find_if(out.begin(), out.end(), [&f](const PaintFileChange& c) { return c.path == f.rel; });
            if (known != out.end()) {
                known->source = known->source || f.source;
                known->after = std::move(after);
                known->entryAfter = std::move(entry);
                continue;
            }
            PaintFileChange change;
            change.path = f.rel;
            change.source = f.source;
            if (f.before) change.before = std::make_shared<const std::string>(*f.before);
            change.after = std::move(after);
            change.entryBefore = f.entry;
            change.entryAfter = std::move(entry);
            out.push_back(std::move(change));
        }
    }
    std::vector<std::string> changed() const {
        std::vector<std::string> out;
        for (const File& f : files_)
            if (bytes_of(dir_, f.rel) != f.before) out.push_back(f.rel);
        if (bytes_of(dir_, assets::kManifestFile) != manifest_) out.push_back(assets::kManifestFile);
        std::sort(out.begin(), out.end());
        return out;
    }
    // Puts the files and their records back; returns the ones that could not be.
    std::vector<std::string> restore() {
        std::vector<std::string> failed;
        for (const File& f : files_) {
            auto path = resolve_project_path(dir_, f.rel);
            if (!path.ok()) continue;
            if (bytes_of(dir_, f.rel) != f.before) {
                std::error_code ec;
                if (f.before) {
                    if (!tooling_detail::write_file(*path, *f.before)) failed.push_back(f.rel);
                } else if (stdfs::remove(*path, ec); ec) {
                    failed.push_back(f.rel);
                }
            }
            ProjectRootGuard root(dir_);
            if (assets::entry(f.rel) != f.entry) {
                const auto done = assets::update_entry(f.rel, [&f](Json& e) { e = f.entry; });
                if (!done.ok()) failed.push_back(assets::kManifestFile);
            }
        }
        restore_manifest_bytes();
        return failed;
    }

private:
    // The records are back. When the manifest says what it said, its own bytes come back too: putting records back can move
    // them, or leave an empty manifest where there was none.
    void restore_manifest_bytes() const {
        const auto now = bytes_of(dir_, assets::kManifestFile);
        if (!now || now == manifest_) return;
        const auto records = [](const std::optional<std::string>& text) {
            // (compared without regard to the order of keys)
            nlohmann::json j = text ? nlohmann::json::parse(*text, nullptr, false) : nlohmann::json::object();
            if (!j.is_object()) return nlohmann::json();
            if (!j.contains("assets")) j["assets"] = nlohmann::json::object();
            j.erase("format");
            return j;
        };
        const nlohmann::json before = records(manifest_);
        if (before.is_null() || records(now) != before) return;
        const auto path = resolve_project_path(dir_, assets::kManifestFile);
        if (!path.ok()) return;
        std::error_code ec;
        if (manifest_)
            tooling_detail::write_file(*path, *manifest_);
        else
            stdfs::remove(*path, ec);
    }

    struct File {
        std::string rel;
        std::optional<std::string> before;
        Json entry;
        bool source = false;
    };
    std::string dir_;
    std::map<std::string, std::size_t> seen_;  // rel -> its place in files_
    std::vector<File> files_;
    std::optional<std::string> manifest_;
};

std::optional<Json> read_json(const std::string& projectDir, const std::string& rel) {
    const auto text = bytes_of(projectDir, rel);
    if (!text) return std::nullopt;
    auto parsed = parse_json(*text, rel);
    if (!parsed.ok() || !parsed->is_object())
        fail("invalid_document", rel + (parsed.ok() ? ": not an object." : ": " + parsed.error().message),
             "Fix the file, or delete it: the next model bake writes a new one.");
    return std::move(*parsed);
}

std::string text_of(const Json& object, const char* key) {
    const auto it = object.is_object() ? object.find(key) : object.end();
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// A field of a document somebody may have edited by hand: `def` when it is not there.
Json field(const Json& object, const char* key, Json def) {
    const auto it = object.is_object() ? object.find(key) : object.end();
    return it != object.end() ? *it : std::move(def);
}

int int_of(const Json& object, const char* key) {
    const Json v = field(object, key, 0);
    const double n = v.is_number() ? v.get<double>() : 0;
    return n >= 0 && n <= kModelTextureMaxSize ? int(n) : 0;
}

// The layers of an image document that are the user's (not the "model: ..." ones), bottom first.
std::vector<Json> user_layers(const Json& document) {
    std::vector<Json> out;
    const auto layers = document.find("layers");
    if (layers == document.end() || !layers->is_array()) return out;
    for (const Json& l : *layers)
        if (l.is_object() && !starts_with(text_of(l, "name"), "model:")) out.push_back(l);
    return out;
}

// Writes `layers` as the user's layers of `document`, leaving the model's where they are.
void set_user_layers(Json& document, const std::vector<Json>& layers) {
    Json out = Json::array();
    std::size_t next = 0;
    if (const auto old = document.find("layers"); old != document.end() && old->is_array())
        for (const Json& l : *old) {
            if (!l.is_object() || starts_with(text_of(l, "name"), "model:"))
                out.push_back(l);
            else if (next < layers.size())
                out.push_back(layers[next++]);
        }
    while (next < layers.size()) out.push_back(layers[next++]);
    document["layers"] = out;
}

int layer_at(const std::vector<Json>& layers, const std::string& name) {
    for (std::size_t i = 0; i < layers.size(); ++i)
        if (text_of(layers[i], "name") == name) return int(i);
    return -1;
}

// ---- the model -----------------------------------------------------------------------------------------------------------

struct Model {
    std::string rel;
    Json before, json;  // the document as it is, and textured
    ModelDoc doc;       // of `json`, with the knobs of the last bake
    ModelKnobValues knobs;
    std::string output, texDoc;
    std::vector<std::string> names;  // the user's layers, bottom first
    bool textureExists = false;
};

ModelDoc parse_checked(const Json& json, const std::string& rel, const ModelKnobValues* knobs, const char* after) {
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(json, rel, &issues, knobs);
    if (!doc.ok()) fail("invalid_document", doc.error().message + after, doc.error().hint);
    return std::move(*doc);
}

Model open_model(const std::string& projectDir, const std::string& rel) {
    Model m;
    m.rel = rel;
    const auto text = bytes_of(projectDir, rel);
    if (!text) {
        const std::vector<std::string> all = list_model_documents(projectDir);
        fail("not_found", "'" + rel + "' does not exist.",
             all.empty() ? "Make one with model.create {\"path\":\"" + rel + "\"}."
                         : did_you_mean(rel, all) + " Model documents: " + join(all, ", ") + ".");
    }
    auto parsed = parse_json(*text, rel);
    if (!parsed.ok() || !parsed->is_object())
        fail("invalid_document", parsed.ok() ? rel + ": the document is not an object." : parsed.error().message,
             "Fix the file; schemas/model.schema.json describes the format.");
    m.before = *parsed;
    m.json = std::move(*parsed);
    {
        ProjectRootGuard root(projectDir);
        ModelDoc disk = parse_checked(m.before, rel, nullptr, "");
        ModelBakeStatus status;
        status.output = model_document_output(disk, rel);
        std::string dropped;
        m.knobs = model_paint_detail::recorded_knobs(projectDir, rel, disk, status, dropped);
        // like model.texture: painting needs the texture atlas
        if (!m.json.contains("texturing")) {
            m.json["texturing"] = Json::object();
            if (!m.json.contains("uv")) m.json["uv"] = Json::object({{"method", "unwrap"}});
        }
        m.doc = parse_checked(m.json, rel, m.knobs.empty() ? nullptr : &m.knobs,
                              " Painting needs a `texturing` section on the model. Nothing was written.");
    }
    m.output = model_document_output(m.doc, rel);
    m.texDoc = model_texture_detail::document_path(m.doc, m.output);
    if (const auto texture = read_json(projectDir, m.texDoc)) {
        m.textureExists = true;
        for (const Json& l : user_layers(*texture)) m.names.push_back(text_of(l, "name"));
    } else {
        m.names = {model_paint_detail::kPaintLayer};
    }
    return m;
}

std::string no_layer_hint(const Model& m, const std::string& name) {
    return (m.names.empty() ? std::string("The model has no layer of yours.")
                            : "Layers: " + join(m.names, ", ") + "." + did_you_mean(name, m.names)) +
           " model.paint.layer {\"op\":\"add\",\"layer\":\"" + name + "\"} makes one.";
}

// Every file a bake of the model or a change of its painted layers may write.
void keep_files(Journal& journal, const std::string& projectDir, const Model& m) {
    journal.keep(m.rel, true);
    journal.keep(m.output);
    for (const std::string& f : model_expected_extras(m.doc, m.output)) journal.keep(f);
    for (const std::string& f : model_texture_detail::layer_files(m.doc, m.output)) journal.keep(f);
    for (const std::string& f : model_paint_detail::derived_files(m.output)) journal.keep(f);
    {
        ProjectRootGuard root(projectDir);
        const Json entry = assets::entry(m.output);
        const Json prov = entry.is_object() ? entry.value("provenance", Json()) : Json();
        const Json extras = prov.is_object() ? prov.value("extras", Json()) : Json();
        if (extras.is_array())
            for (const Json& e : extras)
                if (e.is_string()) journal.keep(e.get<std::string>());
    }
    journal.keep(model_texture_detail::output_stem(m.output) + ".paint.png", true);
    for (const PaintChannel c : kPaintChannels) {
        const std::string rel = model_paint_detail::channel_document(m.doc, m.output, c);
        journal.keep(rel, true);
        auto loaded = load_image_document(projectDir, rel);
        journal.keep(image_document_output(loaded.ok() ? *loaded : ImageDocument{}, rel));
        const auto text = bytes_of(projectDir, rel);
        if (!text) continue;
        const auto json = parse_json(*text, rel);
        if (!json.ok() || !json->is_object()) continue;
        for (const Json& l : user_layers(*json)) journal.keep(text_of(l, "source"), true);
    }
}

void add_warnings(std::vector<std::string>& to, const std::vector<std::string>& from) {
    for (const std::string& w : from)
        if (std::find(to.begin(), to.end(), w) == to.end()) to.push_back(w);
}

void bake(const std::string& projectDir, Journal& journal, const Model& m, const ModelBuild* build, bool keepLayers,
          bool overwrite, std::vector<std::string>& warnings) {
    ModelBakeOptions options;
    options.overwrite = overwrite;
    options.build = build;
    options.keepTextureLayers = keepLayers;
    // which LOD and collider files there are is only known once the model is evaluated
    options.beforeWrite = [&journal](const std::vector<std::string>& files) {
        for (const std::string& f : files) journal.keep(f);
    };
    auto done = bake_model_document(projectDir, m.rel, options);
    if (!done.ok()) fail("failed", done.error().message, done.error().hint);
    add_warnings(warnings, done->warnings);
}

// Writes the document and the .glb as they must be before anything is painted: the atlas, the texture document.
void write_model(const std::string& projectDir, Journal& journal, const Model& m, const ModelBuild* build,
                 bool overwrite, std::vector<std::string>& warnings) {
    const bool changed = m.json != m.before;
    const bool fresh = !changed && model_bake_status(projectDir, m.rel).state == ModelBakeState::Fresh;
    require_usable_manifest(projectDir);
    if (changed) {
        std::string err;
        if (!tooling_detail::write_file(project_write_file(projectDir, m.rel), dump_json(m.json), &err))
            fail("failed", "Cannot write '" + m.rel + "': " + err, "Check that the folder is writable.");
    }
    if (!fresh) bake(projectDir, journal, m, build, false, overwrite, warnings);
}

// ---- layers --------------------------------------------------------------------------------------------------------------

void write_picture(const std::string& projectDir, Journal& journal, const std::string& rel, const Image& image) {
    journal.keep(rel, true);
    const std::vector<std::uint8_t> png = encode_png(image);
    std::string err;
    if (!tooling_detail::write_file(project_write_file(projectDir, rel),
                                    {reinterpret_cast<const char*>(png.data()), png.size()}, &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
}

Image transparent(int size) {
    Image out;
    out.width = out.height = size;
    out.rgba.assign(std::size_t(size) * std::size_t(size) * 4, 0);
    return out;
}

// A new, blank picture for a layer: a name no file has yet.
std::string new_layer_picture(const std::string& projectDir, Journal& journal, const Model& m, PaintChannel channel,
                              const std::string& layer, int size) {
    std::string slug = tooling_detail::slugify(layer, '_');
    if (slug.empty()) slug = "layer";
    std::string base = model_texture_detail::output_stem(m.output) + ".";
    if (channel != PaintChannel::Base)
        base += std::string(paint_channel_name(channel)) + "_" + slug;
    else
        base += layer == model_paint_detail::kPaintLayer ? std::string("paint") : "layer_" + slug;
    std::string rel = base + ".png";
    for (int n = 2; bytes_of(projectDir, rel); ++n) rel = base + "_" + std::to_string(n) + ".png";
    write_picture(projectDir, journal, rel, transparent(size));
    return rel;
}

// One channel's image document while it is being changed.
struct ChannelDoc {
    PaintChannel channel = PaintChannel::Base;
    std::string rel;
    Json before, json;
    bool created = false;
};

std::optional<ChannelDoc> open_channel(const std::string& projectDir, const Model& m, PaintChannel channel) {
    ChannelDoc c;
    c.channel = channel;
    c.rel = model_paint_detail::channel_document(m.doc, m.output, channel);
    if (channel != PaintChannel::Base && !model_paint_detail::is_paint_document(projectDir, c.rel, channel))
        return std::nullopt;
    auto json = read_json(projectDir, c.rel);
    if (!json) return std::nullopt;
    c.before = *json;
    c.json = std::move(*json);
    return c;
}

ChannelDoc new_channel(const std::string& projectDir, const Model& m, PaintChannel channel, int size) {
    ChannelDoc c;
    c.channel = channel;
    c.rel = model_paint_detail::channel_document(m.doc, m.output, channel);
    c.created = true;
    {
        ProjectRootGuard root(projectDir);
        const std::string name = paint_channel_name(channel);
        c.json = model_paint_detail::new_channel_document(projectDir, c.rel, channel, m.output, size,
                                                          "Painting the " + name + " channel would write",
                                                          ", or leave `" + name + "` out of `paint`");
    }
    return c;
}
// Gives a channel's document the layers of the texture's, by name and in its order.
void sync_layers(const std::string& projectDir, Journal& journal, const Model& m, const Json& base, ChannelDoc& c,
                 int size) {
    const std::vector<Json> mine = user_layers(c.json);
    std::vector<Json> out;
    std::set<std::string> names;
    for (const Json& l : user_layers(base)) {
        const std::string name = text_of(l, "name");
        names.insert(name);
        if (const int at = layer_at(mine, name); at >= 0) {
            out.push_back(mine[std::size_t(at)]);
            continue;
        }
        Json layer = Json::object({{"kind", "pixels"}, {"name", name}});
        layer["source"] = new_layer_picture(projectDir, journal, m, c.channel, name, size);
        for (const char* key : {"opacity", "blend", "visible"})
            if (l.contains(key)) layer[key] = l[key];
        out.push_back(layer);
    }
    for (const Json& l : mine)
        if (!names.contains(text_of(l, "name"))) out.push_back(l);
    set_user_layers(c.json, out);
    c.json["width"] = size;
    c.json["height"] = size;
}

void save_channel(const std::string& projectDir, Journal& journal, const ChannelDoc& c) {
    journal.keep(c.rel, true);
    if (c.created || c.json != c.before) {
        auto saved = save_image_document(projectDir, c.rel, c.json, true);
        if (!saved.ok()) fail("failed", c.rel + ": " + saved.error().message, saved.error().hint);
    } else {
        auto done = bake_image_document(projectDir, c.rel, {true});
        if (!done.ok()) fail("failed", c.rel + ": " + done.error().message, done.error().hint);
    }
}

// The layer's kind must be one that holds pixels where the atlas is.
void check_paintable(const std::string& rel, const Json& layer) {
    const auto at = [&layer](const char* key) {
        const auto it = layer.find(key);
        return it != layer.end() && !(it->is_number() && it->get<double>() == 0);
    };
    if (text_of(layer, "kind") != "pixels" || text_of(layer, "source").empty() || at("x") || at("y"))
        fail("invalid_argument",
             "The layer '" + text_of(layer, "name") + "' of '" + rel +
                 "' cannot be painted on: it is not a pixels "
                 "layer at the top-left corner of the picture.",
             "Paint on another layer, or make one with model.paint.layer op \"add\".");
    const std::string source = text_of(layer, "source");
    if (!ends_with(to_lower(source), ".png"))
        fail("invalid_argument",
             "The layer '" + text_of(layer, "name") + "' of '" + rel + "' cannot be painted on: its picture '" +
                 source + "' is not a .png, and painting writes PNG.",
             "Save a .png copy of it and set the layer's `source` to the copy, or paint on another layer "
             "(model.paint.layer op \"add\" makes one).");
}

// The top-left `width` x `height` of `from` over the top-left of `to`.
void copy_corner(const Image& from, Image& to, int width, int height) {
    for (int y = 0; y < height; ++y)
        std::copy_n(&from.rgba[std::size_t(y) * std::size_t(from.width) * 4], std::size_t(width) * 4,
                    &to.rgba[std::size_t(y) * std::size_t(to.width) * 4]);
}

// Paints on a layer's picture. The atlas is its top-left corner: a picture of another size (texturing.size changed) keeps
// all its pixels, and one smaller than the atlas grows to it.
PaintRect paint_layer(const std::string& projectDir, Journal& journal, const ChannelDoc& c, const std::string& layer,
                      const PaintCoverage& coverage, const PaintValue& value, std::vector<std::string>& warnings) {
    const std::vector<Json> layers = user_layers(c.json);
    const Json& l = layers[std::size_t(layer_at(layers, layer))];
    check_paintable(c.rel, l);
    const std::string source = text_of(l, "source");
    const int size = coverage.size;
    Image image = transparent(size);
    bool changed = true;  // there is no file yet
    if (bytes_of(projectDir, source)) {
        const ImportLimits limits = project_import_limits(projectDir);
        auto loaded = load_image(project_file(projectDir, source), limits);
        if (!loaded.ok()) fail("failed", source + ": " + loaded.error().message, loaded.error().hint);
        image = std::move(*loaded);
        changed = false;
        if (image.width < size || image.height < size) {
            const int width = std::max(image.width, size), height = std::max(image.height, size);
            if (auto ok = check_image_size(limits, width, height, source); !ok.ok())
                fail("failed", ok.error().message, ok.error().hint);
            Image grown;
            grown.width = width;
            grown.height = height;
            grown.rgba.assign(std::size_t(width) * std::size_t(height) * 4, 0);
            copy_corner(image, grown, image.width, image.height);
            image = std::move(grown);
            changed = true;
        }
    }
    PaintRect rect;
    if (image.width == size && image.height == size) {
        auto painted = paint_apply(image, coverage, value);
        if (!painted.ok()) fail("failed", painted.error().message, painted.error().hint);
        rect = *painted;
    } else {
        Image corner = transparent(size);
        copy_corner(image, corner, size, size);
        auto painted = paint_apply(corner, coverage, value);
        if (!painted.ok()) fail("failed", painted.error().message, painted.error().hint);
        rect = *painted;
        copy_corner(corner, image, size, size);
        add_warnings(
            warnings,
            {std::format("'{}' is {}x{} and the atlas {}x{}: only its top-left {}x{} is on the model. The rest "
                         "is kept, and shows again with the larger texturing.size.",
                         source, image.width, image.height, size, size, size, size)});
    }
    if (!rect.empty() || changed) write_picture(projectDir, journal, source, image);
    return rect;
}

PaintRect join_rects(PaintRect a, PaintRect b) {
    if (a.empty()) return b;
    if (b.empty()) return a;
    const int x = std::min(a.x, b.x), y = std::min(a.y, b.y);
    return {x, y, std::max(a.x + a.width, b.x + b.width) - x, std::max(a.y + a.height, b.y + b.height) - y};
}

// Runs `change` with a journal of the model's files: a failure puts them all back.
template <class F>
Json with_journal(const std::string& projectDir, const Model& m, F&& change) {
    Journal journal(projectDir);
    keep_files(journal, projectDir, m);
    const auto undo = [&journal] {
        const std::vector<std::string> failed = journal.restore();
        return failed.empty() ? std::string(" Nothing was changed.")
                              : " These files could not be put back: " + join(failed, ", ") + ".";
    };
    try {
        Json result = change(journal);
        result["files"] = journal.changed();
        if (tlsRecorder) journal.record(tlsRecorder->files());
        return result;
    } catch (const CommandError& e) {
        const std::string undone = undo();
        throw CommandError(e.code, e.what() + undone, e.hint, e.data);
    } catch (...) {
        undo();
        throw;
    }
}

// ---- model.paint.stroke, and fill ----------------------------------------------------------------------------------------

// Puts `paint` on a layer: over the texels of a stroke, or of a fill when `stroke` is null.
// Whether two evaluations give the same canvas: everything PaintCanvas::prepare reads.
bool same_geometry(const MeshData& a, const MeshData& b) {
    if (a.positions != b.positions || a.normals != b.normals || a.uvs != b.uvs || a.indices != b.indices ||
        a.submeshes.size() != b.submeshes.size())
        return false;
    for (std::size_t i = 0; i < a.submeshes.size(); ++i) {
        const MeshSubmesh &l = a.submeshes[i], &r = b.submeshes[i];
        if (l.start != r.start || l.count != r.count || l.part != r.part || l.material.name != r.material.name)
            return false;
    }
    return true;
}

// The canvas an open brush session holds, for the command that writes the stroke it previewed: preparing it again took as
// long again. Weak: nothing is kept in memory once no brush is open.
struct HeldCanvas {
    std::mutex mutex;  // a session is opened on a worker thread
    std::weak_ptr<const MeshData> mesh;
    std::weak_ptr<const PaintCanvas> canvas;
    int size = 0, bleed = 0;
    std::uint64_t reused = 0;
};

HeldCanvas& held_canvas() {
    static HeldCanvas held;
    return held;
}

void hold_canvas(const std::shared_ptr<const MeshData>& mesh, const std::shared_ptr<const PaintCanvas>& canvas,
                 int size, int bleed) {
    HeldCanvas& held = held_canvas();
    const std::scoped_lock lock(held.mutex);
    held.mesh = mesh;
    held.canvas = canvas;
    held.size = size;
    held.bleed = bleed;
}

// The held canvas when it is the one `mesh` would give at this size, else a new one.
Result<std::shared_ptr<const PaintCanvas>> canvas_for(const MeshData& mesh, int size, int bleed) {
    HeldCanvas& held = held_canvas();
    std::shared_ptr<const MeshData> other;
    std::shared_ptr<const PaintCanvas> canvas;
    {
        const std::scoped_lock lock(held.mutex);
        if (held.size == size && held.bleed == bleed) {
            other = held.mesh.lock();
            canvas = held.canvas.lock();
        }
    }
    if (other && canvas && same_geometry(*other, mesh)) {
        const std::scoped_lock lock(held.mutex);
        ++held.reused;
        return canvas;
    }
    auto made = PaintCanvas::prepare(mesh, size, bleed);
    if (!made.ok()) return made.error();
    return std::shared_ptr<const PaintCanvas>(std::make_shared<const PaintCanvas>(std::move(*made)));
}

Json paint_model(const std::string& projectDir, Model& m, const std::string& layer, const Paint& paint,
                 const PaintStroke* stroke, const PaintMask& mask, bool overwrite) {
    std::optional<ModelBuild> build;
    PaintCoverage coverage;
    int size = 0;
    {
        ProjectRootGuard root(projectDir);
        auto built = model_eval_cache::evaluate(projectDir, m.rel, m.json, m.knobs, m.doc);
        if (!built.ok()) fail("failed", m.rel + ": " + built.error().message, built.error().hint);
        build = std::move(*built);
    }
    {
        int bleed = 0;
        model_texture_detail::atlas_size(m.doc, *build, size, bleed);
        auto canvas = canvas_for(build->data, size, bleed);
        if (!canvas.ok()) fail("failed", m.rel + ": " + canvas.error().message, canvas.error().hint);
        auto covered = stroke ? (*canvas)->stroke(*stroke) : (*canvas)->fill(mask);
        if (!covered.ok()) fail("invalid_argument", covered.error().message, covered.error().hint);
        coverage = std::move(*covered);
    }
    Json channels = Json::array();
    for (std::size_t c = 0; c < kChannels; ++c)
        if (paint.value[c]) channels.push_back(paint_channel_name(PaintChannel(c)));
    Json result = Json::object({{"path", m.rel}, {"output", m.output}, {"layer", layer}, {"channels", channels}});
    result["size"] = size;
    result["texels"] = coverage.surface;
    if (coverage.texels.empty()) {
        result["files"] = Json::array();
        result["warnings"] = Json::array({"Nothing was painted: no surface is that close. Check the points (model "
                                          "space, metres), `radius`, `parts`, "
                                          "`faces`; model.info lists each part's bounds."});
        return result;
    }
    // a layer that cannot be painted on is refused before the bake, which would fail on it in words about the document
    for (std::size_t c = 0; c < kChannels; ++c) {
        if (!paint.value[c]) continue;
        const auto doc = open_channel(projectDir, m, PaintChannel(c));
        if (!doc) continue;
        const std::vector<Json> layers = user_layers(doc->json);
        if (const int at = layer_at(layers, layer); at >= 0) check_paintable(doc->rel, layers[std::size_t(at)]);
    }
    return with_journal(projectDir, m, [&](Journal& journal) {
        std::vector<std::string> warnings;
        write_model(projectDir, journal, m, &*build, overwrite, warnings);
        auto base = open_channel(projectDir, m, PaintChannel::Base);
        if (!base) fail("failed", "The bake did not make '" + m.texDoc + "'.", "Report this as an engine bug.");
        if (layer_at(user_layers(base->json), layer) < 0) {
            std::vector<Json> layers = user_layers(base->json);
            Json added = Json::object({{"kind", "pixels"}, {"name", layer}});
            added["source"] = new_layer_picture(projectDir, journal, m, PaintChannel::Base, layer, size);
            layers.push_back(added);
            set_user_layers(base->json, layers);
        }
        PaintRect rect;
        bool model = base->json != base->before;  // the .glb must be baked again
        std::vector<ChannelDoc> others;
        for (std::size_t c = 0; c < kChannels; ++c) {
            if (!paint.value[c]) continue;
            const PaintChannel channel = PaintChannel(c);
            if (channel == PaintChannel::Base) {
                rect = join_rects(rect,
                                  paint_layer(projectDir, journal, *base, layer, coverage, *paint.value[c], warnings));
                continue;
            }
            auto doc = open_channel(projectDir, m, channel);
            if (!doc) {
                if (paint.value[c]->erase) {  // nothing was ever painted there
                    const std::string other = model_paint_detail::channel_document(m.doc, m.output, channel);
                    if (bytes_of(projectDir, other))
                        warnings.push_back("'" + other + "' was not made by model.paint: nothing was erased in it.");
                    continue;
                }
                doc = new_channel(projectDir, m, channel, size);
            }
            sync_layers(projectDir, journal, m, base->json, *doc, size);
            rect = join_rects(rect, paint_layer(projectDir, journal, *doc, layer, coverage, *paint.value[c], warnings));
            others.push_back(std::move(*doc));
        }
        save_channel(projectDir, journal, *base);
        for (const ChannelDoc& doc : others) save_channel(projectDir, journal, doc);
        if (model || !others.empty()) bake(projectDir, journal, m, &*build, true, overwrite, warnings);
        result["rect"] = Json::object({{"x", rect.x}, {"y", rect.y}, {"width", rect.width}, {"height", rect.height}});
        result["warnings"] = warnings;
        return result;
    });
}

// The brush of a stroke: everything but its path.
PaintStroke brush_args(const std::string& projectDir, const Json& a) {
    PaintStroke stroke;
    stroke.radius = number_or(kStroke, a, "radius", 0.05f, 1e-5, kPaintMaxRadius);
    stroke.hardness = number_or(kStroke, a, "hardness", 0.5f, 0, 1);
    stroke.maxAngle = number_or(kStroke, a, "maxAngle", 100, 0, 180);
    if (const auto it = a.find("mirror"); it != a.end() && !it->is_null()) {
        const Json list = it->is_array() ? *it : Json::array({*it});
        for (std::size_t i = 0; i < list.size(); ++i) {
            const std::string axis = list[i].is_string() ? list[i].get<std::string>() : std::string();
            if (axis == "x")
                stroke.mirrorX = true;
            else if (axis == "y")
                stroke.mirrorY = true;
            else if (axis == "z")
                stroke.mirrorZ = true;
            else
                arg_error(kStroke, "/mirror", "expected \"x\", \"y\", \"z\" or a list of them.", "\"x\"");
        }
    }
    if (const auto it = a.find("stencil"); it != a.end() && !it->is_null())
        stroke.stencil = stencil_args(projectDir, *it);
    stroke.mask = mask_args(kStroke, a);
    return stroke;
}

Json stroke_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kStroke, a, "",
                   {"path", "layer", "paint", "erase", "points", "normals", "radius", "hardness", "opacity", "mirror",
                    "stencil", "parts", "faces", "maxAngle", "overwrite"});
    const std::string rel = model_path_arg(kStroke, a);
    std::vector<Vec3> points = points_arg(kStroke, a, "points");
    std::vector<Vec3> normals = points_arg(kStroke, a, "normals");
    if (!normals.empty() && normals.size() != points.size())
        arg_error(kStroke, "/normals", "there must be one per point.",
                  "Leave `normals` out to read them from the surface.");
    PaintStroke stroke = brush_args(projectDir, a);
    stroke.points = std::move(points);
    stroke.normals = std::move(normals);
    if (stroke.points.empty() && !stroke.stencil)
        arg_error(kStroke, "/points", "a stroke needs at least one point.",
                  "Points in model space, such as [[0, 0.5, 0.5]], or a `stencil` alone.");
    const Paint paint = paint_args(kStroke, a, stroke.stencil.has_value());

    Model m = open_model(projectDir, rel);
    std::string layer = tooling_detail::arg_string(a, "layer", false, model_paint_detail::kPaintLayer);
    if (std::find(m.names.begin(), m.names.end(), layer) == m.names.end() && layer != model_paint_detail::kPaintLayer)
        arg_error(kStroke, "/layer", "there is no layer '" + layer + "'.", no_layer_hint(m, layer));
    return paint_model(projectDir, m, layer, paint, &stroke, stroke.mask,
                       tooling_detail::arg_bool(a, "overwrite", false));
}

// ---- model.paint.layer ---------------------------------------------------------------------------------------------------

Json layer_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kLayerCommand, a, "",
                   {"path", "op", "layer", "index", "opacity", "blend", "channel", "paint", "erase", "parts", "faces",
                    "overwrite"});
    const std::string rel = model_path_arg(kLayerCommand, a);
    const std::vector<std::string> ops = {"add", "remove", "order", "opacity", "blend", "fill"};
    const std::string op = tooling_detail::arg_string(a, "op", true);
    if (std::find(ops.begin(), ops.end(), op) == ops.end())
        arg_error(kLayerCommand, "/op", "unknown op '" + op + "'.",
                  "Ops: " + join(ops, ", ") + "." + did_you_mean(op, ops));
    const std::string name = tooling_detail::arg_string(a, "layer", true);
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);

    std::optional<Paint> paint;
    PaintMask mask;
    if (op == "fill") {
        paint = paint_args(kLayerCommand, a, false);
        mask = mask_args(kLayerCommand, a);
    }
    std::optional<float> opacity;
    if (const auto it = a.find("opacity"); it != a.end() && !it->is_null())
        opacity = number_arg(kLayerCommand, *it, "/opacity", 0, 1);
    const std::string blend = tooling_detail::arg_string(a, "blend", false, "");
    if (!blend.empty() && !parse_image_blend(blend))
        arg_error(kLayerCommand, "/blend", "unknown blend mode '" + blend + "'.",
                  join(image_blend_names(), ", ") + "." + did_you_mean(blend, image_blend_names()));
    if (op == "opacity" && !opacity) arg_error(kLayerCommand, "/opacity", "it is missing.", "A number from 0 to 1.");
    if (op == "blend" && blend.empty()) arg_error(kLayerCommand, "/blend", "it is missing.", "\"multiply\"");
    std::optional<PaintChannel> only;
    if (const std::string c = tooling_detail::arg_string(a, "channel", false, ""); !c.empty())
        only = PaintChannel(channel_arg(kLayerCommand, c, "/channel"));

    Model m = open_model(projectDir, rel);
    const auto found = std::find(m.names.begin(), m.names.end(), name);
    if (op == "add") {
        if (name.empty() || name.size() > kMaxLayerName || starts_with(name, "model:"))
            arg_error(kLayerCommand, "/layer",
                      "a layer name has 1 to 64 bytes and does not start with \"model:\" (those are the bake's).",
                      "\"rust\"");
        if (found != m.names.end())
            arg_error(kLayerCommand, "/layer", "there is a layer '" + name + "' already.", "Give another name.");
        if (m.names.size() >= std::size_t(kPaintMaxLayers))
            arg_error(kLayerCommand, "/layer", std::format("a model holds {} painted layers.", kPaintMaxLayers),
                      "Remove one (op \"remove\") or paint on one of: " + join(m.names, ", ") + ".");
    } else if (found == m.names.end()) {
        arg_error(kLayerCommand, "/layer", "there is no layer '" + name + "'.", no_layer_hint(m, name));
    }
    const int last = int(m.names.size()) - (op == "add" ? 0 : 1);
    int index = last;
    if (const auto it = a.find("index"); it != a.end() && !it->is_null())
        index = int(number_arg(kLayerCommand, *it, "/index", 0, last));
    else if (op == "order")
        arg_error(kLayerCommand, "/index", "it is missing.", "0 is the bottom layer.");

    if (op == "fill") return paint_model(projectDir, m, name, *paint, nullptr, mask, overwrite);
    if (only && *only != PaintChannel::Base && (op == "opacity" || op == "blend") &&
        !open_channel(projectDir, m, *only)) {
        std::vector<std::string> with = {paint_channel_name(PaintChannel::Base)};
        for (const PaintChannel c : kPaintChannels)
            if (c != PaintChannel::Base && open_channel(projectDir, m, c)) with.emplace_back(paint_channel_name(c));
        arg_error(kLayerCommand, "/channel",
                  "the layer '" + name + "' has nothing on the " + std::string(paint_channel_name(*only)) +
                      " channel: nothing was ever painted there.",
                  "Channels that have it: " + join(with, ", ") +
                      ". Paint there first with model.paint.stroke, or leave `channel` out.");
    }

    return with_journal(projectDir, m, [&](Journal& journal) {
        std::vector<std::string> warnings;
        write_model(projectDir, journal, m, nullptr, overwrite, warnings);
        auto base = open_channel(projectDir, m, PaintChannel::Base);
        if (!base) fail("failed", "The bake did not make '" + m.texDoc + "'.", "Report this as an engine bug.");
        const int size = int_of(base->json, "width");
        std::vector<ChannelDoc> others;
        for (const PaintChannel c : kPaintChannels)
            if (c != PaintChannel::Base)
                if (auto doc = open_channel(projectDir, m, c)) others.push_back(std::move(*doc));
        std::vector<ChannelDoc*> all = {&*base};
        for (ChannelDoc& doc : others) {
            // the same layers as the texture's first, so that `index` means the same place in each
            sync_layers(projectDir, journal, m, base->json, doc, size);
            all.push_back(&doc);
        }
        Json kept = Json::array();
        const auto edit = [&](ChannelDoc& doc) {
            std::vector<Json> layers = user_layers(doc.json);
            const int at = layer_at(layers, name);
            if (op == "add") {
                Json layer = Json::object({{"kind", "pixels"}, {"name", name}});
                layer["source"] = new_layer_picture(projectDir, journal, m, doc.channel, name, size);
                if (opacity) layer["opacity"] = *opacity;
                if (!blend.empty()) layer["blend"] = blend;
                layers.insert(layers.begin() + std::min(index, int(layers.size())), layer);
            } else if (at < 0) {
                return;
            } else if (op == "remove") {
                if (const std::string source = text_of(layers[std::size_t(at)], "source"); !source.empty())
                    kept.push_back(source);
                layers.erase(layers.begin() + at);
            } else if (op == "order") {
                const Json layer = layers[std::size_t(at)];
                layers.erase(layers.begin() + at);
                layers.insert(layers.begin() + std::min(index, int(layers.size())), layer);
            } else if (!only || *only == doc.channel) {
                if (op == "opacity") layers[std::size_t(at)]["opacity"] = *opacity;
                if (op == "blend") layers[std::size_t(at)]["blend"] = blend;
            }
            set_user_layers(doc.json, layers);
        };
        for (ChannelDoc* doc : all) edit(*doc);
        bool changed = false;
        for (ChannelDoc* doc : all) {
            changed = changed || doc->json != doc->before;
            save_channel(projectDir, journal, *doc);
        }
        if (changed) bake(projectDir, journal, m, nullptr, true, overwrite, warnings);
        Json names = Json::array();
        for (const Json& l : user_layers(base->json)) names.push_back(text_of(l, "name"));
        Json result = Json::object({{"path", m.rel}, {"output", m.output}, {"op", op}, {"layer", name}});
        result["layers"] = names;
        if (op == "remove") result["kept"] = kept;
        result["warnings"] = warnings;
        return result;
    });
}

// ---- model.paint.info ----------------------------------------------------------------------------------------------------

Json info_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kInfo, a, "", {"path"});
    const std::string rel = model_path_arg(kInfo, a);
    Model m = open_model(projectDir, rel);
    const ImportLimits limits = project_import_limits(projectDir);
    const auto painted = [&](const std::string& file) {
        if (file.empty() || !bytes_of(projectDir, file)) return false;
        auto image = load_image(project_file(projectDir, file), limits);
        if (!image.ok()) return false;
        for (std::size_t i = 3; i < image->rgba.size(); i += 4)
            if (image->rgba[i] != 0) return true;
        return false;
    };
    Json result = Json::object({{"path", m.rel}, {"output", m.output}, {"textured", m.textureExists}});
    Json layers = Json::array(), channels = Json::array();
    const auto base = read_json(projectDir, m.texDoc);
    if (base) {
        result["document"] = m.texDoc;
        result["size"] = int_of(*base, "width");
        for (const Json& l : user_layers(*base)) {
            Json one = Json::object({{"name", text_of(l, "name")}, {"kind", text_of(l, "kind")}});
            one["visible"] = field(l, "visible", true);
            one["opacity"] = field(l, "opacity", 1.0);
            one["blend"] = field(l, "blend", "normal");
            one["channels"] = Json::object();
            layers.push_back(one);
        }
    }
    for (const PaintChannel c : kPaintChannels) {
        const std::string doc = model_paint_detail::channel_document(m.doc, m.output, c);
        const bool foreign = c != PaintChannel::Base && bytes_of(projectDir, doc) &&
                             !model_paint_detail::is_paint_document(projectDir, doc, c);
        const auto json = c == PaintChannel::Base ? base : foreign ? std::nullopt : read_json(projectDir, doc);
        bool any = false;
        if (json)
            for (const Json& l : user_layers(*json)) {
                const std::string name = text_of(l, "name"), source = text_of(l, "source");
                const bool has = painted(source);
                any = any || has;
                for (Json& one : layers)
                    if (text_of(one, "name") == name && !source.empty())
                        one["channels"][paint_channel_name(c)] = Json::object({{"file", source}, {"painted", has}});
            }
        Json one = Json::object({{"channel", paint_channel_name(c)}, {"document", doc}});
        one["exists"] = json.has_value();
        one["painted"] = any;
        if (foreign) one["foreign"] = true;  // the file of that name is not model.paint's, and is left alone
        channels.push_back(one);
    }
    result["layers"] = layers;
    result["channels"] = channels;
    result["limits"] = Json::object({{"points", kPaintMaxPoints}, {"layers", kPaintMaxLayers}});
    return result;
}

Json prop(const char* type, const char* description) {
    return Json::object({{"type", type}, {"description", description}});
}
Json any_prop(const char* description) { return Json::object({{"description", description}}); }

}  // namespace

void register_model_paint_commands(CommandRegistry& registry, const std::string& projectDir) {
    const Json path = prop("string", "The model document, project-relative, under assets/, ending in .model.json.");
    const Json paint =
        prop("object", "What to put on each channel: {base: colour, roughness: 0..1, metal: 0..1, height: 0..1 "
                       "(0.5 is flat), emission: colour}.");
    const Json erase = prop("array", "Channels to erase on the layer instead: [\"base\", \"roughness\"].");
    const Json parts = prop("array", "Only the faces of these parts (part names).");
    const Json faces = prop("object", "Only these faces: a face query like the one of the mesh edits.");
    const Json overwrite = prop("boolean", "Replace a .glb that no model document baked (default false).");
    {
        CommandInfo info;
        info.name = kStroke;
        info.category = "assets";
        info.readOnly = false;
        info.summary =
            "Paint a stroke on a model: 3D points in model space and a radius in metres paint the surface they pass "
            "over "
            "(colour, roughness, metal, height, emission) across uv seams, with mirror and stencil; bakes the .glb.";
        info.description =
            "Example: {\"path\":\"assets/models/crate.model.json\",\"paint\":{\"base\":\"#c03020\",\"roughness\":0.3},"
            "\"points\":[[-0.3,0.2,0.5],[0.3,0.2,0.5]],\"radius\":0.05}" FA_COMMAND_DETAILS
            "A texel is painted by how close its point on the surface is to the path through `points` (metres, model "
            "space, as in model.info's bounds), so a stroke crosses uv seams without a gap. `hardness` 1 is a sharp "
            "edge, 0 fades from the centre. Faces turned more than `maxAngle` degrees from the surface under the path "
            "are left alone, so a stroke does not go through a thin wall. `normals` (one per point) replaces the "
            "surface under the path. `mirror` \"x\" (or [\"x\",\"z\"]) paints the reflections through the origin too. "
            "`stencil` {image, position, normal, size, rotation, depth, maxAngle} projects a picture like a decal: "
            "with points it paints the picture where the brush passes, without points all of it; `paint` colours tint "
            "it (default: the picture itself on base). A model with no `texturing` gets one (and `uv` unwrap), as "
            "model.texture does. The base colour goes to a layer of the texture's image document; each other channel "
            "has its own image document <name>.<channel>.image.json with the same layers, made when first painted. The "
            "bake puts them in the .glb: roughness and metal packed in a metallic-roughness map, height as a normal "
            "map, emission as an emissive map. Painted pixels stay where they are in the atlas: change the model's uvs "
            "or texture size before painting, not after (the bake warns). The answer lists every file written; a "
            "failure writes none. Strokes themselves are not stored.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path"})},
             {"additionalProperties", false},
             {"properties",
              Json::object(
                  {{"path", path},
                   {"layer",
                    prop("string", "The layer to paint on (default \"paint\"; model.paint.layer makes more).")},
                   {"paint", paint},
                   {"erase", erase},
                   {"points", prop("array", "The path: [[x, y, z], ...] in metres, model space; up to 4096.")},
                   {"normals", prop("array", "The surface normal at each point (default: read from the model).")},
                   {"radius", prop("number", "Brush radius in metres (default 0.05).")},
                   {"hardness", prop("number", "0..1: the part of the radius at full strength (default 0.5).")},
                   {"opacity", prop("number", "0..1 (default 1).")},
                   {"mirror",
                    any_prop("\"x\", \"y\", \"z\" or a list: also paint the reflections through the origin.")},
                   {"stencil",
                    prop("object", "A picture to project: {image, position, normal (\"front\" or [x, y, z]), size "
                                   "(metres, or [w, h]), rotation, depth, maxAngle}.")},
                   {"parts", parts},
                   {"faces", faces},
                   {"maxAngle",
                    prop("number",
                         "Degrees from the surface under the path beyond which faces are left (default 100).")},
                   {"overwrite", overwrite}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return stroke_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = kLayerCommand;
        info.category = "assets";
        info.readOnly = false;
        info.summary =
            "The painted layers of a model: add, remove, reorder, set opacity or blend mode, or fill (all of it, some "
            "parts or some faces) with a colour, roughness, metal, height or emission. Bakes the .glb.";
        info.description =
            "Example: {\"path\":\"assets/models/crate.model.json\",\"op\":\"fill\",\"layer\":\"paint\",\"paint\":"
            "{\"metal\":1,\"roughness\":0.2},\"parts\":[\"band\"]}" FA_COMMAND_DETAILS
            "A layer is one name in every channel: add, remove and order apply to the texture's image document and to "
            "each channel's. opacity and blend apply to all of them, or to one with `channel`. `index` counts your "
            "layers from the bottom (0); the model's own \"model: ...\" layers stay below. remove keeps the layer "
            "pictures on disk and lists them in `kept`. fill takes `paint` or `erase`, `opacity`, `parts` and `faces` "
            "like model.paint.stroke. Layers can also be edited with the image.* commands on those documents; "
            "model.bake then brings the .glb up to date.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path", "op", "layer"})},
             {"additionalProperties", false},
             {"properties",
              Json::object({{"path", path},
                            {"op", prop("string", "add, remove, order, opacity, blend or fill.")},
                            {"layer", prop("string", "The layer's name.")},
                            {"index", prop("integer", "add and order: the place among your layers, 0 at the bottom.")},
                            {"opacity", prop("number", "0..1: the layer's (add, opacity), or the fill's.")},
                            {"blend", prop("string", "add, blend: a blend mode of image documents (normal, multiply, "
                                                     "...).")},
                            {"channel", prop("string", "opacity, blend: only this channel's.")},
                            {"paint", paint},
                            {"erase", erase},
                            {"parts", parts},
                            {"faces", faces},
                            {"overwrite", overwrite}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return layer_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = kInfo;
        info.category = "assets";
        info.readOnly = true;
        info.summary = "What is painted on a model: its layers, the channels with their image documents and pictures.";
        info.description =
            "`textured` says whether the model has its texture document yet; `layers` are yours, bottom first, each "
            "with the picture of every channel it has and whether anything is painted on it; `channels` lists base, "
            "roughness, metal, height and emission with their image documents.";
        info.inputSchema = Json::object({{"type", "object"},
                                         {"required", Json::array({"path"})},
                                         {"additionalProperties", false},
                                         {"properties", Json::object({{"path", path}})}});
        mark_paths(info.inputSchema, "read", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return info_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry,
                                 {{kStroke, writes_project()}, {kLayerCommand, writes_project()}, {kInfo, reads()}});
}

}  // namespace fa::assets_detail

// ---- fa/tooling/model_paint_session.h ------------------------------------------------------------------------------------

namespace fa {

using namespace assets_detail;

namespace {

// the pictures of one channel that a session holds
constexpr std::uint64_t kSessionPictureBytes = std::uint64_t(768) << 20;

// The rectangle `r` of a picture that holds it.
Image cut(const Image& from, const PaintRect& r) {
    Image out;
    out.width = r.width;
    out.height = r.height;
    out.rgba.resize(std::size_t(r.width) * std::size_t(r.height) * 4);
    for (int y = 0; y < r.height; ++y)
        std::copy_n(&from.rgba[(std::size_t(r.y + y) * std::size_t(from.width) + std::size_t(r.x)) * 4],
                    std::size_t(r.width) * 4, &out.rgba[std::size_t(y) * std::size_t(r.width) * 4]);
    return out;
}

// A layer the compositor can draw any rectangle of on its own: pixels at the corner with nothing that looks around them.
bool cuttable(const ImageLayer& l) {
    return l.kind == ImageLayerKind::Pixels && l.x == 0 && l.y == 0 && l.masks.empty() && l.adjustments.empty() &&
           l.effects.empty() && !l.hasCels && l.children.empty();
}

}  // namespace

Result<PaintBrush> read_paint_brush(const std::string& projectDir, const Json& args) {
    try {
        ProjectRootGuard root(projectDir);
        PaintBrush out;
        out.stroke = brush_args(projectDir, args);
        out.values = paint_args(kStroke, args, out.stroke.stencil.has_value()).value;
        out.layer = tooling_detail::arg_string(args, "layer", false, model_paint_detail::kPaintLayer);
        return out;
    } catch (const CommandError& e) {
        return Error{e.what(), e.hint};
    }
}

struct ModelPaintSession::Data {
    std::string projectDir, rel;
    PaintChannel channel = PaintChannel::Base;
    int size = 0, bleed = 0;
    bool textured = false;
    std::shared_ptr<const MeshData> mesh;
    std::shared_ptr<const PaintCanvas> canvas;
    Vec3 offset{};
    std::vector<PaintSessionLayer> layers;
    ImageDocument doc;   // of the channel, with the texture's layers
    bool byRect = true;  // every layer of `doc` can be composed a rectangle at a time
    std::map<std::string, std::shared_ptr<const Image>> pictures;  // by the layer's source; size x size when `byRect`
    std::map<std::string, std::string> sources;                    // the user's layer -> its source
    std::map<std::string, Error> blocked;                          // the user's layer -> why it cannot be painted on
    std::vector<std::pair<std::string, std::uint64_t>> files;      // what was read, and each one's stamp then
};

namespace {

// Size and time of a project file; 0 when there is none.
std::uint64_t stamp_of(const std::string& projectDir, const std::string& rel) {
    const auto path = resolve_project_path(projectDir, rel);
    std::error_code ec;
    if (!path.ok() || !stdfs::is_regular_file(*path, ec)) return 0;
    const std::uint64_t size = std::uint64_t(stdfs::file_size(*path, ec));
    const std::uint64_t time = std::uint64_t(stdfs::last_write_time(*path, ec).time_since_epoch().count());
    return ((time * 1099511628211ULL) ^ size) | 1;
}

}  // namespace

ModelPaintSession::ModelPaintSession(std::unique_ptr<Data> data) : d_(std::move(data)) {}
ModelPaintSession::~ModelPaintSession() = default;

const std::string& ModelPaintSession::path() const { return d_->rel; }
PaintChannel ModelPaintSession::channel() const { return d_->channel; }
int ModelPaintSession::size() const { return d_->size; }
bool ModelPaintSession::composes_by_rect() const { return d_->byRect; }
Vec3 ModelPaintSession::origin_offset() const { return d_->offset; }

std::uint64_t paint_canvases_reused() {
    assets_detail::HeldCanvas& held = assets_detail::held_canvas();
    const std::scoped_lock lock(held.mutex);
    return held.reused;
}

Result<std::string> paint_model_of_mesh(const std::string& projectDir, const std::string& mesh) {
    const char* how =
        "Paint a model: model.create (or model.import_clean {\"source\": \"file.glb\"} for a model made elsewhere), "
        "model.bake, then set MeshRenderer.mesh to the .glb it writes.";
    if (mesh.empty()) return Error{"The MeshRenderer has no mesh.", how};
    if (MeshStore::is_id(mesh))
        return Error{"'" + mesh + "' is a mesh made at run time: there is no model document to paint.", how};
    const std::string lower = to_lower(mesh);
    if (!lower.ends_with(".glb") && !lower.ends_with(".gltf"))
        return Error{"'" + mesh + "' is a built-in shape: there is no model document to paint.", how};
    try {
        ProjectRootGuard root(projectDir);
        const Json recipe = assets_detail::recipe_of(assets::entry(mesh));
        const Json* path = recipe.is_object() && recipe["command"] == "model.bake" && recipe["args"].contains("path")
                               ? &recipe["args"]["path"]
                               : nullptr;
        if (!path || !path->is_string())
            return Error{"'" + mesh + "' was not baked from a model document (assets.json has no model.bake recipe).",
                         how};
        const std::string rel = path->get<std::string>();
        const auto text = assets_detail::bytes_of(projectDir, rel);
        if (!text)
            return Error{"'" + mesh + "' was baked from '" + rel + "', which does not exist any more.",
                         "Restore the document, or set MeshRenderer.mesh to the .glb of another one."};
        const auto json = parse_json(*text, rel);
        if (!json.ok()) return json.error();
        const auto doc = parse_model_doc(*json, rel);
        if (!doc.ok()) return doc.error();
        if (const std::string output = model_document_output(*doc, rel); to_lower(output) != lower)
            return Error{"'" + rel + "' now bakes to '" + output + "', not to '" + mesh + "'.",
                         "Set MeshRenderer.mesh to '" + output + "' (model.bake writes it)."};
        return rel;
    } catch (const CommandError& e) {
        return Error{e.what(), e.hint};
    }
}
bool ModelPaintSession::textured() const { return d_->textured; }
const MeshData& ModelPaintSession::mesh() const { return *d_->mesh; }
const PaintCanvas& ModelPaintSession::canvas() const { return *d_->canvas; }
const std::vector<PaintSessionLayer>& ModelPaintSession::layers() const { return d_->layers; }

Result<std::shared_ptr<const ModelPaintSession>>
ModelPaintSession::open(const std::string& projectDir, const std::string& rel, PaintChannel channel,
                        const std::shared_ptr<const ModelPaintSession>& previous) {
    try {
        auto d = std::make_unique<Data>();
        d->projectDir = projectDir;
        d->rel = rel;
        d->channel = channel;
        ProjectRootGuard root(projectDir);
        // (stamped before they are read: a write in between shows as stale, never as read)
        const auto watch = [&](const std::string& file) { d->files.emplace_back(file, stamp_of(projectDir, file)); };
        watch(rel);
        const Model m = open_model(projectDir, rel);
        watch(m.texDoc);
        watch(model_paint_detail::channel_document(m.doc, m.output, channel));
        auto built = model_eval_cache::evaluate(projectDir, m.rel, m.json, m.knobs, m.doc);
        if (!built.ok()) return Error{m.rel + ": " + built.error().message, built.error().hint};
        model_texture_detail::atlas_size(m.doc, *built, d->size, d->bleed);
        if (!m.doc.gameReady.is_null()) {  // the bake moves the mesh: where the .glb has a point of this one
            if (const auto ready = parse_game_ready(m.doc.gameReady, "/gameReady"); ready.ok())
                d->offset = model_origin_offset(built->data, ready->origin);
        }
        if (previous && previous->d_->size == d->size && previous->d_->bleed == d->bleed &&
            same_geometry(*previous->d_->mesh, built->data)) {
            d->mesh = previous->d_->mesh;
            d->canvas = previous->d_->canvas;
        } else {
            auto canvas = PaintCanvas::prepare(built->data, d->size, d->bleed);
            if (!canvas.ok()) return Error{m.rel + ": " + canvas.error().message, canvas.error().hint};
            d->canvas = std::make_shared<const PaintCanvas>(std::move(*canvas));
            d->mesh = std::make_shared<const MeshData>(std::move(built->data));
        }
        assets_detail::hold_canvas(d->mesh, d->canvas, d->size, d->bleed);

        const auto base = read_json(projectDir, m.texDoc);
        d->textured = base.has_value();
        const Json texture =
            base ? *base
                 : Json::object({{"layers", Json::array({Json::object(
                                                {{"kind", "pixels"}, {"name", model_paint_detail::kPaintLayer}})})}});

        // the channel's document, with the layers the command would give it (sync_layers), written nowhere
        const std::string docRel = model_paint_detail::channel_document(m.doc, m.output, channel);
        std::optional<Json> json;
        std::string foreign;
        if (channel == PaintChannel::Base || model_paint_detail::is_paint_document(projectDir, docRel, channel))
            json = read_json(projectDir, docRel);
        else if (bytes_of(projectDir, docRel))
            foreign = "'" + docRel + "' was not made by model.paint: the " + paint_channel_name(channel) +
                      " channel cannot be painted while it is there.";
        Json preview = json ? *json : Json::object({{"format", kImageDocFormat}, {"layers", Json::array()}});
        const std::vector<Json> mine = user_layers(preview);
        std::vector<Json> synced;
        std::set<std::string> names;
        for (const Json& l : user_layers(texture)) {
            const std::string name = text_of(l, "name");
            PaintSessionLayer out;
            out.name = name;
            if (const Json v = field(l, "blend", "normal"); v.is_string()) out.blend = v.get<std::string>();
            if (const Json v = field(l, "opacity", 1.0); v.is_number())
                out.opacity = float(std::clamp(v.get<double>(), 0.0, 1.0));
            if (const Json v = field(l, "visible", true); v.is_boolean()) out.visible = v.get<bool>();
            d->layers.push_back(out);
            names.insert(name);
            if (const int at = layer_at(mine, name); at >= 0) {
                synced.push_back(mine[std::size_t(at)]);
                continue;
            }
            Json layer = Json::object({{"kind", "pixels"}, {"name", name}});
            layer["source"] = "assets/__paint_preview_" + std::to_string(synced.size()) + ".png";  // of no file
            for (const char* key : {"opacity", "blend", "visible"})
                if (l.contains(key)) layer[key] = l[key];
            synced.push_back(layer);
        }
        for (const Json& l : mine)
            if (!names.contains(text_of(l, "name"))) synced.push_back(l);
        set_user_layers(preview, synced);
        preview["width"] = d->size;
        preview["height"] = d->size;
        for (const Json& l : synced) {
            const std::string name = text_of(l, "name");
            d->sources[name] = text_of(l, "source");
            try {
                if (!foreign.empty()) fail("invalid_argument", foreign, "Move or rename that file.");
                check_paintable(docRel, l);
            } catch (const CommandError& e) {
                d->blocked.emplace(name, Error{e.what(), e.hint});
            }
        }
        // "": a layer not painted yet names no file, so sources are not asked to exist (they are read below)
        auto parsed = parse_image_document(preview, docRel, "");
        if (!parsed.ok()) return parsed.error();
        d->doc = std::move(*parsed);

        std::uint64_t count = 0;
        for (const ImageLayer& l : d->doc.layers) {
            d->byRect = d->byRect && cuttable(l);
            if (l.kind == ImageLayerKind::Pixels && !l.source.empty()) ++count;
        }
        const std::uint64_t each = std::uint64_t(d->size) * std::uint64_t(d->size) * 4;
        if (each != 0 && count > kSessionPictureBytes / each)
            return Error{std::format("{}: {} layers of {} x {} are more than the live preview holds.", docRel, count,
                                     d->size, d->size),
                         "Merge layers (image.* on that document), lower texturing.size, or paint with "
                         "model.paint.stroke."};
        const ImportLimits limits = project_import_limits(projectDir);
        for (const ImageLayer& l : d->doc.layers) {
            if (l.kind != ImageLayerKind::Pixels || l.source.empty()) continue;
            const auto file = resolve_project_path(projectDir, l.source);
            std::error_code ec;
            Image image = transparent(d->size);
            watch(l.source);
            if (file.ok() && stdfs::is_regular_file(*file, ec)) {
                auto loaded = load_image(*file, limits);
                if (!loaded.ok()) return Error{l.source + ": " + loaded.error().message, loaded.error().hint};
                if (d->byRect)
                    copy_corner(*loaded, image, std::min(loaded->width, d->size), std::min(loaded->height, d->size));
                else
                    image = std::move(*loaded);
            }
            d->pictures[l.source] = std::make_shared<const Image>(std::move(image));
        }
        return std::shared_ptr<const ModelPaintSession>(new ModelPaintSession(std::move(d)));
    } catch (const CommandError& e) {
        return Error{e.what(), e.hint};
    }
}

Result<Image> ModelPaintSession::layer_picture(const std::string& layer) const {
    if (const auto it = d_->blocked.find(layer); it != d_->blocked.end()) return it->second;
    const auto source = d_->sources.find(layer);
    if (source == d_->sources.end())
        return Error{"there is no layer '" + layer + "'.", "Pick a layer of the list, or add one."};
    Image out = transparent(d_->size);
    if (const auto it = d_->pictures.find(source->second); it != d_->pictures.end())
        copy_corner(*it->second, out, std::min(it->second->width, d_->size), std::min(it->second->height, d_->size));
    return out;
}

std::shared_ptr<const ModelPaintSession> ModelPaintSession::with_layer(const std::string& layer, Image picture) const {
    const auto source = d_->sources.find(layer);
    if (source == d_->sources.end() || picture.width != d_->size || picture.height != d_->size) return nullptr;
    auto d = std::make_unique<Data>(*d_);
    d->pictures[source->second] = std::make_shared<const Image>(std::move(picture));
    for (auto& [file, stamp] : d->files) stamp = stamp_of(d->projectDir, file);  // the stroke wrote them
    return std::shared_ptr<const ModelPaintSession>(new ModelPaintSession(std::move(d)));
}

bool ModelPaintSession::stale() const {
    return std::any_of(d_->files.begin(), d_->files.end(), [this](const auto& watched) {
        return stamp_of(d_->projectDir, watched.first) != watched.second;
    });
}

Result<void> ModelPaintSession::compose(const std::string& layer, const Image* painted, PaintRect rect,
                                        Image& into) const {
    const int size = d_->size;
    const std::size_t bytes = std::size_t(size) * std::size_t(size) * 4;
    std::string replaced;
    if (painted) {
        const auto source = d_->sources.find(layer);
        if (source == d_->sources.end() || painted->width != size || painted->height != size)
            return Error{"the painted picture does not fit the layer '" + layer + "'.", "Take it from layer_picture."};
        replaced = source->second;
    }
    if (into.width != size || into.height != size || into.rgba.size() != bytes) {
        into = transparent(size);
        rect = {};
    }
    if (rect.empty()) rect = {0, 0, size, size};
    const int x0 = std::clamp(rect.x, 0, size), y0 = std::clamp(rect.y, 0, size);
    rect = {x0, y0, std::clamp(rect.x + rect.width, x0, size) - x0, std::clamp(rect.y + rect.height, y0, size) - y0};
    if (rect.empty()) return {};

    ImageDocument doc = d_->doc;
    std::map<std::string, Image> pictures;
    if (d_->byRect) {
        doc.width = rect.width;
        doc.height = rect.height;
        for (const auto& [source, image] : d_->pictures)
            pictures.emplace(source, cut(painted && source == replaced ? *painted : *image, rect));
    } else {
        for (const auto& [source, image] : d_->pictures) pictures.emplace(source, *image);
        if (painted) pictures[replaced] = *painted;
    }
    ImageRenderOptions options;
    options.projectDir = d_->projectDir;
    options.pictures = &pictures;
    auto made = composite_image_document(doc, options);
    if (!made.ok()) return made.error();
    const Image& picture = made->image;
    if (d_->byRect) {
        for (int y = 0; y < rect.height; ++y)
            std::copy_n(&picture.rgba[std::size_t(y) * std::size_t(rect.width) * 4], std::size_t(rect.width) * 4,
                        &into.rgba[(std::size_t(rect.y + y) * std::size_t(size) + std::size_t(rect.x)) * 4]);
    } else {
        for (int y = rect.y; y < rect.y + rect.height; ++y) {
            const std::size_t at = (std::size_t(y) * std::size_t(size) + std::size_t(rect.x)) * 4;
            std::copy_n(&picture.rgba[at], std::size_t(rect.width) * 4, &into.rgba[at]);
        }
    }
    return {};
}

PaintRecorder::PaintRecorder() : outer_(tlsRecorder) { tlsRecorder = this; }
PaintRecorder::~PaintRecorder() { tlsRecorder = outer_; }

Result<std::vector<std::string>> apply_paint_step(const std::string& projectDir, const std::string& rel,
                                                  const std::vector<PaintFileChange>& files, bool forward) {
    const char* what = forward ? "redone" : "undone";
    ProjectRootGuard root(projectDir);
    const auto same = [](const std::optional<std::string>& now, const std::shared_ptr<const std::string>& want) {
        return now ? want && *now == *want : !want;
    };
    // nothing is written until every file somebody may have worked on is known to be as the step left it
    std::vector<bool> stale(files.size(), false);
    for (std::size_t i = 0; i < files.size(); ++i) {
        const PaintFileChange& f = files[i];
        if (same(bytes_of(projectDir, f.path), forward ? f.before : f.after)) continue;
        if (f.source)
            return Error{"'" + f.path + "' changed since this step, so it was not " + what + ": nothing was written.",
                         "Something else wrote it (another tool, or an edit outside the undo stack). Paint over it, or "
                         "put the file back yourself."};
        stale[i] = true;  // a bake made it again: bake once more rather than overwrite it
    }
    Journal journal(projectDir);
    for (const PaintFileChange& f : files) journal.keep(f.path);
    const auto give_up = [&journal, what](const std::string& file, const std::string& why) {
        const std::vector<std::string> failed = journal.restore();
        return Error{"'" + file + "' could not be written (" + why + "), so the step was not " + what + "." +
                         (failed.empty() ? std::string(" Nothing was changed.")
                                         : " These files could not be put back: " + join(failed, ", ") + "."),
                     "Close the program that holds the file, check the folder is writable, and try again."};
    };
    for (std::size_t i = 0; i < files.size(); ++i) {
        const PaintFileChange& f = files[i];
        if (stale[i]) continue;
        const auto& target = forward ? f.after : f.before;
        const Json &from = forward ? f.entryBefore : f.entryAfter, &to = forward ? f.entryAfter : f.entryBefore;
        const auto path = resolve_project_path(projectDir, f.path);
        if (!path.ok()) return give_up(f.path, path.error().message);
        if (!same(bytes_of(projectDir, f.path), target)) {
            std::string err;
            std::error_code ec;
            if (target) {
                if (!tooling_detail::write_file(*path, *target, &err)) return give_up(f.path, err);
            } else if (stdfs::remove(*path, ec); ec) {
                return give_up(f.path, ec.message());
            }
        }
        if (from != to && assets::entry(f.path) == from) {
            const auto done = assets::update_entry(f.path, [&to](Json& e) { e = to; });
            if (!done.ok()) return give_up(assets::kManifestFile, done.error().message);
        }
    }
    std::vector<std::string> warnings;
    if (std::find(stale.begin(), stale.end(), true) != stale.end()) {
        for (const PaintFileChange& f : files) {
            if (!ends_with(f.path, ".image.json") || !bytes_of(projectDir, f.path)) continue;
            auto baked = bake_image_document(projectDir, f.path);
            if (!baked.ok()) warnings.push_back(f.path + ": " + baked.error().message);
        }
        if (bytes_of(projectDir, rel)) {
            auto baked = bake_model_document(projectDir, rel, {});
            if (!baked.ok()) warnings.push_back(rel + ": " + baked.error().message);
        }
    }
    return warnings;
}

}  // namespace fa
