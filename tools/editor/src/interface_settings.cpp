#include "interface_settings.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <string_view>
#include <system_error>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/i18n.h"

namespace fa::editor {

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
    if (const auto it = json.find("language"); it != json.end()) {
        const std::string value = it->is_string() ? it->get<std::string>() : std::string();
        if (value == "system")
            settings.language.clear();
        else if (value == "pseudo" || is_language_tag(value))
            settings.language = value;
        else
            wrong_value(warnings, path + " /language", *it, "\"system\" or a language tag such as \"es\"");
    }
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
    const InterfaceSettings had = before ? *before : InterfaceSettings{};
    if (had.logLines != settings.logLines) json["logLines"] = settings.logLines;
    if (had.logMemoryMb != settings.logMemoryMb) json["logMemoryMb"] = settings.logMemoryMb;
    if (had.language != settings.language)
        json["language"] = settings.language.empty() ? std::string("system") : settings.language;
    std::filesystem::create_directories(file.parent_path(), ec);
    return fs::write_text(path, json.dump(2) + "\n");
}

}  // namespace fa::editor
