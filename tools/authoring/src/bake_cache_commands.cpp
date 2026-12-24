// model.bake_cache (M119, docs/assets/ASSETS_GEOMETRY_CACHE.md, "Recording a cache"): records what an entity draws while a
// copy of its scene is simulated, and writes a .fageo geometry cache. The open world is never stepped or changed by the
// recording (`replace` changes it afterwards, when asked).
//
// Two runs of a second Engine over the same copy: the first finds every entity of the subtree that ever draws a mesh, with its
// material slots, colours, and where it is in every frame (what the writer needs before the first mesh); the second writes the
// meshes a frame at a time, so the memory used does not grow with the length.
#include <algorithm>
#include <array>
#include <atomic>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <format>
#include <fstream>
#include <map>
#include <memory>
#include <set>

#include "authoring_internal.h"
#include "fa/authoring/geo_cache_write.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/image_float.h"
#include "fa/core/strings.h"
#include "fa/render/bake_geometry.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/serialize.h"
#include "fa/script/script.h"

#ifdef _WIN32
#include <process.h>
#else
#include <unistd.h>
#endif

namespace fa {

namespace {

namespace fmt = geo_cache_format;
namespace stdfs = std::filesystem;

constexpr double kMaxSeconds = 600.0;
constexpr int kStepsPerCancelCheck = 8;

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + what, hint);
}

void check_cancelled() {
    if (command_cancelled())
        throw CommandError("cancelled", "model.bake_cache was cancelled: nothing was written.", "Run it again.");
}

struct Request {
    std::string entity, scene;  // scene "" = a copy of the open one
    bool children = true, overwrite = false, replace = false;
    double start = 0.0, duration = 0.0;
    int fps = 30, hz = 60, frames = 0;
    float precision = 0.0001f;
    std::string path, absPath;  // project path and absolute path of the cache

    // The fixed step that shows frame `f` (the first step runs the scripts' start() and the animators' first pose).
    int step_of(int f) const { return 1 + int(std::llround((start + double(f) / double(fps)) * double(hz))); }
};

double number_arg(const Json& args, const char* key, double fallback, double lo, double hi) {
    const auto it = args.find(key);
    if (it == args.end()) return fallback;
    if (!it->is_number()) bad(std::string("/") + key, "expected a number.", "See api.commands for model.bake_cache.");
    const double v = it->get<double>();
    if (!(v >= lo && v <= hi))
        bad(std::string("/") + key, std::format("{} is outside {} .. {}.", v, lo, hi), "Use a value in that range.");
    return v;
}

bool bool_arg(const Json& args, const char* key, bool fallback) {
    const auto it = args.find(key);
    if (it == args.end()) return fallback;
    if (!it->is_boolean()) bad(std::string("/") + key, "expected true or false.", "Pass a boolean.");
    return it->get<bool>();
}

std::string string_arg(const Json& args, const char* key) {
    const auto it = args.find(key);
    if (it == args.end()) return {};
    if (!it->is_string()) bad(std::string("/") + key, "expected a string.", "Pass a string.");
    return it->get<std::string>();
}

std::string file_slug(const std::string& name) {
    std::string out;
    for (char c : name) {
        const unsigned char u = static_cast<unsigned char>(c);
        if ((u >= 'a' && u <= 'z') || (u >= '0' && u <= '9') || u == '-' || u == '_' || u >= 0x80)
            out += c;
        else if (u >= 'A' && u <= 'Z')
            out += static_cast<char>(c - 'A' + 'a');
        else if (!out.empty() && out.back() != '_')
            out += '_';
    }
    while (!out.empty() && out.back() == '_') out.pop_back();
    return out.empty() ? "cache" : out;
}

// ---- the copy that is simulated -----------------------------------------------------------------------------------------------------------

class Copy {
public:
    // `snapshot` null = the scene file `scene`.
    Copy(const EngineConfig& base, const Json* snapshot, const std::string& scene)
        : engine_(std::make_unique<Engine>()) {
        EngineConfig cfg;
        cfg.projectDir = base.projectDir;
        cfg.scene = snapshot ? std::string() : scene;
        cfg.noStartScene = snapshot != nullptr;
        cfg.headless = true;
        cfg.graphics = false;
        cfg.audioDevice = false;
        cfg.hotReload = false;
        cfg.renderMode = RenderMode::OnDemand;
        cfg.memoryStorage = true;
        cfg.platformBackend = "fake";
        cfg.seed = base.seed;
        cfg.language = base.language;
        cfg.date = base.date;
        cfg.jobThreads = base.jobThreads;
        cfg.pluginDir = base.pluginDir;
        cfg.pluginLibraryUnchanged = base.pluginLibraryUnchanged;
        cfg.validatorPublicKey = base.validatorPublicKey;
        cfg.projectTrusted = base.projectTrusted;
        std::string error;
        if (!engine_->init(cfg, nullptr, &error))
            throw CommandError("failed", "Cannot start a copy of the game to record: " + error,
                               "Check that the project opens (factoria validate).");
        started_ = true;
        if (snapshot && !engine_->load_scene_json(*snapshot, scene.empty() ? "open scene" : scene, &error))
            throw CommandError("invalid_scene", "Cannot load the copy of the scene: " + error,
                               "Save the scene and run factoria validate on it.");
    }
    ~Copy() {
        if (started_) engine_->shutdown();
    }
    Copy(const Copy&) = delete;
    Copy& operator=(const Copy&) = delete;

    Engine& engine() { return *engine_; }
    World& world() { return engine_->world(); }

    void step_to(int step) {
        while (done_ < step) {
            check_cancelled();
            const int n = std::min(kStepsPerCancelCheck, step - done_);
            engine_->step(n);
            done_ += n;
        }
    }

private:
    std::unique_ptr<Engine> engine_;
    bool started_ = false;
    int done_ = 0;
};

// ---- what a frame shows -----------------------------------------------------------------------------------------------------------------

// The entities of the recorded subtree, in hierarchy order.
void walk(const World& w, Entity e, bool children, std::vector<Entity>& out) {
    if (!w.alive(e)) return;
    out.push_back(e);
    if (!children) return;
    for (Entity c : w.children(e)) walk(w, c, true, out);
}

// Why the vertices the renderer draws for this material are not the ones in memory ("" = they are).
std::string gpu_vertex_stage(const std::string& material) {
    auto text = fs::read_text(fs::normalize(material));
    if (!text) return {};  // the renderer draws the error material, which moves nothing
    auto doc = parse_json(*text, material);
    if (!doc || !doc->is_object()) return {};
    if (const auto mode = doc->find("mode"); mode != doc->end() && mode->is_string() && *mode == "full")
        return "it is a \"mode\": \"full\" shader";
    if (const auto graph = doc->find("graph"); graph != doc->end()) {
        if (graph->dump().find("\"vertexOffset\"") != std::string::npos) return "its graph wires vertexOffset";
        return {};
    }
    const auto shader = doc->find("shader");
    if (shader == doc->end() || !shader->is_string()) return {};
    auto source = fs::read_text(fs::normalize(shader->get<std::string>()));
    if (!source) return {};
    // Comments are no code.
    std::string code;
    const std::string& s = *source;
    for (std::size_t i = 0; i < s.size(); ++i) {
        if (s.compare(i, 2, "//") == 0) {
            while (i < s.size() && s[i] != '\n') ++i;
        } else if (s.compare(i, 2, "/*") == 0) {
            const std::size_t end = s.find("*/", i + 2);
            i = end == std::string::npos ? s.size() : end + 1;
            code += ' ';
            continue;
        }
        if (i < s.size()) code += s[i];
    }
    for (std::size_t at = code.find("vertex"); at != std::string::npos; at = code.find("vertex", at + 6)) {
        std::size_t before = at, after = at + 6;
        while (before > 0 && std::isspace(static_cast<unsigned char>(code[before - 1]))) --before;
        while (after < code.size() && std::isspace(static_cast<unsigned char>(code[after]))) ++after;
        if (before >= 4 && code.compare(before - 4, 4, "void") == 0 && before < at && after < code.size() &&
            code[after] == '(')
            return "its shader has a vertex() function";
    }
    return {};
}

using Models = std::map<std::string, render::BakeModel>;

// The mesh of `mr` as it is now. Files and primitives are read once; a procedural mesh is read again when it changed.
render::BakeModel load_model(const World& world, const MeshRenderer& mr, const ImportLimits& limits, Models& files,
                             std::pair<std::string, render::BakeModel>& procedural) {
    if (MeshStore::is_id(mr.mesh)) {
        const MeshStore::Entry* entry = world.meshes().find(mr.mesh);
        const std::string key = mr.mesh + "#" + std::to_string(entry ? entry->version : 0);
        if (procedural.first != key) {
            auto model = render::BakeModel::load(world, mr.mesh, limits);
            if (!model)
                throw CommandError("unsupported_mesh", model.error().message,
                                   "A procedural mesh lives only in the world that made it: have a script make it in "
                                   "start(), or keep it as a file (mesh.save).");
            procedural = {key, std::move(*model)};
        }
        return procedural.second;
    }
    if (const auto it = files.find(mr.mesh); it != files.end()) return it->second;
    auto model = render::BakeModel::load(world, mr.mesh, limits);
    if (!model) throw CommandError("unsupported_mesh", model.error().message, model.error().hint);
    return files.emplace(mr.mesh, std::move(*model)).first->second;
}

using Rgba = std::array<float, 4>;

// The colour each submesh is shaded with, in the scene's colour space: what the renderer multiplies the texture and the
// vertex colour by (MeshRenderer.color, the model's factor or materialColors, tint).
std::vector<Rgba> submesh_colors(const MeshRenderer& mr, const render::BakeModel& model, bool linear) {
    const auto scene = [&](float v) { return linear ? srgb_to_linear(v) : v; };
    std::vector<Rgba> out;
    for (const render::BakeSubmesh& s : model.submeshes()) {
        Color part = s.baseColor;
        bool authored = false;
        if (!s.material.empty() && mr.materialColors.is_object()) {
            const auto it = mr.materialColors.find(s.material);
            if (it != mr.materialColors.end() && it->is_array() && it->size() >= 3 && it->size() <= 4 &&
                std::all_of(it->begin(), it->end(), [](const Json& c) { return c.is_number(); })) {
                part = {(*it)[0].get<float>(), (*it)[1].get<float>(), (*it)[2].get<float>(),
                        it->size() == 4 ? (*it)[3].get<float>() : 1.0f};
                authored = true;
            }
        }
        const auto own = [&](float v) { return authored ? scene(v) : v; };
        out.push_back({scene(mr.color.r) * own(part.r) * scene(mr.tint.r),
                       scene(mr.color.g) * own(part.g) * scene(mr.tint.g),
                       scene(mr.color.b) * own(part.b) * scene(mr.tint.b), mr.color.a * part.a});
    }
    return out;
}

struct Posed {
    render::BakeModel model;
    std::vector<float> positions, normals;
    std::vector<Rgba> colors;  // per submesh
    Vec2 uvScale{1, 1};
    std::vector<std::uint32_t> slots;  // per submesh: the material slot of the track
};

struct Subject {
    std::string id, name;
    std::vector<bool> visible;
    std::vector<Mat4> transforms;
    std::vector<std::string> materials;
    Posed first;  // the first frame it shows: what the frames before it hold
    bool shown = false;
    std::pair<std::string, render::BakeModel> procedural;
    GeoCacheMesh last;
    std::size_t maxVertices = 0;
};

// What is found of the whole subtree.
struct Survey {
    std::vector<std::unique_ptr<Subject>> subjects;
    std::map<std::string, std::size_t> byId;
    std::set<std::string> neverShown;  // entity ids with a MeshRenderer that stayed inactive: no track
    std::size_t shown = 0;             // subjects that draw: each one is a track of the file
    Rgba maxColor{0, 0, 0, 0};
    std::set<float> metallic, roughness;
    MeshRenderer first;  // the renderer the replacement's texture, material and shadows come from
    bool hasFirst = false;
    std::set<std::string> textures, normalMaps, materialFiles;
    std::set<std::string> warnings;
    Transform rootTransform;  // the root's Transform in the first frame (what `replace` gives the new entity)
    std::string rootName;
    std::vector<Mat4> bases;  // per frame: the root's parent world times the root's first local matrix
};

bool scene_has_wind(const World& w) {
    const SceneSettings& s = w.settings();
    return s.wind.x != 0.0f || s.wind.y != 0.0f || s.wind.z != 0.0f;
}

// The visuals an entity can have that are not a mesh of a MeshRenderer.
constexpr const char* kOther[] = {"Sprite",    "Text",    "ParticleEmitter", "Tilemap",   "VoxelVolume", "Water2D",
                                  "Terrain3D", "Foliage", "Crowd",           "Billboard", "Shells"};

void note_other_visuals(const World& w, Entity e, std::set<std::string>& warnings) {
    for (const TypeInfo* t : w.components_of(e))
        for (const char* other : kOther)
            if (t->name == other)
                warnings.insert(std::format("'{}': its {} is not part of the cache.", w.info(e).name, other));
}

// MeshRenderer fields set away from their defaults that a GeometryCache has nothing for.
void note_lost_fields(const World& w, Entity e, std::set<std::string>& warnings) {
    static const std::set<std::string> kCarried = {
        "mesh",     "texture",        "normalMap", "color",       "tint",           "metallic",     "roughness",
        "material", "materialColors", "uvScale",   "castShadows", "receiveShadows", "contributeGI", "lightmapScale"};
    const Json j = entity_to_json(w, e);
    const auto comps = j.find("components");
    if (comps == j.end()) return;
    const auto mr = comps->find("MeshRenderer");
    if (mr == comps->end()) return;
    std::vector<std::string> lost;
    for (const auto& [key, value] : mr->items())
        if (!kCarried.count(key)) lost.push_back(key);
    if (!lost.empty())
        warnings.insert(std::format("'{}': a GeometryCache has no {} (MeshRenderer); the cache is drawn without {}.",
                                    w.info(e).name, join(lost, ", "), lost.size() == 1 ? "it" : "them"));
}

// Poses `mr` of entity `e` and keeps what the frame needs of it.
Posed pose(const World& w, Entity e, const MeshRenderer& mr, render::BakeModel model, bool linear) {
    Posed p{std::move(model), {}, {}, {}, mr.uvScale, {}};
    p.model.pose(w.get<Animator>(e), w.get<MorphWeights>(e), p.positions, p.normals);
    p.colors = submesh_colors(mr, p.model, linear);
    return p;
}

// The slot of each submesh in the track's materials. `add` grows the list (the first run); without it a new name means the two
// runs did not match.
bool assign_slots(Posed& p, std::vector<std::string>& materials, bool add) {
    p.slots.clear();
    for (const render::BakeSubmesh& s : p.model.submeshes()) {
        const std::string name = s.material.empty() ? "default" : s.material;
        auto it = std::find(materials.begin(), materials.end(), name);
        if (it == materials.end()) {
            if (!add || materials.size() >= fmt::kMaxMaterials) return false;
            it = materials.insert(materials.end(), name);
        }
        p.slots.push_back(std::uint32_t(it - materials.begin()));
    }
    return true;
}

// Calls `visit(entity, subject index, active)` for every entity of the subtree with a MeshRenderer in this frame, and fills
// the subjects' visibility and transform of frame `f`.
template <class Visit>
void frame_of(const World& w, Entity root, const Request& req, int f, Survey& s, bool survey, Visit&& visit) {
    std::vector<Entity> tree;
    walk(w, root, req.children, tree);
    for (const auto& subject : s.subjects) {
        if (survey) {
            subject->visible.resize(std::size_t(f) + 1, false);
            subject->transforms.resize(std::size_t(f) + 1,
                                       f > 0 ? subject->transforms[std::size_t(f) - 1] : Mat4::identity());
        }
    }
    const Mat4 toTrack = s.bases[std::size_t(f)].inverse();
    for (Entity e : tree) {
        const MeshRenderer* mr = w.get<MeshRenderer>(e);
        if (survey) note_other_visuals(w, e, s.warnings);
        if (!mr) continue;
        const std::string& id = w.id_of(e);
        const bool active = w.active_in_hierarchy(e) && !w.pending_destroy(e);
        auto it = s.byId.find(id);
        if (!survey && !active && s.neverShown.count(id)) continue;
        if (it == s.byId.end()) {
            if (!survey)
                throw CommandError("not_deterministic",
                                   "The second run of the copy has an entity the first did not: '" + id + "'.",
                                   "A script that reads the real clock or files it writes cannot be recorded.");
            if (s.subjects.size() >= fmt::kMaxTracks)
                throw CommandError("too_large",
                                   std::format("More than {} entities draw a mesh in the subtree.", fmt::kMaxTracks),
                                   "Record smaller subtrees into several caches.");
            auto subject = std::make_unique<Subject>();
            subject->id = id;
            subject->name = w.info(e).name.empty() ? id : w.info(e).name;
            subject->visible.assign(std::size_t(f) + 1, false);
            subject->transforms.assign(std::size_t(f) + 1, toTrack * w.world_matrix(e));
            it = s.byId.emplace(id, s.subjects.size()).first;
            s.subjects.push_back(std::move(subject));
        }
        Subject& subject = *s.subjects[it->second];
        const Mat4 t = toTrack * w.world_matrix(e);
        if (survey) {
            subject.visible[std::size_t(f)] = active;
            subject.transforms[std::size_t(f)] = t;
        } else if (subject.visible[std::size_t(f)] != active ||
                   !std::equal(std::begin(t.m), std::end(t.m), std::begin(subject.transforms[std::size_t(f)].m))) {
            throw CommandError(
                "not_deterministic",
                std::format("'{}' is elsewhere in frame {} of the second run than of the first.", subject.name, f),
                "A script that reads the real clock or files it writes cannot be recorded.");
        }
        if (active) visit(e, *mr, subject);
    }
}

// The entity to record in a copy that has just run its first step.
Entity find_root(Copy& copy, const Json& args) { return need_entity(copy.world(), args, "entity"); }

Survey survey_copy(Copy& copy, const Request& req, const Json& args, const ImportLimits& limits, Models& files) {
    Survey s;
    copy.step_to(req.step_of(0));
    const Entity root = find_root(copy, args);
    World& w = copy.world();
    if (w.get<GeometryCache>(root))
        throw CommandError("invalid_argument", "/entity: '" + w.info(root).name + "' is already a GeometryCache.",
                           "Play the cache it has, or record the entities it was made from.");
    s.rootName = w.info(root).name;
    if (const Transform* t = w.get<Transform>(root)) s.rootTransform = *t;
    const auto parent_world = [&](const World& world) {
        const Entity p = world.parent(root);
        return p == kNullEntity ? Mat4::identity() : world.world_matrix(p);
    };
    const Mat4 parent0 = parent_world(w);
    const Mat4 local0 = parent0.inverse() * w.world_matrix(root);
    {
        const Mat4& m = w.world_matrix(root);
        const Vec3 x{m.at(0, 0), m.at(0, 1), m.at(0, 2)}, y{m.at(1, 0), m.at(1, 1), m.at(1, 2)},
            z{m.at(2, 0), m.at(2, 1), m.at(2, 2)};
        if (std::fabs(dot(x, cross(y, z))) < 1e-9f)
            throw CommandError("invalid_argument",
                               "/entity: '" + s.rootName + "' has a scale of zero in the first recorded frame.",
                               "Give it a scale, or start the recording later with `start`.");
    }
    const bool linear = w.settings().colorSpace == ColorSpace::Linear;
    Mat4 base = parent0 * local0;
    for (int f = 0; f < req.frames; ++f) {
        copy.step_to(req.step_of(f));
        report_command_progress(std::format("bake_cache: reading frame {} of {}", f + 1, req.frames));
        if (w.alive(root)) base = parent_world(w) * local0;
        s.bases.push_back(base);
        frame_of(w, root, req, f, s, true, [&](Entity e, const MeshRenderer& mr, Subject& subject) {
            if (mr.instances > 0)
                throw CommandError("unsupported_mesh",
                                   "'" + subject.name +
                                       "' draws GPU instances (MeshRenderer.instances): their "
                                       "places exist only on the GPU.",
                                   "Set instances to 0, or keep it as it is.");
            if (!mr.material.empty()) {
                const std::string why = gpu_vertex_stage(mr.material);
                if (!why.empty())
                    throw CommandError("unsupported_mesh",
                                       std::format("'{}': its material '{}' moves vertices on the GPU ({}), which "
                                                   "cannot be read back.",
                                                   subject.name, mr.material, why),
                                       "Record with \"material\": \"\" and set the material on the GeometryCache "
                                       "afterwards.");
            }
            render::BakeModel model = load_model(w, mr, limits, files, subject.procedural);
            const Animator* animator = w.get<Animator>(e);
            const bool animated = animator && !animator->palette.empty();
            if (model.wind_data() && mr.material.empty() && !animated &&
                (mr.windStrength > 0.0f || (mr.sceneWind > 0.0f && scene_has_wind(w))))
                throw CommandError("unsupported_mesh",
                                   "'" + subject.name + "' sways in the wind, which the vertex shader does.",
                                   "Set windStrength and sceneWind to 0 to record the still plant, or keep it as a "
                                   "MeshRenderer.");
            if (model.wind_data() && mr.material.empty() && (mr.windStrength > 0.0f || mr.sceneWind > 0.0f))
                s.warnings.insert(std::format("'{}': its sway in the wind (windStrength, sceneWind) is not part of the "
                                              "cache, which stands as recorded when the scene's wind changes.",
                                              subject.name));
            std::vector<std::string>& materials = subject.materials;
            const std::vector<Rgba> colors = submesh_colors(mr, model, linear);
            for (const Rgba& c : colors)
                for (int k = 0; k < 4; ++k)
                    if (std::isfinite(c[std::size_t(k)]))
                        s.maxColor[std::size_t(k)] = std::max(s.maxColor[std::size_t(k)], c[std::size_t(k)]);
            for (const render::BakeSubmesh& sm : model.submeshes()) {
                s.metallic.insert(sm.metallic.value_or(mr.metallic));
                s.roughness.insert(sm.roughness.value_or(mr.roughness));
                if (sm.ownTexture && mr.texture.empty() && mr.material.empty())
                    s.warnings.insert(std::format("'{}': the pictures of its model are not in a cache; give the "
                                                  "GeometryCache `texture`, `normalMap` or `materials`.",
                                                  subject.name));
                if (sm.ownFinish)
                    s.warnings.insert(std::format("'{}': the emissive, double-sided or transparency settings of its "
                                                  "model are not in a cache; a material file can give them back.",
                                                  subject.name));
            }
            s.textures.insert(mr.texture);
            s.normalMaps.insert(mr.normalMap);
            s.materialFiles.insert(mr.material);
            if (!s.hasFirst || e == root) {
                s.first = mr;
                s.hasFirst = true;
            }
            if (!subject.shown) {
                note_lost_fields(w, e, s.warnings);
                subject.first = pose(w, e, mr, model, linear);
                if (!assign_slots(subject.first, materials, true))
                    throw CommandError("too_large", "'" + subject.name + "' has too many materials.",
                                       "Record it from fewer meshes.");
                subject.shown = true;
                if (std::uint64_t(++s.shown) * std::uint64_t(req.frames) > fmt::kMaxTrackFrames)
                    throw CommandError("too_large",
                                       std::format("{} meshes times {} frames is more than a cache holds ({}).",
                                                   s.shown, req.frames, fmt::kMaxTrackFrames),
                                       "Lower `fps` or `duration`, or record smaller subtrees.");
            } else {
                Posed names{model, {}, {}, {}, {1, 1}, {}};
                if (!assign_slots(names, materials, true))
                    throw CommandError("too_large", "'" + subject.name + "' has too many materials.",
                                       "Record it from fewer meshes.");
            }
            if (model.vertex_count() > fmt::kMaxVertices || model.indices().size() > fmt::kMaxIndices)
                throw CommandError("too_large",
                                   std::format("'{}' has {} vertices; a geometry cache holds {} per mesh.",
                                               subject.name, model.vertex_count(), fmt::kMaxVertices),
                                   "Split the mesh into several objects.");
            subject.maxVertices = std::max(subject.maxVertices, model.vertex_count());
        });
    }
    // Entities that only showed up inactive have nothing to write.
    for (const auto& subject : s.subjects)
        if (!subject->shown) s.neverShown.insert(subject->id);
    std::erase_if(s.subjects, [](const std::unique_ptr<Subject>& subject) { return !subject->shown; });
    s.byId.clear();
    for (std::size_t i = 0; i < s.subjects.size(); ++i) s.byId[s.subjects[i]->id] = i;
    if (s.subjects.empty()) {
        std::vector<std::string> names;
        for (const TypeInfo* t : w.alive(root) ? w.components_of(root) : std::vector<const TypeInfo*>{})
            names.push_back(t->name);
        throw CommandError("nothing_to_record",
                           std::format("'{}' draws no mesh in the recorded time (it has: {}).", s.rootName,
                                       names.empty() ? std::string("nothing") : join(names, ", ")),
                           "Record an entity with a MeshRenderer, or a parent of one with \"children\": true.");
    }
    return s;
}

// One frame of a track as the writer takes it. `top` is the colour the GeometryCache gets; the vertex colour holds the rest.
GeoCacheMesh cache_mesh(const Posed& p, const Rgba& top) {
    GeoCacheMesh m;
    m.positions = p.positions;
    m.normals = p.normals;
    const std::vector<float>& uvs = p.model.uvs();
    m.uvs.resize(uvs.size());
    for (std::size_t i = 0; i + 1 < uvs.size(); i += 2) {
        m.uvs[i] = uvs[i] * p.uvScale.x;
        m.uvs[i + 1] = uvs[i + 1] * p.uvScale.y;
    }
    const std::vector<std::uint32_t>& indices = p.model.indices();
    std::vector<float> colors = p.model.colors();
    bool white = true;
    const std::vector<render::BakeSubmesh>& parts = p.model.submeshes();
    for (std::size_t i = 0; i < parts.size(); ++i) {
        const render::BakeSubmesh& part = parts[i];
        for (std::uint32_t v = part.firstVertex; v < part.firstVertex + part.vertexCount; ++v)
            for (std::size_t c = 0; c < 4; ++c) {
                float& value = colors[std::size_t(v) * 4 + c];
                value *= top[c] > 0.0f ? p.colors[i][c] / top[c] : 1.0f;
                white = white && value >= 1.0f - 0.5f / 255.0f;
            }
        // One run of triangles per material slot, however many parts of the model share it (a car's four wheels): the
        // format has no more submeshes than slots, and what told the parts apart is in the vertices.
        if (std::find(p.slots.begin(), p.slots.begin() + std::ptrdiff_t(i), p.slots[i]) !=
            p.slots.begin() + std::ptrdiff_t(i))
            continue;
        const std::uint32_t start = std::uint32_t(m.indices.size());
        for (std::size_t k = i; k < parts.size(); ++k)
            if (p.slots[k] == p.slots[i])
                m.indices.insert(m.indices.end(), indices.begin() + std::ptrdiff_t(parts[k].firstIndex),
                                 indices.begin() + std::ptrdiff_t(parts[k].firstIndex + parts[k].indexCount));
        m.submeshes.push_back({p.slots[i], start, std::uint32_t(m.indices.size()) - start});
    }
    if (!white) m.colors = std::move(colors);
    return m;
}

struct TempFile {
    stdfs::path path;
    ~TempFile() {
        if (path.empty()) return;
        std::error_code ignored;  // moved into place already, or never made
        fs::remove_file(path, ignored);
    }
};

GeoCacheWriteReport write_cache(Copy& copy, const Request& req, const Json& args, const ImportLimits& limits,
                                Models& files, Survey& s, const Rgba& top, std::ostream& out) {
    copy.step_to(req.step_of(0));
    const Entity root = find_root(copy, args);
    World& w = copy.world();
    const bool linear = w.settings().colorSpace == ColorSpace::Linear;

    std::vector<double> times;
    for (int f = 0; f < req.frames; ++f) times.push_back(double(req.step_of(f) - req.step_of(0)) / double(req.hz));
    std::vector<GeoCacheTrackDesc> tracks;
    std::set<std::string> used;
    for (const auto& subject : s.subjects) {
        GeoCacheTrackDesc d;
        d.name = used.count(subject->name) ? subject->name + " (" + subject->id + ")" : subject->name;
        used.insert(d.name);
        d.materials = subject->materials;
        d.transforms = subject->transforms;
        d.visible = subject->visible;
        tracks.push_back(std::move(d));
    }
    const auto checked = [](const Result<void>& r) {
        if (!r) throw CommandError("failed", r.error().message, r.error().hint);
    };
    GeoCacheWriter writer(out);
    checked(writer.begin(std::move(times), std::move(tracks), req.precision));
    for (auto& subject : s.subjects) subject->last = cache_mesh(subject->first, top);

    std::vector<bool> written;
    for (int f = 0; f < req.frames; ++f) {
        copy.step_to(req.step_of(f));
        report_command_progress(std::format("bake_cache: writing frame {} of {}", f + 1, req.frames));
        written.assign(s.subjects.size(), false);
        frame_of(w, root, req, f, s, false, [&](Entity e, const MeshRenderer& mr, Subject& subject) {
            const std::size_t t = s.byId.at(subject.id);
            Posed p = pose(w, e, mr, load_model(w, mr, limits, files, subject.procedural), linear);
            if (!assign_slots(p, subject.materials, false))
                throw CommandError("not_deterministic",
                                   "'" + subject.name + "' has another mesh in the second run of the copy.",
                                   "A script that reads the real clock or files it writes cannot be recorded.");
            subject.last = cache_mesh(p, top);
            checked(writer.add(t, std::size_t(f), subject.last));
            written[t] = true;
        });
        // Hidden (inactive or gone): the frame keeps the mesh it showed last, so a mesh that only hides keeps its topology.
        for (std::size_t t = 0; t < s.subjects.size(); ++t)
            if (!written[t]) checked(writer.add(t, std::size_t(f), s.subjects[t]->last));
    }
    auto report = writer.finish();
    if (!report) throw CommandError("failed", report.error().message, report.error().hint);
    return *report;
}

double rounded(double v, double scale) { return std::round(v * scale) / scale; }

Json vec_json(const Vec3& v) { return Json::array({rounded(v.x, 1e4), rounded(v.y, 1e4), rounded(v.z, 1e4)}); }

// The new entity that plays the cache where the recorded one was; the recorded one is deactivated, not destroyed.
Json replace_with_cache(Engine::Impl& I, const Json& args, const Request& req, const Survey& s,
                        const GeometryCache& component) {
    World& w = I.world;
    const Entity old = need_entity(w, args, "entity");
    const Entity e = w.create(w.info(old).name + " (cache)");
    if (const Entity parent = w.parent(old); parent != kNullEntity) w.set_parent(e, parent, false);
    w.add<Transform>(e) = s.rootTransform;
    w.add<GeometryCache>(e) = component;
    w.set_active(old, false);
    w.bump_revision(e);
    return Json{{"entity", w.id_of(e)},
                {"name", w.info(e).name},
                {"deactivated", w.id_of(old)},
                {"note", std::format("'{}' was deactivated, not destroyed: save the scene (scene.save), and remove "
                                     "it with scene.destroy once the cache looks right.",
                                     w.info(old).name)},
                {"cache", req.path}};
}

// `replace` deactivates the recorded entity and with it everything under it: what only the root was recorded of would
// go unseen with it, so what draws, lights, sounds or collides there is named first.
void check_replaceable(const World& w, Entity root) {
    static const char* const kLost[] = {"MeshRenderer", "GeometryCache", "Light",
                                        "Collider2D",   "Collider3D",    "AudioSource"};
    const auto is_lost = [](const std::string& name) {
        return std::find(std::begin(kLost), std::end(kLost), name) != std::end(kLost) ||
               std::find(std::begin(kOther), std::end(kOther), name) != std::end(kOther);
    };
    std::vector<std::string> lost;
    std::size_t more = 0;
    std::vector<Entity> below = w.children(root);
    for (std::size_t i = 0; i < below.size(); ++i) {
        const Entity e = below[i];
        for (const Entity child : w.children(e)) below.push_back(child);
        std::vector<std::string> has;
        for (const TypeInfo* t : w.components_of(e))
            if (is_lost(t->name)) has.push_back(t->name);
        if (has.empty()) continue;
        if (lost.size() == 8)
            ++more;
        else
            lost.push_back(
                std::format("'{}' ({})", w.info(e).name.empty() ? w.id_of(e) : w.info(e).name, join(has, ", ")));
    }
    if (lost.empty()) return;
    throw CommandError(
        "invalid_argument",
        std::format("/replace: with \"children\": false only the entity itself is recorded, and deactivating it would "
                    "also take what is under it: {}{}.",
                    join(lost, ", "), more ? std::format(" and {} more", more) : std::string()),
        "Pass \"children\": true to record the meshes, move what is to stay with scene.set_parent, or drop `replace` "
        "and add the GeometryCache yourself (the result gives its fields).");
}

Request parse_request(const Json& args, double fixedDt) {
    Request r;
    r.entity = string_arg(args, "entity");
    if (r.entity.empty())
        bad("/entity", "missing.", "Pass the id or name of the entity to record (scene.list_entities).");
    r.scene = string_arg(args, "scene");
    r.children = bool_arg(args, "children", true);
    r.overwrite = bool_arg(args, "overwrite", false);
    r.replace = bool_arg(args, "replace", false);
    r.hz = std::max(1, int(std::llround(1.0 / fixedDt)));
    if (!args.contains("duration")) bad("/duration", "missing.", "How many seconds to record, e.g. 2.");
    r.duration = number_arg(args, "duration", 0.0, 0.001, kMaxSeconds);
    r.start = number_arg(args, "start", 0.0, 0.0, kMaxSeconds);
    r.fps = int(std::llround(number_arg(args, "fps", std::min(30, r.hz), 1.0, double(r.hz))));
    r.precision = static_cast<float>(number_arg(args, "precision", 0.0001, fmt::kMinPrecision, fmt::kMaxPrecision));
    r.frames = int(std::floor(r.duration * double(r.fps) + 1e-6)) + 1;
    if (std::uint64_t(r.frames) > fmt::kMaxFrames)
        bad("/duration",
            std::format("{} s at {} frames per second is {} frames, more than a cache holds ({}).", r.duration, r.fps,
                        r.frames, fmt::kMaxFrames),
            "Lower `fps` or `duration`.");
    if (r.replace && !r.scene.empty())
        bad("/replace", "it changes the open scene, and `scene` records another one.",
            "Drop `replace`, or drop `scene` and open that scene first.");
    if (!r.scene.empty()) {
        r.scene = resolve_caller_project_path(r.scene, "model.bake_cache");
        if (!fs::exists(r.scene))
            bad("/scene", "there is no file '" + r.scene + "'.", "Pass a scene file of the project.");
    }
    return r;
}

void resolve_output(Request& r, const Json& args, const std::string& entityName) {
    std::string raw = string_arg(args, "path");
    if (raw.empty()) raw = "assets/" + file_slug(entityName) + ".fageo";
    r.absPath = resolve_caller_write_path(raw, "model.bake_cache");  // confinement before the name
    if (!ends_with(to_lower(raw), ".fageo"))
        bad("/path", "'" + raw + "' does not end in .fageo.", "Name it like assets/flag.fageo.");
    r.path = resolve_caller_project_path(raw, "model.bake_cache");
    if (fs::is_absolute(r.path))
        bad("/path", "'" + raw + "' is outside the project.",
            "A cache must be inside the project, so the game can "
            "load it.");
    if (!r.overwrite && fs::exists(r.path))
        throw CommandError("already_exists", "/path: '" + r.path + "' exists.",
                           "Pass \"overwrite\": true to replace it, or another path.");
}

Json bake_cache(Engine& engine, Engine::Impl& I, const Json& args) {
    Request req = parse_request(args, engine.fixed_dt());
    Json snapshot;
    std::string entityName = req.entity;
    if (req.scene.empty()) {
        const Entity e = need_entity(I.world, args, "entity");  // the teaching error before any simulation
        if (req.replace && !req.children) check_replaceable(I.world, e);
        entityName = I.world.info(e).name.empty() ? I.world.id_of(e) : I.world.info(e).name;
        SaveSceneOptions options;
        options.skipSpawned = true;  // the copy's scripts spawn them again
        options.prefabs = PrefabSave::Marks;
        snapshot = save_scene(I.world, options);
    }
    resolve_output(req, args, entityName);

    const ImportLimits limits = I.project.importLimits;
    const Json* source = req.scene.empty() ? &snapshot : nullptr;
    const std::string sceneName = req.scene.empty() ? I.currentScene : req.scene;
    const EngineConfig& base = I.cfg;
    Models files;
    Survey s;
    std::vector<std::string> scriptErrors;
    {
        Copy copy(base, source, sceneName);
        s = survey_copy(copy, req, args, limits, files);
        for (const auto& error : copy.engine().scripts().errors()) scriptErrors.push_back(error.message);
    }
    if (!scriptErrors.empty())
        s.warnings.insert(std::format("The copy's scripts failed {} time(s) while recording, first: {}",
                                      scriptErrors.size(), scriptErrors.front()));

    Rgba top{1, 1, 1, 1};
    for (std::size_t c = 0; c < 4; ++c)
        if (s.maxColor[c] > 0.0f) top[c] = s.maxColor[c];

    // Written next to where it goes, a frame at a time, and moved into place when it is whole.
    static std::atomic<unsigned> counter{0};
#ifdef _WIN32
    const long long pid = _getpid();
#else
    const long long pid = static_cast<long long>(::getpid());
#endif
    const stdfs::path target = fs::path_from_utf8(req.absPath);
    TempFile temp{target};
    temp.path += ".fa-tmp" + std::to_string(pid) + "_" + std::to_string(counter++);
    std::error_code ec;
    stdfs::create_directories(fs::os_path(target.parent_path()), ec);
    GeoCacheWriteReport report;
    {
        std::ofstream out(fs::os_path(temp.path), std::ios::binary | std::ios::trunc);
        if (!out)
            throw CommandError("failed", "Cannot write next to '" + req.path + "'.",
                               "Check the disk space and permissions.");
        Copy copy(base, source, sceneName);
        report = write_cache(copy, req, args, limits, files, s, top, out);
        out.flush();
        if (!out) throw CommandError("failed", "Writing '" + req.path + "' failed.", "Check the disk space.");
    }
    check_cancelled();
    engine.reload_assets({req.path});  // lets go of the file it replaces
    fs::replace_file(temp.path, target, ec);
    if (ec)
        throw CommandError("failed", "Cannot put '" + req.path + "' in place: " + ec.message(),
                           "Close what has the file open and run it again.");
    engine.reload_assets({req.path});

    Json result;
    result["path"] = req.path;
    result["frames"] = req.frames;
    result["fps"] = req.fps;
    result["duration"] = rounded(double(req.step_of(req.frames - 1) - req.step_of(0)) / double(req.hz), 1e6);
    Json trackList = Json::array();
    for (const auto& subject : s.subjects)
        trackList.push_back(Json{{"name", subject->name},
                                 {"entity", subject->id},
                                 {"vertices", subject->maxVertices},
                                 {"materials", subject->materials}});
    result["tracks"] = std::move(trackList);
    result["bytes"] = report.bytes;
    result["maxError"] = rounded(report.maxError, 1e7);
    result["bounds"] = Json{{"min", vec_json(report.boundsMin)}, {"max", vec_json(report.boundsMax)}};

    // The component that draws the cache as the recorded entities were drawn.
    const bool linear = I.world.settings().colorSpace == ColorSpace::Linear;
    GeometryCache component;
    component.cache = req.path;
    const auto stored = [&](float v) {
        // Whole steps of 1/10000: an exact white stays white, and the value reads well in the scene file.
        return static_cast<float>(rounded(linear ? linear_to_srgb(v) : v, 1e4));
    };
    component.color = {stored(top[0]), stored(top[1]), stored(top[2]), static_cast<float>(rounded(top[3], 1e4))};
    component.metallic = s.metallic.size() == 1 ? *s.metallic.begin() : s.first.metallic;
    component.roughness = s.roughness.size() == 1 ? *s.roughness.begin() : s.first.roughness;
    component.texture = s.first.texture;
    component.normalMap = s.first.normalMap;
    component.material = s.first.material;
    component.castShadows = s.first.castShadows;
    component.receiveShadows = s.first.receiveShadows;
    if (s.metallic.size() > 1 || s.roughness.size() > 1)
        s.warnings.insert("The recorded parts differ in metallic or roughness; a GeometryCache has one of each.");
    if (s.textures.size() > 1 || s.normalMaps.size() > 1 || s.materialFiles.size() > 1)
        s.warnings.insert("The recorded entities differ in texture, normalMap or material; the cache uses those of "
                          "one of them (GeometryCache.materials gives a slot its own material).");
    // Where the file came from, for assets.json. It is made of the meshes of the recorded entities, so what their
    // records say about who made them holds for it too.
    Json provenance = {
        {"origin", "generated"},
        {"date", assets::today()},
        {"tool", "model.bake_cache"},
        {"notes", std::format("Recorded from '{}' in {}: start {} s, duration {} s, {} fps, precision {}, {}.",
                              entityName, sceneName, req.start, req.duration, req.fps, rounded(req.precision, 1e7),
                              req.children ? "with its children" : "without its children")}};
    std::vector<std::string> meshes;
    for (const auto& [mesh, model] : files) meshes.push_back(mesh);
    inherit_provenance(provenance, meshes);
    if (auto r = assets::update_entry(req.path, [&](Json& e) { e["provenance"] = provenance; }); !r.ok())
        s.warnings.insert("'" + req.path + "' was written, but assets.json was not updated: " + r.error().message);

    if (req.replace) result["replaced"] = replace_with_cache(I, args, req, s, component);
    result["component"] =
        Json{{"cache", component.cache},
             {"color", Json::array({component.color.r, component.color.g, component.color.b, component.color.a})},
             {"metallic", component.metallic},
             {"roughness", component.roughness},
             {"texture", component.texture},
             {"normalMap", component.normalMap},
             {"material", component.material},
             {"castShadows", component.castShadows},
             {"receiveShadows", component.receiveShadows}};
    result["warnings"] = Json(std::vector<std::string>(s.warnings.begin(), s.warnings.end()));
    return result;
}

const char* kSchema = R"({"type":"object","additionalProperties":false,"required":["entity","duration"],"properties":{
    "entity":{"type":"string","description":"Id or name of the entity to record."},
    "duration":{"type":"number","minimum":0.001,"maximum":600,"description":"Seconds to record. The cache has floor(duration * fps) + 1 frames: the first and the last instant included."},
    "start":{"type":"number","minimum":0,"maximum":600,"default":0,"description":"Seconds the copy runs before the first frame (a cloth that has to settle, a walk that has to get going)."},
    "fps":{"type":"integer","minimum":1,"maximum":1000,"description":"Frames a second, at most the game's fixed rate. Default: 30 (or the fixed rate when that is lower). Playback interpolates between frames."},
    "scene":{"type":"string","description":"A scene file to record from instead of a copy of the open scene."},
    "children":{"type":"boolean","default":true,"description":"Record the entity and everything under it (one track per entity that draws a mesh); false = the entity alone."},
    "path":{"type":"string","x-fa-path":"write","description":"The cache to write, inside the project, ending in .fageo. Default: assets/<entity name>.fageo."},
    "precision":{"type":"number","minimum":0.0000001,"maximum":1000,"default":0.0001,"description":"Metres: the step positions are rounded to. Larger makes a smaller file."},
    "overwrite":{"type":"boolean","default":false,"description":"Replace the file when it exists."},
    "replace":{"type":"boolean","default":false,"description":"Also put an entity with a GeometryCache of the result where the recorded one is, and deactivate the recorded one (it is not destroyed). Not with `scene`."}}})";

}  // namespace

void register_bake_cache_commands(Engine& engine, Engine::Impl& I) {
    auto schema = parse_json(kSchema, "command schema");
    FA_ASSERT(schema.ok(), "invalid built-in command schema");
    I.commands.add(
        {"model.bake_cache",
         "Record an animated entity (skinned, morphed, spring bones, moving or procedural meshes) into a .fageo "
         "geometry "
         "cache.",
         "Simulates a copy of the scene (the open one is not touched) and writes the vertices each MeshRenderer of the "
         "entity's subtree draws, frame by frame, with its motion relative to where the entity started. A "
         "GeometryCache component plays the result; `component` in the answer holds the fields that make it look the "
         "same. Example: {\"entity\": \"Flag\", \"duration\": 2, \"fps\": 30}",
         std::move(schema.value()), false, "assets",
         "Not recordable (the command says so): voxel meshes, GPU instances, materials that move vertices in the "
         "shader, the vertex wind of a plant. Sprites, text and particles under the entity are left out with a "
         "warning. "
         "The same scene gives the same bytes. It can be cancelled, and writes the file only when it is complete. "
         "docs/assets/ASSETS_GEOMETRY_CACHE.md, \"Recording a cache\"."},
        [&engine, &I](const Json& args) -> Json { return bake_cache(engine, I, args); });
    declare_command_capabilities(I.commands, {{"model.bake_cache", capability_sets::edits_project()}});
}

}  // namespace fa
