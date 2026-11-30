// Gamepad mappings (fa/platform/gamepad_mapping.h): a line of SDL_GAMECONTROLLERCONFIG or gamecontrollerdb.txt, the many-line
// parser, the indexed database and a mapper fed with the events the input describes. The text is whatever a player drops
// next to the game.
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/platform/gamepad_mapping.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    using namespace fa;
    const std::string_view text = fuzz::as_text(data, size);

    auto one = parse_gamepad_mapping(text);
    if (one) {
        GamepadMapper mapper(*one);
        // Raw events from the bytes: the mapping can name any raw index, in range or not.
        for (std::size_t i = 0; i + 1 < size && i < 64; i += 2) {
            const int raw = int(data[i] % 80) - 2;
            switch (data[i + 1] % 4) {
                case 0: mapper.set_button(raw, (data[i + 1] & 4) != 0); break;
                case 1: mapper.set_axis(raw, float(int(data[i + 1]) - 128) / 127.0f); break;
                case 2: mapper.set_hat(raw % 6, data[i + 1] >> 2); break;
                default:
                    mapper.set_hat_axis(raw % 6, (data[i + 1] & 4) != 0, float(int(data[i + 1]) - 128) / 64.0f);
                    break;
            }
        }
        (void)mapper.state();
    }

    const GamepadMappingSet set = parse_gamepad_mappings(text, "fuzz", "Linux");
    (void)parse_gamepad_mappings(text, "fuzz", "Windows");
    for (const auto& m : set.mappings) {
        GamepadMapper mapper(m);
        mapper.set_button(0, true);
        mapper.set_axis(1, 0.5f);
        (void)mapper.state();
    }

    GamepadMappingDb db;
    db.add_text(text, "fuzz");
    GamepadIdentity id;
    if (size >= 8) {
        id.bus = std::uint16_t(data[0] | (data[1] << 8));
        id.vendor = std::uint16_t(data[2] | (data[3] << 8));
        id.product = std::uint16_t(data[4] | (data[5] << 8));
        id.version = std::uint16_t(data[6] | (data[7] << 8));
    }
    std::vector<std::string> problems;
    (void)db.find(id, &problems);
    (void)select_gamepad_mapping(set.mappings, set.mappings, id, &problems);
    return 0;
}
