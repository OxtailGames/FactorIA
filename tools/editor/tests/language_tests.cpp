// The editor in the person's language: the tables in tools/editor/strings, the choice in Interface settings, and that
// nothing a person reads is left without a key.
#include <doctest.h>

#include <algorithm>
#include <cctype>
#include <filesystem>
#include <map>
#include <regex>
#include <set>
#include <sstream>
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

    // Only a whole translation is offered: a system in another language starts in English.
    CHECK(fa::editor::language_offered("en"));
    CHECK_FALSE(fa::editor::language_offered("es"));
    CHECK(fa::editor::system_language(strings, {"es-ES", "en-US"}) == "en");
    CHECK(fa::editor::system_language(strings, {}) == "en");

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
        {"files_actions.cpp", "UVs"},       // the term of 3D work, the same in every language
        {"lightmap_panel.cpp", "message"},  // a key of a command's answer
        // Product names, the same in every language.
        {"setup_job.cpp", "Android SDK"},
        {"setup_job.cpp", "CMake"},
        {"setup_job.cpp", "Xcode"},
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
        // A command's name before its own error, which stays in English.
        {"world_map_section.cpp", "terrain.from_map: "},
        {"world_map_section.cpp", "worldmap.create: "},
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

// --- No English piece composed into a message ---------------------------------------------------------------------
//
// How it decides. The sources are cut into statements. A literal of two or more words of letters (what is between
// {braces}, escapes and %d-like marks do not count) is a piece of a message when
//   - it is added to something (`+`, `+=`),
//   - it is inside std::format, append or snprintf,
//   - it is inside a call that shows text (notify, set_status, note, panel_note, note_error, say, literal_text,
//     Text::literal, Text::kept),
//   - it is assigned to what a widget shows (label, tooltip, title, note, hint, error...), or
//   - it is returned.
// A statement that names an English reader (a command's error, the log, english(), a check of the autotest) is left
// alone. A "..."_k is a key, never a piece.

namespace {

struct Token {
    std::string_view text;
    std::size_t at = 0;
    bool literal() const {
        return !text.empty() && (text[0] == '"' || text.starts_with("R\"") || text.starts_with("u8\""));
    }
};

// The tokens of a source without comments: literals whole (with their _k), words, += and single characters.
std::vector<Token> tokens_of(const std::string& text) {
    std::vector<Token> out;
    const auto word = [](char c) { return std::isalnum(static_cast<unsigned char>(c)) != 0 || c == '_'; };
    bool lineStart = true;
    for (std::size_t i = 0; i < text.size();) {
        const char c = text[i];
        if (std::isspace(static_cast<unsigned char>(c)) != 0) {
            lineStart = lineStart || c == '\n';
            ++i;
            continue;
        }
        if (c == '#' && lineStart) {  // a preprocessor line, with its continuations
            for (; i < text.size() && !(text[i] == '\n' && text[i - 1] != '\\'); ++i) {
            }
            continue;
        }
        lineStart = false;
        std::size_t end = i + 1;
        const bool raw = text.compare(i, 2, "R\"") == 0, utf8 = text.compare(i, 3, "u8\"") == 0;
        if (c == '"' || c == '\'' || raw || utf8) {
            end = literal_end(text, raw ? i + 1 : utf8 ? i + 2 : i) + 1;
            while (end < text.size() && word(text[end])) ++end;
        } else if (word(c)) {
            while (end < text.size() && word(text[end])) ++end;
        } else if (text.compare(i, 2, "+=") == 0 || text.compare(i, 2, "++") == 0 || text.compare(i, 2, "==") == 0 ||
                   text.compare(i, 2, "!=") == 0 || text.compare(i, 2, "<=") == 0 || text.compare(i, 2, ">=") == 0) {
            end = i + 2;
        }
        out.push_back({std::string_view(text).substr(i, end - i), i});
        i = end;
    }
    return out;
}

int words_of(std::string_view literal) {
    const std::size_t open = literal.find('"'), close = literal.rfind('"');
    std::string said(literal.substr(open + 1, close - open - 1));
    said = std::regex_replace(said, std::regex(R"(\{[^{}]*\}|\\[ntr]|%[-0-9.]*[a-z]+)"), " ");
    std::istringstream in(said);
    int count = 0;
    for (std::string part; in >> part;) {
        while (!part.empty() && std::string_view(".,:;!?()'\"").find(part.front()) != std::string_view::npos)
            part.erase(0, 1);
        while (!part.empty() && std::string_view(".,:;!?()'\"").find(part.back()) != std::string_view::npos)
            part.pop_back();
        if (!part.empty() && std::all_of(part.begin(), part.end(),
                                         [](char c) { return std::isalpha(static_cast<unsigned char>(c)) != 0; }))
            ++count;
    }
    return count;
}

// Whether the literal at `i` of a statement is a piece of a message a person reads.
bool composed(const std::vector<Token>& st, std::size_t i) {
    const std::string_view prev = i > 0 ? st[i - 1].text : std::string_view();
    const std::string_view next = i + 1 < st.size() ? st[i + 1].text : std::string_view();
    if (prev == "+" || prev == "+=" || next == "+") return true;
    static const std::set<std::string_view> calls{"format", "append",     "snprintf",   "notify",       "set_status",
                                                  "note",   "panel_note", "note_error", "literal_text", "literal",
                                                  "kept",   "text",       "say"};
    int closed = 0;
    for (std::size_t j = i; j-- > 0;) {
        const std::string_view t = st[j].text;
        if (t == ")" || t == "]" || t == "}") ++closed;
        if (t == "(" || t == "[" || t == "{") {
            if (closed > 0)
                --closed;
            else if (t == "(" && j > 0 && calls.contains(st[j - 1].text))
                return true;
        }
    }
    static const std::set<std::string_view> fields{"label",   "tooltip",   "title",  "note",   "hint",    "error",
                                                   "status",  "why",       "reason", "tip",    "caption", "message",
                                                   "summary", "name",      "notice", "error_", "status_", "note_",
                                                   "warning", "openError", "notice_"};
    for (std::size_t j = i; j-- > 1;)
        if (st[j].text == "=" || st[j].text == "+=") {
            if (fields.contains(st[j - 1].text)) return true;
            break;
        }
    return std::any_of(st.begin(), st.end(), [](const Token& t) { return t.text == "return"; });
}

// The lines of `text` (a source without comments) that hold a piece of a composed message.
std::vector<std::pair<int, std::string>> composed_pieces(const std::string& text) {
    static const std::set<std::string_view> english{
        "make_error", "Error",         "CommandError", "CommandResult", "log_info",      "log_warn", "log_error",
        "log_debug",  "FA_DEBUG",      "FA_INFO",      "FA_WARN",       "FA_ERROR",      "at_check", "english",
        "english_of", "fprintf",       "printf",       "cerr",          "cout",          "fatal",    "refuse",
        "FA_ASSERT",  "static_assert", "assert",       "logic_error",   "runtime_error", "err"};
    std::vector<std::pair<int, std::string>> out;
    std::vector<Token> st;
    const auto flush = [&] {
        if (std::none_of(st.begin(), st.end(), [](const Token& t) { return english.contains(t.text); }))
            for (std::size_t i = 0; i < st.size(); ++i)
                if (st[i].literal() && !st[i].text.ends_with("_k") && words_of(st[i].text) >= 2 && composed(st, i))
                    out.emplace_back(
                        1 + static_cast<int>(std::count(text.begin(), text.begin() + std::ptrdiff_t(st[i].at), '\n')),
                        std::string(st[i].text.substr(0, 60)));
        st.clear();
    };
    const std::vector<Token> all = tokens_of(text);
    std::vector<bool> blocks;  // of the open braces: a block's ends a statement, an initializer's does not
    int parens = 0;
    for (std::size_t i = 0; i < all.size(); ++i) {
        const std::string_view t = all[i].text;
        if (t == "(") ++parens;
        if (t == ")") --parens;
        if (t == "{") {
            static const std::set<std::string_view> before{")", "else",  "do",      "try",      "{",        "}",
                                                           ";", "const", "mutable", "override", "noexcept", ":"};
            static const std::set<std::string_view> heads{"namespace", "struct", "class",  "enum",
                                                          "if",        "for",    "switch", "while"};
            const bool block = (i > 0 && before.contains(all[i - 1].text)) ||
                               (!st.empty() && parens == 0 && heads.contains(st.front().text));
            blocks.push_back(block);
            if (block) {
                flush();
                continue;
            }
        } else if (t == "}") {
            const bool block = blocks.empty() || blocks.back();
            if (!blocks.empty()) blocks.pop_back();
            if (block) {
                flush();
                continue;
            }
        } else if (t == ";" && (blocks.empty() || blocks.back())) {
            flush();
            continue;
        }
        st.push_back(all[i]);
    }
    flush();
    return out;
}

}  // namespace

TEST_CASE("no composed text: the scan finds a planted piece of each kind") {
    const auto found = [](const std::string& source) { return composed_pieces(source).size(); };
    CHECK(found(R"(void f() { notify("Could not save " + path); })") == 1);
    CHECK(found(R"(void f() { notify(toolui::literal_text("Could not save"), 2); })") == 1);
    CHECK(found(R"(void f() { x = toolui::Text::kept("Saved the scene"); })") == 1);
    CHECK(found(R"(void f() { s = std::format("Saved {} of {}", a, b); })") == 1);
    CHECK(found(R"(void f() { s += " files were moved"; })") == 1);
    CHECK(found(R"(void f() { std::snprintf(buf, n, "%d rows were set", rows); })") == 1);
    CHECK(found(R"(void f() { item.tooltip = "Remove the entity"; })") == 1);
    CHECK(found(R"(void f() { if (x) { job.error = x ? "The file is gone" : ""; } })") == 1);
    CHECK(found(R"(const char* f() { return "Nothing to save"; })") == 1);
    CHECK(found(R"(Item i = {make("x"), [] { panel_note(ui, "n", "No sheet yet"); }};)") == 1);
    // Keys, names, what an assistant or the log reads.
    CHECK(found(R"(void f() { notify("editor.a.say.couldNotSave"_k, 2); })") == 0);
    CHECK(found(R"(void f() { item.atName = "tree:ctx:" + name; })") == 0);
    CHECK(found(R"(CommandResult f() { return CommandResult::fail("No project is open."); })") == 0);
    CHECK(found(R"(void f() { FA_WARN("editor", "could not save " + path); })") == 0);
    CHECK(found(R"(void f() { at_check(ok, "the panel says " + why); })") == 0);
}

TEST_CASE("no composed text: no file gains an English piece") {
    // Pieces still in the sources, by file: a ratchet. A file not listed holds none. Converting one lowers its number
    // here; a new piece anywhere fails. Among them are words that stay English (what editor.ui.* answers an assistant,
    // what is written into files, names of entities), which the scan cannot tell from the rest.
    const std::map<std::string, std::size_t> left{
        {"agent_ui.cpp", 32},
        {"agent_ui_person.cpp", 1},
        {"ai_asset_approval.cpp", 6},
        {"ai_changes_editor.cpp", 6},
        {"ai_chat.cpp", 14},
        {"ai_editor.cpp", 3},
        {"ai_panel.cpp", 10},
        {"ai_project_edit.cpp", 3},
        {"ai_project_ui.cpp", 5},
        {"ai_revert.cpp", 4},
        {"ai_review.cpp", 6},
        {"ai_runs.cpp", 13},
        {"ai_settings.cpp", 6},
        {"anim3d_editor.cpp", 5},
        {"anim3d_model.cpp", 13},
        {"anim_clips_panel.cpp", 3},
        {"anim_edit.cpp", 6},
        {"anim_generate.cpp", 5},
        {"anim_graph_model.cpp", 11},
        {"anim_graph_panel.cpp", 9},
        {"anim_model.cpp", 3},
        {"art_check_model.cpp", 5},
        {"auto_play_job.cpp", 12},
        {"bone_autorig.cpp", 5},
        {"bone_tools.cpp", 10},
        {"canvas.cpp", 3},
        {"cells_panel.cpp", 3},
        {"child_command_job.cpp", 10},
        {"curves.cpp", 4},
        {"data.cpp", 69},
        {"device_call.cpp", 1},
        {"devices_model.cpp", 10},
        {"dialogue_editor.cpp", 1},
        {"dialogue_panel.cpp", 1},
        {"dialogue_preview.cpp", 7},
        {"dock.cpp", 9},
        {"dock_layout.cpp", 2},
        {"dressup_edit.cpp", 12},
        {"dressup_model.cpp", 15},
        {"dressup_section.cpp", 1},
        {"editor_app.cpp", 17},
        {"editor_camera_model.cpp", 11},
        {"editor_camera_ui.cpp", 1},
        {"entity_clipboard.cpp", 2},
        {"export_job.cpp", 9},
        {"export_model.cpp", 1},
        {"export_panel.cpp", 1},
        {"feedback_panel.cpp", 8},
        {"feedback_share_model.cpp", 28},
        {"feedback_share_ui.cpp", 18},
        {"file_kinds.cpp", 9},
        {"files_move.cpp", 1},
        {"files_panel.cpp", 1},
        {"folder_picker.cpp", 26},
        {"foliage_tool.cpp", 1},
        {"graph_model.cpp", 3},
        {"graph_preview.cpp", 25},
        {"help_docs.cpp", 8},
        {"hierarchy_panel.cpp", 1},
        {"image_feed.cpp", 1},
        {"image_light.cpp", 3},
        {"image_model.cpp", 37},
        {"image_model.h", 3},
        {"image_model_tools.cpp", 9},
        {"image_panel.cpp", 1},
        {"image_panel_side.cpp", 1},
        {"image_provider.cpp", 11},
        {"input_keys.cpp", 3},
        {"input_probe.cpp", 2},
        {"inspector_complex.cpp", 4},
        {"inspector_model.cpp", 4},
        {"inspector_panel.cpp", 10},
        {"interface_settings.cpp", 3},
        {"layout.cpp", 2},
        {"layout_store.cpp", 12},
        {"level_editor.cpp", 1},
        {"level_gen_model.cpp", 16},
        {"level_gen_panel.cpp", 1},
        {"level_guides.cpp", 10},
        {"level_guides_tool.cpp", 3},
        {"level_model.cpp", 51},
        {"level_panel.cpp", 1},
        {"lightmap_panel.cpp", 7},
        {"lists.cpp", 6},
        {"lists_table.cpp", 1},
        {"lists_tree.cpp", 2},
        {"log_panel.cpp", 1},
        {"material_graph_canvas.cpp", 1},
        {"material_graph_editor.cpp", 5},
        {"material_graph_thumbs.cpp", 1},
        {"menus.cpp", 2},
        {"model_paint_tool.cpp", 8},
        {"modeler_before_after.cpp", 2},
        {"modeler_editor.cpp", 17},
        {"modeler_jobs.cpp", 1},
        {"modeler_model.cpp", 18},
        {"modeler_panel_more.cpp", 1},
        {"modeler_panel_side.cpp", 2},
        {"modeler_panel_view.cpp", 1},
        {"motion_debug_model.cpp", 1},
        {"music_editor.cpp", 1},
        {"music_mixer_panel.cpp", 14},
        {"music_model.cpp", 21},
        {"music_model.h", 2},
        {"music_preview.cpp", 2},
        {"music_roll_panel.cpp", 5},
        {"network_model.cpp", 2},
        {"node_graph.cpp", 9},
        {"outline_draw.cpp", 12},
        {"particle_editor.cpp", 1},
        {"particle_model.cpp", 13},
        {"particle_panel.cpp", 6},
        {"phone_model.cpp", 6},
        {"platform_settings.cpp", 2},
        {"play_session.cpp", 1},
        {"play_sessions_model.cpp", 15},
        {"postfx_custom.cpp", 2},
        {"postfx_panel.cpp", 1},
        {"project_extensions.cpp", 12},
        {"project_file_editors.cpp", 11},
        {"project_list.cpp", 1},
        {"project_scene.cpp", 14},
        {"project_wall.cpp", 3},
        {"project_windows.cpp", 6},
        {"registry.cpp", 44},
        {"reports_editor.cpp", 1},
        {"review_loader.cpp", 5},
        {"review_model.cpp", 9},
        {"review_panel.cpp", 7},
        {"scene_paint_tool.cpp", 4},
        {"scene_settings_model.cpp", 6},
        {"scene_settings_panel.cpp", 4},
        {"scene_shapes.cpp", 10},
        {"settings_ai_drafts.cpp", 3},
        {"settings_ai_editor.cpp", 2},
        {"settings_ai_pages.cpp", 1},
        {"settings_assets_editor.cpp", 5},
        {"settings_extensions_editor.cpp", 7},
        {"settings_platform_editor.cpp", 2},
        {"settings_savers_editor.cpp", 6},
        {"settings_share_editor.cpp", 1},
        {"settings_tools_page.cpp", 3},
        {"setup_job.cpp", 7},
        {"setup_panel.cpp", 6},
        {"shell_editor.cpp", 2},
        {"sound_editor.cpp", 1},
        {"sound_model.cpp", 23},
        {"sound_model.h", 1},
        {"sound_panel.cpp", 1},
        {"spline_tool_model.cpp", 5},
        {"table_editor.cpp", 6},
        {"table_model.cpp", 3},
        {"table_panel.cpp", 2},
        {"terrain_tool.cpp", 2},
        {"text_search.cpp", 12},
        {"theme.cpp", 4},
        {"tilemap_palette_view.cpp", 2},
        {"tilemap_section.cpp", 2},
        {"tilemap_tool.cpp", 17},
        {"time_of_day_preview.cpp", 1},
        {"timebar_model.cpp", 8},
        {"timeline.cpp", 3},
        {"timeline_editor.cpp", 3},
        {"timeline_model.cpp", 1},
        {"timeline_panel.cpp", 3},
        {"timeline_preview.cpp", 3},
        {"tool_form_model.cpp", 2},
        {"tool_forms.cpp", 5},
        {"tool_sections.cpp", 7},
        {"tree.cpp", 17},
        {"tree.h", 1},
        {"trust_prompt_state.cpp", 2},
        {"unsaved.cpp", 15},
        {"update.cpp", 38},
        {"vector_editor.cpp", 1},
        {"vehicle_section.cpp", 1},
        {"viewport_canvas.cpp", 1},
        {"viewport_view.cpp", 8},
        {"voxel_editor.cpp", 3},
        {"voxel_tool.cpp", 3},
        {"world_map_job.cpp", 2},
        {"world_map_section.cpp", 5},
    };
    std::map<std::string, std::size_t> found;
    for (const auto& [file, text] : sources()) {
        if (file.starts_with("autotest")) continue;
        const std::vector<std::pair<int, std::string>> pieces = composed_pieces(text);
        if (pieces.empty()) continue;
        found[file] += pieces.size();
        const auto listed = left.find(file);
        if (listed != left.end() && pieces.size() <= listed->second) continue;
        std::string lines;
        for (const auto& [line, said] : pieces) lines += "\n  line " + std::to_string(line) + ": " + said;
        CHECK_MESSAGE(false, "{\"" << file << "\", " << pieces.size() << "}, needs a key:" << lines);
    }
    for (const auto& [file, count] : left)
        CHECK_MESSAGE(found[file] == count, file << ": " << found[file] << " left, lower its number from " << count);
}
