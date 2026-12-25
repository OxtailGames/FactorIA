// ARKit's planes, scanned meshes and light probes as the engine's room and light (xr_vision.h).
#include <algorithm>
#include <cmath>
#include <map>
#include <utility>

#include "xr/xr_vision.h"

namespace fa::xr::vision {
namespace {

// A plane's triangles past this are not walked: it keeps its rectangle.
constexpr std::size_t kMaxOutlineVertices = 4096, kMaxOutlineIndices = 3 * 8192;

bool finite(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

Vec3 column(const Mat4& m, int c) { return {m.at(c, 0), m.at(c, 1), m.at(c, 2)}; }

float signed_area(const std::vector<Vec2>& loop) {
    float twice = 0;
    for (std::size_t i = 0; i < loop.size(); ++i) twice += cross(loop[i], loop[(i + 1) % loop.size()]);
    return twice * 0.5f;
}

// The largest closed outline of the triangles, as points of `flat` (one per vertex): the edges only one triangle has.
// Vertices within a millimetre are one, since a mesh may repeat them per triangle.
std::vector<Vec2> outline(const std::vector<Vec2>& flat, const std::vector<u32>& indices) {
    std::vector<u32> welded(flat.size());
    std::map<std::pair<long, long>, u32> seen;
    for (std::size_t i = 0; i < flat.size(); ++i) {
        const std::pair<long, long> key{std::lround(flat[i].x * 1000.0f), std::lround(flat[i].y * 1000.0f)};
        welded[i] = seen.emplace(key, static_cast<u32>(i)).first->second;
    }
    std::map<std::pair<u32, u32>, int> uses;
    const auto edges = [&](const auto& visit) {
        for (std::size_t t = 0; t + 2 < indices.size(); t += 3) {
            if (indices[t] >= flat.size() || indices[t + 1] >= flat.size() || indices[t + 2] >= flat.size()) continue;
            const u32 corner[3] = {welded[indices[t]], welded[indices[t + 1]], welded[indices[t + 2]]};
            if (corner[0] == corner[1] || corner[1] == corner[2] || corner[2] == corner[0]) continue;
            for (int e = 0; e < 3; ++e) visit(corner[e], corner[(e + 1) % 3]);
        }
    };
    edges([&](u32 a, u32 b) { ++uses[{std::min(a, b), std::max(a, b)}]; });
    std::map<u32, u32> next;
    edges([&](u32 a, u32 b) {
        if (uses[{std::min(a, b), std::max(a, b)}] == 1) next[a] = b;
    });
    std::vector<Vec2> best;
    float most = 0;
    while (!next.empty()) {
        std::vector<Vec2> loop;
        const u32 start = next.begin()->first;
        u32 at = start;
        bool closed = false;
        while (true) {
            const auto it = next.find(at);
            if (it == next.end()) break;
            loop.push_back(flat[at]);
            at = it->second;
            next.erase(it);
            if (at == start) {
                closed = true;
                break;
            }
        }
        if (const float area = std::fabs(signed_area(loop)); closed && loop.size() >= 3 && area > most) {
            most = area;
            best = std::move(loop);
        }
    }
    return best;
}

}  // namespace

real_room::Piece plane_piece(const RawPlane& plane) {
    real_room::Piece piece;
    piece.id = plane.id;
    piece.label = plane.label;

    Vec3 centre = column(plane.anchorFromExtent, 3);
    const Vec3 width = column(plane.anchorFromExtent, 0), height = column(plane.anchorFromExtent, 1);
    // The normal the triangles face; the rectangle's z when there are none.
    Vec3 normal{};
    const std::size_t count = plane.vertices.size();
    const bool walk = count >= 3 && count <= kMaxOutlineVertices && plane.indices.size() >= 3 &&
                      plane.indices.size() <= kMaxOutlineIndices &&
                      std::all_of(plane.vertices.begin(), plane.vertices.end(), [](Vec3 v) { return finite(v); });
    if (walk)
        for (std::size_t t = 0; t + 2 < plane.indices.size(); t += 3) {
            const u32 a = plane.indices[t], b = plane.indices[t + 1], c = plane.indices[t + 2];
            if (a < count && b < count && c < count)
                normal += cross(plane.vertices[b] - plane.vertices[a], plane.vertices[c] - plane.vertices[a]);
        }
    if (!(length(normal) > 1e-8f)) normal = column(plane.anchorFromExtent, 2);
    if (!finite(normal) || !(length(normal) > 1e-8f)) normal = {0, 1, 0};
    normal = normalize(normal);
    // Floors and what stands on them face up, ceilings down, whatever the winding.
    const float rises = (plane.originFromAnchor.transform_point(normal) - plane.originFromAnchor.transform_point({}))
                            .y;
    using real_room::Label;
    const bool up = plane.label == Label::Floor || plane.label == Label::Table || plane.label == Label::Seat ||
                    plane.label == Label::Bed;
    if ((up && rises < 0) || (plane.label == Label::Ceiling && rises > 0)) normal = normal * -1.0f;

    Vec3 x = width - normal * dot(width, normal);
    if (!finite(x) || !(length(x) > 1e-5f)) x = cross(normal, std::fabs(normal.z) < 0.9f ? Vec3{0, 0, 1} : Vec3{1, 0, 0});
    x = normalize(x);
    const Vec3 z = cross(x, normal);
    const auto flat = [&](Vec3 v) { return Vec2{dot(v - centre, x), dot(v - centre, z)}; };

    std::vector<Vec2> polygon;
    if (walk) {
        std::vector<Vec2> points;
        points.reserve(count);
        for (const Vec3& v : plane.vertices) points.push_back(flat(v));
        polygon = outline(points, plane.indices);
    }
    if (polygon.size() < 3 || polygon.size() > real_room::kMaxPolygonPoints) {
        const Vec3 w = width * (plane.width * 0.5f), h = height * (plane.height * 0.5f);
        polygon = {flat(centre - w - h), flat(centre + w - h), flat(centre + w + h), flat(centre - w + h)};
    }
    // Counter-clockwise seen from the normal, which in local (x, z) is a negative area.
    if (signed_area(polygon) > 0) std::reverse(polygon.begin(), polygon.end());

    Vec2 low = polygon.front(), high = polygon.front();
    for (const Vec2& p : polygon) {
        low = {std::min(low.x, p.x), std::min(low.y, p.y)};
        high = {std::max(high.x, p.x), std::max(high.y, p.y)};
    }
    const Vec2 middle{(low.x + high.x) * 0.5f, (low.y + high.y) * 0.5f};
    for (Vec2& p : polygon) p = {p.x - middle.x, p.y - middle.y};
    centre += x * middle.x + z * middle.y;

    Mat4 basis = Mat4::identity();
    const Vec3 columns[3] = {x, normal, z};
    for (int c = 0; c < 3; ++c) {
        basis.m[c * 4] = columns[c].x;
        basis.m[c * 4 + 1] = columns[c].y;
        basis.m[c * 4 + 2] = columns[c].z;
    }
    piece.position = plane.originFromAnchor.transform_point(centre);
    piece.orientation = rotation_of(plane.originFromAnchor * basis);
    piece.size = {high.x - low.x, 0.0f, high.y - low.y};
    piece.polygon = std::move(polygon);
    return piece;
}

real_room::Piece mesh_piece(RawMesh mesh) {
    real_room::Piece piece;
    piece.id = std::move(mesh.id);
    piece.label = real_room::Label::Mesh;
    piece.position = column(mesh.originFromAnchor, 3);
    piece.orientation = rotation_of(mesh.originFromAnchor);
    piece.vertices = std::move(mesh.vertices);
    piece.indices = std::move(mesh.indices);
    return piece;
}

void RoomStore::put(real_room::Piece piece) {
    std::lock_guard lock(mutex_);
    seen_ = dirty_ = true;
    const auto it = pieces_.find(piece.id);
    if (it != pieces_.end()) {
        it->second = std::move(piece);
    } else if (pieces_.size() < kMaxStored) {
        std::string id = piece.id;
        pieces_.emplace(std::move(id), std::move(piece));
    }
}

void RoomStore::remove(const std::string& id) {
    std::lock_guard lock(mutex_);
    dirty_ = pieces_.erase(id) > 0 || dirty_;
}

void RoomStore::looked() {
    std::lock_guard lock(mutex_);
    dirty_ = dirty_ || !seen_;
    seen_ = true;
}

void RoomStore::clear() {
    std::lock_guard lock(mutex_);
    pieces_.clear();
    published_ = source_ = moved_ = nullptr;
    dirty_ = seen_ = false;
}

void RoomStore::publish() {
    std::vector<real_room::Piece> pieces;
    real_room::RoomPtr previous;
    {
        std::lock_guard lock(mutex_);
        if (!dirty_) return;
        dirty_ = false;
        previous = published_;
        pieces.reserve(pieces_.size());
        for (const auto& [id, piece] : pieces_) pieces.push_back(piece);
    }
    // Outside the lock: the game thread never waits for the sorting and rounding of a scanned room.
    real_room::RoomPtr next = real_room::update(previous, std::move(pieces));
    std::lock_guard lock(mutex_);
    published_ = std::move(next);
}

real_room::RoomPtr RoomStore::room(Vec3 centre) const {
    std::lock_guard lock(mutex_);
    if (!published_ || (centre.x == 0 && centre.y == 0 && centre.z == 0)) return published_;
    if (source_ != published_ || !(movedBy_ == centre)) {
        auto moved = std::make_shared<real_room::Room>(*published_);
        for (real_room::PiecePtr& p : moved->pieces) {
            auto piece = std::make_shared<real_room::Piece>(*p);
            piece->position = piece->position - centre;
            p = std::move(piece);
        }
        source_ = published_;
        movedBy_ = centre;
        moved_ = std::move(moved);
    }
    return moved_;
}

real_light::Estimate light_from_cube(int side, const std::vector<float>& rgba, const Quat& orientation) {
    real_light::Estimate out;
    if (side < 1 || side > kMaxCubeSide) return out;
    const auto n = static_cast<std::size_t>(side);
    if (rgba.size() != n * n * 6 * 4) return out;

    struct Texel {
        Vec3 direction, color;
        float weight;  // its solid angle
    };
    std::vector<Texel> texels;
    texels.reserve(n * n * 6);
    Vec3 sum{};
    float all = 0, brightness = 0;
    for (int face = 0; face < 6; ++face)
        for (std::size_t row = 0; row < n; ++row)
            for (std::size_t col = 0; col < n; ++col) {
                const float u = (static_cast<float>(col) + 0.5f) / static_cast<float>(side) * 2.0f - 1.0f;
                const float v = (static_cast<float>(row) + 0.5f) / static_cast<float>(side) * 2.0f - 1.0f;
                Vec3 to;
                switch (face) {
                    case 0: to = {1, -v, -u}; break;
                    case 1: to = {-1, -v, u}; break;
                    case 2: to = {u, 1, v}; break;
                    case 3: to = {u, -1, -v}; break;
                    case 4: to = {u, -v, 1}; break;
                    default: to = {-u, -v, -1}; break;
                }
                const float squared = 1.0f + u * u + v * v;
                const float weight = 4.0f / (static_cast<float>(n * n) * squared * std::sqrt(squared));
                const float* p = rgba.data() + ((static_cast<std::size_t>(face) * n + row) * n + col) * 4;
                // Linear Display P3 to linear sRGB, the same white.
                const Vec3 color = real_light::clamped({1.2249f * p[0] - 0.2247f * p[1],
                                                        -0.0421f * p[0] + 1.0421f * p[1],
                                                        -0.0196f * p[0] - 0.0786f * p[1] + 1.0979f * p[2]},
                                                       1000.0f);
                texels.push_back({normalize(to), color, weight});
                sum += color * weight;
                all += weight;
                brightness += (color.x + color.y + color.z) * weight;
            }
    out.valid = true;
    out.ambient = real_light::clamped(sum * (1.0f / all));
    // What is more than twice the average brightness is a light of its own.
    const float threshold = 2.0f * brightness / all;
    Vec3 toward{}, excess{};
    float energy = 0;
    for (const Texel& t : texels) {
        const float bright = t.color.x + t.color.y + t.color.z;
        if (!(bright > threshold)) continue;
        const float over = (bright - threshold) / bright;
        excess += t.color * (over * t.weight);
        toward += t.direction * ((bright - threshold) * t.weight);
        energy += (bright - threshold) * t.weight;
    }
    if (energy > 0.02f * brightness && length(toward) > 0.5f * energy) {
        out.hasMain = true;
        out.toMain = normalize(normalize(orientation).rotate(normalize(toward)));
        // Irradiance over pi, the strength of the engine's directional lights.
        out.mainColor = real_light::clamped(excess * (1.0f / 3.14159265f));
    }
    return out;
}

}  // namespace fa::xr::vision
