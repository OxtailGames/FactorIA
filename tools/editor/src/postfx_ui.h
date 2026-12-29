// State of the Post-processing section of the Inspector (postfx_panel.cpp). Plain data: the section is built from it and
// from the engine's answers, nothing here is saved with the project.
#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <set>
#include <string>

#include "fa/core/json.h"

namespace fa::editor {

struct PostFxUi {
    std::string camera;  // the Camera entity whose stack is shown; "" = the main camera
    std::string target;  // where an edit goes: "" = the camera's own PostProcess, else the id of a volume entity
    bool compare =
        false;  // A/B: the renderer draws every camera without a stack (Renderer::set_post_bypass); no data changes
    bool keepOthers = false;  // a preset keeps the effects it does not name (postprocess.apply_preset keep)
    Json report;   // postprocess.get {resolved: true} as last built: {id, resolved: {layers, effects, count, ...}}
    Json support;  // render.supports: {backend, backendLabel, features: [...]}; null until asked
    double supportAt = -1e9;     // editor time of that answer: asked again when the section is built 3 s later
    std::string error;           // what the last command said when it failed (shown under the buttons)
    std::string note;            // what the last preset said about effects the renderer does not draw yet
    std::set<std::string> open;  // the effects whose fields are shown ("custom", "custom:<i>": the passes)
    bool bypassSet = false;      // the renderer's bypass was switched on here: off again when the section goes

    bool sectionOpen = false;             // the section itself (folded until asked for: it is long)
    std::optional<std::string> shownFor;  // the entity the section was last built for; "": the level's row
    bool addOpen = false;                 // the list of materials to add is shown
    std::set<std::size_t> materialOpen;   // and those of the passes
    Json read;                            // what the fields were last read from
    std::uint64_t readAt = 1;             // moves when it changed
    std::size_t shown = 0;                // of what the section says: another value builds it again
    std::size_t noteKey = 0;              // of the passes the renderer's verdict was last looked for
};

// The strings of the section.
const Json& postfx_strings();

}  // namespace fa::editor
