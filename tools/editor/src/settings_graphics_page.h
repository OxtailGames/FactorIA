// The Graphics page of the Settings window: the project's graphics preset, upscaler, dynamic resolution, low latency,
// frame generation, ray tracing, path tracer, low resolution and display screen, the keys render.graphicsPreset,
// render.upscaler, render.dynamicResolution, render.latency, render.frameGeneration, render.rayTracing,
// render.pathTracer, render.lowRes and render.screen of factoria.json. It edits a working copy: Save writes only those
// keys (fa/tooling/graphics_settings.h, checked by the engine's own parsers), Revert reads the file again.
//
// A new setting of the file is a row in settings_catalog.cpp and a few lines of declare_graphics_page.
#pragma once

#include <functional>
#include <string>

#include "fa/core/json.h"
#include "fa/tooling/graphics_settings.h"
#include "settings_window.h"

namespace fa::editor {

// The sentences under the settings that say what a choice does on this machine.
struct GraphicsPageLines {
    toolui::Text latency, rayTracing, cannotShow, screenNote;
    std::string frameGen, frameGenHint, frameGenState, presetNote;  // the engine's own words, as the commands say them
};

struct GraphicsPage {
    GraphicsSettings& work;
    const GraphicsSettings& saved;
    const Json& support;  // Renderer::supports_report()
    const std::string& loadError;
    const std::string& message;  // why the last save failed
    GraphicsPageLines& lines;
    Json frameGenReadout;  // Engine::profile_frame_generation()
    // What a command says of a field of its arguments, "" when it says nothing.
    std::function<std::string(const char* command, const char* key)> commandDoc;
    bool project = false;  // one is open
    bool playing = false;
    bool save = false, revert = false;  // what was pressed
};

void declare_graphics_page(SettingsForm& form, GraphicsPage& page);
void declare_graphics_footer(SettingsForm& form, GraphicsPage& page);

}  // namespace fa::editor
