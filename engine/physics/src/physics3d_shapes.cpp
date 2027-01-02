// Capsule, convex-hull and triangle-mesh colliders of Physics3D: contacts through the convex cores of shape3d.h, the
// triangle mid-phase, ray casts and the shared mesh data. Box and sphere keep their own exact code in physics3d.cpp.
#include <algorithm>
#include <bit>
#include <optional>
#include <cmath>
#include <new>
#include <string_view>
#include <unordered_set>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/profiler.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_cluster_model.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/mesh_geometry.h"
#include "physics_internal.h"

namespace fa::detail {

namespace {
constexpr float kManifoldGap = 0.003f;  // manifold points this far above the surface still count (m)
constexpr float kProbeLift = 0.2f;      // mesh manifolds probe the surface from this far above each candidate point (m)
constexpr float kLowBand = 0.05f;       // ...for candidates this close to the lowest one (m)

Vec3 core_centre(const Core& c) {
    return c.kind == Core::Segment ? (c.a + c.b) * 0.5f : (c.kind == Core::Triangle ? (c.a + c.b + c.c) / 3.0f : c.a);
}

// A shape key is "M:" or "H:" + the mesh; a procedural mesh adds "@<version>" ("M:mesh:3@7"). A model path may hold an '@'
// itself ("M:models/hero@2x.glb"), so the key is procedural when the part between the prefix and the first '@' is a mesh id.
bool is_procedural_shape_key(std::string_view key) {
    const std::size_t at = key.find('@');
    return at != std::string_view::npos && at >= 2 && MeshStore::is_id(key.substr(2, at - 2));
}
}  // namespace

float Physics3D::bound_radius(const Body& b) {
    switch (b.kind) {
        case Body::Kind::Sphere: return b.radius;
        case Body::Kind::Capsule: return b.segHalf + b.radius;
        case Body::Kind::Box: return length(b.half);
        default: return length(b.lcenter) + length(b.half);
    }
}

float Physics3D::min_half_extent(const Body& b) {
    switch (b.kind) {
        case Body::Kind::Sphere:
        case Body::Kind::Capsule: return b.radius;
        default: return std::min({b.half.x, b.half.y, b.half.z});
    }
}

// Axis-aligned bounds of a shape in world space (sweep broad phase, mid-phase queries).
void Physics3D::aabb(const Body& b, Vec3& lo, Vec3& hi) {
    Vec3 centre = b.center, e;
    switch (b.kind) {
        case Body::Kind::Sphere: e = Vec3{b.radius}; break;
        case Body::Kind::Capsule:
            e = Vec3{std::fabs(b.ax[1].x), std::fabs(b.ax[1].y), std::fabs(b.ax[1].z)} * b.segHalf + Vec3{b.radius};
            break;
        default:
            if (b.kind != Body::Kind::Box) centre = b.center + frame_to_world(b.ax, b.lcenter);
            e = {std::fabs(b.ax[0].x) * b.half.x + std::fabs(b.ax[1].x) * b.half.y + std::fabs(b.ax[2].x) * b.half.z,
                 std::fabs(b.ax[0].y) * b.half.x + std::fabs(b.ax[1].y) * b.half.y + std::fabs(b.ax[2].y) * b.half.z,
                 std::fabs(b.ax[0].z) * b.half.x + std::fabs(b.ax[1].z) * b.half.y + std::fabs(b.ax[2].z) * b.half.z};
            break;
    }
    lo = centre - e;
    hi = centre + e;
}

Core Physics3D::core_of(const Body& b) {
    Core c;
    c.a = b.center;
    switch (b.kind) {
        case Body::Kind::Sphere:
            c.kind = Core::Point;
            c.radius = b.radius;
            break;
        case Body::Kind::Capsule:
            c.kind = Core::Segment;
            c.a = b.center - b.ax[1] * b.segHalf;
            c.b = b.center + b.ax[1] * b.segHalf;
            c.radius = b.radius;
            break;
        case Body::Kind::Box:
            c.kind = Core::Box;
            c.half = b.half;
            for (int i = 0; i < 3; ++i) c.ax[i] = b.ax[i];
            break;
        default:  // convex (a mesh never becomes a core: its triangles do)
            c.kind = Core::Hull;
            c.verts = b.data ? b.data->hull.data() : nullptr;
            c.count = b.data ? int(b.data->hull.size()) : 0;
            c.scale = b.gscale;
            for (int i = 0; i < 3; ++i) c.ax[i] = b.ax[i];
            break;
    }
    return c;
}

// Contact between two convex shapes (core + radius); normal from A to B.
Physics3D::Contact Physics3D::core_contact(const Core& A, const Core& B, float margin) {
    Contact c;
    const float rr = A.radius + B.radius;
    const GjkResult g = gjk(A, B);
    if (!g.overlap) {
        if (!(g.dist < rr + margin) || g.dist < 1e-9f) return c;
        const Vec3 n = (g.pb - g.pa) / g.dist;
        c.normal = n;
        c.depth = rr - g.dist;
        c.point = (g.pa + n * A.radius + g.pb - n * B.radius) * 0.5f;
        c.hit = true;
        return c;
    }
    const EpaResult e = epa(A, B, g);  // the cores themselves overlap: deep penetration
    if (!e.ok) return c;
    c.normal = e.normal;
    c.depth = e.depth + rr;
    c.point = (e.pa + e.pb) * 0.5f;
    c.hit = true;
    return c;
}

// One triangle (a flat core) against a convex shape; normal from the triangle to the shape.
Physics3D::Contact Physics3D::tri_contact(const Core& T, const Core& X, float margin) {
    Contact c;
    const GjkResult g = gjk(T, X);
    if (!g.overlap) {
        if (!(g.dist < X.radius + margin) || g.dist < 1e-9f) return c;
        c.normal = (g.pb - g.pa) / g.dist;
        c.depth = X.radius - g.dist;
        c.point = g.pa;
        c.hit = true;
        return c;
    }
    // The shape's core crosses the triangle: a flat triangle has no inside for EPA, so push out along its plane normal
    // (towards the side the shape's centre is on) by the shape's deepest point.
    Vec3 nt = normalize(cross(T.b - T.a, T.c - T.a));
    if (length_sq(nt) < 0.5f) return c;
    if (dot(core_centre(X) - T.a, nt) < 0.0f) nt = -nt;
    const Vec3 p = core_support(X, -nt) - nt * X.radius;
    c.normal = nt;
    c.depth = dot(T.a - p, nt);
    c.point = p;
    c.hit = c.depth > -margin;
    return c;
}

// A convex shape against a triangle mesh (static): the deepest contact over the triangles near it, found through the BVH.
// manifold: a box or hull resting on the mesh gets one contact point per low corner (ray-probed down onto the surface), a
// capsule lying flat gets one per end (see add_capsule_points), so a rigid body rests on a ramp instead of rocking.
Physics3D::Contact Physics3D::mesh_contact(const Body& mesh, const Body& other, float margin, bool manifold) {
    Contact best;
    if (!mesh.data) return best;
    const ShapeData& d = *mesh.data;
    const Core X = core_of(other);
    Vec3 lo, hi;
    aabb(other, lo, hi);
    lo -= Vec3{margin};
    hi += Vec3{margin};
    Vec3 mlo{1e30f, 1e30f, 1e30f}, mhi{-1e30f, -1e30f, -1e30f};
    for (int i = 0; i < 8; ++i) {
        const Vec3 corner{(i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z};
        const Vec3 l = world_to_frame(mesh.ax, corner - mesh.center) / mesh.gscale;
        mlo = min(mlo, l);
        mhi = max(mhi, l);
    }
    auto world = [&](Vec3 v) { return mesh.center + frame_to_world(mesh.ax, v * mesh.gscale); };
    d.for_each_part([&](const ShapeData& part) {
        part.query(mlo, mhi, [&](std::uint32_t tri) {
            Core T;
            T.kind = Core::Triangle;
            T.a = world(part.tri_vertex(tri, 0));
            T.b = world(part.tri_vertex(tri, 1));
            T.c = world(part.tri_vertex(tri, 2));
            const Contact c = tri_contact(T, X, margin);
            if (c.hit && (!best.hit || c.depth > best.depth + 1e-7f)) best = c;
        });
    });
    if (!best.hit || !manifold || (other.kind != Body::Kind::Box && other.kind != Body::Kind::Convex)) return best;
    // Candidate points: the box corners / hull vertices nearest the surface (lowest along the contact normal).
    const Vec3 n = best.normal;  // mesh -> other
    std::vector<Vec3> cand;
    if (other.kind == Body::Kind::Box) {
        for (int i = 0; i < 8; ++i)
            cand.push_back(other.center + other.ax[0] * ((i & 1) ? other.half.x : -other.half.x) +
                           other.ax[1] * ((i & 2) ? other.half.y : -other.half.y) +
                           other.ax[2] * ((i & 4) ? other.half.z : -other.half.z));
    } else {
        for (const Vec3& v : other.data->hull)
            cand.push_back(other.center + frame_to_world(other.ax, v * other.gscale));
    }
    float lowest = 1e30f;
    for (const Vec3& p : cand) lowest = std::min(lowest, dot(p, n));
    std::vector<std::pair<float, std::size_t>> low;
    for (std::size_t i = 0; i < cand.size(); ++i)
        if (dot(cand[i], n) <= lowest + kLowBand) low.push_back({dot(cand[i], n), i});
    std::sort(low.begin(), low.end());
    constexpr int kCap = 16;  // a hull with many vertices in the low band: the first (lowest) 16 are candidates
    Vec3 pts[kCap];
    float depths[kCap];
    std::uint32_t ids[kCap];
    int count = 0;
    Contact m = best;
    for (const auto& [h, idx] : low) {
        if (count >= kCap) break;
        const Vec3 p = cand[idx];
        const Vec3 org = world_to_frame(mesh.ax, p + n * kProbeLift - mesh.center) / mesh.gscale;
        const Vec3 dir = world_to_frame(mesh.ax, -n) / mesh.gscale;
        float t = 0.0f;
        std::uint32_t tri = 0;
        Vec3 nl;
        if (!ray_triangles(d, org, dir, kProbeLift + kLowBand, t, tri, nl)) continue;
        const Vec3 nw = normalize(frame_to_world(mesh.ax, nl / mesh.gscale));
        if (dot(nw, n) < 0.8f) continue;  // a wall or a steep neighbour: not part of this face contact
        const float depth = kProbeLift - t;
        if (depth < -kManifoldGap) continue;
        pts[count] = p + n * (depth * 0.5f);
        depths[count] = depth;
        ids[count] = mix_id(0x3E5Cu, std::uint32_t(idx));  // the corner (or hull vertex) of the shape that touches
        ++count;
    }
    if (count > 0) {
        reduce_manifold(m, pts, depths, ids, count);
        return m;
    }
    return best;
}

// A capsule lying flat on a surface touches it along its whole straight part: add the contact points of both end spheres
// (probed as spheres against the other shape) so a rigid capsule does not pivot about one point.
void Physics3D::add_capsule_points(const Body& a, const Body& b, Contact& c) {
    const Body* cap = b.kind == Body::Kind::Capsule ? &b : (a.kind == Body::Kind::Capsule ? &a : nullptr);
    if (!cap || cap->segHalf < 1e-4f) return;
    const bool capIsB = cap == &b;
    const Body& other = capIsB ? a : b;
    const Vec3 u = cap->ax[1];
    if (std::fabs(dot(u, c.normal)) > 0.3f) return;
    Body probe;
    probe.kind = Body::Kind::Sphere;
    probe.hasShape = true;
    probe.enabled = true;
    probe.radius = cap->radius;
    Contact q[2];
    for (int s = 0; s < 2; ++s) {
        probe.center = cap->center + u * (s ? cap->segHalf : -cap->segHalf);
        q[s] = capIsB ? collide(other, probe, kManifoldGap) : collide(probe, other, kManifoldGap);
        if (!q[s].hit || dot(q[s].normal, c.normal) < 0.7f || q[s].depth < -kManifoldGap) return;
    }
    c.n = 2;
    c.point = {};
    for (int s = 0; s < 2; ++s) {
        c.pts[s] = q[s].point;
        c.depths[s] = q[s].depth;
        c.ids[s] = mix_id(0xCA95u, std::uint32_t(s));  // the end of the capsule: the same one every step
        c.point += q[s].point * 0.5f;
    }
}

// Contact for any pair with a capsule, convex hull or mesh; normal from a to b, depth > 0 penetrating.
Physics3D::Contact Physics3D::collide_general(const Body& a, const Body& b, float margin, bool manifold) {
    Contact none;
    const bool aStatic = a.kind == Body::Kind::Mesh || a.kind == Body::Kind::Heightfield;
    const bool bStatic = b.kind == Body::Kind::Mesh || b.kind == Body::Kind::Heightfield;
    if (aStatic && bStatic) return none;  // two static surfaces never collide with each other
    Vec3 alo, ahi, blo, bhi;
    aabb(a, alo, ahi);
    aabb(b, blo, bhi);
    if (alo.x > bhi.x + margin || ahi.x < blo.x - margin || alo.y > bhi.y + margin || ahi.y < blo.y - margin ||
        alo.z > bhi.z + margin || ahi.z < blo.z - margin)
        return none;
    Contact c;
    if (a.kind == Body::Kind::Mesh) {
        c = mesh_contact(a, b, margin, manifold);
    } else if (b.kind == Body::Kind::Mesh) {
        c = mesh_contact(b, a, margin, manifold);
        c.normal = -c.normal;
    } else if (a.kind == Body::Kind::Heightfield) {
        c = heightfield_contact(a, b, margin, manifold);
    } else if (b.kind == Body::Kind::Heightfield) {
        c = heightfield_contact(b, a, margin, manifold);
        c.normal = -c.normal;
    } else {
        c = core_contact(core_of(a), core_of(b), margin);
    }
    if (c.hit && manifold && c.n == 0) add_capsule_points(a, b, c);
    return c;
}

// Sphere tracing against a convex core: advance by the gap to the shape (it cannot be hit sooner), bisect if a minimum step
// jumped inside. Grazing hits at under ~3 degrees may be missed.
static bool ray_core(const Core& core, Vec3 origin, Vec3 d, float maxT, float& tOut, Vec3& normal) {
    Core pt;
    pt.kind = Core::Point;
    GjkResult g;
    auto gap_at = [&](float t) {
        pt.a = origin + d * t;
        g = gjk(pt, core);
        return g.overlap ? -1.0f : g.dist - core.radius;
    };
    if (gap_at(0.0f) <= 0.0f) return false;  // the origin is inside: skipped, like the other shapes
    float t = 0.0f, prev = 0.0f;
    for (int it = 0; it < 256; ++it) {
        const float gap = gap_at(t);
        if (gap <= 1e-4f) {
            if (gap < 0.0f) {  // stepped inside: the surface lies between prev (outside) and t
                float lo = prev, hi = t;
                for (int k = 0; k < 40; ++k) {
                    const float mid = 0.5f * (lo + hi);
                    if (gap_at(mid) < 0.0f)
                        hi = mid;
                    else
                        lo = mid;
                }
                t = lo;
                gap_at(t);
            }
            const Vec3 n = g.overlap ? Vec3{} : normalize(g.pa - g.pb);
            normal = length_sq(n) > 0.5f ? n : -d;
            tOut = t;
            return true;
        }
        if (t >= maxT) return false;
        prev = t;
        t = std::min(t + std::max(gap, 5e-4f), maxT);
    }
    return false;
}

// Ray against a capsule, convex hull, mesh or heightfield (dir unit). Skips shapes that contain the origin; for a mesh or
// a heightfield, the first triangle hit (either side) with the normal facing the ray.
bool Physics3D::ray_body(const Body& b, Vec3 origin, Vec3 dir, float maxT, float& t, Vec3& normal) {
    if (b.kind == Body::Kind::Mesh) {
        if (!b.data) return false;
        const Vec3 org = world_to_frame(b.ax, origin - b.center) / b.gscale;
        const Vec3 d = world_to_frame(b.ax, dir) / b.gscale;  // not unit: t stays in world meters
        std::uint32_t tri = 0;
        Vec3 nl;
        if (!ray_triangles(*b.data, org, d, maxT, t, tri, nl)) return false;
        normal = normalize(frame_to_world(b.ax, nl / b.gscale));
        if (dot(normal, dir) > 0.0f) normal = -normal;
        return true;
    }
    if (b.kind == Body::Kind::Heightfield) {
        if (!b.hf) return false;
        const Vec3 org = world_to_frame(b.ax, origin - b.center) / b.gscale;
        const Vec3 d = world_to_frame(b.ax, dir) / b.gscale;  // not unit: t stays in world meters
        Vec3 nl;
        if (!ray_heightfield(*b.hf, org, d, maxT, t, nl)) return false;
        normal = normalize(frame_to_world(b.ax, nl / b.gscale));
        if (dot(normal, dir) > 0.0f) normal = -normal;
        return true;
    }
    return ray_core(core_of(b), origin, dir, maxT, t, normal);
}

// A procedural mesh ("mesh:N", fa/scene/mesh_store.h) is cached under its id and version, so an update builds a new shape and
// the bodies using the mesh pick it up; prune_procedural_shapes() drops the ones nobody can ask for any more.
std::shared_ptr<const ShapeData> Physics3D::shape_data(World& world, const std::string& mesh, bool bvh, float meshError,
                                                       std::string& problem, const MeshRenderer* displaced) {
    if (shapesLimitsGen_ != world.import_limits_generation()) {
        // The project's importLimits changed: the shapes read from a file were made under the old ones (a procedural mesh does not depend
        // on them), so they are made again, and a model over the new limits is refused.
        std::erase_if(shapes_, [](const auto& kv) { return !is_procedural_shape_key(kv.first); });
        shapesLimitsGen_ = world.import_limits_generation();
    }
    // Collider3D.displaced: the geometry the MeshRenderer draws with its displacement map (M129.5a), when it has one.
    std::optional<displacement::Settings> relief;
    if (displaced) relief = displacement::settings_of(*displaced);
    if (relief && !mesh.empty() && mesh_key(mesh) != relief->mesh) {
        if (otherMeshReliefs_.insert(mesh + "\n" + relief->mesh).second)
            FA_WARN("physics",
                    "Collider3D.displaced: the collider's mesh '{}' is not the MeshRenderer's '{}', so it collides "
                    "with '{}' without a relief. Leave Collider3D.mesh empty, or give both the same mesh.",
                    mesh, relief->mesh, mesh);
        relief.reset();
    }
    if (relief) {
        std::string key = std::string(bvh ? "M:" : "H:") + relief_name(*relief);
        if (meshError > 0.0f) key += "!" + std::to_string(std::bit_cast<std::uint32_t>(meshError));
        if (auto it = shapes_.find(key); it != shapes_.end()) return it->second;
        if (displaced->material.empty() || !displacement::material_moves_vertices(fs::normalize(displaced->material))) {
            displacement::Options options;
            options.limits = world.import_limits();
            options.maxTriangles = world.displacement_triangles();
            const double start = Profiler::now_ms();
            std::shared_ptr<ShapeData> data;
            std::string error, hint;
            try {
                const auto made = displacement::geometry(*relief, meshError > 0.0f ? meshError : 0.0f, options,
                                                         world.exported_game());
                if (made) {
                    data = make_shape_data(made.value(), !bvh, bvh);
                } else {
                    error = made.error().message;
                    hint = made.error().hint;
                }
            } catch (const std::bad_alloc&) {
                error = "there is not enough memory for the shape of the relief.";
                hint = "Set a larger MeshRenderer.displacementError or Collider3D.meshError.";
            }
            if (data) {
                shapes_[key] = data;
                // A shape that arrives when a job ends would make the simulation depend on it: the step waits.
                if (stepped_ && !warnedReliefStep_) {
                    warnedReliefStep_ = true;
                    FA_WARN("physics",
                            "Collider3D.displaced: the shape of '{}' was made inside a physics step, which waited "
                            "{:.0f} ms for it. Have the entity in the scene when it loads, or run "
                            "assets.bake_displacement before.",
                            relief->mesh, Profiler::now_ms() - start);
                }
                return data;
            }
            FA_WARN("physics", "Collider3D.displaced: '{}' collides without its relief: {} {}", relief->mesh, error,
                    hint);
        }
        // Kept under the displaced name, so a failure is tried and said once.
        auto plain = shape_data(world, relief->mesh, bvh, meshError, problem);
        if (plain) {
            // A scale that changes while the map is broken would pile these up.
            constexpr std::size_t kFlatReliefs = 64;
            if (flatReliefs_.size() >= kFlatReliefs) {
                for (const std::string& old : flatReliefs_) shapes_.erase(old);
                flatReliefs_.clear();
            }
            flatReliefs_.insert(key);
            shapes_[key] = std::const_pointer_cast<ShapeData>(plain);
        }
        return plain;
    }
    std::string key = std::string(bvh ? "M:" : "H:") + mesh_key(mesh);
    const bool coarse = meshError > 0.0f;  // false for a NaN
    std::shared_ptr<const MeshGeometry> geometry;
    const auto unused = [&](std::string_view why, std::string_view fix) {
        FA_WARN("physics", "Collider3D.meshError is not used and '{}' collides with its source mesh: {} {}", mesh, why,
                fix);
    };
    if (MeshStore::is_id(mesh)) {
        auto entry = world.meshes().get(mesh);
        if (!entry) {
            problem = entry.error().to_string();
            return nullptr;
        }
        key += "@" + std::to_string((*entry)->version);
        if (auto it = shapes_.find(key); it != shapes_.end()) return it->second;
        if (coarse) unused("a procedural mesh has no mesh clusters.", "Leave meshError at 0.");
        geometry = world.meshes().geometry(mesh);
    } else {
        if (coarse) key += "!" + std::to_string(std::bit_cast<std::uint32_t>(meshError));
        if (auto it = shapes_.find(key); it != shapes_.end()) return it->second;
        if (coarse) {
            if (auto cut = clusters::cluster_geometry(mesh, meshError, world.import_limits(), world.exported_game());
                cut)
                geometry = cut.value();
            else
                unused(cut.error().message + ".", cut.error().hint);
        }
        if (!geometry) {
            auto loaded = load_mesh_geometry(mesh, world.import_limits());
            if (!loaded) {
                problem = loaded.error().to_string();
                return nullptr;
            }
            geometry = loaded.value();
        }
    }
    auto data = make_shape_data(geometry, !bvh, bvh);
    shapes_[key] = data;
    return data;
}

const std::string& Physics3D::relief_name(const displacement::Settings& s) {
    std::string fields = s.mesh + '\n' + s.map + '\n' + std::to_string(s.channel);
    for (const float value : {s.scale, s.middle, s.error, s.uvScaleX, s.uvScaleY})
        fields += ',' + std::to_string(std::bit_cast<std::uint32_t>(value));
    if (const auto found = reliefNames_.find(fields); found != reliefNames_.end()) return found->second.name;
    // A value that changes all the time: the names nothing is kept for go.
    constexpr std::size_t kNames = 1024;
    if (reliefNames_.size() >= kNames) {
        std::erase_if(reliefNames_, [&](const auto& kv) {
            return std::none_of(shapes_.begin(), shapes_.end(), [&](const auto& shape) {
                return shape.first.find(kv.second.name) != std::string::npos;
            });
        });
    }
    return reliefNames_.emplace(std::move(fields), ReliefName{displacement::name_of(s), s.mesh, s.map})
        .first->second.name;
}

void Physics3D::forget_reliefs(const std::string& path) {
    ++reliefReloads_[fs::normalize(path)];  // a displaced terrain's collider asks its files again
    ++reliefReloadCount_;
    for (const auto& [fields, relief] : reliefNames_) {
        if (relief.mesh != path && relief.map != path) continue;
        const auto made_of_it = [&](const std::string& key) { return key.find(relief.name) != std::string::npos; };
        std::erase_if(shapes_, [&](const auto& kv) { return made_of_it(kv.first); });
        std::erase_if(flatReliefs_, made_of_it);
        std::erase_if(idleReliefs_, [&](const auto& kv) { return made_of_it(kv.first); });
    }
}

void Physics3D::prune_procedural_shapes(const World& world) {
    // By the bodies, not by use_count(): a snapshot holds the shapes too. Gathered only if there is a relief to ask about.
    std::optional<std::unordered_set<const ShapeData*>> worn;
    const auto is_worn = [&](const ShapeData* shape) {
        if (!worn) {
            worn.emplace();
            for (const Body& b : bodies_)
                if (b.data) worn->insert(b.data.get());
        }
        return worn->contains(shape);
    };
    for (auto it = shapes_.begin(); it != shapes_.end();) {
        const std::string& key = it->first;  // "M:mesh:3@7"
        const std::size_t at = key.find('@');
        bool keep = true;
        if (is_procedural_shape_key(key)) {
            const MeshStore::Entry* e = world.meshes().find(key.substr(2, at - 2));
            keep = e && std::to_string(e->version) == key.substr(at + 1);
        }
        // A relief nobody has collided with for ten seconds (a displacementScale that changed) goes too.
        constexpr std::uint32_t kIdleSyncs = 600;
        if (key.compare(2, 10, "displaced:") == 0 && !flatReliefs_.contains(key)) {
            if (is_worn(it->second.get())) {
                idleReliefs_.erase(key);
            } else if (++idleReliefs_[key] >= kIdleSyncs) {
                keep = false;
                idleReliefs_.erase(key);
            }
        }
        it = keep ? std::next(it) : shapes_.erase(it);
    }
}

std::vector<std::string> Physics3D::problems() const {
    std::vector<std::string> out;
    for (const Body& b : bodies_)
        if (!b.problem.empty()) out.push_back(b.problem);
    for (const auto& [key, j] : joints_)
        if (!j.problem.empty()) out.push_back(j.problem);
    return out;
}

}  // namespace fa::detail
