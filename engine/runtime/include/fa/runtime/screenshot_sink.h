// Where game.screenshot puts its picture instead of a file: a development player that answers the computer writes
// nothing on the device (docs/LIVE_EDITS.md, "Commands on a device").
#pragma once

#include <cstdint>
#include <vector>

namespace fa {

// While one is alive on this thread, game.screenshot hands its PNG to `png` and writes no file, so the paths in its
// result name nothing.
class ScreenshotSink {
public:
    explicit ScreenshotSink(std::vector<std::uint8_t>& png);
    ~ScreenshotSink();
    ScreenshotSink(const ScreenshotSink&) = delete;
    ScreenshotSink& operator=(const ScreenshotSink&) = delete;

private:
    std::vector<std::uint8_t>* previous_;
};

// The vector of the innermost ScreenshotSink of this thread, null outside any.
std::vector<std::uint8_t>* screenshot_sink();

}  // namespace fa
