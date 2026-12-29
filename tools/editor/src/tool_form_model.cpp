#include "tool_form_model.h"

#include <algorithm>
#include <cmath>

#include "fa/core/json_schema.h"

namespace fa::editor::toolform {

namespace {

using fa::Json;

const Json* member(const Json& object, const char* key) {
    if (!object.is_object()) return nullptr;
    const auto it = object.find(key);
    return it == object.end() ? nullptr : &*it;
}

std::string text_of(const Json& object, const char* key) {
    const Json* v = member(object, key);
    return v && v->is_string() ? v->get<std::string>() : std::string();
}

std::optional<double> number_of(const Json& object, const char* key) {
    const Json* v = member(object, key);
    if (!v || !v->is_number()) return std::nullopt;
    return v->get<double>();
}

std::size_t count_of(const Json& object, const char* key, std::size_t otherwise) {
    const Json* v = member(object, key);
    return v && v->is_number_unsigned() ? v->get<std::size_t>() : otherwise;
}

// "#/$defs/name", as the validator reads it.
Json resolved(const Json& root, Json schema) {
    for (int hop = 0; hop < kMaxFormDepth; ++hop) {
        const std::string ref = text_of(schema, "$ref");
        if (!ref.starts_with("#/")) return schema;
        const Json* found = json_at(root, ref.substr(1));
        if (!found || !found->is_object()) return Json::object();
        Json next = *found;
        for (const auto& [key, value] : schema.items())
            if (key != "$ref" && !next.contains(key)) next[key] = value;
        schema = std::move(next);
    }
    return Json::object();
}

bool scalar(const Json& v) { return v.is_string() || v.is_number() || v.is_boolean() || v.is_null(); }

struct Maker {
    const Json& root;
    std::size_t fields = 0;

    Field make(const Json& given, std::string name, int depth) {
        Field f;
        f.schema = resolved(root, given.is_object() ? given : Json::object());
        const Json& s = f.schema;
        f.name = std::move(name);
        f.title = text_of(s, "title");
        if (f.title.empty()) f.title = words_of(f.name);
        f.hint = text_of(s, "description");
        if (const Json* d = member(s, "default")) f.fallback = *d;
        ++fields;
        if (depth > kMaxFormDepth || fields > kMaxFormFields) return f;

        if (const Json* c = member(s, "const")) {
            f.kind = Kind::Constant;
            f.choices = {*c};
            return f;
        }
        if (const Json* e = member(s, "enum");
            e && e->is_array() && !e->empty() && std::all_of(e->begin(), e->end(), scalar)) {
            f.kind = Kind::Choice;
            f.choices.assign(e->begin(), e->end());
            return f;
        }
        const Json* any = member(s, "anyOf");
        if (!any) any = member(s, "oneOf");
        // An anyOf that only constrains an object with properties (which of them must be there) is not a choice of forms.
        if (any && any->is_array() && !any->empty() && !member(s, "properties") &&
            std::all_of(any->begin(), any->end(), [](const Json& o) {
                return o.is_object() && (o.contains("type") || o.contains("properties") || o.contains("enum") ||
                                         o.contains("const") || o.contains("$ref"));
            })) {
            f.kind = Kind::Variant;
            for (const Json& option : *any) {
                Field form = make(option, std::string(), depth + 1);
                if (form.title.empty()) {
                    const std::string type = text_of(form.schema, "type");
                    form.title = type.empty() ? "Form " + std::to_string(f.children.size() + 1) : words_of(type);
                }
                f.children.push_back(std::move(form));
            }
            return f;
        }

        std::string type;
        if (const Json* t = member(s, "type")) {
            if (t->is_string()) {
                type = t->get<std::string>();
            } else if (t->is_array()) {
                std::size_t real = 0;
                for (const Json& one : *t)
                    if (one.is_string() && one.get<std::string>() != "null") {
                        type = one.get<std::string>();
                        ++real;
                    }
                if (real != 1) return f;
            }
        } else if (member(s, "properties")) {
            type = "object";
        }
        const std::string format = text_of(s, "format");
        if (type == "string") {
            const std::size_t most = count_of(s, "maxLength", 0);
            f.kind = format == "password"                         ? Kind::Password
                     : format == "path" || member(s, "x-fa-path") ? Kind::Path
                     : format == "entity"                         ? Kind::Entity
                     : format == "color"                          ? Kind::Color
                     : format == "text" || most > 200             ? Kind::LongText
                                                                  : Kind::Text;
        } else if (type == "number" || type == "integer") {
            f.kind = type == "integer" ? Kind::Integer : Kind::Number;
            f.min = number_of(s, "minimum");
            f.max = number_of(s, "maximum");
            f.step = number_of(s, "multipleOf").value_or(0.0);
            if (!(f.step > 0.0)) f.step = f.kind == Kind::Integer ? 1.0 : 0.0;
        } else if (type == "boolean") {
            f.kind = Kind::Toggle;
        } else if (type == "array") {
            if (format == "color") {
                f.kind = Kind::Color;
                f.colorAsList = true;
                return f;
            }
            const Json* items = member(s, "items");
            if (!items || !items->is_object()) return f;
            f.kind = Kind::List;
            f.minItems = count_of(s, "minItems", 0);
            f.maxItems = count_of(s, "maxItems", f.maxItems);
            Field item = make(*items, std::string(), depth + 1);
            item.required = true;
            f.children.push_back(std::move(item));
        } else if (type == "object") {
            const Json* properties = member(s, "properties");
            if (!properties || !properties->is_object() || (properties->empty() && depth > 0)) return f;
            f.kind = Kind::Group;
            const Json* required = member(s, "required");
            for (const auto& [key, value] : properties->items()) {
                if (fields >= kMaxFormFields) {
                    // What does not fit is typed as JSON, all of this object with it.
                    f.kind = Kind::Json;
                    f.children.clear();
                    return f;
                }
                Field child = make(value, key, depth + 1);
                child.required = required && required->is_array() &&
                                 std::find(required->begin(), required->end(), Json(key)) != required->end();
                f.children.push_back(std::move(child));
            }
        }
        return f;
    }
};

const Field* child_named(const Field& field, std::string_view name) {
    if (field.kind == Kind::Group) {
        for (const Field& c : field.children)
            if (c.name == name) return &c;
    } else if (field.kind == Kind::List) {
        return field.children.empty() ? nullptr : &field.children.front();
    } else if (field.kind == Kind::Variant) {
        for (const Field& form : field.children)
            if (const Field* found = child_named(form, name)) return found;
    }
    return nullptr;
}

std::vector<std::string> segments(const std::string& pointer) {
    std::vector<std::string> out;
    std::size_t at = 0;
    while (at < pointer.size()) {
        std::size_t end = pointer.find('/', at + 1);
        if (end == std::string::npos) end = pointer.size();
        std::string part = pointer.substr(at + 1, end - at - 1);
        std::string plain;
        for (std::size_t i = 0; i < part.size(); ++i) {
            if (part[i] == '~' && i + 1 < part.size())
                plain += part[++i] == '1' ? '/' : '~';
            else
                plain += part[i];
        }
        out.push_back(std::move(plain));
        at = end;
    }
    return out;
}

std::size_t row_of_segment(const std::string& part) {
    std::size_t index = 0;
    for (const char c : part) {
        if (c < '0' || c > '9' || index > kMaxListRows * 1000) return static_cast<std::size_t>(-1);
        index = index * 10 + static_cast<std::size_t>(c - '0');
    }
    return index;
}

}  // namespace

std::string words_of(std::string_view name) {
    std::string out;
    const auto upper = [](char c) { return c >= 'A' && c <= 'Z'; };
    const auto lower = [](char c) { return c >= 'a' && c <= 'z'; };
    for (std::size_t i = 0; i < name.size(); ++i) {
        const char c = name[i];
        if (c == '_' || c == '-' || c == '.' || c == ' ') {
            if (!out.empty() && out.back() != ' ') out += ' ';
            continue;
        }
        // "maxHp" parts before the H; "HPMax" before the M; an acronym stays as it is written.
        const bool starts = upper(c) && i > 0 &&
                            (lower(name[i - 1]) || (upper(name[i - 1]) && i + 1 < name.size() && lower(name[i + 1])));
        if (starts && !out.empty() && out.back() != ' ') out += ' ';
        const bool acronym = upper(c) && ((i + 1 < name.size() && upper(name[i + 1])) || (i > 0 && upper(name[i - 1])));
        out += upper(c) && !acronym ? static_cast<char>(c - 'A' + 'a') : c;
    }
    while (!out.empty() && out.back() == ' ') out.pop_back();
    if (!out.empty() && lower(out.front())) out.front() = static_cast<char>(out.front() - 'a' + 'A');
    return out;
}

Field make_form(const Json& input) {
    Maker maker{input};
    Field root = maker.make(input, std::string(), 0);
    if (root.kind != Kind::Group && root.kind != Kind::Json) {
        root.kind = Kind::Json;
        root.children.clear();
    }
    if (root.kind == Kind::Json && !member(root.schema, "additionalProperties")) root.kind = Kind::Group;
    if (const Json* more = member(root.schema, "additionalProperties");
        root.kind == Kind::Group && root.children.empty() && more && !(more->is_boolean() && !more->get<bool>()))
        root.kind = Kind::Json;  // a tool that takes keys of any name
    root.required = true;
    return root;
}

std::optional<Json> initial_value(const Field& field) {
    if (!field.required || field.fallback) return std::nullopt;
    switch (field.kind) {
        case Kind::Toggle: return Json(false);
        case Kind::Constant: return field.choices.front();
        case Kind::List: return Json(Json::array());
        case Kind::Group: return initial_values(field);
        default: return std::nullopt;
    }
}

Json initial_values(const Field& form) {
    Json out = Json::object();
    if (form.kind != Kind::Group) return out;
    for (const Field& c : form.children)
        if (std::optional<Json> v = initial_value(c)) out[c.name] = std::move(*v);
    return out;
}

Json new_item(const Field& item) {
    if (item.fallback) return *item.fallback;
    switch (item.kind) {
        case Kind::Toggle: return false;
        case Kind::Constant:
        case Kind::Choice: return item.choices.front();
        case Kind::Number: return item.min.value_or(0.0);
        case Kind::Integer: {
            const double least = std::clamp(std::ceil(item.min.value_or(0.0)), -9.0e15, 9.0e15);
            return static_cast<std::int64_t>(least);
        }
        case Kind::Color: return item.colorAsList ? Json::array({1, 1, 1, 1}) : Json("#FFFFFF");
        case Kind::List: return Json::array();
        case Kind::Group: return initial_values(item);
        case Kind::Variant: return item.children.empty() ? Json(nullptr) : new_item(item.children.front());
        case Kind::Json: return Json::object();
        default: return "";
    }
}

std::string child_pointer(const std::string& pointer, std::string_view name) {
    std::string out = pointer + "/";
    for (const char c : name) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

void set_value(const Field& form, Json& values, const std::string& pointer, Json value) {
    const std::vector<std::string> parts = segments(pointer);
    if (parts.empty()) {
        values = std::move(value);
        return;
    }
    Json* at = &values;
    const Field* field = &form;
    for (std::size_t i = 0; i < parts.size(); ++i) {
        const bool last = i + 1 == parts.size();
        const Field* next = field ? child_named(*field, parts[i]) : nullptr;
        if (at->is_array()) {
            const std::size_t row = row_of_segment(parts[i]);
            if (row > at->size()) return;
            if (row == at->size()) at->push_back(nullptr);
            at = &(*at)[row];
        } else {
            if (!at->is_object()) *at = Json::object();
            at = &(*at)[parts[i]];
        }
        field = next;
        if (last) break;
        if (at->is_null()) {
            if (field && field->kind == Kind::List)
                *at = Json::array();
            else if (field && field->kind == Kind::Group)
                *at = initial_values(*field);
            else
                *at = Json::object();
        }
    }
    *at = std::move(value);
}

void erase_value(const Field& form, Json& values, const std::string& pointer) {
    const std::vector<std::string> parts = segments(pointer);
    if (parts.empty()) {
        values = initial_values(form);
        return;
    }
    std::vector<std::pair<Json*, const Field*>> path{{&values, &form}};
    for (std::size_t i = 0; i + 1 < parts.size(); ++i) {
        Json& at = *path.back().first;
        const Field* field = path.back().second ? child_named(*path.back().second, parts[i]) : nullptr;
        if (at.is_array()) {
            const std::size_t row = row_of_segment(parts[i]);
            if (row >= at.size()) return;
            path.emplace_back(&at[row], field);
        } else {
            if (!at.is_object() || !at.contains(parts[i])) return;
            path.emplace_back(&at[parts[i]], field);
        }
    }
    if (!path.back().first->is_object()) return;
    path.back().first->erase(parts.back());
    // An optional group with nothing left of its own is not given at all.
    for (std::size_t i = path.size(); i-- > 1;) {
        const Field* field = path[i].second;
        Json& parent = *path[i - 1].first;
        if (!field || field->required || field->kind != Kind::Group || !parent.is_object() ||
            *path[i].first != initial_values(*field))
            break;
        parent.erase(parts[i - 1]);
    }
}

int variant_of(const Field& variant, const Json* value) {
    if (!value) return -1;
    for (std::size_t i = 0; i < variant.children.size(); ++i)
        if (validate_json(variant.children[i].schema, *value).empty()) return static_cast<int>(i);
    for (std::size_t i = 0; i < variant.children.size(); ++i)
        if (pruned(variant.children[i], *value)) return static_cast<int>(i);
    return -1;
}

std::optional<Json> pruned(const Field& field, const Json& value) {
    switch (field.kind) {
        case Kind::Text:
        case Kind::LongText:
        case Kind::Path:
        case Kind::Entity: return value.is_string() ? std::optional<Json>(value) : std::nullopt;
        case Kind::Password: return std::nullopt;
        case Kind::Number: return value.is_number() ? std::optional<Json>(value) : std::nullopt;
        case Kind::Integer: return value.is_number_integer() ? std::optional<Json>(value) : std::nullopt;
        case Kind::Toggle: return value.is_boolean() ? std::optional<Json>(value) : std::nullopt;
        case Kind::Choice:
        case Kind::Constant:
            return std::find(field.choices.begin(), field.choices.end(), value) != field.choices.end()
                       ? std::optional<Json>(value)
                       : std::nullopt;
        case Kind::Color:
            return (field.colorAsList ? value.is_array() : value.is_string()) ? std::optional<Json>(value)
                                                                              : std::nullopt;
        case Kind::List: {
            if (!value.is_array() || field.children.empty()) return std::nullopt;
            Json out = Json::array();
            for (const Json& one : value)
                if (std::optional<Json> kept = pruned(field.children.front(), one))
                    out.push_back(std::move(*kept));
                else
                    out.push_back(new_item(field.children.front()));
            return out;
        }
        case Kind::Group: {
            if (!value.is_object()) return std::nullopt;
            Json out = initial_values(field);
            for (const Field& c : field.children)
                if (const Json* v = member(value, c.name.c_str()))
                    if (std::optional<Json> kept = pruned(c, *v)) out[c.name] = std::move(*kept);
            return out;
        }
        case Kind::Variant:
            for (const Field& form : field.children)
                if (std::optional<Json> kept = pruned(form, value)) return kept;
            return std::nullopt;
        case Kind::Json: return value;
    }
    return std::nullopt;
}

std::vector<FieldError> check(const Json& input, const Json& args) {
    Json filled = args;
    apply_schema_defaults(input, filled);
    std::vector<FieldError> out;
    for (SchemaError& e : validate_json(input, filled)) {
        static constexpr std::string_view kMissing = "missing required property '";
        std::string pointer = e.pointer == "/" ? std::string() : std::move(e.pointer);
        if (e.message.starts_with(kMissing) && e.message.ends_with("'"))
            pointer = child_pointer(
                pointer, std::string_view(e.message).substr(kMissing.size(), e.message.size() - kMissing.size() - 1));
        std::string message = std::move(e.message);
        if (!e.hint.empty()) message += ". " + e.hint;
        out.push_back({std::move(pointer), std::move(message)});
    }
    return out;
}

void hide_secrets(std::vector<FieldError>& errors, const std::map<std::string, std::string>& secrets) {
    for (FieldError& e : errors) {
        if (e.message.starts_with("string is too ")) continue;  // says its lengths alone
        for (const auto& [pointer, secret] : secrets) {
            if (secret.empty()) continue;
            // The message may quote the value, whole, cut or escaped: of the field itself, or of the object it is in.
            const bool here = e.pointer == pointer;
            const bool around = pointer.starts_with(e.pointer + "/");
            if (!here && !around) continue;
            e.message = here ? "This password is not one the tool takes: see the field's rule in the tool's input."
                             : "This part is not one the tool takes (its text is not shown: it holds a password).";
            break;
        }
    }
}

bool typed_at(const std::set<std::string>& byPerson, const std::string& pointer) {
    if (byPerson.contains(pointer)) return true;
    const std::string under = pointer + "/";
    const auto it = byPerson.lower_bound(under);
    return it != byPerson.end() && it->starts_with(under);
}

std::string cut_text(std::string_view text, std::size_t bytes) {
    if (text.size() <= bytes) return std::string(text);
    std::size_t end = bytes;
    while (end > 0 && (static_cast<unsigned char>(text[end]) & 0xC0u) == 0x80u) --end;
    return std::string(text.substr(0, end));
}

std::string scrubbed(std::string text, const std::vector<std::string>& secrets) {
    static constexpr std::string_view kMask = "********";
    for (const std::string& secret : secrets) {
        if (secret.empty()) continue;
        for (std::size_t at = text.find(secret); at != std::string::npos; at = text.find(secret, at + kMask.size()))
            text.replace(at, secret.size(), kMask);
    }
    return text;
}

namespace {

Json scrubbed_json(const Json& value, const std::vector<std::string>& secrets) {
    if (value.is_string()) return scrubbed(value.get<std::string>(), secrets);
    if (value.is_array()) {
        Json out = Json::array();
        for (const Json& one : value) out.push_back(scrubbed_json(one, secrets));
        return out;
    }
    if (value.is_object()) {
        Json out = Json::object();
        for (const auto& [key, one] : value.items()) out[scrubbed(key, secrets)] = scrubbed_json(one, secrets);
        return out;
    }
    return value;
}

void list_rows(const Json& value, const std::string& key, int depth, Shown& out) {
    const bool nested = (value.is_object() || value.is_array()) && !value.empty() && depth < kMaxFormDepth;
    if (nested) {
        if (value.is_object()) {
            for (const auto& [name, one] : value.items())
                list_rows(one, key.empty() ? name : key + "." + name, depth + 1, out);
        } else {
            std::size_t i = 0;
            for (const Json& one : value) list_rows(one, key + "[" + std::to_string(i++) + "]", depth + 1, out);
        }
        return;
    }
    if (out.rows.size() >= kMaxResultRows) {
        ++out.more;
        return;
    }
    Row row;
    row.key = cut_text(key, kMaxRowBytes);
    if (value.is_string()) {
        const std::string& s = value.get_ref<const std::string&>();
        row.text = cut_text(s, kMaxRowBytes);
        if (s.size() <= kMaxRowBytes) row.name = s;
        if (row.text.size() < s.size()) row.text += "...";
    } else {
        const std::string s = value.dump(-1, ' ', false, Json::error_handler_t::replace);
        row.text = cut_text(s, kMaxRowBytes);
        if (row.text.size() < s.size()) row.text += "...";
    }
    out.rows.push_back(std::move(row));
}

}  // namespace

Shown show_result(const Json& result, const std::vector<std::string>& secrets) {
    const bool hide = std::any_of(secrets.begin(), secrets.end(), [](const std::string& s) { return !s.empty(); });
    Json clean;
    if (hide) clean = scrubbed_json(result, secrets);
    const Json& value = hide ? clean : result;
    Shown out;
    list_rows(value, std::string(), 0, out);
    std::string whole =
        value.is_string() ? value.get<std::string>() : value.dump(2, ' ', false, Json::error_handler_t::replace);
    out.cut = whole.size() > kMaxCopyBytes;
    out.copy = out.cut ? cut_text(whole, kMaxCopyBytes) : std::move(whole);
    return out;
}

}  // namespace fa::editor::toolform
