// The mesh fragment shader (the whole lighting) and D3DCompile. d3dcompiler_47 inlines every function, so each call site of a big helper
// is a full copy in the bytecode, and the compile time grows about quadratically with the size of the result: at 7120 instruction slots the
// program took about 16.6 s on a desktop CPU, at 4932 about 8.8 s (every new material on Windows pays it on its first load, and the render
// tests of CI too). The three biggest helpers therefore have ONE call site in the program (mesh_common.glsl, brdf_layers.glsl); these
// cases read the committed HLSL twins, the text D3DCompile gets, so they run on every platform without a GPU. Nothing is compiled here.
#include <algorithm>
#include <cctype>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa_test_paths.h"
#include "test_util.h"

using namespace fa;

namespace {

// How many times the HLSL calls `name`: the occurrences of "name(" inside function bodies (lines that start with a blank; the definition
// and its prototype start in column 0). Not a count of what runs: a call in a branch that never runs is a site too, as for the compiler.
int call_sites(const std::string& hlsl, const std::string& name) {
    const std::string needle = name + "(";
    int count = 0;
    size_t line = 0;
    while (line < hlsl.size()) {
        size_t end = hlsl.find('\n', line);
        if (end == std::string::npos) end = hlsl.size();
        if (line < end && (hlsl[line] == ' ' || hlsl[line] == '\t')) {
            for (size_t at = hlsl.find(needle, line); at != std::string::npos && at < end;
                 at = hlsl.find(needle, at + 1)) {
                const bool wordStart =
                    at == line || !(std::isalnum(static_cast<unsigned char>(hlsl[at - 1])) || hlsl[at - 1] == '_');
                if (wordStart) ++count;
            }
        }
        line = end + 1;
    }
    return count;
}

bool defines(const std::string& hlsl, const std::string& name) {
    return hlsl.find("\n" + name + "(") != std::string::npos || hlsl.find(" " + name + "(") != std::string::npos;
}

std::string read_file(const std::filesystem::path& path) {
    std::ifstream in(path, std::ios::binary);
    return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
}

struct MeshProgram {
    std::string material;  // "empty"
    std::string program;   // "mesh", "mesh_skin"
    std::string fs;        // the HLSL of the fragment stage
};

// The mesh fragment programs of the committed D3D11 twins that carry the engine's lighting (the ones that define fa_shadow_factor: a
// "full" shader writes its own and has no shadow helper).
std::vector<MeshProgram> lit_mesh_programs() {
    namespace sfs = std::filesystem;
    std::vector<sfs::path> files;
    const sfs::path dir = fs::path_from_utf8(FA_RENDER_DATA_DIR) / "materials" / "materials";
    for (const auto& e : sfs::directory_iterator(dir)) {
        if (e.path().extension() == ".shader" && e.path().stem().extension() == ".hlsl5") files.push_back(e.path());
    }
    std::sort(files.begin(), files.end());
    std::vector<MeshProgram> out;
    for (const sfs::path& file : files) {
        const Json twin = parse_json_lenient(read_file(file));
        if (twin.is_discarded() || !twin.is_object() || !twin.contains("programs")) continue;
        const std::string stem = std::string(file.filename().generic_string());
        for (const char* program : {"mesh", "mesh_skin"}) {
            if (!twin["programs"].contains(program)) continue;
            // a program whose fragment stage is the text of an earlier one says so: "fsFrom": "<program>"
            const Json& entry = twin["programs"][program];
            const Json& holder = entry.contains("fsFrom") && entry["fsFrom"].is_string() &&
                                         twin["programs"].contains(entry["fsFrom"].get<std::string>())
                                     ? twin["programs"][entry["fsFrom"].get<std::string>()]
                                     : entry;
            if (!holder.contains("fs")) continue;
            const Json& fsText = holder["fs"];
            if (!fsText.is_string()) continue;
            MeshProgram p{stem.substr(0, stem.find('.')), program, fsText.get<std::string>()};
            if (defines(p.fs, "fa_shadow_factor")) out.push_back(std::move(p));
        }
    }
    return out;
}

}  // namespace

TEST_CASE("mesh fragment shader: each heavy lighting helper has one call site (D3DCompile inlines every call)") {
    const std::vector<MeshProgram> programs = lit_mesh_programs();
    // A vacuous pass (the twins moved, the filter matches nothing) would hide a regression.
    REQUIRE_MESSAGE(programs.size() >= 20, "found only "
                                               << programs.size() << " lit mesh programs among the HLSL twins under "
                                               << FA_RENDER_DATA_DIR << "/materials/materials: did the twins move?");
    bool sawEnvironment = false;
    for (const MeshProgram& p : programs) {
        for (const char* helper : {"fa_shadow_local_rt", "fa_shadow_factor", "fa_environment"}) {
            const int sites = call_sites(p.fs, helper);
            // fa_environment is not there at all when the material brings its own ambient and sky (ambient, toon...): 0 is fine.
            const int most = 1;
            const int least = std::string(helper) == "fa_environment" ? 0 : 1;
            if (std::string(helper) == "fa_environment" && sites == 1) sawEnvironment = true;
            const bool inRange = sites >= least && sites <= most;
            CHECK_MESSAGE(inRange, helper
                                       << " has " << sites << " call sites in the " << p.program
                                       << " fragment shader of the fixture '" << p.material << "' (expected "
                                       << (least == most ? "exactly " : "at most ") << most
                                       << "). d3dcompiler_47 inlines every call, so each extra call site of this "
                                          "helper is a full copy in the bytecode, and "
                                          "the compile time grows about quadratically with its size (16.6 s for 7120 "
                                          "instruction slots, 8.8 s for 4932): "
                                          "every new material on Windows and every render test of CI pays it. Call the "
                                          "helper from ONE place of "
                                          "light_loop.glsl, mesh_common.glsl or brdf_layers.glsl (compute its inputs "
                                          "on each path, call it once "
                                          "after; a loop over the variants), then regenerate the headers and the twins "
                                          "(tools/shaders/compile_shaders.sh; FA_UPDATE_FIXTURES=1 fa_test_tooling).");
        }
    }
    CHECK_MESSAGE(sawEnvironment, "no fixture calls fa_environment: the case no longer checks it (is the sky "
                                  "reflection gone from the template?)");
}

TEST_CASE("mesh fragment shader: the heavy helpers the three above call have one call site too") {
    // The helpers inside them: fa_shadow_local_rt asks the shadow maps once (fa_shadow_local), fa_shadow_factor too (fa_shadow_sun), and
    // fa_environment reads the sky and both probes with one fa_probe_radiance, and fa_layers_ibl (the one caller of
    // fa_environment) is called once. Two of any of them is a copy of the cascades or of the atlas
    // reads, which are the biggest bodies of the program.
    for (const MeshProgram& p : lit_mesh_programs()) {
        for (const char* helper : {"fa_shadow_local", "fa_shadow_sun", "fa_probe_radiance", "fa_layers_ibl"}) {
            const int sites = call_sites(p.fs, helper);
            const bool one = sites <= 1;
            CHECK_MESSAGE(
                one,
                helper
                    << " has " << sites << " call sites in the " << p.program << " fragment shader of the fixture '"
                    << p.material
                    << "' (expected at most 1): d3dcompiler_47 inlines every call, so each one is a full copy and the "
                       "compile time grows about quadratically with the size of the program (see mesh_common.glsl, "
                       "fa_shadow_factor).");
        }
    }
}
