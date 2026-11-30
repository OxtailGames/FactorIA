// The input reports of HID gamepads (fa/platform/gamepad_hid_drivers.h): DualShock 4, DualSense (USB and Bluetooth) and
// Switch Pro. The bytes come from the device, which may be a clone, broken or hostile; a report that is too short, has the
// wrong id or a bad CRC is refused, never read past its end. The firmware report reader is covered too.
#include <cstddef>
#include <cstdint>
#include <span>

#include "fa/platform/gamepad_hid.h"
#include "fa/platform/gamepad_hid_drivers.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    using namespace fa;
    const std::span<const std::uint8_t> report(data, size);
    GamepadState state;
    (void)decode_ds4_report(report, state);
    (void)decode_dualsense_report(report, HidTransport::Usb, state);
    (void)decode_dualsense_report(report, HidTransport::Bluetooth, state);
    (void)decode_switch_pro_report(report, state);
    (void)dualsense_update_version(report);
    (void)fit_hid_output_report(report, size ? data[0] % 90 : 0);
    for (const float a : state.axes) {
        if (!(a >= -1.01f && a <= 1.01f)) fuzz::fail("a decoded axis is outside -1..1");
    }
    return 0;
}
