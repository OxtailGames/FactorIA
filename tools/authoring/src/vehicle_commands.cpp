// vehicle.create and vehicle.apply_preset (docs/VEHICLES.md): a vehicle out of a model, out of the child entities of one,
// or out of simple shapes. The wheels are found by vehicle_fit.h, the numbers come from the presets
// (fa/runtime/vehicle_presets.h), and every change to the scene goes through the scene commands, so the result's `undo`
// takes it back.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <format>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <system_error>
#include <utility>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/vehicle_presets.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/components.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/serialize.h"
#include "fa/scene/thrust.h"
#include "fa/scene/tracks.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/vehicle_math.h"
#include "fa/scene/water.h"
#include "fa/scene/world.h"
#include "vehicle_aircraft.h"
#include "vehicle_fit.h"
#include "vehicle_sounds.h"

namespace fa {

namespace {

using vehicle_fit::Box;
using vehicle_fit::Part;

constexpr const char* kWheelTag = "vehicle:wheel";  // the Wheel entities this command made
constexpr const char* kPivotTag = "vehicle:pivot";  // what Wheel.visual names
constexpr const char* kBodyTag = "vehicle:body";    // the entity that took over the model of the root
constexpr const char* kPartTag = "vehicle:part";    // the simple shapes
constexpr const char* kHitchTag = "vehicle:hitch";
constexpr float kSmallestWheel = 0.05f, kLargestWheel = 2.5f;  // radius in metres
constexpr std::size_t kMaxVehicleWheels = 64;                  // what the validation of Vehicle allows
constexpr std::size_t kMaxSourcePoints = 4u << 20;             // vertices of all the child meshes together
constexpr std::size_t kMaxListed = 24;                         // parts listed in an error
constexpr int kMaxFolders = 100;                               // <name>, <name>_2... tried for the split files

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void refuse(const std::string& message, const std::string& hint, Json data = nullptr) {
    throw CommandError("invalid_argument", message, hint, std::move(data));
}

double tidy(double v) { return vehicle_tidy(v); }
// Positions: a tenth of a millimetre, so that -1e-9 and 0 read the same.
double fine(double v) { return std::isfinite(v) ? std::round(v * 1e4) / 1e4 + 0.0 : 0.0; }
Json numbers(Vec3 v) { return Json::array({fine(v.x), fine(v.y), fine(v.z)}); }

Json line(const char* command, Json args) { return Json::object({{"command", command}, {"args", std::move(args)}}); }

Json run(Engine::Impl& I, const std::string& name, const Json& args) {
    CommandResult r = I.commands.call(name, args);
    if (!r.ok) {
        auto text = [&](const char* k) {
            return r.error.is_object() && r.error.contains(k) && r.error[k].is_string() ? r.error[k].get<std::string>()
                                                                                        : std::string();
        };
        throw CommandError(text("code"), text("message") + " (in " + name + ")", text("hint"));
    }
    return r.result;
}

std::string called(const World& w, Entity e) {
    const std::string& name = w.info(e).name;
    return "'" + (name.empty() ? w.id_of(e) : name) + "'";
}

// ---------------------------------------------------------------------------------------------------------- yaw
// Turns about Y in quarter turns, exact: degrees is 0, 90, -90 or 180.

Vec3 turn_yaw(Vec3 v, int degrees) {
    switch ((degrees % 360 + 360) % 360) {
        case 90: return {v.z, v.y, -v.x};
        case 180: return {-v.x, v.y, -v.z};
        case 270: return {-v.z, v.y, v.x};
        default: return v;
    }
}

Vec3 turned_rotation(Vec3 euler, int degrees, bool before) {
    if (degrees == 0) return euler;
    if (euler.x == 0.0f && euler.z == 0.0f) {
        float y = std::fmod(euler.y + float(degrees), 360.0f);
        if (y > 180.0f) y -= 360.0f;
        if (y <= -180.0f) y += 360.0f;
        return {0, y, 0};
    }
    const Quat turn = Quat::from_euler_deg({0, float(degrees), 0});
    const Quat q = Quat::from_euler_deg(euler);
    return (before ? turn * q : q * turn).to_euler_deg();
}

// The yaw the entity turns by so that a model facing `forward` faces -Z (the model itself is turned back by it).
int yaw_of(Vec3 forward) {
    if (forward.z > 0.5f) return 180;
    if (forward.x > 0.5f) return -90;
    if (forward.x < -0.5f) return 90;
    return 0;
}

const char* forward_name(Vec3 f) { return f.x > 0.5f ? "+x" : f.x < -0.5f ? "-x" : f.z > 0.5f ? "+z" : "-z"; }

// ---------------------------------------------------------------------------------------------------------- journal

// The fields a command may write back (read-only state is left out), as entity_to_json spells them.
Json writable(const World& w, Entity e, const std::string& component) {
    EntityJsonOptions o;
    o.includeDefaults = true;
    o.includeChildren = false;
    const Json all = entity_to_json(w, e, o);
    Json out = Json::object();
    const TypeInfo* type = TypeRegistry::global().find_ci(component);
    if (!type || !all.contains("components") || !all["components"].contains(type->name)) return out;
    const Json& values = all["components"][type->name];
    for (const FieldInfo& f : type->fields)
        if (!f.readOnly && values.contains(f.name)) out[f.name] = values[f.name];
    return out;
}

// Every change goes through a command and leaves the calls that take it back. A failure half-way runs them.
class Journal {
public:
    explicit Journal(Engine::Impl& engine) : I(engine) {}

    Entity entity(const std::string& id) const {
        const Entity e = I.world.find_by_id(id);
        if (e.is_null()) throw CommandError("failed", "the entity '" + id + "' is gone", "Run the command again.");
        return e;
    }

    std::string spawn(const Json& args) {
        const Json r = run(I, "scene.spawn", args);
        const std::string id = r.value("id", std::string());
        steps_.push_back({line("scene.destroy", {{"id", id}})});
        return id;
    }

    void set(const std::string& id, const std::string& component, const Json& fields) {
        const Entity e = entity(id);
        const TypeInfo* type = TypeRegistry::global().find_ci(component);
        std::vector<Json> back;
        if (type && std::as_const(I.world).get(e, *type)) {
            const Json now = writable(I.world, e, component);
            Json old = Json::object();
            for (auto it = fields.begin(); it != fields.end(); ++it)
                if (now.contains(it.key())) old[it.key()] = now[it.key()];
            back.push_back(line("scene.set_component", {{"id", id}, {"component", component}, {"fields", old}}));
        } else {
            back.push_back(line("scene.remove_component", {{"id", id}, {"component", component}}));
        }
        run(I, "scene.set_component", {{"id", id}, {"component", component}, {"fields", fields}});
        steps_.push_back(std::move(back));
    }

    void remove(const std::string& id, const std::string& component) {
        const Json old = writable(I.world, entity(id), component);
        run(I, "scene.remove_component", {{"id", id}, {"component", component}});
        steps_.push_back({line("scene.set_component", {{"id", id}, {"component", component}, {"fields", old}})});
    }

    void reparent(const std::string& id, const std::string& parent) {
        const Entity e = entity(id);
        const Entity old = I.world.parent(e);
        const Json transform = writable(I.world, e, "Transform");
        const Json oldParent = old.is_null() ? Json() : Json(I.world.id_of(old));
        run(I, "scene.set_parent", {{"id", id}, {"parent", parent}, {"keepWorldTransform", true}});
        steps_.push_back(
            {line("scene.set_parent", {{"id", id}, {"parent", oldParent}, {"keepWorldTransform", false}}),
             line("scene.set_component", {{"id", id}, {"component", "Transform"}, {"fields", transform}})});
    }

    // `ids` must not hold one entity below another.
    void destroy(const std::vector<std::string>& ids) {
        if (ids.empty()) return;
        const Json copy = run(I, "scene.copy_entities", {{"ids", ids}});
        const std::string text = copy.value("text", std::string());
        steps_.push_back({line("scene.paste_entities", {{"text", text}, {"keepParents", true}})});
        for (const std::string& id : ids) run(I, "scene.destroy", {{"id", id}});
    }

    // The calls that take everything back, newest change first.
    Json undo() const {
        Json out = Json::array();
        for (auto step = steps_.rbegin(); step != steps_.rend(); ++step)
            for (const Json& c : *step) out.push_back(c);
        return out;
    }

    void roll_back() {
        const Json calls = undo();
        for (const Json& c : calls) I.commands.call(c["command"].get<std::string>(), c["args"]);
        steps_.clear();
    }

private:
    Engine::Impl& I;
    std::vector<std::vector<Json>> steps_;
};

// ---------------------------------------------------------------------------------------------------------- files

struct NewFile {
    std::string path;  // as resolve_for_write spells it
    std::vector<std::uint8_t> bytes;
    bool existed = false;
    std::vector<std::uint8_t> before;
};

std::string project_path(const std::string& path, const char* pointer, fs::ManagedFolders managed) {
    auto resolved = fs::resolve_for_write(path, fs::WriteRoot::Project, false, managed);
    if (!resolved) refuse(std::string(pointer) + ": " + resolved.error().message, resolved.error().hint);
    return fs::project_spelling(*resolved);
}

void undo_files(const std::vector<NewFile>& files, std::size_t written) {
    for (std::size_t i = 0; i < written; ++i) {
        const NewFile& f = files[i];
        if (f.existed) {
            (void)fs::write_bytes(f.path, f.before.data(), f.before.size());
        } else if (auto p = fs::resolve_for_write(f.path, fs::WriteRoot::Project, false); p) {
            std::error_code ec;
            fs::remove_file(*p, ec);
        }
    }
}

// The strings of a scene, but not those of the components of the entities in `mine`, in lower case.
void shown_paths(const Json& j, const std::set<std::string>& mine, std::set<std::string>& out) {
    if (j.is_string()) {
        const std::string& s = j.get_ref<const std::string&>();
        if (s.find('/') != std::string::npos) out.insert(to_lower(s));
        return;
    }
    if (j.is_array()) {
        for (const Json& v : j) shown_paths(v, mine, out);
        return;
    }
    if (!j.is_object()) return;
    const auto id = j.find("id");
    const bool own = id != j.end() && id->is_string() && mine.count(id->get<std::string>()) != 0;
    for (auto it = j.begin(); it != j.end(); ++it)
        if (!(own && it.key() == "components")) shown_paths(it.value(), mine, out);
}

// Whether something other than this vehicle (the entities `mine`) names a folder or a file in it: the scene as it is
// now, or any scene or prefab file. Ids are only unique in their scene, so `mine` counts in the open scene and in its
// file, and every entity of the other files is somebody else's. Read once, when first asked.
class Users {
public:
    Users(Engine::Impl& engine, std::set<std::string> mine) : I(engine), mine_(std::move(mine)) {}

    bool any(const std::string& folder) {
        if (!read_) read();
        const std::string low = to_lower(folder);
        if (paths_.count(low)) return true;
        const auto first = paths_.lower_bound(low + "/");
        return first != paths_.end() && starts_with(*first, low + "/");
    }

private:
    void read() {
        read_ = true;
        shown_paths(save_scene(I.world), mine_, paths_);
        const std::string open = to_lower(I.currentScene);
        const std::set<std::string> nobody;
        for (const std::string& file : project_scene_files())
            if (auto text = fs::read_text(file))
                shown_paths(parse_json_lenient(*text), to_lower(file) == open ? mine_ : nobody, paths_);
    }

    Engine::Impl& I;
    std::set<std::string> mine_;
    std::set<std::string> paths_;
    bool read_ = false;
};

// Who the files of a folder are, as far as writing this vehicle there goes.
struct Claim {
    std::string other;      // a file that differs and is another vehicle's, "" = none
    std::string foreign;    // a file that differs and this command did not make, "" = none
    std::string differs;    // a file that differs and is this vehicle's to write again, "" = none
    bool borrowed = false;  // files are there already and somebody else shows them: the folder is not this vehicle's
};

// Reads what is there. A file that differs is this vehicle's when this command made it from the same model and nothing
// else shows the folder: a copy of the vehicle shows it too, and names it in its own Vehicle.setup.
Claim claim_files(std::vector<NewFile>& files, const std::string& folder, const std::string& source, bool own,
                  Users& users) {
    Claim claim;
    bool any = false;
    for (NewFile& f : files) {
        if (!fs::exists(f.path)) continue;
        auto now = fs::read_bytes(f.path);
        if (!now) refuse(now.error().message, now.error().hint);
        any = true;
        f.existed = true;
        f.before = std::move(now.value());
        if (f.before == f.bytes) continue;
        const Json entry = assets::entry(f.path);
        const Json made =
            entry.contains("provenance") && entry["provenance"].is_object() ? entry["provenance"] : Json::object();
        auto said = [&](const char* key) {
            return made.contains(key) && made[key].is_string() ? made[key].get<std::string>() : std::string();
        };
        if (said("tool") != "vehicle.create")
            claim.foreign = f.path;
        else if (said("derivedFrom") != source || users.any(folder))
            claim.other = f.path;
        else
            claim.differs = f.path;
    }
    claim.borrowed = any && !own && users.any(folder);
    return claim;
}

// ---------------------------------------------------------------------------------------------------------- source

enum class Mode { Split, Children, Shapes };

const char* mode_name(Mode m) { return m == Mode::Split ? "model" : m == Mode::Children ? "entity" : "placeholder"; }

struct Request {
    Entity entity = kNullEntity;  // kNullEntity: a new one
    std::string id, name, model, dir, forward;
    const VehiclePreset* preset = nullptr;
    const VehicleFeel* feel = nullptr;
    std::vector<std::string> wheels;
    Vec3 position{};
    double scale = 1.0, mass = 0.0;
    bool replace = false, dryRun = false, fromModel = false;
    bool ownDir = false;      // `dir` was given
    std::string keptForward;  // the front of the first vehicle.create, when `forward` is left out
};

// What the entity looks like to the planner: with `replace`, what it was before the earlier vehicle.create.
struct View {
    Json setup = Json::object();                 // Vehicle.setup of an earlier run
    std::map<std::string, std::string> parents;  // children mode: piece that was moved -> the parent it had
    int turned = 0;                              // the turn that run gave the entity
    float entityScale = 1.0f;                    // the factor it put on the entity's scale
    float scale = 1.0f;                          // the entity's world scale before it
    Json renderer;                               // the root's MeshRenderer fields (null: none)
    std::vector<Entity> tagged;                  // the topmost parts that run made
    bool isNew = false;                          // no entity yet
};

bool is_tagged(const World& w, Entity e) {
    for (const char* tag : {kWheelTag, kPivotTag, kBodyTag, kPartTag, kHitchTag})
        if (w.has_tag(e, tag)) return true;
    return false;
}

// The entities below `root` (parents first), without the made parts but with what was moved under them.
struct Below {
    std::vector<Entity> all;     // every descendant
    std::vector<Entity> tagged;  // the made ones whose parent is not made
};

Below below(const World& w, Entity root) {
    Below out;
    std::vector<Entity> queue{root};
    for (std::size_t k = 0; k < queue.size(); ++k)
        for (Entity c : w.children(queue[k])) {
            queue.push_back(c);
            out.all.push_back(c);
            const Entity p = w.parent(c);
            if (is_tagged(w, c) && (p == root || !is_tagged(w, p))) out.tagged.push_back(c);
        }
    return out;
}

float world_scale(const World& w, Entity e, const std::string& id) {
    const Mat4 m = w.world_matrix(e);
    const Vec3 x = m.transform_dir({1, 0, 0}), y = m.transform_dir({0, 1, 0}), z = m.transform_dir({0, 0, 1});
    if (dot(cross(x, y), z) < 0.0f)
        refuse("'" + id + "' is mirrored (a negative scale, its own or a parent's): a vehicle cannot be mirrored",
               "Give it and its parents a positive Transform.scale.");
    const float a = length(x), b = length(y), c = length(z);
    const float low = std::min({a, b, c}), high = std::max({a, b, c});
    if (!(low > 1e-6f) || high > 1.01f * low)
        refuse("'" + id + "' is not scaled the same on every axis, which round wheels do not survive",
               "Set Transform.scale (of it and its parents) to one number on the three axes.");
    return (a + b + c) / 3.0f;
}

// Vehicle.setup is a field anybody can write: a value of another type reads as absent.
std::string setup_text(const Json& setup, const char* key) {
    const auto it = setup.find(key);
    return it != setup.end() && it->is_string() ? it->get<std::string>() : std::string();
}
bool setup_flag(const Json& setup, const char* key) {
    const auto it = setup.find(key);
    return it != setup.end() && it->is_boolean() && it->get<bool>();
}
double setup_number(const Json& setup, const char* key, double low, double high, double fallback) {
    const auto it = setup.find(key);
    return it != setup.end() && it->is_number() ? std::clamp(it->get<double>(), low, high) : fallback;
}

View view_of(Engine::Impl& I, const Request& r) {
    View v;
    v.isNew = r.entity.is_null();
    if (v.isNew) return v;
    const World& w = I.world;
    const Entity e = r.entity;
    if (w.get<RigidBody2D>(e))
        refuse("'" + r.id + "' has a RigidBody2D: vehicles are 3D", "Remove it, or pick another entity.");
    for (Entity p = w.parent(e); !p.is_null(); p = w.parent(p))
        if (w.get<Vehicle>(p))
            refuse("'" + r.id + "' is part of the vehicle " + called(w, p), "Run it on " + called(w, p) + ".");
    const Vehicle* vehicle = w.get<Vehicle>(e);
    if (vehicle && !r.replace && !r.dryRun)
        refuse("'" + r.id + "' is already a vehicle",
               "Pass \"replace\": true to make it again, or use vehicle.apply_preset to change its tuning only.");
    if (vehicle && vehicle->setup.is_object()) v.setup = vehicle->setup;
    const Below b = below(w, e);
    v.tagged = b.tagged;
    for (Entity c : b.all) {
        if (w.get<Vehicle>(c))
            refuse("'" + r.id + "' has a vehicle below it (" + called(w, c) + ")",
                   "A vehicle cannot hold another: move it out first.");
        if (w.get<Wheel>(c) && !w.has_tag(c, kWheelTag))
            refuse("'" + r.id + "' already has wheels made by hand (" + called(w, c) + ")",
                   "Use vehicle.apply_preset {\"entity\": \"" + r.id +
                       "\", \"preset\": ...} to tune them, or delete them to have them made.");
    }
    const std::string mode = setup_text(v.setup, "mode");
    if (const auto parents = v.setup.find("parents"); parents != v.setup.end() && parents->is_object())
        for (auto it = parents->begin(); it != parents->end(); ++it)
            if (it.value().is_string()) v.parents.emplace(it.key(), it.value().get<std::string>());
    if (v.setup.contains("turned") && v.setup["turned"].is_number())
        v.turned = int(std::clamp(v.setup["turned"].get<double>(), -360.0, 360.0));
    if (v.setup.contains("entityScale") && v.setup["entityScale"].is_number())
        v.entityScale = float(std::clamp(v.setup["entityScale"].get<double>(), 1e-4, 1e4));
    v.scale = world_scale(w, e, r.id) / v.entityScale;
    if (w.get<MeshRenderer>(e)) v.renderer = writable(w, e, "MeshRenderer");
    if (mode == "split" || mode == "children") {
        for (Entity c : b.tagged)
            if (w.has_tag(c, kBodyTag) && w.get<MeshRenderer>(c)) {
                if (!setup_flag(v.setup, "fromModel")) v.renderer = writable(w, c, "MeshRenderer");
                if (mode == "split" && v.setup.contains("source")) v.renderer["mesh"] = v.setup["source"];
            }
    }
    return v;
}

bool is_gltf(const std::string& path) {
    const std::string low = to_lower(path);
    return ends_with(low, ".glb") || ends_with(low, ".gltf");
}

struct Source {
    Mode mode = Mode::Shapes;
    std::vector<Part> parts;
    std::vector<Entity> entity;  // Children: the entity of each part
    std::string path;            // Split: the model
    std::vector<std::string> warnings;
    vehicle_fit::Detection found;
};

std::vector<Part> gltf_parts(Engine::Impl& I, const std::string& path) {
    auto nodes = read_gltf_nodes(path, I.world.import_limits());
    if (!nodes) refuse(nodes.error().message, nodes.error().hint);
    std::vector<Part> parts;
    parts.reserve(nodes->size());
    for (GltfNode& n : nodes.value()) parts.push_back({std::move(n.name), n.parent, std::move(n.points)});
    return parts;
}

// The child entities (and the root's own mesh) as parts, in the entity's space as the view has it.
void child_parts(Engine::Impl& I, const Request& r, const View& v, Source& s) {
    const World& w = I.world;
    const Mat4 toRoot = w.world_matrix(r.entity).inverse();
    std::map<std::uint32_t, int> index;  // entity index -> part
    std::size_t points = 0;
    auto add = [&](Entity e, int parent, const std::string& mesh) {
        Part part;
        part.name = w.info(e).name.empty() ? w.id_of(e) : w.info(e).name;
        part.parent = parent;
        if (!mesh.empty()) {
            if (starts_with(mesh, "mesh:")) {
                s.warnings.push_back(called(w, e) + " shows a mesh made at run time, which is not measured");
            } else if (auto g = load_mesh_geometry(mesh, w.import_limits()); g) {
                points += (*g)->positions.size();
                if (points > kMaxSourcePoints)
                    refuse("the meshes below '" + r.id + "' have over " + std::to_string(kMaxSourcePoints) +
                               " vertices together",
                           "Use lower-detail meshes, or export the whole car as one glTF file and pass `model`.");
                const Mat4 m = toRoot * w.world_matrix(e);
                part.points.reserve((*g)->positions.size());
                for (const Vec3& p : (*g)->positions) part.points.push_back(turn_yaw(m.transform_point(p), v.turned));
            } else {
                s.warnings.push_back(called(w, e) + ": " + g.error().message);
            }
        }
        s.parts.push_back(std::move(part));
        s.entity.push_back(e);
        return int(s.parts.size()) - 1;
    };
    const Below b = below(w, r.entity);
    for (Entity c : b.all) {
        if (is_tagged(w, c)) continue;
        const MeshRenderer* mr = w.get<MeshRenderer>(c);
        index[c.index] = add(c, -1, mr ? mr->mesh : std::string());
    }
    // Under which part each one is, as it was before an earlier run moved it under a pivot or to the root.
    for (std::size_t i = 0; i < s.entity.size(); ++i) {
        const Entity c = s.entity[i];
        Entity up = w.parent(c);
        if (up == r.entity || is_tagged(w, up))
            if (const auto had = v.parents.find(w.id_of(c)); had != v.parents.end()) up = w.find_by_id(had->second);
        const auto parent = up.is_null() ? index.end() : index.find(up.index);
        if (parent != index.end()) s.parts[i].parent = parent->second;
    }
    // A hand-written setup could close a loop, which the walks up the parts would not leave.
    for (Part& part : s.parts) {
        std::size_t steps = 0;
        for (int p = part.parent; p >= 0 && steps <= s.parts.size(); p = s.parts[std::size_t(p)].parent) ++steps;
        if (steps > s.parts.size()) part.parent = -1;
    }
    // The root's own mesh is body or a wheel, but never the parent of the others.
    const bool any = std::any_of(s.parts.begin(), s.parts.end(), [](const Part& p) { return !p.points.empty(); });
    if (any && v.renderer.is_object() && v.renderer.contains("mesh") && v.renderer["mesh"].is_string())
        add(r.entity, -1, v.renderer["mesh"].get<std::string>());
}

bool has_mesh(const std::vector<Part>& parts) {
    return std::any_of(parts.begin(), parts.end(), [](const Part& p) { return !p.points.empty(); });
}

std::string part_list(const std::vector<Part>& parts) {
    std::string out;
    std::size_t n = 0, more = 0;
    for (const Part& p : parts) {
        if (p.points.empty()) continue;
        if (n == kMaxListed) {
            ++more;
            continue;
        }
        Box box;
        for (const Vec3& q : p.points) box.add(q);
        const Vec3 d = box.size();
        out += (n++ ? ", " : "") + std::string("'") + p.name + "' (" + std::to_string(tidy(d.x)).substr(0, 6) + " x " +
               std::to_string(tidy(d.y)).substr(0, 6) + " x " + std::to_string(tidy(d.z)).substr(0, 6) + ")";
    }
    if (more) out += " and " + std::to_string(more) + " more";
    return out;
}

std::vector<int> named_parts(const Request& r, const std::vector<Part>& parts) {
    std::vector<std::string> names;
    for (const Part& p : parts)
        if (!p.name.empty()) names.push_back(p.name);
    std::vector<int> chosen;
    for (std::size_t k = 0; k < r.wheels.size(); ++k) {
        bool any = false;
        for (std::size_t i = 0; i < parts.size(); ++i)
            if (parts[i].name == r.wheels[k]) {
                chosen.push_back(int(i));
                any = true;
            }
        if (!any)
            refuse("/wheels/" + std::to_string(k) + ": the model has no part named '" + r.wheels[k] + "'",
                   did_you_mean(r.wheels[k], names) + " It has: " + part_list(parts) + ".");
    }
    std::sort(chosen.begin(), chosen.end());
    chosen.erase(std::unique(chosen.begin(), chosen.end()), chosen.end());
    // One below another chosen part is that part's.
    std::vector<int> top;
    for (int i : chosen) {
        bool inside = false;
        for (int p = parts[std::size_t(i)].parent; p >= 0 && !inside; p = parts[std::size_t(p)].parent)
            inside = std::binary_search(chosen.begin(), chosen.end(), p);
        if (!inside) top.push_back(i);
    }
    return top;
}

// A model shown by an entity below the one given is not split where it is: it would be left in view. With `model`, the
// child that shows that file; without, one that shows a glTF with wheels in it.
void refuse_child_model(Engine::Impl& I, const Request& r, const std::string& model) {
    const World& w = I.world;
    std::set<std::string> looked;
    for (Entity c : below(w, r.entity).all) {
        const MeshRenderer* mr = w.get<MeshRenderer>(c);
        if (is_tagged(w, c) || !mr || !is_gltf(mr->mesh)) continue;
        if (!model.empty()) {
            if (fs::normalize(mr->mesh) != fs::normalize(model)) continue;
        } else {
            if (!looked.insert(mr->mesh).second) continue;
            const auto nodes = read_gltf_nodes(mr->mesh, w.import_limits());
            if (!nodes) continue;  // a file that cannot be read is reported where the child's mesh is measured
            std::vector<Part> parts;
            parts.reserve(nodes->size());
            for (const GltfNode& n : *nodes) parts.push_back({n.name, n.parent, n.points});
            if (vehicle_fit::detect_wheels(parts).wheels.empty()) continue;
        }
        const std::string child = w.id_of(c);
        refuse(called(w, c) + " below '" + r.id + "' already shows '" + mr->mesh +
                   "', which vehicle.create does not split from above",
               "Pass \"entity\": \"" + child +
                   "\" (and no `model`) to make that one the vehicle, or move its MeshRenderer to '" + r.id +
                   "', delete it and run this again.");
    }
}

Source find_source(Engine::Impl& I, const Request& r, const View& v) {
    Source s;
    auto detect = [&] {
        if (r.wheels.empty()) {
            s.found = vehicle_fit::detect_wheels(s.parts);
            return;
        }
        s.found = vehicle_fit::chosen_wheels(s.parts, named_parts(r, s.parts));
        if (s.found.wheels.size() == 1)
            refuse("/wheels: these names are one wheel, and a vehicle needs at least two",
                   "Name every road wheel. It has: " + part_list(s.parts) + ".");
    };
    std::string rootMesh;
    if (v.renderer.is_object() && v.renderer.contains("mesh") && v.renderer["mesh"].is_string())
        rootMesh = v.renderer["mesh"].get<std::string>();
    if (!r.model.empty() && !rootMesh.empty() && rootMesh != r.model)
        refuse("'" + r.id + "' already shows '" + rootMesh + "', and `model` says '" + r.model + "'",
               "Leave `model` out to use what it shows, or leave `entity` out to make a new one.");
    const std::string model = !r.model.empty() ? r.model : is_gltf(rootMesh) ? rootMesh : std::string();
    if (!v.isNew && !is_gltf(rootMesh) && !r.model.empty()) refuse_child_model(I, r, r.model);
    if (!model.empty()) {
        s.mode = Mode::Split;
        s.path = model;
        s.parts = gltf_parts(I, model);
        detect();
        if (!s.found.wheels.empty()) return s;
    }
    if (!v.isNew) {
        Source children;
        children.mode = Mode::Children;
        child_parts(I, r, v, children);
        if (has_mesh(children.parts)) {
            const Source split = std::move(s);
            s = std::move(children);
            detect();
            if (!s.found.wheels.empty()) return s;
            if (split.mode == Mode::Split) s = split;
        }
    }
    if (!v.isNew && !is_gltf(rootMesh) && r.model.empty()) refuse_child_model(I, r, std::string());
    if (s.mode == Mode::Split || has_mesh(s.parts)) {
        std::string why;
        for (const vehicle_fit::Ignored& i : s.found.ignored) why += " '" + i.name + "': " + i.reason + ".";
        const auto meshes =
            std::count_if(s.parts.begin(), s.parts.end(), [](const Part& p) { return !p.points.empty(); });
        refuse("no wheels were found in " + (s.mode == Mode::Split ? "'" + s.path + "'" : "'" + r.id + "'"),
               (meshes == 1 ? "It is a single mesh: split the wheels into objects of their own in the modelling tool "
                              "and export it again. It has: "
                            : "Name the wheels in `wheels`. It has: ") +
                   part_list(s.parts) + "." + why);
    }
    s.mode = Mode::Shapes;
    if (!rootMesh.empty() && !is_gltf(rootMesh))
        s.warnings.push_back("'" + r.id + "' shows '" + rootMesh +
                             "', which is not split: only a glTF model (.glb, .gltf) is split into a body and wheels. "
                             "The simple shapes are built beside it: remove its MeshRenderer, or export it as glTF");
    return s;
}

// ---------------------------------------------------------------------------------------------------------- plan

struct PlanWheel {
    Vec3 centre{};  // metres, in the vehicle's space
    Vec3 source{};  // in the source's space
    float radius = 0, width = 0;
    WheelSlot slot;
    std::string name;
    std::vector<int> parts, tops;
};

struct Plan {
    Source source;
    std::vector<PlanWheel> wheels;
    int yaw = 0;             // the entity turns by it; the art is turned back
    int entityTurn = 0;      // what is really written to the entity's rotation
    std::string forward;     // the side of the source its front looks to, "" for the simple shapes
    float S = 1.0f;          // metres per unit of the source
    Vec3 shift{};            // metres, added after turning
    float localUnit = 1.0f;  // metres per unit of the entity's space afterwards
    Box whole, body;         // metres, in the vehicle's space
    Box chassis;
    Vec3 com{};
    float mass = 0, massRatio = 1, radiusRatio = 1;
    bool grounded = false;  // the entity's origin is put on the ground under the middle
    std::vector<std::string> guessed, warnings;

    Vec3 metres(Vec3 v) const { return turn_yaw(v, -yaw) * S + shift; }
    Vec3 local(Vec3 m) const { return m * (1.0f / localUnit); }
};

Box turned_box(const Plan& p, const Box& b) {
    Box out;
    if (b.empty) return out;
    out.add(p.metres(b.lo));
    out.add(p.metres(b.hi));
    return out;
}

void shape_wheels(const VehiclePreset& preset, Plan& p) {
    const std::size_t axles = preset.axles.size();
    for (std::size_t a = 0; a < axles; ++a) {
        const float radius = preset.wheelRadius;
        const float width = a > 0 && preset.rearWheelWidth > 0.0f ? preset.rearWheelWidth : preset.wheelWidth;
        for (int side : {-1, 1}) {
            if (preset.track <= 0.0f && side > 0) continue;
            PlanWheel w;
            w.centre = {preset.track <= 0.0f ? 0.0f : float(side) * preset.track * 0.5f, radius, preset.axles[a]};
            w.source = w.centre;
            w.radius = radius;
            w.width = width;
            p.wheels.push_back(std::move(w));
        }
    }
    for (const VehicleBox& b : preset.boxes) {
        p.body.add(b.centre - b.size * 0.5f);
        p.body.add(b.centre + b.size * 0.5f);
    }
    p.whole = p.body;
    for (const PlanWheel& w : p.wheels) {
        const Vec3 half{w.width * 0.5f, w.radius, w.radius};
        p.whole.add(w.centre - half);
        p.whole.add(w.centre + half);
    }
}

// Left and right wheels of an axle that are all but mirrored are made exactly so.
void mirror_pairs(std::vector<PlanWheel>& wheels) {
    for (PlanWheel& left : wheels) {
        if (left.slot.side >= 0) continue;
        for (PlanWheel& right : wheels) {
            if (right.slot.side <= 0 || right.slot.axle != left.slot.axle) continue;
            const float r = (left.radius + right.radius) * 0.5f;
            if (std::fabs(left.centre.y - right.centre.y) > 0.2f * r ||
                std::fabs(left.centre.z - right.centre.z) > 0.2f * r ||
                std::fabs(left.radius - right.radius) > 0.2f * r)
                continue;
            const float y = (left.centre.y + right.centre.y) * 0.5f, z = (left.centre.z + right.centre.z) * 0.5f;
            const float width = (left.width + right.width) * 0.5f;
            left.centre.y = right.centre.y = y;
            left.centre.z = right.centre.z = z;
            left.radius = right.radius = r;
            left.width = right.width = width;
            break;
        }
    }
}

void name_wheels(std::vector<PlanWheel>& wheels) {
    int front = 1 << 30, back = -(1 << 30);
    for (const PlanWheel& w : wheels) {
        front = std::min(front, w.slot.axle);
        back = std::max(back, w.slot.axle);
    }
    std::set<int> axles;
    for (const PlanWheel& w : wheels) axles.insert(w.slot.axle);
    std::map<std::string, int> used;
    for (PlanWheel& w : wheels) {
        const std::string axle = axles.size() > 2       ? "a" + std::to_string(w.slot.axle + 1)
                                 : w.slot.axle == front ? std::string("f")
                                                        : std::string("r");
        std::string name = "wheel_" + axle + (w.slot.side < 0 ? "l" : w.slot.side > 0 ? "r" : "");
        const int n = ++used[name];
        if (n > 1) name += "_" + std::to_string(n);
        w.name = std::move(name);
    }
}

void layout(const VehiclePreset& preset, std::vector<PlanWheel>& wheels) {
    std::stable_sort(wheels.begin(), wheels.end(), [](const PlanWheel& a, const PlanWheel& b) {
        if (std::fabs(a.centre.z - b.centre.z) > kAxleGroupDistance) return a.centre.z < b.centre.z;
        return a.centre.x < b.centre.x;
    });
    std::vector<WheelPlacement> places;
    for (const PlanWheel& w : wheels) places.push_back({w.centre.x, w.centre.z});
    const Vehicle defaults;
    DriveLayout drive = defaults.drive;
    if (preset.fields.contains("Vehicle") && preset.fields["Vehicle"].contains("drive")) {
        const std::string said = preset.fields["Vehicle"].value("drive", std::string());
        drive = said == "rear" ? DriveLayout::Rear : said == "all" ? DriveLayout::All : DriveLayout::Front;
    }
    const std::vector<WheelSlot> slots = wheel_layout(places, drive);
    for (std::size_t i = 0; i < wheels.size(); ++i) wheels[i].slot = slots[i];
}

// The mean z of the front axle and of the others, weighted by the share of the weight on the front.
float com_along(const std::vector<PlanWheel>& wheels, float frontWeight) {
    int front = 1 << 30;
    for (const PlanWheel& w : wheels) front = std::min(front, w.slot.axle);
    double f = 0, r = 0;
    int nf = 0, nr = 0;
    for (const PlanWheel& w : wheels) {
        if (w.slot.axle == front)
            f += w.centre.z, ++nf;
        else
            r += w.centre.z, ++nr;
    }
    if (nf == 0) return float(r / std::max(nr, 1));
    if (nr == 0) return float(f / nf);
    return float(double(frontWeight) * f / nf + (1.0 - double(frontWeight)) * r / nr);
}

void fit_chassis(const Request& r, Plan& p) {
    const VehiclePreset& preset = *r.preset;
    double ground = 0, radius = 0, x = 0, width = 0;
    float left = 0, right = 0;
    for (std::size_t i = 0; i < p.wheels.size(); ++i) {
        const PlanWheel& w = p.wheels[i];
        ground += double(w.centre.y - w.radius);
        radius += w.radius;
        x += w.centre.x;
        width += w.width;
        left = i ? std::min(left, w.centre.x) : w.centre.x;
        right = i ? std::max(right, w.centre.x) : w.centre.x;
    }
    const double n = double(p.wheels.size());
    ground /= n, radius /= n, x /= n, width /= n;
    const float middle = float(x), g = float(ground), wheel = float(radius);
    const float track = right - left;

    Box body = p.body;
    if (body.empty) {  // only wheels: the preset says how big the car is
        const float z = (p.whole.lo.z + p.whole.hi.z) * 0.5f;
        body.add({middle - preset.size.x * 0.5f, g + preset.clearance, z - preset.size.z * 0.5f});
        body.add({middle + preset.size.x * 0.5f, g + preset.size.y, z + preset.size.z * 0.5f});
        p.warnings.push_back("the model is only wheels: the body collider is sized from the preset");
    }
    const float height = std::max(p.whole.size().y, 0.05f);
    const float between = track > 1e-3f ? track + float(width) : std::max(2.5f * float(width), 0.2f);
    const float w = std::max(0.05f, std::min(body.size().x, between));
    float bottom = g + std::max(wheel, body.lo.y - g);
    bottom = std::min(bottom, g + 0.6f * height);
    float top = body.hi.y;
    if (top - bottom < 0.05f) top = bottom + std::max(wheel, 0.1f);
    p.chassis = Box{};
    p.chassis.add({middle - w * 0.5f, bottom, body.lo.z});
    p.chassis.add({middle + w * 0.5f, top, body.hi.z});

    // The simple shapes are the preset's size times `scale`; a model is as big as it measures.
    const bool shapes = p.source.mode == Mode::Shapes;
    const float tall = shapes ? float(r.scale) : p.whole.size().y / std::max(preset.size.y, 0.05f);
    p.com = {middle, std::max(g + preset.comHeight * tall, bottom + 0.05f), com_along(p.wheels, preset.frontWeight)};

    double mass = r.mass;
    if (!(mass > 0.0)) {
        const Vec3 d = p.whole.size(), s = preset.size;
        const double volume =
            shapes ? r.scale * r.scale * r.scale
                   : double(d.x) * double(d.y) * double(d.z) / std::max(1e-6, double(s.x) * double(s.y) * double(s.z));
        const double ratio = std::clamp(volume, 0.1, 10.0);
        mass = std::clamp(double(preset.mass) * ratio, 1e-4, 1e6);
    }
    p.mass = float(tidy(mass));
    p.massRatio = p.mass / preset.mass;
    p.radiusRatio = wheel / preset.wheelRadius;
}

// The box is the whole fitted one; the centre of mass is an offset from its centre.
void place_centre_of_mass(Json& collider, Json& body, const Box& box, Vec3 com, float unit) {
    const float k = 1.0f / unit;
    collider["offset"] = numbers(box.centre() * k);
    collider["size"] = numbers(box.size() * k);
    body["centerOfMass"] = numbers((com - box.centre()) * k);
}

Plan make_plan(Engine::Impl& I, const Request& r, const View& v) {
    Plan p;
    p.source = find_source(I, r, v);
    Source& s = p.source;
    const VehiclePreset& preset = *r.preset;
    p.warnings = s.warnings;
    const float entity = v.isNew ? 1.0f : v.scale;
    const bool wasGrounded = v.setup.value("grounded", false);
    p.grounded = v.isNew || (wasGrounded && s.mode == Mode::Split);
    Vec3 fallback{0, 0, s.mode == Mode::Split ? 1.0f : -1.0f};
    if (s.mode == Mode::Shapes) {
        if (!r.forward.empty())
            p.warnings.push_back("`forward` has no effect on the simple shapes, which face -z as the engine does");
        p.S = entity * float(r.scale);
        p.localUnit = entity;
        shape_wheels(preset, p);
        if (r.scale != 1.0) {
            const float k = float(r.scale);
            for (PlanWheel& w : p.wheels) w.centre = w.centre * k, w.source = w.centre, w.radius *= k, w.width *= k;
            p.body.lo = p.body.lo * k, p.body.hi = p.body.hi * k;
            p.whole.lo = p.whole.lo * k, p.whole.hi = p.whole.hi * k;
        }
        p.guessed.push_back("no model: simple shapes of the preset's size (pass `model`, or `entity` with a model)");
    } else {
        if (s.found.wheels.size() > kMaxVehicleWheels)
            refuse(std::to_string(s.found.wheels.size()) + " wheels were found, over the " +
                       std::to_string(kMaxVehicleWheels) + " a vehicle holds",
                   "Name the road wheels in `wheels`.");
        vehicle_fit::Facing f = vehicle_fit::facing(s.parts, s.found, fallback);
        const bool alongX = s.found.axleAxis == 0;  // the axles: the front is at right angles to them
        auto across = [&](const std::string& side) { return side.size() == 2 && (side[1] == 'z') == alongX; };
        if (!r.forward.empty() && !across(r.forward))
            refuse("/forward: the wheels' axles run along " + std::string(alongX ? "x" : "z") +
                       ", so the front cannot be " + r.forward,
                   alongX ? "Pass \"+z\" or \"-z\", or leave it out." : "Pass \"+x\" or \"-x\", or leave it out.");
        const std::string& given = !r.forward.empty() ? r.forward : across(r.keptForward) ? r.keptForward : r.forward;
        if (!given.empty()) {
            f.forward = given == "+x"   ? Vec3{1, 0, 0}
                        : given == "-x" ? Vec3{-1, 0, 0}
                        : given == "+z" ? Vec3{0, 0, 1}
                                        : Vec3{0, 0, -1};
        } else {
            p.guessed.push_back(std::string("front: ") + forward_name(f.forward) + " of the model, " +
                                (f.guessed ? std::string("assumed (") + f.reason + ")" : "from " + f.reason) +
                                ": pass `forward` if it drives backwards");
        }
        p.yaw = yaw_of(f.forward);
        p.forward = forward_name(f.forward);
        p.S = entity * float(r.scale);
        p.localUnit = s.mode == Mode::Split ? entity : entity * float(r.scale);
        // The entity turns with the art it already shows, so that it looks as it did. A `model` it did not show (on a
        // vehicle of the simple shapes, or an empty entity) is turned to the entity's own front instead.
        // (With fromModel, v.renderer is what the earlier run made up for the wheel search: the entity had none.)
        const bool shown = s.mode != Mode::Split || (!setup_flag(v.setup, "fromModel") && v.renderer.is_object() &&
                                                     v.renderer.contains("mesh") && v.renderer["mesh"] == s.path);
        p.entityTurn = p.grounded || !shown ? 0 : p.yaw;
        for (const vehicle_fit::Wheel& found : s.found.wheels) {
            PlanWheel w;
            w.centre = p.metres(found.centre);
            w.source = found.centre;
            w.radius = found.radius * p.S;
            w.width = found.width * p.S;
            w.parts = found.parts;
            w.tops = found.tops;
            p.wheels.push_back(std::move(w));
        }
        std::vector<char> wheel(s.parts.size(), 0);
        for (const PlanWheel& w : p.wheels)
            for (int i : w.parts) wheel[std::size_t(i)] = 1;
        Box body, whole;
        for (std::size_t i = 0; i < s.parts.size(); ++i)
            for (const Vec3& q : s.parts[i].points) {
                whole.add(q);
                if (!wheel[i]) body.add(q);
            }
        p.body = turned_box(p, body);
        p.whole = turned_box(p, whole);
        double radius = 0;
        for (const PlanWheel& w : p.wheels) radius += w.radius;
        radius /= double(p.wheels.size());
        if (!(radius >= kSmallestWheel && radius <= kLargestWheel)) {
            const double suggest = tidy(r.scale * double(preset.wheelRadius) / std::max(radius, 1e-9));
            refuse("the wheels measure " + std::to_string(tidy(radius)) +
                       " m in radius, which is no vehicle's (0.05 to "
                       "2.5 m): the model is in other units",
                   "Pass \"scale\": " + Json(suggest).dump() + " to have them " +
                       Json(tidy(preset.wheelRadius)).dump() + " m, as the preset's.");
        }
        p.guessed.push_back(std::to_string(p.wheels.size()) + " wheels " +
                            (r.wheels.empty()
                                 ? std::string("found by ") + (s.found.wheels.front().byName ? "name" : "shape")
                                 : std::string("as named")) +
                            " (pass `wheels` to choose them)");
        p.guessed.push_back("sizes in metres from the model as it is (pass `scale` if it is not)");
    }

    if (p.grounded) {
        double x = 0, y = 0, z0 = 0, z1 = 0;
        for (std::size_t i = 0; i < p.wheels.size(); ++i) {
            const PlanWheel& w = p.wheels[i];
            x += w.centre.x;
            y += w.centre.y - w.radius;
            z0 = i ? std::min(z0, double(w.centre.z)) : w.centre.z;
            z1 = i ? std::max(z1, double(w.centre.z)) : w.centre.z;
        }
        const double n = double(p.wheels.size());
        p.shift = {float(-x / n), float(-y / n), float(-(z0 + z1) * 0.5)};
        for (PlanWheel& w : p.wheels) w.centre = w.centre + p.shift;
        for (Box* b : {&p.body, &p.whole})
            if (!b->empty) b->lo = b->lo + p.shift, b->hi = b->hi + p.shift;
    }

    layout(preset, p.wheels);
    mirror_pairs(p.wheels);
    name_wheels(p.wheels);
    fit_chassis(r, p);
    if (!(r.mass > 0.0))
        p.guessed.push_back("mass " + Json(tidy(p.mass)).dump() + " kg from the preset and the size (pass `mass`)");
    p.guessed.push_back(
        "which wheels steer, drive and take the handbrake follow from where they are (change Wheel.steered, driven, "
        "handbrake)");
    p.guessed.push_back("tuning of preset '" + preset.name + "', feel '" + r.feel->name +
                        "' (vehicle.apply_preset changes it)");
    return p;
}

// ---------------------------------------------------------------------------------------------------------- outputs

struct Outputs {
    std::string body;                 // the glb of the body, "" = none
    std::string dir;                  // where they go, when the folder is this vehicle's to write again
    std::vector<std::string> wheels;  // per plan wheel
    std::vector<NewFile> files;
    Json effects;                 // the VehicleEffects to add, null = none
    std::vector<NewFile> sounds;  // those of its files that are not there yet
};

void bake(MeshData& d, const Plan& p, Vec3 origin) {
    // vertex (source) -> the entity's units, relative to `origin` (metres)
    for (std::size_t i = 0; i + 2 < d.positions.size(); i += 3) {
        const Vec3 at = p.local(p.metres({d.positions[i], d.positions[i + 1], d.positions[i + 2]}) - origin);
        d.positions[i] = at.x, d.positions[i + 1] = at.y, d.positions[i + 2] = at.z;
        if (i == 0) d.bmin = d.bmax = at;
        d.bmin = min(d.bmin, at);
        d.bmax = max(d.bmax, at);
    }
    auto turn = [&](std::vector<float>& v, std::size_t stride) {
        for (std::size_t i = 0; i + 2 < v.size(); i += stride) {
            const Vec3 t = turn_yaw({v[i], v[i + 1], v[i + 2]}, -p.yaw);
            v[i] = t.x, v[i + 1] = t.y, v[i + 2] = t.z;
        }
    };
    turn(d.normals, 3);
    turn(d.tangents, 4);
}

std::string safe_name(const std::string& name) {
    std::string out;
    for (char c : name) {
        const auto u = static_cast<unsigned char>(c);
        const bool bad = u < 0x20 || std::string_view("<>:\"/\\|?* ").find(c) != std::string_view::npos;
        out += bad ? '_' : c;
    }
    while (!out.empty() && (out.front() == '.' || out.back() == '.')) {
        if (out.front() == '.') out.erase(out.begin());
        if (!out.empty() && out.back() == '.') out.pop_back();
    }
    if (out.size() > 64) {
        std::size_t cut = 64;  // not inside a UTF-8 character
        while (cut > 0 && (static_cast<unsigned char>(out[cut]) & 0xC0) == 0x80) --cut;
        out.resize(cut);
    }
    const std::string low = to_lower(out);
    const bool device =
        low == "con" || low == "prn" || low == "aux" || low == "nul" ||
        (low.size() == 4 && (starts_with(low, "com") || starts_with(low, "lpt")) && low[3] >= '0' && low[3] <= '9');
    return out.empty() || device ? "vehicle" + (out.empty() ? std::string() : "_" + out) : out;
}

void add_once(std::vector<std::string>& list, const std::string& text) {
    if (std::find(list.begin(), list.end(), text) == list.end()) list.push_back(text);
}

Outputs split_model(Engine::Impl& I, const std::string& into, Plan& p) {
    Outputs out;
    const Source& s = p.source;
    const std::string dir = project_path(into, "/dir", fs::ManagedFolders::Refuse);
    const std::string folder = dir.empty() ? std::string() : dir + "/";
    std::vector<std::pair<std::vector<std::uint8_t>, std::string>> textures;  // bytes -> path, each picture once

    auto part = [&](const std::vector<std::uint8_t>& keep, Vec3 origin, const std::string& name) {
        auto gm = read_gltf_mesh(s.path, I.world.import_limits(), &keep);
        if (!gm) refuse(gm.error().message, gm.error().hint);
        for (const std::string& warning : gm->warnings) add_once(p.warnings, warning);
        for (const GltfEmbeddedImage& image : gm->embedded) {
            std::string path;
            for (const auto& [bytes, at] : textures)
                if (bytes == image.bytes) path = at;
            if (path.empty()) {
                path = project_path(folder + "tex" + std::to_string(textures.size() + 1) + "." + image.extension,
                                    "/dir", fs::ManagedFolders::Refuse);
                textures.emplace_back(image.bytes, path);
                out.files.push_back({path, image.bytes});
            }
            set_gltf_image_path(gm.value(), image, path);
        }
        bake(gm->data, p, origin);
        const std::string path = project_path(folder + name + ".glb", "/dir", fs::ManagedFolders::Refuse);
        auto glb = mesh_to_glb(gm->data, path);
        if (!glb) refuse(glb.error().message, glb.error().hint);
        out.files.push_back({path, std::move(glb.value())});
        return path;
    };

    std::vector<char> wheel(s.parts.size(), 0);
    for (const PlanWheel& w : p.wheels) {
        std::vector<std::uint8_t> keep(s.parts.size(), 0);
        for (int i : w.parts) keep[std::size_t(i)] = 1, wheel[std::size_t(i)] = 1;
        out.wheels.push_back(part(keep, w.centre, w.name));
    }
    std::vector<std::uint8_t> keep(s.parts.size(), 0);
    bool any = false;
    for (std::size_t i = 0; i < s.parts.size(); ++i) {
        keep[i] = wheel[i] ? 0 : 1;
        any = any || (!wheel[i] && !s.parts[i].points.empty());
    }
    if (any) out.body = part(keep, {0, 0, 0}, "body");
    return out;
}

// ---------------------------------------------------------------------------------------------------------- apply

Json transform(Vec3 position, Vec3 rotation = {0, 0, 0}, Vec3 scale = {1, 1, 1}) {
    return {{"position", numbers(position)}, {"rotation", numbers(rotation)}, {"scale", numbers(scale)}};
}

// The Tracks a tracked preset sets, its links as big as the wheels are; null for a wheeled preset.
Json preset_tracks(const VehiclePreset& preset, float radiusRatio) {
    Json tracks = preset.tracks;
    if (tracks.is_null()) return tracks;
    for (const char* key : {"linkLength", "thickness"})
        tracks[key] = tidy(tracks.value(key, 0.1) * double(radiusRatio));
    return tracks;
}

// Puts the preset's Tracks on; a wheeled preset takes them off.
void set_tracks(const World& world, Journal& j, const std::string& id, const VehiclePreset& preset, float radiusRatio) {
    if (preset.tracks.is_null()) {
        if (world.get<Tracks>(j.entity(id))) j.remove(id, "Tracks");
        return;
    }
    j.set(id, "Tracks", preset_tracks(preset, radiusRatio));
}

// Takes back what an earlier vehicle.create made, so the plan's view of the entity is the real one.
void revert(Engine::Impl& I, Journal& j, const Request& r, const View& v) {
    if (r.entity.is_null()) return;
    World& w = I.world;
    const std::string mode = setup_text(v.setup, "mode");
    std::vector<std::string> made;
    std::vector<std::string> art;  // what was moved under a made part
    bool body = false;
    for (Entity c : v.tagged) {
        made.push_back(w.id_of(c));
        body = body || w.has_tag(c, kBodyTag);
        for (Entity a : below(w, c).all)
            if (!is_tagged(w, a) && is_tagged(w, w.parent(a))) art.push_back(w.id_of(a));
    }
    for (const std::string& id : art) j.reparent(id, r.id);
    // Back into the groups they came from (a wheel under 'FrontAxle', a caliper under its wheel).
    const Entity root = j.entity(r.id);
    auto inside = [&](Entity e, Entity of) {
        for (; !e.is_null(); e = w.parent(e))
            if (e == of) return true;
        return false;
    };
    for (const auto& [pieceId, parentId] : v.parents) {
        const Entity piece = w.find_by_id(pieceId), parent = w.find_by_id(parentId);
        if (piece.is_null() || parent.is_null() || w.parent(piece) != root || is_tagged(w, piece)) continue;
        bool inMade = false;
        for (Entity e = parent; !e.is_null() && e != root; e = w.parent(e)) inMade = inMade || is_tagged(w, e);
        if (!inMade && inside(parent, root) && !inside(parent, piece)) j.reparent(pieceId, parentId);
    }
    if (body) {
        if (setup_flag(v.setup, "fromModel")) {
            if (w.get<MeshRenderer>(j.entity(r.id))) j.remove(r.id, "MeshRenderer");
        } else if (v.renderer.is_object()) {
            j.set(r.id, "MeshRenderer", v.renderer);
        }
    }
    j.destroy(made);
    if (mode.empty()) return;
    const Entity e = j.entity(r.id);
    if (v.turned != 0) {
        const Vec3 rotation = turned_rotation(std::as_const(w).get<Transform>(e)->rotation, -v.turned, false);
        j.set(r.id, "Transform", {{"rotation", numbers(rotation)}});
        std::vector<std::string> children;
        for (Entity c : w.children(e)) children.push_back(w.id_of(c));
        for (const std::string& id : children) {
            const Transform t = *std::as_const(w).get<Transform>(j.entity(id));
            j.set(id, "Transform",
                  {{"position", numbers(turn_yaw(t.position, v.turned))},
                   {"rotation", numbers(turned_rotation(t.rotation, v.turned, true))}});
        }
    }
    if (v.entityScale != 1.0f) {
        const Vec3 scale = std::as_const(w).get<Transform>(j.entity(r.id))->scale;
        j.set(r.id, "Transform", {{"scale", numbers(scale * (1.0f / v.entityScale))}});
    }
}

// Turns the entity about its own Y and its children back, so that they look as they did.
void turn_entity(World& w, Journal& j, const std::string& id, int degrees) {
    const Entity e = j.entity(id);
    const Vec3 rotation = turned_rotation(std::as_const(w).get<Transform>(e)->rotation, degrees, false);
    std::vector<std::string> children;
    for (Entity c : w.children(e)) children.push_back(w.id_of(c));
    j.set(id, "Transform", {{"rotation", numbers(rotation)}});
    for (const std::string& child : children) {
        const Transform t = *std::as_const(w).get<Transform>(j.entity(child));
        j.set(child, "Transform",
              {{"position", numbers(turn_yaw(t.position, -degrees))},
               {"rotation", numbers(turned_rotation(t.rotation, -degrees, true))}});
    }
}

struct Built {
    std::string id;
    std::vector<std::string> wheels;
};

Built build(Engine::Impl& I, Journal& j, const Request& r, const View& v, const Plan& p, const Outputs& out) {
    Built built;
    World& w = I.world;
    const Source& s = p.source;
    if (r.entity.is_null()) {
        built.id = j.spawn({{"name", r.name}, {"components", {{"Transform", {{"position", numbers(r.position)}}}}}});
    } else {
        built.id = r.id;
        revert(I, j, r, v);
    }
    const std::string& id = built.id;
    const std::vector<Entity> artParts = s.entity;

    // The entity faces -z from now on, and looks as it did.
    if (p.entityTurn != 0) turn_entity(w, j, id, p.entityTurn);
    float factor = 1.0f;
    if (s.mode == Mode::Children && r.scale != 1.0) {
        factor = float(r.scale);
        const Vec3 scale = std::as_const(w).get<Transform>(j.entity(id))->scale;
        j.set(id, "Transform", {{"scale", numbers(scale * factor)}});
    }

    // The model of the root moves to a child that can be turned or replaced on its own.
    Json renderer;
    if (w.get<MeshRenderer>(j.entity(id))) renderer = writable(w, j.entity(id), "MeshRenderer");
    const bool moveRoot =
        s.mode == Mode::Split || (s.mode == Mode::Children && p.entityTurn != 0 && !renderer.is_null());
    bool fromModel = false;
    if (moveRoot) {
        fromModel = renderer.is_null();
        Json mr = fromModel ? Json::object() : renderer;
        std::string mesh = s.mode == Mode::Split ? out.body : mr.value("mesh", std::string());
        if (!mesh.empty()) {
            mr["mesh"] = mesh;
            if (s.mode == Mode::Split) mr["lods"] = Json::array();
            const Vec3 turn = s.mode == Mode::Split ? Vec3{0, 0, 0} : turned_rotation({0, 0, 0}, -p.entityTurn, true);
            j.spawn({{"name", "body"},
                     {"parent", id},
                     {"tags", Json::array({kBodyTag})},
                     {"components", {{"Transform", transform({0, 0, 0}, turn)}, {"MeshRenderer", mr}}}});
        }
        if (!fromModel) j.remove(id, "MeshRenderer");
    }

    const VehicleTuning tuning = vehicle_tuning(*r.preset, *r.feel, p.massRatio, p.radiusRatio);
    Json body = {{"type", "dynamic"}, {"mass", tidy(p.mass)}};
    Json collider = {{"shape", "box"}, {"isTrigger", false}, {"enabled", true}};
    place_centre_of_mass(collider, body, p.chassis, p.com, p.localUnit);
    j.set(id, "RigidBody3D", body);
    j.set(id, "Collider3D", collider);
    Json setup = {{"preset", r.preset->name}, {"feel", r.feel->name}};
    setup["mode"] = s.mode == Mode::Split ? "split" : s.mode == Mode::Children ? "children" : "shapes";
    if (p.entityTurn != 0) setup["turned"] = p.entityTurn;
    if (factor != 1.0f) setup["entityScale"] = tidy(factor);
    if (p.grounded && s.mode == Mode::Split) setup["grounded"] = true;
    if (moveRoot && fromModel) setup["fromModel"] = true;
    if (s.mode == Mode::Split) setup["source"] = s.path;
    if (!out.dir.empty()) setup["dir"] = out.dir;
    if (!p.forward.empty()) setup["forward"] = p.forward;
    if (r.scale != 1.0) setup["scale"] = r.scale;
    // What the preset was applied with, for vehicle.apply_preset to tell your edits from its own values.
    setup["mass"] = tidy(p.mass);
    setup["radius"] = tidy(double(p.radiusRatio) * double(r.preset->wheelRadius));
    if (s.mode == Mode::Children) {
        Json parents = Json::object();
        auto note = [&](Entity piece) {
            const Entity up = w.parent(piece);
            if (up != j.entity(id)) parents[w.id_of(piece)] = w.id_of(up);
        };
        for (const PlanWheel& pw : p.wheels)
            for (int top : pw.tops) {
                const Entity art = artParts[std::size_t(top)];
                if (art == r.entity) continue;
                note(art);
                for (Entity c : below(w, art).all)
                    if (vehicle_fit::says_caliper(w.info(c).name)) note(c);
            }
        if (!parents.empty()) setup["parents"] = std::move(parents);
    }
    Json vehicle = tuning.vehicle;
    vehicle["setup"] = setup;
    j.set(id, "Vehicle", vehicle);
    if (!out.effects.is_null()) j.set(id, "VehicleEffects", out.effects);
    set_tracks(I.world, j, id, *r.preset, p.radiusRatio);

    int front = 1 << 30;
    for (const PlanWheel& pw : p.wheels) front = std::min(front, pw.slot.axle);
    for (std::size_t i = 0; i < p.wheels.size(); ++i) {
        const PlanWheel& pw = p.wheels[i];
        const Vec3 at = p.local(pw.centre);
        std::string visual;
        Json pivot = {{"name", pw.name + "_visual"},
                      {"parent", id},
                      {"tags", Json::array({kPivotTag})},
                      {"components", {{"Transform", transform(at)}}}};
        if (s.mode == Mode::Split) {
            Json mr = renderer.is_null() ? Json::object() : renderer;
            mr["mesh"] = out.wheels[i];
            mr["lods"] = Json::array();
            pivot["components"]["MeshRenderer"] = mr;
            visual = j.spawn(pivot);
        } else {
            visual = j.spawn(pivot);
            if (s.mode == Mode::Shapes) {
                const float k = 1.0f / p.localUnit;
                j.spawn({{"name", "tyre"},
                         {"parent", visual},
                         {"tags", Json::array({kPartTag})},
                         {"components",
                          {{"Transform",
                            transform({0, 0, 0}, {0, 0, 90}, Vec3{2 * pw.radius, pw.width, 2 * pw.radius} * k)},
                           {"MeshRenderer", {{"mesh", "cylinder"}, {"color", {0.06, 0.06, 0.07, 1.0}}}}}}});
                // A bar across the hub, so that the wheel is seen to turn.
                j.spawn({{"name", "hub"},
                         {"parent", visual},
                         {"tags", Json::array({kPartTag})},
                         {"components",
                          {{"Transform", transform({0, 0, 0}, {0, 0, 0},
                                                   Vec3{pw.width * 1.04f, pw.radius * 1.2f, pw.radius * 0.24f} * k)},
                           {"MeshRenderer", {{"mesh", "cube"}, {"color", {0.7, 0.72, 0.75, 1.0}}}}}}});
            } else {
                for (int top : pw.tops) {
                    const Entity art = artParts[std::size_t(top)];
                    if (art == r.entity) {  // the root's own mesh is this wheel
                        j.spawn({{"name", "tyre"}, {"parent", visual}, {"components", {{"MeshRenderer", renderer}}}});
                        if (w.get<MeshRenderer>(j.entity(id))) j.remove(id, "MeshRenderer");
                        continue;
                    }
                    const std::string artId = w.id_of(art);
                    // Calipers below it stay on the body.
                    std::vector<std::string> fixed;
                    for (Entity c : below(w, art).all)
                        if (vehicle_fit::says_caliper(w.info(c).name)) fixed.push_back(w.id_of(c));
                    for (const std::string& c : fixed) j.reparent(c, id);
                    j.reparent(artId, visual);
                }
            }
        }
        const bool isFront = pw.slot.axle == front;
        Json wheel = isFront ? tuning.front : tuning.rear;
        wheel["radius"] = tidy(pw.radius);
        wheel["width"] = tidy(pw.width);
        wheel["visual"] = visual;
        built.wheels.push_back(j.spawn({{"name", pw.name},
                                        {"parent", id},
                                        {"tags", Json::array({kWheelTag})},
                                        {"components", {{"Transform", transform(at)}, {"Wheel", wheel}}}}));
    }

    if (s.mode == Mode::Shapes) {
        const float k = float(r.scale) / p.localUnit;
        for (const VehicleBox& b : r.preset->boxes)
            j.spawn({{"name", b.name},
                     {"parent", id},
                     {"tags", Json::array({kPartTag})},
                     {"components",
                      {{"Transform", transform(b.centre * k, {0, 0, 0}, b.size * k)},
                       {"MeshRenderer", {{"mesh", "cube"}, {"color", {0.72, 0.16, 0.12, 1.0}}}}}}});
    }
    if (r.preset->hitchHeight > 0.0f) {
        const float low = p.wheels.front().centre.y - p.wheels.front().radius;
        const Vec3 at{p.chassis.centre().x, low + r.preset->hitchHeight * p.radiusRatio, p.chassis.hi.z};
        j.spawn({{"name", "hitch"},
                 {"parent", id},
                 {"tags", Json::array({kHitchTag})},
                 {"components", {{"Transform", transform(p.local(at))}}}});
    }
    return built;
}

void check_art(const World& w, const Plan& p, std::vector<std::string>& warnings, Entity root) {
    if (root.is_null()) return;
    if (w.get<Animator>(root) && p.source.mode == Mode::Split)
        warnings.push_back("its Animator plays nothing on the split model: remove it");
    for (Entity c : below(w, root).all) {
        if (is_tagged(w, c)) continue;
        if (w.get<RigidBody3D>(c))
            warnings.push_back(called(w, c) + " below it has a RigidBody3D, which falls off on its own: remove it");
        else if (w.get<Collider3D>(c))
            warnings.push_back(called(w, c) +
                               " below it has a Collider3D of its own, which the car bumps into: remove it");
        if (warnings.size() > 40) break;
    }
}

std::vector<std::string> scene_warnings(Engine::Impl& I, const std::string& id,
                                        const std::vector<std::string>& wheels) {
    std::vector<std::string> out;
    const double hz = I.project.fixedHz > 0 ? I.project.fixedHz : 60.0;
    for (const VehicleSceneProblem& problem :
         vehicle_scene_problems(I.world, surface_table(I.project.surfaces), float(1.0 / hz)))
        if (problem.entity == id || std::find(wheels.begin(), wheels.end(), problem.entity) != wheels.end())
            out.push_back(problem.message + " " + problem.hint);
    return out;
}

// The car presets and the boat ones, for a "did you mean".
std::vector<std::string> every_preset_name() {
    std::vector<std::string> out = vehicle_preset_names();
    for (std::string& name : boat_preset_names()) out.push_back(std::move(name));
    for (std::string& name : vehicle_aircraft::names()) out.push_back(std::move(name));
    return out;
}

Request read_request(Engine::Impl& I, const Json& a) {
    Request r;
    auto text = [&](const char* key) { return a.contains(key) && a[key].is_string() ? a[key].get<std::string>() : ""; };
    const std::string preset = a.contains("preset") ? text("preset") : "cityCar";
    const std::string feel = a.contains("feel") ? text("feel") : "balanced";
    r.preset = find_vehicle_preset(preset);
    if (!r.preset)
        refuse("/preset: there is no preset '" + preset + "'",
               did_you_mean(preset, every_preset_name()) + " The presets: " + join(vehicle_preset_names(), ", ") +
                   "; boats: " + join(boat_preset_names(), ", ") +
                   "; aircraft: " + join(vehicle_aircraft::names(), ", ") + ".");
    r.feel = find_vehicle_feel(feel);
    if (!r.feel)
        refuse("/feel: there is no feel '" + feel + "'",
               did_you_mean(feel, vehicle_feel_names()) + " The feels: " + join(vehicle_feel_names(), ", ") + ".");
    if (a.contains("entity") && !a["entity"].is_null()) {
        r.entity = need_entity(I.world, a, "entity");
        r.id = I.world.id_of(r.entity);
    }
    r.replace = a.value("replace", false);
    r.dryRun = a.value("dryRun", false);
    if (!r.entity.is_null() && (a.contains("position") || a.contains("name")))
        refuse(std::string(a.contains("position") ? "/position" : "/name") + " is for a new entity, not with `entity`",
               "Leave it out: the entity keeps its own.");
    if (a.contains("position")) {
        const Json& at = a["position"];
        double v[3] = {0, 0, 0};
        bool ok = at.is_array() && at.size() == 3;
        for (std::size_t i = 0; ok && i < 3; ++i) {
            ok = at[i].is_number();
            if (ok) v[i] = at[i].get<double>();
            ok = ok && std::fabs(v[i]) <= 1e7;
        }
        if (!ok) refuse("/position: expected [x, y, z] in metres", "Example: \"position\": [0, 0, 10].");
        r.position = {float(v[0]), float(v[1]), float(v[2])};
    }
    if (a.contains("scale") && !a["scale"].is_null()) {
        r.scale = a["scale"].is_number() ? a["scale"].get<double>() : 0.0;
        if (!(r.scale >= 1e-4 && r.scale <= 1e4))
            refuse("/scale: expected a factor from 0.0001 to 10000", "0.01 turns a model in centimetres into metres.");
    }
    if (a.contains("mass") && !a["mass"].is_null()) {
        r.mass = a["mass"].is_number() ? a["mass"].get<double>() : 0.0;
        if (!(r.mass >= 1.0 && r.mass <= 1e6))
            refuse("/mass: expected a mass in kilograms from 1 to 1000000", "Leave it out to have it from the size.");
    }
    r.forward = to_lower(text("forward"));
    if (a.contains("forward") && r.forward != "+x" && r.forward != "-x" && r.forward != "+z" && r.forward != "-z")
        refuse("/forward: expected \"+x\", \"-x\", \"+z\" or \"-z\"", "The side of the model its front looks to.");
    if (a.contains("wheels") && !a["wheels"].is_null()) {
        const Json& list = a["wheels"];
        if (!list.is_array() || list.size() < 2 || list.size() > kMaxVehicleWheels * 4)
            refuse("/wheels: expected the names of 2 or more parts", "Example: [\"wheel_FL\", \"wheel_FR\"].");
        for (std::size_t i = 0; i < list.size(); ++i) {
            if (!list[i].is_string()) refuse("/wheels/" + std::to_string(i) + ": expected a name", "A string.");
            r.wheels.push_back(list[i].get<std::string>());
        }
    }
    const std::string model = text("model");
    if (!model.empty()) {
        if (!is_gltf(model))
            refuse("/model: expected a .glb or .gltf file", "Export the car as glTF and put it in the project.");
        r.model = project_path(model, "/model", fs::ManagedFolders::Allow);
        if (!fs::exists(r.model))
            refuse("/model: there is no file '" + r.model + "'", "Copy it into the project and pass its path there.");
        r.fromModel = true;
    }
    r.name = text("name");
    if (r.name.empty()) {
        if (!r.entity.is_null()) {
            const std::string& name = I.world.info(r.entity).name;
            r.name = name.empty() ? r.id : name;
        } else if (!r.model.empty()) {
            const std::size_t slash = r.model.find_last_of('/');
            const std::string file = slash == std::string::npos ? r.model : r.model.substr(slash + 1);
            r.name = file.substr(0, file.find_last_of('.'));
        } else {
            r.name = r.preset->name;
        }
    }
    r.dir = text("dir");
    while (!r.dir.empty() && r.dir.back() == '/') r.dir.pop_back();
    r.ownDir = !r.dir.empty();
    if (r.dir.empty()) r.dir = "assets/vehicles/" + safe_name(r.name);
    return r;
}

// The split files and the folder they go to. A folder that holds another vehicle's files is left alone: the default
// one gives way to <name>_2, _3..., and a `dir` that was given is refused.
Outputs write_plan(Engine::Impl& I, const Request& r, const View& v, Plan& p) {
    std::set<std::string> mine;
    if (!r.entity.is_null()) {
        mine.insert(r.id);
        for (Entity c : below(I.world, r.entity).all) mine.insert(I.world.id_of(c));
    }
    Users users(I, std::move(mine));
    const std::string own = setup_text(v.setup, "dir");
    std::vector<std::string> folders;
    if (r.ownDir) {
        folders.push_back(r.dir);
    } else {
        if (!own.empty()) folders.push_back(own);
        if (own != r.dir) folders.push_back(r.dir);
        for (int i = 2; i <= kMaxFolders; ++i) folders.push_back(r.dir + "_" + std::to_string(i));
    }
    std::string taken;
    for (const std::string& folder : folders) {
        Outputs out = split_model(I, folder, p);
        const std::string at = project_path(folder, "/dir", fs::ManagedFolders::Refuse);
        const bool isOwn = !own.empty() && to_lower(at) == to_lower(own);
        const Claim claim = claim_files(out.files, at, p.source.path, isOwn, users);
        // Somebody's own file is never written over; in a numbered folder, look further.
        if (!claim.foreign.empty() && (r.ownDir || folder == r.dir))
            refuse("'" + claim.foreign + "' already exists and is different",
                   "vehicle.create only writes over files it made itself: give another `dir`.");
        if (!claim.other.empty() && r.ownDir)
            refuse("'" + claim.other + "' belongs to another vehicle",
                   "Give another `dir`, or leave it out to have a free folder.");
        if (!claim.foreign.empty() || !claim.other.empty()) {
            if (folder == r.dir || isOwn) taken = at;
            continue;
        }
        if (!claim.differs.empty() && !r.replace)
            refuse("'" + claim.differs + "' already exists and is different",
                   "Pass \"replace\": true to write it again, or give another `dir`.");
        if (!claim.borrowed) out.dir = at;
        if (!taken.empty() && at != own)
            p.warnings.push_back("'" + taken + "' holds another vehicle's files: these go to '" + at + "'");
        return out;
    }
    refuse("'" + r.dir + "' and " + std::to_string(kMaxFolders - 1) + " folders numbered after it are taken",
           "Give a `dir` of its own.");
}

// A vehicle without VehicleEffects gets one, with synthesized sounds. A file already there is the user's: never written.
void plan_sounds(Engine::Impl& I, const Request& r, const Plan& p, Outputs& out) {
    if (!r.entity.is_null() && std::as_const(I.world).get<VehicleEffects>(r.entity)) return;
    const VehicleTuning tuning = vehicle_tuning(*r.preset, *r.feel, p.massRatio, p.radiusRatio);
    Json effects = Json::object();
    for (const authoring::VehicleSound& sound :
         authoring::vehicle_sounds(r.preset->name, tuning.vehicle.value("maxRpm", 6500.0f))) {
        const std::string path = project_path(sound.path, "/sounds", fs::ManagedFolders::Refuse);
        if (std::string(sound.field) == "engineLoops")
            effects["engineLoops"].push_back({{"clip", path}, {"rpm", sound.rpm}});
        else
            effects[sound.field] = path;
        if (!r.dryRun && !fs::exists(path))
            out.sounds.push_back({path, authoring::render_vehicle_sound(sound), false, {}});
    }
    out.effects = std::move(effects);
}

// ---------------------------------------------------------------------------------------------------------- boats
// vehicle.create with a boat preset: a box hull that floats (RigidBody3D, Collider3D, Buoyancy), Vehicle kind boat, one child
// per Propeller and Sail, and a stand-in of boxes, or the model or parts it was given. Nothing is written to disk.

constexpr float kSmallestHull = 0.1f, kLargestHull = 1000.0f;  // metres, on every side
constexpr float kTallHull = 2.0f;  // over this many times the preset's height for its length, a mast is in the mesh

// Whether a part of this name stands over the hull or hangs under it: its box says nothing about the hull's.
bool outside_hull(const std::string& name) {
    std::vector<std::string> words(1);
    char before = 0;
    for (const char c : name) {
        const bool upper = c >= 'A' && c <= 'Z', small = c >= 'a' && c <= 'z';
        const bool wasSmall = before >= 'a' && before <= 'z';
        if ((!upper && !small) || (upper && wasSmall)) words.emplace_back();
        if (upper || small) words.back() += upper ? static_cast<char>(c - 'A' + 'a') : c;
        before = c;
    }
    bool out = false;
    for (std::string word : words) {
        if (word.size() > 3 && word.back() == 's') word.pop_back();
        for (const char* hull : {"hull", "boat", "yacht", "ship", "vessel", "deck", "cabin"})
            if (ends_with(word, hull)) return false;
        for (const char* tail : {"mast", "sail", "keel", "rudder"}) out = out || ends_with(word, tail);
        for (const char* part : {"boom", "rig", "rigging", "shroud", "jib", "spinnaker", "halyard", "spar", "flag",
                                 "antenna", "outboard", "propeller", "oar", "paddle"})
            out = out || word == part;
    }
    return out;
}

// The hull of a boat: the box of its parts but the mast, the sails, the keel and the like.
struct HullBox {
    Box hull, whole;
    std::vector<std::string> left;  // the parts that were left out

    void add(const std::string& name, bool out, const std::vector<Vec3>& points, const Mat4& m) {
        if (points.empty()) return;
        for (const Vec3& p : points) {
            const Vec3 at = m.transform_point(p);
            whole.add(at);
            if (!out) hull.add(at);
        }
        if (out)
            left.push_back(name);
        else
            any = true;
    }
    // A boat with nothing but such parts is measured whole.
    Box take() {
        if (any) return hull;
        left.clear();
        return whole;
    }

private:
    bool any = false;
};

template <class Nodes>
void add_nodes(HullBox& box, const Nodes& nodes, const Mat4& m) {
    std::vector<char> out(nodes.size(), 0);
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        int up = int(i);
        for (std::size_t steps = 0; up >= 0 && std::size_t(up) < nodes.size() && steps < nodes.size(); ++steps) {
            if (outside_hull(nodes[std::size_t(up)].name)) out[i] = 1;
            up = nodes[std::size_t(up)].parent;
        }
        box.add(nodes[i].name, out[i] != 0, nodes[i].points, m);
    }
}

// The meshes of the entity and everything below it, in the entity's local units; false when there are none.
bool measure_entity(Engine::Impl& I, const Request& r, HullBox& box, std::vector<std::string>& warnings) {
    const World& w = I.world;
    const Mat4 toRoot = w.world_matrix(r.entity).inverse();
    std::vector<Entity> all{r.entity};
    for (Entity c : below(w, r.entity).all) all.push_back(c);
    std::size_t points = 0;
    const auto count = [&](std::size_t more) {
        points += more;
        if (points > kMaxSourcePoints)
            refuse("the meshes of '" + r.id + "' have over " + std::to_string(kMaxSourcePoints) + " vertices together",
                   "Use lower-detail meshes for the hull.");
    };
    for (Entity e : all) {
        const MeshRenderer* mr = w.get<MeshRenderer>(e);
        if (!mr || mr->mesh.empty()) continue;
        if (starts_with(mr->mesh, "mesh:")) {
            warnings.push_back(called(w, e) + " shows a mesh made at run time, which is not measured");
            continue;
        }
        bool out = false;
        for (Entity up = e; !up.is_null() && up != r.entity; up = w.parent(up))
            out = out || outside_hull(w.info(up).name);
        const Mat4 m = toRoot * w.world_matrix(e);
        if (is_gltf(mr->mesh) && !out) {
            auto nodes = read_gltf_nodes(mr->mesh, w.import_limits());
            if (!nodes) {
                warnings.push_back(called(w, e) + ": " + nodes.error().message);
                continue;
            }
            for (const GltfNode& n : *nodes) count(n.points.size());
            add_nodes(box, *nodes, m);
            continue;
        }
        auto g = load_mesh_geometry(mr->mesh, w.import_limits());
        if (!g) {
            warnings.push_back(called(w, e) + ": " + g.error().message);
            continue;
        }
        count((*g)->positions.size());
        const std::string& name = w.info(e).name;
        box.add(name.empty() ? w.id_of(e) : name, out, (*g)->positions, m);
    }
    return points > 0;
}

Json boat_create(Engine::Impl& I, const Json& a, const BoatPreset& preset) {
    auto given = [&](const char* key) { return a.contains(key) && !a[key].is_null(); };
    const bool hover = !preset.cushion.is_null();
    const std::string kind = hover ? "hovercraft" : "boat";
    if (given("feel")) refuse("/feel: a feel tunes wheeled vehicles, not a " + kind, "Leave it out.");
    if (given("wheels")) refuse("/wheels: a " + kind + " has no wheels", "Leave it out.");
    if (given("dir")) refuse("/dir: a boat's model is used as it is, so no file is written", "Leave it out.");
    if (given("sounds") && a["sounds"] != false)
        refuse("/sounds: only wheeled vehicles get sounds made for them",
               "Leave it out, and add an AudioSource to the boat.");
    if (given("replace") && a["replace"] != false)
        refuse("/replace: a boat is not made again in place",
               "Take the first one back with the `undo` calls of its result, or change its components.");
    Json rest = a;
    rest.erase("preset");
    Request r = read_request(I, rest);
    const World& w = I.world;
    if (!r.entity.is_null()) {
        if (w.get<Vehicle>(r.entity))
            refuse("'" + r.id + "' is already a vehicle",
                   "Take back the vehicle.create that made it with its `undo` calls, or remove its Vehicle.");
        for (Entity c : below(w, r.entity).all)
            if (w.get<Propeller>(c) || w.get<Sail>(c))
                refuse("'" + r.id + "' already has a Propeller or Sail below it (" + called(w, c) + ")",
                       "Remove it, or keep it and add the Vehicle (kind \"boat\") and Buoyancy yourself.");
    }
    const View v = view_of(I, r);
    const float unit = v.isNew ? 1.0f : v.scale;

    std::vector<std::string> warnings;
    // The glTF the entity itself shows is its model: it moves to a child that can be turned, and looks as it did.
    const std::string rootMesh = v.renderer.is_object() ? v.renderer.value("mesh", std::string()) : std::string();
    if (!v.isNew && !r.model.empty() && !is_gltf(rootMesh)) refuse_child_model(I, r, r.model);
    const bool shown = is_gltf(rootMesh) && (r.model.empty() || fs::normalize(r.model) == fs::normalize(rootMesh));
    if (shown) r.model = rootMesh;
    const bool fromModel = !r.model.empty();
    const float scale = float(r.scale) * (shown ? unit : 1.0f);
    int yaw = 0;         // of the model's child, so that its front looks to -z
    int entityTurn = 0;  // of the entity that shows the model, so that the model stays as it is seen
    HullBox measured;
    Box box;  // the hull, in metres from the entity
    std::string mode = "shapes";
    if (fromModel) {
        mode = "model";
        const Vec3 front = r.forward == "+x"   ? Vec3{1, 0, 0}
                           : r.forward == "-x" ? Vec3{-1, 0, 0}
                           : r.forward == "-z" ? Vec3{0, 0, -1}
                                               : Vec3{0, 0, 1};
        if (r.forward.empty())
            warnings.push_back(
                "the front of the model is taken to be +z (as glTF has it): pass `forward` if it is not");
        yaw = -yaw_of(front);
        if (shown) entityTurn = -yaw;
        add_nodes(measured, gltf_parts(I, r.model), Mat4::trs({}, {0, float(yaw), 0}, Vec3{1, 1, 1} * scale));
        box = measured.take();
        if (!v.isNew && w.get<Animator>(r.entity))
            warnings.push_back(
                "its Animator stays on the entity while the model moves to the child 'body': move it there");
    } else {
        if (!r.forward.empty() && r.forward != "-z")
            refuse("/forward: an entity is pushed along its own -z, so only a `model` can be turned",
                   "Turn the parts so that the bow looks to -z, or pass `model`.");
        if (!r.entity.is_null() && measure_entity(I, r, measured, warnings)) {
            const Box own = measured.take();
            if (r.forward.empty())
                warnings.push_back("the bow is taken to be at the entity's own -z: turn the parts if it is not "
                                   "(\"forward\": \"-z\" says it is)");
            if (given("scale"))
                refuse("/scale: the entity's own meshes are measured as they are",
                       "Set Transform.scale of the entity, or leave `scale` out.");
            mode = "entity";
            box.add(own.lo * unit);
            box.add(own.hi * unit);
        } else {
            const Vec3 size = preset.size * scale;
            box.add({-0.5f * size.x, 0.0f, -0.5f * size.z});
            box.add({0.5f * size.x, size.y, 0.5f * size.z});
        }
    }
    // One mesh with its mast in it: the box would put the hull metres under the water.
    const float likely = preset.size.y / preset.size.z * box.size().z;
    if (mode != "shapes" && box.size().y > kTallHull * likely) {
        warnings.push_back(std::format(
            "it is {:.2f} m tall for {:.2f} m of length, more than a hull is, so the lowest {:.2f} m are taken "
            "for the hull. Name the parts that are not hull (mast, sail, keel...) as objects of their own to "
            "have the hull measured, or correct Collider3D and Buoyancy.points",
            box.size().y, box.size().z, likely));
        box.hi.y = box.lo.y + likely;
    }
    const Vec3 dims = box.size(), centre = box.centre();
    const float low = std::min({dims.x, dims.y, dims.z}), high = std::max({dims.x, dims.y, dims.z});
    if (!(low >= kSmallestHull && high <= kLargestHull))
        refuse("the hull would measure " + std::format("{:.2f} x {:.2f} x {:.2f} m", dims.x, dims.y, dims.z) +
                   ", out of 0.1 to 1000 m",
               fromModel ? "Pass `scale`: 0.01 for a model in centimetres."
                         : "Check the mesh and its Transform.scale, or pass `scale`.");

    const double volumeRatio =
        double(dims.x) * dims.y * dims.z / (double(preset.size.x) * preset.size.y * preset.size.z);
    const double mass = r.mass > 0.0 ? r.mass : std::clamp(tidy(preset.mass * volumeRatio), 1.0, 1e6);
    const double massRatio = mass / preset.mass;
    const float lengthRatio = dims.z / preset.size.z;

    // A place given as shares of the box, in the entity's local units.
    const auto at = [&](Vec3 share) {
        return Vec3{centre.x + share.x * dims.x, box.lo.y + share.y * dims.y, centre.z + share.z * dims.z} *
               (1.0f / unit);
    };
    const Vec3 com{centre.x, box.lo.y + preset.comHeight * dims.y, centre.z};
    Json points = Json::array();
    std::size_t wet = 0;  // the points on the bottom, which carry the hull at rest
    for (const Vec3& p : preset.points) {
        points.push_back(numbers(at(p)));
        if (p.y <= 0.0f) ++wet;
    }
    const double volume =
        tidy(mass / (1000.0 * preset.draft) * double(preset.points.size()) / double(std::max<std::size_t>(wet, 1)));
    Json buoyancy = preset.buoyancy;
    buoyancy["points"] = points;
    buoyancy["volume"] = volume;
    if (buoyancy.contains("planingLift"))
        buoyancy["planingLift"] = tidy(buoyancy["planingLift"].get<double>() * lengthRatio * lengthRatio);

    const auto scaled = [](Json& fields, const char* key, double factor, double low_, double high_) {
        if (fields.contains(key)) fields[key] = tidy(std::clamp(fields[key].get<double>() * factor, low_, high_));
    };
    struct Unit {
        std::string name, component;
        Vec3 position;
        Json fields;
    };
    std::vector<Unit> units;
    for (const BoatUnit& u : preset.propellers) {
        Json fields = u.fields;
        scaled(fields, "maxThrust", massRatio, 0.0, 1e8);
        scaled(fields, "radius", lengthRatio, 0.01, 20.0);
        scaled(fields, "rudderArea", double(lengthRatio) * lengthRatio, 0.0, 1000.0);
        units.push_back({u.name, "Propeller", at(u.at), std::move(fields)});
    }
    for (const BoatUnit& u : preset.sails) {
        Json fields = u.fields;
        scaled(fields, "area", double(lengthRatio) * lengthRatio, 0.0, 10000.0);
        units.push_back({u.name, "Sail", at(u.at), std::move(fields)});
    }
    if (!w.any<Water>())
        if (!hover)
            warnings.push_back("the scene has no Water, so the boat falls: add an entity with a Water component");

    Json rows = Json::array();
    for (const Unit& u : units)
        rows.push_back({{"name", u.name}, {"component", u.component}, {"position", numbers(u.position)}});
    Json result = {{"preset", preset.name},   {"mode", mode},
                   {"dryRun", r.dryRun},      {"mass", tidy(mass)},
                   {"size", numbers(dims)},   {"draught", tidy(double(preset.draft) * dims.y)},
                   {"volume", volume},        {"centerOfMass", numbers(com * (1.0f / unit))},
                   {"units", std::move(rows)}};
    if (!measured.left.empty()) {
        Json ignored = Json::array();
        for (const std::string& name : measured.left)
            ignored.push_back({{"name", name}, {"reason", "not part of the hull, by its name"}});
        result["ignored"] = std::move(ignored);
    }
    if (!r.id.empty()) result["entity"] = r.id;
    if (r.dryRun) {
        result["warnings"] = warnings;
        return result;
    }

    Journal j(I);
    std::string id = r.id;
    std::vector<std::string> made;
    try {
        if (r.entity.is_null()) {
            const std::string name = given("name") || fromModel ? r.name : preset.name;
            id = j.spawn({{"name", name}, {"components", {{"Transform", {{"position", numbers(r.position)}}}}}});
        }
        if (entityTurn != 0) turn_entity(I.world, j, id, entityTurn);
        j.set(id, "RigidBody3D",
              {{"type", "dynamic"},
               {"mass", tidy(mass)},
               {"linearDamping", 0},
               {"centerOfMass", numbers((com - centre) * (1.0f / unit))}});
        j.set(id, "Collider3D",
              {{"shape", "box"},
               {"isTrigger", false},
               {"enabled", true},
               {"offset", numbers(centre * (1.0f / unit))},
               {"size", numbers(dims * (1.0f / unit))}});
        j.set(id, "Buoyancy", buoyancy);
        j.set(id, "Vehicle",
              {{"kind", kind}, {"setup", {{"preset", preset.name}, {"mode", mode}, {"mass", tidy(mass)}}}});
        if (hover) {
            Json cushion = preset.cushion;  // the skirt is as tall as the craft is long, the rest does not scale
            cushion["height"] = tidy(std::clamp(cushion.value("height", 0.4) * double(lengthRatio), 0.02, 20.0));
            j.set(id, "HoverCushion", cushion);
        }
        for (std::size_t i = 0; i < units.size(); ++i) {
            const Unit& u = units[i];
            made.push_back(j.spawn({{"name", u.name},
                                    {"parent", id},
                                    {"tags", Json::array({kPartTag})},
                                    {"components", {{"Transform", transform(u.position)}, {u.component, u.fields}}}}));
            result["units"][i]["id"] = made.back();
        }
        if (fromModel) {
            Json renderer = v.renderer.is_object() ? v.renderer : Json::object();
            renderer["mesh"] = r.model;
            if (!shown) renderer["lods"] = Json::array();
            j.spawn({{"name", "body"},
                     {"parent", id},
                     {"tags", Json::array({kBodyTag})},
                     {"components",
                      {{"Transform", transform({0, 0, 0}, {0, float(yaw), 0}, Vec3{1, 1, 1} * (scale / unit))},
                       {"MeshRenderer", renderer}}}});
            if (v.renderer.is_object()) j.remove(id, "MeshRenderer");
        } else if (mode == "shapes") {
            for (const VehicleBox& part : preset.parts) {
                const bool sail = part.name == "canvas";
                const bool wood = part.name == "mast" || part.name == "seat";
                const bool dark = part.name == "skirt" || part.name == "fan duct";
                const Json color = sail   ? Json::array({0.93, 0.92, 0.86, 1.0})
                                   : wood ? Json::array({0.45, 0.3, 0.17, 1.0})
                                   : dark ? Json::array({0.12, 0.12, 0.13, 1.0})
                                          : Json::array({0.16, 0.36, 0.6, 1.0});
                const Vec3 size{part.size.x * dims.x, part.size.y * dims.y, part.size.z * dims.z};
                j.spawn({{"name", part.name},
                         {"parent", id},
                         {"tags", Json::array({kPartTag})},
                         {"components",
                          {{"Transform", transform(at(part.centre), {0, 0, 0}, size * (1.0f / unit))},
                           {"MeshRenderer", {{"mesh", "cube"}, {"color", color}}}}}});
            }
        }
    } catch (const CommandError&) {  // all or nothing
        j.roll_back();
        throw;
    }
    result["entity"] = id;
    for (std::string& text : scene_warnings(I, id, made)) warnings.push_back(std::move(text));
    result["warnings"] = warnings;
    result["undo"] = j.undo();
    return result;
}

// ------------------------------------------------------------------------------------------------------ aircraft

namespace craft = vehicle_aircraft;

// The meshes of a craft as named parts, in metres from the entity.
struct CraftParts {
    std::vector<craft::Part> parts;
    Box box;
    std::size_t points = 0;

    void add(const std::string& name, craft::Kind kind, const std::string& entity, const std::vector<Vec3>& own,
             const Mat4& m) {
        points += own.size();
        if (points > kMaxSourcePoints)
            refuse("the meshes have over " + std::to_string(kMaxSourcePoints) + " vertices together",
                   "Use lower-detail meshes for the aircraft.");
        Box mine;
        for (const Vec3& p : own) mine.add(m.transform_point(p));
        if (mine.empty) return;
        box.add(mine);
        parts.push_back({name, kind, mine.lo, mine.hi, entity});
    }

    // The nodes of a glTF file: a node without a kind of its own has that of the one it hangs from, else `kind`.
    void add_nodes(const std::vector<Part>& nodes, craft::Kind kind, const std::string& entity, const Mat4& m) {
        for (const Part& node : nodes) {
            craft::Kind mine = craft::classify(node.name);
            int up = node.parent;
            for (std::size_t steps = 0;
                 mine == craft::Kind::Body && up >= 0 && std::size_t(up) < nodes.size() && steps < nodes.size();
                 ++steps) {
                mine = craft::classify(nodes[std::size_t(up)].name);
                up = nodes[std::size_t(up)].parent;
            }
            add(node.name, mine == craft::Kind::Body ? kind : mine, entity, node.points, m);
        }
    }
};

// The meshes of the entity and everything below it; `scale` takes the entity's local units to metres. A part belongs
// to the highest entity of its kind, which is the one that may turn.
CraftParts entity_craft_parts(Engine::Impl& I, const Request& r, float scale, std::vector<std::string>& warnings) {
    const World& w = I.world;
    const Mat4 toRoot = Mat4::trs({}, {}, Vec3{1, 1, 1} * scale) * w.world_matrix(r.entity).inverse();
    CraftParts out;
    std::vector<Entity> all{r.entity};
    for (Entity c : below(w, r.entity).all) all.push_back(c);
    for (Entity e : all) {
        const MeshRenderer* mr = w.get<MeshRenderer>(e);
        if (!mr || mr->mesh.empty()) continue;
        if (starts_with(mr->mesh, "mesh:")) {
            warnings.push_back(called(w, e) + " shows a mesh made at run time, which is not measured");
            continue;
        }
        craft::Kind kind = craft::Kind::Body;
        std::string turns;
        for (Entity up = e; !up.is_null() && up != r.entity; up = w.parent(up)) {
            const craft::Kind here = craft::classify(w.info(up).name);
            if (kind == craft::Kind::Body) kind = here;
            if (kind != craft::Kind::Body && here == kind) turns = w.id_of(up);
        }
        const Mat4 m = toRoot * w.world_matrix(e);
        if (is_gltf(mr->mesh)) {
            out.add_nodes(gltf_parts(I, mr->mesh), kind, turns, m);
        } else if (auto g = load_mesh_geometry(mr->mesh, w.import_limits()); g) {
            out.add(w.info(e).name, kind, turns, (*g)->positions, m);
        } else {
            warnings.push_back(called(w, e) + ": " + g.error().message);
        }
    }
    return out;
}

// The side a model's front looks to, away from its tail; nothing for a model that names none.
std::optional<Vec3> front_from_tail(const CraftParts& model) {
    Box tail;
    for (const craft::Part& p : model.parts)
        if (p.kind == craft::Kind::Tailplane || p.kind == craft::Kind::Fin || p.kind == craft::Kind::TailRotor)
            tail.add(p.lo), tail.add(p.hi);
    if (tail.empty) return std::nullopt;
    const Vec3 d = tail.centre() - model.box.centre(), size = model.box.size();
    const bool alongX = std::fabs(d.x) > std::fabs(d.z);
    if (!(std::fabs(alongX ? d.x : d.z) > 0.1f * (alongX ? size.x : size.z))) return std::nullopt;
    if (alongX) return Vec3{d.x > 0 ? -1.0f : 1.0f, 0, 0};
    return Vec3{0, 0, d.z > 0 ? -1.0f : 1.0f};
}

Json aircraft_create(Engine::Impl& I, const Json& a, const craft::Preset& preset) {
    auto given = [&](const char* key) { return a.contains(key) && !a[key].is_null(); };
    if (given("wheels"))
        refuse("/wheels: an aircraft's wheels are found by name", "Leave it out, and name the parts `wheel...`.");
    if (given("dir")) refuse("/dir: an aircraft's model is used as it is, so no file is written", "Leave it out.");
    if (given("sounds") && a["sounds"] != false)
        refuse("/sounds: only wheeled vehicles get sounds made for them",
               "Leave it out, and add an AudioSource to the aircraft.");
    if (given("replace") && a["replace"] != false)
        refuse("/replace: an aircraft is not made again in place",
               "Take the first one back with the `undo` calls of its result, or change its components.");
    std::optional<double> wanted;  // a drone weighs less than the kilogram a car needs at least
    if (given("mass")) {
        wanted = a["mass"].is_number() ? a["mass"].get<double>() : 0.0;
        if (!(*wanted >= 0.05 && *wanted <= 1e6))
            refuse("/mass: expected a mass in kilograms from 0.05 to 1000000",
                   "Leave it out to have it from the size.");
    }
    Json rest = a;
    rest.erase("preset");
    rest.erase("mass");
    Request r = read_request(I, rest);
    const World& w = I.world;
    if (!r.entity.is_null()) {
        if (w.get<Vehicle>(r.entity) || w.get<Aircraft>(r.entity))
            refuse("'" + r.id + "' is already a vehicle",
                   "Take back the vehicle.create that made it with its `undo` calls, or remove its Vehicle and "
                   "Aircraft.");
        for (Entity c : below(w, r.entity).all)
            if (w.get<AeroSurface>(c) || w.get<Rotor>(c) || w.get<Propeller>(c) || w.get<Wheel>(c))
                refuse("'" + r.id + "' already has a wing, rotor, propeller or wheel below it (" + called(w, c) + ")",
                       "Remove it, or keep it and add the Vehicle and Aircraft yourself.");
    }
    const View v = view_of(I, r);
    const float unit = v.isNew ? 1.0f : v.scale;

    std::vector<std::string> warnings;
    const std::string rootMesh = v.renderer.is_object() ? v.renderer.value("mesh", std::string()) : std::string();
    if (!v.isNew && !r.model.empty() && !is_gltf(rootMesh)) refuse_child_model(I, r, r.model);
    const bool shown = is_gltf(rootMesh) && (r.model.empty() || fs::normalize(r.model) == fs::normalize(rootMesh));
    if (shown) r.model = rootMesh;
    const bool fromModel = !r.model.empty();
    const float scale = float(r.scale) * (shown ? unit : 1.0f);
    int yaw = 0;         // of the model's child, so that its front looks to -z
    int entityTurn = 0;  // of the entity that shows the model, so that the model stays as it is seen
    CraftParts measured;
    Box box;
    Vec3 shift{};  // of the model's child: a new craft stands on its position
    std::string mode = "shapes";
    if (fromModel) {
        mode = "model";
        const std::vector<Part> nodes = gltf_parts(I, r.model);
        CraftParts raw;
        raw.add_nodes(nodes, craft::Kind::Body, "", Mat4::trs({}, {}, Vec3{1, 1, 1} * scale));
        Vec3 front = r.forward == "+x"   ? Vec3{1, 0, 0}
                     : r.forward == "-x" ? Vec3{-1, 0, 0}
                     : r.forward == "-z" ? Vec3{0, 0, -1}
                                         : Vec3{0, 0, 1};
        if (r.forward.empty()) {
            if (const std::optional<Vec3> told = front_from_tail(raw))
                front = *told;
            else
                warnings.push_back(
                    "the front of the model is taken to be +z (as glTF has it): pass `forward` if it is not");
        }
        yaw = -yaw_of(front);
        if (shown) entityTurn = -yaw;
        measured.add_nodes(nodes, craft::Kind::Body, "", Mat4::trs({}, {0, float(yaw), 0}, Vec3{1, 1, 1} * scale));
        box = measured.box;
        if (v.isNew && !box.empty) {
            shift = {-box.centre().x, -box.lo.y, -box.centre().z};
            box.lo = box.lo + shift, box.hi = box.hi + shift;
            for (craft::Part& p : measured.parts) p.lo = p.lo + shift, p.hi = p.hi + shift;
        }
    } else {
        if (!r.forward.empty() && r.forward != "-z")
            refuse("/forward: an entity flies along its own -z, so only a `model` can be turned",
                   "Turn the parts so that the nose looks to -z, or pass `model`.");
        if (!r.entity.is_null()) measured = entity_craft_parts(I, r, unit, warnings);
        if (!measured.parts.empty()) {
            if (given("scale"))
                refuse("/scale: the entity's own meshes are measured as they are",
                       "Set Transform.scale of the entity, or leave `scale` out.");
            mode = "entity";
            box = measured.box;
            if (const std::optional<Vec3> told = front_from_tail(measured); told && told->z != -1.0f)
                warnings.push_back("its tail does not look to +z, so its nose does not look to -z, the way it "
                                   "flies: turn the parts");
        } else {
            const Vec3 size = preset.size * scale;
            box.add({-0.5f * size.x, 0.0f, -0.5f * size.z});
            box.add({0.5f * size.x, size.y, 0.5f * size.z});
        }
    }
    const Vec3 dims = box.size();
    if (box.empty || !(std::min({dims.x, dims.y, dims.z}) >= 0.01f && std::max({dims.x, dims.y, dims.z}) <= 1000.0f))
        refuse("the aircraft would measure " + std::format("{:.2f} x {:.2f} x {:.2f} m", dims.x, dims.y, dims.z) +
                   ", out of 0.01 to 1000 m",
               fromModel ? "Pass `scale`: 0.01 for a model in centimetres."
                         : "Check the mesh and its Transform.scale, or pass `scale`.");
    if (preset.shape == craft::Shape::Plane && dims.x < 0.35f * dims.z)
        warnings.push_back("it is much longer than it is wide, unlike an aeroplane: check `forward`");

    const craft::Plan plan = craft::plan(preset, r.feel->name, box.lo, box.hi, measured.parts, wanted);
    for (const std::string& text : plan.warnings) warnings.push_back(text);
    const float per = 1.0f / unit;

    Json rows = Json::array();
    for (const craft::Unit& u : plan.units)
        rows.push_back({{"name", u.name}, {"component", u.component}, {"position", numbers(u.position * per)}});
    Json result = {{"preset", preset.name},
                   {"mode", mode},
                   {"feel", r.feel->name},
                   {"dryRun", r.dryRun},
                   {"mass", plan.mass},
                   {"size", numbers(dims)},
                   {"centerOfMass", numbers(plan.centerOfMass * per)},
                   {"units", std::move(rows)}};
    if (plan.centerOfLift) {
        result["centerOfLift"] = numbers(*plan.centerOfLift * per);
        result["staticMargin"] = fine(plan.staticMargin);
    }
    if (!r.id.empty()) result["entity"] = r.id;
    if (r.dryRun) {
        result["warnings"] = warnings;
        return result;
    }

    // The child entity that turns with a rotor: the one of its kind at its hub.
    const auto visual_of = [&](const craft::Unit& u) {
        const bool tail = u.fields.value("role", std::string()) == "tail";
        const float radius = u.fields.value("radius", 0.0f);
        for (const craft::Part& p : measured.parts) {
            const bool blades = p.kind == (tail ? craft::Kind::TailRotor : craft::Kind::Rotor) ||
                                (preset.shape == craft::Shape::Drone && p.kind == craft::Kind::Propeller);
            if (!blades || p.entity.empty()) continue;
            const Entity e = w.find_by_id(p.entity);
            if (e.is_null() || length((p.lo + p.hi) * 0.5f - u.position) > 0.6f * radius) continue;
            // Rotor.visual turns its own Transform.rotation.y about its own origin.
            const Mat4 m = w.world_matrix(r.entity).inverse() * w.world_matrix(e);
            const Vec3 pivot = m.transform_point({0, 0, 0});
            const Vec3 spins = normalize(m.transform_point({0, 1, 0}) - pivot);
            const Vec3 axle = tail ? Vec3{1, 0, 0} : Vec3{0, 1, 0};
            const Transform* t = w.get<Transform>(e);
            if (length(pivot * unit - u.position) > 0.25f * radius)
                warnings.push_back(called(w, e) + " does not turn: its origin is not at its hub");
            else if (!t || std::fabs(t->rotation.x) > 0.5f || std::fabs(t->rotation.z) > 0.5f ||
                     std::fabs(dot(spins, axle)) < 0.95f)
                warnings.push_back(called(w, e) +
                                   " does not turn: a visual spins about its own Y, so give it a parent turned to "
                                   "the axle and no rotation of its own but yaw");
            else
                return p.entity;
            break;
        }
        return std::string();
    };

    Journal j(I);
    std::string id = r.id;
    std::vector<std::string> made;
    bool still = false;  // a rotor with nothing that turns
    try {
        if (r.entity.is_null()) {
            const std::string name = given("name") || fromModel ? r.name : preset.name;
            id = j.spawn({{"name", name}, {"components", {{"Transform", {{"position", numbers(r.position)}}}}}});
        }
        if (entityTurn != 0) turn_entity(I.world, j, id, entityTurn);
        j.set(id, "RigidBody3D",
              {{"type", "dynamic"},
               {"mass", plan.mass},
               {"linearDamping", 0},
               {"inertiaScale", numbers(plan.inertiaScale)},
               {"centerOfMass", numbers((plan.centerOfMass - plan.colliderCentre) * per)}});
        j.set(id, "Collider3D",
              {{"shape", "box"},
               {"isTrigger", false},
               {"enabled", true},
               {"offset", numbers(plan.colliderCentre * per)},
               {"size", numbers(plan.colliderSize * per)}});
        Json vehicle = plan.vehicle;
        vehicle.update(
            Json{{"torqueCurve", Json::array()},
                 {"dragArea", 0},
                 {"downforceArea", 0},
                 {"setup", {{"preset", preset.name}, {"mode", mode}, {"feel", r.feel->name}, {"mass", plan.mass}}}});
        j.set(id, "Vehicle", vehicle);
        j.set(id, "Aircraft", plan.aircraft);
        for (std::size_t i = 0; i < plan.units.size(); ++i) {
            const craft::Unit& u = plan.units[i];
            made.push_back(j.spawn(
                {{"name", u.name},
                 {"parent", id},
                 {"tags", Json::array({kPartTag})},
                 {"components", {{"Transform", transform(u.position * per, u.rotation)}, {u.component, u.fields}}}}));
            result["units"][i]["id"] = made.back();
            if (u.component != "Rotor") continue;
            std::string turns;
            if (mode == "shapes" && u.blades > 0.0f) {
                const Vec3 blade = Vec3{u.blades, 0.015f * u.blades, 0.05f * u.blades} * per;
                turns =
                    j.spawn({{"name", u.name + "Blades"},
                             {"parent", made.back()},
                             {"tags", Json::array({kPartTag})},
                             {"components",
                              {{"Transform", transform({0, 0, 0}, {0, 0, 0}, blade)},
                               {"MeshRenderer", {{"mesh", "cube"}, {"color", Json::array({0.1, 0.1, 0.11, 1.0})}}}}}});
            } else if (mode == "entity") {
                turns = visual_of(u);
            }
            if (turns.empty())
                still = true;
            else
                j.set(made.back(), "Rotor", {{"visual", turns}});
        }
        if (fromModel) {
            Json renderer = v.renderer.is_object() ? v.renderer : Json::object();
            renderer["mesh"] = r.model;
            if (!shown) renderer["lods"] = Json::array();
            j.spawn({{"name", "body"},
                     {"parent", id},
                     {"tags", Json::array({kBodyTag})},
                     {"components",
                      {{"Transform", transform(shift * per, {0, float(yaw), 0}, Vec3{1, 1, 1} * (scale * per))},
                       {"MeshRenderer", renderer}}}});
            if (v.renderer.is_object()) j.remove(id, "MeshRenderer");
        }
        for (const craft::Stand& s : plan.stands) {
            if (mode != "shapes") break;
            j.spawn({{"name", s.name},
                     {"parent", id},
                     {"tags", Json::array({kPartTag})},
                     {"components",
                      {{"Transform", transform(s.centre * per, s.rotation, s.size * per)},
                       {"MeshRenderer",
                        {{"mesh", s.mesh}, {"color", Json::array({s.color.x, s.color.y, s.color.z, 1.0})}}}}}});
        }
    } catch (const CommandError&) {  // all or nothing
        j.roll_back();
        throw;
    }
    if (still)
        warnings.push_back(
            "its rotors do not turn on screen: make each a child entity named `rotor...` with its origin "
            "at the hub, and set it as Rotor.visual");
    result["entity"] = id;
    for (std::string& text : scene_warnings(I, id, made)) warnings.push_back(std::move(text));
    result["warnings"] = warnings;
    result["undo"] = j.undo();
    return result;
}

Json vehicle_create(Engine::Impl& I, const Json& a) {
    const bool named = a.contains("preset") && a["preset"].is_string();
    if (named)
        if (const BoatPreset* boat = find_boat_preset(a["preset"].get<std::string>())) return boat_create(I, a, *boat);
    if (named)
        if (const craft::Preset* flying = craft::find(a["preset"].get<std::string>()))
            return aircraft_create(I, a, *flying);
    Request r = read_request(I, a);
    if (!r.entity.is_null())
        if (const Vehicle* had = std::as_const(I.world).get<Vehicle>(r.entity);
            had && had->kind != VehicleKind::Wheeled)
            refuse("'" + r.id + "' is a " + (had->kind == VehicleKind::Boat ? "boat" : "hovercraft"),
                   "Pass a boat preset (" + join(boat_preset_names(), ", ") + "), or remove its Vehicle first.");
    if (!r.entity.is_null() && std::as_const(I.world).get<Aircraft>(r.entity))
        refuse("'" + r.id + "' is an aircraft", "Pass an aircraft preset (" + join(craft::names(), ", ") +
                                                    "), or remove its Aircraft and Vehicle first.");
    const View v = view_of(I, r);
    // What the first run was given stays, unless this one says otherwise.
    const bool otherModel = !r.model.empty() && r.model != setup_text(v.setup, "source");
    if (!a.contains("scale") && !otherModel) r.scale = setup_number(v.setup, "scale", 1e-4, 1e4, r.scale);
    if (!a.contains("forward") && !otherModel) r.keptForward = setup_text(v.setup, "forward");
    Plan p = make_plan(I, r, v);
    check_art(I.world, p, p.warnings, r.entity);

    Outputs out;
    if (p.source.mode == Mode::Split) out = write_plan(I, r, v, p);
    if (a.value("sounds", true)) plan_sounds(I, r, p, out);

    int front = 1 << 30;
    for (const PlanWheel& w : p.wheels) front = std::min(front, w.slot.axle);
    Json wheels = Json::array();
    float zMin = 0, zMax = 0, xMin = 0, xMax = 0;
    for (std::size_t i = 0; i < p.wheels.size(); ++i) {
        const PlanWheel& w = p.wheels[i];
        zMin = i ? std::min(zMin, w.centre.z) : w.centre.z;
        zMax = i ? std::max(zMax, w.centre.z) : w.centre.z;
        xMin = i ? std::min(xMin, w.centre.x) : w.centre.x;
        xMax = i ? std::max(xMax, w.centre.x) : w.centre.x;
        Json row = {{"name", w.name},
                    {"position", numbers(p.local(w.centre))},
                    {"radius", tidy(w.radius)},
                    {"width", tidy(w.width)},
                    {"axle", w.slot.axle},
                    {"side", w.slot.side},
                    {"steered", w.slot.steered},
                    {"driven", w.slot.driven},
                    {"handbrake", w.slot.handbrake}};
        if (!w.parts.empty()) {
            Json from = Json::array();
            for (int part : w.tops) from.push_back(p.source.parts[std::size_t(part)].name);
            row["from"] = std::move(from);
        }
        wheels.push_back(std::move(row));
    }
    Json ignored = Json::array();
    for (const vehicle_fit::Ignored& i : p.source.found.ignored)
        ignored.push_back({{"name", i.name}, {"reason", i.reason}});
    Json files = Json::array();
    for (const NewFile& f : out.files) files.push_back(f.path);
    Json result = {
        {"preset", r.preset->name},
        {"feel", r.feel->name},
        {"mode", mode_name(p.source.mode)},
        {"dryRun", r.dryRun},
        {"wheels", std::move(wheels)},
        {"mass", tidy(p.mass)},
        {"centerOfMass", numbers(p.local(p.com))},
        {"wheelbase", tidy(fine(zMax - zMin))},
        {"track", tidy(fine(xMax - xMin))},
        {"body", {{"center", numbers(p.local(p.chassis.centre()))}, {"size", numbers(p.local(p.chassis.size()))}}},
        {"guessed", p.guessed},
        {"ignored", std::move(ignored)},
        {"files", std::move(files)}};
    if (!r.id.empty()) result["entity"] = r.id;
    if (!out.effects.is_null()) result["sounds"] = out.effects;
    if (!p.forward.empty()) result["forward"] = p.forward;
    if (!out.files.empty()) {
        const std::string& first = out.files.front().path;
        result["dir"] = first.substr(0, first.find_last_of('/'));
    }
    if (r.dryRun) {
        result["warnings"] = p.warnings;
        return result;
    }

    Journal j(I);
    std::size_t written = 0, soundsWritten = 0;
    Built built;
    try {
        for (const NewFile& f : out.files) {
            if (f.existed && f.before == f.bytes) {
                ++written;
                continue;
            }
            if (auto w = fs::write_bytes(f.path, f.bytes.data(), f.bytes.size()); !w)
                throw CommandError("failed", w.error().message, w.error().hint);
            ++written;
        }
        for (const NewFile& f : out.sounds) {
            if (auto w = fs::write_bytes(f.path, f.bytes.data(), f.bytes.size()); !w)
                throw CommandError("failed", w.error().message, w.error().hint);
            ++soundsWritten;
        }
        built = build(I, j, r, v, p, out);
        for (const NewFile& f : out.sounds) {
            // Made by the engine's own code, with no model behind it: "original", as sfx.render records.
            const Json provenance = {{"origin", "original"},    {"ai", false},          {"license", "CC0-1.0"},
                                     {"licenseId", "CC0-1.0"},  {"author", "factoria"}, {"date", assets::today()},
                                     {"tool", "vehicle.create"}};
            if (auto u = assets::update_entry(f.path, [&](Json& e) { e["provenance"] = provenance; }); !u.ok())
                throw CommandError("failed", "assets.json was not updated: " + u.error().message, u.error().hint);
        }
        // Split out of the user's model: what its record says about who made it holds for them too.
        Json derived = {{"origin", "imported"},
                        {"date", assets::today()},
                        {"tool", "vehicle.create"},
                        {"derivedFrom", p.source.path}};
        if (!out.files.empty()) inherit_provenance(derived, {p.source.path});
        for (const NewFile& f : out.files) {
            // A file that was there already and did not change keeps its record, unless it is this command's own split
            // of this model: then it follows what the model's record says now.
            if (f.existed && f.before == f.bytes) {
                const Json entry = assets::entry(f.path);
                const auto made = entry.find("provenance");
                if (made == entry.end() || !made->is_object() ||
                    made->value("tool", Json()) != Json("vehicle.create") ||
                    made->value("derivedFrom", Json()) != Json(p.source.path))
                    continue;
            }
            if (auto u = assets::update_entry(f.path, [&](Json& e) { e["provenance"] = derived; }); !u.ok())
                throw CommandError("failed", "assets.json was not updated: " + u.error().message, u.error().hint);
        }
    } catch (const CommandError&) {  // all or nothing
        j.roll_back();
        undo_files(out.files, written);
        undo_files(out.sounds, soundsWritten);
        throw;
    }
    result["entity"] = built.id;
    for (std::size_t i = 0; i < built.wheels.size(); ++i) result["wheels"][i]["id"] = built.wheels[i];
    for (std::string& w : scene_warnings(I, built.id, built.wheels)) p.warnings.push_back(std::move(w));
    result["warnings"] = p.warnings;
    result["undo"] = j.undo();
    return result;
}

// ---------------------------------------------------------------------------------------------------------- preset

bool same_value(const Json& a, const Json& b) {
    if (a.is_number() && b.is_number()) {
        const double x = a.get<double>(), y = b.get<double>();
        return std::fabs(x - y) <= 1e-4 * std::max({1.0, std::fabs(x), std::fabs(y)});
    }
    if (a.is_array() && b.is_array()) {
        if (a.size() != b.size()) return false;
        for (std::size_t i = 0; i < a.size(); ++i)
            if (!same_value(a[i], b[i])) return false;
        return true;
    }
    return a == b;
}

struct OwnWheel {
    Entity entity;
    Vec3 at;  // in the vehicle's space, m
};

void own_wheels(const World& w, Entity root, std::vector<OwnWheel>& out) {
    const Mat4 m = w.world_matrix(root);
    const Vec3 x = normalize(m.transform_dir({1, 0, 0})), y = normalize(m.transform_dir({0, 1, 0})),
               z = normalize(m.transform_dir({0, 0, 1}));
    const Vec3 origin = m.transform_point({0, 0, 0});
    std::vector<Entity> queue{root};
    for (std::size_t k = 0; k < queue.size(); ++k)
        for (Entity c : w.children(queue[k])) {
            if (w.get<Vehicle>(c)) continue;
            queue.push_back(c);
            if (!w.get<Wheel>(c)) continue;
            const Vec3 d = w.world_matrix(c).transform_point({0, 0, 0}) - origin;
            out.push_back({c, {dot(d, x), dot(d, y), dot(d, z)}});
        }
}

Json apply_preset(Engine::Impl& I, const Json& a) {
    const Entity e = need_entity(I.world, a, "entity");
    const std::string id = I.world.id_of(e);
    const World& w = I.world;
    const Vehicle* vehicle = w.get<Vehicle>(e);
    if (!vehicle)
        refuse("'" + id + "' has no Vehicle", "Make it one with vehicle.create {\"entity\": \"" + id + "\"}.");
    if (vehicle->kind != VehicleKind::Wheeled)
        refuse("'" + id + "' is a " + (vehicle->kind == VehicleKind::Boat ? "boat" : "hovercraft") +
                   ": presets and feels tune wheeled vehicles",
               "Set the fields of its Propeller, Sail, Buoyancy and HoverCushion with scene.set_component.");
    if (w.get<Aircraft>(e))
        refuse("'" + id + "' is an aircraft: presets and feels tune wheeled vehicles",
               "Set the fields of its Aircraft, AeroSurface and Rotor with scene.set_component.");
    if (a.contains("preset") && a["preset"].is_string() && craft::find(a["preset"].get<std::string>()))
        refuse("/preset: '" + a["preset"].get<std::string>() + "' is an aircraft, and '" + id + "' has wheels",
               "Make an aircraft with vehicle.create {\"preset\": \"" + a["preset"].get<std::string>() + "\"}.");
    if (a.contains("preset") && a["preset"].is_string() && find_boat_preset(a["preset"].get<std::string>()))
        refuse("/preset: '" + a["preset"].get<std::string>() + "' is a boat or hovercraft, and '" + id + "' has wheels",
               "Make one with vehicle.create {\"preset\": \"" + a["preset"].get<std::string>() + "\"}.");
    const Json setup = vehicle->setup.is_object() ? vehicle->setup : Json::object();
    auto text = [&](const Json& from, const char* key) {
        return from.contains(key) && from[key].is_string() ? from[key].get<std::string>() : std::string();
    };
    std::string presetName = text(a, "preset"), feelName = text(a, "feel");
    if (!a.contains("preset") && !a.contains("feel"))
        refuse("nothing to apply: pass `preset`, `feel` or both",
               "The presets: " + join(vehicle_preset_names(), ", ") +
                   "; the feels: " + join(vehicle_feel_names(), ", ") + ".");
    if (!a.contains("preset")) presetName = text(setup, "preset");
    if (!a.contains("feel")) feelName = text(setup, "feel").empty() ? "balanced" : text(setup, "feel");
    if (presetName.empty())
        refuse("'" + id + "' was not made from a preset, so `feel` alone has nothing to change",
               "Pass `preset` too: " + join(vehicle_preset_names(), ", ") + ".");
    const VehiclePreset* preset = find_vehicle_preset(presetName);
    if (!preset)
        refuse("/preset: there is no preset '" + presetName + "'",
               did_you_mean(presetName, vehicle_preset_names()) +
                   " The presets: " + join(vehicle_preset_names(), ", ") + ".");
    const VehicleFeel* feel = find_vehicle_feel(feelName);
    if (!feel)
        refuse("/feel: there is no feel '" + feelName + "'",
               did_you_mean(feelName, vehicle_feel_names()) + " The feels: " + join(vehicle_feel_names(), ", ") + ".");

    std::vector<OwnWheel> wheels;
    own_wheels(w, e, wheels);
    std::vector<WheelPlacement> places;
    double radius = 0;
    for (const OwnWheel& o : wheels) {
        const Wheel& c = *w.get<Wheel>(o.entity);
        places.push_back({o.at.x, o.at.z, c.axle});
        radius += c.radius;
    }
    const RigidBody3D* rigid = w.get<RigidBody3D>(e);
    const float mass = rigid ? rigid->mass : preset->mass;
    const float wheelRadius = wheels.empty() ? preset->wheelRadius : float(radius / double(wheels.size()));
    // What the preset before was applied with: a mass or a wheel you changed since makes no other field your edit.
    const float wasMass = float(setup_number(setup, "mass", 1e-4, 1e6, mass));
    const float wasRadius = float(setup_number(setup, "radius", 1e-3, 1e3, wheelRadius));
    const std::vector<WheelSlot> slots = wheel_layout(places, vehicle->drive);
    int front = 1 << 30;
    for (const WheelSlot& s : slots) front = std::min(front, s.axle);

    const VehicleTuning next = vehicle_tuning(*preset, *feel, mass / preset->mass, wheelRadius / preset->wheelRadius);
    VehicleTuning last;
    bool known = false;
    if (const VehiclePreset* p = find_vehicle_preset(text(setup, "preset"))) {
        const VehicleFeel* f = find_vehicle_feel(text(setup, "feel"));
        if (f) {
            last = vehicle_tuning(*p, *f, wasMass / p->mass, wasRadius / p->wheelRadius);
            known = true;
        }
    }

    // `keep`: "field" of either component, or "Vehicle.field" / "Wheel.field".
    std::vector<std::string> names;
    for (auto it = next.vehicle.begin(); it != next.vehicle.end(); ++it) names.push_back("Vehicle." + it.key());
    for (auto it = next.front.begin(); it != next.front.end(); ++it) names.push_back("Wheel." + it.key());
    std::set<std::string> keep;
    if (a.contains("keep") && !a["keep"].is_null()) {
        const Json& list = a["keep"];
        if (!list.is_array()) refuse("/keep: expected a list of field names", "Example: [\"tyreGrip\", \"gears\"].");
        for (std::size_t i = 0; i < list.size(); ++i) {
            const std::string name = list[i].is_string() ? list[i].get<std::string>() : std::string();
            bool any = false;
            for (const std::string& n : names)
                if (n == name || n.substr(n.find('.') + 1) == name) keep.insert(n), any = true;
            if (!any) {
                std::vector<std::string> fields = names;
                for (const std::string& n : names) fields.push_back(n.substr(n.find('.') + 1));
                refuse("/keep/" + std::to_string(i) + ": a preset sets no field '" + name + "'",
                       did_you_mean(name, fields) + " It sets: " + join(names, ", ") + ".");
            }
        }
    }

    Json changed = Json::array(), overwritten = Json::array(), kept = Json::array();
    for (const std::string& n : keep) kept.push_back(n);
    std::vector<std::pair<std::string, std::pair<std::string, Json>>> sets;  // id, component, fields
    auto compare = [&](Entity on, const char* component, const Json& target, const Json& previous) {
        const Json now = writable(w, on, component);
        Json fields = Json::object();
        const std::string who = w.id_of(on);
        for (auto it = target.begin(); it != target.end(); ++it) {
            if (keep.count(std::string(component) + "." + it.key()) || !now.contains(it.key())) continue;
            const Json& value = now[it.key()];
            if (same_value(value, it.value())) continue;
            fields[it.key()] = it.value();
            const Json row = {
                {"entity", who}, {"component", component}, {"field", it.key()}, {"from", value}, {"to", it.value()}};
            changed.push_back(row);
            if (known && previous.contains(it.key()) && !same_value(value, previous[it.key()]))
                overwritten.push_back(row);
        }
        return fields;
    };
    Json vehicleFields = compare(e, "Vehicle", next.vehicle, last.vehicle);
    Json noted = setup;
    noted["preset"] = preset->name;
    noted["feel"] = feel->name;
    noted["mass"] = tidy(mass);
    noted["radius"] = tidy(wheelRadius);
    if (noted != setup) vehicleFields["setup"] = noted;
    if (!vehicleFields.empty()) sets.push_back({id, {"Vehicle", vehicleFields}});
    bool curve = false;
    std::vector<std::string> wheelIds;
    for (std::size_t i = 0; i < wheels.size(); ++i) {
        const bool isFront = slots[i].axle == front;
        Json fields =
            compare(wheels[i].entity, "Wheel", isFront ? next.front : next.rear, isFront ? last.front : last.rear);
        wheelIds.push_back(w.id_of(wheels[i].entity));
        const Json& custom = w.get<Wheel>(wheels[i].entity)->tyreCurve;
        curve = curve || (custom.is_object() && !custom.empty());
        if (!fields.empty()) sets.push_back({wheelIds.back(), {"Wheel", fields}});
    }

    // Another preset puts its tracks on or takes them off; the same one again leaves yours as they are.
    const bool otherPreset = preset->name != text(setup, "preset");
    if (otherPreset) {
        const Json target = preset_tracks(*preset, wheelRadius / preset->wheelRadius);
        const VehiclePreset* was = find_vehicle_preset(text(setup, "preset"));
        const Json previous = was ? preset_tracks(*was, wasRadius / was->wheelRadius) : Json();
        const Json now = w.get<Tracks>(e) ? writable(w, e, "Tracks") : Json::object();
        // Adding lists what the preset sets; removing lists every field that goes.
        const Json& fields = target.is_null() ? now : target;
        for (auto it = fields.begin(); it != fields.end(); ++it) {
            const Json from = now.contains(it.key()) ? now[it.key()] : Json();
            const Json to = target.is_null() ? Json() : it.value();
            if (same_value(from, to)) continue;
            const Json row = {{"entity", id}, {"component", "Tracks"}, {"field", it.key()}, {"from", from}, {"to", to}};
            changed.push_back(row);
            if (!from.is_null() && previous.is_object() && previous.contains(it.key()) &&
                !same_value(from, previous[it.key()]))
                overwritten.push_back(row);
        }
    }

    const bool dryRun = a.value("dryRun", false);
    std::vector<std::string> warnings;
    if (curve) warnings.push_back("a wheel has its own tyreCurve, which still replaces what the preset's tyre says");
    if (wheels.empty()) warnings.push_back("'" + id + "' has no wheels: only the Vehicle was tuned");
    Json out = {{"entity", id},       {"preset", preset->name},     {"feel", feel->name}, {"dryRun", dryRun},
                {"changed", changed}, {"overwritten", overwritten}, {"kept", kept}};
    if (dryRun) {
        out["warnings"] = warnings;
        return out;
    }
    Journal j(I);
    try {
        for (const auto& [who, what] : sets) j.set(who, what.first, what.second);
        if (otherPreset) set_tracks(w, j, id, *preset, wheelRadius / preset->wheelRadius);
    } catch (const CommandError&) {
        j.roll_back();
        throw;
    }
    for (std::string& s : scene_warnings(I, id, wheelIds)) warnings.push_back(std::move(s));
    out["warnings"] = warnings;
    out["undo"] = j.undo();
    return out;
}

}  // namespace

void register_vehicle_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"vehicle.create",
         "Make a car, boat or aircraft out of a model, out of an entity's parts or out of simple shapes.",
         "With `model` (a .glb/.gltf in the project) or an `entity` that shows one, the wheels are found by name and "
         "by "
         "shape, the model is split into a body and one file per wheel (in `dir`) and the entity gets RigidBody3D, a "
         "box Collider3D that leaves the wheels free, Vehicle, one Wheel child per wheel and the visuals. With an "
         "`entity` whose children are the parts, no model is written: the wheel parts move under pivots. With "
         "neither, it builds a car (or lorry, motorbike...) out of simple shapes. The entity ends up facing -z. "
         "`replace` keeps the `scale`, `forward` and folder of before unless given; files of another vehicle are never "
         "written over. It also gets VehicleEffects (skid marks, dust, rumble) and its sounds (`sounds`). The "
         "result says what was found, `guessed` (and which argument changes it), `ignored` and the `undo` calls (the "
         "files stay). A boat preset (rowingBoat, motorboat, ship, sailingBoat, jetSki) makes a hull that floats "
         "instead: a box Collider3D of the model's (or the entity's meshes') size, Buoyancy that sets its draught, "
         "Vehicle kind boat and one child per Propeller and Sail; nothing is written to disk, `model` faces +z unless "
         "`forward` says else, and `feel`, `wheels`, `dir`, `replace` and `sounds` are refused. Example: "
         "vehicle.create "
         "{\"model\": \"assets/car.glb\", \"preset\": \"sportsCar\", \"feel\": "
         "\"arcade\", \"position\": [0, 0, 0]}" FA_COMMAND_DETAILS "",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"Entity (id or name) to make a vehicle of: it shows a glTF model, or its children are the parts, or it is empty (simple shapes). Leave out to make a new one."},
               "model":{"type":"string","description":"A .glb/.gltf of the project with the wheels as objects of their own. It is read, never changed."},
               "preset":{"type":"string","description":"cityCar (default), sportsCar, offRoad, van, lorry, motorbike or kart; tracked: tank or excavator; a boat: rowingBoat, motorboat, ship, sailingBoat or jetSki; hovercraft (made as a boat is, with a HoverCushion); or an aircraft (wings or rotors, no file written): lightPlane, jet, glider, helicopter or drone."},
               "feel":{"type":"string","description":"arcade, balanced (default) or simulation."},
               "wheels":{"type":"array","items":{"type":"string"},"description":"Names of the parts (model nodes or child entities) that are wheels, instead of finding them."},
               "forward":{"type":"string","enum":["+x","-x","+z","-z"],"description":"The side of the model its front looks to, instead of guessing it from names (with `replace`, default: the side it had). The wheels' axles must run across it."},
               "scale":{"type":"number","description":"Factor on the model (or on the simple shapes) to get metres, 0.01 for a model in centimetres. Default: 1, or with `replace` what the vehicle was made with."},
               "mass":{"type":"number","description":"Mass of the vehicle in kg. Default: the preset's, scaled by the volume of the model."},
               "name":{"type":"string","description":"Name of the new entity (not with `entity`). Default: the model's file name, else the preset."},
               "position":{"type":"array","description":"[x, y, z] of the ground under the middle of the new vehicle (not with `entity`)."},
               "dir":{"type":"string","description":"Project folder for the split files; refused if it holds another vehicle's. Default: the vehicle's own, else assets/vehicles/<name> (<name>_2, _3... when another vehicle has that one)."},
               "replace":{"type":"boolean","description":"Make again a vehicle this command made (or give one without wheels its wheels), and write over the files it wrote. Default false."},
               "sounds":{"type":"boolean","description":"Default true: a vehicle without VehicleEffects gets one with synthesized engine loops, tyre squeal, gravel, wind, gear and impact sounds in assets/audio/vehicles/ (WAV; one already there is kept, never written over)."},
               "dryRun":{"type":"boolean","description":"Only say what it would find and make; writes nothing."}}})"),
         false, "scene"},
        [&I](const Json& a) { return vehicle_create(I, a); });
    I.commands.add(
        {"vehicle.apply_preset", "Tune a vehicle with a preset and a feel.",
         "Sets the fields presets own on the Vehicle and its Wheels (engine, gearbox, drive, steering, air, "
         "suspension, brakes, tyres), scaled to the vehicle's mass and wheel size. Mass, sizes, places, visuals, input "
         "actions and which wheels steer or drive by hand stay. `keep` names fields to leave as they are; "
         "`overwritten` lists the ones it changed that differed from the preset applied before (your own edits). "
         "Example: vehicle.apply_preset {\"entity\": \"car\", \"feel\": \"simulation\", \"keep\": "
         "[\"gears\"]}" FA_COMMAND_DETAILS "",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Vehicle."},
               "preset":{"type":"string","description":"cityCar, sportsCar, offRoad, van, lorry, motorbike, kart, tank or excavator. Default: the one applied before."},
               "feel":{"type":"string","description":"arcade, balanced or simulation. Default: the one applied before."},
               "keep":{"type":"array","items":{"type":"string"},"description":"Fields to leave as they are: \"tyreGrip\", or \"Vehicle.gears\" / \"Wheel.antiRoll\"."},
               "dryRun":{"type":"boolean","description":"Only say what it would change."}}})"),
         false, "scene"},
        [&I](const Json& a) { return apply_preset(I, a); });
    declare_command_capabilities(I.commands, {{"vehicle.create", capability_sets::edits_project()},
                                              {"vehicle.apply_preset", capability_sets::changes_state()}});
}

}  // namespace fa
