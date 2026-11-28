// resolve_module_path (fa/script/module_path.h).
#include "fa/script/module_path.h"

#include <format>

#include "fa/core/fs.h"

namespace fa {

std::string module_file_of(const std::string& name) {
    const std::size_t q = name.find("?v=");
    return q == std::string::npos ? name : name.substr(0, q);
}

Result<std::string> resolve_module_path(const std::string& base, const std::string& spec,
                                        const std::function<bool(const std::string&)>& exists) {
    if (spec == "factoria" || spec == "factoria:test") return spec;
    const bool baseIsProject = !base.empty() && base[0] != '<' && base != "factoria" && base != "factoria:test";
    const std::string in = baseIsProject ? " in '" + base + "'" : std::string();
    std::string joined;
    if (spec.rfind("./", 0) == 0 || spec.rfind("../", 0) == 0) {
        if (!baseIsProject) {
            joined = spec;  // no importing module (REPL, entry): relative to the project root
        } else {
            const std::string dir = fs::parent(base);
            joined = dir.empty() ? spec : dir + "/" + spec;
        }
    } else {
        joined = spec;
        if (!joined.empty() && joined[0] == '/' && !fs::is_absolute(joined)) joined.erase(0, 1);
    }
    auto norm = fs::normalize_checked(joined);
    if (!norm) return Error{std::format("cannot resolve import \"{}\"{}: {}", spec, in, norm.error().to_string())};
    std::string path = *norm;
    if (path.find('*') != std::string::npos) {
        // A glob import of JSON data: `import tables from "../data/dialogue/*.json"`. Only the file name may hold `*`. The
        // spec may be a module name this function returned, with its "?v=N" (import_module's pre-pass imports a test's
        // dependencies by name): the check reads the file part.
        const std::string file = module_file_of(path);
        const std::string dir = fs::parent(file), pattern = fs::filename(file);
        if (dir.find('*') != std::string::npos || pattern.find("**") != std::string::npos ||
            fs::extension(pattern) != ".json")
            return Error{std::format(
                "cannot resolve import \"{}\"{}: a glob import takes `*` in the file name only and names JSON data, "
                "like \"../data/dialogue/*.json\" (no `**`, no `*` in a folder, no other extension)",
                spec, in)};
    } else if (!exists(path) && fs::extension(path).empty() && exists(path + ".js")) {
        path += ".js";
    }
    return path;
}

}  // namespace fa
