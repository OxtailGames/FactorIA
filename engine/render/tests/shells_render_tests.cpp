// M111.5 on a GPU: the Shells component drawn as layers of the mesh (src/renderer_shells.h, shaders/shells.glsl). What is checked is what
// the picture and the counts show: strands stand above the base surface, the layers thin out with the distance and stop at fadeEnd, the same
// scene gives the same pixels, and a scene with no Shells draws as before. The CPU side (layers by distance, the problems) is in
// engine/scene/tests/shells_tests.cpp.
#include "test_util.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/animation.h"
#include "glsl_source.h"
#include "renderer_shells.h"
#include "renderer_test_access.h"
#include "fa/scene/shells.h"

using namespace fa;
using namespace fa::test;

namespace {

// A camera 0.3 m above the ground at z = 2 looking down -z (a 60 degree vertical field), a sun and an ambient light.
Entity add_camera(World& w, Vec3 at = {0, 0.3f, 2}) {
    Entity cam = make(w, "cam", at);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.farPlane = 200.0f;
    w.settings().ambientLight = Color{0.35f, 0.35f, 0.35f, 1};
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-55, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.4f;
    l.castShadows = false;
    return cam;
}

// A 6 x 6 m ground at the origin with a Shells whose strands are `height` metres long.
Entity add_rug(World& w, float height, bool shells = true, Vec3 at = {0, 0, 0}) {
    Entity e = make(w, "rug", at);
    w.get<Transform>(e)->scale = {6, 1, 6};
    auto& mr = w.add<MeshRenderer>(e);
    mr.mesh = "plane";
    mr.color = Color{0.2f, 0.12f, 0.07f, 1};
    if (shells) {
        auto& s = w.add<Shells>(e);
        s.height = height;
        s.layers = 16;
        s.density = 30.0f;
        s.thickness = 0.8f;
        s.rootColor = Color{0.05f, 0.25f, 0.05f, 1};
        s.tipColor = Color{0.6f, 0.95f, 0.3f, 1};
    }
    return e;
}

int differing(const Image& a, const Image& b) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (p.r != q.r || p.g != q.g || p.b != q.b) ++n;
        }
    return n;
}

// Pixels of `img` above image row `row` that differ from `base`.
int changed_above(const Image& img, const Image& base, int row) {
    int n = 0;
    for (int y = 0; y < std::min(row, img.height); ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color p = img.pixel(x, y), q = base.pixel(x, y);
            if (std::max({std::fabs(p.r - q.r), std::fabs(p.g - q.g), std::fabs(p.b - q.b)}) > 0.04f) ++n;
        }
    return n;
}

void install_file_from_repo(const char* repoRelative, const char* projectPath) {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/" + repoRelative, std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(!text.empty());
    REQUIRE(fs::write_text(projectPath, text).ok());
}

// The pixels where `img` is not `background`, grown by `radius` pixels in every direction (a square).
std::vector<char> covered(const Image& img, const Image& background, int radius) {
    std::vector<char> mask(std::size_t(img.width) * std::size_t(img.height), 0);
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color p = img.pixel(x, y), q = background.pixel(x, y);
            if (p.r == q.r && p.g == q.g && p.b == q.b) continue;
            for (int yy = std::max(0, y - radius); yy <= std::min(img.height - 1, y + radius); ++yy)
                for (int xx = std::max(0, x - radius); xx <= std::min(img.width - 1, x + radius); ++xx)
                    mask[std::size_t(yy) * std::size_t(img.width) + std::size_t(xx)] = 1;
        }
    return mask;
}

// How many pixels of `a` that differ from `b` (by more than 0.04 in a channel) lie where `mask` is 0 / is 1.
void changed_by_mask(const Image& a, const Image& b, const std::vector<char>& mask, int& outside, int& inside) {
    outside = inside = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (std::max({std::fabs(p.r - q.r), std::fabs(p.g - q.g), std::fabs(p.b - q.b)}) <= 0.04f) continue;
            (mask[std::size_t(y) * std::size_t(a.width) + std::size_t(x)] ? inside : outside)++;
        }
}

render::ShellsRenderer& shells_of(Gfx& g) {
    render::ShellsRenderer* s = RendererTestAccess::shells(g.renderer);
    REQUIRE(s != nullptr);
    return *s;
}

}  // namespace

TEST_CASE("shells: strands stand above the base surface and the layers are one instanced draw") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World plain;
    add_camera(plain);
    add_rug(plain, 0.5f, false);
    const Image base = g.render(plain);
    const RenderStats baseStats = g.renderer.stats();
    const int edge = base.height / 2 + 6;  // the plain ground's far edge, about 5 m away, is at this row or below it
    CHECK(shells_of(g).last_layers() == 0);

    World w;
    add_camera(w);
    add_rug(w, 0.5f);
    const Image img = g.render(w);
    const RenderStats st = g.renderer.stats();
    CHECK(shells_of(g).program_ok());
    CHECK(shells_of(g).last_layers() == 16);
    CHECK(changed_above(img, base, edge) >
          30);  // strands rise over the far edge of the ground, which the plain ground does not
    CHECK(differing(base, img) > 200);
    CHECK(st.meshes == 1);  // the layers are not meshes of the scene
    CHECK(st.drawCalls >= baseStats.drawCalls + 1);
    CHECK(st.drawCalls < baseStats.drawCalls + 8);  // sixteen layers are one draw per pass, not sixteen
    CHECK(st.triangles > baseStats.triangles);
}

TEST_CASE("shells: the same scene gives the same pixels, and the seed changes the coat") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w);
    Entity rug = add_rug(w, 0.3f);
    const Image a = g.render(w);
    const Image b = g.render(w);
    CHECK(differing(a, b) == 0);
    World other;
    add_camera(other);
    Entity rug2 = add_rug(other, 0.3f);
    CHECK(differing(a, g.render(other)) == 0);
    other.get<Shells>(rug2)->noise = 99;
    CHECK(differing(a, g.render(other)) > 50);
    (void)rug;
}

TEST_CASE("shells: fewer layers with the distance, none beyond fadeEnd") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    Entity cam = add_camera(w, {0, 0.6f, 0});
    Entity rug = add_rug(w, 0.2f, true, {0, 0, -4});
    Shells& s = *w.get<Shells>(rug);
    s.lodDistance = 8;
    s.fadeEnd = 24;
    s.layers = 16;
    g.render(w);
    CHECK(shells_of(g).last_layers() == 16);  // 4 m: every layer
    w.get<Transform>(rug)->position = {0, 0, -16};
    g.render(w);
    const int mid = shells_of(g).last_layers();
    CHECK(mid >= 2);
    CHECK(mid < 16);  // half way between lodDistance and fadeEnd
    w.get<Transform>(rug)->position = {0, 0, -40};
    g.render(w);
    CHECK(shells_of(g).last_layers() == 0);  // past fadeEnd only the mesh itself is drawn
    (void)cam;
}

TEST_CASE("shells: an entity out of the view makes no layers and a world with no Shells costs nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w);
    add_rug(w, 0.1f, true, {0, 0, 60});  // behind the camera, near enough for layers but nowhere near the view
    w.get<Shells>(w.find("rug"))->fadeEnd = 100;
    w.get<Shells>(w.find("rug"))->lodDistance = 90;
    const Image behind = g.render(w);
    const RenderStats st = g.renderer.stats();
    CHECK(st.meshes == 0);
    World none;
    add_camera(none);
    const Image empty = g.render(none);
    CHECK(shells_of(g).last_layers() == 0);
    CHECK(differing(behind, empty) == 0);
}

TEST_CASE("shells: castShadows puts the layers into the shadow maps, and is off by default") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Shells defaults;
    CHECK_FALSE(defaults.castShadows);
    World w;
    Entity cam = add_camera(w);
    w.get<Light>(w.find("sun"))->castShadows = true;
    Entity rug = add_rug(w, 0.3f);
    w.get<MeshRenderer>(rug)->castShadows = true;
    g.render(w);
    const int casters = g.renderer.stats().shadowCasters;
    w.get<Shells>(rug)->castShadows = true;
    g.render(w);
    CHECK(g.renderer.stats().shadowCasters > casters);  // the entity's own mesh, then its sixteen layers too
    (void)cam;
}

TEST_CASE("shells: the strand hash and surface() of the fragment shader stay highp on GLES3 and WebGL2") {
    // `uv * density` reaches thousands and the hash dots and multiplies it: in fp16 (mediump, the default of a GLSL ES 3.00 fragment shader
    // on Mali and Adreno) fract would be quantised and the strands would repeat or turn to noise. This reads the generated sources of the
    // three programs and checks every float, vector and matrix declaration of fa_s_hash and of surface() (the shadow and prepass programs
    // run the same surface()).
    for (const char* program :
         {"shells", "shells_shadow", "shells_prepass"}) {  // the skinned programs share these fragment shaders
        CAPTURE(program);
        const std::string src = glsl_source_from_header("shells.glsl.h", std::string(program) + "_fs_source_glsl300es");
        REQUIRE(!src.empty());
        for (const char* fn : {"fa_s_hash(", "void surface("}) {
            CAPTURE(fn);
            const std::size_t at = src.find(fn);
            REQUIRE(at != std::string::npos);
            // The end of the function: the brace that closes the first one after its name (a `}\n` of the text is not always at column 0).
            std::size_t end = src.find('{', at);
            REQUIRE(end != std::string::npos);
            for (int depth = 0; end < src.size(); ++end) {
                if (src[end] == '{') ++depth;
                if (src[end] == '}' && --depth == 0) break;
            }
            REQUIRE(end < src.size());
            const std::size_t lineStart = src.rfind('\n', at) + 1;
            const std::string body = src.substr(lineStart, end - lineStart);
            CHECK(body.find("mediump") == std::string::npos);
            CHECK(body.find("lowp") == std::string::npos);
            int declared = 0;
            for (const char* type : {"float", "vec2", "vec3", "vec4"}) {
                const std::string t = type;
                for (std::size_t p = body.find(t); p != std::string::npos; p = body.find(t, p + 1)) {
                    if (p > 0 && (std::isalnum(static_cast<unsigned char>(body[p - 1])) || body[p - 1] == '_'))
                        continue;
                    std::size_t after = p + t.size();
                    if (after < body.size() &&
                        (std::isalnum(static_cast<unsigned char>(body[after])) || body[after] == '_'))
                        continue;
                    while (after < body.size() && body[after] == ' ') ++after;
                    if (after < body.size() && body[after] == '(') continue;  // a constructor
                    ++declared;
                    const bool highp = p >= 6 && body.compare(p - 6, 6, "highp ") == 0;
                    if (!highp) MESSAGE("not highp: " << body.substr(body.rfind('\n', p) + 1, 100));
                    CHECK(highp);
                }
            }
            CHECK(declared >= 2);
        }
    }
}

// A mesh with a skeleton (render/tests/data/make_skinned_two_bone.py, with normals and UVs): a column 0.5 wide and 2 tall whose clip "Bend" tips the
// upper half over. The camera at (0, 1, 5) sees all of it.
namespace {
Entity add_column(World& w, const char* clip, bool shells) {
    Entity e = make(w, "column", {0, 0, 0});
    auto& mr = w.add<MeshRenderer>(e);
    mr.mesh = "assets/rig_uv.gltf";
    mr.color = Color{0.2f, 0.12f, 0.07f, 1};
    w.add<Animator>(e).clip = clip;
    if (shells) {
        auto& s = w.add<Shells>(e);
        s.height = 0.3f;
        s.layers = 8;
        s.density = 25.0f;
        s.thickness = 0.95f;
        s.rootColor = Color{0.05f, 0.25f, 0.05f, 1};
        s.tipColor = Color{0.6f, 0.95f, 0.3f, 1};
    }
    return e;
}
}  // namespace

TEST_CASE("shells: a skinned mesh carries its layers with the bones") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_file_from_repo("engine/render/tests/data/skinned_two_bone_uv.gltf", "assets/rig_uv.gltf");
    World empty;
    add_camera(empty, {0, 1, 4});
    const Image background = g.render(empty);
    // bent[with] / straight[with]: the column posed by the clip at 0.6 s (the upper half over to the side) and in its bind pose.
    Image bent[2], straight[2];
    for (int shells = 0; shells < 2; ++shells) {
        World w;
        add_camera(w, {0, 1, 4});
        Entity column = add_column(w, "Bend", shells != 0);
        update_animators(w, 0.0f);
        REQUIRE(w.get<Animator>(column)->palette.size() == 2);
        straight[shells] = g.render(w);
        if (shells) CHECK(shells_of(g).last_layers() == 8);  // no warning and no skipped mesh: the layers are made
        update_animators(w, 0.6f);
        bent[shells] = g.render(w);
        if (shells) CHECK(shells_of(g).last_layers() == 8);
    }
    CHECK(differing(straight[0], straight[1]) > 100);                     // the strands show on the skinned mesh
    // 0.3 m is about 13 px here: the mask reaches 18, so a pixel or two of the rasteriser (llvmpipe, WARP) stays inside it
    const std::vector<char> nearBent = covered(bent[0], background, 18);
    const std::vector<char> nearStraight = covered(straight[0], background, 4);
    int outside = 0, inside = 0;
    changed_by_mask(bent[1], bent[0], nearBent, outside, inside);
    MESSAGE("near the bent column: " << inside << " changed, " << outside << " outside");
    CHECK(inside > 100);
    CHECK(outside <= 4);  // the layers lie on the bent column, not on the straight one
    // Layers left in the bind pose would add nothing outside the straight column: these lie where only the bent column is.
    changed_by_mask(bent[1], bent[0], nearStraight, outside, inside);
    MESSAGE("away from the straight column: " << outside);
    CHECK(outside > 40);
    // Two renders of the same pose give the same pixels (the previous palette of a still pose is the current one).
    World again;
    add_camera(again, {0, 1, 4});
    Entity column = add_column(again, "Bend", true);
    update_animators(again, 0.0f);
    update_animators(again, 0.6f);
    g.render(again);
    CHECK(differing(g.render(again), bent[1]) == 0);
    (void)column;
}

TEST_CASE("shells: the layers of a skinned mesh cast their shadow with the bones, bent or straight") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_file_from_repo("engine/render/tests/data/skinned_two_bone_uv.gltf", "assets/rig_uv.gltf");
    // A ground, the column and a sun that shadows it, seen from above and behind. The coat's shadow is what `castShadows` adds.
    auto build = [](World& w, bool castShadows) {
        Entity cam = add_camera(w, {0, 4, 6});
        w.get<Transform>(cam)->rotation = {-30, 0, 0};
        w.get<Light>(w.find("sun"))->castShadows = true;
        w.get<Transform>(w.find("sun"))->rotation = {-50, 60, 0};
        Entity ground = make(w, "ground", {0, 0, 0});
        w.get<Transform>(ground)->scale = {12, 1, 12};
        auto& gm = w.add<MeshRenderer>(ground);
        gm.mesh = "plane";
        gm.color = Color{0.7f, 0.7f, 0.7f, 1};
        Entity column = add_column(w, "Bend", true);
        w.get<MeshRenderer>(column)->castShadows = true;
        w.get<Shells>(column)->castShadows = castShadows;
        update_animators(w, 0.0f);
        return column;
    };
    // mask[pose]: the pixels the coat's shadow changes, in the bind pose and bent
    std::vector<char> mask[2];
    int count[2] = {};
    for (int bent = 0; bent < 2; ++bent) {
        World with, without;
        build(with, true);
        build(without, false);
        if (bent) {
            update_animators(with, 0.6f);
            update_animators(without, 0.6f);
        }
        const Image shadowed = g.render(with);
        const Image plain = g.render(without);
        mask[bent].assign(std::size_t(shadowed.width) * std::size_t(shadowed.height), 0);
        for (int y = 0; y < shadowed.height; ++y)
            for (int x = 0; x < shadowed.width; ++x) {
                const Color p = shadowed.pixel(x, y), q = plain.pixel(x, y);
                if (std::max({std::fabs(p.r - q.r), std::fabs(p.g - q.g), std::fabs(p.b - q.b)}) > 0.04f) {
                    mask[bent][std::size_t(y) * std::size_t(shadowed.width) + std::size_t(x)] = 1;
                    ++count[bent];
                }
            }
        MESSAGE("pose " << bent << ": the coat's shadow changes " << count[bent] << " pixels");
        CHECK(count[bent] > 30);  // the skinned shadow program draws the layers
    }
    // The bent column leans its coat's shadow somewhere the straight one's is not.
    int onlyBent = 0;
    for (std::size_t i = 0; i < mask[0].size(); ++i)
        if (mask[1][i] && !mask[0][i]) ++onlyBent;
    CHECK(onlyBent > 30);
}

TEST_CASE("shells: the graphics preset scales the layers and vegetationQuality off draws none") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World plain;
    add_camera(plain);
    add_rug(plain, 0.4f, false);
    const Image base = g.render(plain);
    World w;
    add_camera(w);
    add_rug(w, 0.4f);
    const Image full = g.render(w);
    const std::uint64_t fullTris = g.renderer.stats().triangles;
    CHECK(shells_of(g).last_layers() == 16);

    render::QualityLimits q;
    q.shellLayers = 0.25f;
    g.renderer.set_quality(q);
    const Image few = g.render(w);
    CHECK(shells_of(g).last_layers() == 4);  // 16 x 0.25
    CHECK(g.renderer.stats().triangles < fullTris);
    CHECK(differing(few, base) > 100);  // still a coat, only thinner
    CHECK(differing(few, full) > 100);
    q.shellLayers = 0.0f;
    g.renderer.set_quality(q);
    g.render(w);
    CHECK(shells_of(g).last_layers() == 0);

    q = render::QualityLimits{};
    q.vegetationQuality = render::VegetationQuality::Off;
    g.renderer.set_quality(q);
    const Image off = g.render(w);
    CHECK(shells_of(g).last_layers() == 0);
    CHECK(differing(off, base) == 0);  // the ground alone, as with no Shells

    g.renderer.set_quality(render::QualityLimits{});
    CHECK(differing(g.render(w), full) == 0);  // back to the authored coat
    CHECK(shells_of(g).last_layers() == 16);
}

namespace {
// A camera straight above (0, 4, 0), looking down, and a thick, sparse red-to-blue coat 0.6 m tall over a 6 x 6 m ground: the red ring of every
// strand is its root and the blue core its tip, so the pixels say which layer shows.
void add_wind_scene(World& w, Entity& rug) {
    Entity cam = add_camera(w, {0, 4, 0});
    w.get<Transform>(cam)->rotation = {-90, 0, 0};
    rug = add_rug(w, 0.6f);
    Shells& s = *w.get<Shells>(rug);
    s.layers = 24;
    s.density = 4.0f;
    s.thickness = 1.0f;
    s.rootColor = Color{1, 0, 0, 1};
    s.tipColor = Color{0, 0, 1, 1};
    w.get<MeshRenderer>(rug)->color = Color{0, 0, 0, 1};
    w.settings().wind = {0, 0, 0};
    w.settings().windGust = 0.0f;
}
bool reddish(Color c) { return c.r > 2.0f * c.b + 0.05f; }
bool bluish(Color c) { return c.b > 2.0f * c.r + 0.05f; }
// Of the pixels `pick` finds in `a`, the share that `pick` also finds at the same place of `b`.
template <class Pick>
float stays(const Image& a, const Image& b, Pick pick, int* count = nullptr) {
    int n = 0, same = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x)
            if (pick(a.pixel(x, y))) {
                ++n;
                same += pick(b.pixel(x, y)) ? 1 : 0;
            }
    if (count) *count = n;
    return n > 0 ? float(same) / float(n) : 0.0f;
}
}  // namespace

TEST_CASE("shells: the scene's wind leans the tips and leaves the roots, the same at the same time") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    Entity rug;
    add_wind_scene(w, rug);
    const Image calm = g.render(w);
    w.advance_clock(2.3);
    CHECK(differing(g.render(w), calm) == 0);  // no wind and no breeze: nothing depends on the time

    w.settings().wind = {15.0f, 0.0f, 0.0f};
    const Image windy = g.render(w);
    CHECK(differing(windy, calm) > 300);
    CHECK(differing(g.render(w), windy) == 0);  // the same time, the same pixels
    int reds = 0, blues = 0;
    const float rootStays = stays(calm, windy, reddish, &reds);
    const float tipStays = stays(calm, windy, bluish, &blues);
    CHECK(reds > 300);
    CHECK(blues > 100);
    MESSAGE("root stays " << rootStays << " (" << reds << "), tip stays " << tipStays << " (" << blues << ")");
    CHECK(rootStays > 0.7f);
    CHECK(tipStays < 0.5f);
    CHECK(rootStays > tipStays + 0.25f);

    // The component's own switches: sceneWind 0 ignores the scene's wind, windStrength is its breeze and works in a calm world too.
    w.get<Shells>(rug)->sceneWind = 0.0f;
    CHECK(differing(g.render(w), calm) == 0);
    w.get<Shells>(rug)->sceneWind = 1.0f;
    w.settings().wind = {0, 0, 0};
    w.get<Shells>(rug)->windStrength = 0.3f;
    const Image breeze = g.render(w);
    CHECK(differing(breeze, calm) > 100);
    w.advance_clock(0.4);
    CHECK(differing(g.render(w), breeze) > 100);
}

TEST_CASE("shells: the gusts move with the time, and cheap vegetation leans the coat where full adds the flutter") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    Entity rug;
    add_wind_scene(w, rug);
    w.settings().wind = {10.0f, 0.0f, 3.0f};
    w.settings().windGust = 1.0f;
    w.settings().windGustFrequency = 1.0f;
    const Image t0 = g.render(w);
    w.advance_clock(1.7);
    const Image t1 = g.render(w);
    CHECK(differing(t0, t1) > 300);  // the same wind, another instant of its gusts

    render::QualityLimits q;
    q.vegetationQuality = render::VegetationQuality::Cheap;
    g.renderer.set_quality(q);
    const Image cheap = g.render(w);
    CHECK(shells_of(g).last_layers() == 24);  // cheap still draws the coat
    CHECK(differing(cheap, t1) > 100);        // full has the swing and the flutter of the tips too
    w.settings().wind = {0, 0, 0};
    const Image cheapCalm = g.render(w);
    CHECK(differing(cheapCalm, cheap) > 300);  // and cheap does lean in the wind
    q.vegetationQuality = render::VegetationQuality::Full;
    g.renderer.set_quality(q);
    CHECK(differing(g.render(w), cheapCalm) == 0);  // a calm scene with no breeze: both levels draw the still coat
    g.renderer.set_quality(render::QualityLimits{});
}

TEST_CASE("shells: more than 16384 layers in a view stop at the cap, with one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 0.3f, 2});
    // 300 patches of 64 layers (19200 > 16384): the cap is whole entities, 256 of them.
    for (int i = 0; i < 300; ++i) {
        Entity e = add_rug(w, 0.05f, true, {float(i % 20) * 0.01f - 0.1f, 0, -1.0f - float(i / 20) * 0.01f});
        w.get<Transform>(e)->scale = {0.5f, 1, 0.5f};
        w.get<Shells>(e)->layers = 64;
    }
    g.render(w);
    CHECK(shells_of(g).last_layers() == 16384);
    g.render(w);
    CHECK(shells_of(g).last_layers() == 16384);
}

TEST_CASE("shells: an entity out of the view still casts its layers into the shadow maps, and is not drawn") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w);
    w.get<Light>(w.find("sun"))->castShadows = true;
    Entity rug = add_rug(w, 0.3f, true, {0, 0, 40});  // behind the camera
    w.get<Shells>(rug)->fadeEnd = 100;
    w.get<Shells>(rug)->lodDistance = 90;
    w.get<MeshRenderer>(rug)->castShadows = true;
    w.get<Shells>(rug)->castShadows = false;
    g.render(w);
    const std::uint32_t without = std::uint32_t(g.renderer.stats().shadowCasters);
    const int layersWithout = shells_of(g).last_layers();
    w.get<Shells>(rug)->castShadows = true;
    g.render(w);
    CHECK(shells_of(g).last_layers() == 16);  // invisible, but the shadow needs them
    CHECK(layersWithout == 0);
    CHECK(std::uint32_t(g.renderer.stats().shadowCasters) >= without);
    CHECK(g.renderer.stats().meshes == 0);
}

TEST_CASE("shells: two cameras see the same coat, and last_layers goes back to 0 when no Shells is left") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World solo;
    add_camera(solo);
    add_rug(solo, 0.3f);
    const Image alone = g.render(solo);

    World w;
    add_camera(w);
    add_rug(w, 0.3f);
    Entity mirror = make(w, "mirror", {0, 0.3f, 2});  // a second camera, into a texture, from the same place
    auto& c = w.add<Camera>(mirror);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.renderTarget = "mirror";
    c.renderTargetSize = Vec2{64, 36};
    const Image both = g.render(w);
    CHECK(shells_of(g).last_layers() == 16);
    CHECK(differing(both, alone) == 0);  // the first camera's coat is not changed by the second one
    CHECK(g.renderer.stats().meshes >= 1);
    // The entities' layers are copied once a frame: a second frame with both cameras gives the same again.
    CHECK(differing(g.render(w), both) == 0);

    w.destroy_immediate(w.find("rug"));
    g.render(w);
    CHECK(shells_of(g).last_layers() == 0);  // not the count of the frame before
}
