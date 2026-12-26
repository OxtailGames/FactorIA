#include "fa/toolui/text.h"

#include <algorithm>

#include "embedded_toolui_strings.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"

namespace fa::toolui {

namespace {

bool is_vowel(char32_t c) {
    return c == U'a' || c == U'e' || c == U'i' || c == U'o' || c == U'u' || c == U'A' || c == U'E' || c == U'I' ||
           c == U'O' || c == U'U';
}

}  // namespace

Text Text::literal(std::string text) {
    Text out;
    out.kind_ = Kind::Literal;
    out.value_ = std::move(text);
    return out;
}

Text Text::kept(std::string text) {
    Text out;
    out.kind_ = Kind::Literal;
    out.kept_ = std::make_shared<const std::string>(std::move(text));
    return out;
}

Text Text::localized(Json byLanguage) {
    Text out;
    out.kind_ = Kind::Localized;
    out.extra_ = std::move(byLanguage);
    return out;
}

std::size_t Text::source_bytes() const {
    std::size_t bytes = value().size();
    if (extra_.is_object())
        for (const auto& item : extra_.items())
            if (item.value().is_string()) bytes += item.value().get_ref<const std::string&>().size();
    return bytes;
}

std::string Strings::pseudo_localize(std::string_view text) {
    const std::u32string points = utf8_decode(text);
    if (points.empty()) return {};
    std::size_t extra = (points.size() + 1) / 2;
    std::string out = "[";
    for (const char32_t c : points) {
        utf8_append(out, c);
        if (extra > 0 && is_vowel(c)) {
            utf8_append(out, c);
            --extra;
        }
    }
    out.append(extra, '~');
    out += ']';
    return out;
}

Strings::Strings()
#ifdef NDEBUG
    : markMissing_(false)
#else
    : markMissing_(true)
#endif
{
    i18n_.configure("en", {"en", "es"});
    for (const auto& file : toolui_strings::files()) {
        const std::string_view path = file.path;  // "en.json"
        const std::string language(path.substr(0, path.find('.')));
        const Json table = parse_json_lenient(file.data);
        // The embedded tables are checked by the tests; a broken one leaves its keys unknown.
        (void)add(language, table, path);
    }
    generation_ = 0;
}

const std::vector<std::string>& Strings::languages() {
    static const std::vector<std::string> kLanguages{"en", "es", "pseudo"};
    return kLanguages;
}

Result<void> Strings::add(std::string_view code, const Json& table, std::string_view file) {
    if (code != "en" && code != "es")
        return make_error("No string table for the language '" + std::string(code) + "' (" + std::string(file) + ").",
                          "The tools' own tables are \"en\" and \"es\".");
    Result<StringTable> parsed = parse_string_table(table, code, file);
    if (!parsed) return parsed.error();
    StringTable merged;
    if (const auto found = tables_.find(code); found != tables_.end()) merged = found->second;
    merged.language = std::string(code);
    merged.file = std::string(file);
    for (auto& [key, entry] : parsed->entries) {
        if (!merged.entries.emplace(key, std::move(entry)).second)
            return make_error(std::string(file) + ": the key '" + key + "' is already in the " + std::string(code) +
                                  " table.",
                              "Give the entry a key of its own.");
    }
    if (const Result<void> added = i18n_.add_table(merged); !added) return added.error();
    tables_[merged.language] = std::move(merged);
    ++generation_;
    return {};
}

Result<void> Strings::set_language(std::string_view code) {
    if (std::find(languages().begin(), languages().end(), code) == languages().end())
        return make_error("The tools have no language '" + std::string(code) + "'. " + did_you_mean(code, languages()),
                          "Use \"en\", \"es\" or \"pseudo\".");
    if (code == language_) return {};
    language_ = std::string(code);
    if (const Result<std::string> set = i18n_.set_language(language_ == "es" ? "es" : "en"); !set) return set.error();
    ++generation_;
    return {};
}

std::string Strings::resolve(const Text& text) const {
    const bool pseudo = language_ == "pseudo";
    std::string out;
    switch (text.kind()) {
        case Text::Kind::None: return out;
        case Text::Kind::Literal: return valid_utf8(text.value());
        case Text::Kind::Localized: {
            const Json& texts = text.extra();
            if (!texts.is_object()) return out;
            auto it = texts.find(pseudo ? std::string("en") : language_);
            if (it == texts.end()) it = texts.find("en");
            if (it == texts.end() || !it->is_string()) return out;
            out = valid_utf8(it->get<std::string>());
            break;
        }
        case Text::Kind::Key: {
            const std::optional<std::string> found = i18n_.translate(text.value(), text.extra());
            if (!found) {
                unknown_.insert(text.value());
                return markMissing_ ? "?" + text.value() + "?" : text.value();
            }
            out = valid_utf8(*found);
            break;
        }
    }
    return pseudo ? pseudo_localize(out) : out;
}

void Strings::resolve_into(const Text& text, std::string& out) const {
    if (text.kind() == Text::Kind::None)
        out.clear();
    else if (text.kind() == Text::Kind::Literal && is_valid_utf8(text.value()))
        out = text.value();
    else
        out = resolve(text);
}

bool Strings::has(std::string_view key) const {
    const auto en = tables_.find("en");
    return en != tables_.end() && en->second.entries.count(std::string(key)) != 0;
}

std::vector<std::string> Strings::keys(std::string_view code) const {
    std::vector<std::string> out;
    if (const auto table = tables_.find(code); table != tables_.end())
        for (const auto& entry : table->second.entries) out.push_back(entry.first);
    return out;
}

std::vector<std::string> Strings::missing_keys(std::string_view code) const {
    std::vector<std::string> out;
    const std::vector<std::string> own = keys(code);
    for (const std::string& key : keys("en"))
        if (!std::binary_search(own.begin(), own.end(), key)) out.push_back(key);
    return out;
}

}  // namespace fa::toolui
