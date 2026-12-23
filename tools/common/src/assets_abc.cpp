// Alembic (.abc, Ogawa) import (docs/assets/ASSETS_GEOMETRY_CACHE.md): a file whose meshes never deform becomes a .glb
// with an animation clip, one whose meshes deform (or appear and vanish) becomes a .fageo geometry cache. abc_archive.h
// reads the container, abc_scene.h what the objects mean, fa/authoring/geo_cache_write.h writes the cache.
//
// The format's front faces are clockwise, so the corners of every face are turned the other way round; positions are
// never mirrored.
#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstring>
#include <format>
#include <fstream>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <sstream>
#include <unordered_map>

#ifdef _WIN32
#include <process.h>
#else
#include <unistd.h>
#endif

#include "abc_archive.h"
#include "abc_scene.h"
#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/model_kernel.h"
#include "fa/tooling/gltf_scene.h"
#include "fa/authoring/geo_cache_write.h"
#include "util.h"

namespace fa::assets_detail {

StagedFile::~StagedFile() {
    std::error_code ignored;  // gone already once it was moved into place
    if (!path.empty()) stdfs::remove(fs::os_path(path), ignored);
}

namespace {

namespace fmt = geo_cache_format;
using abc::Matrix;

constexpr double kTimeEpsilon = 1e-5;                      // seconds
constexpr std::uint64_t kMaxNodeFrames = 4'000'000;        // transforms evaluated: nodes x frames
constexpr std::uint64_t kPointFramesPerVertexLimit = 100;  // points x frames, per unit of importLimits.maxVertices
constexpr std::uint32_t kNone = 0xFFFFFFFFu;

// ---- axes and matrices --------------------------------------------------------------------------------------------

struct Basis {
    double scale = 1.0;
    double r[3][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};  // rows: the source directions that become +X, +Y, +Z
    double extra = 1.0;  // a track's own factor on local positions (its transforms are divided by it)

    void direction(const float* in, double (&out)[3]) const {
        for (int i = 0; i < 3; ++i)
            out[i] = r[i][0] * double(in[0]) + r[i][1] * double(in[1]) + r[i][2] * double(in[2]);
    }
    // C T C^-1, C = scale * R.
    Matrix convert(const Matrix& t) const {
        Matrix out = abc::identity_matrix();
        for (std::size_t c = 0; c < 3; ++c)
            for (std::size_t row = 0; row < 3; ++row) {
                double sum = 0.0;
                for (std::size_t i = 0; i < 3; ++i)
                    for (std::size_t j = 0; j < 3; ++j) sum += r[row][i] * t[j * 4 + i] * r[c][j];
                out[c * 4 + row] = sum;
            }
        for (std::size_t row = 0; row < 3; ++row)
            out[12 + row] = scale * (r[row][0] * t[12] + r[row][1] * t[13] + r[row][2] * t[14]);
        return out;
    }
};

std::optional<std::array<double, 3>> axis_vector(const std::string& name) {
    const bool negative = !name.empty() && name[0] == '-';
    const std::string letter = to_lower(name.substr(negative || (!name.empty() && name[0] == '+') ? 1 : 0));
    std::array<double, 3> v{0, 0, 0};
    if (letter == "x")
        v[0] = negative ? -1 : 1;
    else if (letter == "y")
        v[1] = negative ? -1 : 1;
    else if (letter == "z")
        v[2] = negative ? -1 : 1;
    else
        return std::nullopt;
    return v;
}

Result<Basis> make_basis(const ImportRequest& request) {
    Basis out;
    if (!(request.scale > 0.0) || !(request.scale <= 1e6))
        return make_error("/scale: the scale is a number above 0, up to 1000000.", "For a file in centimetres: 0.01.");
    out.scale = request.scale;
    const std::string upName = request.upAxis.empty() ? "y" : request.upAxis;
    const auto up = axis_vector(upName);
    if (!up) return make_error("/upAxis: '" + upName + "' is not an axis.", "Use x, -x, y, -y, z or -z.");
    const std::string frontName = !request.frontAxis.empty() ? request.frontAxis
                                  : (*up)[2] != 0            ? std::string("-y")
                                                             : std::string("z");
    const auto front = axis_vector(frontName);
    if (!front) return make_error("/frontAxis: '" + frontName + "' is not an axis.", "Use x, -x, y, -y, z or -z.");
    if ((*up)[0] * (*front)[0] + (*up)[1] * (*front)[1] + (*up)[2] * (*front)[2] != 0.0)
        return make_error("/frontAxis: the front '" + frontName + "' is along the up axis '" + upName + "'.",
                          "Choose a front axis at a right angle to up.");
    const std::array<double, 3>&u = *up, &f = *front;
    const double right[3] = {u[1] * f[2] - u[2] * f[1], u[2] * f[0] - u[0] * f[2], u[0] * f[1] - u[1] * f[0]};
    for (int i = 0; i < 3; ++i) {
        out.r[0][i] = right[i];
        out.r[1][i] = u[std::size_t(i)];
        out.r[2][i] = f[std::size_t(i)];
    }
    return out;
}

double column_length(const Matrix& m, std::size_t c) {
    return std::sqrt(m[c * 4] * m[c * 4] + m[c * 4 + 1] * m[c * 4 + 1] + m[c * 4 + 2] * m[c * 4 + 2]);
}

struct Trs {
    double t[3] = {0, 0, 0};
    double q[4] = {0, 0, 0, 1};
    double s[3] = {1, 1, 1};
};

// False when the matrix shears (no translation, rotation and scale gives it).
bool decompose(const Matrix& m, Trs& out) {
    double axis[3][3];
    bool zero[3];
    for (std::size_t c = 0; c < 3; ++c) {
        out.t[c] = m[12 + c];
        out.s[c] = column_length(m, c);
        zero[c] = !(out.s[c] > 1e-9);
        for (std::size_t i = 0; i < 3; ++i) axis[c][i] = zero[c] ? 0.0 : m[c * 4 + i] / out.s[c];
        if (zero[c]) out.s[c] = 0.0;
    }
    const auto dot3 = [](const double* a, const double* b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; };
    const auto cross3 = [](const double* a, const double* b, double* o) {
        o[0] = a[1] * b[2] - a[2] * b[1];
        o[1] = a[2] * b[0] - a[0] * b[2];
        o[2] = a[0] * b[1] - a[1] * b[0];
    };
    for (int a = 0; a < 3; ++a)
        for (int b = a + 1; b < 3; ++b)
            if (!zero[a] && !zero[b] && std::fabs(dot3(axis[a], axis[b])) > 1e-4) return false;
    // An axis scaled to nothing still needs a direction for the rotation.
    const int zeros = int(zero[0]) + int(zero[1]) + int(zero[2]);
    if (zeros == 3) return true;
    if (zeros == 2) {
        const int known = !zero[0] ? 0 : !zero[1] ? 1 : 2;
        const int next = (known + 1) % 3, last = (known + 2) % 3;
        const double helper[3] = {std::fabs(axis[known][0]) < 0.9 ? 1.0 : 0.0,
                                  std::fabs(axis[known][0]) < 0.9 ? 0.0 : 1.0, 0.0};
        cross3(axis[known], helper, axis[last]);
        const double length = std::sqrt(dot3(axis[last], axis[last]));
        for (double& v : axis[last]) v /= length;
        cross3(axis[last], axis[known], axis[next]);
    } else if (zeros == 1) {
        const int missing = zero[0] ? 0 : zero[1] ? 1 : 2;
        cross3(axis[(missing + 1) % 3], axis[(missing + 2) % 3], axis[missing]);
    }
    double third[3];
    cross3(axis[0], axis[1], third);
    if (dot3(third, axis[2]) < 0.0) {  // a mirroring transform: one negative scale
        out.s[0] = -out.s[0];
        for (double& v : axis[0]) v = -v;
    }
    const auto at = [&](int row, int column) { return axis[column][row]; };
    const double trace = at(0, 0) + at(1, 1) + at(2, 2);
    double* q = out.q;
    if (trace > 0.0) {
        const double k = std::sqrt(trace + 1.0) * 2.0;
        q[3] = 0.25 * k;
        q[0] = (at(2, 1) - at(1, 2)) / k;
        q[1] = (at(0, 2) - at(2, 0)) / k;
        q[2] = (at(1, 0) - at(0, 1)) / k;
    } else if (at(0, 0) > at(1, 1) && at(0, 0) > at(2, 2)) {
        const double k = std::sqrt(1.0 + at(0, 0) - at(1, 1) - at(2, 2)) * 2.0;
        q[3] = (at(2, 1) - at(1, 2)) / k;
        q[0] = 0.25 * k;
        q[1] = (at(0, 1) + at(1, 0)) / k;
        q[2] = (at(0, 2) + at(2, 0)) / k;
    } else if (at(1, 1) > at(2, 2)) {
        const double k = std::sqrt(1.0 + at(1, 1) - at(0, 0) - at(2, 2)) * 2.0;
        q[3] = (at(0, 2) - at(2, 0)) / k;
        q[0] = (at(0, 1) + at(1, 0)) / k;
        q[1] = 0.25 * k;
        q[2] = (at(1, 2) + at(2, 1)) / k;
    } else {
        const double k = std::sqrt(1.0 + at(2, 2) - at(0, 0) - at(1, 1)) * 2.0;
        q[3] = (at(1, 0) - at(0, 1)) / k;
        q[0] = (at(0, 2) + at(2, 0)) / k;
        q[1] = (at(1, 2) + at(2, 1)) / k;
        q[2] = 0.25 * k;
    }
    return true;
}

// ---- the frames ---------------------------------------------------------------------------------------------------

struct Timeline {
    std::vector<double> times;  // the file's seconds, increasing
    double fps = 0.0;           // 0: the file's own sample times
};

bool varies(const abc::Property& p) { return p.samples > 1 && !(p.firstChanged == 0 && p.lastChanged == 0); }

std::vector<const abc::Property*> animated_properties(const abc::Scene& scene) {
    std::vector<const abc::Property*> out;
    const auto add = [&](const abc::Property& p) {
        if (varies(p)) out.push_back(&p);
    };
    const auto param = [&](const std::optional<abc::GeomParam>& p) {
        if (!p) return;
        add(p->values);
        if (p->indices) add(*p->indices);
    };
    for (const abc::Node& n : scene.nodes)
        if (n.visibility) add(*n.visibility);
    for (const abc::Xform& x : scene.xforms) {
        if (x.values) add(*x.values);
        if (x.inherits) add(*x.inherits);
    }
    for (const abc::Mesh& m : scene.meshes) {
        add(m.positions);
        add(m.faceIndices);
        add(m.faceCounts);
        param(m.normals);
        param(m.uvs);
        param(m.colors);
    }
    return out;
}

Result<Timeline> plan_timeline(const abc::Archive& archive, const abc::Scene& scene, const ImportRequest& request,
                               std::vector<std::string>& warnings) {
    Timeline out;
    if (request.fps != 0.0 && !(request.fps >= 0.001 && request.fps <= 1000.0))
        return make_error("/fps: the sampling rate is from 0.001 to 1000 frames per second.");
    const auto animated = animated_properties(scene);
    const auto too_many = [&] {
        return make_error("The animation has more than " + std::to_string(fmt::kMaxFrames) + " frames",
                          "Import a range with \"frames\": [first, last], or a lower \"fps\".");
    };
    double low = 0.0, high = 0.0, fastest = 0.0;
    bool uniform = true, first = true;
    for (const abc::Property* p : animated) {
        const abc::TimeSampling& s = archive.samplings()[p->timeSampling];
        if (p->samples > std::uint32_t(fmt::kMaxFrames) * 4u) return too_many();
        const double a = s.time(0), b = s.time(p->samples - 1);
        if (!(std::fabs(a) <= 1e7 && std::fabs(b) <= 1e7 && b >= a))
            return archive.error("its sample times are not usable numbers");
        low = first ? a : std::min(low, a);
        high = first ? b : std::max(high, b);
        first = false;
        if (s.acyclic || s.times.size() != 1 || !(s.timePerCycle > 1e-6))
            uniform = false;
        else
            fastest = std::max(fastest, 1.0 / s.timePerCycle);
    }
    double fps = request.fps;
    if (fps == 0.0 && uniform) fps = fastest;
    if (request.frames && fps == 0.0) {
        if (animated.empty()) return out.times.push_back(0.0), out;
        return make_error("/frames: the file's samples are not evenly spaced, so it has no frame numbers of its own.",
                          "Pass \"fps\" too: the frames are then counted at that rate.");
    }
    if (request.frames) {
        const auto [from, to] = *request.frames;
        if (to < from) return make_error("/frames: the last frame comes before the first.");
        const double slack = 0.5 / fps;
        const long long fileFirst = std::llround(low * fps), fileLast = std::llround(high * fps);
        if (double(to) / fps < low - slack || double(from) / fps > high + slack)
            return make_error("/frames: the file's animation is frames " + std::to_string(fileFirst) + " to " +
                              std::to_string(fileLast) + " at this rate, outside " + std::to_string(from) + " to " +
                              std::to_string(to) + ".");
        const long long a = std::max<long long>(from, fileFirst), b = std::min<long long>(to, fileLast);
        if (a != from || b != to)
            warnings.push_back(
                std::format("The file has frames {} to {}: the range was cut to {} to {}.", fileFirst, fileLast, a, b));
        if (b - a >= fmt::kMaxFrames) return too_many();
        for (long long k = a; k <= b; ++k) out.times.push_back(double(k) / fps);
    } else if (fps > 0.0) {
        const double count = std::floor((high - low) * fps + 1e-3) + 1.0;
        if (!(count <= double(fmt::kMaxFrames))) return too_many();
        for (int k = 0; k < int(count); ++k) out.times.push_back(low + double(k) / fps);
    } else {
        std::vector<double> all;
        std::uint64_t total = 0;
        for (const abc::Property* p : animated) {
            total += p->samples;
            if (total > 20'000'000) return too_many();
            const abc::TimeSampling& s = archive.samplings()[p->timeSampling];
            for (std::uint32_t i = 0; i < p->samples; ++i) all.push_back(s.time(i));
        }
        std::sort(all.begin(), all.end());
        for (double t : all)
            if (out.times.empty() || t > out.times.back() + kTimeEpsilon) out.times.push_back(t);
        if (out.times.size() > std::size_t(fmt::kMaxFrames)) return too_many();
    }
    if (out.times.empty()) out.times.push_back(low);
    out.fps = fps;
    return out;
}

// Whether a property holds the same data at every frame.
Result<bool> still(abc::Archive& archive, const abc::Property& p, const std::vector<double>& times) {
    if (!varies(p)) return true;
    auto first = archive.sample_id(p, abc::sample_at(archive, p, times.front()).first);
    if (!first.ok()) return first.error();
    for (double t : times) {
        const abc::SampleAt at = abc::sample_at(archive, p, t);
        auto a = archive.sample_id(p, at.first);
        if (!a.ok()) return a.error();
        if (a.value() != first.value()) return false;
        if (at.alpha > 0.0) {
            auto b = archive.sample_id(p, at.second);
            if (!b.ok()) return b.error();
            if (b.value() != first.value()) return false;
        }
    }
    return true;
}

// ---- transforms and visibility ------------------------------------------------------------------------------------

struct Pose {
    std::vector<Matrix> world;  // by node, in the file's space
    std::vector<Matrix> local;  // relative to the parent; where a node does not inherit, its world matrix
    std::vector<char> inherits, visible;
};

Result<Pose> pose_at(abc::Archive& archive, const abc::Scene& scene, double time) {
    Pose out;
    const std::size_t n = scene.nodes.size();
    out.world.assign(n, abc::identity_matrix());
    out.local.assign(n, abc::identity_matrix());
    out.inherits.assign(n, 1);
    out.visible.assign(n, 1);
    for (std::size_t i = 0; i < n; ++i) {
        const abc::Node& node = scene.nodes[i];
        bool inherits = true;
        if (node.xform >= 0) {
            auto local = abc::local_matrix(archive, scene.xforms[std::size_t(node.xform)], time, inherits);
            if (!local.ok()) return local.error();
            const Matrix& m = local.value();
            if (std::fabs(m[3]) > 1e-9 || std::fabs(m[7]) > 1e-9 || std::fabs(m[11]) > 1e-9 ||
                std::fabs(m[15] - 1.0) > 1e-9)
                return archive.error("'" + node.name + "' has a projective transform, which no mesh can follow");
            out.local[i] = m;
        }
        out.inherits[i] = inherits ? 1 : 0;
        const bool parented = node.parent >= 0 && inherits;
        out.world[i] = parented ? abc::multiply(out.world[std::size_t(node.parent)], out.local[i]) : out.local[i];
        for (double v : out.world[i])
            if (!(std::fabs(v) <= 1e12)) return archive.error("'" + node.name + "' is moved out of any usable range");
        int own = -1;
        if (node.visibility) {
            auto v = abc::visibility_at(archive, *node.visibility, time);
            if (!v.ok()) return v.error();
            own = v.value();
        }
        out.visible[i] = own >= 0 ? char(own) : node.parent >= 0 ? out.visible[std::size_t(node.parent)] : char(1);
    }
    return out;
}

// ---- meshes -------------------------------------------------------------------------------------------------------

struct Topology {
    std::vector<std::uint32_t> point;      // of each corner
    std::vector<std::uint32_t> faceStart;  // of each face, and one past the last
    std::uint32_t points = 0;
    std::size_t faces() const { return faceStart.size() - 1; }
};

struct Layout {
    Topology topology;
    std::vector<std::uint32_t> vertexCorner;  // one corner of each vertex
    std::vector<std::uint32_t> indices;
    std::vector<GeoCacheSubmesh> submeshes;
    bool normals = false, uvs = false, colors = false;
};

struct MeshSource {
    abc::Archive& archive;
    const abc::Mesh& mesh;
    std::string name;
    std::vector<std::string> materials;  // the slots: the face sets, then "default"
    bool badFaces = false;
    std::vector<std::string> dropped;  // attributes that did not fit the mesh

    void drop(const char* what) {
        if (std::find(dropped.begin(), dropped.end(), what) == dropped.end()) dropped.emplace_back(what);
    }

    std::uint64_t max_points() const {
        return std::min<std::uint64_t>(archive.limits().maxVertices, fmt::kMaxVertices);
    }
    std::uint64_t max_corners() const {
        return std::min<std::uint64_t>(archive.limits().maxVertices, fmt::kMaxIndices);
    }

    Result<std::vector<float>> numbers(const abc::Property& p, std::uint64_t sample, std::uint64_t most) {
        auto count = archive.value_count(p, sample);
        if (!count.ok()) return count.error();
        if (count.value() > most)
            return import_limit_reached(archive.limits(), ImportLimit::Vertices, archive.file(),
                                        "mesh '" + name + "' (" + std::to_string(count.value()) + " numbers)");
        return archive.floats(p, sample, most);
    }

    Result<std::vector<float>> points_of(std::uint64_t sample) {
        auto out = numbers(mesh.positions, sample, max_points() * 3);
        if (!out.ok()) return out.error();
        if (out.value().size() % 3 != 0) return archive.error("the points of '" + name + "' are not 3D");
        for (float v : out.value())
            if (!(std::fabs(v) <= 1e9f)) return archive.error("'" + name + "' has a point that is not a usable number");
        return out;
    }

    Result<Topology> topology_at(double time) {
        const abc::SampleAt countsAt = abc::sample_at(archive, mesh.faceCounts, time);
        const abc::SampleAt indicesAt = abc::sample_at(archive, mesh.faceIndices, time);
        const abc::SampleAt pointsAt = abc::sample_at(archive, mesh.positions, time);
        auto points = archive.value_count(mesh.positions, pointsAt.first);
        if (!points.ok()) return points.error();
        if (points.value() / 3 > max_points())
            return import_limit_reached(archive.limits(), ImportLimit::Vertices, archive.file(),
                                        "mesh '" + name + "' (" + std::to_string(points.value() / 3) + " points)");
        for (const auto& [property, sample] :
             {std::pair{&mesh.faceCounts, countsAt.first}, std::pair{&mesh.faceIndices, indicesAt.first}}) {
            auto count = archive.value_count(*property, sample);
            if (!count.ok()) return count.error();
            if (count.value() > max_corners())
                return import_limit_reached(archive.limits(), ImportLimit::Vertices, archive.file(),
                                            "mesh '" + name + "' (" + std::to_string(count.value()) + " face corners)");
        }
        auto counts = archive.ints(mesh.faceCounts, countsAt.first, max_corners());
        if (!counts.ok()) return counts.error();
        auto indices = archive.ints(mesh.faceIndices, indicesAt.first, max_corners());
        if (!indices.ok()) return indices.error();
        Topology out;
        out.points = static_cast<std::uint32_t>(points.value() / 3);
        out.faceStart.reserve(counts.value().size() + 1);
        out.faceStart.push_back(0);
        std::uint64_t total = 0;
        for (std::int64_t c : counts.value()) {
            if (c < 0 || std::uint64_t(c) > indices.value().size() - total)
                return archive.error("the face sizes of '" + name + "' do not add up to its face corners");
            total += std::uint64_t(c);
            out.faceStart.push_back(static_cast<std::uint32_t>(total));
        }
        if (total != indices.value().size())
            return archive.error("the face sizes of '" + name + "' do not add up to its face corners");
        out.point.reserve(indices.value().size());
        for (std::int64_t p : indices.value()) {
            if (p < 0 || p >= std::int64_t(out.points))
                return archive.error("'" + name + "' has a face corner at a point it does not have");
            out.point.push_back(static_cast<std::uint32_t>(p));
        }
        return out;
    }

    // An attribute as one value per corner; empty when it does not fit the mesh.
    Result<std::vector<float>> corners_of(const abc::GeomParam& param, std::size_t width, const Topology& t,
                                          std::uint64_t valuesSample, std::uint64_t indicesSample) {
        const std::vector<float> none;
        if (param.values.extent != width) return none;
        auto values = numbers(param.values, valuesSample, max_corners() * width);
        if (!values.ok()) return values.error();
        const std::size_t count = values.value().size() / width;
        std::vector<std::int64_t> indices;
        if (param.indices) {
            auto n = archive.value_count(*param.indices, indicesSample);
            if (!n.ok()) return n.error();
            if (n.value() > max_corners()) return none;
            auto read = archive.ints(*param.indices, indicesSample, max_corners());
            if (!read.ok()) return read.error();
            indices = std::move(read.value());
        }
        const std::size_t elements = param.indices ? indices.size() : count;
        const std::size_t corners = t.point.size(), faces = t.faces();
        // 0 whole mesh, 1 per face, 2 per point, 3 per corner
        const auto fits = [&](int kind) {
            return elements == (kind == 0 ? 1u : kind == 1 ? faces : kind == 2 ? std::size_t(t.points) : corners);
        };
        int kind = -1;
        if (param.scope == "con")
            kind = 0;
        else if (param.scope == "uni")
            kind = 1;
        else if (param.scope == "var" || param.scope == "vtx")
            kind = 2;
        else if (param.scope == "fvr")
            kind = 3;
        if (kind < 0 || !fits(kind)) {
            kind = -1;
            for (int k : {3, 2, 1, 0})
                if (fits(k)) {
                    kind = k;
                    break;
                }
        }
        if (kind < 0 || count == 0) return none;
        std::vector<float> out(corners * width);
        std::size_t face = 0;
        for (std::size_t c = 0; c < corners; ++c) {
            while (c >= t.faceStart[face + 1]) ++face;
            const std::size_t element = kind == 0 ? 0 : kind == 1 ? face : kind == 2 ? t.point[c] : c;
            const std::int64_t at = param.indices ? indices[element] : std::int64_t(element);
            if (at < 0 || std::uint64_t(at) >= count) return none;
            for (std::size_t k = 0; k < width; ++k) {
                const float v = values.value()[std::size_t(at) * width + k];
                out[c * width + k] = std::fabs(v) <= 1e9f ? v : 0.0f;
            }
        }
        return out;
    }

    Result<std::vector<float>> corners_at(const abc::GeomParam& param, std::size_t width, const Topology& t,
                                          double time) {
        const abc::SampleAt at = abc::sample_at(archive, param.values, time);
        std::uint64_t indices = 0;
        if (param.indices) indices = abc::sample_at(archive, *param.indices, time).first;
        return corners_of(param, width, t, at.first, indices);
    }

    std::size_t color_width() const { return mesh.colors && mesh.colors->values.extent == 3 ? 3 : 4; }

    // Splits the vertices so that two corners share one only where every attribute agrees.
    static void refine(std::vector<std::uint32_t>& group, std::uint32_t& groups, const std::vector<float>& values,
                       std::size_t width) {
        const std::size_t corners = group.size();
        std::vector<std::uint32_t> first(groups, kNone);
        bool same = true;
        for (std::size_t c = 0; c < corners && same; ++c) {
            std::uint32_t& rep = first[group[c]];
            if (rep == kNone)
                rep = static_cast<std::uint32_t>(c);
            else
                same = std::memcmp(&values[c * width], &values[std::size_t(rep) * width], width * sizeof(float)) == 0;
        }
        if (same) return;
        struct Key {
            std::array<std::uint32_t, 5> v{};
            bool operator==(const Key&) const = default;
        };
        struct Hash {
            std::size_t operator()(const Key& k) const {
                std::uint64_t h = 1469598103934665603ULL;
                for (std::uint32_t v : k.v) h = (h ^ v) * 1099511628211ULL;
                return static_cast<std::size_t>(h);
            }
        };
        std::unordered_map<Key, std::uint32_t, Hash> seen;
        seen.reserve(corners);
        std::uint32_t next = 0;
        for (std::size_t c = 0; c < corners; ++c) {
            Key key;
            key.v[0] = group[c];
            std::memcpy(&key.v[1], &values[c * width], width * sizeof(float));
            const auto [it, added] = seen.try_emplace(key, next);
            if (added) ++next;
            group[c] = it->second;
        }
        groups = next;
    }

    Result<std::vector<std::uint32_t>> face_slots(const Topology& t, double time) {
        std::vector<std::uint32_t> slot(t.faces(), static_cast<std::uint32_t>(mesh.faceSets.size()));
        std::vector<char> taken(t.faces(), 0);
        for (std::size_t s = 0; s < mesh.faceSets.size(); ++s) {
            if (command_cancelled()) fail("cancelled", "assets.import was cancelled; nothing was written.");
            const abc::Property& faces = mesh.faceSets[s].faces;
            const abc::SampleAt at = abc::sample_at(archive, faces, time);
            auto read = archive.ints(faces, at.first, max_corners());
            if (!read.ok()) return read.error();
            for (std::int64_t f : read.value())
                if (f >= 0 && std::uint64_t(f) < slot.size() && !taken[std::size_t(f)]) {
                    slot[std::size_t(f)] = static_cast<std::uint32_t>(s);
                    taken[std::size_t(f)] = 1;
                }
        }
        return slot;
    }

    // The vertices and triangles for the frames `times`, which have the same faces.
    Result<Layout> layout(const std::vector<double>& times) {
        Layout out;
        auto topology = topology_at(times.front());
        if (!topology.ok()) return topology.error();
        out.topology = std::move(topology.value());
        const Topology& t = out.topology;
        const std::size_t corners = t.point.size();

        std::vector<std::uint32_t> group = t.point;
        std::uint32_t groups = t.points;
        const auto attribute = [&](const std::optional<abc::GeomParam>& param, std::size_t width, const char* what,
                                   bool& present) -> Result<void> {
            if (!param || corners == 0) return {};
            std::uint64_t lastValues = 0, lastIndices = 0;
            bool any = false;
            for (double time : times) {
                const std::uint64_t valuesSample = abc::sample_at(archive, param->values, time).first;
                auto values = archive.sample_id(param->values, valuesSample);
                if (!values.ok()) return values.error();
                std::uint64_t indicesSample = 0, indices = 0;
                if (param->indices) {
                    indicesSample = abc::sample_at(archive, *param->indices, time).first;
                    auto id = archive.sample_id(*param->indices, indicesSample);
                    if (!id.ok()) return id.error();
                    indices = id.value();
                }
                if (any && values.value() == lastValues && indices == lastIndices) continue;
                any = true;
                lastValues = values.value();
                lastIndices = indices;
                auto expanded = corners_of(*param, width, t, valuesSample, indicesSample);
                if (!expanded.ok()) return expanded.error();
                if (expanded.value().empty()) {
                    drop(what);
                    present = false;
                    return {};
                }
                refine(group, groups, expanded.value(), width);
                present = true;
            }
            return {};
        };
        if (auto ok = attribute(mesh.normals, 3, "normals", out.normals); !ok.ok()) return ok.error();
        if (auto ok = attribute(mesh.uvs, 2, "uv", out.uvs); !ok.ok()) return ok.error();
        if (auto ok = attribute(mesh.colors, color_width(), "colours", out.colors); !ok.ok()) return ok.error();

        // Vertices in the order their first corner appears.
        std::vector<std::uint32_t> vertexOfGroup(groups, kNone), cornerVertex(corners);
        for (std::size_t c = 0; c < corners; ++c) {
            std::uint32_t& v = vertexOfGroup[group[c]];
            if (v == kNone) {
                v = static_cast<std::uint32_t>(out.vertexCorner.size());
                out.vertexCorner.push_back(static_cast<std::uint32_t>(c));
            }
            cornerVertex[c] = v;
        }
        if (out.vertexCorner.size() > fmt::kMaxVertices)
            return make_error("Mesh '" + name + "' needs " + std::to_string(out.vertexCorner.size()) +
                                  " vertices; the most per mesh is " + std::to_string(fmt::kMaxVertices),
                              "Reduce the mesh in the program that made it, or split it into several objects.");

        auto slots = face_slots(t, times.front());
        if (!slots.ok()) return slots.error();
        auto positions = points_of(abc::sample_at(archive, mesh.positions, times.front()).first);
        if (!positions.ok()) return positions.error();
        const std::vector<float>& p = positions.value();
        if (p.size() / 3 != t.points) return archive.error("the points of '" + name + "' change within a sample");

        std::vector<std::vector<std::uint32_t>> bySlot(mesh.faceSets.size() + 1);
        std::vector<std::uint32_t> ring;
        std::uint64_t total = 0;
        for (std::size_t f = 0; f < t.faces(); ++f) {
            const std::uint32_t begin = t.faceStart[f], n = t.faceStart[f + 1] - begin;
            if (n < 3) {
                badFaces = true;
                continue;
            }
            total += std::uint64_t(n - 2) * 3;
            if (total > fmt::kMaxIndices)
                return make_error("Mesh '" + name + "' has more than " + std::to_string(fmt::kMaxIndices / 3) +
                                      " triangles",
                                  "Reduce the mesh in the program that made it.");
            // Clockwise in the file, counter-clockwise here: the same first corner, the others backwards.
            ring.assign(1, begin);
            for (std::uint32_t k = n - 1; k > 0; --k) ring.push_back(begin + k);
            triangulate(t, p, ring, cornerVertex, bySlot[slots.value()[f]]);
        }
        for (std::size_t s = 0; s < bySlot.size(); ++s) {
            if (bySlot[s].empty()) continue;
            out.submeshes.push_back({static_cast<std::uint32_t>(s), static_cast<std::uint32_t>(out.indices.size()),
                                     static_cast<std::uint32_t>(bySlot[s].size())});
            out.indices.insert(out.indices.end(), bySlot[s].begin(), bySlot[s].end());
        }
        return out;
    }

    static void triangulate(const Topology& t, const std::vector<float>& p, const std::vector<std::uint32_t>& ring,
                            const std::vector<std::uint32_t>& cornerVertex, std::vector<std::uint32_t>& out) {
        const std::size_t n = ring.size();
        const auto fan = [&] {
            for (std::size_t i = 1; i + 1 < n; ++i)
                for (std::uint32_t c : {ring[0], ring[i], ring[i + 1]}) out.push_back(cornerVertex[c]);
        };
        if (n == 3) return fan();
        const auto at = [&](std::size_t i) {
            const std::size_t k = std::size_t(t.point[ring[i]]) * 3;
            return Vec3{p[k], p[k + 1], p[k + 2]};
        };
        Vec3 normal{};
        for (std::size_t i = 0; i < n; ++i) {  // Newell: around the polygon, seen from its front
            const Vec3 a = at(i), b = at((i + 1) % n);
            normal += Vec3{(a.y - b.y) * (a.z + b.z), (a.z - b.z) * (a.x + b.x), (a.x - b.x) * (a.y + b.y)};
        }
        bool convex = true;
        for (std::size_t i = 0; i < n && convex; ++i) {
            const Vec3 a = at(i), b = at((i + 1) % n), c = at((i + 2) % n);
            convex = dot(cross(b - a, c - b), normal) >= 0.0f;
        }
        const float length = std::sqrt(dot(normal, normal));
        if (convex || !(length > 0.0f) || n > 4096) return fan();
        normal = normal / length;
        const Vec3 helper = std::fabs(normal.x) < 0.9f ? Vec3{1, 0, 0} : Vec3{0, 1, 0};
        const Vec3 u = fa::normalize(cross(helper, normal)), v = cross(normal, u);
        std::vector<Vec2> flat(n);
        for (std::size_t i = 0; i < n; ++i) flat[i] = {dot(at(i), u), dot(at(i), v)};
        const std::vector<std::uint32_t> triangles = triangulate_polygon(flat, {});
        if (triangles.size() != (n - 2) * 3) return fan();
        for (std::uint32_t i : triangles) out.push_back(cornerVertex[ring[i]]);
    }

    // The mesh of `layout` at `time`, in its own space. Attributes and points between two samples are blended.
    Result<GeoCacheMesh> frame(const Layout& layout, const Basis& basis, double time, bool wantVelocities) {
        const Topology& t = layout.topology;
        const std::size_t vertices = layout.vertexCorner.size();
        GeoCacheMesh out;
        const abc::SampleAt at = abc::sample_at(archive, mesh.positions, time);
        auto first = points_of(at.first);
        if (!first.ok()) return first.error();
        std::vector<float> points = std::move(first.value());
        if (points.size() / 3 != t.points) return archive.error("the points of '" + name + "' do not match its faces");
        if (at.alpha > 0.0) {
            // Blended only when the next sample has the same faces.
            auto sameFaces = [&](const abc::Property& property) -> Result<bool> {
                auto a = archive.sample_id(property, abc::sample_at(archive, property, time).first);
                if (!a.ok()) return a.error();
                auto b = archive.sample_id(property, abc::sample_at(archive, property, time).second);
                if (!b.ok()) return b.error();
                return a.value() == b.value();
            };
            auto indices = sameFaces(mesh.faceIndices);
            if (!indices.ok()) return indices.error();
            auto counts = sameFaces(mesh.faceCounts);
            if (!counts.ok()) return counts.error();
            if (indices.value() && counts.value()) {
                auto next = points_of(at.second);
                if (!next.ok()) return next.error();
                if (next.value().size() == points.size())
                    for (std::size_t i = 0; i < points.size(); ++i)
                        points[i] += static_cast<float>(double(next.value()[i] - points[i]) * at.alpha);
            }
        }
        const double k = basis.scale * basis.extra;
        out.positions.resize(vertices * 3);
        for (std::size_t i = 0; i < vertices; ++i) {
            double d[3];
            basis.direction(&points[std::size_t(t.point[layout.vertexCorner[i]]) * 3], d);
            for (std::size_t a = 0; a < 3; ++a) out.positions[i * 3 + a] = static_cast<float>(d[a] * k);
        }
        out.indices = layout.indices;
        out.submeshes = layout.submeshes;

        std::vector<float> fileNormals;
        if (layout.normals) {
            auto n = corners_at(*mesh.normals, 3, t, time);
            if (!n.ok()) return n.error();
            fileNormals = std::move(n.value());
        }
        // The smooth normals of the triangles, by point so that split vertices stay smooth: where the file has none.
        std::vector<float> smooth(std::size_t(t.points) * 3, 0.0f);
        for (std::size_t i = 0; i + 2 < layout.indices.size(); i += 3) {
            std::size_t point[3];
            Vec3 p[3];
            for (std::size_t c = 0; c < 3; ++c) {
                const std::uint32_t v = layout.indices[i + c];
                point[c] = t.point[layout.vertexCorner[v]];
                p[c] = {out.positions[v * 3], out.positions[v * 3 + 1], out.positions[v * 3 + 2]};
            }
            const Vec3 n = cross(p[1] - p[0], p[2] - p[0]);
            for (std::size_t c = 0; c < 3; ++c) {
                smooth[point[c] * 3] += n.x;
                smooth[point[c] * 3 + 1] += n.y;
                smooth[point[c] * 3 + 2] += n.z;
            }
        }
        out.normals.resize(vertices * 3);
        for (std::size_t i = 0; i < vertices; ++i) {
            const std::uint32_t corner = layout.vertexCorner[i];
            Vec3 n{};
            if (!fileNormals.empty()) {
                double d[3];
                basis.direction(&fileNormals[std::size_t(corner) * 3], d);
                n = {float(d[0]), float(d[1]), float(d[2])};
            }
            if (!(dot(n, n) > 1e-12f)) {
                const std::size_t point = t.point[corner];
                n = {smooth[point * 3], smooth[point * 3 + 1], smooth[point * 3 + 2]};
            }
            const float length = std::sqrt(dot(n, n));
            n = length > 1e-20f ? n / length : Vec3{0, 1, 0};
            out.normals[i * 3] = n.x;
            out.normals[i * 3 + 1] = n.y;
            out.normals[i * 3 + 2] = n.z;
        }
        if (layout.uvs) {
            auto uv = corners_at(*mesh.uvs, 2, t, time);
            if (!uv.ok()) return uv.error();
            if (!uv.value().empty()) {
                out.uvs.resize(vertices * 2);
                for (std::size_t i = 0; i < vertices; ++i) {
                    const std::size_t c = layout.vertexCorner[i];
                    out.uvs[i * 2] = uv.value()[c * 2];
                    out.uvs[i * 2 + 1] = 1.0f - uv.value()[c * 2 + 1];  // the file's v goes up, the engine's down
                }
            }
        }
        if (layout.colors) {
            const std::size_t width = color_width();
            auto color = corners_at(*mesh.colors, width, t, time);
            if (!color.ok()) return color.error();
            if (!color.value().empty()) {
                out.colors.assign(vertices * 4, 1.0f);
                for (std::size_t i = 0; i < vertices; ++i)
                    for (std::size_t a = 0; a < width; ++a)
                        out.colors[i * 4 + a] = color.value()[std::size_t(layout.vertexCorner[i]) * width + a];
            }
        }
        if (wantVelocities && mesh.velocities) {
            const abc::SampleAt v = abc::sample_at(archive, *mesh.velocities, time);
            auto velocities = numbers(*mesh.velocities, v.first, max_points() * 3);
            if (!velocities.ok()) return velocities.error();
            if (velocities.value().size() == std::size_t(t.points) * 3) {
                out.velocities.resize(vertices * 3);
                for (std::size_t i = 0; i < vertices; ++i) {
                    double d[3];
                    basis.direction(&velocities.value()[std::size_t(t.point[layout.vertexCorner[i]]) * 3], d);
                    for (std::size_t a = 0; a < 3; ++a) {
                        const auto value = static_cast<float>(d[a] * k);
                        out.velocities[i * 3 + a] = std::fabs(value) <= 1e12f ? value : 0.0f;
                    }
                }
            }
        }
        return out;
    }
};

// ---- the conversion -----------------------------------------------------------------------------------------------

struct MeshPlan {
    std::size_t node = 0;
    MeshSource source;
    bool constantTopology = true;
    bool deforms = false;
    bool visibilityMoves = false;
    bool everVisible = false;
};

double round4(double v) { return std::round(v * 10000.0) / 10000.0; }
Json vector3(Vec3 v) { return Json::array({round4(v.x), round4(v.y), round4(v.z)}); }

void progress(int done, int total) {
    if (command_cancelled()) fail("cancelled", "assets.import was cancelled; nothing was written.");
    if (total > 1 && (done % std::max(1, total / 50) == 0 || done + 1 == total))
        report_command_progress("Alembic: frame " + std::to_string(done + 1) + " of " + std::to_string(total));
}

std::string node_path(const abc::Scene& scene, std::size_t node) {
    std::string out = scene.nodes[node].name;
    for (int p = scene.nodes[node].parent; p >= 0; p = scene.nodes[std::size_t(p)].parent) {
        if (out.size() > 1024) break;
        out = scene.nodes[std::size_t(p)].name + "/" + out;
    }
    return out;
}

struct Converter {
    abc::Archive& archive;
    const abc::Scene& scene;
    const ImportRequest& request;
    Basis basis;
    Timeline timeline;
    std::vector<MeshPlan> meshes;
    std::vector<Matrix> first;                // converted local matrices of the first frame
    std::vector<std::vector<Trs>> tracks;     // by node: the converted local transform of each frame
    std::vector<char> ownRoot;                // the node does not inherit at some frame: a root of the .glb
    std::vector<std::vector<Matrix>> worlds;  // by mesh: converted world matrices
    std::vector<std::vector<char>> visible;   // by mesh
    std::string shears;                       // the first node whose transform shears
    ImportOutput out;

    std::vector<double> frame_times() const {
        std::vector<double> t;
        for (double time : timeline.times) t.push_back(time - timeline.times.front());
        return t;
    }

    // Every transform and visibility of every frame, in the engine's axes and units.
    Result<void> evaluate_transforms() {
        const std::size_t nodes = scene.nodes.size(), frames = timeline.times.size();
        if (std::uint64_t(nodes) * frames > kMaxNodeFrames)
            return make_error("The file has " + std::to_string(nodes) + " objects over " + std::to_string(frames) +
                                  " frames: more than " + std::to_string(kMaxNodeFrames) + " transforms to evaluate",
                              "Import a range with \"frames\": [first, last], or a lower \"fps\".");
        ownRoot.assign(nodes, 0);
        tracks.assign(nodes, {});
        worlds.assign(meshes.size(), {});
        visible.assign(meshes.size(), {});
        // Which nodes leave their parent at some frame decides what their tracks hold: known before the frames.
        for (std::size_t n = 0; n < nodes; ++n) {
            if (auto ok = find_own_root(n); !ok.ok()) return ok.error();
            tracks[n].resize(frames);
        }
        for (std::size_t m = 0; m < meshes.size(); ++m) {
            worlds[m].reserve(frames);
            visible[m].reserve(frames);
        }
        // A frame at a time: only the tracks and the world matrices of the meshes are kept for every frame.
        std::size_t shearing = nodes;  // the first node, in the file's order, with a transform that shears
        for (std::size_t f = 0; f < frames; ++f) {
            if (command_cancelled()) fail("cancelled", "assets.import was cancelled; nothing was written.");
            auto pose = pose_at(archive, scene, timeline.times[f]);
            if (!pose.ok()) return pose.error();
            for (std::size_t n = 0; n < nodes; ++n)
                if (!decompose(basis.convert(ownRoot[n] ? pose->world[n] : pose->local[n]), tracks[n][f]))
                    shearing = std::min(shearing, n);
            for (std::size_t m = 0; m < meshes.size(); ++m) {
                const std::size_t n = meshes[m].node;
                worlds[m].push_back(basis.convert(pose->world[n]));
                visible[m].push_back(pose->visible[n]);
            }
        }
        if (shearing < nodes) shears = scene.nodes[shearing].name;
        return {};
    }

    Result<void> find_own_root(std::size_t n) {
        const int xform = scene.nodes[n].xform;
        if (xform < 0 || !scene.xforms[std::size_t(xform)].inherits) return {};
        const abc::Property& inherits = *scene.xforms[std::size_t(xform)].inherits;
        std::uint64_t read = ~std::uint64_t(0);
        for (double time : timeline.times) {
            const std::uint64_t sample = abc::sample_at(archive, inherits, time).first;
            if (sample == read) continue;
            read = sample;
            auto value = archive.ints(inherits, sample, 1);
            if (!value.ok()) return value.error();
            if (!value.value().empty() && value.value().front() == 0) {
                ownRoot[n] = 1;
                break;
            }
        }
        return {};
    }

    Result<void> examine_meshes() {
        std::uint64_t points = 0;
        for (std::size_t m = 0; m < meshes.size(); ++m) {
            MeshPlan& plan = meshes[m];
            const abc::Mesh& mesh = plan.source.mesh;
            for (const abc::Property* p : {&mesh.faceCounts, &mesh.faceIndices}) {
                auto same = still(archive, *p, timeline.times);
                if (!same.ok()) return same.error();
                if (!same.value()) plan.constantTopology = false;
            }
            auto firstCount =
                archive.value_count(mesh.positions, abc::sample_at(archive, mesh.positions, timeline.times[0]).first);
            if (!firstCount.ok()) return firstCount.error();
            if (varies(mesh.positions))
                for (double t : timeline.times) {
                    auto count = archive.value_count(mesh.positions, abc::sample_at(archive, mesh.positions, t).first);
                    if (!count.ok()) return count.error();
                    if (count.value() != firstCount.value()) plan.constantTopology = false;
                }
            points += firstCount.value() / 3;
            std::vector<const abc::Property*> data{&mesh.positions};
            for (const std::optional<abc::GeomParam>* param : {&mesh.normals, &mesh.uvs, &mesh.colors}) {
                if (!*param) continue;
                data.push_back(&(*param)->values);
                if ((*param)->indices) data.push_back(&*(*param)->indices);
            }
            plan.deforms = !plan.constantTopology;
            for (const abc::Property* p : data) {
                if (plan.deforms) break;
                auto same = still(archive, *p, timeline.times);
                if (!same.ok()) return same.error();
                if (!same.value()) plan.deforms = true;
            }
            plan.visibilityMoves =
                std::adjacent_find(visible[m].begin(), visible[m].end(), std::not_equal_to<>()) != visible[m].end();
            plan.everVisible = std::find(visible[m].begin(), visible[m].end(), char(1)) != visible[m].end();
        }
        const std::uint64_t most = std::uint64_t(archive.limits().maxVertices) > (~std::uint64_t(0)) / 100
                                       ? ~std::uint64_t(0)
                                       : archive.limits().maxVertices * kPointFramesPerVertexLimit;
        if (points > most / timeline.times.size())
            return import_limit_reached(archive.limits(), ImportLimit::Vertices, archive.file(),
                                        std::to_string(points) + " points over " +
                                            std::to_string(timeline.times.size()) +
                                            " frames (100 times the limit is the most; import fewer frames)");
        return {};
    }

    Result<void> write_glb() {
        const std::size_t frames = timeline.times.size();
        GltfScene glb;
        std::map<std::string, int> materials;
        const auto material = [&](const std::string& name) {
            const auto [it, added] = materials.try_emplace(name, static_cast<int>(glb.materials.size()));
            if (added) {
                GltfSceneMaterial m;
                m.name = name;
                m.roughness = 0.8f;
                glb.materials.push_back(std::move(m));
            }
            return it->second;
        };
        for (std::size_t n = 0; n < scene.nodes.size(); ++n) {
            GltfSceneNode node;
            node.name = scene.nodes[n].name;
            node.parent = ownRoot[n] ? -1 : scene.nodes[n].parent;
            const Trs& at = tracks[n].front();
            node.translation = {float(at.t[0]), float(at.t[1]), float(at.t[2])};
            node.rotation = {float(at.q[0]), float(at.q[1]), float(at.q[2]), float(at.q[3])};
            node.scale = {float(at.s[0]), float(at.s[1]), float(at.s[2])};
            glb.nodes.push_back(std::move(node));
        }
        std::size_t hidden = 0;
        std::uint64_t vertices = 0, triangles = 0;
        Vec3 low, high;
        bool any = false;
        // abc::Mesh::source -> the mesh of the .glb: instances share one (-1: it has no faces).
        std::map<std::uint64_t, int> written;
        for (std::size_t m = 0; m < meshes.size(); ++m) {
            MeshPlan& plan = meshes[m];
            if (!plan.everVisible) {
                ++hidden;
                continue;
            }
            progress(static_cast<int>(m), static_cast<int>(meshes.size()));
            const auto [known, first] = written.try_emplace(plan.source.mesh.source, -1);
            if (first) {
                auto layout = plan.source.layout({timeline.times.front()});
                if (!layout.ok()) return layout.error();
                if (layout->indices.empty()) continue;
                auto frame = plan.source.frame(*layout, basis, timeline.times.front(), false);
                if (!frame.ok()) return frame.error();
                GltfSceneMesh mesh;
                mesh.name = scene.nodes[plan.node].name;
                mesh.data.positions = std::move(frame->positions);
                mesh.data.normals = std::move(frame->normals);
                mesh.data.uvs = std::move(frame->uvs);
                mesh.data.colors = std::move(frame->colors);
                mesh.data.indices = std::move(frame->indices);
                for (const GeoCacheSubmesh& s : frame->submeshes) {
                    MeshSubmesh sub;
                    sub.start = s.start;
                    sub.count = s.count;
                    mesh.data.submeshes.push_back(std::move(sub));
                    mesh.materials.push_back(material(plan.source.materials[s.material]));
                }
                known->second = static_cast<int>(glb.meshes.size());
                glb.meshes.push_back(std::move(mesh));
            }
            if (known->second < 0) continue;
            const MeshData& data = glb.meshes[static_cast<std::size_t>(known->second)].data;
            vertices += data.positions.size() / 3;
            triangles += data.indices.size() / 3;
            Mat4 world;
            for (std::size_t i = 0; i < 16; ++i) world.m[i] = static_cast<float>(worlds[m].front()[i]);
            for (std::size_t i = 0; i + 2 < data.positions.size(); i += 3) {
                const Vec3 p = world.transform_point({data.positions[i], data.positions[i + 1], data.positions[i + 2]});
                low = any ? min(low, p) : p;
                high = any ? max(high, p) : p;
                any = true;
            }
            glb.nodes[plan.node].mesh = known->second;
        }
        if (glb.meshes.empty())
            return make_error("'" + archive.file() + "' has no visible mesh with faces",
                              "Check the export: the objects may be hidden, or be curves, points or cameras.");
        if (hidden > 0) out.warnings.push_back(std::to_string(hidden) + " hidden mesh(es) were left out.");

        AnimClip clip;
        clip.name = fs::path_to_utf8(request.source.stem());
        const std::vector<double> times = frame_times();
        std::vector<float> keys;
        keys.reserve(times.size());
        for (double t : times) keys.push_back(static_cast<float>(t));
        for (std::size_t n = 0; n < scene.nodes.size() && frames > 1; ++n) {
            std::vector<Trs>& track = tracks[n];
            for (std::size_t f = 1; f < frames; ++f) {  // the short way round
                double d = 0.0;
                for (int i = 0; i < 4; ++i) d += track[f].q[i] * track[f - 1].q[i];
                if (d < 0.0)
                    for (double& v : track[f].q) v = -v;
            }
            const auto channel = [&](AnimPath path, int width, auto value) {
                bool moves = false;
                for (std::size_t f = 1; f < frames && !moves; ++f)
                    for (int i = 0; i < width && !moves; ++i)
                        moves = std::fabs(value(track[f])[i] - value(track[0])[i]) > 1e-7;
                if (!moves) return;
                AnimChannel c;
                c.node = static_cast<int>(n);
                c.path = path;
                c.times = keys;
                for (std::size_t f = 0; f < frames; ++f)
                    for (int i = 0; i < width; ++i) c.values.push_back(static_cast<float>(value(track[f])[i]));
                clip.channels.push_back(std::move(c));
            };
            channel(AnimPath::Translation, 3, [](const Trs& x) { return x.t; });
            channel(AnimPath::Rotation, 4, [](const Trs& x) { return x.q; });
            channel(AnimPath::Scale, 3, [](const Trs& x) { return x.s; });
        }
        const bool animated = !clip.channels.empty();
        if (animated) glb.clips.push_back(std::move(clip));
        GltfSceneOptions options;
        options.limits = archive.limits();
        auto file = write_gltf_scene(glb, options);
        if (!file.ok()) return file.error();
        for (const std::string& w : file->warnings) out.warnings.push_back(w);
        const std::string path = target_path(false);
        out.files.push_back({path, std::move(file->bytes), nullptr});
        out.details = Json::object({{"result", "model"},
                                    {"why", animated ? "no mesh deforms, so only the transforms are animated"
                                                     : "nothing in the file is animated"},
                                    {"meshes", glb.meshes.size()},
                                    {"vertices", vertices},
                                    {"triangles", triangles},
                                    {"boundsMin", vector3(low)},
                                    {"boundsMax", vector3(high)}});
        if (animated) {
            out.details["clip"] = glb.clips.front().name;
            out.details["frames"] = frames;
            out.details["durationSeconds"] = round4(times.back());
            out.nextSteps.push_back("Show it: a MeshRenderer with \"mesh\": \"" + path +
                                    "\" and an Animator with \"clip\": \"" + glb.clips.front().name +
                                    "\" on the same entity.");
        }
        check_size(low, high);
        return {};
    }

    void check_size(Vec3 low, Vec3 high) {
        const Vec3 size = high - low;
        const float largest = std::max({size.x, size.y, size.z});
        if (largest > 50.0f)
            out.warnings.push_back(std::format("The model is {} m across. Alembic files are often in centimetres: "
                                               "import it with \"scale\": 0.01 if it "
                                               "is meant to be smaller.",
                                               std::llround(largest)));
    }

    // The cache into `stream`.
    Result<void> write_cache(std::ostream& stream, const std::vector<std::size_t>& chosen) {
        const std::size_t frames = timeline.times.size();
        std::vector<GeoCacheTrackDesc> descriptions;
        std::vector<Basis> bases;
        std::vector<std::optional<Layout>> layouts;
        for (std::size_t m : chosen) {
            MeshPlan& plan = meshes[m];
            // A transform that enlarges its mesh would enlarge the quantisation error: move the size into the points.
            Basis own = basis;
            double largest = 0.0;
            for (const Matrix& w : worlds[m])
                for (std::size_t c = 0; c < 3; ++c) largest = std::max(largest, column_length(w, c));
            if (largest > 1.0001) own.extra = static_cast<double>(static_cast<float>(largest));
            GeoCacheTrackDesc desc;
            desc.name = node_path(scene, plan.node);
            desc.materials = plan.source.materials;
            for (std::size_t f = 0; f < frames; ++f) {
                Mat4 t;
                for (std::size_t i = 0; i < 16; ++i) {
                    const bool axis = i < 12 && i % 4 != 3;
                    t.m[i] = static_cast<float>(axis ? worlds[m][f][i] / own.extra : worlds[m][f][i]);
                }
                desc.transforms.push_back(t);
                desc.visible.push_back(visible[m][f] != 0);
            }
            std::vector<Matrix>().swap(worlds[m]);  // the description has them now
            std::optional<Layout> layout;
            if (plan.constantTopology) {
                auto built = plan.source.layout(timeline.times);
                if (!built.ok()) return built.error();
                layout = std::move(built.value());
            }
            descriptions.push_back(std::move(desc));
            bases.push_back(own);
            layouts.push_back(std::move(layout));
        }
        GeoCacheWriter writer(stream);
        if (auto ok = writer.begin(frame_times(), std::move(descriptions), static_cast<float>(request.precision));
            !ok.ok())
            return ok.error();
        std::vector<std::uint64_t> mostVertices(chosen.size(), 0), mostTriangles(chosen.size(), 0);
        for (std::size_t f = 0; f < frames; ++f) {
            progress(static_cast<int>(f), static_cast<int>(frames));
            const double time = timeline.times[f];
            for (std::size_t k = 0; k < chosen.size(); ++k) {
                MeshSource& source = meshes[chosen[k]].source;
                Layout changing;
                if (!layouts[k]) {
                    auto built = source.layout({time});
                    if (!built.ok()) return built.error();
                    changing = std::move(built.value());
                }
                const Layout& layout = layouts[k] ? *layouts[k] : changing;
                auto frame = source.frame(layout, bases[k], time, !layouts[k]);
                if (!frame.ok()) return frame.error();
                mostVertices[k] = std::max<std::uint64_t>(mostVertices[k], frame->positions.size() / 3);
                mostTriangles[k] = std::max<std::uint64_t>(mostTriangles[k], frame->indices.size() / 3);
                if (auto ok = writer.add(k, f, *frame); !ok.ok()) return ok.error();
            }
        }
        auto report = writer.finish();
        if (!report.ok()) return report.error();
        std::uint64_t vertices = 0, triangles = 0;
        for (std::size_t k = 0; k < chosen.size(); ++k) {
            vertices += mostVertices[k];
            triangles += mostTriangles[k];
        }
        Json list = Json::array();
        for (std::size_t k = 0; k < chosen.size() && k < 20; ++k) {
            const MeshPlan& plan = meshes[chosen[k]];
            list.push_back(Json::object({{"name", node_path(scene, plan.node)},
                                         {"deforms", plan.deforms},
                                         {"constantTopology", plan.constantTopology},
                                         {"maxVertices", mostVertices[k]},
                                         {"materials", plan.source.materials}}));
        }
        out.details = Json::object({{"result", "geometryCache"},
                                    {"meshes", chosen.size()},
                                    {"tracks", list},
                                    {"frames", frames},
                                    {"durationSeconds", round4(timeline.times.back() - timeline.times.front())},
                                    {"startSeconds", round4(timeline.times.front())},
                                    {"vertices", vertices},
                                    {"triangles", triangles},
                                    {"precision", request.precision},
                                    {"maxError", std::round(report->maxError * 1e7) / 1e7},
                                    {"boundsMin", vector3(report->boundsMin)},
                                    {"boundsMax", vector3(report->boundsMax)}});
        check_size(report->boundsMin, report->boundsMax);
        return {};
    }

    // The file the import makes: `dest`, with the extension of the result.
    std::string target_path(bool cache) const {
        const std::string_view from = cache ? ".glb" : ".fageo";
        std::string path = request.dest;
        if (ends_with(to_lower(path), from))
            path = path.substr(0, path.size() - from.size()) + (cache ? ".fageo" : ".glb");
        return path;
    }

    Result<void> make_cache() {
        std::vector<std::vector<Trs>>().swap(tracks);  // a cache is made from the world matrices
        std::vector<std::size_t> chosen;
        std::size_t hidden = 0;
        for (std::size_t m = 0; m < meshes.size(); ++m) {
            if (meshes[m].everVisible)
                chosen.push_back(m);
            else
                ++hidden;
        }
        if (hidden > 0)
            out.warnings.push_back(std::to_string(hidden) + " mesh(es) hidden in every frame were left out.");
        if (chosen.empty())
            return make_error("'" + archive.file() + "' has no mesh that is ever visible",
                              "Check the export: every object is hidden.");
        const std::string path = target_path(true);
        if (request.destFile.empty()) {
            std::stringstream stream(std::ios::in | std::ios::out | std::ios::binary);
            if (auto ok = write_cache(stream, chosen); !ok.ok()) return ok.error();
            const std::string bytes = stream.str();
            out.files.push_back({path, std::vector<std::uint8_t>(bytes.begin(), bytes.end()), nullptr});
            return {};
        }
        // Written next to where it goes, a frame at a time, and moved into place by assets.import.
        static std::atomic<unsigned> counter{0};
#ifdef _WIN32
        const long long pid = _getpid();
#else
        const long long pid = static_cast<long long>(::getpid());
#endif
        auto staged = std::make_shared<StagedFile>();
        staged->path = request.destFile;
        staged->path.replace_extension(".fageo");  // named after the file it becomes, which the next import sweeps
        staged->path += ".fa-tmp" + std::to_string(pid) + "_" + std::to_string(counter++);
        std::error_code ec;
        stdfs::create_directories(fs::os_path(staged->path.parent_path()), ec);
        {
            std::ofstream stream(fs::os_path(staged->path), std::ios::binary | std::ios::trunc);
            if (!stream)
                return make_error("Cannot write next to '" + path + "'", "Check the disk space and permissions.");
            if (auto ok = write_cache(stream, chosen); !ok.ok()) return ok.error();
            stream.close();
            if (!stream) return make_error("Failed while writing '" + path + "'", "Is the disk full?");
        }
        staged->bytes = stdfs::file_size(fs::os_path(staged->path), ec);
        if (ec) return make_error("Failed while writing '" + path + "'", "Is the disk full?");
        out.files.push_back({path, {}, std::move(staged)});
        return {};
    }

    Result<ImportOutput> run() {
        for (std::size_t n = 0; n < scene.nodes.size(); ++n) {
            if (scene.nodes[n].mesh < 0) continue;
            const abc::Mesh& mesh = scene.meshes[std::size_t(scene.nodes[n].mesh)];
            MeshPlan plan{n, MeshSource{archive, mesh, node_path(scene, n), {}, false, {}}};
            for (const abc::FaceSet& set : mesh.faceSets) plan.source.materials.push_back(set.name);
            plan.source.materials.push_back("default");
            meshes.push_back(std::move(plan));
        }
        if (meshes.empty())
            return make_error("'" + archive.file() + "' has no mesh",
                              "Only meshes are imported: curves, points, cameras and lights are not.");
        if (meshes.size() > fmt::kMaxTracks)
            return make_error("'" + archive.file() + "' has " + std::to_string(meshes.size()) +
                                  " meshes; the most is " + std::to_string(fmt::kMaxTracks),
                              "Merge objects in the program that made it, or export them in parts.");
        if (auto ok = evaluate_transforms(); !ok.ok()) return ok.error();
        if (auto ok = examine_meshes(); !ok.ok()) return ok.error();

        std::string reason;
        for (const MeshPlan& plan : meshes) {
            if (plan.deforms && plan.everVisible)
                reason = "the mesh '" + plan.source.name + "' deforms";
            else if (plan.visibilityMoves)
                reason = "the mesh '" + plan.source.name + "' appears and vanishes";
            if (!reason.empty()) break;
        }
        if (reason.empty() && !shears.empty()) reason = "the transform of '" + shears + "' shears";
        const bool wantsCache = ends_with(to_lower(request.dest), ".fageo") && request.explicitDest;
        const bool wantsModel = ends_with(to_lower(request.dest), ".glb");
        if (wantsModel && !reason.empty())
            return make_error("'" + request.dest + "' cannot hold this animation: " + reason + ".",
                              "Give `path` the extension .fageo, or leave it out.");
        const bool model = reason.empty() && !wantsCache;
        // Which file this becomes is known now: a taken name is said before the meshes are converted.
        if (const std::string target = target_path(!model); request.taken && request.taken(target))
            fail("exists", "'" + target + "' already exists.",
                 "Pass overwrite: true to replace it, or choose another `path`.");
        if (model) {
            if (auto ok = write_glb(); !ok.ok()) return ok.error();
        } else {
            if (auto ok = make_cache(); !ok.ok()) return ok.error();
            out.details["why"] = reason.empty() ? std::string("a .fageo was asked for") : reason;
        }
        std::vector<std::string> dropped;
        bool badFaces = false;
        for (const MeshPlan& plan : meshes) {
            badFaces = badFaces || plan.source.badFaces;
            for (const std::string& what : plan.source.dropped)
                if (std::find(dropped.begin(), dropped.end(), what) == dropped.end()) dropped.push_back(what);
        }
        if (badFaces) out.warnings.push_back("Faces with fewer than three corners were left out.");
        for (const std::string& what : dropped)
            out.warnings.push_back("Some meshes have " + what +
                                   " whose count fits neither their points, faces nor corners; left out there.");
        out.details["fps"] = timeline.fps > 0.0 ? Json(round4(timeline.fps)) : Json(nullptr);
        return std::move(out);
    }
};

Result<ImportOutput> convert(std::unique_ptr<abc::Source> source, const ImportRequest& request) {
    const std::string file = fs::path_to_utf8(request.source.filename());
    auto basis = make_basis(request);
    if (!basis.ok()) return basis.error();
    if (!(request.precision >= double(fmt::kMinPrecision) && request.precision <= double(fmt::kMaxPrecision)))
        return make_error("/precision: the precision is a distance in metres from 1e-7 to 1000.",
                          "The default, 0.0001, is a tenth of a millimetre.");
    auto archive = abc::Archive::open(std::move(source), file, request.limits);
    if (!archive.ok()) return archive.error();
    auto scene = abc::read_scene(**archive);
    if (!scene.ok()) return scene.error();
    ImportOutput out;
    out.warnings = scene->warnings;
    auto timeline = plan_timeline(**archive, *scene, request, out.warnings);
    if (!timeline.ok()) return timeline.error();
    Converter converter{**archive, *scene, request, *basis, std::move(*timeline), {}, {}, {},
                        {},        {},     {},      {},     std::move(out)};
    return converter.run();
}

// Removes what a killed import of the same file left next to it: files named exactly "<target>.fa-tmp<pid>_<n>" and
// not written for ten minutes, so an import that is running keeps its own.
void sweep_leftovers(const ImportRequest& request) {
    if (request.destFile.empty()) return;
    std::vector<std::string> targets{fs::path_to_utf8(request.destFile.filename())};
    // The temporary file of a cache ends in ".fageo" in lower case, however the path was written.
    if (!request.explicitDest || to_lower(fs::path_to_utf8(request.destFile.extension())) == ".fageo")
        for (const char* extension : {".glb", ".fageo"}) {
            stdfs::path other = request.destFile.filename();
            targets.push_back(fs::path_to_utf8(other.replace_extension(extension)));
        }
    std::error_code ec;
    const auto old = stdfs::file_time_type::clock::now() - std::chrono::minutes(10);
    std::vector<stdfs::path> leftovers;
    for (stdfs::directory_iterator it(fs::os_path(request.destFile.parent_path()), ec), end; !ec && it != end;
         it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        const std::string_view target = tooling_detail::temp_write_target(name);
        std::error_code own;
        if (target.empty() || std::find(targets.begin(), targets.end(), target) == targets.end()) continue;
        if (it->is_regular_file(own) && it->last_write_time(own) < old && !own) leftovers.push_back(it->path());
    }
    for (const stdfs::path& leftover : leftovers) stdfs::remove(leftover, ec);
}

}  // namespace

Result<ImportOutput> import_abc(const ImportRequest& request) {
    sweep_leftovers(request);
    auto source = abc::file_source(request.source);
    if (!source.ok()) return source.error();
    return convert(std::move(*source), request);
}

Result<ImportOutput> import_abc_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request) {
    return convert(abc::bytes_source(bytes), request);
}

}  // namespace fa::assets_detail
