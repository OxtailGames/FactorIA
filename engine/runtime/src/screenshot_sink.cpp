#include "fa/runtime/screenshot_sink.h"

namespace fa {

namespace {
thread_local std::vector<std::uint8_t>* t_sink = nullptr;
}  // namespace

ScreenshotSink::ScreenshotSink(std::vector<std::uint8_t>& png) : previous_(t_sink) { t_sink = &png; }

ScreenshotSink::~ScreenshotSink() { t_sink = previous_; }

std::vector<std::uint8_t>* screenshot_sink() { return t_sink; }

}  // namespace fa
