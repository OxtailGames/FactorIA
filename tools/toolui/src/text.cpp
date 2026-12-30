#include "fa/toolui/text.h"

#include <algorithm>
#include <optional>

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
    out.extra_ = std::make_shared<const Json>(std::move(byLanguage));
    return out;
}

const Json& Text::no_extra() {
    static const Json none;
    return none;
}

std::size_t Text::source_bytes() const {
    std::size_t bytes = value().size();
    if (extra().is_object())
        for (const auto& item : extra().items())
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
    i18n_.configure("en", {"en"});
    for (const auto& file : toolui_strings::files()) {
        const std::string_view path = file.path;  // "en.json"
        // The embedded tables are checked by the tests; a broken one leaves its keys unknown.
        (void)add_file(path.substr(0, path.find('.')), file.data, path);
    }
    generation_ = 0;
}

void Strings::know(std::string_view code) {
    if (code == "en" || std::find(languages_.begin(), languages_.end(), code) != languages_.end()) return;
    // Between "en", which is first, and "pseudo", which is last.
    const auto at = std::upper_bound(languages_.begin() + 1, languages_.end() - 1, code);
    languages_.insert(at, std::string(code));
}

Result<void> Strings::add(std::string_view code, const Json& table, std::string_view file) {
    if (!is_language_tag(code))
        return make_error("'" + std::string(code) + "' is not a language tag (" + std::string(file) + ").",
                          "Name the table's language as BCP 47 does: \"en\", \"es\", \"pt-BR\".");
    Result<StringTable> parsed = parse_string_table(table, code, file);
    if (!parsed) return parsed.error();
    if (const Result<void> merged = i18n_.merge_table(std::move(*parsed)); !merged) return merged.error();
    know(code);
    ++generation_;
    return {};
}

Result<void> Strings::add_file(std::string_view code, std::string_view data, std::string_view file) {
    if (!is_language_tag(code))
        return make_error("'" + std::string(code) + "' is not a language tag (" + std::string(file) + ").",
                          "Name the table's language as BCP 47 does: \"en\", \"es\", \"pt-BR\".");
    know(code);
    if (code != "en" && code != language_) {
        waiting_[std::string(code)].push_back(File{data, std::string(file)});
        return {};
    }
    return add(code, parse_json_lenient(data), file);
}

Result<void> Strings::read(std::string_view code) {
    const auto found = waiting_.find(code);
    if (found == waiting_.end()) return {};
    // All of them are read before any is kept: a broken one changes nothing.
    StringTable all;
    all.language = std::string(code);
    for (const File& file : found->second) {
        Result<StringTable> parsed = parse_string_table(parse_json_lenient(file.data), code, file.file);
        if (!parsed) return parsed.error();
        all.file = file.file;
        if (all.name.empty()) all.name = std::move(parsed->name);
        for (auto& [key, entry] : parsed->entries)
            if (!all.entries.emplace(key, std::move(entry)).second)
                return make_error(file.file + ": the key '" + key + "' is already in the " + std::string(code) +
                                      " table.",
                                  "Give the entry a key of its own.");
    }
    if (const Result<void> merged = i18n_.merge_table(std::move(all)); !merged) return merged.error();
    waiting_.erase(found);
    return {};
}

std::string Strings::language_name(std::string_view code) const {
    if (const auto known = names_.find(code); known != names_.end()) return known->second;
    if (const StringTable* table = i18n_.table(code); table && !table->name.empty())
        return names_.emplace(code, table->name).first->second;
    if (const auto found = waiting_.find(code); found != waiting_.end()) {
        // Only the value of "$name" is parsed, not the table.
        for (const File& file : found->second) {
            const std::size_t at = file.data.find("\"$name\"");
            if (at == std::string_view::npos) continue;
            const std::size_t from = file.data.find('"', at + 7);
            if (from == std::string_view::npos) continue;
            std::size_t to = from + 1;
            while (to < file.data.size() && file.data[to] != '"') to += file.data[to] == '\\' ? 2 : 1;
            if (to >= file.data.size()) continue;
            const Json name = parse_json_lenient(file.data.substr(from, to - from + 1));
            if (name.is_string()) return names_.emplace(code, valid_utf8(name.get<std::string>())).first->second;
        }
    }
    return std::string(code);
}

std::string Strings::best_language(const std::vector<std::string>& systemLanguages) const {
    std::vector<std::string> real(languages_.begin(), languages_.end() - 1);
    const std::string best = best_language_match(systemLanguages, real);
    return best.empty() ? "en" : best;
}

Result<void> Strings::set_language(std::string_view code) {
    if (std::find(languages_.begin(), languages_.end(), code) == languages_.end()) {
        std::string there;
        for (const std::string& one : languages_) there += (there.empty() ? "\"" : ", \"") + one + "\"";
        return make_error("The tools have no language '" + std::string(code) + "'. " + did_you_mean(code, languages_),
                          "Use one of " + there + ".");
    }
    if (code == language_) return {};
    if (code != "pseudo")
        if (const Result<void> read_ = read(code); !read_) return read_.error();
    if (const Result<std::string> set = i18n_.set_language(code == "pseudo" ? std::string_view("en") : code); !set)
        return set.error();
    language_ = std::string(code);
    ++generation_;
    return {};
}

void to_json(Json& out, const Text& text) {
    switch (text.kind()) {
        case Text::Kind::None: out = ""; break;
        case Text::Kind::Literal: out = text.value(); break;
        case Text::Kind::Localized: out = Json{{"$texts", text.extra()}}; break;
        case Text::Kind::Key: out = Json{{"$text", text.value()}, {"args", text.extra()}}; break;
    }
}

Text Text::of_arg(const Json& arg) {
    if (const auto it = arg.find("$texts"); it != arg.end()) return localized(*it);
    Text out;
    out.kind_ = Kind::Key;
    out.value_ = arg.value("$text", std::string());
    if (const auto it = arg.find("args"); it != arg.end() && !it->is_null())
        out.extra_ = std::make_shared<const Json>(*it);
    return out;
}

namespace {

bool is_text_arg(const Json& v) { return v.is_object() && (v.contains("$text") || v.contains("$texts")); }

// `args` with every Text among them as `say` gives it; `args` itself when there is none.
template <class Say>
const Json& said_args(const Json& args, Json& copy, const Say& say) {
    if (!args.is_object() || std::none_of(args.begin(), args.end(), is_text_arg)) return args;
    copy = args;
    for (Json& v : copy)
        if (is_text_arg(v)) v = say(v);
    return copy;
}

}  // namespace

std::string Strings::said(const Text& text) const {
    const bool pseudo = language_ == "pseudo";
    switch (text.kind()) {
        case Text::Kind::None: break;
        case Text::Kind::Literal: return valid_utf8(std::string(text.value()));
        case Text::Kind::Localized: {
            const Json& texts = text.extra();
            if (!texts.is_object()) break;
            auto it = texts.find(pseudo ? std::string("en") : language_);
            if (it == texts.end()) it = texts.find("en");
            if (it == texts.end() || !it->is_string()) break;
            return valid_utf8(it->get<std::string>());
        }
        case Text::Kind::Key: {
            Json copy;
            const auto say = [this](const Json& v) { return said(Text::of_arg(v)); };
            const Json& args = said_args(text.extra(), copy, say);
            const std::optional<std::string> found = i18n_.translate(text.value(), args);
            if (!found) {
                std::string key(text.value());
                unknown_.insert(key);
                return markMissing_ ? "?" + key + "?" : key;
            }
            return valid_utf8(*found);
        }
    }
    return {};
}

std::string Strings::resolve(const Text& text) const {
    std::string out = said(text);
    const bool mark = language_ == "pseudo" && text.kind() != Text::Kind::Literal && !out.empty() &&
                      !(text.kind() == Text::Kind::Key && unknown_.count(std::string(text.value())) != 0);
    return mark ? pseudo_localize(out) : out;
}

void Strings::resolve_into(const Text& text, std::string& out) const {
    if (text.kind() == Text::Kind::None)
        out.clear();
    else if (text.kind() == Text::Kind::Literal && is_valid_utf8(text.value()))
        out = text.value();
    else
        out = resolve(text);
}

std::string Strings::resolve_english(const Text& text) const {
    if (text.kind() == Text::Kind::Key) {
        const StringTable* en = i18n_.table("en");
        const std::string key(text.value());
        if (!en) return key;
        const auto it = en->entries.find(key);
        if (it == en->entries.end()) return key;
        Json copy;
        const auto say = [this](const Json& v) { return resolve_english(Text::of_arg(v)); };
        const Json& args = said_args(text.extra(), copy, say);
        // A plural entry takes the form of its count, as translate() would in English.
        const StringEntry& entry = it->second;
        const std::string* said = &entry.fallback_text();
        if (entry.plural() && args.is_object()) {
            const auto count = args.find("count");
            if (count != args.end() && count->is_number()) {
                const auto form = entry.forms.find(plural_category("en", count->get<double>()));
                if (form != entry.forms.end()) said = &form->second;
            }
        }
        return valid_utf8(format_message(*said, args, nullptr, "en"));
    }
    if (text.kind() == Text::Kind::Localized) {
        const Json& texts = text.extra();
        if (!texts.is_object()) return {};
        const auto it = texts.find("en");
        return it != texts.end() && it->is_string() ? valid_utf8(it->get<std::string>()) : std::string();
    }
    return text.empty() ? std::string() : valid_utf8(std::string(text.value()));
}

namespace {

// What `shown` holds where `pattern` has its {name} placeholders, and how many of its bytes are the pattern's own.
// Nothing when it is not made from it.
std::optional<std::pair<Json, std::size_t>> taken_from(std::string_view pattern, std::string_view shown) {
    Json args = Json::object();
    std::size_t at = 0, own = 0;
    std::string name;  // the placeholder whose text is still open
    for (bool first = true;; first = false) {
        const std::size_t open = pattern.find('{');
        const std::size_t close = open == std::string_view::npos ? open : pattern.find('}', open);
        const bool last = close == std::string_view::npos;
        const std::string_view piece = last ? pattern : pattern.substr(0, open);
        std::size_t found = at;
        if (first) {
            if (!shown.starts_with(piece)) return std::nullopt;
        } else if (last) {
            if (shown.size() < at + piece.size() || !shown.ends_with(piece)) return std::nullopt;
            found = shown.size() - piece.size();
        } else {
            found = shown.find(piece, at + 1);
            if (piece.empty() || found == std::string_view::npos) return std::nullopt;
        }
        if (!name.empty()) {
            if (found <= at) return std::nullopt;
            args[name] = std::string(shown.substr(at, found - at));
        }
        at = found + piece.size();
        own += piece.size();
        if (last) break;
        name = std::string(pattern.substr(open + 1, close - open - 1));
        pattern.remove_prefix(close + 1);
    }
    if (at != shown.size()) return std::nullopt;
    return std::pair{std::move(args), own};
}

}  // namespace

std::string Strings::english_of_shown(std::string_view shown) const {
    const StringTable* en = i18n_.table("en");
    if (shown.empty() || !en || language_ == "en") return {};
    if (language_ == "pseudo") {
        for (const auto& [key, entry] : en->entries)
            if (entry.fallback_text().find('{') == std::string::npos && pseudo_localize(entry.fallback_text()) == shown)
                return valid_utf8(entry.fallback_text());
        return {};
    }
    const StringTable* table = i18n_.table(language_);
    if (!table) return {};
    constexpr std::size_t kLeastOwn = 4;  // "{a}: {b}" alone would take any sentence with a colon
    constexpr std::size_t kExact = std::size_t(1) << 30;
    std::size_t best = 0;
    std::string key;
    Json args;
    const auto consider = [&](const std::string& itsKey, const std::string& pattern) {
        if (pattern.find('{') == std::string::npos) {
            if (best < kExact && pattern == shown) best = kExact, key = itsKey, args = Json::object();
            return;
        }
        if (auto taken = taken_from(pattern, shown); taken && taken->second >= kLeastOwn && taken->second > best)
            best = taken->second, key = itsKey, args = std::move(taken->first);
    };
    for (const auto& [itsKey, entry] : table->entries) {
        if (entry.plural())
            for (const auto& [category, pattern] : entry.forms) consider(itsKey, pattern);
        else
            consider(itsKey, entry.fallback_text());
    }
    const auto found = best ? en->entries.find(key) : en->entries.end();
    if (found == en->entries.end()) return {};
    const StringEntry& entry = found->second;
    const std::string* pattern = &entry.fallback_text();
    for (auto& [name, value] : args.items()) {
        const std::string taken = value.get<std::string>();
        if (name == "count" && entry.plural() && !taken.empty() &&
            taken.find_first_not_of("0123456789") == std::string::npos && taken.size() < 10) {
            const auto form = entry.forms.find(plural_category("en", std::stod(taken)));
            if (form != entry.forms.end()) pattern = &form->second;
        }
        // An argument may be words of the tables too ("Undo {step}").
        if (const std::string inner = english_of_shown(taken); !inner.empty()) value = inner;
    }
    return valid_utf8(format_message(*pattern, args, nullptr, "en"));
}

std::string Strings::translation_or(std::string_view key, std::string_view english) const {
    if (language_ == "pseudo") return pseudo_localize(valid_utf8(std::string(english)));
    if (language_ != "en")
        if (const StringTable* table = i18n_.table(language_))
            if (const auto it = table->entries.find(std::string(key)); it != table->entries.end())
                return valid_utf8(std::string(it->second.fallback_text()));
    return valid_utf8(std::string(english));
}

bool Strings::has(std::string_view key) const {
    const StringTable* en = i18n_.table("en");
    return en && en->entries.count(std::string(key)) != 0;
}

std::vector<std::string> Strings::keys(std::string_view code) {
    std::vector<std::string> out;
    (void)read(code);
    if (const StringTable* table = i18n_.table(code))
        for (const auto& entry : table->entries) out.push_back(entry.first);
    return out;
}

std::vector<std::string> Strings::missing_keys(std::string_view code) {
    std::vector<std::string> out;
    const std::vector<std::string> own = keys(code);
    for (const std::string& key : keys("en"))
        if (!std::binary_search(own.begin(), own.end(), key)) out.push_back(key);
    return out;
}

}  // namespace fa::toolui
