#include "settings_interface_page.h"

#include <algorithm>
#include <cmath>
#include <iterator>
#include <string>
#include <vector>

namespace fa::editor {

using namespace toolui;

void declare_interface_page(SettingsForm& form, InterfacePage& page) {
    InterfaceSettings& s = page.settings;
    if (page.chooseLanguage) {
        std::vector<DropOption> options;
        options.reserve(page.languages.size() + 2);
        options.push_back({.key = "system",
                           .name = Text("editor.settings.languageSystem"_k, Json{{"language", page.systemLanguage}})});
        for (const auto& [code, name] : page.languages) options.push_back({.key = code, .name = literal_text(name)});
        if (page.pseudo) options.push_back({.key = "pseudo", .name = "editor.settings.languagePseudo"_k});
        std::string value = s.language.empty() ? std::string("system") : s.language;
        if (form.choice("interface.language", "set:user:language", options, value)) {
            s.language = value == "system" ? std::string() : value;
            page.changed = true;
        }
    }
    {
        const DropOption options[] = {
            {.key = "system", .name = "editor.settings.themeSystem"_k},
            {.key = "dark", .name = "editor.settings.themeDark"_k},
            {.key = "light", .name = "editor.settings.themeLight"_k},
        };
        std::string theme = theme_choice_name(s.theme);
        if (form.choice("interface.theme", "set:user:theme", options, theme)) {
            for (const ThemeChoice choice : {ThemeChoice::System, ThemeChoice::Dark, ThemeChoice::Light})
                if (theme == theme_choice_name(choice)) s.theme = choice;
            page.changed = true;
        }
    }
    if (s.theme != ThemeChoice::Dark) form.note("themeNote", "editor.settings.themeNote"_k);
    {
        static constexpr int kPercents[] = {75, 90, 100, 110, 125, 150, 175, 200};
        std::vector<DropOption> options;
        options.reserve(std::size(kPercents) + 1);
        const auto offer = [&options](int percent) {
            options.push_back({.key = std::to_string(percent), .name = literal_text(std::to_string(percent) + "%")});
        };
        for (const int percent : kPercents) offer(percent);
        const int now = static_cast<int>(std::lround(std::clamp(s.scale, kMinUiScale, kMaxUiScale) * 100.0));
        // A scale the file sets between two steps is offered as it is.
        if (std::find(std::begin(kPercents), std::end(kPercents), now) == std::end(kPercents)) offer(now);
        std::string value = std::to_string(now);
        if (form.choice("interface.scale", "set:user:scale", options, value)) {
            for (const int percent : kPercents)
                if (value == std::to_string(percent)) {
                    s.scale = static_cast<double>(percent) / 100.0;
                    page.changed = true;
                }
        }
    }
    const Text why = page.project ? Text() : Text("editor.settings.openFirst"_k);
    const auto kept = [&](std::string_view row, const char* mark, bool& value) {
        page.changed |= form.toggle(row, mark, value, page.project, why);
    };
    kept("interface.names", "settings:names", s.buttonNames);
    kept("interface.motion", "set:user:motion", s.reduceMotion);
    kept("interface.playFull", "set:user:playFull", s.playFullWindow);
    kept("interface.onDemand", "set:user:onDemand", s.drawOnDemand);
    page.trackpadChanged |= form.toggle("interface.trackpad", "set:user:trackpad", page.trackpad);

    NumberFieldProps count;
    count.decimals = 0;
    count.limitsTyped = true;
    count.min = 1000.0;
    count.max = 2'000'000.0;
    count.step = 1000.0;
    double lines = s.logLines;  // applied when the edit ends: each step would cut the history and write the file
    if (form.number("interface.logLines", "set:user:logLines", lines, count, true)) {
        s.logLines = static_cast<int>(std::lround(std::clamp(lines, count.min, count.max)));
        page.changed = true;
    }
    count.min = 4.0;
    count.max = 1024.0;
    count.step = 4.0;
    double memory = s.logMemoryMb;
    if (form.number("interface.logMemory", "set:user:logMemory", memory, count, true)) {
        s.logMemoryMb = static_cast<int>(std::lround(std::clamp(memory, count.min, count.max)));
        page.changed = true;
    }
}

}  // namespace fa::editor
