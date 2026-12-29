// The form of a project tool, made from its input schema (docs/PROJECT_WINDOWS.md, "A panel for every tool"): what
// fields it has, what each holds, what a change does to the arguments and how a result is read. Pure data, with no
// editor and no interface, so that its rules are tested alone. What is typed is checked by the validator the call uses.
#pragma once

#include <cstddef>
#include <cstdint>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/json.h"

namespace fa::editor::toolform {

inline constexpr int kMaxFormDepth = 8;             // a value nested deeper is typed as JSON
inline constexpr std::size_t kMaxFormFields = 600;  // and so is what comes after this many fields
inline constexpr std::size_t kMaxListRows = 200;    // a longer list is typed as JSON
inline constexpr std::size_t kMaxResultRows = 100;
inline constexpr std::size_t kMaxRowBytes = 300;
inline constexpr std::size_t kMaxCopyBytes = std::size_t(5) << 20;
inline constexpr std::size_t kMaxRuns = 20;

enum class Kind : std::uint8_t {
    Text,
    LongText,
    Password,
    Number,
    Integer,
    Toggle,
    Choice,
    Constant,
    Path,
    Entity,
    Color,
    List,     // children: {the item}
    Group,    // children: the properties
    Variant,  // children: the forms of an anyOf / oneOf
    Json      // the value typed as JSON
};

struct Field {
    Kind kind = Kind::Json;
    std::string name;   // the property's name; "" for the root, a list's item and a variant's form
    std::string title;  // what a person reads: the schema's "title", else the name in words
    std::string hint;   // "description"
    bool required = false;
    std::optional<fa::Json> fallback;      // "default"
    fa::Json schema = fa::Json::object();  // of this value, with a "$ref" at its top resolved
    std::optional<double> min, max;
    double step = 0.0;              // "multipleOf", or 1 of an integer
    std::vector<fa::Json> choices;  // Choice, Constant
    bool colorAsList = false;       // Color: [r,g,b,a] rather than "#RRGGBB"
    std::vector<Field> children;
    std::size_t minItems = 0, maxItems = static_cast<std::size_t>(-1);
};

// The root is a Group (a schema with no properties has no children).
Field make_form(const fa::Json& input);
// "spawn_wave" and "spawnWave" -> "Spawn wave".
std::string words_of(std::string_view name);

// What a required field holds before anybody touched it (a switch is off, a list is empty), if it needs one.
std::optional<fa::Json> initial_value(const Field& field);
// What a new row of a list starts with.
fa::Json new_item(const Field& item);
// The root's values before anybody touched the form.
fa::Json initial_values(const Field& form);

std::string child_pointer(const std::string& pointer, std::string_view name);
// Writes `value` at `pointer`, making the objects on the way (with what their required fields start with).
void set_value(const Field& form, fa::Json& values, const std::string& pointer, fa::Json value);
// Takes the value at `pointer` out; an optional group left empty goes with it.
void erase_value(const Field& form, fa::Json& values, const std::string& pointer);
// What of `value` still fits the field (a form kept across a change of the tool).
std::optional<fa::Json> pruned(const Field& field, const fa::Json& value);
// Which form of a Variant holds `value`: -1 with no value.
int variant_of(const Field& variant, const fa::Json* value);

struct FieldError {
    std::string pointer;  // of the value; a missing property has its own
    std::string message;  // with the validator's hint
};
// The call's own check: the schema's defaults filled in, then validate_json.
std::vector<FieldError> check(const fa::Json& input, const fa::Json& args);
// Messages that could quote a password (pointer -> what was typed) say what is wrong without it.
void hide_secrets(std::vector<FieldError>& errors, const std::map<std::string, std::string>& secrets);

// One run, as it is listed under the form. Passwords are never in `values`.
struct Run {
    int number = 0;
    fa::Json values = fa::Json::object();
    bool ok = false;
    std::string summary;
};

// What is kept of a tool's form while the project is open.
struct State {
    fa::Json values = fa::Json::object();
    std::set<std::string> byPerson;             // pointers the person typed and has not run yet
    std::map<std::string, int> picked;          // of a Variant: the form chosen
    std::map<std::string, std::string> broken;  // JSON boxes whose text does not parse: the text
    std::vector<Run> runs;                      // the newest last
    int count = 0;                              // runs ever
    bool seeded = false;                        // initial_values() is in
};

// Whether the person typed something at `pointer` or inside it.
bool typed_at(const std::set<std::string>& byPerson, const std::string& pointer);

// The rows of a list moved: `to` says where the row that was at each index is now (nullopt: it is gone).
template <class Map, class To>
void remap_rows(Map& map, const std::string& list, To&& to);
template <class To>
void remap_rows(std::set<std::string>& set, const std::string& list, To&& to);
// `pointer` with its row of `list` moved; nullopt: the row is gone.
template <class To>
std::optional<std::string> remapped(const std::string& pointer, const std::string& list, To&& to) {
    const std::string under = list + "/";
    if (!pointer.starts_with(under)) return pointer;
    std::size_t end = pointer.find('/', under.size());
    if (end == std::string::npos) end = pointer.size();
    std::size_t index = 0;
    for (std::size_t i = under.size(); i < end; ++i) {
        if (pointer[i] < '0' || pointer[i] > '9') return pointer;
        index = index * 10 + static_cast<std::size_t>(pointer[i] - '0');
    }
    const std::optional<std::size_t> now = to(index);
    if (!now) return std::nullopt;
    return under + std::to_string(*now) + pointer.substr(end);
}
template <class Map, class To>
void remap_rows(Map& map, const std::string& list, To&& to) {
    Map out;
    for (auto& [pointer, value] : map)
        if (std::optional<std::string> at = remapped(pointer, list, to)) out.emplace(std::move(*at), std::move(value));
    map = std::move(out);
}
template <class To>
void remap_rows(std::set<std::string>& set, const std::string& list, To&& to) {
    std::set<std::string> out;
    for (const std::string& pointer : set)
        if (std::optional<std::string> at = remapped(pointer, list, to)) out.insert(std::move(*at));
    set = std::move(out);
}

// A result as the panel lists it.
struct Row {
    std::string key;   // "waves[0].count"; "" when the result is one value
    std::string text;  // cut at kMaxRowBytes
    std::string name;  // the whole value when it is a short text (it may name a file or an entity)
};
struct Shown {
    std::vector<Row> rows;
    std::size_t more = 0;  // values left out of `rows`
    std::string copy;      // the whole result, cut at kMaxCopyBytes
    bool cut = false;
};
// `secrets` are taken out of everything.
Shown show_result(const fa::Json& result, const std::vector<std::string>& secrets);
std::string scrubbed(std::string text, const std::vector<std::string>& secrets);
// At most `bytes` of `text`, never half a character.
std::string cut_text(std::string_view text, std::size_t bytes);

}  // namespace fa::editor::toolform
