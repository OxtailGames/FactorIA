// The .vmd reader. A header, the name of the model the motion was made on, then lists that each start with their count;
// a file may end after any of them. Every count is checked against the bytes left before anything is stored.
#include <algorithm>
#include <format>

#include "mmd_model.h"  // clean_name
#include "mmd_reader.h"
#include "mmd_vmd.h"
#include "sjis.h"

namespace fa::mmd {

namespace {

constexpr std::size_t kNameBytes = 15;

VmdName read_name(Reader& r, std::size_t size, std::size_t& replaced) {
    std::string_view field = r.bytes(size);
    const std::size_t end = field.find('\0');
    VmdName out;
    out.cut = end == std::string_view::npos;
    if (!out.cut) field = field.substr(0, end);
    // A full field may end in the first half of a two byte character.
    std::size_t i = 0;
    while (i < field.size()) {
        const auto b = std::uint8_t(field[i]);
        const std::size_t n = (b >= 0x81 && b <= 0x9F) || (b >= 0xE0 && b <= 0xFC) ? 2u : 1u;
        if (i + n > field.size()) break;
        i += n;
    }
    if (out.cut) field = field.substr(0, i);
    out.text = decode_cp932(field, replaced);
    return out;
}

// Sorts by frame and keeps the last key of the file for a frame.
template <class Key>
void order_keys(std::vector<Key>& keys) {
    std::stable_sort(keys.begin(), keys.end(), [](const Key& a, const Key& b) { return a.frame < b.frame; });
    std::size_t out = 0;
    for (std::size_t i = 0; i < keys.size(); ++i) {
        if (i + 1 < keys.size() && keys[i + 1].frame == keys[i].frame) continue;
        keys[out++] = keys[i];
    }
    keys.resize(out);
}

}  // namespace

Result<Motion> read_vmd(std::span<const std::uint8_t> bytes, std::string_view file, const ImportLimits& limits) {
    if (auto fit = check_import_limit(limits, ImportLimit::FileBytes, bytes.size(), std::string(file)); !fit.ok())
        return fit.error();
    Reader r(bytes);
    const std::string_view header = r.bytes(30);
    const bool current = header.starts_with("Vocaloid Motion Data 0002");
    if (!current && !header.starts_with("Vocaloid Motion Data file"))
        return make_error(
            std::format("{}: not a MikuMikuDance motion: it does not start with \"Vocaloid Motion Data\".", file),
            "Give the .vmd file the program saves. A .vpd holds one pose and is not read.");
    const auto damaged = [&](std::string_view what) {
        return make_error(
            std::format("{}: the file ends inside {} (byte {} of {}).", file, what, r.pos(), bytes.size()),
            "The file is damaged or cut short: save the motion again.");
    };
    Motion m;
    m.modelName = clean_name(read_name(r, current ? 20 : 10, m.replacedText).text);
    if (!r.ok()) return damaged("its header");

    // The count of the next list, 0 when the file ends here. `size` is the bytes of one record.
    bool short_list = false;
    const auto list = [&](std::size_t size) -> std::uint32_t {
        if (r.remaining() == 0) return 0;
        const std::uint32_t n = r.u32();
        if (!r.fits(n, size)) {
            short_list = true;
            return 0;
        }
        return n;
    };

    const std::uint32_t boneKeys = list(111);
    for (std::uint32_t i = 0; i < boneKeys && r.ok(); ++i) {
        const VmdName name = read_name(r, kNameBytes, m.replacedText);
        VmdBoneKey k;
        k.frame = r.u32();
        k.translation = r.vec3();
        const auto q = r.four();
        k.rotation = Quat{q[0], q[1], q[2], q[3]};
        k.rotation = dot(k.rotation, k.rotation) > 1e-8f ? normalize(k.rotation) : Quat{};
        const std::string_view curve = r.bytes(64);
        if (!r.ok()) break;
        // Four rows of 16 bytes, each the one before shifted by a byte; the first holds the four curves side by side.
        // The program writes its physics switch over bytes 2 and 3 of the first row, so every curve is read from the row
        // of its own axis, where it sits at the start of each group of four.
        for (std::size_t axis = 0; axis < 4; ++axis)
            for (std::size_t c = 0; c < 4; ++c)
                k.curve[axis][c] = std::min<std::uint8_t>(std::uint8_t(curve[axis * 16 + c * 4]), 127);
        if (k.frame > kMaxMotionFrames) {
            ++m.lateKeys;
            continue;
        }
        m.bones[name].push_back(k);
    }
    if (short_list || !r.ok()) return damaged("the bone keys");

    const std::uint32_t morphKeys = list(23);
    for (std::uint32_t i = 0; i < morphKeys && r.ok(); ++i) {
        const VmdName name = read_name(r, kNameBytes, m.replacedText);
        VmdMorphKey k;
        k.frame = r.u32();
        k.weight = clamp(r.f32(), -10.0f, 10.0f);
        if (!r.ok()) break;
        if (k.frame > kMaxMotionFrames) {
            ++m.lateKeys;
            continue;
        }
        m.morphs[name].push_back(k);
    }
    if (short_list || !r.ok()) return damaged("the morph keys");

    const std::uint32_t cameraKeys = list(61);
    for (std::uint32_t i = 0; i < cameraKeys && r.ok(); ++i) {
        VmdCameraKey k;
        k.frame = r.u32();
        k.distance = r.f32();
        k.center = r.vec3();
        k.rotation = r.vec3();
        const std::string_view curve = r.bytes(24);
        const std::uint32_t fov = r.u32();
        k.perspective = r.u8() == 0;
        if (!r.ok()) break;
        for (std::size_t axis = 0; axis < 6; ++axis)
            for (std::size_t c = 0; c < 4; ++c)
                k.curve[axis][c] = std::min<std::uint8_t>(std::uint8_t(curve[axis * 4 + c]), 127);
        k.fov = float(std::clamp<std::uint32_t>(fov, 1u, 170u));
        if (k.frame > kMaxMotionFrames) {
            ++m.lateKeys;
            continue;
        }
        m.camera.push_back(k);
    }
    if (short_list || !r.ok()) return damaged("the camera keys");

    m.lightKeys = list(28);
    r.bytes(m.lightKeys * 28);
    if (short_list || !r.ok()) return damaged("the light keys");
    m.shadowKeys = list(9);
    r.bytes(m.shadowKeys * 9);
    if (short_list || !r.ok()) return damaged("the self shadow keys");

    const std::uint32_t ikKeys = list(9);
    for (std::uint32_t i = 0; i < ikKeys && r.ok(); ++i) {
        const std::uint32_t frame = r.u32();
        r.u8();  // whether the model is shown
        const std::uint32_t count = r.u32();
        if (!r.fits(count, 21)) break;
        std::vector<std::pair<VmdName, bool>> switches;
        for (std::uint32_t k = 0; k < count && r.ok(); ++k) {
            VmdName name = read_name(r, 20, m.replacedText);
            const bool on = r.u8() != 0;
            switches.push_back({std::move(name), on});
        }
        if (r.ok() && frame <= kMaxMotionFrames) m.ik.push_back({frame, std::move(switches)});
    }
    if (short_list || !r.ok()) return damaged("the IK switches");

    for (auto& [name, keys] : m.bones) order_keys(keys);
    for (auto& [name, keys] : m.morphs) order_keys(keys);
    order_keys(m.camera);
    std::stable_sort(m.ik.begin(), m.ik.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    m.badNumbers = r.badNumbers;
    return m;
}

}  // namespace fa::mmd
