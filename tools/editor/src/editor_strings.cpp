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

toolui::Text described(const toolui::Strings& strings, std::string_view kind, std::string_view name,
                       std::string_view english) {
    // In English there is nothing to look up (and nothing to build: a panel asks for one per row).
    if (strings.language() == "en") return toolui::literal_text(std::string(english));
    std::string key = "reference.";
    key.append(kind).append(".").append(name);
    return toolui::literal_text(strings.translation_or(key, english));
}

bool language_offered(std::string_view language) { return language == "en"; }

std::string system_language(const toolui::Strings& strings, const std::vector<std::string>& wanted) {
    std::string best = strings.best_language(wanted);
    return language_offered(best) ? best : std::string("en");
}

std::string english_of(const toolui::Text& text) {
    static const toolui::Strings strings = [] {
        toolui::Strings out;
        add_editor_strings(out);
        return out;
    }();
    return strings.resolve_english(text);
}

}  // namespace fa::editor
