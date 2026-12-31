// The texts of the developer tools' own interface (docs/design/TOOLUI.md, "Texts"). A widget takes a Text: a key of the
// string tables, written "file.open"_k, or an explicit literal_text() for data (names, numbers, paths) and for the
// windows a project makes. A bare string does not compile, so no fixed text can slip in untranslated. Strings holds the
// tables (strings/en.json and es.json, embedded in the library) on fa::I18n: plural forms, {arguments}, a language
// switch at run time and a pseudo-language that makes each text half as long again and marks it.
#pragma once

#include <cstddef>
#include <cstdint>
#include <map>
#include <set>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/i18n.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::toolui {

class TextKey;
consteval TextKey operator""_k(const char* text, std::size_t size);

// The key of a string table entry. Only the "..."_k literal makes one, so a key is always written where it is used and a
// test can find every key in the sources.
class TextKey {
public:
    constexpr std::string_view key() const { return key_; }

private:
    friend consteval TextKey operator""_k(const char* text, std::size_t size);
    constexpr explicit TextKey(std::string_view text) : key_(text) {}
    std::string_view key_;
};

consteval TextKey operator""_k(const char* text, std::size_t size) { return TextKey(std::string_view(text, size)); }

class Text {
public:
    enum class Kind : std::uint8_t { None, Key, Literal, Localized };

    Text() = default;
    Text(TextKey key) : kind_(Kind::Key), key_(key.key()) {}  // NOLINT: implicit, so a widget takes "x"_k as it is
    // A key with {name} arguments; "count" picks the plural form.
    Text(TextKey key, Json args)
        : kind_(Kind::Key), key_(key.key()), extra_(std::make_shared<const Json>(std::move(args))) {}
    Text(const char*) = delete;         // write "key"_k, or literal_text() for data
    Text(const std::string&) = delete;  // same
    Text(std::nullptr_t) = delete;

    // Text shown as it is in every language: a name, a number, a path, what a project's window gives.
    static Text literal(std::string text);
    // A literal made once and handed to a widget at every build: its copies share the string, so they ask the heap for
    // nothing. What a host keeps while what it says does not change.
    static Text kept(std::string text);
    // {"en": "...", "es": "..."}: the text of a project's window in each language; "en" stands in for a missing one.
    static Text localized(Json byLanguage);

    // A Text as an argument of another one: Json{{"why", why}} holds it, and it is resolved in the language of the
    // whole sentence, so a reason made far from the screen follows a change of language with the message that frames it.
    // A friend of the class only, so that it hides no other to_json.
    friend void to_json(Json& out, const Text& text);

    bool empty() const { return kind_ == Kind::None; }
    Kind kind() const { return kind_; }
    // The key or the literal; good while this Text lives and is not changed.
    std::string_view value() const {
        if (key_.data()) return key_;
        return kept_ ? std::string_view(*kept_) : std::string_view(value_);
    }
    // The arguments of a key, or the texts by language; null when there are none. Copies of a Text share it.
    const Json& extra() const { return extra_ ? *extra_ : no_extra(); }
    std::size_t source_bytes() const;  // what it holds: the text limit counts it
    bool operator==(const Text& other) const {
        return kind_ == other.kind_ && value() == other.value() && extra() == other.extra();
    }

private:
    Kind kind_ = Kind::None;
    std::string_view key_;  // of a "..."_k literal, which outlives every Text: a copy asks the heap for nothing
    std::string value_;     // a literal, or a key that came as an argument
    static const Json& no_extra();
    static Text of_arg(const Json& arg);  // what to_json made of a Text
    friend class Strings;
    std::shared_ptr<const std::string> kept_;  // instead of value_ (kept)
    std::shared_ptr<const Json> extra_;
};

inline Text literal_text(std::string text) { return Text::literal(std::move(text)); }

// The string tables and the language in use. One for the whole tool; windows hold a reference to it. The languages are
// those that have a table: the toolkit's own (strings/<language>.json) and what the host adds, so another language is
// more files and no code. Only English and the language in use are read and parsed.
class Strings {
public:
    Strings();  // the toolkit's own tables, language "en"

    // Adds the entries of a table (the format of fa::I18n: nested objects become dotted keys) to those of the language
    // (a BCP 47 tag). A key that exists already, or an error of the table, changes nothing.
    Result<void> add(std::string_view code, const Json& table, std::string_view file);
    // The same from the text of a table, which is parsed at once for English and the language in use and else when the
    // language is first chosen. `data` must live as long as this does (an embedded file).
    Result<void> add_file(std::string_view code, std::string_view data, std::string_view file);

    // "en", the other languages that have a table, in order of their codes, and "pseudo".
    const std::vector<std::string>& languages() const { return languages_; }
    // The language's own name (the "$name" of one of its tables), else its code. Reads no table; looks once.
    std::string language_name(std::string_view code) const;
    // The language there is that fits the system's list best ("es" for "es-MX"), else "en". Never "pseudo".
    std::string best_language(const std::vector<std::string>& systemLanguages) const;
    // "pseudo" shows the English texts half as long again, in [ ]: a layout that breaks with it will break with a
    // long translation. An unknown language, or one whose tables are broken, is an error and changes nothing.
    Result<void> set_language(std::string_view code);
    const std::string& language() const { return language_; }
    // Grows with every change that needs a redraw.
    std::uint64_t generation() const { return generation_; }

    // The text to show: valid UTF-8. An argument of a key that is itself a Text (to_json) is resolved too. A key no table has comes out as ?key? (marked, in a debug build) or as the key.
    std::string resolve(const Text& text) const;
    // The same into `out`, which keeps its buffer when the text is a literal or empty.
    void resolve_into(const Text& text, std::string& out) const;
    // What it says in English, whatever the language in use: a search finds by both.
    std::string resolve_english(const Text& text) const;
    // The English of a string that resolve() of the language in use may have made ("Duplicar (3)" is "Duplicate (3)"):
    // what lists a screen says words made early, which keep no Text, in English too. Empty when no entry made it, in
    // English, and for a text with arguments under "pseudo". Reads every entry: for a request, never for a frame.
    std::string english_of_shown(std::string_view shown) const;
    // The text of `key` in the language in use, and `english` when the language has none (or is English, or pseudo,
    // which marks `english` like any other text). For explanations whose English is in the code (doc strings).
    std::string translation_or(std::string_view key, std::string_view english) const;
    bool has(std::string_view key) const;                  // the English table has it
    std::vector<std::string> keys(std::string_view code);  // sorted; reads the language's tables
    // The English keys the language `code` has no text for.
    std::vector<std::string> missing_keys(std::string_view code);
    // Keys that were asked for and that no table has, sorted.
    std::vector<std::string> unknown_keys() const { return {unknown_.begin(), unknown_.end()}; }
    void set_mark_missing(bool on) { markMissing_ = on; }

    // "[" + the text made half as long again (vowels doubled, then "~") + "]".
    static std::string pseudo_localize(std::string_view text);

private:
    struct File {
        std::string_view data;
        std::string file;
    };
    std::string said(const Text& text) const;  // resolve() before the pseudo-language marks it
    void know(std::string_view code);
    Result<void> read(std::string_view code);  // the tables of the language that wait

    fa::I18n i18n_;
    std::map<std::string, std::vector<File>, std::less<>> waiting_;  // by language: not parsed yet
    std::vector<std::string> languages_{"en", "pseudo"};
    std::string language_ = "en";
    mutable std::map<std::string, std::string, std::less<>> names_;  // the names already looked up
    mutable std::set<std::string> unknown_;
    bool markMissing_;
    std::uint64_t generation_ = 0;
};

}  // namespace fa::toolui
