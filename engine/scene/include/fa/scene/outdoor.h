// The authored base of the outdoor values a system drives (M109): SceneSettings fields and the colour and intensity of the sun and
// moon Lights. Several systems write the same fields in one frame, in this order: base -> TimeOfDay -> Weather -> write. A system
// that overwrites a field the author (or a script, or the editor) also edits must not lose the author's value, so each field keeps
//   - its BASE: the value the author chose, and
//   - what the system WROTE last frame.
// When the value in the world differs from what was written, somebody else changed it since: that value is the new base. Anything
// that equals what was written is the system's own output and is not mistaken for an authored value. The comparison is exact (the
// system writes the very floats it compares with), so no tolerance can hide a real edit.
// Plain data, no world access and no clock: a pure helper the TimeOfDay system uses today and the Weather system layers on later.
#pragma once

#include <cstring>
#include <map>
#include <string>

namespace fa {

// One driven field of up to 4 floats (a scalar, a Vec3 or a colour).
struct OutdoorSlot {
    float base[4] = {0, 0, 0, 0};
    float written[4] = {0, 0, 0, 0};
    bool known = false;   // base and written hold something
    bool driven = false;  // the system has written this field (wrote() was called): it is the system's until released

    // The base for this frame, given the value `current` the world holds now (`n` floats, 1..4): the first time, or when it is not
    // what was written last, `current` becomes the base.
    const float* adopt(const float* current, int n) {
        if (!known || std::memcmp(current, written, sizeof(float) * std::size_t(n)) != 0) {
            std::memcpy(base, current, sizeof(float) * std::size_t(n));
            known = true;
        }
        return base;
    }
    // Remembers what the system is about to write (call it with the value you store in the world).
    void wrote(const float* value, int n) {
        std::memcpy(written, value, sizeof(float) * std::size_t(n));
        driven = true;
    }
};

// The slots of one driving system, by field name ("sunIntensity", "ambientLight", ...).
struct OutdoorState {
    std::map<std::string, OutdoorSlot> slots;

    OutdoorSlot& slot(const std::string& name) { return slots[name]; }
    bool empty() const { return slots.empty(); }
    void clear() { slots.clear(); }
};

}  // namespace fa
