// A bounds-checked little-endian reader for the MikuMikuDance formats (.pmx, .pmd, .vmd). Reading past the end fails for
// good (ok() is false and every further read gives zero), so a parser checks once per record. Tooling only.
#pragma once

#include <array>
#include <bit>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>

#include "fa/core/math.h"

namespace fa::mmd {

// No coordinate, weight or time of a model is near this; a larger or non-finite number is damage and reads as 0.
inline constexpr float kMaxNumber = 1.0e7f;

class Reader {
public:
    explicit Reader(std::span<const std::uint8_t> data) : data_(data) {}

    bool ok() const { return ok_; }
    std::size_t pos() const { return pos_; }
    std::size_t remaining() const { return data_.size() - pos_; }
    void fail() { ok_ = false; }
    std::size_t badNumbers = 0;  // floats that were not finite or out of range

    // The next `n` bytes, or nothing (and failed) when they are not there.
    std::string_view bytes(std::size_t n) {
        if (!ok_ || n > remaining()) {
            ok_ = false;
            return {};
        }
        const std::string_view out(reinterpret_cast<const char*>(data_.data()) + pos_, n);
        pos_ += n;
        return out;
    }
    std::uint32_t unsigned_of(std::size_t n) {
        const std::string_view b = bytes(n);
        std::uint32_t v = 0;
        for (std::size_t i = 0; i < b.size(); ++i) v |= std::uint32_t(std::uint8_t(b[i])) << (8 * i);
        return v;
    }
    std::uint8_t u8() { return std::uint8_t(unsigned_of(1)); }
    std::uint16_t u16() { return std::uint16_t(unsigned_of(2)); }
    std::uint32_t u32() { return unsigned_of(4); }
    std::int32_t i32() { return std::bit_cast<std::int32_t>(unsigned_of(4)); }
    float f32() {
        const float v = std::bit_cast<float>(unsigned_of(4));
        if (std::isfinite(v) && std::abs(v) <= kMaxNumber) return v;
        ++badNumbers;
        return 0.0f;
    }
    Vec3 vec3() {
        const float x = f32();
        const float y = f32();
        const float z = f32();
        return {x, y, z};
    }
    std::array<float, 4> four() {
        std::array<float, 4> out{};
        for (float& v : out) v = f32();
        return out;
    }
    // A signed index of 1, 2 or 4 bytes; -1 = none.
    int index(int size) {
        const std::uint32_t v = unsigned_of(std::size_t(size));
        if (size == 1) return std::bit_cast<std::int8_t>(std::uint8_t(v));
        if (size == 2) return std::bit_cast<std::int16_t>(std::uint16_t(v));
        return std::bit_cast<std::int32_t>(v);
    }
    // A count read from the file is believed only when that many records of at least `minBytes` are still there: said
    // before anything is allocated for them.
    bool fits(std::uint64_t count, std::uint64_t minBytes) {
        if (!ok_ || (minBytes != 0 && count > remaining() / minBytes)) ok_ = false;
        return ok_;
    }

private:
    std::span<const std::uint8_t> data_;
    std::size_t pos_ = 0;
    bool ok_ = true;
};

}  // namespace fa::mmd
