#include "fa/platform/room.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>

#include "fa/core/strings.h"

namespace fa::real_room {

namespace {

constexpr std::array<std::string_view, std::size_t(Label::Count)> kLabels = {
    "unknown", "floor",  "ceiling", "wall", "table", "seat", "bed", "storage",
    "door",    "window", "screen",  "lamp", "plant", "art",  "mesh"};

bool good_id(std::string_view id) {
    if (id.empty() || id.size() > kMaxIdLength) return false;
    return std::all_of(id.begin(), id.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-' ||
               c == '.' || c == ':';
    });
}

bool finite(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }
bool within(Vec3 v, float limit) {
    return finite(v) && std::fabs(v.x) <= limit && std::fabs(v.y) <= limit && std::fabs(v.z) <= limit;
}

// To a step of 1/`per`, with no negative zero. Rounding a rounded number gives it again.
float to_step(float v, double per) {
    const float r = static_cast<float>(std::round(double(v) * per) / per);
    return r == 0.0f ? 0.0f : r;
}
Vec3 millimetres(Vec3 v) { return {to_step(v.x, 1000), to_step(v.y, 1000), to_step(v.z, 1000)}; }

Quat rounded(Quat q) {
    const float length2 = dot(q, q);
    if (std::fabs(length2 - 1.0f) > 1e-3f) q = normalize(q);
    return {to_step(q.x, 10000), to_step(q.y, 10000), to_step(q.z, 10000), to_step(q.w, 10000)};
}

// Makes one piece safe in place; false: there is nothing to keep of it.
bool clean(Piece& p) {
    if (!good_id(p.id) || !within(p.position, kMaxDistance)) return false;
    const Quat q = p.orientation;
    if (!std::isfinite(q.x) || !std::isfinite(q.y) || !std::isfinite(q.z) || !std::isfinite(q.w) || dot(q, q) < 0.25f ||
        dot(q, q) > 4.0f)
        return false;
    if (std::size_t(p.label) >= std::size_t(Label::Count)) p.label = Label::Unknown;
    p.position = millimetres(p.position);
    p.orientation = rounded(q);

    bool mesh = !p.indices.empty() && p.vertices.size() <= kMaxMeshVertices && p.vertices.size() >= 3 &&
                p.indices.size() % 3 == 0 && p.indices.size() / 3 <= kMaxMeshTriangles;
    for (const u32 i : p.indices) mesh = mesh && i < p.vertices.size();
    for (const Vec3& v : p.vertices) mesh = mesh && within(v, kMaxDistance);
    if (mesh) {
        for (Vec3& v : p.vertices) v = millimetres(v);
    } else {
        p.vertices.clear();
        p.indices.clear();
    }

    bool outline = p.polygon.size() >= 3;
    for (const Vec2& v : p.polygon) outline = outline && within({v.x, v.y, 0}, kMaxExtent);
    Vec2 low{}, high{};
    if (outline) {
        low = high = p.polygon.front();
        for (const Vec2& v : p.polygon) {
            low = {std::min(low.x, v.x), std::min(low.y, v.y)};
            high = {std::max(high.x, v.x), std::max(high.y, v.y)};
        }
    }
    if (!finite(p.size) || p.size.x < 0 || p.size.y < 0 || p.size.z < 0) return false;
    if (outline && (p.size.x <= 0 || p.size.z <= 0)) p.size = {high.x - low.x, p.size.y, high.y - low.y};
    if (!within(p.size, kMaxExtent)) return false;
    p.size = millimetres(p.size);
    if (mesh) {
        p.polygon.clear();
        return true;
    }
    if (p.size.x <= 0 || p.size.z <= 0) return false;
    if (!outline || p.polygon.size() > kMaxPolygonPoints) {
        const float x = p.size.x * 0.5f, z = p.size.z * 0.5f;
        p.polygon = {{-x, -z}, {x, -z}, {x, z}, {-x, z}};
    }
    for (Vec2& v : p.polygon) v = {to_step(v.x, 1000), to_step(v.y, 1000)};
    return true;
}

// Whether `next` differs from `before` by more than the noise of tracking.
bool moved(const Piece& before, const Piece& next) {
    constexpr float kMove = 0.01f, kGrow = 0.02f;
    constexpr float kCosHalfDegree = 0.999962f;
    if (before.label != next.label) return true;
    if (length(next.position - before.position) > kMove) return true;
    if (std::fabs(dot(normalize(before.orientation), normalize(next.orientation))) < kCosHalfDegree) return true;
    if (length(next.size - before.size) > kGrow) return true;
    if (before.polygon.size() != next.polygon.size() || before.vertices.size() != next.vertices.size() ||
        before.indices != next.indices)
        return true;
    for (std::size_t i = 0; i < next.polygon.size(); ++i)
        if (std::fabs(next.polygon[i].x - before.polygon[i].x) > kGrow ||
            std::fabs(next.polygon[i].y - before.polygon[i].y) > kGrow)
            return true;
    for (std::size_t i = 0; i < next.vertices.size(); ++i)
        if (length(next.vertices[i] - before.vertices[i]) > kGrow) return true;
    return false;
}

Json numbers(Vec3 v) { return Json::array({v.x, v.y, v.z}); }

// `count` numbers of a list, or the error that says what was wanted.
Result<void> read_numbers(const Json& value, float* out, std::size_t count, const std::string& at, const char* wanted) {
    bool good = value.is_array() && value.size() == count;
    for (std::size_t i = 0; good && i < count; ++i) {
        good = value[i].is_number();
        const double n = good ? value[i].get<double>() : 0.0;
        good = good && std::isfinite(n) && std::fabs(n) <= double(kMaxDistance);
        if (good) out[i] = static_cast<float>(n);
    }
    if (good) return {};
    return Error{at + " must be " + wanted, "numbers in metres or degrees, none beyond 1000"};
}

Result<Piece> piece_from_json(const Json& j, const std::string& at) {
    if (!j.is_object()) return Error{at + " must be an object", R"({"id": "table", "label": "table", ...})"};
    static const std::vector<std::string> kKeys = {"id",   "label",   "position", "rotation", "orientation",
                                                   "size", "polygon", "mesh",     "version"};
    for (auto it = j.begin(); it != j.end(); ++it)
        if (std::find(kKeys.begin(), kKeys.end(), it.key()) == kKeys.end())
            return Error{at + " has no '" + it.key().substr(0, 60) + "'", did_you_mean(it.key(), kKeys)};
    Piece p;
    const auto id = j.find("id");
    if (id == j.end() || !id->is_string() || !good_id(id->get_ref<const std::string&>()))
        return Error{at + "/id must be 1 to 64 letters, digits, '_', '-', '.' or ':'",
                     "the id is how the engine knows the piece again: \"table\", \"wall-north\""};
    p.id = id->get<std::string>();
    if (const auto it = j.find("label"); it != j.end()) {
        const std::string wanted = it->is_string() ? it->get<std::string>() : it->dump().substr(0, 40);
        if (!label_from_string(wanted, p.label))
            return Error{at + "/label: there is no label '" + wanted.substr(0, 60) + "'",
                         did_you_mean(wanted, label_names(), 20)};
    }
    float v[4] = {};
    const auto position = j.find("position");
    if (position == j.end()) return Error{at + " has no position", "\"position\": [x, y, z] in metres"};
    if (auto r = read_numbers(*position, v, 3, at + "/position", "[x, y, z]"); !r) return r.error();
    p.position = {v[0], v[1], v[2]};
    if (const auto it = j.find("rotation"); it != j.end()) {
        if (j.contains("orientation")) return Error{at + " has both rotation and orientation", "give one of the two"};
        if (auto r = read_numbers(*it, v, 3, at + "/rotation", "[pitch, yaw, roll] in degrees"); !r) return r.error();
        p.orientation = Quat::from_euler_deg({v[0], v[1], v[2]});
    }
    if (const auto it = j.find("orientation"); it != j.end()) {
        if (auto r = read_numbers(*it, v, 4, at + "/orientation", "[x, y, z, w]"); !r) return r.error();
        p.orientation = {v[0], v[1], v[2], v[3]};
        if (dot(p.orientation, p.orientation) < 0.25f || dot(p.orientation, p.orientation) > 4.0f)
            return Error{at + "/orientation is not a unit quaternion", "[0, 0, 0, 1] is no rotation"};
    }
    if (const auto it = j.find("size"); it != j.end()) {
        if (auto r = read_numbers(*it, v, 3, at + "/size", "[width, height, depth]"); !r) return r.error();
        p.size = {v[0], v[1], v[2]};
        if (!within(p.size, kMaxExtent) || p.size.x < 0 || p.size.y < 0 || p.size.z < 0)
            return Error{at + "/size must be between 0 and 200 metres", "[1.2, 0, 0.6] is a table top"};
    }
    if (const auto it = j.find("polygon"); it != j.end()) {
        if (!it->is_array() || it->size() < 3 || it->size() > kMaxPolygonPoints)
            return Error{at + "/polygon must be 3 to 256 points [x, z]", "[[-1,-1], [1,-1], [1,1], [-1,1]]"};
        for (std::size_t i = 0; i < it->size(); ++i) {
            if (auto r = read_numbers((*it)[i], v, 2, at + "/polygon/" + std::to_string(i), "[x, z]"); !r)
                return r.error();
            p.polygon.push_back({v[0], v[1]});
        }
    }
    if (const auto it = j.find("mesh"); it != j.end()) {
        const Error shape{at + "/mesh must be {\"vertices\": [x, y, z, ...], \"indices\": [...]}",
                          "three numbers per point and three indices per triangle, up to 65535 points"};
        if (!it->is_object() || it->size() != 2 || !it->contains("vertices") || !it->contains("indices")) return shape;
        const Json &vertices = (*it)["vertices"], &indices = (*it)["indices"];
        if (!vertices.is_array() || vertices.size() % 3 != 0 || vertices.size() < 9 ||
            vertices.size() > kMaxMeshVertices * 3 || !indices.is_array() || indices.size() % 3 != 0 ||
            indices.empty() || indices.size() > kMaxMeshTriangles * 3)
            return shape;
        p.vertices.resize(vertices.size() / 3);
        for (std::size_t i = 0; i < vertices.size(); ++i) {
            const double n = vertices[i].is_number() ? vertices[i].get<double>() : NAN;
            if (!std::isfinite(n) || std::fabs(n) > double(kMaxDistance)) return shape;
            Vec3& point = p.vertices[i / 3];
            (i % 3 == 0 ? point.x : i % 3 == 1 ? point.y : point.z) = static_cast<float>(n);
        }
        p.indices.reserve(indices.size());
        for (const Json& index : indices) {
            // (a command built in code may carry them signed)
            if (!index.is_number_integer() || index.get<std::int64_t>() < 0 ||
                index.get<std::uint64_t>() >= p.vertices.size())
                return shape;
            p.indices.push_back(static_cast<u32>(index.get<std::uint64_t>()));
        }
    }
    if (const auto it = j.find("version"); it != j.end()) {
        if (!it->is_number_unsigned()) return Error{at + "/version must be a whole number", "leave it out"};
        p.version = static_cast<u32>(std::min<std::uint64_t>(it->get<std::uint64_t>(), 0xffffffffu));
    } else {
        p.version = 0;  // not said
    }
    const std::string name = p.id;
    const u32 version = p.version;
    if (!clean(p))
        return Error{at + " ('" + name + "') has no size",
                     "give \"size\": [width, height, depth] with a width and a depth, a \"polygon\" or a \"mesh\""};
    p.version = version;
    return p;
}

const Piece* find_in(const std::vector<PiecePtr>& pieces, std::string_view id) {
    const auto it = std::lower_bound(pieces.begin(), pieces.end(), id,
                                     [](const PiecePtr& p, std::string_view wanted) { return p->id < wanted; });
    return it != pieces.end() && (*it)->id == id ? it->get() : nullptr;
}

Piece flat(const char* id, Label label, Vec3 position, Vec3 rotation, float width, float depth, float below = 0) {
    Piece p;
    p.id = id;
    p.label = label;
    p.position = position;
    p.orientation = Quat::from_euler_deg(rotation);
    p.size = {width, below, depth};
    return p;
}

// Floor, ceiling and four walls of a room `width` by `depth`, the player in the middle. -Z is north.
std::vector<Piece> shell(float width, float depth, float height) {
    const float x = width * 0.5f, z = depth * 0.5f, y = height * 0.5f;
    return {
        flat("floor", Label::Floor, {0, 0, 0}, {0, 0, 0}, width, depth),
        flat("ceiling", Label::Ceiling, {0, height, 0}, {180, 0, 0}, width, depth),
        flat("wall-north", Label::Wall, {0, y, -z}, {90, 0, 0}, width, height),
        flat("wall-south", Label::Wall, {0, y, z}, {90, 180, 0}, width, height),
        flat("wall-west", Label::Wall, {-x, y, 0}, {90, 90, 0}, depth, height),
        flat("wall-east", Label::Wall, {x, y, 0}, {90, -90, 0}, depth, height),
    };
}

}  // namespace

std::string_view to_string(Label label) {
    const auto i = std::size_t(label);
    return i < kLabels.size() ? kLabels[i] : kLabels[0];
}

bool label_from_string(std::string_view text, Label& out) {
    const auto it = std::find(kLabels.begin(), kLabels.end(), text);
    if (it == kLabels.end()) return false;
    out = Label(it - kLabels.begin());
    return true;
}

std::vector<std::string> label_names() { return {kLabels.begin(), kLabels.end()}; }

Vec3 extents(const Piece& p) {
    if (!p.mesh()) return p.size;
    Vec3 most{};
    for (const Vec3& v : p.vertices)
        most = {std::max(most.x, std::fabs(v.x)), std::max(most.y, std::fabs(v.y)), std::max(most.z, std::fabs(v.z))};
    return most * 2.0f;
}

const Piece* Room::find(std::string_view id) const { return find_in(pieces, id); }

std::vector<Piece> sanitize(std::vector<Piece> pieces) {
    std::erase_if(pieces, [](Piece& p) { return !clean(p); });
    std::stable_sort(pieces.begin(), pieces.end(), [](const Piece& a, const Piece& b) { return a.id < b.id; });
    pieces.erase(std::unique(pieces.begin(), pieces.end(), [](const Piece& a, const Piece& b) { return a.id == b.id; }),
                 pieces.end());
    if (pieces.size() > kMaxPieces) pieces.resize(kMaxPieces);
    std::size_t vertices = 0;
    for (Piece& p : pieces) {
        if (vertices + p.vertices.size() <= kMaxRoomVertices) {
            vertices += p.vertices.size();
            continue;
        }
        p.vertices.clear();
        p.indices.clear();
    }
    std::erase_if(pieces, [](const Piece& p) { return p.indices.empty() && p.polygon.empty(); });
    return pieces;
}

RoomPtr update(const RoomPtr& previous, std::vector<Piece> next) {
    next = sanitize(std::move(next));
    auto out = std::make_shared<Room>();
    out->pieces.reserve(next.size());
    bool same = previous && previous->pieces.size() == next.size();
    for (Piece& p : next) {
        PiecePtr before;
        if (previous) {
            const auto it = std::lower_bound(previous->pieces.begin(), previous->pieces.end(), p.id,
                                             [](const PiecePtr& a, const std::string& id) { return a->id < id; });
            if (it != previous->pieces.end() && (*it)->id == p.id) before = *it;
        }
        if (before && !moved(*before, p)) {
            out->pieces.push_back(std::move(before));
            continue;
        }
        same = false;
        p.version = before ? before->version + 1 : 1;
        out->pieces.push_back(std::make_shared<const Piece>(std::move(p)));
    }
    return same ? previous : out;
}

Json to_json(const Piece& p) {
    Json j = {{"id", p.id}, {"label", std::string(to_string(p.label))}, {"position", numbers(p.position)}};
    const Quat q = p.orientation;
    if (q.x != 0 || q.y != 0 || q.z != 0) j["orientation"] = Json::array({q.x, q.y, q.z, q.w});
    j["size"] = numbers(p.size);
    if (p.mesh()) {
        Json vertices = Json::array(), indices = Json::array();
        for (const Vec3& v : p.vertices) {
            vertices.push_back(v.x);
            vertices.push_back(v.y);
            vertices.push_back(v.z);
        }
        for (const u32 i : p.indices) indices.push_back(i);
        j["mesh"] = {{"vertices", std::move(vertices)}, {"indices", std::move(indices)}};
    } else {
        Json polygon = Json::array();
        for (const Vec2& v : p.polygon) polygon.push_back(Json::array({v.x, v.y}));
        j["polygon"] = std::move(polygon);
    }
    j["version"] = p.version;
    return j;
}

Json to_json(const Room& room) {
    Json pieces = Json::array();
    for (const PiecePtr& p : room.pieces) pieces.push_back(to_json(*p));
    return {{"pieces", std::move(pieces)}};
}

Result<std::vector<Piece>> pieces_from_json(const Json& list, const std::string& pointer) {
    if (!list.is_array() || list.size() > kMaxPieces)
        return Error{pointer + " must be a list of at most 256 pieces", R"([{"id": "floor", "label": "floor", ...}])"};
    std::vector<Piece> out;
    out.reserve(list.size());
    std::size_t vertices = 0;
    for (std::size_t i = 0; i < list.size(); ++i) {
        const std::string at = pointer + "/" + std::to_string(i);
        Result<Piece> p = piece_from_json(list[i], at);
        if (!p) return p.error();
        for (const Piece& before : out)
            if (before.id == p->id) return Error{at + "/id: '" + p->id + "' is twice in the list", "ids are unique"};
        vertices += p->vertices.size();
        if (vertices > kMaxRoomVertices)
            return Error{at + ": the meshes of the room have more than 262144 points together", "simplify them"};
        out.push_back(std::move(p).value());
    }
    return out;
}

Json delta_to_json(const RoomPtr& previous, const RoomPtr& next) {
    Json out = Json::object();
    if (previous == next) return out;
    if (!next) {
        out["gone"] = true;
        return out;
    }
    Json set = Json::array(), removed = Json::array();
    for (const PiecePtr& p : next->pieces) {
        const Piece* before = previous ? previous->find(p->id) : nullptr;
        if (before != p.get()) set.push_back(to_json(*p));
    }
    if (previous)
        for (const PiecePtr& p : previous->pieces)
            if (!next->find(p->id)) removed.push_back(p->id);
    if (!set.empty() || !previous) out["set"] = std::move(set);
    if (!removed.empty()) out["removed"] = std::move(removed);
    return out;
}

Result<RoomPtr> apply_delta(const RoomPtr& previous, const Json& delta, const std::string& pointer) {
    if (!delta.is_object()) return Error{pointer + " must be an object", R"({"set": [...], "removed": [...]})"};
    if (delta.empty()) return previous;
    static const std::vector<std::string> kKeys = {"set", "removed", "gone"};
    for (auto it = delta.begin(); it != delta.end(); ++it)
        if (std::find(kKeys.begin(), kKeys.end(), it.key()) == kKeys.end())
            return Error{pointer + " has no '" + it.key().substr(0, 60) + "'", did_you_mean(it.key(), kKeys)};
    if (const auto it = delta.find("gone"); it != delta.end() && it->is_boolean() && it->get<bool>()) return RoomPtr{};
    std::vector<PiecePtr> pieces = previous ? previous->pieces : std::vector<PiecePtr>{};
    if (const auto it = delta.find("removed"); it != delta.end()) {
        if (!it->is_array()) return Error{pointer + "/removed must be a list of ids", R"(["table"])"};
        for (const Json& id : *it) {
            if (!id.is_string()) return Error{pointer + "/removed must be a list of ids", R"(["table"])"};
            std::erase_if(pieces, [&](const PiecePtr& p) { return p->id == id.get_ref<const std::string&>(); });
        }
    }
    if (const auto it = delta.find("set"); it != delta.end()) {
        Result<std::vector<Piece>> set = pieces_from_json(*it, pointer + "/set");
        if (!set) return set.error();
        for (Piece& p : std::move(set).value()) {
            const auto at = std::lower_bound(pieces.begin(), pieces.end(), p.id,
                                             [](const PiecePtr& a, const std::string& id) { return a->id < id; });
            const bool known = at != pieces.end() && (*at)->id == p.id;
            if (p.version == 0) p.version = known ? (*at)->version + 1 : 1;
            auto made = std::make_shared<const Piece>(std::move(p));
            if (known)
                *at = std::move(made);
            else if (pieces.size() < kMaxPieces)
                pieces.insert(at, std::move(made));
        }
    }
    // The cap is the room's, whatever each change holds of it.
    std::size_t vertices = 0;
    for (const PiecePtr& p : pieces) vertices += p->vertices.size();
    if (vertices > kMaxRoomVertices)
        return Error{pointer + "/set: the meshes of the room would have more than 262144 points together",
                     "simplify them, or remove pieces first"};
    auto out = std::make_shared<Room>();
    out->pieces = std::move(pieces);
    return RoomPtr(std::move(out));
}

std::vector<std::string> preset_names() { return {"livingRoom", "office", "hall"}; }

RoomPtr preset(std::string_view name) {
    std::vector<Piece> pieces;
    const auto add = [&](std::initializer_list<Piece> more) { pieces.insert(pieces.end(), more); };
    if (name == "livingRoom") {
        pieces = shell(4.0f, 5.0f, 2.5f);
        add({flat("table", Label::Table, {0, 0.45f, -1.2f}, {0, 0, 0}, 1.0f, 0.6f, 0.45f),
             flat("sofa", Label::Seat, {0, 0.45f, 1.9f}, {0, 0, 0}, 1.8f, 0.8f, 0.45f),
             flat("shelf", Label::Storage, {-1.7f, 1.2f, -1.0f}, {0, 0, 0}, 0.5f, 1.4f, 1.2f),
             flat("door", Label::Door, {1.2f, 1.0f, -2.49f}, {90, 0, 0}, 0.9f, 2.0f),
             flat("window", Label::Window, {1.99f, 1.4f, 0.5f}, {90, -90, 0}, 1.4f, 1.0f)});
    } else if (name == "office") {
        pieces = shell(3.0f, 3.5f, 2.6f);
        add({flat("desk", Label::Table, {0, 0.74f, -1.2f}, {0, 0, 0}, 1.4f, 0.7f, 0.05f),
             flat("chair", Label::Seat, {0, 0.46f, -0.5f}, {0, 0, 0}, 0.5f, 0.5f, 0.46f),
             flat("screen", Label::Screen, {0, 1.05f, -1.45f}, {90, 0, 0}, 0.6f, 0.35f),
             flat("cabinet", Label::Storage, {-1.25f, 1.0f, 0.8f}, {0, 0, 0}, 0.5f, 0.8f, 1.0f),
             flat("door", Label::Door, {0.7f, 1.0f, 1.74f}, {90, 180, 0}, 0.9f, 2.0f),
             flat("window", Label::Window, {-1.49f, 1.4f, -0.4f}, {90, 90, 0}, 1.2f, 1.1f)});
    } else if (name == "hall") {
        pieces = shell(8.0f, 10.0f, 3.0f);
        add({flat("door-north", Label::Door, {0, 1.05f, -4.99f}, {90, 0, 0}, 1.6f, 2.1f),
             flat("door-south", Label::Door, {0, 1.05f, 4.99f}, {90, 180, 0}, 1.6f, 2.1f)});
    } else {
        return nullptr;
    }
    return update(nullptr, std::move(pieces));
}

std::vector<Change> changes(const RoomPtr& previous, const RoomPtr& next) {
    std::vector<Change> out;
    if (previous == next) return out;
    if (previous)
        for (const PiecePtr& p : previous->pieces)
            if (!next || !next->find(p->id)) out.push_back({Change::Kind::Removed, p->id, p->label});
    if (next)
        for (const PiecePtr& p : next->pieces) {
            const Piece* before = previous ? previous->find(p->id) : nullptr;
            if (before == p.get()) continue;
            out.push_back({before ? Change::Kind::Changed : Change::Kind::Added, p->id, p->label});
        }
    return out;
}

}  // namespace fa::real_room
