// Export: the shaders of custom materials (tools/common/src/export_shaders.cpp). Every target ships
// <material>.json.<slang>.shader for exactly its dialects and none of the GLSL snippets, in a folder, a game.pak, the APK
// assets and the web pack; a snippet that does not compile fails the export with the errors `factoria validate` lists.
// sokol-shdc is a stand-in that writes the reflection of the dialects it is asked for, so these run on every host; the last
// case uses the real one where it is installed.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <functional>

#include "fa/core/build_info.h"
#include "fa/core/pack.h"
#include "fa/core/strings.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/setup.h"
#include "fa/tooling/shaders.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kMaterial = R"({
  "format": "factoria.material/1",
  "doc": "A pulsing gem.",
  "shader": "shaders/gem.surface.glsl",
  "params": { "tint": { "type": "color", "default": [0.2, 0.6, 1.0, 1.0], "doc": "Base color." } }
})";
const char* kSnippet = R"(void surface(in SurfaceInput i, inout Surface s) {
    s.albedo = tint.rgb;
}
)";
const char* kSpriteMaterial = R"({
  "format": "factoria.material/1",
  "kind": "sprite",
  "shader": "shaders/flash.fragment.glsl",
  "params": { "flash": { "type": "float", "default": 0.0, "doc": "Hit flash, 0..1." } }
})";
const char* kSpriteSnippet = R"(void fragment(in QuadInput i, inout QuadSurface s) {
    s.color.rgb = mix(s.color.rgb, vec3(1.0), flash);
}
)";
const char* kSkyMaterial = R"({
  "format": "factoria.material/1",
  "kind": "sky",
  "shader": "shaders/dusk.sky.glsl",
  "params": { "glow": { "type": "color", "default": [1.0, 0.5, 0.2, 1.0], "doc": "Color of the sun's halo." } }
})";
const char* kSkySnippet = R"(void sky(in SkyInput i, inout SkySurface s) {
    s.color = mix(s.color, glow.rgb, pow(max(dot(i.dir, i.sun_dir), 0.0), 8.0));
}
)";
// Line 2 uses a name that does not exist.
const char* kBrokenSnippet = R"(void surface(in SurfaceInput i, inout Surface s) {
    s.albedo = tnt.rgb;
}
)";

bool has(const std::vector<std::string>& v, const std::string& s) {
    return std::find(v.begin(), v.end(), s) != v.end();
}

// The shader files among `files`, by name only.
std::vector<std::string> shader_files(const std::vector<std::string>& files) {
    std::vector<std::string> out;
    for (const std::string& f : files)
        if (f.ends_with(".shader") || f.ends_with(".glsl")) out.push_back(stdfs::path(f).filename().string());
    std::sort(out.begin(), out.end());
    return out;
}

std::vector<std::string> files_below(const stdfs::path& root) {
    std::vector<std::string> out;
    for (const auto& e : stdfs::recursive_directory_iterator(root))
        if (e.is_regular_file()) out.push_back(stdfs::relative(e.path(), root).generic_string());
    return out;
}

// sokol-shdc as a stand-in: writes a reflection with mesh and mesh_skin for every dialect of --slang, or fails with `stderrText`.
struct FakeShdc {
    int calls = 0;
    std::string stderrText;
    SetupContext context(const std::string& home) {
        SetupContext c;
        c.env = [](const std::string& n) {
            return n == "SOKOL_SHDC" ? std::string("/fake/sokol-shdc") : std::string();
        };
        c.home = home;
        c.host = "linux";
        c.run = [this](const ProcessOptions& o) -> Result<ProcessResult> {
            ++calls;
            ProcessResult r;
            if (!stderrText.empty()) {
                r.exitCode = 10;
                r.stderrText = stderrText;
                return r;
            }
            const auto at = std::find(o.argv.begin(), o.argv.end(), "--slang");
            if (at == o.argv.end() || at + 1 == o.argv.end()) return Error{"no --slang", ""};
            const stdfs::path work(o.workingDir);
            // a sprite material's top file includes quad_common.glsl and declares the programs quad and quad_plain
            const std::string top = testing::read_all(work / "top.glsl");
            const bool sprite = top.find("@include quad_common.glsl") != std::string::npos;
            const bool sky = top.find("@include sky_common.glsl") != std::string::npos;  // one program: sky
            const std::vector<const char*> programs = sky      ? std::vector<const char*>{"sky"}
                                                      : sprite ? std::vector<const char*>{"quad", "quad_plain"}
                                                               : std::vector<const char*>{"mesh", "mesh_skin"};
            std::string yaml = "shaders:\n";
            for (const std::string& slang : split(*(at + 1), ':')) {
                yaml += "  -\n    slang: " + slang + "\n    programs:\n";
                for (const char* program : programs) {
                    yaml += std::string("      -\n        name: ") + program + "\n";
                    for (const char* stage : {"vertex", "fragment"}) {
                        const std::string file = "out/" + slang + "_" + program + "_" + stage + ".src";
                        yaml += std::string("        ") + stage + "_func:\n          path: " + file +
                                "\n          entry_point: main\n";
                        // spirv_vk: the 20 bytes of an empty SPIR-V module (magic, version 1.0, generator, bound, schema)
                        testing::write_all(work / file, slang == kShaderDialectVulkan
                                                            ? std::string("\x03\x02\x23\x07\x00\x00\x01\x00", 8) +
                                                                  std::string(12, '\0')
                                                            : "// " + slang + " " + program + " " + stage + "\n");
                    }
                }
            }
            testing::write_all(work / "out/m_fa_mat_reflection.yaml", yaml);
            r.exitCode = 0;
            return r;
        };
        return c;
    }
};

struct Fixture {
    testing::TempDir tmp;
    std::string proj = tmp.sub("proj");
    FakeShdc shdc;
    SetupContext setup = shdc.context(tmp.sub("home"));
    Fixture() {
        ScaffoldOptions so;
        so.name = "Shader Test";
        so.id = "com.example.shadertest";
        auto r = create_project(proj, "2d-platformer", so);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        testing::write_all(stdfs::path(proj) / "materials/gem.material.json", kMaterial);
        testing::write_all(stdfs::path(proj) / "shaders/gem.surface.glsl", kSnippet);
    }
    ExportOptions options(const std::string& platform, bool release = false) {
        ExportOptions o;
        o.projectDir = proj;
        o.platform = platform;
        o.outDir = tmp.sub("out");
        o.release = release;
        o.setup = &setup;
        if (platform == "web") {
            const stdfs::path dir = tmp.sub("web-player");
            testing::write_all(dir / "factoria_player.js", "// fake emscripten glue\n");
            testing::write_all(dir / "factoria_player.wasm",
                               std::string("\0asm\1\0\0\0", 8) + "FA-BUILD-FINGERPRINT:" + build_fingerprint() + ";");
            o.playerBinary = dir.string();
        } else if (platform == "android") {
            const stdfs::path mobile = tmp.sub("download/mobile");
            for (const char* abi : {"arm64-v8a", "x86_64"})
                testing::write_all(mobile / "android/jniLibs" / abi / "libfactoria_player.so", "fake");
            o.mobileDir = mobile.string();
            o.format = "gradle";
        } else {
            o.playerBinary = tmp.sub("fake_player/factoria_player");
            testing::write_all(o.playerBinary, testing::fake_player_script());
        }
        return o;
    }
};

std::vector<std::string> twins_of(const std::string& dialect) { return {"gem.material.json." + dialect + ".shader"}; }

}  // namespace

TEST_CASE("export shaders: a folder holds the twins of the platform's dialects and no snippet") {
    Fixture f;
    auto r = export_project(f.options("linux"));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path game = f.tmp.sub("out/shader-test-linux/game");
    const std::vector<std::string> shipped = files_below(game);
    CHECK(shader_files(shipped) == twins_of("glsl430"));
    CHECK(has(shipped, "materials/gem.material.json"));
    CHECK_FALSE(stdfs::exists(game / "shaders"));
    CHECK(r->materials == std::vector<std::string>{"materials/gem.material.json"});
    CHECK(r->to_json()["materials"] == Json::parse(R"(["materials/gem.material.json"])"));

    auto twin = parse_json(testing::read_all(game / "materials/gem.material.json.glsl430.shader"));
    REQUIRE(twin.ok());
    CHECK((*twin)["format"] == kShaderTwinFormat);
    CHECK((*twin)["slang"] == "glsl430");
    CHECK((*twin)["programs"]["mesh"]["vs"] == "// glsl430 mesh vertex\n");
    // The project keeps its snippet; a second export of the unchanged material starts no process.
    CHECK(stdfs::exists(stdfs::path(f.proj) / "shaders/gem.surface.glsl"));
    CHECK(f.shdc.calls == 1);
    REQUIRE(export_project(f.options("linux")).ok());
    CHECK(f.shdc.calls == 1);
}

TEST_CASE("export shaders: a sprite material ships its twin like a mesh one, with the programs quad and quad_plain") {
    Fixture f;
    testing::write_all(stdfs::path(f.proj) / "materials/flash.material.json", kSpriteMaterial);
    testing::write_all(stdfs::path(f.proj) / "shaders/flash.fragment.glsl", kSpriteSnippet);
    auto r = export_project(f.options("linux"));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path game = f.tmp.sub("out/shader-test-linux/game");
    CHECK(shader_files(files_below(game)) ==
          std::vector<std::string>{"flash.material.json.glsl430.shader", "gem.material.json.glsl430.shader"});
    CHECK_FALSE(stdfs::exists(game / "shaders"));
    auto twin = parse_json(testing::read_all(game / "materials/flash.material.json.glsl430.shader"));
    REQUIRE(twin.ok());
    CHECK((*twin)["kind"] == "sprite");
    CHECK((*twin)["template"] == shader_template_hash("sprite"));
    CHECK((*twin)["programs"].contains("quad"));
    CHECK((*twin)["programs"].contains("quad_plain"));
    CHECK((*twin)["programs"]["quad_plain"]["vs"] == "// glsl430 quad_plain vertex\n");
    // the mesh material next to it keeps its own
    auto gem = parse_json(testing::read_all(game / "materials/gem.material.json.glsl430.shader"));
    REQUIRE(gem.ok());
    CHECK_FALSE(gem->contains("kind"));
    CHECK((*gem)["template"] == shader_template_hash("mesh"));
}

TEST_CASE("export shaders: a sky material ships its twin like a mesh one, with the program sky") {
    Fixture f;
    testing::write_all(stdfs::path(f.proj) / "materials/dusk.material.json", kSkyMaterial);
    testing::write_all(stdfs::path(f.proj) / "shaders/dusk.sky.glsl", kSkySnippet);
    auto r = export_project(f.options("linux"));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path game = f.tmp.sub("out/shader-test-linux/game");
    CHECK(shader_files(files_below(game)) ==
          std::vector<std::string>{"dusk.material.json.glsl430.shader", "gem.material.json.glsl430.shader"});
    CHECK_FALSE(stdfs::exists(game / "shaders"));
    auto twin = parse_json(testing::read_all(game / "materials/dusk.material.json.glsl430.shader"));
    REQUIRE(twin.ok());
    CHECK((*twin)["kind"] == "sky");
    CHECK((*twin)["template"] == shader_template_hash("sky"));
    CHECK((*twin)["programs"].size() == 1);
    CHECK((*twin)["programs"]["sky"]["vs"] == "// glsl430 sky vertex\n");
    CHECK((*twin)["programs"]["sky"]["fs"] == "// glsl430 sky fragment\n");
}

TEST_CASE("export shaders: game.pak of a release, the APK assets and the web pack hold exactly their dialects") {
    Fixture f;
    SUBCASE("windows game.pak") {
        auto r = export_project(f.options("windows", true));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(shader_files(r->packed) == twins_of("hlsl5"));
        auto pack = PackReader::open(f.tmp.sub("out/shader-test-windows/game.pak"));
        REQUIRE(pack.ok());
        CHECK((*pack)->contains("materials/gem.material.json.hlsl5.shader"));
        CHECK_FALSE((*pack)->contains("shaders/gem.surface.glsl"));
    }
    SUBCASE("android assets") {
        auto r = export_project(f.options("android"));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const stdfs::path assets = f.tmp.sub("out/shader-test-android/app/src/main/assets");
        CHECK(shader_files(files_below(assets)) == twins_of("glsl300es"));
        const std::string index = testing::read_all(assets / "assets_index.txt");
        CHECK(index.find("materials/gem.material.json.glsl300es.shader") != std::string::npos);
        CHECK(index.find("gem.surface.glsl") == std::string::npos);
    }
    SUBCASE("web pack") {
        auto r = export_project(f.options("web"));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        auto pack = PackReader::open(f.tmp.sub("out/shader-test-web/game.pak"));
        REQUIRE(pack.ok());
        CHECK(shader_files((*pack)->list("", true)) == twins_of("glsl300es"));
    }
}

TEST_CASE("export shaders: a snippet that does not compile fails the export with the errors validate lists") {
    Fixture f;
    testing::write_all(stdfs::path(f.proj) / "shaders/gem.surface.glsl", kBrokenSnippet);
    const MaterialDef material = read_material(f.proj, "materials/gem.material.json").material;
    const GeneratedShader g = generate_material_shader(material, kBrokenSnippet);
    const auto line = std::find(g.snippetLine.begin(), g.snippetLine.end(), 2);
    REQUIRE(line != g.snippetLine.end());
    f.shdc.stderrText =
        "top.glsl:" + std::to_string(line - g.snippetLine.begin() + 1) + ":0: error: 'tnt' : undeclared identifier\n";

    auto r = export_project(f.options("linux"));
    REQUIRE_FALSE(r.ok());
    CHECK_FALSE(stdfs::exists(f.tmp.sub("out/shader-test-linux")));
    ValidateOptions vo;
    vo.shaderContext = f.setup;
    const ValidationReport report = validate_project(f.proj, vo);
    const auto shaderError = std::find_if(report.errors.begin(), report.errors.end(), [](const ValidationIssue& e) {
        return e.file == "shaders/gem.surface.glsl";
    });
    REQUIRE(shaderError != report.errors.end());
    CHECK(shaderError->message.find("line 2, column 16") != std::string::npos);
    CHECK(r.error().message.find("materials/gem.material.json does not compile") != std::string::npos);
    CHECK(r.error().message.find("error: " + shaderError->to_string()) != std::string::npos);
    CHECK(r.error().hint.find("factoria validate") != std::string::npos);
}

TEST_CASE("export shaders: without sokol-shdc and no cached twin the export says how to get it") {
    Fixture f;
    f.setup.env = [](const std::string&) { return std::string(); };
    auto r = export_project(f.options("linux"));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("materials/gem.material.json") != std::string::npos);
    CHECK(r.error().hint.find("factoria setup shaders") != std::string::npos);
}

TEST_CASE("export shaders: a project without materials ships what it has and reports none") {
    Fixture f;
    stdfs::remove_all(stdfs::path(f.proj) / "materials");
    auto r = export_project(f.options("linux"));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->materials.empty());
    CHECK_FALSE(r->to_json().contains("materials"));
    CHECK(f.shdc.calls == 0);
    // A snippet no material names is game data like any other file.
    CHECK(stdfs::exists(f.tmp.sub("out/shader-test-linux/game/shaders/gem.surface.glsl")));
}

TEST_CASE("real sokol-shdc: an android export ships the glsl300es twin it compiled") {
    FA_SKIP_WITHOUT_SHDC(SetupContext{}, "sokol-shdc is not installed (SOKOL_SHDC, next to factoria, or `factoria "
                                         "setup shaders`): skipped here, runs in CI");
    Fixture f;
    f.setup = SetupContext{};
    auto r = export_project(f.options("android"));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path assets = f.tmp.sub("out/shader-test-android/app/src/main/assets");
    CHECK(shader_files(files_below(assets)) == twins_of("glsl300es"));
    auto twin = parse_json(testing::read_all(assets / "materials/gem.material.json.glsl300es.shader"));
    REQUIRE(twin.ok());
    CHECK((*twin)["programs"]["mesh"]["fs"].get<std::string>().find("#version 300 es") != std::string::npos);
}

// Compute materials (M72.4): which platforms get a twin, and what an export for the others says.
namespace {
void add_compute_material(Fixture& f) {
    testing::write_all(stdfs::path(f.proj) / "materials/move.material.json", R"({
  "format": "factoria.material/1", "kind": "compute", "shader": "shaders/move.compute.glsl",
  "buffers": { "items": { "fields": [ { "name": "v", "type": "float" } ] } }
})");
    testing::write_all(stdfs::path(f.proj) / "shaders/move.compute.glsl",
                       "void compute(in ComputeInput i) { items.data[i.global_id.x].v += 1.0; }\n");
}
}  // namespace

TEST_CASE("export shaders: a compute material exported for android or the web says it has no shader there") {
    for (const char* platform : {"android", "web"}) {
        INFO(platform);
        Fixture g;
        add_compute_material(g);
        auto r = export_project(g.options(platform));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        bool warned = false;
        for (const std::string& w : r->warnings)
            if (w.find("move.material.json has no shader for") != std::string::npos &&
                w.find("render.supports computeShaders") != std::string::npos && w.find("windows") != std::string::npos)
                warned = true;
        CHECK_MESSAGE(warned, "no warning about the compute material");
        for (const std::string& s : shader_files(files_below(g.tmp.sub(std::string("out/shader-test-") + platform))))
            CHECK(s.find("move.material.json") == std::string::npos);  // no twin of the compute material
    }
}

TEST_CASE("real sokol-shdc: a compute material exported for windows and linux ships its dialect") {
    FA_SKIP_WITHOUT_SHDC(SetupContext{}, "sokol-shdc is not installed (SOKOL_SHDC, next to factoria, or `factoria "
                                         "setup shaders`): skipped here, runs in CI");
    for (const char* platform : {"windows", "linux"}) {
        INFO(platform);
        Fixture f;
        f.setup = SetupContext{};
        add_compute_material(f);
        auto r = export_project(f.options(platform, true));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const std::string dialect = std::string(platform) == "windows" ? "hlsl5" : "glsl430";
        CHECK(has(shader_files(r->packed), "move.material.json." + dialect + ".shader"));
        for (const std::string& w : r->warnings) CHECK(w.find("move.material.json") == std::string::npos);
    }
}

// spirv_vk (M77.4): shipped only where the target can run Vulkan and the export asks for it.
TEST_CASE("export shaders: spirv_vk joins the twins of windows, linux and android when the export asks for it, and no "
          "other") {
    for (const char* platform : {"windows", "linux", "android", "macos", "ios", "web"}) {
        INFO(platform);
        if (std::string(platform) == "ios")
            continue;  // needs an Xcode project: shaders_test.cpp checks its dialect list
        Fixture f;
        ExportOptions o = f.options(platform);
        o.vulkan = true;
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        bool anyVulkan = false;
        for (const std::string& n : shader_files(files_below(f.tmp.sub("out"))))
            if (n == "gem.material.json.spirv_vk.shader") anyVulkan = true;
        CHECK(anyVulkan == shader_platform_has_vulkan(platform));
    }
    // Without the option (the default) no platform gets it.
    Fixture g;
    REQUIRE(export_project(g.options("linux")).ok());
    CHECK(shader_files(files_below(g.tmp.sub("out/shader-test-linux/game"))) == twins_of("glsl430"));
}

TEST_CASE("export shaders: the spirv_vk twin of a folder export is base64 SPIR-V with its marker") {
    Fixture f;
    ExportOptions o = f.options("linux");
    o.vulkan = true;
    REQUIRE(export_project(o).ok());
    const stdfs::path game = f.tmp.sub("out/shader-test-linux/game");
    CHECK(shader_files(files_below(game)) ==
          std::vector<std::string>{"gem.material.json.glsl430.shader", "gem.material.json.spirv_vk.shader"});
    auto twin = parse_json(testing::read_all(game / "materials/gem.material.json.spirv_vk.shader"));
    REQUIRE(twin.ok());
    CHECK((*twin)["slang"] == "spirv_vk");
    CHECK((*twin)["binary"] == "base64");
    const auto bytes = base64_decode((*twin)["programs"]["mesh"]["vs"].get<std::string>());
    REQUIRE(bytes.size() == 20);
    CHECK(bytes[0] == 0x03);
    CHECK(bytes[3] == 0x07);
    // the other dialects carry no marker
    auto gl = parse_json(testing::read_all(game / "materials/gem.material.json.glsl430.shader"));
    REQUIRE(gl.ok());
    CHECK_FALSE(gl->contains("binary"));
}

TEST_CASE("real sokol-shdc: the spirv_vk twin is SPIR-V with the descriptor numbers of the reflection and survives the "
          "cache") {
    FA_SKIP_WITHOUT_SHDC(SetupContext{}, "sokol-shdc is not installed (SOKOL_SHDC, next to factoria, or `factoria "
                                         "setup shaders`): skipped here, runs in CI");
    Fixture f;
    f.setup = SetupContext{};
    add_compute_material(f);
    testing::write_all(stdfs::path(f.proj) / "materials/tex.material.json", R"({
  "format": "factoria.material/1", "shader": "shaders/tex.surface.glsl",
  "params": { "tint": { "type": "color", "default": [1, 1, 1, 1], "doc": "Tint." } },
  "textures": { "albedoMap": { "sampler": "linearRepeat", "doc": "Albedo." } }
})");
    testing::write_all(stdfs::path(f.proj) / "shaders/tex.surface.glsl",
                       "void surface(in SurfaceInput i, inout Surface s) { s.albedo = texture(sampler2D(albedoMap, "
                       "albedoMap_smp), i.uv).rgb * tint.rgb; }\n");
    ShaderCompileOptions options;
    options.setup = f.setup;
    options.dialects = {"spirv_vk", "glsl430"};
    for (const char* material :
         {"materials/gem.material.json", "materials/tex.material.json", "materials/move.material.json"}) {
        INFO(material);
        auto first = compile_material(f.proj, material, options);
        REQUIRE_MESSAGE(first.ok(), (first.ok() ? "" : first.error().to_string()));
        REQUIRE_MESSAGE(first->ok, "the material does not compile");
        REQUIRE(first->twins.count("spirv_vk") == 1);
        const Json& twin = first->twins.at("spirv_vk");
        CHECK(twin["binary"] == "base64");
        std::size_t stages = 0;
        for (const auto& [name, program] : twin["programs"].items()) {
            for (const char* stage : {"vs", "fs", "cs"}) {
                if (!program.contains(stage)) continue;
                ++stages;
                const auto bytes = base64_decode(program[stage].get<std::string>());
                REQUIRE(bytes.size() >= 20);
                CHECK(bytes.size() % 4 == 0);
                const std::uint32_t magic =
                    bytes[0] | (bytes[1] << 8) | (bytes[2] << 16) | (std::uint32_t(bytes[3]) << 24);
                const std::uint32_t version =
                    bytes[4] | (bytes[5] << 8) | (bytes[6] << 16) | (std::uint32_t(bytes[7]) << 24);
                CHECK(magic == 0x07230203u);
                CHECK(version >= 0x00010000u);  // SPIR-V 1.0 or newer: 0x00MMmm00
            }
        }
        CHECK(stages >= 1);
        // glsl430 stays text and has no marker
        CHECK_FALSE(first->twins.at("glsl430").contains("binary"));
        // The descriptor numbers are integers, never "0;" as sokol-shdc spells them.
        std::size_t numbers = 0;
        std::function<void(const Json&)> walk = [&](const Json& j) {
            if (j.is_object()) {
                for (const auto& [key, value] : j.items()) {
                    if (key.rfind("spirv_set", 0) == 0) {
                        ++numbers;
                        CHECK_MESSAGE(value.is_number_integer(), key);
                    } else
                        walk(value);
                }
            } else if (j.is_array())
                for (const Json& v : j) walk(v);
        };
        walk(twin["programs"]);
        CHECK(numbers >= 1);
        // The cache serves the twin back unchanged.
        auto second = compile_material(f.proj, material, options);
        REQUIRE(second.ok());
        CHECK(second->cacheHits == 2);
        CHECK(second->twins.at("spirv_vk") == twin);
    }
}

TEST_CASE("real sokol-shdc: a project with ray tracing also ships each material's surface() for a ray hit") {
    FA_SKIP_WITHOUT_SHDC(SetupContext{}, "sokol-shdc is not installed (SOKOL_SHDC, next to factoria, or `factoria "
                                         "setup shaders`): skipped here, runs in CI");
    Fixture f;
    f.setup = SetupContext{};
    // Line 2 reads a fragment built-in: fine on screen, nothing a ray hit has.
    testing::write_all(stdfs::path(f.proj) / "materials/screen.material.json",
                       R"({"format": "factoria.material/1", "shader": "shaders/screen.surface.glsl"})");
    testing::write_all(stdfs::path(f.proj) / "shaders/screen.surface.glsl",
                       "void surface(in SurfaceInput i, inout Surface s) {\n"
                       "    s.albedo = vec3(gl_FragCoord.x);\n}\n");
    ExportOptions o = f.options("linux");
    o.vulkan = true;
    const stdfs::path game = f.tmp.sub("out/shader-test-linux/game");
    const auto rt_twins = [&] {
        std::vector<std::string> out;
        for (const std::string& name : shader_files(files_below(game)))
            if (name.ends_with(".rt.shader")) out.push_back(name);
        return out;
    };

    // Ray tracing off (the default) and nothing that could turn it on: the export of before.
    auto off = export_project(o);
    REQUIRE_MESSAGE(off.ok(), (off.ok() ? "" : off.error().to_string()));
    CHECK(rt_twins().empty());
    CHECK(off->rayShaderFiles == 0);
    CHECK_FALSE(off->to_json().contains("rayShaders"));

    const stdfs::path file = stdfs::path(f.proj) / "factoria.json";
    auto project = parse_json(testing::read_all(file));
    REQUIRE(project.ok());
    const auto export_with = [&](const Json& settings) {
        testing::write_all(file, settings.dump(2));
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        return std::move(*r);
    };

    // Off in factoria.json, but a settings menu that ships can turn it on.
    testing::write_all(stdfs::path(f.proj) / "scripts/options.js",
                       "export const rays = (on) => fa.call(\"render.ray_tracing\", { enabled: on });\n");
    const ExportReport menu = export_with(*project);
    CHECK(rt_twins().size() == 2);
    CHECK(menu.rayShaderFiles == 2);
    CHECK(menu.rayShaderBytes > 1000);
    CHECK(menu.rayShadersBecause == "scripts/options.js names ray_tracing");
    CHECK(menu.to_json()["rayShaders"]["files"] == 2);
    // The project can leave them out, or ask for them when nothing names ray tracing.
    Json never = *project;
    never["export"]["rayTracingShaders"] = "off";
    CHECK(export_with(never).rayShaderFiles == 0);
    CHECK(rt_twins().empty());
    stdfs::remove(stdfs::path(f.proj) / "scripts/options.js");
    Json always = *project;
    always["export"]["rayTracingShaders"] = "on";
    CHECK(export_with(always).rayShaderFiles == 2);
    (*project)["render"]["rayTracing"]["enabled"] = true;
    testing::write_all(file, project->dump(2));
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(rt_twins() ==
          std::vector<std::string>{"gem.material.json.spirv_vk.rt.shader", "screen.material.json.spirv_vk.rt.shader"});

    auto gem = parse_json(testing::read_all(game / "materials/gem.material.json.spirv_vk.rt.shader"));
    REQUIRE(gem.ok());
    CHECK((*gem)["rtSurface"] == 1);
    CHECK((*gem)["binary"] == "base64");
    CHECK((*gem)["programs"]["cs"].contains("cs"));

    // The one that cannot run there ships why, and the export says it with the author's own file and line.
    auto screen = parse_json(testing::read_all(game / "materials/screen.material.json.spirv_vk.rt.shader"));
    REQUIRE(screen.ok());
    CHECK((*screen)["rtSurface"] == 0);
    CHECK((*screen)["reason"].get<std::string>().find("shaders/screen.surface.glsl:2") != std::string::npos);
    const auto warned = std::find_if(r->warnings.begin(), r->warnings.end(), [](const std::string& w) {
        return w.find("materials/screen.material.json cannot run at a ray hit") != std::string::npos;
    });
    REQUIRE(warned != r->warnings.end());
    CHECK(warned->find("shaders/screen.surface.glsl:2") != std::string::npos);
}
