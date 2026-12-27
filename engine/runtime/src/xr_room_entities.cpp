// The entities of the player's room (docs/design/XR.md, "The room"): kept equal to the room of the input, one per piece
// under the active XROrigin, with the prefab RealRoom names for its label or the engine's collider and occluder.
#include <algorithm>
#include <cmath>
#include <map>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_kernel.h"
#include "fa/scene/real_world.h"
#include "fa/scene/serialize.h"
#include "fa/scene/xr_origin.h"
#include "xr_room_entities.h"

namespace fa {

namespace {

constexpr const char* kNavName = "RoomNavMesh";

bool starts_default(const std::string& made) { return made.starts_with("default"); }

// What RealRoom asks for a label: a prefab's path, or "default" and what the engine gives it.
std::string made_of(const RealRoom& cfg, real_room::Label label) {
    if (cfg.prefabs.is_object())
        for (const std::string& key : {std::string(real_room::to_string(label)), std::string("*")}) {
            const auto it = cfg.prefabs.find(key);
            if (it != cfg.prefabs.end() && it->is_string() && !it->get_ref<const std::string&>().empty())
                return it->get<std::string>();
        }
    std::string made = "default";
    if (cfg.colliders) made += "+colliders";
    if (cfg.occluders) made += "+occluders";
    return made;
}

void warn_unknown_labels(const RealRoom& cfg) {
    if (!cfg.prefabs.is_object()) return;
    std::vector<std::string> names = real_room::label_names();
    names.push_back("*");
    for (auto it = cfg.prefabs.begin(); it != cfg.prefabs.end(); ++it)
        if (std::find(names.begin(), names.end(), it.key()) == names.end())
            FA_WARN("xr", "RealRoom.prefabs: there is no label '{}'. {}", it.key().substr(0, 60),
                    did_you_mean(it.key(), names, 20));
}

// Seats, beds and storage fill the space below their surface; a table is a thin top.
bool fills_below(real_room::Label label) {
    return label == real_room::Label::Seat || label == real_room::Label::Bed || label == real_room::Label::Storage;
}

bool takes_shadows(real_room::Label label) {
    return fills_below(label) || label == real_room::Label::Floor || label == real_room::Label::Table ||
           label == real_room::Label::Mesh;
}

// A four point outline along the local axes: a box collider is exactly it.
bool rectangle(const real_room::Piece& p) {
    if (p.polygon.size() != 4) return false;
    Vec2 low = p.polygon.front(), high = low;
    for (const Vec2& v : p.polygon) {
        low = {std::min(low.x, v.x), std::min(low.y, v.y)};
        high = {std::max(high.x, v.x), std::max(high.y, v.y)};
    }
    return std::all_of(p.polygon.begin(), p.polygon.end(), [&](const Vec2& v) {
        return (std::fabs(v.x - low.x) < 1e-3f || std::fabs(v.x - high.x) < 1e-3f) &&
               (std::fabs(v.y - low.y) < 1e-3f || std::fabs(v.y - high.y) < 1e-3f);
    });
}

void push(std::vector<float>& out, Vec3 v) {
    out.push_back(v.x);
    out.push_back(v.y);
    out.push_back(v.z);
}

// The surface of a piece as a mesh in its local space; with `depth`, also the sides down to that far below it.
MeshInput piece_mesh(const real_room::Piece& p, float depth) {
    MeshInput in;
    in.hasIndices = true;
    if (p.mesh()) {
        for (const Vec3& v : p.vertices) push(in.positions, v);
        in.indices = p.indices;
        return in;
    }
    // (x, -z) is the outline seen from above with y up, where triangulate_polygon wants it counter-clockwise.
    std::vector<Vec2> ring;
    for (const Vec2& v : p.polygon) ring.push_back({v.x, -v.y});
    float area = 0;
    for (std::size_t i = 0; i < ring.size(); ++i) {
        const Vec2 a = ring[i], b = ring[(i + 1) % ring.size()];
        area += a.x * b.y - b.x * a.y;
    }
    if (area < 0) std::reverse(ring.begin(), ring.end());
    for (const Vec2& v : ring) {
        push(in.positions, {v.x, 0, -v.y});
        push(in.normals, {0, 1, 0});
    }
    in.indices = triangulate_polygon(ring, {});
    if (depth <= 0) return in;
    for (std::size_t i = 0; i < ring.size(); ++i) {
        const Vec2 from = ring[i], to = ring[(i + 1) % ring.size()];
        const Vec3 a{from.x, 0, -from.y}, b{to.x, 0, -to.y}, down{0, -depth, 0};
        const Vec3 edge = b - a;
        const Vec3 out = length(edge) > 0 ? normalize(Vec3{-edge.z, 0, edge.x}) : Vec3{0, 0, 1};
        const u32 base = static_cast<u32>(in.positions.size() / 3);
        for (const Vec3& corner : {a, a + down, b + down, b}) {
            push(in.positions, corner);
            push(in.normals, out);
        }
        for (const u32 k : {0u, 1u, 2u, 0u, 2u, 3u}) in.indices.push_back(base + k);
    }
    return in;
}

void destroy_piece(World& world, Entity e, XrRoomMeshes& cache) {
    cache.erase(e.index);
    const std::string mesh = MeshStore::keyed_id(e.index);
    if (world.meshes().find(mesh)) (void)world.meshes().destroy(mesh);
    world.destroy(e);
}

Entity make_piece(World& world, Entity origin, const RealRoom& cfg, const real_room::Piece& p) {
    const std::string made = made_of(cfg, p.label);
    const std::string id = "room-" + p.id;
    Entity e = kNullEntity;
    if (!starts_default(made)) {
        LoadReport report;
        e = instantiate_prefab(world, made, origin, report, Json{{"id", id}});
        if (e == kNullEntity)
            FA_WARN("xr", "RealRoom: the prefab for '{}' could not be made: {}", real_room::to_string(p.label),
                    report.messages.empty() ? made + " is not a prefab" : report.messages.front().to_string());
    }
    if (e == kNullEntity) {
        e = world.create(real_room::to_string(p.label), id);
        world.set_parent(e, origin);
    }
    world.info(e).streamedProxy = true;  // never saved, never sent
    RealPiece& piece = world.add<RealPiece>(e);
    piece.piece = p.id;
    piece.label = std::string(real_room::to_string(p.label));
    piece.made = made;
    piece.version = 0;  // shape_piece sets it
    return e;
}

// The hidden mesh of a default piece, when it needs one: no snapshot holds it, so it is made again whenever the one in
// the store is of another piece than the room's (a rewind).
void keep_mesh(World& world, Entity e, const RealRoom& cfg, const real_room::PiecePtr& p, XrRoomMeshes& cache) {
    if (!cfg.occluders && !(cfg.colliders && (p->mesh() || !rectangle(*p)))) return;
    const std::string id = MeshStore::keyed_id(e.index);
    const auto made = cache.find(e.index);
    if (made != cache.end() && made->second == p && world.meshes().find(id)) return;
    cache[e.index] = p;
    const bool filled = fills_below(p->label) && p->size.y > 0;
    const MeshInput in = piece_mesh(*p, filled ? p->size.y : 0.0f);
    if (in.indices.empty()) return;
    if (const Result<std::string> put = world.meshes().put_hidden(e.index, in); !put)
        FA_WARN("xr", "RealRoom: the mesh of a piece could not be made: {}", put.error().message);
}

// What a new or changed piece looks like now.
void shape_piece(World& world, Entity e, const RealRoom& cfg, const real_room::Piece& p) {
    RealPiece& piece = world.add<RealPiece>(e);
    piece.size = real_room::extents(p);
    piece.polygon = Json::array();
    for (const Vec2& v : p.polygon) piece.polygon.push_back(Json::array({v.x, v.y}));
    piece.version = static_cast<std::int32_t>(std::min<u32>(p.version, 0x7fffffffu));
    if (!starts_default(piece.made)) return;

    const bool filled = fills_below(p.label) && p.size.y > 0;
    const bool box = !p.mesh() && rectangle(p);
    std::string mesh = MeshStore::keyed_id(e.index);  // keep_mesh made it, when one is needed
    if (!world.meshes().find(mesh)) mesh.clear();
    if (cfg.occluders && !mesh.empty() && player_features().has(Feature::Mesh3D)) {
        MeshRenderer& drawn = world.add<MeshRenderer>(e);
        drawn.mesh = mesh;
        drawn.castShadows = false;
        RealSurface& surface = world.add<RealSurface>(e);
        surface.show = takes_shadows(p.label) ? RealSurfaceShow::Shadows : RealSurfaceShow::Hole;
        surface.onlyInPassthrough = true;
    }
    if (!cfg.colliders || !player_features().has(Feature::Physics3D) || (!box && mesh.empty())) return;
    Collider3D& collider = world.add<Collider3D>(e);
    if (box) {
        float thick = 0.1f;
        if (p.label == real_room::Label::Floor) thick = 0.5f;
        if (p.label == real_room::Label::Table) thick = p.size.y > 0 ? std::min(p.size.y, 0.05f) : 0.05f;
        if (filled) thick = p.size.y;
        Vec2 middle{};
        for (const Vec2& v : p.polygon) middle = {middle.x + v.x * 0.25f, middle.y + v.y * 0.25f};
        collider.shape = ColliderShape3D::Box;
        collider.size = {p.size.x, thick, p.size.z};
        collider.offset = {middle.x, -thick * 0.5f, middle.y};
        collider.mesh.clear();
    } else {
        collider.shape = ColliderShape3D::Mesh;
        collider.mesh = mesh;
        collider.size = {1, 1, 1};
        collider.offset = {};
    }
}

void place(World& world, Entity e, Vec3 position, Vec3 rotation) {
    const Transform* at = std::as_const(world).get<Transform>(e);
    if (!at || (at->position == position && at->rotation == rotation)) return;
    Transform* t = world.get<Transform>(e);
    t->position = position;
    t->rotation = rotation;
}

// The NavMesh3D over the room: a root entity (its bounds are world metres), covering every piece.
void keep_nav(World& world, const RealRoom* cfg, Entity origin, const real_room::RoomPtr& room, float up) {
    const World& read = world;
    Entity nav = kNullEntity;
    for (Entity e : read.entities_with<NavMesh3D>())
        if (read.info(e).streamedProxy && read.info(e).name == kNavName && !read.pending_destroy(e)) nav = e;
    if (!cfg || !cfg->navigation || !room || room->pieces.empty() || !player_features().has(Feature::Physics3D)) {
        if (nav != kNullEntity) world.destroy(nav);
        return;
    }
    const Mat4 toWorld = world.world_matrix(origin) * Mat4::translate(Vec3{0, up, 0});
    Vec3 low{}, high{};
    bool first = true;
    for (const real_room::PiecePtr& p : room->pieces) {
        const float reach = length(real_room::extents(*p)) * 0.5f;
        for (int corner = 0; corner < 8; ++corner) {
            const Vec3 local =
                p->position + Vec3{corner & 1 ? reach : -reach, corner & 2 ? 0.0f : -0.5f, corner & 4 ? reach : -reach};
            const Vec3 at = toWorld.transform_point(local);
            if (first) low = high = at;
            first = false;
            low = {std::min(low.x, at.x), std::min(low.y, at.y), std::min(low.z, at.z)};
            high = {std::max(high.x, at.x), std::max(high.y, at.y), std::max(high.z, at.z)};
        }
    }
    // In steps of half a metre, so that a piece that moves a little does not ask for another bake.
    const auto step = [](float v) { return std::ceil(v * 2.0f) * 0.5f; };
    const Vec3 size{std::min(step(high.x - low.x), 200.0f), std::min(step(high.y - low.y + 2.0f), 50.0f),
                    std::min(step(high.z - low.z), 200.0f)};
    const Vec3 middle{step((low.x + high.x) * 0.5f), step((low.y + high.y) * 0.5f), step((low.z + high.z) * 0.5f)};
    if (nav == kNullEntity) {
        nav = world.create(kNavName, "room-nav");
        world.info(nav).streamedProxy = true;
        world.add<NavMesh3D>(nav);
    }
    const NavMesh3D* now = read.get<NavMesh3D>(nav);
    if (!(now->size == size)) world.get<NavMesh3D>(nav)->size = size;
    place(world, nav, middle, {});
}

}  // namespace

Entity room_piece_entity(const World& world, std::string_view piece) {
    for (Entity e : world.entities_with<RealPiece>())
        if (world.info(e).streamedProxy && !world.pending_destroy(e) && world.get<RealPiece>(e)->piece == piece)
            return e;
    return kNullEntity;
}

void update_room_entities(World& world, const real_room::RoomPtr& room, const xr::Tracking& tracking,
                          XrRoomMeshes& cache) {
    const World& read = world;
    if (!read.any<RealRoom>() && !read.any<RealPiece>()) return;
    const Entity origin = xr_active_origin(world);
    const RealRoom* settings = origin != kNullEntity ? read.get<RealRoom>(origin) : nullptr;
    const bool on = settings && settings->enabled && room;
    const RealRoom cfg = on ? *settings : RealRoom{};  // a copy: making entities may move the component

    std::map<std::string, Entity, std::less<>> there;
    std::vector<Entity> gone;
    for (Entity e : read.entities_with<RealPiece>()) {
        if (!read.info(e).streamedProxy || read.pending_destroy(e)) continue;
        const RealPiece& piece = *read.get<RealPiece>(e);
        const real_room::Piece* wanted = on ? room->find(piece.piece) : nullptr;
        if (!wanted || read.parent(e) != origin || piece.label != real_room::to_string(wanted->label) ||
            piece.made != made_of(cfg, wanted->label) || !there.emplace(piece.piece, e).second)
            gone.push_back(e);
    }
    for (Entity e : gone) destroy_piece(world, e, cache);

    const XROrigin* o = on ? read.get<XROrigin>(origin) : nullptr;
    const float up =
        o ? (o->space != XrSpace::Local && !tracking.floorOrigin ? o->heightWithoutFloor : 0.0f) + o->heightOffset
          : 0.0f;
    if (on) {
        bool warned = false;
        for (const real_room::PiecePtr& p : room->pieces) {
            const auto it = there.find(p->id);
            Entity e = it != there.end() ? it->second : kNullEntity;
            if (e == kNullEntity) {
                if (!warned) warn_unknown_labels(cfg);
                warned = true;
                e = make_piece(world, origin, cfg, *p);
            }
            if (starts_default(read.get<RealPiece>(e)->made)) keep_mesh(world, e, cfg, p, cache);
            if (read.get<RealPiece>(e)->version != static_cast<std::int32_t>(std::min<u32>(p->version, 0x7fffffffu))) {
                shape_piece(world, e, cfg, *p);
            }
            place(world, e, p->position + Vec3{0, up, 0}, normalize(p->orientation).to_euler_deg());
        }
    }
    // The NavMesh follows the pieces and the XROrigin they hang from: it is looked at every step while the game walks
    // on the room, and written (which bakes it again) only when its place or size differ.
    bool navThere = false;
    for (Entity e : read.entities_with<NavMesh3D>())
        navThere = navThere || (read.info(e).streamedProxy && read.info(e).name == kNavName);
    if (navThere || (on && cfg.navigation && !room->pieces.empty()))
        keep_nav(world, on ? &cfg : nullptr, origin, room, up);
}

}  // namespace fa
