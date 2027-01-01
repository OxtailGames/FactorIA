// The ShaderCompiler the engine uses for custom materials in development (docs/design/CUSTOM_SHADERS.md, "Where and when
// it runs"): the renderer asks for a twin, this compiles it with compile_material().
#include "fa/render/rt_custom.h"
#include "fa/tooling/shaders.h"

namespace fa {

ShaderCompiler make_engine_shader_compiler(const std::string& projectDir, const SetupContext& context) {
    return [projectDir, context](const std::string& materialPath, const std::string& slang) -> Result<Json> {
        ShaderCompileOptions options;
        options.setup = context;
        // "<dialect>.rt": the compute shader of the material's surface() at a ray hit (fa/render/rt_custom.h).
        const std::string_view suffix = render::kRtCustomDialectSuffix;
        options.rtSurface = slang.ends_with(suffix);
        const std::string dialect = options.rtSurface ? slang.substr(0, slang.size() - suffix.size()) : slang;
        options.dialects = {dialect};
        auto r = compile_material(projectDir, materialPath, options);
        if (!r) return r.error();
        if (!r->ok || !r->twins.count(dialect)) {
            std::string message;
            for (const ShaderIssue& e : r->errors) message += (message.empty() ? "" : "\n") + e.to_string();
            if (message.empty()) message = "Material '" + materialPath + "' did not compile for " + dialect + ".";
            return Error{message, r->errors.empty() ? std::string() : r->errors[0].hint};
        }
        return r->twins.at(dialect);
    };
}

}  // namespace fa
