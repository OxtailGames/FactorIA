// The editor in the person's language: the tables in tools/editor/strings, the choice in Interface settings, and that
// nothing a person reads is left without a key.
#include <doctest.h>

#include <algorithm>
#include <cctype>
#include <filesystem>
#include <regex>
#include <set>
#include <string>
#include <vector>

#include "editor_strings.h"
#include "fa/core/fs.h"
#include "fa/core/i18n.h"
#include "fa/core/json.h"
#include "fa/toolui/text.h"
#include "fa_test_paths.h"
#include "interface_settings.h"

using namespace fa;
using namespace fa::editor;
using toolui::operator""_k;

namespace {

namespace stdfs = std::filesystem;

stdfs::path repo(const char* rel) { return fs::path_from_utf8(FA_REPO_ROOT) / rel; }

// Where the literal that opens at `i` closes: its quote, or the end of a raw string's `)delimiter"`.
std::size_t literal_end(const std::string& text, std::size_t i) {
    const char quote = text[i];
    if (quote == '"' && i > 0 && text[i - 1] == 'R') {
        const std::size_t open = text.find('(', i);
        const std::size_t end = text.find(")" + text.substr(i + 1, open - i - 1) + "\"", open);
        return end == std::string::npos ? text.size() - 1 : end + open - i;
    }
    for (++i; i < text.size() && text[i] != quote; ++i)
        if (text[i] == '\\') ++i;
    return std::min(i, text.size() - 1);
}

// C++ source without its comments, so a key written as an example in one counts for nothing.
std::string without_comments(const std::string& text) {
    std::string out;
    out.reserve(text.size());
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (text.compare(i, 2, "//") == 0) {
            const std::size_t end = text.find('\n', i);
            i = end == std::string::npos ? text.size() : end - 1;
        } else if (text.compare(i, 2, "/*") == 0) {
            const std::size_t end = text.find("*/", i + 2);
            i = end == std::string::npos ? text.size() : end + 1;
        } else if (c == '"' || (c == '\'' && !(i > 0 && std::isalnum(static_cast<unsigned char>(text[i - 1])) != 0))) {
            const std::size_t end = literal_end(text, i);
            out.append(text, i, end - i + 1);
            i = end;
        } else {
            out += c;
        }
    }
    return out;
}

// The text of every source file under the two folders that show texts of the editor.
std::vector<std::pair<std::string, std::string>> sources() {
    std::vector<std::pair<std::string, std::string>> out;
    for (const char* dir : {"tools/editor/src", "tools/toolui/src", "tools/toolui/include"})
        for (const auto& entry : stdfs::recursive_directory_iterator(repo(dir))) {
            const std::string ext = fs::path_to_utf8(entry.path().extension());
            if (ext != ".cpp" && ext != ".h" && ext != ".mm") continue;
            auto text = fs::read_text(fs::path_to_utf8(entry.path()));
            REQUIRE(text.ok());
            out.emplace_back(fs::path_to_utf8(entry.path().filename()), without_comments(text.value()));
        }
    REQUIRE(out.size() > 200);
    return out;
}

// Every match of `pattern`'s first group in `text`.
std::vector<std::string> matches(const std::string& text, const std::regex& pattern) {
    std::vector<std::string> out;
    for (std::sregex_iterator it(text.begin(), text.end(), pattern), end; it != end; ++it)
        out.push_back((*it)[1].str());
    return out;
}

// The editor's tables of a language, merged.
StringTable tables_of(const std::string& language) {
    StringTable out;
    for (const auto& entry : stdfs::directory_iterator(repo("tools/editor/strings") / language)) {
        if (entry.path().extension() != ".json") continue;
        auto text = fs::read_text(fs::path_to_utf8(entry.path()));
        REQUIRE(text.ok());
        auto doc = parse_json(text.value(), fs::path_to_utf8(entry.path().filename()));
        REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
        auto table = parse_string_table(doc.value(), language, fs::path_to_utf8(entry.path().filename()));
        REQUIRE_MESSAGE(table.ok(), (table.ok() ? std::string() : table.error().to_string()));
        for (auto& [key, value] : table.value().entries)
            CHECK_MESSAGE(out.entries.emplace(key, std::move(value)).second, language << ": " << key << " twice");
    }
    return out;
}

// The {arguments} of an entry, of all its plural forms.
std::set<std::string> arguments(const StringEntry& entry) {
    static const std::regex kArgument(R"(\{([A-Za-z0-9_]+)\})");
    std::set<std::string> out;
    for (const std::string& name : matches(entry.text, kArgument)) out.insert(name);
    for (const auto& [category, form] : entry.forms)
        for (const std::string& name : matches(form, kArgument)) out.insert(name);
    return out;
}

}  // namespace

TEST_CASE("language: every key of the sources has English, and every English key is used") {
    toolui::Strings strings;
    add_editor_strings(strings);
    static const std::regex kKey(R"re("([A-Za-z0-9_.]+)"_k)re");
    static const std::regex kName(R"re("(editor\.[A-Za-z0-9_.]*)")re");
    std::set<std::string> named;
    for (const auto& [file, text] : sources()) {
        for (const std::string& key : matches(text, kKey)) CHECK_MESSAGE(strings.has(key), file << ": " << key);
        for (const std::string& name : matches(text, kName)) named.insert(name);
    }
    // A key put together from a prefix ("editor.settings.row." + id). "editor.ui." names the commands, not texts.
    std::vector<std::string> prefixes;
    for (const std::string& name : named)
        if (name.ends_with('.') && name != "editor.ui.") prefixes.push_back(name);
    for (const auto& [key, entry] : tables_of("en").entries)
        CHECK_MESSAGE(
            (named.count(key) != 0 || std::any_of(prefixes.begin(), prefixes.end(),
                                                  [&](const std::string& prefix) { return key.starts_with(prefix); })),
            "no source uses " << key);
}

TEST_CASE("language: what Spanish has no text for is listed, and nothing else") {
    auto listed = fs::read_text(fs::path_to_utf8(repo("tools/editor/strings/es/_missing.txt")));
    REQUIRE(listed.ok());
    std::set<std::string> list;
    std::size_t from = 0;
    while (from < listed.value().size()) {
        std::size_t end = listed.value().find('\n', from);
        if (end == std::string::npos) end = listed.value().size();
        std::string line = listed.value().substr(from, end - from);
        from = end + 1;
        if (!line.empty() && line.back() == '\r') line.pop_back();
        if (!line.empty() && line.front() != '#') list.insert(line);
    }
    toolui::Strings strings;
    add_editor_strings(strings);
    const std::vector<std::string> gone = strings.missing_keys("es");
    const std::set<std::string> missing(gone.begin(), gone.end());
    for (const std::string& key : missing)
        CHECK_MESSAGE(list.count(key) != 0, "neither translated nor listed: " << key);
    for (const std::string& key : list)
        CHECK_MESSAGE(missing.count(key) != 0, "listed but translated or unknown: " << key);
}

TEST_CASE("language: a translation takes the arguments and the plural forms of its English") {
    const StringTable english = tables_of("en");
    for (const auto& folder : stdfs::directory_iterator(repo("tools/editor/strings"))) {
        const std::string language = fs::path_to_utf8(folder.path().filename());
        if (!folder.is_directory() || language == "en") continue;
        for (const auto& [key, entry] : tables_of(language).entries) {
            const auto it = english.entries.find(key);
            REQUIRE_MESSAGE(it != english.entries.end(), language << ": no English for " << key);
            CHECK_MESSAGE(arguments(entry) == arguments(it->second), language << ": the arguments of " << key);
            CHECK_MESSAGE(entry.plural() == it->second.plural(), language << ": the plural forms of " << key);
            if (entry.plural()) {
                for (const PluralCategory category : plural_categories(language))
                    CHECK_MESSAGE(entry.forms.count(category) != 0, language << ": a plural form of " << key);
            }
        }
    }
}

TEST_CASE("language: English and the languages there are, named in their own words") {
    toolui::Strings strings;
    add_editor_strings(strings);
    REQUIRE(strings.languages().size() >= 3);
    CHECK(strings.languages().front() == "en");
    CHECK(strings.languages().back() == "pseudo");
    CHECK(strings.language_name("es") == "Español");
    CHECK(strings.best_language({"es-MX", "en-US"}) == "es");
    CHECK(strings.best_language({"ja-JP"}) == "en");
    CHECK(strings.best_language({}) == "en");

    const auto generation = strings.generation();
    CHECK_FALSE(strings.set_language("xx").ok());
    CHECK(strings.language() == "en");
    CHECK(strings.generation() == generation);
    REQUIRE(strings.set_language("es").ok());
    CHECK(strings.generation() > generation);
    CHECK(strings.resolve("editor.menu.item.file"_k) == "Archivo");
    CHECK(strings.resolve_english("editor.menu.item.file"_k) == "File");
}

TEST_CASE("language: the person's choice is read, written and left alone when it did not change") {
    const std::filesystem::path dir = std::filesystem::temp_directory_path() / "fa_editor_language_test";
    std::filesystem::remove_all(dir);
    std::filesystem::create_directories(dir);
    const std::filesystem::path file = dir / kPersonSettingsFile;

    InterfaceSettings before;
    InterfaceSettings chosen = before;
    chosen.language = "es";
    REQUIRE(write_person_settings(file, chosen, &before).ok());
    InterfaceSettings read;
    std::vector<std::string> wrong;
    read_person_settings(file, read, wrong);
    CHECK(wrong.empty());
    CHECK(read.language == "es");

    // The system's again is written as such.
    InterfaceSettings system = read;
    system.language.clear();
    REQUIRE(write_person_settings(file, system, &read).ok());
    read_person_settings(file, read, wrong);
    CHECK(wrong.empty());
    CHECK(read.language.empty());
    std::filesystem::remove_all(dir);
}

namespace {

// The string literals with words inside the arguments of every literal_text(), Text::literal() and Text::kept() call.
std::vector<std::string> fixed_words(const std::string& text) {
    std::vector<std::string> out;
    const auto name_char = [](char c) { return std::isalnum(static_cast<unsigned char>(c)) != 0 || c == '_'; };
    int depth = -1;  // parentheses open inside such a call, -1 outside one
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (text.compare(i, 2, "//") == 0) {
            i = std::min(text.find('\n', i), text.size() - 1);
        } else if (text.compare(i, 2, "/*") == 0) {
            const std::size_t end = text.find("*/", i + 2);
            i = end == std::string::npos ? text.size() - 1 : end + 1;
        } else if (c == '"' || (c == '\'' && !(i > 0 && name_char(text[i - 1])))) {
            const std::size_t end = literal_end(text, i);
            std::string said;
            for (++i; i < end; ++i) {
                if (text[i] == '\\')
                    ++i;  // an escape is no word
                else
                    said += text[i];
            }
            i = end;
            const bool key = text.compare(end + 1, 2, "_k") == 0;
            if (depth >= 0 && c == '"' && !key) {
                const std::string bare = std::regex_replace(said, std::regex(R"(\{[^}]*\})"), "");
                if (std::regex_search(bare, std::regex("[A-Za-z]{2}"))) out.push_back(said);
            }
        } else if (depth >= 0 && c == '(') {
            ++depth;
        } else if (depth >= 0 && c == ')') {
            if (--depth == 0) depth = -1;
        } else if (depth < 0 && (i == 0 || !name_char(text[i - 1]))) {
            for (const char* call : {"literal_text(", "Text::literal(", "Text::kept("}) {
                const std::size_t size = std::string_view(call).size();
                if (text.compare(i, size, call) != 0) continue;
                depth = 1;
                i += size - 1;
                break;
            }
        }
    }
    return out;
}

}  // namespace

TEST_CASE("no fixed text: what is shown as it is holds no words") {
    // What may stay in a literal, by file: it is not of any language.
    const std::set<std::pair<std::string, std::string>> allowed{
        // Names of the data a panel reads and writes (JSON keys, ids, code names), passed to what finds the text.
        {"anim_forms.cpp", "summary"},
        {"anim_graph_forms.cpp", "message"},
        {"anim_graph_forms.cpp", "name"},
        {"anim_graph_forms.cpp", "weight"},
        {"anim_graph_forms.cpp", "state"},
        {"anim_graph_forms.cpp", "clip"},
        {"bone_tools.cpp", "note"},
        {"devices_panel.cpp", "platform"},
        {"devices_panel.cpp", "message"},
        {"foliage_tool.cpp", "historyReset"},
        {"inspector_panel.cpp", "summary"},
        {"inspector_panel.cpp", "name"},
        {"inspector_panel.cpp", "note"},
        {"lightmap_panel.cpp", "file"},
        {"lightmap_panel.cpp", "width"},
        {"lightmap_panel.cpp", "height"},
        {"modeler_panel.cpp", "doc"},
        {"modeler_panel.cpp", "message"},
        {"modeler_panel.cpp", "hint"},
        {"modeler_panel_side.cpp", "doc"},
        {"project_windows.cpp", "level_check"},
        {"settings_memory_page.cpp", "summary"},
        // What a person types as it is: an example of an expression, of a command line, of an address.
        {"anim_graph_panel.cpp", "speed > 0.1 && grounded"},
        {"settings_tools_page.cpp", "scenario"},
        {"settings_tools_page.cpp", "https://mcp.scenario.com/mcp"},
        {"settings_tools_page.cpp", "Authorization"},  // the name of an HTTP header
        {"settings_tools_page.cpp", "npx"},
        {"settings_tools_page.cpp", "-y @scope/server --api-key {key}"},
        {"settings_tools_page.cpp", "NAME"},
        {"project_file_editors.cpp", "tools/editors/"},  // a path
        {"project_file_editors.cpp", ".js"},
        {"project_file_editors.cpp", "null"},  // JSON
        // Units, the same in every language.
        {"perf_panel.cpp", "ms"},
        {"perf_panel.cpp", "fps"},
        {"sound_panel.cpp", "100 Hz"},
        {"sound_panel.cpp", "1 kHz"},
        {"sound_panel.cpp", "10 kHz"},
        {"files_actions.cpp", "UVs"},  // the term of 3D work, the same in every language
        // Identifiers of the platforms, written into factoria.json and shown as they are.
        {"platform_settings.cpp", "APK"},
        {"platform_settings.cpp", "Pico"},
        {"platform_settings.cpp", "Game"},
        {"platform_settings.cpp", "ActionGame"},
        {"platform_settings.cpp", "AdventureGame"},
        {"platform_settings.cpp", "ArcadeGame"},
        {"platform_settings.cpp", "BoardGame"},
        {"platform_settings.cpp", "BlocksGame"},
        {"platform_settings.cpp", "CardGame"},
        {"platform_settings.cpp", "KidsGame"},
        {"platform_settings.cpp", "LogicGame"},
        {"platform_settings.cpp", "RolePlaying"},
        {"platform_settings.cpp", "Shooter"},
        {"platform_settings.cpp", "Simulation"},
        {"platform_settings.cpp", "SportsGame"},
        {"platform_settings.cpp", "StrategyGame"},
        {"settings_platform_page.cpp", "INTERNET"},
        {"settings_platform_page.cpp", "ACCESS_NETWORK_STATE"},
        {"settings_platform_page.cpp", "VIBRATE"},
        {"settings_platform_page.cpp", "WAKE_LOCK"},
        // The name of a component or a command before the engine's own message.
        {"anim3d_view_inspector.cpp", "SpringBones: "},
        {"anim3d_view_inspector.cpp", "rig.add_chain: "},
    };
    std::set<std::pair<std::string, std::string>> used;
    for (const auto& [file, text] : sources()) {
        if (file.starts_with("autotest")) continue;
        for (const std::string& said : fixed_words(text)) {
            CHECK_MESSAGE(allowed.contains({file, said}),
                          file << ": \"" << said << "\" needs a key (or a reason in this list)");
            used.insert({file, said});
        }
    }
    for (const auto& entry : allowed)
        CHECK_MESSAGE(used.contains(entry), entry.first << ": \"" << entry.second << "\" is no longer there");
}
