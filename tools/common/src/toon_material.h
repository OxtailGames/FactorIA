// The stock toon material (docs/SHADERS.md, "Toon"): the snippet that ships with the engine (tools/common/data/
// toon.surface.glsl) and the .material.json that goes with it. material.toon and the VRM importer write both.
#pragma once

#include <string>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::assets_detail {

inline constexpr const char* kToonShaderPath = "shaders/stock_toon.surface.glsl";

struct ToonSpec {
    std::string shader = kToonShaderPath;  // project-relative path the snippet is written to
    std::string doc;                       // what the material is ("" = a default)
    std::string outline = "none";          // "none" | "world" | "screen"
    std::string alphaMode = "opaque";      // "opaque" | "clip" | "blend"
    bool doubleSided = false;
    Json params = Json::object();    // name -> value: the params of the table, outlineWidth, outlineColor, alphaCutoff
    Json textures = Json::object();  // name -> project-relative image: shadeTex, matcapTex, rimTex, outlineMask
};

// The bundled snippet; fails only in a build without the engine's files.
Result<std::string> toon_shader_source();

// The material document of `spec`. An unknown name in params or textures, or an outline setting without an outline,
// is an error whose message starts with its JSON pointer (/params/x). The values themselves are checked by the
// material reader (parse_material).
Result<Json> toon_material_document(const ToonSpec& spec);

void register_toon_material_command(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa::assets_detail
