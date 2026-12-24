// The text form of a USD layer (usd_layer.h). Recursive descent over the characters; every error names the line and the
// column. What the importer does not use (dictionaries of custom data, path expressions, splines, relocates) is skipped
// with its brackets matched.
#include <algorithm>
#include <cmath>
#include <format>
#include <limits>

#include "fa/core/number_format.h"
#include "fa/core/strings.h"
#include "usd_layer.h"

namespace fa::usd {

namespace {

// How a type of the text form is written: the numbers in one element, or strings.
struct TypeInfo {
    Value::Kind kind = Value::Kind::Unsupported;
    std::uint8_t width = 1;
    bool quat = false, array = false;
};

TypeInfo type_info(std::string_view name) {
    TypeInfo out;
    if (name.ends_with("[]")) {
        out.array = true;
        name.remove_suffix(2);
    }
    auto number = [&](int width) {
        out.kind = Value::Kind::Number;
        out.width = std::uint8_t(width);
        return out;
    };
    for (const std::string_view scalar :
         {"bool", "uchar", "int", "uint", "int64", "uint64", "half", "float", "double", "timecode"})
        if (name == scalar) return number(1);
    if (name == "string" || name == "token") {
        out.kind = Value::Kind::Text;
        return out;
    }
    if (name == "asset") {
        out.kind = Value::Kind::Asset;
        return out;
    }
    if (name == "quatd" || name == "quatf" || name == "quath") {
        out.quat = true;
        return number(4);
    }
    if (name == "matrix2d") return number(4);
    if (name == "matrix3d") return number(9);
    if (name == "matrix4d" || name == "frame4d") return number(16);
    // double2, float3, half4, int2, point3f, normal3d, vector3h, color4f, texCoord2f, texCoord3d ...
    for (const std::string_view base : {"double", "float", "half", "int"})
        if (name.size() == base.size() + 1 && name.starts_with(base) && name.back() >= '2' && name.back() <= '4')
            return number(name.back() - '0');
    for (const std::string_view role : {"point", "normal", "vector", "color", "texCoord"}) {
        if (name.size() != role.size() + 2 || !name.starts_with(role)) continue;
        const char width = name[role.size()], precision = name[role.size() + 1];
        if (width >= '2' && width <= '4' && (precision == 'f' || precision == 'd' || precision == 'h'))
            return number(width - '0');
    }
    return out;
}

bool identifier_start(char c) {
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' || static_cast<unsigned char>(c) >= 0x80;
}
bool identifier_char(char c) { return identifier_start(c) || (c >= '0' && c <= '9') || c == ':'; }

class Parser {
public:
    Parser(std::string_view text, std::string_view file, Budget& budget) : text_(text), file_(file), budget_(budget) {}

    Result<std::unique_ptr<Layer>> parse() {
        auto layer = std::make_unique<Layer>();
        if (!text_.starts_with("#usda ") && !text_.starts_with("#sdf "))
            return Error{std::string(file_) + ": not a USD text layer (it must start with '#usda 1.0').",
                         "Export the file as .usda, .usdc or .usdz."};
        if (!is_valid_utf8(text_)) {  // names and texts go into messages and JSON: find the line to name it
            std::size_t line = 1;
            for (std::size_t start = 0; start < text_.size(); ++line) {
                const std::size_t end = std::min(text_.find('\n', start), text_.size());
                if (!is_valid_utf8(text_.substr(start, end - start))) break;
                start = end + 1;
            }
            return Error{std::format("{}: line {}: the text is not valid UTF-8.", file_, line),
                         "Save the file as UTF-8, or export it again."};
        }
        while (pos_ < text_.size() && text_[pos_] != '\n') ++pos_;
        if (peek() == '(') layer_metadata(*layer);
        while (!failed() && peek() != '\0') {
            const std::string word = identifier();
            if (word == "def" || word == "over" || word == "class")
                prim(layer->root, word, 1);
            else if (word == "reorder")
                skip_reorder();
            else
                fail("expected 'def', 'over' or 'class', found " + found(word));
        }
        if (failed()) return *error_;
        layer->warnings = std::move(warnings_);
        return layer;
    }

private:
    // ---- errors -------------------------------------------------------------------------------------------------

    bool failed() const { return error_.has_value(); }

    void fail(const std::string& what) {
        if (failed()) return;
        std::size_t line = 1, column = 1;
        for (std::size_t i = 0; i < std::min(pos_, text_.size()); ++i) {
            if (text_[i] == '\n') {
                ++line;
                column = 1;
            } else if ((static_cast<unsigned char>(text_[i]) & 0xC0) != 0x80) {
                ++column;
            }
        }
        error_ = Error{std::format("{}: line {}, column {}: {}.", file_, line, column, what),
                       "Fix the text there, or export the file again."};
        pos_ = text_.size();
    }
    void fail(const Error& e) {
        if (!failed()) error_ = e;
        pos_ = text_.size();
    }
    std::string found(const std::string& word) {
        if (!word.empty()) return "'" + word + "'";
        const char c = peek();
        if (c == '\0') return "the end of the file";
        if (static_cast<unsigned char>(c) < 0x20) return "a control character";
        return std::string("'") + c + "'";
    }

    // ---- characters ---------------------------------------------------------------------------------------------

    char at(std::size_t i) const { return i < text_.size() ? text_[i] : '\0'; }

    void skip_space() {
        for (;;) {
            while (pos_ < text_.size() && (text_[pos_] == ' ' || text_[pos_] == '\t' || text_[pos_] == '\r' ||
                                           text_[pos_] == '\n' || text_[pos_] == ';'))
                ++pos_;
            const char c = at(pos_);
            if (c == '#' || (c == '/' && at(pos_ + 1) == '/')) {
                while (pos_ < text_.size() && text_[pos_] != '\n') ++pos_;
                continue;
            }
            if (c == '/' && at(pos_ + 1) == '*') {
                const std::size_t end = text_.find("*/", pos_ + 2);
                if (end == std::string_view::npos) {
                    fail("a comment opened with '/*' is never closed");
                    return;
                }
                pos_ = end + 2;
                continue;
            }
            return;
        }
    }
    // The next character that is not space or comment; 0 at the end.
    char peek() {
        skip_space();
        return at(pos_);
    }
    bool take(char c) {
        if (peek() != c || failed()) return false;
        ++pos_;
        return true;
    }
    void expect(char c) {
        if (!take(c)) fail(std::string("expected '") + c + "', found " + found({}));
    }

    std::string identifier() {
        skip_space();
        if (!identifier_start(at(pos_))) return {};
        const std::size_t start = pos_;
        while (identifier_char(at(pos_))) ++pos_;
        return std::string(text_.substr(start, pos_ - start));
    }
    // The next identifier without consuming it.
    std::string next_word() {
        const std::size_t save = pos_;
        std::string word = identifier();
        if (!failed()) pos_ = save;
        return word;
    }

    std::string string_literal() {
        const char quote = peek();
        if (quote != '"' && quote != '\'') {
            fail("expected a quoted string, found " + found({}));
            return {};
        }
        const bool triple = at(pos_ + 1) == quote && at(pos_ + 2) == quote;
        pos_ += triple ? 3 : 1;
        std::string out;
        while (pos_ < text_.size()) {
            const char c = text_[pos_];
            if (c == quote && (!triple || (at(pos_ + 1) == quote && at(pos_ + 2) == quote))) {
                pos_ += triple ? 3 : 1;
                return out;
            }
            if (c == '\n' && !triple) break;
            if (c == '\\' && pos_ + 1 < text_.size()) {
                const char e = text_[pos_ + 1];
                pos_ += 2;
                out += e == 'n' ? '\n' : e == 't' ? '\t' : e == 'r' ? '\r' : e;
                continue;
            }
            out += c;
            ++pos_;
        }
        fail("a string is never closed");
        return {};
    }

    std::string asset_literal() {
        expect('@');
        if (failed()) return {};
        const bool triple = at(pos_) == '@' && at(pos_ + 1) == '@';
        if (triple) pos_ += 2;
        const std::size_t end = triple ? text_.find("@@@", pos_) : text_.find_first_of("@\n", pos_);
        if (end == std::string_view::npos || text_[end] != '@') {
            fail("an asset path opened with '@' is never closed");
            return {};
        }
        if (!path_fits(end - pos_)) return {};
        std::string out(text_.substr(pos_, end - pos_));
        pos_ = end + (triple ? 3 : 1);
        return out;
    }

    // Names and paths are copied into everything that uses them: their length is bounded.
    bool name_fits(std::string_view name) {
        if (name.size() <= kMaxNameBytes) return true;
        fail(std::format("a name is longer than {} bytes", kMaxNameBytes));
        return false;
    }
    bool path_fits(std::size_t size) {
        if (size <= kMaxPathBytes) return true;
        fail(std::format("a path is longer than {} bytes", kMaxPathBytes));
        return false;
    }
    std::string name_literal() {
        std::string out = string_literal();
        if (!name_fits(out)) return {};
        return out;
    }

    std::string path_literal() {
        expect('<');
        if (failed()) return {};
        const std::size_t end = text_.find_first_of(">\n", pos_);
        if (end == std::string_view::npos || text_[end] != '>') {
            fail("a path opened with '<' is never closed");
            return {};
        }
        if (!path_fits(end - pos_)) return {};
        std::string out(text_.substr(pos_, end - pos_));
        pos_ = end + 1;
        return out;
    }

    double number() {
        skip_space();
        const std::size_t start = pos_;
        const bool negative = at(pos_) == '-';
        if (negative || at(pos_) == '+') ++pos_;
        if (identifier_start(at(pos_))) {
            const std::string word = identifier();
            if (word == "inf")
                return negative ? -std::numeric_limits<double>::infinity() : std::numeric_limits<double>::infinity();
            if (word == "nan") return std::numeric_limits<double>::quiet_NaN();
            if (word == "true" || word == "True") return 1;
            if (word == "false" || word == "False") return 0;
            pos_ = start;
            fail("expected a number, found '" + word + "'");
            return 0;
        }
        while ((at(pos_) >= '0' && at(pos_) <= '9') || at(pos_) == '.' || at(pos_) == 'e' || at(pos_) == 'E' ||
               ((at(pos_) == '-' || at(pos_) == '+') && (at(pos_ - 1) == 'e' || at(pos_ - 1) == 'E')))
            ++pos_;
        const std::string_view text = text_.substr(start, pos_ - start);
        if (text.empty() || text.size() > 64) {
            pos_ = start;
            fail("expected a number, found " + found({}));
            return 0;
        }
        double value = 0;
        if (parse_decimal(text, value)) return value;  // not strtod: the locale must not matter
        // Either no number, or one too large for a double, which is infinity: the mantissa alone tells.
        const std::size_t e = text.find_first_of("eE");
        std::string_view power = e == std::string_view::npos ? std::string_view() : text.substr(e + 1);
        if (power.starts_with('+')) power.remove_prefix(1);
        double mantissa = 0;
        if (power.empty() || power.find_first_not_of("0123456789") != std::string_view::npos ||
            !parse_decimal(text.substr(0, e), mantissa)) {
            pos_ = start;
            fail(std::format("'{}' is not a number", text));
            return 0;
        }
        return mantissa < 0 ? -std::numeric_limits<double>::infinity() : std::numeric_limits<double>::infinity();
    }

    // Skips one value of any form.
    void skip_value() {
        std::string open;
        do {
            const char c = peek();
            if (failed()) return;
            if (c == '\0') return fail("the file ends inside a value");
            if (c == '(' || c == '[' || c == '{') {
                open += c == '(' ? ')' : c == '[' ? ']' : '}';
                if (open.size() > 64) return fail("brackets nest more than 64 deep");
                ++pos_;
            } else if (!open.empty() && c == open.back()) {
                open.pop_back();
                ++pos_;
            } else if (c == ')' || c == ']' || c == '}') {
                return fail(std::string("unexpected '") + c + "'");
            } else if (c == '"' || c == '\'') {
                string_literal();
            } else if (c == '@') {
                asset_literal();
                if (at(pos_) == '<') path_literal();
            } else if (c == '<') {
                path_literal();
            } else if (identifier_start(c)) {
                identifier();
            } else if ((c >= '0' && c <= '9') || c == '-' || c == '+' || c == '.') {
                number();
            } else {
                ++pos_;  // ',' ':' '=' between the parts of a dictionary or a list
                if (open.empty()) return fail(std::string("expected a value, found '") + c + "'");
            }
        } while (!open.empty() && !failed());
    }

    // ---- values -------------------------------------------------------------------------------------------------

    // The numbers of a tuple, rows of a matrix included.
    void tuple(std::vector<double>& out, std::size_t limit, int depth) {
        expect('(');
        while (!failed() && peek() != ')') {
            if (peek() == '(' && depth < 2)
                tuple(out, limit, depth + 1);
            else
                out.push_back(number());
            if (out.size() > limit) return fail(std::format("a tuple has more than {} numbers", limit));
            if (!take(',')) break;
        }
        expect(')');
    }

    void element(Value& value, const TypeInfo& type) {
        if (value.kind == Value::Kind::Text) {
            value.texts.push_back(string_literal());
            take_bytes(value.texts.back().size() + sizeof(std::string));
            return;
        }
        if (value.kind == Value::Kind::Asset) {
            value.texts.push_back(asset_literal());
            take_bytes(value.texts.back().size() + sizeof(std::string));
            return;
        }
        const std::size_t before = value.numbers.size();
        if (type.width == 1) {
            value.numbers.push_back(number());
        } else {
            tuple(value.numbers, before + type.width, 0);
            if (!failed() && value.numbers.size() != before + type.width)
                return fail(std::format("a tuple has {} numbers, the type needs {}", value.numbers.size() - before,
                                        int(type.width)));
            if (type.quat && !failed()) {  // written w, x, y, z
                const auto first = value.numbers.begin() + std::ptrdiff_t(before);
                std::rotate(first, first + 1, first + 4);
            }
        }
        take_bytes(type.width * sizeof(double));
    }

    void take_bytes(std::size_t bytes) {
        if (auto r = budget_.take(bytes, file_); !r.ok()) fail(r.error());
    }

    // The value of an attribute of type `type`.
    ValuePtr value(const TypeInfo& type) {
        auto out = std::make_shared<Value>();
        if (next_word() == "None") {
            identifier();
            return out;
        }
        out->kind = type.kind;
        out->array = type.array;
        out->width = type.width;
        if (type.kind == Value::Kind::Unsupported) {
            skip_value();
            return out;
        }
        if (!type.array) {
            element(*out, type);
            return out;
        }
        expect('[');
        while (!failed() && peek() != ']') {
            element(*out, type);
            if (!take(',')) break;
        }
        expect(']');
        return out;
    }

    // ---- metadata -----------------------------------------------------------------------------------------------

    // `(offset = 1; scale = 2)` after a reference, a payload or a sublayer; other fields are skipped.
    void offsets(double& offset, double& scale) {
        if (!take('(')) return;
        while (!failed() && peek() != ')') {
            const std::string key = identifier();
            if (key.empty()) return fail("expected a name, found " + found({}));
            expect('=');
            if (key == "offset")
                offset = number();
            else if (key == "scale")
                scale = number();
            else
                skip_value();
            take(',');
        }
        expect(')');
        if (!failed() && (!std::isfinite(offset) || !std::isfinite(scale) || !(scale > 0))) {
            warn("a layer offset whose scale is 0 or less");
            offset = 0;
            scale = 1;
        }
    }

    Arc arc() {
        Arc out;
        if (peek() == '@') {
            out.asset = asset_literal();
            if (peek() == '<') out.prim = path_literal();
        } else {
            out.prim = path_literal();
        }
        offsets(out.offset, out.scale);
        return out;
    }

    // One item or a bracketed list of items; `None` is an empty list.
    template <class T, class Read>
    void list(ListOp<T>& op, const std::string& how, Read read) {
        std::vector<T> items;
        if (next_word() == "None") {
            identifier();
        } else if (take('[')) {
            while (!failed() && peek() != ']') {
                items.push_back(read());
                take_bytes(sizeof(T) + 16);
                if (!take(',')) break;
            }
            expect(']');
        } else {
            items.push_back(read());
        }
        std::vector<T>* to = how == "prepend"  ? &op.prepended
                             : how == "append" ? &op.appended
                             : how == "add"    ? &op.added
                             : how == "delete" ? &op.deleted
                                               : &op.explicitItems;
        if (how.empty()) op.isExplicit = true;
        // A second statement of the same kind in one spec replaces the first.
        if (how != "reorder") *to = std::move(items);
    }

    static bool list_keyword(const std::string& word) {
        return word == "prepend" || word == "append" || word == "add" || word == "delete" || word == "reorder";
    }

    void warn(const std::string& what) {
        if (std::find(warnings_.begin(), warnings_.end(), what) == warnings_.end()) warnings_.push_back(what);
    }

    void layer_metadata(Layer& layer) {
        expect('(');
        while (!failed() && peek() != ')') {
            if (peek() == '"' || peek() == '\'') {  // the layer's documentation
                string_literal();
                continue;
            }
            std::string key = identifier();
            if (list_keyword(key)) key = identifier();
            if (key.empty()) return fail("expected a metadata name, found " + found({}));
            expect('=');
            auto text = [&](std::string& out) { out = name_literal(); };
            auto real = [&](std::optional<double>& out) {
                const double v = number();
                if (std::isfinite(v)) out = v;
            };
            if (key == "defaultPrim") {
                text(layer.defaultPrim);
            } else if (key == "upAxis") {
                text(layer.upAxis);
            } else if (key == "metersPerUnit") {
                real(layer.metersPerUnit);
            } else if (key == "timeCodesPerSecond") {
                real(layer.timeCodesPerSecond);
            } else if (key == "framesPerSecond") {
                real(layer.framesPerSecond);
            } else if (key == "startTimeCode") {
                real(layer.startTimeCode);
            } else if (key == "endTimeCode") {
                real(layer.endTimeCode);
            } else if (key == "subLayers") {
                expect('[');
                while (!failed() && peek() != ']') {
                    SubLayer sub;
                    sub.asset = asset_literal();
                    offsets(sub.offset, sub.scale);
                    layer.subLayers.push_back(std::move(sub));
                    take_bytes(64);
                    if (!take(',')) break;
                }
                expect(']');
            } else {
                if (key == "relocates" || key == "layerRelocates") warn("relocates");
                skip_value();
            }
        }
        expect(')');
    }

    void prim_metadata(PrimSpec& spec) {
        if (!take('(')) return;
        while (!failed() && peek() != ')') {
            if (peek() == '"' || peek() == '\'') {
                string_literal();
                continue;
            }
            std::string key = identifier(), how;
            if (list_keyword(key)) {
                how = key;
                key = identifier();
            }
            if (key.empty()) return fail("expected a metadata name, found " + found({}));
            expect('=');
            auto paths = [&](ListOp<std::string>& op) { list(op, how, [&] { return path_literal(); }); };
            auto names = [&](ListOp<std::string>& op) { list(op, how, [&] { return name_literal(); }); };
            if (key == "references") {
                list(spec.references, how, [&] { return arc(); });
            } else if (key == "payload") {
                list(spec.payloads, how, [&] { return arc(); });
            } else if (key == "inherits" || key == "inheritPaths") {
                paths(spec.inherits);
            } else if (key == "specializes") {
                paths(spec.specializes);
            } else if (key == "variantSets") {
                names(spec.variantSetNames);
            } else if (key == "variants") {
                expect('{');
                while (!failed() && peek() != '}') {
                    identifier();  // "string"
                    const std::string set = peek() == '"' || peek() == '\'' ? name_literal() : identifier();
                    if (!name_fits(set)) return;
                    expect('=');
                    const std::string chosen = name_literal();
                    if (!failed()) spec.variantSelections[set] = chosen;
                    take_bytes(set.size() + chosen.size() + 64);
                }
                expect('}');
            } else if (key == "active" || key == "instanceable") {
                const double v = number();
                (key == "active" ? spec.active : spec.instanceable) = v != 0;
            } else if (key == "displayName" && (peek() == '"' || peek() == '\'')) {
                spec.displayName = name_literal();
                take_bytes(spec.displayName->size() + sizeof(std::string));
            } else {
                if (key == "clips" || key == "clipSets") warn("value clips");
                skip_value();
            }
            take(',');
        }
        expect(')');
    }

    void property_metadata(Property& property) {
        if (!take('(')) return;
        while (!failed() && peek() != ')') {
            if (peek() == '"' || peek() == '\'') {
                string_literal();
                continue;
            }
            std::string key = identifier();
            if (list_keyword(key)) key = identifier();
            if (key.empty()) return fail("expected a metadata name, found " + found({}));
            expect('=');
            if (key == "interpolation") {
                property.interpolation = name_literal();
                take_bytes(property.interpolation.size());
            } else if (key == "colorSpace") {
                property.colorSpace = name_literal();
                take_bytes(property.colorSpace.size());
            } else if (key == "elementSize") {
                const double v = number();
                property.elementSize = v >= 1 && v <= 1024 ? int(v) : 0;
            } else if (key == "bindMaterialAs") {
                property.strongerThanDescendants =
                    (peek() == '"' || peek() == '\'' ? string_literal() : identifier()) == "strongerThanDescendants";
            } else {
                skip_value();
            }
            take(',');
        }
        expect(')');
    }

    // ---- prims and properties -----------------------------------------------------------------------------------

    void skip_reorder() {
        identifier();  // nameChildren, properties, rootPrims
        expect('=');
        skip_value();
    }

    void property(PrimSpec& spec, std::string word) {
        std::string how;
        if (list_keyword(word)) {
            if (word == "reorder" && (next_word() == "nameChildren" || next_word() == "properties"))
                return skip_reorder();
            how = word;
            word = identifier();
        }
        if (word == "custom") word = identifier();
        if (word == "uniform" || word == "varying" || word == "config") word = identifier();
        if (word.empty()) return fail("expected a property, found " + found({}));

        if (word == "rel") {
            const std::string name = identifier();
            if (name.empty()) return fail("expected the name of a relationship, found " + found({}));
            if (!name_fits(name)) return;
            take_bytes(name.size() + sizeof(Property));
            if (failed()) return;
            Property& p = spec.add_property(name);
            p.relationship = true;
            if (at(pos_) == '.') {  // .default: not used
                ++pos_;
                identifier();
            }
            if (take('=')) list(p.targets, how, [&] { return path_literal(); });
            return property_metadata(p);
        }

        std::string typeName = word;
        if (take('[')) {
            expect(']');
            typeName += "[]";
        }
        const std::string name = identifier();
        if (name.empty()) return fail("expected the name of a '" + typeName + "' attribute, found " + found({}));
        std::string field;
        if (at(pos_) == '.') {
            ++pos_;
            field = identifier();
        }
        if (!name_fits(name) || !name_fits(typeName)) return;
        take_bytes(name.size() + typeName.size() + sizeof(Property));
        if (failed()) return;
        const TypeInfo type = type_info(typeName);
        Property& p = spec.add_property(name);
        p.typeName = typeName;
        if (field == "connect") {
            expect('=');
            list(p.targets, how, [&] { return path_literal(); });
        } else if (field == "timeSamples") {
            expect('=');
            expect('{');
            while (!failed() && peek() != '}') {
                const double time = number();
                expect(':');
                ValuePtr sample = value(type);
                if (!failed() && std::isfinite(time)) p.samples.emplace_back(time, std::move(sample));
                if (!take(',')) break;
            }
            expect('}');
            std::stable_sort(p.samples.begin(), p.samples.end(),
                             [](const auto& a, const auto& b) { return a.first < b.first; });
            p.samples.erase(std::unique(p.samples.begin(), p.samples.end(),
                                        [](const auto& a, const auto& b) { return a.first == b.first; }),
                            p.samples.end());
        } else if (field == "spline") {
            warn("animation splines");
            expect('=');
            skip_value();
        } else if (field.empty()) {
            if (take('=')) p.value = value(type);
        } else {
            return fail("unknown field '." + field + "' of an attribute");
        }
        property_metadata(p);
    }

    void body(PrimSpec& spec, int depth) {
        expect('{');
        while (!failed() && peek() != '}') {
            const std::string word = identifier();
            if (word.empty()) return fail("expected a property or a prim, found " + found({}));
            if (word == "def" || word == "over" || word == "class")
                prim(spec, word, depth + 1);
            else if (word == "variantSet")
                variant_set(spec, depth);
            else
                property(spec, word);
        }
        expect('}');
    }

    void prim(PrimSpec& parent, const std::string& word, int depth) {
        if (depth > kMaxDepth) return fail(std::format("prims nest more than {} deep", kMaxDepth));
        std::string typeName;
        if (peek() != '"' && peek() != '\'') typeName = identifier();
        const std::string name = string_literal();
        if (failed() || !name_fits(name) || !name_fits(typeName)) return;
        if (name.empty() || !identifier_start(name.front()) ||
            !std::all_of(name.begin(), name.end(), [](char c) { return identifier_char(c) && c != ':'; }))
            return fail("'" + name + "' is not a prim name (letters, digits and _, not starting with a digit)");
        if (parent.child(name)) return fail("the prim '" + name + "' is defined twice here");
        if (auto r = budget_.take_spec(file_); !r.ok()) return fail(r.error());
        take_bytes(name.size() + typeName.size() + sizeof(PrimSpec));
        PrimSpec& spec = parent.add_child(name);
        spec.specifier = word == "def" ? Specifier::Def : word == "over" ? Specifier::Over : Specifier::Class;
        spec.typeName = typeName;
        prim_metadata(spec);
        body(spec, depth);
    }

    void variant_set(PrimSpec& spec, int depth) {
        if (depth >= kMaxDepth) return fail(std::format("prims nest more than {} deep", kMaxDepth));
        auto set = std::make_unique<VariantSetSpec>();
        set->name = name_literal();
        expect('=');
        expect('{');
        std::map<std::string, bool> seen;
        while (!failed() && peek() != '}') {
            const std::string name = name_literal();
            if (failed()) return;
            if (!seen.emplace(name, true).second) return fail("the variant '" + name + "' is defined twice");
            if (auto r = budget_.take_spec(file_); !r.ok()) return fail(r.error());
            take_bytes(name.size() + sizeof(PrimSpec));
            auto variant = std::make_unique<PrimSpec>();
            variant->name = name;
            prim_metadata(*variant);
            body(*variant, depth + 1);
            set->variants.push_back(std::move(variant));
        }
        expect('}');
        spec.variantSets.push_back(std::move(set));
    }

    std::string_view text_;
    std::string_view file_;
    Budget& budget_;
    std::size_t pos_ = 0;
    std::optional<Error> error_;
    std::vector<std::string> warnings_;
};

}  // namespace

PrimSpec& PrimSpec::add_child(std::string_view childName) {
    const auto [it, added] = childIndex.try_emplace(std::string(childName), children.size());
    if (added) {
        children.push_back(std::make_unique<PrimSpec>());
        children.back()->name = childName;
    }
    return *children[it->second];
}

Property& PrimSpec::add_property(std::string_view propertyName) {
    const auto [it, added] = propertyIndex.try_emplace(std::string(propertyName), properties.size());
    if (added) properties.emplace_back(std::string(propertyName), Property{});
    return properties[it->second].second;
}

Result<void> Budget::take(std::uint64_t bytes, std::string_view file) {
    valueBytes = bytes > std::numeric_limits<std::uint64_t>::max() - valueBytes
                     ? std::numeric_limits<std::uint64_t>::max()
                     : valueBytes + bytes;
    return check_import_limit(limits, ImportLimit::DecompressedBytes, valueBytes, file, "bytes of USD data");
}

Result<void> Budget::take_spec(std::string_view file) {
    return check_import_limit(limits, ImportLimit::Nodes, ++specs, file, "prims and variants");
}

Result<std::unique_ptr<Layer>> read_usda(std::string_view text, std::string_view file, Budget& budget) {
    if (text.starts_with("\xEF\xBB\xBF")) text.remove_prefix(3);
    return Parser(text, file, budget).parse();
}

}  // namespace fa::usd
