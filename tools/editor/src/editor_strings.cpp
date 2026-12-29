#include "editor_strings.h"

#include <string>

#include "editor_strings_files.h"
#include "fa/core/log.h"

namespace fa::editor {

void add_editor_strings(toolui::Strings& strings) {
    for (const auto& file : fa_editor_strings::files()) {
        const std::string_view path = file.path;  // "es/app.json"
        const std::string_view language = path.substr(0, path.find('/'));
        const std::string name = "tools/editor/strings/" + std::string(path);
        if (auto r = strings.add_file(language, file.data, name); !r) FA_ERROR("editor", "{}", r.error().to_string());
    }
}

}  // namespace fa::editor
