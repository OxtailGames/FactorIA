#include "interface_settings.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <string_view>
#include <system_error>
#include <utility>

#include "fa/core/fs.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using toolui::operator""_k;
using toolui::literal_text;

const char* theme_choice_name(ThemeChoice theme) {
    static constexpr const char* kNames[] = {"system", "dark", "light"};
    return kNames[std::size_t(theme)];
}

namespace {

void wrong_value(std::vector<std::string>& warnings, const std::string& where, const Json& value, const char* wanted) {
    std::string shown = value.dump(-1, ' ', false, Json::error_handler_t::replace);
    if (shown.size() > 60) shown = shown.substr(0, 57) + "...";
    warnings.push_back(where + ": " + shown + " is not " + wanted + "; the default is used");
}

}  // namespace

InterfaceSettings read_interface_settings(const Json& settings, std::vector<std::string>& warnings) {
    InterfaceSettings out;
    if (!settings.is_object()) return out;
    const auto flag = [&](const char* key, bool& into) {
        const auto it = settings.find(key);
        if (it == settings.end()) return;
        if (it->is_boolean())
            into = it->get<bool>();
        else
            wrong_value(warnings, std::string("editor settings /settings/") + key, *it, "true or false");
    };
    flag("buttonNames", out.buttonNames);
    flag("reduceMotion", out.reduceMotion);
    flag("playFullWindow", out.playFullWindow);
    flag("drawOnDemand", out.drawOnDemand);
    return out;
}

Json interface_settings_json(const InterfaceSettings& settings) {
    return Json{{"buttonNames", settings.buttonNames},
                {"reduceMotion", settings.reduceMotion},
                {"playFullWindow", settings.playFullWindow},
                {"drawOnDemand", settings.drawOnDemand}};
}

void read_person_settings(const std::filesystem::path& file, InterfaceSettings& settings,
                          std::vector<std::string>& warnings) {
    std::error_code ec;
    if (file.empty() || !std::filesystem::exists(file, ec)) return;
    const std::string path = fs::path_to_utf8(file);
    const Result<std::string> text = fs::read_text(path);
    const Json json = text.ok() ? parse_json_lenient(*text) : Json();
    if (!json.is_object()) {
        warnings.push_back(path + ": not a JSON object; the default theme and scale are used");
        return;
    }
    if (const auto it = json.find("theme"); it != json.end()) {
        bool known = false;
        for (const ThemeChoice theme : {ThemeChoice::System, ThemeChoice::Dark, ThemeChoice::Light})
            if (it->is_string() && it->get<std::string>() == theme_choice_name(theme)) {
                settings.theme = theme;
                known = true;
            }
        if (!known) wrong_value(warnings, path + " /theme", *it, "\"system\", \"dark\" or \"light\"");
    }
    if (const auto it = json.find("uiScale"); it != json.end()) {
        const double value = it->is_number() ? it->get<double>() : 0.0;
        if (value >= kMinUiScale && value <= kMaxUiScale)
            settings.scale = value;
        else
            wrong_value(warnings, path + " /uiScale", *it, "a number from 0.75 to 2");
    }
    const auto whole = [&](const char* key, int least, int most, int& into, const char* hint) {
        const auto it = json.find(key);
        if (it == json.end()) return;
        const double value = it->is_number_integer() ? it->get<double>() : 0.0;
        if (value >= least && value <= most)
            into = static_cast<int>(value);
        else
            wrong_value(warnings, path + " /" + key, *it, hint);
    };
    whole("logLines", 1000, 2'000'000, settings.logLines, "a whole number from 1000 to 2000000");
    whole("logMemoryMb", 4, 1024, settings.logMemoryMb, "a whole number from 4 to 1024");
}

Result<void> write_person_settings(const std::filesystem::path& file, const InterfaceSettings& settings,
                                   const InterfaceSettings* before) {
    const std::string path = fs::path_to_utf8(file);
    Json json = Json::object();
    std::error_code ec;
    if (std::filesystem::exists(file, ec))
        if (const Result<std::string> text = fs::read_text(path); text.ok())
            if (Json was = parse_json_lenient(*text); was.is_object()) json = std::move(was);
    if (!before || before->theme != settings.theme) json["theme"] = theme_choice_name(settings.theme);
    if (!before || before->scale != settings.scale) json["uiScale"] = settings.scale;
    std::filesystem::create_directories(file.parent_path(), ec);
    return fs::write_text(path, json.dump(2) + "\n");
}

namespace {

// A name and its control on one line.
void open_row(toolui::Ui& ui, std::string_view key, toolui::TextKey name) {
    toolui::NodeDesc row;
    row.kind = "settingRow";
    row.layout.direction = toolui::Direction::Row;
    row.layout.gap = toolui::Space::X12;
    row.layout.align = toolui::Align::Center;
    row.layout.shrink = 0.0f;
    ui.open(key, row);
    toolui::LabelProps label;
    label.text = name;
    label.layout.grow = 1.0f;
    label.layout.minWidth = 0.0f;
    toolui::label(ui, "label", label);
}

void toggle(toolui::Ui& ui, std::string_view key, toolui::TextKey name, toolui::TextKey tip, bool& value,
            InterfaceDialogResult& out) {
    toolui::SwitchProps props;
    props.name = name;
    props.value = value;
    props.tooltip = tip;
    const toolui::ToggleResult r = toolui::toggle_switch(ui, key, props);
    if (r.changed) {
        value = r.on;
        out.changed = true;
    }
}

}  // namespace

InterfaceDialogResult declare_interface_settings(toolui::Ui& ui, InterfaceSettings& settings) {
    InterfaceDialogResult out;
    toolui::DialogProps props;
    props.title = "editor.settings.title"_k;
    props.buttons.push_back({.key = "done", .name = "editor.settings.done"_k, .primary = true, .cancel = true});
    props.layout.width = 380.0f;
    const toolui::DialogResult result = toolui::dialog(ui, "interface", props, [&](toolui::DialogResult&) {
        open_row(ui, "themeRow", "editor.settings.theme"_k);
        {
            const toolui::DropOption options[] = {
                {.key = "system", .name = "editor.settings.themeSystem"_k},
                {.key = "dark", .name = "editor.settings.themeDark"_k},
                {.key = "light", .name = "editor.settings.themeLight"_k},
            };
            toolui::DropDownProps theme;
            theme.name = "editor.settings.theme"_k;
            theme.options = options;
            theme.value = theme_choice_name(settings.theme);
            theme.tooltip = "editor.settings.themeTip"_k;
            theme.layout.width = 140.0f;
            const toolui::DropDownResult r = toolui::drop_down(ui, "theme", theme);
            for (const ThemeChoice choice : {ThemeChoice::System, ThemeChoice::Dark, ThemeChoice::Light})
                if (r.changed && r.value == theme_choice_name(choice)) {
                    settings.theme = choice;
                    out.changed = true;
                }
        }
        ui.close();
        open_row(ui, "scaleRow", "editor.settings.scale"_k);
        {
            static constexpr int kPercents[] = {75, 90, 100, 110, 125, 150, 175, 200};
            std::vector<toolui::DropOption> options;
            for (const int percent : kPercents)
                options.push_back(
                    {.key = std::to_string(percent), .name = literal_text(std::to_string(percent) + "%")});
            const int now = int(std::lround(std::clamp(settings.scale, kMinUiScale, kMaxUiScale) * 100.0));
            // A scale the file sets between two steps is offered as it is.
            if (std::find(std::begin(kPercents), std::end(kPercents), now) == std::end(kPercents))
                options.push_back({.key = std::to_string(now), .name = literal_text(std::to_string(now) + "%")});
            toolui::DropDownProps scale;
            scale.name = "editor.settings.scale"_k;
            scale.options = options;
            scale.value = std::to_string(now);
            scale.layout.width = 140.0f;
            const toolui::DropDownResult r = toolui::drop_down(ui, "scale", scale);
            if (r.changed) {
                for (const int percent : kPercents)
                    if (r.value == std::to_string(percent)) {
                        settings.scale = double(percent) / 100.0;
                        out.changed = true;
                    }
            }
        }
        ui.close();
        toggle(ui, "names", "editor.settings.names"_k, "editor.settings.namesTip"_k, settings.buttonNames, out);
        toggle(ui, "motion", "editor.settings.motion"_k, "editor.settings.motionTip"_k, settings.reduceMotion, out);
        toggle(ui, "playFull", "editor.settings.playFull"_k, "editor.settings.playFullTip"_k, settings.playFullWindow,
               out);
        toggle(ui, "onDemand", "editor.settings.onDemand"_k, "editor.settings.onDemandTip"_k, settings.drawOnDemand,
               out);
        if (settings.theme != ThemeChoice::Dark) {
            toolui::LabelProps note;
            note.text = "editor.settings.themeNote"_k;
            note.dim = true;
            note.wrap = true;
            note.font = toolui::FontStep::Small;
            toolui::label(ui, "themeNote", note);
        }
    });
    out.closed = !result.chosen.empty();
    return out;
}

}  // namespace fa::editor
