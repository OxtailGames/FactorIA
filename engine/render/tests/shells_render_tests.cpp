// M111.5 on a GPU: the Shells component drawn as layers of the mesh (src/renderer_shells.h, shaders/shells.glsl). What is checked is what
// the picture and the counts show: strands stand above the base surface, the layers thin out with the distance and stop at fadeEnd, the same
// scene gives the same pixels, and a scene with no Shells draws as before. The CPU side (layers by distance, the problems) is in
// engine/scene/tests/shells_tests.cpp.
#include "test_util.h"

#include <algorithm>
#include <cctype>
#include <cmath>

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
    for (const char* program : {"shells", "shells_shadow", "shells_prepass"}) {
        CAPTURE(program);
        const std::string src = glsl_source_from_header("shells.glsl.h", std::string(program) + "_fs_source_glsl300es");
        REQUIRE(!src.empty());
        for (const char* fn : {"fa_s_hash(", "void surface("}) {
            CAPTURE(fn);
            const std::size_t at = src.find(fn);
            REQUIRE(at != std::string::npos);
            const std::size_t end =
                src.find("\n}\n", at) != std::string::npos ? src.find("\n}\n", at) : src.find("\n    }\n", at);
            REQUIRE(end != std::string::npos);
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
