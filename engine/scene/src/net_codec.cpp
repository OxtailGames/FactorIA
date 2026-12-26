#include "fa/scene/net_codec.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <format>
#include <map>

#include "fa/core/hash.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/core/typed_array.h"

namespace fa::net {

// ----------------------------------------------------------------------------------------------------------------- bits

void BitWriter::bits(std::uint64_t value, int count) {
    for (int done = 0; done < count;) {
        const int off = static_cast<int>(bits_ & 7);
        if (off == 0) bytes_.push_back(0);
        const int n = std::min(8 - off, count - done);
        const auto chunk = static_cast<unsigned>((value >> done) & ((1u << n) - 1u));
        bytes_[bytes_.size() - 1] = static_cast<std::uint8_t>(bytes_[bytes_.size() - 1] | (chunk << off));
        done += n;
        bits_ += static_cast<std::size_t>(n);
    }
}

void BitWriter::varuint(std::uint64_t v) {
    while (v >= 0x80) {
        bits((v & 0x7f) | 0x80, 8);
        v >>= 7;
    }
    bits(v, 8);
}

void BitWriter::varint(std::int64_t v) {
    varuint((static_cast<std::uint64_t>(v) << 1) ^ static_cast<std::uint64_t>(v >> 63));
}

void BitWriter::f32(float v) { bits(std::bit_cast<std::uint32_t>(v), 32); }
void BitWriter::f64(double v) { bits(std::bit_cast<std::uint64_t>(v), 64); }

void BitWriter::str(std::string_view s) {
    varuint(s.size());
    for (const char c : s) bits(static_cast<std::uint8_t>(c), 8);
}

void BitWriter::raw(std::span<const std::uint8_t> bytes, std::size_t bitCount) {
    for (std::size_t i = 0; i < bytes.size() && bitCount > 0; ++i) {
        const int n = static_cast<int>(std::min<std::size_t>(bitCount, 8));
        bits(bytes[i], n);
        bitCount -= static_cast<std::size_t>(n);
    }
}

std::uint64_t BitReader::bits(int width) {
    if (!ok_ || static_cast<std::size_t>(width) > remaining_bits()) {
        ok_ = false;
        return 0;
    }
    std::uint64_t value = 0;
    for (int done = 0; done < width;) {
        const int off = static_cast<int>(pos_ & 7);
        const int n = std::min(8 - off, width - done);
        const unsigned chunk = (data_[pos_ >> 3] >> off) & ((1u << n) - 1u);
        value |= static_cast<std::uint64_t>(chunk) << done;
        done += n;
        pos_ += static_cast<std::size_t>(n);
    }
    return value;
}

std::uint64_t BitReader::varuint() {
    std::uint64_t v = 0;
    for (int shift = 0; shift < 64; shift += 7) {
        const std::uint64_t byte = bits(8);
        if (shift == 63 && byte > 1) break;
        v |= (byte & 0x7f) << shift;
        if (!(byte & 0x80)) return v;
    }
    ok_ = false;
    return 0;
}

std::uint64_t BitReader::count(std::uint64_t max) {
    const std::uint64_t v = varuint();
    if (v > max) ok_ = false;
    return ok_ ? v : 0;
}

std::int64_t BitReader::varint() {
    const std::uint64_t v = varuint();
    return static_cast<std::int64_t>(v >> 1) ^ -static_cast<std::int64_t>(v & 1);
}

float BitReader::f32() {
    const float v = std::bit_cast<float>(static_cast<std::uint32_t>(bits(32)));
    if (!std::isfinite(v)) ok_ = false;
    return ok_ ? v : 0.0f;
}

double BitReader::f64() {
    const double v = std::bit_cast<double>(bits(64));
    if (!std::isfinite(v)) ok_ = false;
    return ok_ ? v : 0.0;
}

std::string BitReader::str(std::size_t maxBytes) {
    const std::uint64_t n = count(maxBytes);
    if (!ok_ || n * 8 > remaining_bits()) {  // before the allocation
        ok_ = false;
        return {};
    }
    std::string s(static_cast<std::size_t>(n), '\0');
    for (char& c : s) c = static_cast<char>(bits(8));
    return valid_utf8(std::move(s));  // what the scripts and JSON are given is text, whatever came
}

// --------------------------------------------------------------------------------------------------------------- values

namespace {

constexpr double kMaxSteps = 4503599627370496.0;  // 2^52: a quantized number is exact in a double

int components_of(FieldKind kind) {
    switch (kind) {
        case FieldKind::Float: return 1;
        case FieldKind::Vec2: return 2;
        case FieldKind::Vec3: return 3;
        case FieldKind::Vec4:
        case FieldKind::Color:
        case FieldKind::Rect: return 4;
        default: return 0;
    }
}

bool is_position(const NetField& f) { return f.component == "Transform" && f.name == "position"; }
bool is_angles(const NetField& f) { return f.component == "Transform" && f.name == "rotation"; }

void put_number(BitWriter& out, double v, float step, bool wide) {
    if (!std::isfinite(v)) v = 0.0;
    if (step > 0.0f)
        out.varint(std::llround(std::clamp(v / static_cast<double>(step), -kMaxSteps, kMaxSteps)));
    else if (wide)
        out.f64(v);
    else
        out.f32(static_cast<float>(std::clamp(v, -3.4e38, 3.4e38)));
}

double get_number(BitReader& in, float step, bool wide) {
    if (step > 0.0f) {
        const std::int64_t q = in.varint();
        if (std::fabs(static_cast<double>(q)) > kMaxSteps) in.fail();
        return in.ok() ? static_cast<double>(q) * static_cast<double>(step) : 0.0;
    }
    return wide ? in.f64() : static_cast<double>(in.f32());
}

double in_range(const FieldInfo* f, double v) {
    if (!f || f->minValue == f->maxValue) return v;
    return std::clamp(v, static_cast<double>(f->minValue), static_cast<double>(f->maxValue));
}

std::string compact(const Json& j) { return j.dump(-1, ' ', false, Json::error_handler_t::replace); }

bool too_long(std::size_t size, std::size_t max, const char* what, std::string* why) {
    if (size <= max) return false;
    if (why) *why = std::format("its {} is {} and at most {} can travel", what, size, max);
    return true;
}

template <class Array>
bool put_array(BitWriter& out, const Array& a, float step, std::string* why) {
    if (too_long(a.size(), kMaxNetArray, "number of elements", why)) return false;
    out.varuint(a.size());
    for (std::size_t i = 0; i < a.size(); ++i) {
        if constexpr (std::is_same_v<typename Array::value_type, float>)
            put_number(out, static_cast<double>(a.data()[i]), step, false);
        else
            out.varint(a.data()[i]);
    }
    return true;
}

template <class Array>
void take_array(Array& a, const std::vector<double>& num) {
    std::vector<typename Array::value_type> values;
    values.reserve(num.size());
    for (const double v : num) values.push_back(static_cast<typename Array::value_type>(v));
    a.assign(values.data(), values.size());
}

}  // namespace

bool encode_field(BitWriter& out, const NetField& field, const void* component, const EntityToRef& refs,
                  const DVec3& offset, std::string* why) {
    const FieldInfo& f = *field.field;
    const void* p = f.ptr(component);
    switch (f.kind) {
        case FieldKind::Bool: out.flag(*static_cast<const bool*>(p)); return true;
        case FieldKind::Int: out.varint(*static_cast<const std::int32_t*>(p)); return true;
        case FieldKind::Enum: {
            const auto v = *static_cast<const std::int32_t*>(p);
            const bool known = v >= 0 && static_cast<std::size_t>(v) < f.enumNames.size();
            out.varuint(known ? static_cast<std::uint64_t>(v) : 0u);
            return true;
        }
        case FieldKind::Float:
        case FieldKind::Vec2:
        case FieldKind::Vec3:
        case FieldKind::Vec4:
        case FieldKind::Color:
        case FieldKind::Rect: {
            // Vec2, Vec3, Vec4, Color and Rect are plain runs of floats.
            const float* v = static_cast<const float*>(p);
            const bool position = is_position(field);
            const double add[3] = {offset.x, offset.y, offset.z};
            for (int i = 0; i < components_of(f.kind); ++i)
                put_number(out, static_cast<double>(v[i]) + (position && i < 3 ? add[i] : 0.0), field.step, position);
            return true;
        }
        case FieldKind::String:
        case FieldKind::Asset: {
            const auto& s = *static_cast<const std::string*>(p);
            if (too_long(s.size(), kMaxNetString, "length", why)) return false;
            out.str(s);
            return true;
        }
        case FieldKind::Json: {
            const std::string text = compact(*static_cast<const Json*>(p));
            if (too_long(text.size(), kMaxNetJson, "JSON size", why)) return false;
            out.str(text);
            return true;
        }
        case FieldKind::Entity: {
            const Entity e = *static_cast<const Entity*>(p);
            NetRef ref;
            if (!e.is_null() && refs) ref = refs(e);
            if (ref.netId != 0) {
                out.bits(1, 2);
                out.varuint(ref.netId);
            } else if (!ref.id.empty() && ref.id.size() <= kMaxNetEntityId) {
                out.bits(2, 2);
                out.str(ref.id);
            } else {
                out.bits(0, 2);
            }
            return true;
        }
        case FieldKind::ArrayI32: return put_array(out, *static_cast<const ArrayI32*>(p), 0.0f, why);
        case FieldKind::ArrayF32: return put_array(out, *static_cast<const ArrayF32*>(p), field.step, why);
        case FieldKind::ArrayU8: return put_array(out, *static_cast<const ArrayU8*>(p), 0.0f, why);
    }
    return false;
}

bool encode_script_value(BitWriter& out, const Json& value, float step, std::string* why) {
    if (value.is_null()) {
        out.bits(0, 3);
    } else if (value.is_boolean()) {
        out.bits(value.get<bool>() ? 2 : 1, 3);
    } else if (value.is_number_integer()) {
        out.bits(3, 3);
        out.varint(value.get<std::int64_t>());
    } else if (value.is_number()) {
        out.bits(step > 0.0f ? 5 : 4, 3);
        put_number(out, value.get<double>(), step, true);
    } else if (value.is_string()) {
        const auto& s = value.get_ref<const std::string&>();
        if (too_long(s.size(), kMaxNetString, "length", why)) return false;
        out.bits(6, 3);
        out.str(s);
    } else {
        const std::string text = compact(value);
        if (too_long(text.size(), kMaxNetJson, "JSON size", why)) return false;
        out.bits(7, 3);
        out.str(text);
    }
    return true;
}

bool decode_value(BitReader& in, const NetField& field, NetValue& out) {
    out = NetValue{};
    auto json_text = [&](const std::string& text) {
        out.json = parse_json_lenient(text);
        if (out.json.is_discarded()) {
            out.json = nullptr;
            in.fail();
        }
    };
    if (field.script()) {
        switch (in.bits(3)) {
            case 0: out.json = nullptr; break;
            case 1: out.json = false; break;
            case 2: out.json = true; break;
            case 3: out.json = in.varint(); break;
            case 4: out.json = in.f64(); break;
            case 5:
                if (field.step > 0.0f)
                    out.json = get_number(in, field.step, true);
                else
                    in.fail();
                break;
            case 6: out.json = in.str(kMaxNetString); break;
            default: {
                const std::string text = in.str(kMaxNetJson);
                if (in.ok()) json_text(text);
                break;
            }
        }
        return in.ok();
    }
    const FieldInfo& f = *field.field;
    switch (f.kind) {
        case FieldKind::Bool: out.integer = in.flag() ? 1 : 0; break;
        case FieldKind::Int: {
            const std::int64_t v = in.varint();
            if (v < INT32_MIN || v > INT32_MAX) in.fail();
            out.integer = static_cast<std::int64_t>(in_range(&f, static_cast<double>(v)));
            break;
        }
        case FieldKind::Enum:
            out.integer = static_cast<std::int64_t>(in.varuint());
            if (out.integer < 0 || static_cast<std::size_t>(out.integer) >= f.enumNames.size()) in.fail();
            break;
        case FieldKind::Float:
        case FieldKind::Vec2:
        case FieldKind::Vec3:
        case FieldKind::Vec4:
        case FieldKind::Color:
        case FieldKind::Rect:
            for (int i = 0; i < components_of(f.kind); ++i) {
                const bool position = is_position(field);
                double v = get_number(in, field.step, position);
                if (position)
                    v = std::clamp(v, -kMaxNetCoordinate, kMaxNetCoordinate);  // a finite f64 can be inf as f32
                out.num.push_back(in_range(&f, v));
            }
            break;
        case FieldKind::String:
        case FieldKind::Asset:
            out.text = in.str(kMaxNetString);
            out.refused = net_field_problem(field.component, f, out.text);
            break;
        case FieldKind::Json: {
            const std::string text = in.str(kMaxNetJson);
            if (in.ok()) json_text(text);
            if (in.ok()) out.refused = net_field_problem(field.component, f, out.json);
            break;
        }
        case FieldKind::Entity: {
            const std::uint64_t tag = in.bits(2);
            if (tag == 1) {
                out.ref.netId = static_cast<std::uint32_t>(in.count(UINT32_MAX));
                if (out.ref.netId == 0) in.fail();
            } else if (tag == 2) {
                out.ref.id = in.str(kMaxNetEntityId);
                if (out.ref.id.empty()) in.fail();
            } else if (tag == 3) {
                in.fail();
            }
            break;
        }
        case FieldKind::ArrayI32:
        case FieldKind::ArrayF32:
        case FieldKind::ArrayU8: {
            const std::uint64_t n = in.count(kMaxNetArray);
            // Every element is at least one byte: nothing is reserved for a count the message cannot hold.
            if (n * 8 > in.remaining_bits()) in.fail();
            for (std::uint64_t i = 0; i < n && in.ok(); ++i) {
                if (f.kind == FieldKind::ArrayF32) {
                    out.num.push_back(in_range(&f, get_number(in, field.step, false)));
                } else {
                    const std::int64_t v = in.varint();
                    const std::int64_t lo = f.kind == FieldKind::ArrayU8 ? 0 : INT32_MIN;
                    const std::int64_t hi = f.kind == FieldKind::ArrayU8 ? 255 : INT32_MAX;
                    if (v < lo || v > hi) in.fail();
                    out.num.push_back(in_range(&f, static_cast<double>(v)));
                }
            }
            break;
        }
    }
    return in.ok();
}

bool apply_field(const NetField& field, void* component, const NetValue& value, const RefToEntity& refs,
                 const DVec3& offset) {
    if (!value.refused.empty()) return false;
    const FieldInfo& f = *field.field;
    void* p = f.ptr(component);
    switch (f.kind) {
        case FieldKind::Bool: *static_cast<bool*>(p) = value.integer != 0; break;
        case FieldKind::Int:
        case FieldKind::Enum: *static_cast<std::int32_t*>(p) = static_cast<std::int32_t>(value.integer); break;
        case FieldKind::Float:
        case FieldKind::Vec2:
        case FieldKind::Vec3:
        case FieldKind::Vec4:
        case FieldKind::Color:
        case FieldKind::Rect: {
            float* v = static_cast<float*>(p);
            const double sub[3] = {offset.x, offset.y, offset.z};
            const bool position = is_position(field);
            const std::size_t n = std::min<std::size_t>(value.num.size(), std::size_t(components_of(f.kind)));
            for (std::size_t i = 0; i < n; ++i)
                v[i] = static_cast<float>(value.num[i] - (position && i < 3 ? sub[i] : 0.0));
            break;
        }
        case FieldKind::String:
        case FieldKind::Asset: *static_cast<std::string*>(p) = value.text; break;
        case FieldKind::Json: *static_cast<Json*>(p) = value.json; break;
        case FieldKind::Entity: {
            Entity target = kNullEntity;
            if (!value.ref.null() && (!refs || !refs(value.ref, target))) return false;
            *static_cast<Entity*>(p) = target;
            break;
        }
        case FieldKind::ArrayI32: take_array(*static_cast<ArrayI32*>(p), value.num); break;
        case FieldKind::ArrayF32: take_array(*static_cast<ArrayF32*>(p), value.num); break;
        case FieldKind::ArrayU8: take_array(*static_cast<ArrayU8*>(p), value.num); break;
    }
    return true;
}

NetValue blend_values(const NetField& field, const NetValue& a, const NetValue& b, double t) {
    if (t >= 1.0) return b;
    const bool blends = field.script() ? a.json.is_number_float() && b.json.is_number_float()
                                       : components_of(field.field->kind) > 0 && a.num.size() == b.num.size();
    if (!blends) return a;
    NetValue out = a;
    if (field.script()) {
        const double from = a.json.get<double>();
        out.json = from + (b.json.get<double>() - from) * t;
        return out;
    }
    const bool angles = is_angles(field);
    for (std::size_t i = 0; i < out.num.size(); ++i) {
        double step = b.num[i] - a.num[i];
        if (angles) step = std::remainder(step, 360.0);
        out.num[i] = a.num[i] + step * t;
    }
    return out;
}

// --------------------------------------------------------------------------------------------------------------- paths

namespace {

// Text the player reads: it may say anything, and no loader takes it for a file.
bool is_player_text(std::string_view component, std::string_view field) {
    static constexpr std::pair<std::string_view, std::string_view> kText[] = {
        {"Text", "text"},          {"Text", "revealPauseChars"}, {"Button", "text"},
        {"TextField", "text"},     {"TextField", "placeholder"}, {"TextField", "composition"},
        {"Toggle", "label"},       {"Slider", "label"},          {"Slider", "format"},
        {"Interactable", "label"}, {"NumberCounter", "prefix"},  {"NumberCounter", "suffix"},
    };
    if (field == "tooltip" || field == "keyArgs") return true;
    for (const auto& [c, f] : kText)
        if (c == component && f == field) return true;
    return false;
}

bool drive_letter(std::string_view s) {
    return s.size() > 1 && s[1] == ':' && ((s[0] >= 'a' && s[0] <= 'z') || (s[0] >= 'A' && s[0] <= 'Z'));
}

// Whether a string inside a Json field, which may be anything, reads as a file outside the project.
std::string any_text_problem(std::string_view s) {
    if (s.empty()) return {};
    if (s.find('\0') != std::string_view::npos) return "holds a NUL character";
    const auto path_like = [](std::string_view rest) { return rest.find_first_of("/\\.") != std::string_view::npos; };
    if ((s.front() == '/' || s.front() == '\\') && path_like(s.substr(1)))
        return "starts at the root of a disk or names another machine";
    if (drive_letter(s) && s.size() > 2 && s[2] != ' ' && path_like(s.substr(2))) return "starts with a drive letter";
    const std::size_t scheme = s.find("://");
    if (scheme != std::string_view::npos && s.substr(0, scheme).find_first_of(" /\\") == std::string_view::npos) {
        std::string name(s.substr(0, scheme));
        for (char& c : name)
            if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
        if (name != "http" && name != "https") return "is a URL that is not a web page";
    }
    for (std::size_t from = 0; from <= s.size();) {
        const std::size_t slash = s.find_first_of("/\\", from);
        std::string_view part = s.substr(from, slash == std::string_view::npos ? slash : slash - from);
        while (!part.empty() && part.back() == ' ') part.remove_suffix(1);
        if (part == "..") return "leaves the folder with \"..\"";
        if (slash == std::string_view::npos) break;
        from = slash + 1;
    }
    return {};
}

std::string json_path_problem(const Json& value, bool strict, const std::set<std::string>* own) {
    if (value.is_string()) {
        const std::string& s = value.get_ref<const std::string&>();
        const std::string why = strict ? net_path_problem(s) : any_text_problem(s);
        return why.empty() || (own && own->count(s)) ? std::string() : "\"" + s.substr(0, 80) + "\" " + why;
    }
    if (value.is_structured())
        for (const Json& child : value)
            if (std::string why = json_path_problem(child, strict, own); !why.empty()) return why;
    return {};
}

}  // namespace

std::string net_path_problem(std::string_view value) {
    if (value.empty()) return {};
    if (value.find('\0') != std::string_view::npos) return "holds a NUL character";
    if (value.front() == '/') return "starts at the root of a disk or names another machine";
    if (value.find('\\') != std::string_view::npos) return "holds a backslash";
    if (drive_letter(value)) return "starts with a drive letter";
    if (value.find("://") != std::string_view::npos) return "is a URL";
    for (std::size_t from = 0; from <= value.size();) {
        const std::size_t slash = value.find('/', from);
        std::string_view part = value.substr(from, slash == std::string_view::npos ? slash : slash - from);
        // Windows drops the spaces that end a name: ".. " is the parent folder there.
        while (!part.empty() && part.back() == ' ') part.remove_suffix(1);
        if (part == "..") return "leaves the folder with \"..\"";
        if (slash == std::string_view::npos) break;
        from = slash + 1;
    }
    return {};
}

std::string net_field_problem(std::string_view component, const FieldInfo& field, const Json& value,
                              const std::set<std::string>* own) {
    if (field.kind != FieldKind::String && field.kind != FieldKind::Asset && field.kind != FieldKind::Json) return {};
    if (is_player_text(component, field.name)) return {};
    std::string why = json_path_problem(value, field.kind != FieldKind::Json, own);
    if (why.empty()) return why;
    return std::format("{}.{} from another machine names a file outside the project: {}; the value is not used",
                       component, field.name, why);
}

// --------------------------------------------------------------------------------------------------------------- layout

void encode_layout(BitWriter& out, const std::vector<NetField>& fields) {
    out.varuint(fields.size());
    for (const NetField& f : fields) {
        out.str(f.component);
        out.str(f.name);
        out.f32(f.step);
    }
}

bool decode_layout(BitReader& in, std::vector<NetField>& out) {
    out.clear();
    const std::uint64_t n = in.count(kMaxNetFields);
    for (std::uint64_t i = 0; i < n && in.ok(); ++i) {
        NetField f;
        f.component = in.str(kMaxNetName);
        f.name = in.str(kMaxNetName);
        f.step = in.f32();
        if (!in.ok() || f.step < 0.0f || f.step > 1e6f) {
            in.fail();
            break;
        }
        // The same resolution a scene goes through, so nothing a scene cannot list can be named from outside.
        std::vector<NetProblem> problems;
        const std::vector<NetField> resolved = resolve_net_fields(Json::array({f.key()}), Json::object(), &problems);
        if (f.name == "*" || !problems.empty() || resolved.size() != 1 || resolved[0].name != f.name) {
            in.fail();
            break;
        }
        f.type = resolved[0].type;
        f.field = resolved[0].field;
        out.push_back(std::move(f));
    }
    if (!in.ok()) out.clear();
    return in.ok();
}

// --------------------------------------------------------------------------------------------------------------- schema

namespace {

std::uint64_t hash64(std::string_view text) {
    Sha256 h;
    h.update(text);
    const auto digest = h.finish();
    std::uint64_t v = 0;
    for (std::size_t i = 0; i < 8; ++i) v = (v << 8) | digest[i];
    return v;
}

std::map<std::string, std::string> split_signature(std::string_view s) {
    std::map<std::string, std::string> out;
    while (!s.empty()) {
        const std::size_t comma = s.find(',');
        const std::string_view entry = s.substr(0, comma);
        const std::size_t colon = entry.find(':');
        if (colon != std::string_view::npos) out[std::string(entry.substr(0, colon))] = entry.substr(colon + 1);
        if (comma == std::string_view::npos) break;
        s.remove_prefix(comma + 1);
    }
    return out;
}

}  // namespace

const SchemaComponent* Schema::find(std::string_view name) const {
    const auto it = std::lower_bound(components.begin(), components.end(), name,
                                     [](const SchemaComponent& c, std::string_view n) { return c.name < n; });
    return it != components.end() && it->name == name ? &*it : nullptr;
}

Schema build_schema() {
    Schema schema;
    for (const TypeInfo* t : TypeRegistry::global().all()) {
        std::map<std::string, std::string> fields;
        for (const FieldInfo& f : t->fields) {
            if (!f.serialized) continue;
            std::string type = field_kind_name(f.kind);
            if (!f.enumNames.empty()) {
                type += '[';
                for (const std::string& n : f.enumNames) type += n + '|';
                type += ']';
            }
            const float step = default_net_step(t->name, f);
            if (step > 0.0f) type += std::format("@{:g}", step);
            fields[f.name] = std::move(type);
        }
        SchemaComponent c;
        c.name = t->name;
        for (const auto& [name, type] : fields) c.signature += name + ':' + type + ',';
        c.hash = hash64(c.signature);
        schema.components.push_back(std::move(c));
    }
    std::sort(schema.components.begin(), schema.components.end(),
              [](const SchemaComponent& a, const SchemaComponent& b) { return a.name < b.name; });
    std::string all;
    for (const SchemaComponent& c : schema.components) all += std::format("{}={:016x};", c.name, c.hash);
    schema.hash = hash64(all);
    return schema;
}

std::vector<std::string> schema_differences(const Schema& a, const Schema& b) {
    std::vector<std::string> out;
    for (const SchemaComponent& c : a.components) {
        const SchemaComponent* other = b.find(c.name);
        if (!other || other->hash != c.hash) out.push_back(c.name);
    }
    for (const SchemaComponent& c : b.components)
        if (!a.find(c.name)) out.push_back(c.name);
    std::sort(out.begin(), out.end());
    return out;
}

std::string describe_signature_difference(std::string_view here, std::string_view there) {
    const auto mine = split_signature(here);
    const auto theirs = split_signature(there);
    std::string out;
    auto add = [&](const std::string& text) { out += (out.empty() ? "" : "; ") + text; };
    for (const auto& [name, type] : mine) {
        const auto it = theirs.find(name);
        if (it == theirs.end())
            add(name + " only here");
        else if (it->second != type)
            add(name + " is " + type + " here and " + it->second + " there");
    }
    for (const auto& [name, type] : theirs)
        if (!mine.count(name)) add(name + " only there");
    return out;
}

}  // namespace fa::net
