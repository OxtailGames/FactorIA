// The texts of the tools' own interface: keys, tables, languages and the pseudo-language.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <set>
#include <sstream>
#include <string>
#include <type_traits>
#include <vector>

#include "fa/core/strings.h"
#include "fa/toolui/text.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::toolui;

// A bare string is not a text: a widget takes a key, or says that it is data.
static_assert(!std::is_constructible_v<Text, const char*>);
static_assert(!std::is_constructible_v<Text, char*>);
static_assert(!std::is_constructible_v<Text, std::string>);
static_assert(!std::is_constructible_v<Text, std::nullptr_t>);
static_assert(!std::is_constructible_v<TextKey, const char*>);
static_assert(!std::is_constructible_v<TextKey, std::string_view>);
static_assert(std::is_convertible_v<TextKey, Text>);

TEST_CASE("toolui texts: keys, arguments, plurals and a language switch") {
    Strings strings;
    CHECK(strings.resolve("toolui.close"_k) == "Close");
    CHECK(strings.resolve(Text("toolui.error.count"_k, {{"count", 1}})) == "1 problem");
    CHECK(strings.resolve(Text("toolui.error.count"_k, {{"count", 3}})) == "3 problems");
    const std::uint64_t before = strings.generation();
    REQUIRE(strings.set_language("es"));
    CHECK(strings.generation() > before);
    CHECK(strings.resolve("toolui.close"_k) == "Cerrar");
    CHECK(strings.resolve(Text("toolui.error.count"_k, {{"count", 1}})) == "1 problema");
    CHECK(strings.resolve(Text("toolui.error.count"_k, {{"count", 2}})) == "2 problemas");
    // What the assistant and the log read takes the English form of the count too, whatever the language in use.
    CHECK(strings.resolve_english(Text("toolui.error.count"_k, {{"count", 1}})) == "1 problem");
    CHECK(strings.resolve_english(Text("toolui.error.count"_k, {{"count", 2}})) == "2 problems");
    const auto bad = strings.set_language("fr");
    CHECK_FALSE(bad);
    CHECK(strings.language() == "es");
}

TEST_CASE("toolui texts: a copy of a key shares its name, whatever its length") {
    // A widget copies its texts at each build: a key longer than a short string would ask the heap each time.
    const Text text = "editor.a.key.longer.than.any.short.string"_k;
    const Text copy = text;
    CHECK(copy.value() == "editor.a.key.longer.than.any.short.string");
    CHECK(copy.value().data() == text.value().data());
}

TEST_CASE("toolui texts: a text given as an argument is said in the language of the sentence") {
    Strings strings;
    REQUIRE(strings.add("en", Json{{"test", {{"frame", "Not saved: {why}"}, {"why", "{name} is open"}}}}, "en"));
    REQUIRE(strings.add("es", Json{{"test", {{"frame", "No se ha guardado: {why}"}, {"why", "{name} está abierto"}}}},
                        "es"));
    const Text why("test.why"_k, {{"name", "a.json"}});
    const Text framed("test.frame"_k, {{"why", why}});
    const Text deeper("test.frame"_k, {{"why", framed}});
    CHECK(strings.resolve(framed) == "Not saved: a.json is open");
    REQUIRE(strings.set_language("es"));
    CHECK(strings.resolve(framed) == "No se ha guardado: a.json está abierto");
    CHECK(strings.resolve(deeper) == "No se ha guardado: No se ha guardado: a.json está abierto");
    CHECK(strings.resolve_english(deeper) == "Not saved: Not saved: a.json is open");
    CHECK(strings.resolve(Text("test.frame"_k, {{"why", literal_text("x")}})) == "No se ha guardado: x");
    REQUIRE(strings.set_language("pseudo"));
    CHECK(strings.resolve(framed) == Strings::pseudo_localize("Not saved: a.json is open"));  // marked once
}

TEST_CASE("toolui texts: data is shown as it is, a project's texts follow the language") {
    Strings strings;
    REQUIRE(strings.set_language("es"));
    CHECK(strings.resolve(literal_text("toolui.close")) == "toolui.close");
    CHECK(strings.resolve(Text::localized({{"en", "Play"}, {"es", "Jugar"}})) == "Jugar");
    CHECK(strings.resolve(Text::localized({{"en", "Play"}})) == "Play");
    CHECK(strings.resolve(literal_text(std::string("a\xffz"))) != std::string("a\xffz"));
    CHECK(is_valid_utf8(strings.resolve(literal_text(std::string("a\xffz")))));
    CHECK(strings.resolve(Text()).empty());
}

TEST_CASE("toolui texts: a key no table has is marked and listed") {
    Strings strings;
    strings.set_mark_missing(true);
    CHECK(strings.resolve("no.such.key"_k) == "?no.such.key?");
    CHECK(strings.unknown_keys() == std::vector<std::string>{"no.such.key"});
    strings.set_mark_missing(false);
    CHECK(strings.resolve("no.such.key"_k) == "no.such.key");
}

TEST_CASE("toolui texts: the pseudo-language makes each text half as long again and marks it") {
    Strings strings;
    REQUIRE(strings.set_language("pseudo"));
    const std::string title = strings.resolve("toolui.error.title"_k);
    CHECK(title.front() == '[');
    CHECK(title.size() >= std::string("Something here could not be shown").size() * 3 / 2);
    const std::string close = strings.resolve("toolui.close"_k);
    CHECK(close.front() == '[');
    CHECK(close.back() == ']');
    CHECK(close.size() >= std::string("Close").size() + 3 + 2);
    CHECK(Strings::pseudo_localize("xyz").size() >= 3 + 2 + 2);
    CHECK(Strings::pseudo_localize("").empty());
    // Data is not a translation: it stays.
    CHECK(strings.resolve(literal_text("level1.json")) == "level1.json");
}

TEST_CASE("toolui texts: a table with a key that exists changes nothing") {
    Strings strings;
    REQUIRE(strings.add("en", {{"app", {{"title", "Models"}}}}, "app.json"));
    CHECK(strings.resolve("app.title"_k) == "Models");
    const auto again = strings.add("en", {{"app", {{"other", "x"}, {"title", "y"}}}}, "more.json");
    CHECK_FALSE(again);
    CHECK_FALSE(strings.has("app.other"));
    CHECK(strings.resolve("app.title"_k) == "Models");
    CHECK_FALSE(strings.add("not a language", {{"a", "b"}}, "bad.json"));
    // Another language is one more table: no code names the languages there are.
    CHECK(strings.add("de", {{"a", "b"}}, "de.json"));
}

TEST_CASE("toolui texts: Spanish has every English key") {
    Strings strings;
    std::string missing;
    for (const std::string& key : strings.missing_keys("es")) missing += key + " ";
    CHECK_MESSAGE(missing.empty(), "no Spanish text for: " << missing);
    for (const std::string& key : strings.keys("es")) CHECK_MESSAGE(strings.has(key), "no English text for " << key);
}

TEST_CASE("toolui texts: every key written in the sources of the toolkit is in the tables") {
    namespace fs = std::filesystem;
    const Strings strings;
    std::set<std::string> missing;
    std::size_t files = 0;
    const fs::path root = fs::path(FA_REPO_ROOT) / "tools" / "toolui";
    for (const char* folder : {"include", "src"}) {
        for (const auto& entry : fs::recursive_directory_iterator(root / folder)) {
            if (!entry.is_regular_file()) continue;
            std::ifstream in(entry.path(), std::ios::binary);
            ++files;
            for (std::string line; std::getline(in, line);) {
                line = line.substr(0, line.find("//"));
                for (std::size_t at = line.find("\"_k"); at != std::string::npos; at = line.find("\"_k", at + 1)) {
                    const std::size_t open = at == 0 ? std::string::npos : line.rfind('"', at - 1);
                    if (open == std::string::npos) continue;
                    const std::string key = line.substr(open + 1, at - open - 1);
                    if (!key.empty() && !strings.has(key)) missing.insert(key);
                }
            }
        }
    }
    CHECK(files > 5);
    std::string list;
    for (const std::string& key : missing) list += key + " ";
    CHECK_MESSAGE(list.empty(), "keys with no text: " << list);
}

TEST_CASE("toolui texts: the English of words said early is found in the tables") {
    Strings strings;
    REQUIRE(strings.add("en",
                        Json{{"test",
                              {{"save", "Save the model"},
                               {"dup", "Duplicate ({selected})"},
                               {"undo", "Undo {step}"},
                               {"files", {{"one", "{count} file saved"}, {"other", "{count} files saved"}}},
                               {"pair", "{a}: {b}"}}}},
                        "en"));
    REQUIRE(
        strings.add("es",
                    Json{{"test",
                          {{"save", "Guardar el modelo"},
                           {"dup", "Duplicar ({selected})"},
                           {"undo", "Deshacer {step}"},
                           {"files", {{"one", "{count} archivo guardado"}, {"other", "{count} archivos guardados"}}},
                           {"pair", "{a}: {b}"}}}},
                    "es"));
    CHECK(strings.english_of_shown("Guardar el modelo").empty());  // in English there is nothing to look up
    REQUIRE(strings.set_language("es"));
    CHECK(strings.english_of_shown("Guardar el modelo") == "Save the model");
    CHECK(strings.english_of_shown("Duplicar (3)") == "Duplicate (3)");
    CHECK(strings.english_of_shown("1 archivo guardado") == "1 file saved");
    CHECK(strings.english_of_shown("4 archivos guardados") == "4 files saved");
    CHECK(strings.english_of_shown("Deshacer Guardar el modelo") == "Undo Save the model");
    CHECK(strings.english_of_shown("hero: idle").empty());  // too little of the pattern's own to tell
    CHECK(strings.english_of_shown("player.png").empty());
    CHECK(strings.english_of_shown("").empty());
}
