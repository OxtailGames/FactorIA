// Private: builds the PhysicsStateHash (fa/physics/snapshot.h) part by part. Values go in member by member, floats by
// their bits, so no padding and no address is ever hashed.
#pragma once

#include <cstddef>
#include <cstdint>
#include <cstring>
#include <string>
#include <string_view>
#include <type_traits>
#include <utility>

#include "fa/core/math.h"
#include "fa/physics/snapshot.h"
#include "fa/scene/world.h"

namespace fa::detail {

class StateHasher {
public:
    explicit StateHasher(PhysicsStateHash& out) : out_(out) {}

    // Starts the part `name`; what is added from here goes into it.
    void part(std::string name) {
        close();
        name_ = std::move(name);
        h_ = kSeed;
        open_ = true;
    }
    void finish() {
        close();
        std::uint64_t total = kSeed;
        for (const auto& [name, value] : out_.parts) total = mix(text(total, name), value);
        out_.total = total;
    }

    template <class T>
        requires std::is_integral_v<T> || std::is_enum_v<T>
    void add(T v) {
        h_ = mix(h_, static_cast<std::uint64_t>(v));
    }
    void add(float v) {
        std::uint32_t bits = 0;
        std::memcpy(&bits, &v, sizeof bits);
        h_ = mix(h_, bits);
    }
    void add(Vec2 v) { add(v.x), add(v.y); }
    void add(Vec3 v) { add(v.x), add(v.y), add(v.z); }
    void add(const Quat& q) { add(q.x), add(q.y), add(q.z), add(q.w); }
    void add(Entity e) { add(e.bits()); }
    void add(std::string_view s) { h_ = text(h_, s); }
    void add(const std::string& s) { add(std::string_view(s)); }
    template <class A, class B, class... Rest>
    void add(const A& a, const B& b, const Rest&... rest) {
        add(a);
        add(b);
        (add(rest), ...);
    }

private:
    static constexpr std::uint64_t kSeed = 1469598103934665603ull;
    static std::uint64_t mix(std::uint64_t h, std::uint64_t v) {
        h = (h ^ v) * 1099511628211ull;
        return h ^ (h >> 32);
    }
    static std::uint64_t text(std::uint64_t h, std::string_view s) {
        h = mix(h, s.size());
        for (const char c : s) h = mix(h, static_cast<unsigned char>(c));
        return h;
    }
    void close() {
        if (open_) out_.parts.emplace_back(std::move(name_), h_);
        open_ = false;
    }

    PhysicsStateHash& out_;
    std::string name_;
    std::uint64_t h_ = 0;
    bool open_ = false;
};

}  // namespace fa::detail
