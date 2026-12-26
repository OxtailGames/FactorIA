// The state of the Timeline panel (timeline_panel.cpp): the document being edited, the playhead and the view, what is selected and
// dragged, and the values the scrub preview wrote into the scene (so it can put them back). The rules of the document are in
// fa/scene/timeline.h; every edit goes through the timeline.* commands. It lives inside the Editor.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <set>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/reflect.h"
#include "fa/scene/timeline.h"

namespace fa::editor {

struct TimelineUi {
    // ---- what the panel edits
    std::string path;  // project path of the *.timeline.json ("" = none)
    bool pinned =
        false;  // opened by hand (New, the file list, the Project panel): the selection no longer picks the file
    std::shared_ptr<const TimelineDoc> doc;
    Json raw;            // the file as written (the inspector shows and edits the keys of an item as they are in it)
    bool reload = true;  // read the file again (after an edit, an undo, a file change)
    double checkedAt = -100.0;  // Editor time of the last look at the file on disk
    std::uint64_t seen = 0;
    std::string error;          // the last problem, shown under the toolbar
    std::string
        seenSelection;  // the entity selected when the panel last chose its file (a new selection may pick another)
    Json lastResult;    // the result of the last command timeline_edit ran
    // ---- transport (the preview advances the playhead; nothing runs in the engine)
    double playhead = 0.0;
    bool playing = false;
    bool preview = false;  // the user scrubbed or played: the scene is posed and the overlay is drawn (Stop clears it)
    bool loopPreview = true;  // the preview loops when no Timeline component plays this file (else Timeline.loop says)
    int fps = 30;
    bool snap = true;
    // ---- view
    float pps = 80.0f;     // pixels per second
    double viewStart = 0;  // seconds at the left edge of the time area
    bool fitNext = true;
    // ---- layout of the last frame (the autotest clicks by these)
    float timeX0 = 0, timeX1 = 0;
    float rulerY = 0, rowsY0 = 0;
    // ---- selection: one track; its keys by time (microseconds), or one item
    int track = -1;
    std::set<long long> keys;
    int item = -1;
    // ---- a drag in the time area
    enum class Drag { None, Scrub, Keys, Item, ItemEnd, Pan } drag = Drag::None;
    double dragPressT = 0, dragAnchor = 0, dragOffset = 0;
    float dragStartX = 0, dragStartY = 0;
    bool dragMoved = false;
    int dragTrack = -1, dragItem = -1;
    // ---- popups
    std::string newName = "trailer";
    float newDuration = 10.0f;
    int addKind = 0;  // TimelineTrackKind of the track to add
    std::string addName, addEntity, addComponent = "Transform", addField = "position";
    std::string addText;           // the item's file / clip / event / command that the Add item popup asks for
    std::string editId, editText;  // the inspector field being edited (committed when it loses the focus)
    std::array<float, 4> editF{};
    bool durActive = false;  // the Duration box is being dragged
    float durEdit = 0.0f;
    bool focusInspector = false;    // a Check issue was clicked: show the Inspector tab
    bool focusCheck = false;        // the Check button was pressed: show the Check tab
    int ctxTrack = -1, ctxHit = 0;  // the row the context menu was opened on
    // ---- the values the preview wrote into the scene
    struct Saved {
        std::string entityId, component, spelled;
        const TypeInfo* type = nullptr;
        const FieldInfo* info = nullptr;
        bool stepped = false;
        int channel = -1, channels = 1;
        std::array<float, 4> rest{};
        Json restJson;
    };
    bool posed = false;
    bool dirtyPose = true;              // the playhead or the document changed: pose again
    std::uint64_t posedGeneration = 0;  // World::scene_generation() when it posed: a reload makes the pose moot
    std::vector<Saved> saved;
    // ---- Check
    struct Issue {
        bool error = true;
        std::string pointer, message, fix;
        int track = -1, item = -1, key = -1;  // what the pointer names (-1: not there)
    };
    std::vector<Issue> issues;
    bool checked = false;
    std::string checkNote;  // what Check could not do (entities need a scene), or that the file is fine
    // ---- the sound of the preview (Play only: a scrub or a stop is silent). Sounds and music go through the engine's mixer;
    // events, commands and animation items are not played.
    struct Audio {
        bool running = false;  // a Play step ran and nothing stopped it since: the next step starts after the playhead
        std::vector<std::uint32_t> voices;  // the sounds started (Audio::VoiceId), stopped with the preview
        std::string musicFile;              // the music file the preview started ("" = none)
        int musicTrack = -1, musicItem = -1;
        float musicGain = -1.0f;
        std::string note;  // what the preview could not play (a missing file, a song), shown under the toolbar
    } audio;
    // ---- counters the autotest reads
    int overlayCards = 0, overlayFades = 0;  // what the viewport overlay drew in the last frame
    int posedFields = 0;                     // fields the last pose wrote
    int soundFires = 0;                      // sound items the preview started (or tried to) since the panel was reset
    int musicStarts = 0;                     // music files the preview started (or tried to)
};

}  // namespace fa::editor
