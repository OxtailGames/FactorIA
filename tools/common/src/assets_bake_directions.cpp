// assets.bake_directions: a 3D model (a .model.json with its knobs, or a .glb / .gltf with its animation clips) drawn from N compass
// directions into one sprite sheet per variant, for 2D, top-down and isometric games.
//
// How it works. The same headless engine as assets.bake_sheet (its own offscreen GPU target, a fixed step) loads a scene with a
// camera, one directional light and the model under a pivot entity. The model stands still at the origin of the world and the pivot
// turns it (yaw = the angle of the direction's compass name: s 0, e 90, n 180, w 270); the camera stays, so the light turns with the
// camera as in a real 2D game. The camera is the same for every direction and every frame of a variant (one zoom, one look-at
// point), so the sprite never changes size while it turns: a first pass measures what every frame draws, the zoom and the look-at
// point are fitted to it, and a second pass draws the pixels that are kept. A frame is captured every 1/fps seconds of simulated time
// of each clip. The premultiplied pixels the GPU leaves become straight alpha; with `pixelSize` the picture is drawn larger, reduced
// to the cell by area and given hard edges, and `palette` limits the colours.
#include "assets_bake_directions.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <format>
#include <optional>
#include <set>

#include "assets_bake_directions_prefab.h"
#include "assets_bake_shared.h"
#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/runtime/engine.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/serialize.h"
#include "fa/scene/skeleton.h"
#include "fa/tooling/model_variants.h"
#include "fa/tooling/palette.h"
#include "fa/tooling/pixel_art.h"
#include "fa/tooling/style_guide.h"
#include "headless_run.h"
#include "setup_internal.h"
#include "sheet_checks.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "assets.bake_directions";
constexpr int kMaxFramesPerSheet = 1024;               // cells of one sheet
constexpr int kMaxCellsTotal = 4096;                   // cells of every sheet of one call
constexpr int kMaxSheetSide = 16384;                   // pixels
constexpr std::uint64_t kMaxSheetPixels = 1ull << 26;  // 64 million pixels (256 MB of RGBA) in one sheet
constexpr std::uint64_t kMaxPassBytes = 512ull << 20;  // what one pass keeps of the pictures it drew
// Pixels the call draws and reads back from the GPU in one pass, cells x canvas x canvas over every variant (the fit passes and the
// kept one each draw them again): a count, so the time it takes does not depend on the machine, and far below what the 900 s of
// the child process of a bake allows on a slow GPU.
constexpr std::uint64_t kMaxCallPixels = 1ull << 29;
constexpr int kMaxCanvas = 2048;  // pixels drawn on a side: size * pixelSize
constexpr int kMaxFitPasses = 6;  // passes that measure and fit the zoom: a deterministic count
constexpr double kPi = 3.14159265358979323846;
const char* const kStillClip = "idle";

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kCommand, pointer, what, hint);
}

// ---- directions ---------------------------------------------------------------------------------------------------------------

const char* const kWinds[16] = {"s", "sse", "se", "ese", "e", "ene", "ne", "nne",
                                "n", "nnw", "nw", "wnw", "w", "wsw", "sw", "ssw"};

std::vector<int> wind_indices(int count) {
    std::vector<int> out;
    if (count == 2) return {4, 12};  // the two sides: e and w
    for (int i = 0; i < 16; i += 16 / std::max(1, count)) out.push_back(i);
    return out;
}

// ---- arguments ----------------------------------------------------------------------------------------------------------------

struct VariantSpec {
    std::string name;
    Json knobs = Json::object();
};

struct Spec {
    std::string model;
    bool isDocument = false;  // a .model.json (knobs apply); otherwise a .glb / .gltf
    std::string out;
    int directions = 8;
    double angle = 30;
    bool perspective = false;
    bool clipsGiven = false;
    std::vector<std::string> clips;
    double fps = 12;
    int size = 0;
    int pixelSize = 1;
    bool pixelArt = false;  // `pixelSize` was given: one texel per pixel, hard edges
    std::string palette;
    Json knobs = Json::object();
    std::vector<VariantSpec> variants;
    DirectionsPrefabOptions prefab;
    bool overwrite = false;
};

int int_in(const Json& a, const char* key, int lo, int hi, const std::string& hint) {
    const Json& v = a[key];
    if (!v.is_number_integer() || v.get<long long>() < lo || v.get<long long>() > hi)
        bad(std::string("/") + key, std::format("expected a whole number from {} to {}.", lo, hi), hint);
    return int(v.get<long long>());
}

std::string project_path(const std::string& pointer, const std::string& given, const char* what, const char* example) {
    auto norm = fs::normalize_checked(given);
    if (!norm.ok() || norm->empty())
        bad(pointer, "'" + given + "' is not a path inside the project (" + what + ").",
            std::string("Use a project-relative path such as ") + example + ".");
    return *norm;
}

Spec parse_spec(const Json& a) {
    if (!a.is_object())
        fail("invalid_argument", std::string(kCommand) + " expects an object.",
             "See the description of the command for the fields.");
    check_arg_keys(kCommand, a, "",
                   {"model", "out", "directions", "angle", "projection", "clips", "fps", "size", "pixelSize", "palette",
                    "knobs", "variants", "prefab", "overwrite", "ai", "author", "license"});
    Spec s;
    if (!a.contains("model") || !a["model"].is_string())
        bad("/model", "expected the project path of the model as a string.",
            "A model document (\"assets/models/knight.model.json\") or a glTF (\"assets/models/knight.glb\").");
    s.model = project_path("/model", a["model"].get<std::string>(), "the model", "\"assets/models/knight.glb\"");
    const std::string ext = to_lower(s.model);
    if (ends_with(ext, ".model.json"))
        s.isDocument = true;
    else if (!ends_with(ext, ".glb") && !ends_with(ext, ".gltf"))
        bad("/model", "'" + s.model + "' is not a model: it must end in .model.json, .glb or .gltf.",
            "Make a model document with model.create, or import a glTF with assets.import.");
    if (!a.contains("out") || !a["out"].is_string())
        bad("/out", "expected where to write the sheet: a project path under assets/ ending in .png.",
            "Example: \"assets/sprites/knight.png\". With `variants` each sheet is <out without .png>_<variant "
            "name>.png.");
    s.out = project_path("/out", a["out"].get<std::string>(), "the sheet", "\"assets/sprites/knight.png\"");
    if (!starts_with(s.out, "assets/") || to_lower(fs::extension(s.out)) != ".png")
        bad("/out", "'" + s.out + "' must be under assets/ and end in .png.",
            "Use a path such as \"assets/sprites/knight.png\".");

    if (a.contains("directions") && !a["directions"].is_null()) {
        const Json& v = a["directions"];
        const bool ok = v.is_number_integer() && (v == 1 || v == 2 || v == 4 || v == 8 || v == 16);
        if (!ok)
            bad("/directions", "expected 1, 2, 4, 8 or 16, got " + describe_json_value(v) + ".",
                "1 = south only, 2 = east and west, 4 = s, e, n, w, 8 adds the diagonals, 16 the 16-wind names. 8 is "
                "the default.");
        s.directions = int(v.get<long long>());
    }
    if (a.contains("angle") && !a["angle"].is_null()) {
        const Json& v = a["angle"];
        if (!v.is_number() || !(v.get<double>() >= 0 && v.get<double>() <= 90))
            bad("/angle",
                "expected the camera elevation as a number of degrees from 0 to 90, got " + describe_json_value(v) +
                    ".",
                "0 = a side view, 30 = the default, 45 = isometric-like, 90 = straight down (top-down).");
        s.angle = v.get<double>();
    }
    if (a.contains("projection") && !a["projection"].is_null()) {
        const Json& v = a["projection"];
        const std::vector<std::string> names = {"orthographic", "perspective"};
        if (!v.is_string() || (v != "orthographic" && v != "perspective"))
            bad("/projection", "expected \"orthographic\" or \"perspective\", got " + describe_json_value(v) + ".",
                (v.is_string() ? did_you_mean(v.get<std::string>(), names) + " " : std::string()) +
                    "Orthographic (the default) keeps parallel lines parallel, as isometric art does.");
        s.perspective = v == "perspective";
    }
    if (a.contains("clips") && !a["clips"].is_null()) {
        const Json& v = a["clips"];
        if (!v.is_array())
            bad("/clips", "expected a list of clip names, got " + describe_json_value(v) + ".",
                "Example: [\"idle\", \"walk\"]. Leave it out to bake every clip of the model; [] bakes one still "
                "frame.");
        s.clipsGiven = true;
        std::set<std::string> seen;
        for (std::size_t i = 0; i < v.size(); ++i) {
            if (!v[i].is_string() || v[i].get<std::string>().empty())
                bad("/clips/" + std::to_string(i), "expected a clip name as text.",
                    "The names are the animations of the glTF.");
            if (!seen.insert(v[i].get<std::string>()).second)
                bad("/clips/" + std::to_string(i), "'" + v[i].get<std::string>() + "' is listed twice.",
                    "List each clip once.");
            s.clips.push_back(v[i].get<std::string>());
        }
    }
    if (a.contains("fps") && !a["fps"].is_null()) {
        const Json& v = a["fps"];
        if (!v.is_number() || !(v.get<double>() >= 1 && v.get<double>() <= 240))
            bad("/fps", "expected frames per second from 1 to 240, got " + describe_json_value(v) + ".",
                "12 is the default; it cannot be more than the project's fixed rate (60 by default).");
        s.fps = v.get<double>();
    }
    if (!a.contains("size") || a["size"].is_null())
        bad("/size", "missing: the size of one cell in pixels (a square).",
            "Example: 64 for a 64x64 sprite; with `pixelSize` this is the size of the final pixel-art sprite.");
    s.size = int_in(a, "size", 4, 1024, "The cell is size x size pixels.");
    if (a.contains("pixelSize") && !a["pixelSize"].is_null()) {
        s.pixelSize =
            int_in(a, "pixelSize", 1, 16,
                   "How many drawn pixels become one pixel of the sprite (the model is drawn at size * pixelSize).");
        s.pixelArt = true;
    }
    if (std::int64_t(s.size) * s.pixelSize > kMaxCanvas)
        bad(s.pixelArt ? "/pixelSize" : "/size",
            std::format("the model would be drawn at {} x {} pixels ({} x {}); the most is {} on a side.",
                        s.size * s.pixelSize, s.size * s.pixelSize, s.size, s.pixelSize, kMaxCanvas),
            "Lower `size` or `pixelSize`.");
    if (a.contains("palette") && !a["palette"].is_null()) {
        if (!a["palette"].is_string() || a["palette"].get<std::string>().empty())
            bad("/palette",
                "expected the name of a palette, its project path or \"style\", got " +
                    describe_json_value(a["palette"]) + ".",
                "Example: \"pc16\", \"assets/palettes/sunset.gpl\" or \"style\" (the palette of assets.json style).");
        s.palette = a["palette"].get<std::string>();
    }
    if (a.contains("knobs") && !a["knobs"].is_null()) {
        if (!a["knobs"].is_object())
            bad("/knobs", "expected an object {knob: value}, got " + describe_json_value(a["knobs"]) + ".",
                "Example: {\"height\": 3}. model.info lists the knobs of a document.");
        s.knobs = a["knobs"];
    }
    if (a.contains("variants") && !a["variants"].is_null()) {
        const Json& v = a["variants"];
        if (!v.is_array() || v.empty() || v.size() > std::size_t(kModelVariantsMax))
            bad("/variants",
                std::format("expected a list of 1 to {} variants {{name, knobs}}, got {}.", kModelVariantsMax,
                            describe_json_value(v)),
                "Example: "
                "[{\"name\":\"small\",\"knobs\":{\"height\":2}},{\"name\":\"tall\",\"knobs\":{\"height\":5}}].");
        std::set<std::string> names;
        for (std::size_t i = 0; i < v.size(); ++i) {
            const std::string at = "/variants/" + std::to_string(i);
            if (!v[i].is_object())
                bad(at, "expected {name, knobs}.", "Example: {\"name\":\"tall\",\"knobs\":{\"height\":5}}.");
            check_arg_keys(kCommand, v[i], at, {"name", "knobs"});
            VariantSpec vs;
            const std::string name =
                v[i].contains("name") && v[i]["name"].is_string() ? v[i]["name"].get<std::string>() : std::string();
            const bool safe = !name.empty() && name.size() <= 40 && std::all_of(name.begin(), name.end(), [](char c) {
                return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' ||
                       c == '-';
            });
            if (!safe)
                bad(at + "/name", "expected a name of 1 to 40 letters, digits, '_' or '-'.",
                    "The name ends the file name of the variant's sheet: <out without .png>_<name>.png.");
            if (!names.insert(to_lower(name)).second)
                bad(at + "/name",
                    "'" + name +
                        "' is already the name of another variant (names are compared without case, as file names are "
                        "on Windows).",
                    "Give every variant its own name.");
            vs.name = name;
            if (v[i].contains("knobs") && !v[i]["knobs"].is_null()) {
                if (!v[i]["knobs"].is_object())
                    bad(at + "/knobs", "expected an object {knob: value}.", "Example: {\"height\": 3}.");
                vs.knobs = v[i]["knobs"];
            }
            s.variants.push_back(std::move(vs));
        }
    }
    if (s.isDocument && !s.clips.empty())
        bad("/clips", "'" + s.model + "' is a model document: it has no animation clips.",
            "Leave `clips` out to bake one still frame, or bake a .glb / .gltf that has clips.");
    if (!s.isDocument && (!s.knobs.empty() || !s.variants.empty()))
        bad(s.knobs.empty() ? "/variants" : "/knobs",
            "knobs and variants belong to a model document, and '" + s.model + "' is a glTF.",
            "Bake a .model.json, or leave `knobs` and `variants` out.");
    if (a.contains("overwrite") && !a["overwrite"].is_null()) {
        if (!a["overwrite"].is_boolean())
            bad("/overwrite", "expected true or false.", "true replaces the sheets that already exist.");
        s.overwrite = a["overwrite"].get<bool>();
    }
    s.prefab = parse_directions_prefab(kCommand, a, s.angle);
    return s;
}

std::string sheet_path_of(const Spec& spec, const VariantSpec* variant) {
    if (!variant) return spec.out;
    return spec.out.substr(0, spec.out.size() - 4) + "_" + variant->name + ".png";
}

// ---- the model ----------------------------------------------------------------------------------------------------------------

struct ClipInfo {
    std::string name;  // as the model calls it ("idle" for the still frame)
    int frames = 1;
    bool animated = false;  // a clip of the model played on its Animator
};

struct Prepared {
    std::string name;             // the variant, "" without `variants`
    std::string sheetPath;        // project-relative
    Json knobs = Json::object();  // {knob: value} as drawn
    Json recipeKnobs;             // what the recipe passes as `knobs` (null: none)
    std::string meshPath;         // what MeshRenderer.mesh draws (a glTF, the model's own or a temporary one)
    std::array<double, 3> lo{}, hi{}, centre{};
    double radius = 0;  // of the sphere around the centre that holds every vertex
    double roundness =
        0;  // largest (x/a)^2 + (z/b)^2 of the vertices over the half extents of the box on the ground (1 round, 2 a box)
    std::vector<ClipInfo> clips;
    bool hasAnimator = false;
};

struct TempFiles {
    std::vector<stdfs::path> files;
    ~TempFiles() {
        for (const stdfs::path& f : files) {
            std::error_code ec;
            stdfs::remove(f, ec);
        }
    }
};

std::string tag_of(const std::string& text) {  // FNV-1a: a stable short name for the temporary files of one call
    std::uint64_t h = 1469598103934665603ull;
    for (char c : text) h = (h ^ std::uint8_t(c)) * 1099511628211ull;
    return std::format("{:08x}", std::uint32_t(h ^ (h >> 32)));
}

// A hash of everything of a mesh that is drawn (geometry, UVs, colours, submeshes and their materials): the temporary model of a
// bake is named by it, so a mesh that differs never gets the name of another, and a mesh that repeats gets the same one.
std::string mesh_hash(const MeshData& m) {
    std::uint64_t h = 1469598103934665603ull;
    auto bytes = [&h](const void* data, std::size_t n) {
        const auto* b = static_cast<const std::uint8_t*>(data);
        for (std::size_t i = 0; i < n; ++i) h = (h ^ b[i]) * 1099511628211ull;
    };
    auto vec = [&](const auto& v) {
        const std::uint64_t n = v.size();
        bytes(&n, sizeof n);
        if (!v.empty()) bytes(v.data(), v.size() * sizeof(v[0]));
    };
    auto text = [&](const std::string& t) {
        const std::uint64_t n = t.size();
        bytes(&n, sizeof n);
        bytes(t.data(), t.size());
    };
    vec(m.positions);
    vec(m.normals);
    vec(m.uvs);
    vec(m.colors);
    vec(m.indices);
    for (const MeshSubmesh& sub : m.submeshes) {
        const MeshMaterial& mat = sub.material;
        text(mat.name);
        text(mat.texture);
        if (!mat.metalRoughTexture.empty() || !mat.normalTexture.empty() || !mat.occlusionTexture.empty() ||
            !mat.emissiveTexture.empty()) {  // only then, so a mesh without them keeps its hash
            for (MeshMap map : kMeshMaps) text(mesh_map_path(mat, map));
            const float strengths[2] = {mat.normalScale, mat.occlusionStrength};
            bytes(strengths, sizeof strengths);
        }
        text(sub.part);
        const float colour[8] = {mat.color.r,    mat.color.g,    mat.color.b,    mat.color.a,
                                 mat.emissive.r, mat.emissive.g, mat.emissive.b, mat.alphaCutoff};
        bytes(colour, sizeof colour);
        const float mr[2] = {mat.metallic.value_or(-1.0f), mat.roughness.value_or(-1.0f)};
        bytes(mr, sizeof mr);
        const std::uint32_t range[2] = {sub.start, sub.count};
        bytes(range, sizeof range);
        const std::uint8_t flags[3] = {mat.doubleSided, mat.blend, mat.clip};
        bytes(flags, sizeof flags);
    }
    return std::format("{:016x}", h);
}

void bounds_of(const std::vector<std::array<double, 3>>& points, Prepared& p) {
    p.lo = p.hi = points.front();
    for (const auto& q : points)
        for (int i = 0; i < 3; ++i) {
            p.lo[i] = std::min(p.lo[i], q[i]);
            p.hi[i] = std::max(p.hi[i], q[i]);
        }
    for (int i = 0; i < 3; ++i) p.centre[i] = (p.lo[i] + p.hi[i]) / 2;
    double r2 = 0;
    for (const auto& q : points) {
        double d2 = 0;
        for (int i = 0; i < 3; ++i) d2 += (q[i] - p.centre[i]) * (q[i] - p.centre[i]);
        r2 = std::max(r2, d2);
    }
    p.radius = std::sqrt(r2);
    const double a = (p.hi[0] - p.lo[0]) / 2, b = (p.hi[2] - p.lo[2]) / 2;
    double round2 = 0;
    for (const auto& q : points) {
        const double dx = a > 1e-9 ? (q[0] - p.centre[0]) / a : 0, dz = b > 1e-9 ? (q[2] - p.centre[2]) / b : 0;
        round2 = std::max(round2, dx * dx + dz * dz);
    }
    p.roundness = round2;
}

Prepared prepare_variant(const std::string& projectDir, const Spec& spec, const VariantSpec* variant, std::size_t index,
                         const std::string& tag, TempFiles& temp) {
    Prepared p;
    p.name = variant ? variant->name : std::string();
    p.sheetPath = sheet_path_of(spec, variant);
    std::vector<std::array<double, 3>> points;
    if (spec.isDocument) {
        Json merged = spec.knobs;
        if (variant)
            for (auto it = variant->knobs.begin(); it != variant->knobs.end(); ++it) merged[it.key()] = it.value();
        Json args = Json::object({{"path", spec.model}});
        if (!merged.empty()) args["knobs"] = merged;
        LoadedModelMesh loaded = load_model_mesh(kCommand, projectDir, args);
        const MeshData& m = loaded.mesh;
        for (std::size_t i = 0; i + 2 < m.positions.size(); i += 3)
            points.push_back({double(m.positions[i]), double(m.positions[i + 1]), double(m.positions[i + 2])});
        if (points.empty() || m.indices.empty())
            fail("invalid_argument", "The model '" + spec.model + "' builds no triangles, so there is nothing to draw.",
                 "model.check says what is wrong; a box is {\"op\":\"box\"}.");
        if (loaded.knobs.is_array())
            for (const Json& k : loaded.knobs) p.knobs[k.value("name", std::string())] = k.value("value", Json());
        if (!merged.empty()) p.recipeKnobs = merged;
        // The name holds the process id (two child processes of one project never share a file) and a hash of the mesh (knobs,
        // colours, UVs and submeshes included): a long-lived process (the editor, the MCP server) that bakes with other knobs gets
        // another name, not the mesh the store cached under the old one, and the same bake twice reuses one name instead of a new
        // cache entry per call.
        const std::string glb = std::format(".factoria/tmp/bake_directions_{}_{}_p{}_{}.glb", tag, index,
                                            setup_detail::current_process_id(), mesh_hash(m));
        auto saved = save_mesh_glb(m, glb);
        if (!saved.ok())
            fail("failed", "Cannot write the temporary model the bake draws: " + saved.error().message,
                 saved.error().hint);
        p.meshPath = *saved;
        temp.files.push_back(project_file(projectDir, *saved));
    } else {
        stdfs::path file = project_file(projectDir, spec.model);
        std::error_code ec;
        if (!stdfs::is_regular_file(file, ec))
            fail("not_found", "'" + spec.model + "' does not exist.",
                 "Check the path of the model; import a glTF with assets.import.");
        auto geometry = load_mesh_geometry(spec.model);
        if (!geometry.ok())
            fail("invalid_argument", "Cannot read '" + spec.model + "': " + geometry.error().message,
                 geometry.error().hint);
        for (const Vec3& v : (*geometry)->positions) points.push_back({double(v.x), double(v.y), double(v.z)});
        if (points.empty() || (*geometry)->indices.empty())
            fail("invalid_argument", "The model '" + spec.model + "' has no triangles, so there is nothing to draw.",
                 "Is it an empty glTF? Import the model again with assets.import.");
        p.meshPath = spec.model;
        auto skeleton = load_skeleton(spec.model);
        if (!skeleton.ok())
            fail("invalid_argument", "Cannot read the animations of '" + spec.model + "': " + skeleton.error().message,
                 skeleton.error().hint);
        const std::vector<std::string> names = (*skeleton)->clip_names();
        std::vector<std::string> wanted = spec.clipsGiven ? spec.clips : names;
        for (std::size_t i = 0; i < wanted.size(); ++i) {
            const int at = (*skeleton)->find_clip(wanted[i]);
            if (at < 0)
                bad("/clips/" + std::to_string(i), "the model '" + spec.model + "' has no clip '" + wanted[i] + "'.",
                    names.empty()
                        ? std::string("The model has no animations: leave `clips` out to bake one still frame.")
                        : did_you_mean(wanted[i], names) + " Clips of the model: " + join(names, ", ") + ".");
            ClipInfo c;
            c.name = wanted[i];
            c.animated = true;
            const double duration = std::max(0.0, double((*skeleton)->clips[std::size_t(at)].duration));
            c.frames = int(std::clamp(std::lround(duration * spec.fps), 1L,
                                      long(kMaxFramesPerSheet) + 1));  // a looping clip ends where it began
            p.clips.push_back(std::move(c));
        }
        p.hasAnimator = !p.clips.empty();
    }
    if (p.clips.empty()) p.clips.push_back({kStillClip, 1, false});
    bounds_of(points, p);
    if (!(p.radius > 0))
        fail("invalid_argument", "The model '" + spec.model + "' is a single point: it has no size to draw.",
             "Give it some volume.");
    return p;
}

// ---- the camera, the light and the scene -----------------------------------------------------------------------------------------

struct Setup {
    bool perspective = false;
    double angle = 30;  // degrees above the horizon
    double distance = 1;
    double lightEuler[3] = {0, 0, 0};
};

struct View {
    double half = 1;            // half the visible height at the look-at point, world units
    double off[3] = {0, 0, 0};  // the look-at point, relative to the middle of the model's box
};

double round6d(double v) { return round6(v); }

Json num3(double x, double y, double z) { return Json::array({round6d(x), round6d(y), round6d(z)}); }

// The camera's axes in the world: right, up and back (the direction from the look-at point to the camera).
void camera_axes(double angleDeg, double right[3], double up[3], double back[3]) {
    const double a = angleDeg * kPi / 180.0;
    right[0] = 1, right[1] = 0, right[2] = 0;
    up[0] = 0, up[1] = std::cos(a), up[2] = -std::sin(a);
    back[0] = 0, back[1] = std::sin(a), back[2] = std::cos(a);
}

// The Euler angles (pitch, yaw) of a directional light whose light travels along `forward` (a unit vector in the world).
void light_euler(const double forward[3], double out[3]) {
    out[0] = std::asin(std::clamp(forward[1], -1.0, 1.0)) * 180.0 / kPi;
    out[1] = std::atan2(-forward[0], -forward[2]) * 180.0 / kPi;
    out[2] = 0;
}

// The light comes from `lightDegrees` on the picture (counter-clockwise from the right, 90 = up), raised 55 degrees towards the viewer, so the faces that look at the camera are lit too.
Setup make_setup(const Spec& spec, const Prepared& p, double lightDegrees) {
    Setup s;
    s.perspective = spec.perspective;
    s.angle = spec.angle;
    s.distance = p.radius * 4.0;
    double right[3], up[3], back[3];
    camera_axes(spec.angle, right, up, back);
    const double d = lightDegrees * kPi / 180.0, e = 55.0 * kPi / 180.0;
    const double cx = std::cos(d) * std::cos(e), cy = std::sin(d) * std::cos(e), cz = std::sin(e);
    double toward[3], forward[3];
    for (int i = 0; i < 3; ++i) {
        toward[i] = cx * right[i] + cy * up[i] + cz * back[i];
        forward[i] = -toward[i];
    }
    light_euler(forward, s.lightEuler);
    return s;
}

Json build_scene(const Prepared& p, const Setup& s, const View& view, double yaw, bool clipPlays) {
    double right[3], up[3], back[3];
    camera_axes(s.angle, right, up, back);
    double pos[3];
    for (int i = 0; i < 3; ++i) pos[i] = view.off[i] + back[i] * s.distance;
    Json camera = Json::object();
    camera["projection"] = s.perspective ? "perspective" : "orthographic";
    camera["clearColor"] = Json::array({0, 0, 0, 0});
    camera["areaCulling"] = false;
    if (s.perspective) {
        camera["fov"] = round6d(2.0 * std::atan2(view.half, s.distance) * 180.0 / kPi);
        camera["nearPlane"] = round6d(s.distance * 0.25);
        camera["farPlane"] = round6d(s.distance * 3.0);
        camera["clear"] =
            false;  // a perspective camera that clears draws the sky: a camera that draws nothing clears instead
        camera["depth"] = 1;
    } else {
        camera["orthoSize"] = round6d(view.half);
    }
    Json entities = Json::array();
    if (s.perspective)
        entities.push_back(Json::object(
            {{"id", "bake_clear"},
             {"components", Json::object({{"Transform", Json::object({{"position", Json::array({0, 0, 10})}})},
                                          {"Camera", Json::object({{"orthoSize", 1},
                                                                   {"clearColor", Json::array({0, 0, 0, 0})},
                                                                   {"depth", 0},
                                                                   {"showTags", Json::array({"bake_nothing"})}})}})}}));
    entities.push_back(Json::object(
        {{"id", "bake_camera"},
         {"components", Json::object({{"Transform", Json::object({{"position", num3(pos[0], pos[1], pos[2])},
                                                                  {"rotation", num3(-s.angle, 0, 0)}})},
                                      {"Camera", camera}})}}));
    entities.push_back(Json::object(
        {{"id", "bake_light"},
         {"components", Json::object({{"Transform", Json::object({{"rotation", num3(s.lightEuler[0], s.lightEuler[1],
                                                                                    s.lightEuler[2])}})},
                                      {"Light", Json::object({{"type", "directional"}, {"intensity", 1.0}})}})}}));
    Json model =
        Json::object({{"Transform", Json::object({{"position", num3(-p.centre[0], -p.centre[1], -p.centre[2])}})},
                      {"MeshRenderer", Json::object({{"mesh", p.meshPath}})}});
    if (clipPlays) model["Animator"] = Json::object({{"loop", true}});
    entities.push_back(
        Json::object({{"id", "bake_turn"},
                      {"components", Json::object({{"Transform", Json::object({{"rotation", num3(0, yaw, 0)}})}})},
                      {"children", Json::array({Json::object({{"id", "bake_model"}, {"components", model}})})}}));
    return Json::object({{"format", "factoria.scene/1"},
                         {"settings", Json::object({{"ambientLight", Json::array({0.4, 0.4, 0.4, 1})}})},
                         {"entities", entities}});
}

// Where a point of the model lands on the canvas, in pixels from its top-left corner (the ground point of the pivot uses it).
void project_point(const Setup& s, const View& view, const std::array<double, 3>& centred, int canvas, double& px,
                   double& py) {
    double right[3], up[3], back[3];
    camera_axes(s.angle, right, up, back);
    double x = 0, y = 0, z = 0;
    for (int i = 0; i < 3; ++i) {
        const double rel = centred[std::size_t(i)] - view.off[i];
        x += rel * right[i];
        y += rel * up[i];
        z += rel * back[i];
    }
    double nx = x / view.half, ny = y / view.half;
    if (s.perspective) {
        const double scale = s.distance / (s.distance - z);
        nx *= scale;
        ny *= scale;
    }
    px = canvas / 2.0 + nx * canvas / 2.0;
    py = canvas / 2.0 - ny * canvas / 2.0;
}

// ---- one pass: every clip, every frame, every direction ----------------------------------------------------------------------------

struct PassResult {
    std::vector<std::vector<Crop>> frames;  // [clip * directions + direction][frame], when the pass keeps its pictures
    bool any = false;
    int x0 = 0, y0 = 0, x1 = 0, y1 = 0;  // the box of everything drawn, in canvas pixels (x1, y1 exclusive)
};

struct Player {
    Engine& engine;
    const std::string& projectDir;
    const std::string& sceneRel;
    const stdfs::path& sceneFile;
    int canvas;
    double fixedHz;
    bool first = true;
};

PassResult run_pass(Player& pl, const Spec& spec, const Prepared& p, const Setup& s, const View& view,
                    const std::vector<double>& yaws, bool keep) {
    PassResult out;
    if (keep) out.frames.resize(p.clips.size() * yaws.size());
    std::string err;
    for (std::size_t ci = 0; ci < p.clips.size(); ++ci) {
        const ClipInfo& clip = p.clips[ci];
        const Json scene = build_scene(p, s, view, 0, clip.animated);
        if (!pl.engine.load_scene_json(scene, spec.model, &err))
            fail("invalid_argument", "Cannot load the model '" + spec.model + "' for baking: " + err,
                 "Is it a valid model? model.check (a document) or project.validate (a glTF) say what is wrong.");
        pl.engine.step(1);
        World& world = pl.engine.world();
        const Entity turn = world.find_by_id("bake_turn");
        if (clip.animated) {
            const Entity model = world.find_by_id("bake_model");
            Animator* an = model.is_null() ? nullptr : world.get<Animator>(model);
            if (!an) fail("failed", "The animator of the model '" + spec.model + "' did not start.");
            Result<void> r = animator_play(world, model, clip.name, 0.0f);
            if (!r.ok())
                fail("invalid_argument", "Cannot play the clip '" + clip.name + "': " + r.error().message,
                     r.error().hint);
            an->time = an->rt.lastTime = 0.0f;
            an->playing = true;
            update_animators(world, 0.0f);  // the pose of time 0 without advancing it
        }
        long stepped = 0;
        for (int f = 0; f < clip.frames; ++f) {
            const long target = std::lround(f * pl.fixedHz / spec.fps);
            if (target > stepped) pl.engine.step(int(target - stepped));
            stepped = target;
            for (std::size_t di = 0; di < yaws.size(); ++di) {
                if (Transform* t = world.get<Transform>(turn)) t->rotation = Vec3{0.0f, float(yaws[di]), 0.0f};
                Image img;
                if (!pl.engine.capture_scaled(img, 1.0, &err)) {
                    if (pl.first && err.find("No renderer") != std::string::npos)
                        fail(
                            "no_gpu",
                            "Baking draws with the GPU, and this computer has no graphics device the engine can use. " +
                                err,
                            "Run it on a machine with a GPU (Metal, Direct3D 11, OpenGL); a Linux CI needs Mesa's EGL "
                            "(llvmpipe).");
                    fail("failed", "Cannot capture frame " + std::to_string(f) + " of '" + clip.name + "': " + err);
                }
                pl.first = false;
                if (img.width != pl.canvas || img.height != pl.canvas)
                    fail("failed",
                         std::format("The engine drew {}x{} pixels where {}x{} were asked.", img.width, img.height,
                                     pl.canvas, pl.canvas),
                         "A project whose factoria.json sets a low resolution or a render scale draws at its own size; "
                         "bake from a project that draws at the display size.");
                Crop crop;
                tight_crop(img, crop);
                if (!crop.empty()) {
                    if (!out.any) {
                        out.x0 = crop.x0;
                        out.y0 = crop.y0;
                        out.x1 = crop.x0 + crop.w;
                        out.y1 = crop.y0 + crop.h;
                        out.any = true;
                    }
                    out.x0 = std::min(out.x0, crop.x0);
                    out.y0 = std::min(out.y0, crop.y0);
                    out.x1 = std::max(out.x1, crop.x0 + crop.w);
                    out.y1 = std::max(out.y1, crop.y0 + crop.h);
                }
                if (keep) out.frames[ci * yaws.size() + di].push_back(std::move(crop));
            }
        }
    }
    (void)pl.projectDir;
    return out;
}

// ---- the pixels of a cell --------------------------------------------------------------------------------------------------------------

struct PixelRules {
    int size = 0;
    int pixelSize = 1;
    bool pixelArt = false;
    std::optional<RgbPalette> palette;
};

Image finish_cell(const Crop& crop, int canvas, const PixelRules& rules) {
    Image big;
    big.width = big.height = canvas;
    big.rgba.assign(std::size_t(canvas) * canvas * 4, 0);
    for (int y = 0; y < crop.h; ++y)
        for (int x = 0; x < crop.w; ++x)
            unpremultiply(&crop.rgba[(std::size_t(y) * crop.w + x) * 4],
                          &big.rgba[(std::size_t(crop.y0 + y) * canvas + crop.x0 + x) * 4]);
    Image cell = canvas == rules.size ? std::move(big) : pixel_area_downscale(big, rules.size, rules.size);
    if (rules.pixelArt) {
        for (std::size_t i = 0; i < cell.rgba.size(); i += 4) {  // hard edges: a pixel is there or it is not
            if (cell.rgba[i + 3] >= 128) {
                cell.rgba[i + 3] = 255;
            } else {
                cell.rgba[i] = cell.rgba[i + 1] = cell.rgba[i + 2] = cell.rgba[i + 3] = 0;
            }
        }
    } else {
        bleed_colour(cell);
    }
    if (rules.palette) {
        cell = quantize_to_palette(cell, *rules.palette);
        for (std::size_t i = 0; i < cell.rgba.size(); i += 4)
            if (cell.rgba[i + 3] == 0) cell.rgba[i] = cell.rgba[i + 1] = cell.rgba[i + 2] = 0;
    }
    return cell;
}

// ---- the whole bake ---------------------------------------------------------------------------------------------------------------------

std::uint64_t sat_mul(std::uint64_t a, std::uint64_t b) { return (b != 0 && a > UINT64_MAX / b) ? UINT64_MAX : a * b; }
std::uint64_t sat_add(std::uint64_t a, std::uint64_t b) { return a > UINT64_MAX - b ? UINT64_MAX : a + b; }

std::optional<RgbPalette> load_palette_arg(const std::string& projectDir, const Spec& spec) {
    if (spec.palette.empty()) return std::nullopt;
    if (spec.palette == "style") {
        StyleParse style = load_style_guide(projectDir);
        if (!style.guide.palette || style.guide.palette->empty())
            bad("/palette", "\"style\" asks for the palette of assets.json style, and the project's style has none.",
                "Set one with the style guide (style.palette), or name a palette: \"pc16\", \"grey8\" or a project "
                "file.");
        return *style.guide.palette;
    }
    auto read = read_palette(spec.palette);
    if (!read.ok()) bad("/palette", read.error().message, read.error().hint);
    return to_rgb_palette(*read);
}

// Everything that can be decided without the GPU: the arguments, the files that would be written and the size of the work.
struct Plan {
    Spec spec;
    std::vector<const VariantSpec*> variants;  // one entry (null) without `variants`
};

Plan make_plan(const std::string& projectDir, const Json& a) {
    Plan plan;
    plan.spec = parse_spec(a);
    const Spec& spec = plan.spec;
    if (spec.variants.empty())
        plan.variants.push_back(nullptr);
    else
        for (const VariantSpec& v : spec.variants) plan.variants.push_back(&v);
    ProjectRootGuard root(projectDir);
    {
        std::error_code ec;
        if (!stdfs::is_regular_file(project_file(projectDir, spec.model), ec))
            fail("not_found", "The model '" + spec.model + "' does not exist.",
                 spec.isDocument
                     ? "Make one with model.create, or check the path (model.info lists the knobs of a document)."
                     : "Check the path of the model; import a glTF with assets.import.");
    }
    for (const VariantSpec* v : plan.variants) {
        const std::string rel = sheet_path_of(spec, v);
        const stdfs::path file = project_write_file(projectDir, rel);
        std::error_code ec;
        if (!spec.overwrite && stdfs::exists(file, ec))
            fail("exists", "'" + rel + "' already exists.",
                 "Pass overwrite: true to replace it, or choose another `out`.");
        if (spec.prefab.enabled) {
            const std::string prefabRel = directions_prefab_path(spec.prefab, rel, v ? v->name : std::string());
            const stdfs::path prefabFile = project_write_file(projectDir, prefabRel);
            if (!spec.overwrite && stdfs::exists(prefabFile, ec))
                fail("exists", "The prefab '" + prefabRel + "' already exists.",
                     "Pass overwrite: true to replace it (and what was changed in it by hand), or give the prefab "
                     "another `out`.");
        }
    }
    return plan;
}

DirectionsBake bake_all(const std::string& projectDir, const Json& a) {
    Plan plan = make_plan(projectDir, a);
    const Spec& spec = plan.spec;
    ProjectRootGuard root(projectDir);
    require_usable_manifest(projectDir);
    const std::optional<RgbPalette> palette = load_palette_arg(projectDir, spec);
    StyleParse style = load_style_guide(projectDir);
    const double lightDegrees = style.guide.lightDirection.value_or(135.0);

    TempFiles temp;
    const std::string tag = tag_of(projectDir + "|" + spec.out);
    std::vector<Prepared> variants;
    for (std::size_t i = 0; i < plan.variants.size(); ++i)
        variants.push_back(prepare_variant(projectDir, spec, plan.variants[i], i, tag, temp));

    for (const Prepared& v : variants)
        check_directions_prefab_footprint(kCommand, spec.prefab, v.lo, v.hi, spec.model, spec.angle);
    const double texelsPerUnit = style.guide.texelsPerUnit.value_or(1.0);
    const double unitsPerPixel = texelsPerUnit > 0 ? 1.0 / texelsPerUnit : 1.0;

    // The size of the work, in cells, before anything is drawn.
    const std::vector<std::string> dirNames = direction_names(spec.directions);
    const std::vector<double> yaws = direction_yaws(spec.directions);
    const int canvas = spec.size * spec.pixelSize;
    std::uint64_t cellsTotal = 0, drawnPixels = 0;
    for (const Prepared& v : variants) {
        std::uint64_t frames = 0;
        for (const ClipInfo& c : v.clips) frames += std::uint64_t(c.frames);
        const std::uint64_t cells = frames * dirNames.size();
        if (cells > std::uint64_t(kMaxFramesPerSheet))
            bad(spec.clipsGiven ? "/clips" : "/directions",
                std::format("the sheet{} would have {} cells ({} frames of the clips x {} directions); the most is {}.",
                            v.name.empty() ? "" : " of '" + v.name + "'", cells, frames, dirNames.size(),
                            kMaxFramesPerSheet),
                "Bake fewer clips or directions, or lower `fps` (a clip takes duration x fps frames).");
        if (sat_mul(cells, sat_mul(std::uint64_t(canvas), std::uint64_t(canvas) * 4)) > kMaxPassBytes)
            bad("/size",
                std::format("the pictures of {} cells drawn at {} x {} pixels would take more than {} MB.", cells,
                            canvas, canvas, kMaxPassBytes >> 20),
                "Lower `size` or `pixelSize`, or bake fewer clips or directions.");
        cellsTotal += cells;
        drawnPixels = sat_add(drawnPixels, sat_mul(cells, sat_mul(std::uint64_t(canvas), std::uint64_t(canvas))));
    }
    if (drawnPixels > kMaxCallPixels)
        bad("/size",
            std::format(
                "the call would draw {} cells of {} x {} pixels ({} million pixels in each of up to {} passes); the "
                "most is {} million.",
                cellsTotal, canvas, canvas, drawnPixels >> 20, kMaxFitPasses + 1, kMaxCallPixels >> 20),
            "Lower `size` or `pixelSize`, or bake fewer variants, clips or directions per call.");
    if (cellsTotal > std::uint64_t(kMaxCellsTotal))
        bad("/variants",
            std::format("the call would draw {} cells in all; the most is {}.", cellsTotal, kMaxCellsTotal),
            "Bake fewer variants, clips or directions per call.");

    // The headless engine, with the camera of the first variant to start from.
    const std::string sceneRel = ".factoria/tmp/bake_directions_" + tag + ".scene.json";
    TempScene tempScene;
    tempScene.file = project_file(projectDir, sceneRel);
    Setup firstSetup = make_setup(spec, variants.front(), lightDegrees);
    {
        View v;
        v.half = variants.front().radius * 1.5;
        std::string err;
        if (!tooling_detail::write_file(tempScene.file, build_scene(variants.front(), firstSetup, v, 0, false).dump(2),
                                        &err))
            fail("failed", "Cannot write the scene the bake starts from: " + err);
    }
    EngineConfig cfg = tooling_detail::headless_engine_config(projectDir, sceneRel, true, RenderMode::OnDemand);
    cfg.width = canvas;
    cfg.height = canvas;
    cfg.seed = 1;
    Engine engine;
    std::string err;
    if (!engine.init(cfg, nullptr, &err)) fail("failed", "Cannot start the engine that draws the model: " + err);
    struct Shutdown {
        Engine& e;
        ~Shutdown() { e.shutdown(); }
    } shutdown{engine};
    const double fixedHz = 1.0 / engine.fixed_dt();
    if (spec.fps > fixedHz + 1e-9)
        bad("/fps",
            std::format("asks for {} frames per second, and the simulation steps {} times per second: some frames "
                        "would repeat.",
                        spec.fps, fixedHz),
            "Use a fps of at most " + std::to_string(int(fixedHz)) +
                " (fixedHz in factoria.json is the simulation rate).");

    PixelRules rules;
    rules.size = spec.size;
    rules.pixelSize = spec.pixelSize;
    rules.pixelArt = spec.pixelArt;
    rules.palette = palette;
    const int padding = spec.pixelArt ? 0 : 1;
    const int margin = spec.pixelSize;  // one pixel of the sprite stays clear around the model

    DirectionsBake result;
    Player player{engine, projectDir, sceneRel, tempScene.file, canvas, fixedHz};
    for (std::size_t vi = 0; vi < variants.size(); ++vi) {
        const Prepared& v = variants[vi];
        const std::string label = v.name.empty() ? "'" + spec.model + "'" : "variant '" + v.name + "'";
        Setup setup = make_setup(spec, v, lightDegrees);

        // ---- fit the camera: one zoom and one look-at point for every direction and frame
        // A clip moves the model out of its bind pose, so a first view with room to spare is measured and then zoomed in on what it drew.
        bool animated = false;
        for (const ClipInfo& c : v.clips) animated = animated || c.animated;
        View view;
        view.half = v.radius * (animated ? 2.5 : 1.05);
        if (spec.perspective) view.half *= setup.distance / (setup.distance - v.radius);
        bool zoomedIn = false;
        for (int pass = 0; pass < kMaxFitPasses; ++pass) {
            PassResult r = run_pass(player, spec, v, setup, view, yaws, false);
            if (!r.any)
                fail("empty", "Nothing was drawn: every frame of " + label + " is empty.",
                     "The model needs triangles in front of the camera; model.check and model.preview show what it "
                     "builds.");
            if (r.x0 <= 0 || r.y0 <= 0 || r.x1 >= canvas ||
                r.y1 >= canvas) {  // cut by the picture: its real size is not known yet
                view.half *= zoomedIn ? 1.15 : 2.0;
                continue;
            }
            double right[3], up[3], back[3];
            camera_axes(setup.angle, right, up, back);
            // Aim at the middle of what was drawn, and zoom so that it fills the cell with a margin.
            const double cx = (r.x0 + r.x1) / 2.0, cy = (r.y0 + r.y1) / 2.0;
            const double du = (cx - canvas / 2.0) / (canvas / 2.0) * view.half,
                         dv = -(cy - canvas / 2.0) / (canvas / 2.0) * view.half;
            const double extent = std::max(r.x1 - r.x0, r.y1 - r.y0) / 2.0 + margin;
            View next = view;
            for (int i = 0; i < 3; ++i) next.off[i] += du * right[i] + dv * up[i];
            next.half = view.half * extent / (canvas / 2.0);
            const bool settled = std::abs(next.half - view.half) <= view.half * 2.0 / canvas;
            view = next;
            zoomedIn = true;
            if (settled) break;
        }

        // ---- the pass that keeps its pictures
        PassResult kept = run_pass(player, spec, v, setup, view, yaws, true);
        if (!kept.any)
            fail("empty", "Nothing was drawn: every frame of " + label + " is empty.",
                 "model.preview shows what the model builds.");
        const bool fits = !(kept.x0 <= 0 || kept.y0 <= 0 || kept.x1 >= canvas || kept.y1 >= canvas);
        if (!fits)
            result.warnings.push_back("The model of " + label +
                                      " reaches the edge of the picture the bake draws, so it may be cut: "
                                      "bake it with fewer clips, or make `size` larger.");

        // ---- the sheet
        const std::size_t entries = v.clips.size() * yaws.size();
        int maxFrames = 1;
        for (const ClipInfo& c : v.clips) maxFrames = std::max(maxFrames, c.frames);
        const bool stills = maxFrames == 1;
        const int columns = stills ? int(yaws.size()) : maxFrames;
        const int total = stills ? int(entries) : int(entries) * maxFrames;
        const int rows = (total + columns - 1) / columns;
        const int pitch = spec.size + 2 * padding;
        if (std::int64_t(columns) * pitch > kMaxSheetSide || std::int64_t(rows) * pitch > kMaxSheetSide ||
            sat_mul(std::uint64_t(columns) * std::uint64_t(pitch), std::uint64_t(rows) * std::uint64_t(pitch)) >
                kMaxSheetPixels)
            bad("/size",
                std::format("the sheet would be {}x{} pixels ({} cells of {}x{}); the most is {} on a side and {} "
                            "million pixels.",
                            columns * pitch, rows * pitch, total, spec.size, spec.size, kMaxSheetSide,
                            kMaxSheetPixels >> 20),
                "Lower `size`, bake fewer clips or directions, or lower `fps`.");
        Image sheet;
        sheet.width = columns * pitch;
        sheet.height = rows * pitch;
        sheet.rgba.assign(std::size_t(sheet.width) * sheet.height * 4, 0);
        std::vector<SheetClip> sheetClips;
        std::vector<std::string> clipNames;
        // Only what the checks after the loop need is kept: the frames of the first direction of each animated clip (the loop
        // seam). Every other cell is in the sheet already and is let go at once, so the pictures never exist twice.
        std::vector<std::vector<Image>> seamFrames(v.clips.size());
        std::vector<std::uint8_t> silhouette;  // where the first clip's first frame is solid, from any direction
        if (spec.prefab.enabled) silhouette.assign(std::size_t(spec.size) * std::size_t(spec.size), 0);
        std::vector<std::string> emptyEntries, edgeEntries;
        for (std::size_t ci = 0; ci < v.clips.size(); ++ci)
            for (std::size_t di = 0; di < yaws.size(); ++di) {
                const std::size_t e = ci * yaws.size() + di;
                const int start = stills ? int(e) : int(e) * maxFrames;
                const std::string name = v.clips[ci].name + "_" + dirNames[di];
                const int n = int(kept.frames[e].size());
                sheetClips.push_back({name, start, start + n - 1, spec.fps, true});
                clipNames.push_back(name);
                bool allEmpty = true, touchesEdge = false;
                for (int f = 0; f < n; ++f) {
                    Image cell = finish_cell(kept.frames[e][std::size_t(f)], canvas, rules);
                    if (ci == 0 && f == 0 && !silhouette.empty())
                        for (std::size_t i = 0; i < silhouette.size(); ++i)
                            if (cell.rgba[i * 4 + 3] >= 128) silhouette[i] = 1;
                    allEmpty = allEmpty && picture_is_empty(cell);
                    touchesEdge = touchesEdge || touches_edge(cell);
                    const int index = start + f;
                    const int col = index % columns, row = index / columns;
                    const int cx = padding + col * pitch, cy = padding + row * pitch;
                    for (int y = 0; y < cell.height; ++y)
                        std::copy_n(&cell.rgba[std::size_t(y) * cell.width * 4], std::size_t(cell.width) * 4,
                                    &sheet.rgba[(std::size_t(cy + y) * sheet.width + cx) * 4]);
                    if (di == 0 && v.clips[ci].animated) seamFrames[ci].push_back(std::move(cell));
                }
                kept.frames[e].clear();
                kept.frames[e].shrink_to_fit();
                if (allEmpty) emptyEntries.push_back(name);
                if (touchesEdge) edgeEntries.push_back(name);
            }
        if (!emptyEntries.empty())
            result.warnings.push_back("Nothing is drawn in " + list_frames(emptyEntries) + " of " + label +
                                      ": the model is out of the camera's view from there.");
        if (!edgeEntries.empty() && fits)
            result.warnings.push_back("The model touches the edge of the cell in " + list_frames(edgeEntries) + " of " +
                                      label + ": it may be cut. Make `size` larger.");
        for (std::size_t ci = 0; ci < v.clips.size(); ++ci) {
            if (!v.clips[ci].animated) continue;
            std::vector<const Image*> frames;
            for (const Image& im : seamFrames[ci]) frames.push_back(&im);
            // The frames of a glTF clip are drawn as the file animates them: the mending is in the model, not in a `progress`.
            if (auto w =
                    loop_seam_warning(frames, " of clip \"" + v.clips[ci].name + "\"",
                                      "The clips of a glTF are drawn as the file animates them: make the last pose of "
                                      "the clip lead into its first in the model, or play the sheet's clip once "
                                      "(SpriteAnimator.mode \"once\") if it is not a cycle."))
                result.warnings.push_back(*w);
        }
        seamFrames.clear();

        bool opaque = true;
        for (std::size_t i = 3; i < sheet.rgba.size() && opaque; i += 4) opaque = sheet.rgba[i] == 255;
        std::vector<std::uint8_t> png = opaque ? encode_png_rgb(sheet) : encode_png(sheet);
        const stdfs::path file = project_write_file(projectDir, v.sheetPath);  // written below, with its recipe

        // ---- the manifest: the sheet, the provenance and the recipe
        DirectionsSheet info;
        info.variant = v.name;
        info.path = v.sheetPath;
        info.knobs = v.knobs;
        info.boundsMin = v.lo;
        info.boundsMax = v.hi;
        info.cellWidth = info.cellHeight = spec.size;
        info.fps = spec.fps;
        info.directions = dirNames;
        info.clips = clipNames;
        info.angle = spec.angle;
        info.pixelArt = spec.pixelArt;
        info.pixelsPerUnit = round6(double(spec.size) / (2.0 * view.half));
        info.footprintRoundness = round6(v.roundness);
        info.silhouette = std::move(silhouette);
        {
            double px = 0, py = 0;
            project_point(setup, view, {0, v.lo[1] - v.centre[1], 0}, canvas, px, py);
            info.pivot = {round6(std::clamp(px / canvas, 0.0, 1.0)), round6(std::clamp(py / canvas, 0.0, 1.0))};
        }
        Json sheetEntry = sheet_entry(columns, rows, spec.size, spec.size, total, sheetClips, padding, info.pivot);
        sheetEntry["directions"] = dirNames;
        sheetEntry["baked"] = Json::object({{"from", spec.model},
                                            {"angle", spec.angle},
                                            {"projection", spec.perspective ? "perspective" : "orthographic"},
                                            {"knobs", v.knobs}});
        info.sheet = sheetEntry;

        const bool ai = a.contains("ai") ? tooling_detail::arg_bool(a, "ai", false) : [&] {
            const Json e = assets::entry(spec.model);
            return e.is_object() && e.contains("provenance") && e["provenance"].is_object() &&
                   e["provenance"].value("ai", false);
        }();
        const std::string author = tooling_detail::arg_string(a, "author", false, ai ? "" : "factoria");
        const std::string license = tooling_detail::arg_string(a, "license", false, "CC0-1.0");
        Json recipeArgs = recipe_args(a, {{"model", recipe_path(spec.model)},
                                          {"out", v.sheetPath},
                                          {"variants", Json()},
                                          {"knobs", v.recipeKnobs.is_null() ? Json() : v.recipeKnobs}});
        const std::string prefabRel =
            spec.prefab.enabled ? directions_prefab_path(spec.prefab, v.sheetPath, v.name) : std::string();
        if (spec.prefab.enabled) recipeArgs["prefab"] = directions_prefab_recipe(spec.prefab, prefabRel);
        Json provenance = Json::object(
            {{"origin", "generated"},
             {"ai", ai},
             {"kind", "image"},
             {"provider", "factoria assets.bake_directions"},
             {"license", license},
             {"notes",
              std::format("Baked from '{}' in {} direction(s) at {} degrees, {} projection, {} cells of {}x{} px.",
                          spec.model, dirNames.size(), round6(spec.angle),
                          spec.perspective ? "perspective" : "orthographic", total, spec.size, spec.size)},
             {"date", assets::today()},
             {"source", spec.model}});
        if (!author.empty()) provenance["author"] = author;
        std::vector<std::string> inputs = {spec.model};
        if (!spec.palette.empty() && spec.palette != "style") {
            std::error_code ec;
            if (stdfs::is_regular_file(project_file(projectDir, spec.palette), ec))
                inputs.push_back(recipe_path(spec.palette));
        }
        provenance["recipe"] = make_recipe(projectDir, kCommand, recipeArgs, inputs);
        {  // the sheet carries its recipe (assets.inspect reads it; assets.regenerate runs it when assets.json has none)
            std::string werr;
            if (!write_png_with_recipe(file, std::move(png), provenance["recipe"], &werr)) fail("failed", werr);
        }
        auto r = assets::update_entry(v.sheetPath, [&](Json& e) {
            e.erase("analysis");
            e["sheet"] = sheetEntry;
            e["provenance"] = provenance;
        });
        if (!r.ok())
            fail("failed", "The sheet was written, but assets.json was not updated: " + r.error().message,
                 r.error().hint);
        embed_recorded_source(projectDir, v.sheetPath);  // the sheet carries its provenance too

        // ---- the prefab: written last, when the sheet and its record are in place
        if (spec.prefab.enabled) {
            const Json doc = build_directions_prefab(spec.prefab, info, unitsPerPixel, result.warnings);
            std::string perr;
            if (!tooling_detail::write_file(project_write_file(projectDir, prefabRel), dump_scene_json(doc), &perr))
                fail("failed",
                     "The sheet was baked and recorded, but the prefab '" + prefabRel +
                         "' could not be written: " + perr,
                     "Check that the folder is writable and the file is not open in another program, then call again "
                     "with overwrite: true.");
            info.prefab = prefabRel;
            info.silhouette.clear();
            info.silhouette.shrink_to_fit();
        }
        if (result.image.empty()) result.image = fs::path_to_utf8(file);
        result.sheets.push_back(std::move(info));
    }
    return result;
}

}  // namespace

std::vector<std::pair<std::string, std::string>> directions_files_written(const Json& args) {
    if (!args.is_object())
        fail("invalid_argument", std::string(kCommand) + " expects an object.",
             "See the description of the command for the fields.");
    const Spec spec = parse_spec(args);
    std::vector<std::pair<std::string, std::string>> out;
    if (spec.variants.empty()) {
        out.push_back({"/out", spec.out});
        if (spec.prefab.enabled)
            out.push_back({"/prefab", directions_prefab_path(spec.prefab, spec.out, std::string())});
        return out;
    }
    for (std::size_t i = 0; i < spec.variants.size(); ++i) {
        const std::string sheet = sheet_path_of(spec, &spec.variants[i]);
        out.push_back({"/variants/" + std::to_string(i), sheet});
        if (spec.prefab.enabled)
            out.push_back({"/prefab", directions_prefab_path(spec.prefab, sheet, spec.variants[i].name)});
    }
    return out;
}

namespace {

Json directions_command(const std::string& projectDir, const Json& a) {
    // The arguments and the files are judged here, before the GPU is asked for.
    (void)make_plan(projectDir, a);
    if (gfx_device_active()) return bake_in_child(projectDir, a, kCommand);
    DirectionsBake bake = bake_directions_run(projectDir, a);
    Json sheets = Json::array();
    for (const DirectionsSheet& s : bake.sheets) {
        Json entry = Json::object({{"path", s.path},
                                   {"clips", s.clips},
                                   {"directions", s.directions},
                                   {"cell", Json::object({{"w", s.cellWidth}, {"h", s.cellHeight}})},
                                   {"pivot", Json::array({s.pivot[0], s.pivot[1]})},
                                   {"frames", s.sheet.value("frames", 0)}});
        if (!s.variant.empty()) entry["variant"] = s.variant;
        if (!s.prefab.empty()) entry["prefab"] = s.prefab;
        sheets.push_back(entry);
    }
    Json result = Json::object({{"sheets", sheets}, {"warnings", bake.warnings}});
    if (!bake.sheets.empty()) {
        const DirectionsSheet& first = bake.sheets.front();
        std::vector<std::string> next = sheet_next_steps(first.path, first.sheet, first.fps);
        next.push_back(std::format("The clips are named <clip>_<direction> (the compass names in `directions`): play "
                                   "the one that matches the way the character "
                                   "faces with SpriteAnimator.play. The ground point of the model is the pivot [{}, "
                                   "{}] of every cell, counted from the top-left "
                                   "corner of the cell. Sprite.pivot counts from the bottom-left corner: set it to "
                                   "[{}, {}] to put the entity's position there.",
                                   first.pivot[0], first.pivot[1], first.pivot[0], round6(1.0 - first.pivot[1])));
        if (!first.prefab.empty())
            next.push_back(std::format(
                "The prefab '{}' puts the sheet, a collider and a shadow caster on one entity; it starts on the clip "
                "'{}'. Choose the clip of the facing "
                "at run time by name: <clip>_<direction>, where the directions are {} (each {} degrees clockwise from "
                "the camera-facing one, s). "
                "Place it with scene.spawn {{\"prefab\": ...}} or a scene entry {{\"prefab\": ...}}.",
                first.prefab, first.clips.empty() ? std::string() : first.clips.front(), join(first.directions, ", "),
                round6(360.0 / double(std::max<std::size_t>(1, first.directions.size())))));
        next.push_back("Make it again after changing the model with assets.regenerate (the recipe is in the provenance "
                       "of assets.json).");
        result["nextSteps"] = next;
    }
    if (!bake.image.empty()) result["$image"] = Json::object({{"path", bake.image}, {"mimeType", "image/png"}});
    return result;
}

}  // namespace

std::vector<std::string> direction_names(int count) {
    std::vector<std::string> out;
    for (int i : wind_indices(count)) out.push_back(kWinds[i]);
    return out;
}

std::vector<double> direction_yaws(int count) {
    std::vector<double> out;
    for (int i : wind_indices(count)) out.push_back(22.5 * i);
    return out;
}

DirectionsBake bake_directions_run(const std::string& projectDir, const Json& args) {
    return bake_all(projectDir, args);
}

void register_bake_directions_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Bake a 3D model (a model document with knobs, or a glTF with clips) from 1 to 16 compass "
                   "directions (1, 2, 4, 8 or 16) into a sprite sheet: "
                   "for 2D, top-down and isometric games, with an optional pixel-art grid and palette.";
    info.description =
        "Draws the model with the engine's own renderer (its real materials, one directional light, the glTF's "
        "animation clips) from "
        "`directions` compass directions and writes one PNG sprite sheet per variant under assets/, with its `sheet` "
        "entry, "
        "provenance and recipe in assets.json. The model turns and the camera stays, so the light stays on the same "
        "side of "
        "the picture, as in a real 2D game; direction s shows the model's +Z side to the camera, e turns it to face "
        "the right of "
        "the picture, n away from the camera, w to the left. Example: "
        "{\"model\":\"assets/models/knight.glb\",\"out\":\"assets/sprites/knight.png\",\"directions\":8,\"angle\":30,"
        "\"size\":64,\"pixelSize\":2,\"palette\":\"pc16\",\"prefab\":true}" FA_COMMAND_DETAILS
        "Directions: 1 = s; 2 = e, w; 4 = s, e, n, w; 8 = s, se, e, ne, n, nw, w, sw; 16 = the 16-wind names in lower "
        "case (s, sse, "
        "se, ese, e, ene, ne, nne, n, nnw, nw, wnw, w, wsw, sw, ssw). Each (clip, direction) is a clip of the sheet "
        "entry named "
        "<clip>_<direction> (a clip with several frames starts on a new row), and the entry gains `directions` (the "
        "names) "
        "and `baked` ({from, angle, projection, knobs}). A glTF bakes every clip it has (`clips` picks some; frames = "
        "duration x "
        "`fps`); a model document, or a glTF with no clips, bakes one still frame named idle. `angle` is the camera's "
        "elevation: "
        "0 = side view, 30 = default, 90 = straight down. One camera zoom and one look-at point are fitted to "
        "everything the "
        "variant draws (every clip, direction and frame), so the sprite keeps its size while it turns; the cell is "
        "size x size "
        "pixels and the ground point of the model is the sheet's `pivot`. With `pixelSize` the model is drawn at size "
        "x pixelSize, "
        "reduced to the cell by area and given hard edges (alpha 0 or 255), so one texel is one pixel; `palette` (a "
        "built-in name, "
        "a project file or \"style\") limits the colours to it. The light comes from the style guide's lightDirection "
        "(default "
        "135, upper left). `variants` bakes a kit: one sheet per variant, <out without .png>_<name>.png, the "
        "document's knobs "
        "overridden by `knobs` and then by the variant's. Needs a GPU, like assets.bake_sheet, and runs in a child "
        "process when "
        "this one already holds the graphics device. `prefab` also writes <sheet without .png>.prefab.json "
        "(factoria.prefab/1) per "
        "sheet: a Sprite (pivot at the ground point) and a SpriteAnimator on the sheet's first clip, a Collider2D from "
        "the model's "
        "footprint (topdown: its ground rectangle as is; isometric: the depth foreshortened by sin(angle); side: the "
        "body, standing "
        "on the pivot), and a ShadowCaster2D polygon traced from the baked silhouette; the recipe records it, so "
        "assets.regenerate "
        "makes both. The result lists `sheets` ({path, clips, directions, cell, pivot, frames, variant?, prefab?}) and "
        "`warnings` "
        "(a direction that draws nothing, a model that touches the cell edge, a clip whose loop shows a seam).";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"model", "out", "size"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"model", Json::object({{"type", "string"},
                                       {"description", "The model to bake, project-relative: a model document "
                                                       "(.model.json) or a glTF (.glb, .gltf)."}})},
               {"out",
                Json::object(
                    {{"type", "string"},
                     {"description",
                      "Where to write the PNG sheet, under assets/ and ending in .png. With `variants` each sheet is "
                      "<out without .png>_<variant name>.png."}})},
               {"directions", Json::object({{"type", "integer"},
                                            {"enum", Json::array({1, 2, 4, 8, 16})},
                                            {"default", 8},
                                            {"description", "How many compass directions: 1 = s, 2 = e and w, 4 = s e "
                                                            "n w, 8 adds the diagonals, 16 the 16 winds."}})},
               {"angle", Json::object({{"type", "number"},
                                       {"minimum", 0},
                                       {"maximum", 90},
                                       {"default", 30},
                                       {"description", "Camera elevation in degrees: 0 = side view, 30 = a typical 2D "
                                                       "RPG, 45 = isometric-like, 90 = straight down."}})},
               {"projection", Json::object({{"type", "string"},
                                            {"enum", Json::array({"orthographic", "perspective"})},
                                            {"default", "orthographic"},
                                            {"description", "orthographic keeps parallel lines parallel (isometric "
                                                            "art); perspective shrinks what is far."}})},
               {"clips",
                Json::object({{"type", "array"},
                              {"items", Json::object({{"type", "string"}})},
                              {"description", "The clips of the glTF to bake. Absent: all of them (one still frame "
                                              "\"idle\" when it has none); [] bakes the still frame."}})},
               {"fps", Json::object({{"type", "number"},
                                     {"minimum", 1},
                                     {"maximum", 240},
                                     {"default", 12},
                                     {"description", "Frames per second of the clips (at most the project's fixed "
                                                     "rate, 60 by default); also the clips' speed in the sheet."}})},
               {"size", Json::object({{"type", "integer"},
                                      {"minimum", 4},
                                      {"maximum", 1024},
                                      {"description",
                                       "Pixels on a side of one cell (a square), the size of the final sprite."}})},
               {"pixelSize",
                Json::object({{"type", "integer"},
                              {"minimum", 1},
                              {"maximum", 16},
                              {"description",
                               "Pixel-art mode: the model is drawn at size x pixelSize and reduced to size by area, "
                               "then given hard edges "
                               "(alpha 0 or 255), so one texel is one pixel. size x pixelSize is at most 2048."}})},
               {"palette",
                Json::object({{"type", "string"},
                              {"description", "Limits the colours: a built-in palette name (pc16, grey8...), the "
                                              "project path of a palette file or "
                                              "image, or \"style\" for the palette of assets.json style."}})},
               {"knobs", Json::object({{"type", "object"},
                                       {"description", "A model document's knob values {name: value}; the same for "
                                                       "every variant unless it overrides them."}})},
               {"variants",
                Json::object(
                    {{"type", "array"},
                     {"minItems", 1},
                     {"maxItems", kModelVariantsMax},
                     {"description", "A kit: one sheet per variant of the model document."},
                     {"items",
                      Json::object(
                          {{"type", "object"},
                           {"required", Json::array({"name"})},
                           {"additionalProperties", false},
                           {"properties",
                            Json::object(
                                {{"name",
                                  Json::object(
                                      {{"type", "string"},
                                       {"description", "Letters, digits, '_' and '-': ends the sheet's file name."}})},
                                 {"knobs", Json::object({{"type", "object"},
                                                         {"description",
                                                          "Knob values of this variant, over `knobs`."}})}})}})}})},
               {"prefab",
                Json::object(
                    {{"description",
                      "true or an object: also write a prefab per sheet (<sheet without .png>.prefab.json) with a "
                      "Sprite and SpriteAnimator, a "
                      "Collider2D from the model's footprint and a ShadowCaster2D traced from the silhouette."},
                     {"oneOf",
                      Json::array(
                          {Json::object({{"type", "boolean"}}),
                           Json::object(
                               {{"type", "object"},
                                {"additionalProperties", false},
                                {"properties",
                                 Json::object(
                                     {{"kind",
                                       Json::object({{"type", "string"},
                                                     {"description", "How the camera sees the ground: topdown (the "
                                                                     "collider is the ground rectangle as is), "
                                                                     "isometric (its depth is foreshortened by "
                                                                     "sin(angle)) or side (a body box standing on "
                                                                     "the pivot). Absent: from `angle`: 60 or more "
                                                                     "topdown, 20 to 60 isometric, less side."}})},
                                      {"collider", Json::object({{"type", "string"},
                                                                 {"description",
                                                                  "The Collider2D shape: auto, box, circle, capsule or "
                                                                  "none. auto (default): a circle for a "
                                                                  "round, near-square footprint, a "
                                                                  "capsule for a long round one, a box otherwise. none "
                                                                  "writes no collider."}})},
                                      {"out", Json::object({{"type", "string"},
                                                            {"x-fa-path", "write"},
                                                            {"description",
                                                             "Where to write the prefab, ending in .prefab.json. "
                                                             "Absent: next to the sheet. With "
                                                             "`variants` each prefab is <out without "
                                                             ".prefab.json>_<variant name>.prefab.json."}})}})}})})}})},
               {"overwrite",
                Json::object({{"type", "boolean"},
                              {"default", false},
                              {"description", "Replace the sheets (and their prefabs) when they already exist."}})},
               {"ai", Json::object({{"type", "boolean"},
                                    {"description", "Override the AI disclosure. Default: true when the model is "
                                                    "recorded as AI-made in assets.json."}})},
               {"author",
                Json::object({{"type", "string"}, {"description", "Who gets the credit in the provenance record."}})},
               {"license", Json::object({{"type", "string"},
                                         {"default", "CC0-1.0"},
                                         {"description", "License of the sheets for the provenance record."}})}})}});
    mark_paths(info.inputSchema, "write", {"out"});
    mark_paths(info.inputSchema, "read", {"model"});
    registry.add(info, [projectDir](const Json& args) { return directions_command(projectDir, args); });
    // A PNG and its assets.json entry in the project; the child process of a busy GPU is this command again.
    declare_command_capabilities(registry, {{kCommand, capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
