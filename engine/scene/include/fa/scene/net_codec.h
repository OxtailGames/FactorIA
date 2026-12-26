// The binary form replicated values travel in (docs/design/NETWORK_REPLICATION.md, "Encoding"): bit-packed over
// reflection, bounded, and versioned by a hash of the component schema. Everything that reads is meant for bytes from
// another machine: a BitReader that runs past the end or meets a value outside its limits fails and stays failed.
#pragma once

#include <cstdint>
#include <functional>
#include <set>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/networked.h"

namespace fa::net {

inline constexpr std::size_t kMaxNetString = 4096;   // a string or resource path field
inline constexpr std::size_t kMaxNetArray = 4096;    // elements of an array field
inline constexpr std::size_t kMaxNetJson = 16384;    // bytes of a Json field or a script value
inline constexpr std::size_t kMaxNetEntityId = 128;  // a stable id naming an entity
inline constexpr std::size_t kMaxNetName = 64;       // a component or field name

class BitWriter {
public:
    void bits(std::uint64_t value, int count);  // the low `count` bits (0..64)
    void flag(bool v) { bits(v ? 1u : 0u, 1); }
    void u8(std::uint8_t v) { bits(v, 8); }
    void varuint(std::uint64_t v);
    void varint(std::int64_t v);
    void f32(float v);
    void f64(double v);
    void str(std::string_view s);                                         // length + bytes
    void raw(std::span<const std::uint8_t> bytes, std::size_t bitCount);  // another writer's bits
    void clear() {                                                        // empty again, keeping its memory
        bytes_.clear();
        bits_ = 0;
    }
    std::size_t bit_size() const { return bits_; }
    std::size_t byte_size() const { return bytes_.size(); }
    const std::vector<std::uint8_t>& data() const { return bytes_; }

private:
    std::vector<std::uint8_t> bytes_;
    std::size_t bits_ = 0;
};

class BitReader {
public:
    explicit BitReader(std::span<const std::uint8_t> data) : data_(data) {}
    bool ok() const { return ok_; }
    void fail() { ok_ = false; }
    std::size_t remaining_bits() const { return data_.size() * 8 - pos_; }
    std::uint64_t bits(int width);
    bool flag() { return bits(1) != 0; }
    std::uint8_t u8() { return static_cast<std::uint8_t>(bits(8)); }
    std::uint64_t varuint();
    // A varuint that must not exceed `max` (fails otherwise).
    std::uint64_t count(std::uint64_t max);
    std::int64_t varint();
    float f32();   // fails on NaN and infinity
    double f64();  // the same
    std::string str(std::size_t maxBytes);

private:
    std::span<const std::uint8_t> data_;
    std::size_t pos_ = 0;
    bool ok_ = true;
};

// A reference to an entity on the wire: a net id, or the stable id of a scene entity that is not replicated.
// A decoded position is held to this far from the origin, so that it stays a finite float.
inline constexpr double kMaxNetCoordinate = 1e12;

struct NetRef {
    std::uint32_t netId = 0;
    std::string id;
    bool null() const { return netId == 0 && id.empty(); }
    bool operator==(const NetRef&) const = default;
};

// A decoded value. Which member holds it follows from the field (NetField).
struct NetValue {
    std::vector<double> num;   // Float, Vec2..Rect, ArrayF32, ArrayI32, ArrayU8
    std::int64_t integer = 0;  // Bool, Int, Enum
    std::string text;          // String, Asset
    Json json;                 // Json fields and script fields
    NetRef ref;                // Entity
    std::string refused;       // why the value must not be used (net_field_problem); apply_field then leaves the field
    bool operator==(const NetValue&) const = default;
};

using EntityToRef = std::function<NetRef(Entity)>;
// False: the entity the reference names is not there (yet).
using RefToEntity = std::function<bool(const NetRef&, Entity&)>;

// Why a string that came from another machine cannot name a file of this project: it is absolute (also a UNC path), has a
// drive letter, a URL scheme, a backslash, a ".." segment or a NUL. "" when it can ("" itself names no file, "builtin:..."
// and "target:..." are names of the engine).
std::string net_path_problem(std::string_view value);
// The same for the value of one field of `component` arriving from another machine: Asset and String fields are held to
// it, except the ones that are text for the player (Text.text, a label, a tooltip, keyArgs...). A string inside a Json
// field may be a chat command ("/help"), a web address or any text: only what reads as a file outside the project is
// refused there. `own`: strings the project's own files hold, always accepted. "" when the value can be used, else the
// whole message.
std::string net_field_problem(std::string_view component, const FieldInfo& field, const Json& value,
                              const std::set<std::string>* own = nullptr);

// Appends one reflected field of `component` (not a script field). `offset` is added to a Transform.position (the floating
// origin). False, with `why`, when the value is over a limit; nothing is appended then.
bool encode_field(BitWriter& out, const NetField& field, const void* component, const EntityToRef& refs,
                  const DVec3& offset, std::string* why);
// Appends the value of a script field (null, bool, number, string, or any JSON within kMaxNetJson).
bool encode_script_value(BitWriter& out, const Json& value, float step, std::string* why);
// Reads what encode_field / encode_script_value wrote for this field.
bool decode_value(BitReader& in, const NetField& field, NetValue& out);
// Writes a decoded value into the component. False when it is a reference to an entity `refs` does not know: the field
// keeps what it had.
bool apply_field(const NetField& field, void* component, const NetValue& value, const RefToEntity& refs,
                 const DVec3& offset);
// The value between a and b (t in 0..1): numbers with decimals blend (angles the short way), the rest switch at t = 1.
NetValue blend_values(const NetField& field, const NetValue& a, const NetValue& b, double t);

// The fields of one entity as they travel ahead of its values.
void encode_layout(BitWriter& out, const std::vector<NetField>& fields);
// Resolves the names against this machine's registry; fails on anything it does not have.
bool decode_layout(BitReader& in, std::vector<NetField>& out);

// What two builds must agree on to talk: per component, its serialized fields with their types, enum values and default
// quantization, in name order.
struct SchemaComponent {
    std::string name;
    std::string signature;   // "field:kind,..."; empty when only the hash travelled
    std::uint64_t hash = 0;  // of the signature
};
struct Schema {
    std::vector<SchemaComponent> components;  // sorted by name
    std::uint64_t hash = 0;
    const SchemaComponent* find(std::string_view name) const;
};
Schema build_schema();
// The names of the components that are not the same on both sides (on one only, or with another signature).
std::vector<std::string> schema_differences(const Schema& a, const Schema& b);
// "Health: shield only here; max is int here and float there": for two signatures of one component.
std::string describe_signature_difference(std::string_view here, std::string_view there);

}  // namespace fa::net
