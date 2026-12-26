// A timeline on the canvas (docs/design/TOOLUI_CANVAS.md): a ruler with a playhead and markers, a column of names and one
// row per track with its clips and events. What an animation, a cutscene, a sound or a piece of music is edited on. The
// document is the host's: the widget reads it through TimelineModel and reports what was done to it.
#pragma once

#include <cstddef>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/canvas.h"

namespace fa::toolui {

inline constexpr std::size_t kMaxTimelineTracks = 4000;
inline constexpr std::size_t kMaxTimelineClips = kMaxCanvasItems;  // of all the tracks together
inline constexpr std::size_t kMaxTimelineMarkers = 4000;
inline constexpr double kTimelineRow = 24.0;  // logical units: a track
inline constexpr float kTimelineRuler = 24.0f;

struct TimelineTrack {
    std::string key, name;
};

struct TimelineClip {
    std::string key, name;  // the key is unique in the whole timeline
    double start = 0.0;     // seconds
    double length = 0.0;    // 0: a moment (a key, an event), drawn as a dot
    bool movable = true;
    bool trimmable = true;  // its ends can be dragged
};

struct TimelineMarker {
    std::string name;
    double time = 0.0;
};

class TimelineModel : public ModelLife {
public:
    virtual ~TimelineModel() = default;
    virtual std::size_t track_count() const = 0;
    virtual TimelineTrack track(std::size_t i) const = 0;
    virtual std::size_t clip_count(std::size_t track) const = 0;
    virtual TimelineClip clip(std::size_t track, std::size_t k) const = 0;  // in any order
    virtual std::size_t marker_count() const { return 0; }
    virtual TimelineMarker marker(std::size_t) const { return {}; }
    virtual double duration() const = 0;  // seconds; what is past it is shaded
    // Changes whenever anything above does: the widget reads the timeline again only then.
    virtual std::uint64_t revision() const = 0;
    // Why the clip cannot go to that track (a sound on a property track), or nothing when it can.
    virtual std::optional<Text> refuses(std::string_view /*clip*/, std::string_view /*track*/) const {
        return std::nullopt;
    }
};

// A timeline held in vectors. Call changed() after touching them.
class VectorTimelineModel : public TimelineModel {
public:
    struct Track {
        std::string key, name;
        std::vector<TimelineClip> clips;
    };
    std::vector<Track> tracks;
    std::vector<TimelineMarker> markers;
    double seconds = 10.0;
    void changed() { ++revision_; }
    std::size_t track_count() const override { return tracks.size(); }
    TimelineTrack track(std::size_t i) const override { return {tracks[i].key, tracks[i].name}; }
    std::size_t clip_count(std::size_t track) const override { return tracks[track].clips.size(); }
    TimelineClip clip(std::size_t track, std::size_t k) const override { return tracks[track].clips[k]; }
    std::size_t marker_count() const override { return markers.size(); }
    TimelineMarker marker(std::size_t i) const override { return markers[i]; }
    double duration() const override { return seconds; }
    std::uint64_t revision() const override { return revision_; }

private:
    std::uint64_t revision_ = 1;
};

struct TimelineDrop {
    DragData data;
    double time = 0.0;
    std::string track;
};

struct TimelineViewProps {
    Text name;
    const TimelineModel* model = nullptr;
    // x is seconds and zoomX logical units per second; y is the scroll of the tracks. Null: the widget keeps it, and
    // shows the whole duration at first.
    CanvasView* view = nullptr;
    Selection* selection = nullptr;  // of clip keys; null: the widget keeps it
    double playhead = 0.0;           // seconds
    double fps = 0.0;                // over 0: times land on frames of this many a second
    bool snap = true;                // to the ends of other clips, markers and the playhead (Alt: not while moving)
    float names = 140.0f;            // logical width of the column of names
    // The widgets of the name cell of a track (it draws the name too); without it, the name. Only of the rows on screen.
    std::function<void(Ui&, std::string_view track)> header;
    std::function<DropVerdict(const DragData&, double time, std::string_view track)> accept;
    Text placeholder;  // shown while there are no tracks
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

// Clips moved in time and by whole tracks. Reported once, when they are let go (the widget shows them on their way).
struct TimelineMove {
    std::vector<std::string> keys;
    double seconds = 0.0;
    int tracks = 0;  // down
};

struct TimelineTrim {
    std::string key;
    double start = 0.0, length = 0.0;  // what the clip has now; reported once, when it is let go
};

struct TimelineViewResult : WidgetResult {  // `changed`: what is selected is another set
    std::optional<double> seek;             // the playhead was put here (reported while it is dragged)
    bool scrubbing = false;                 // the ruler is held
    std::optional<TimelineMove> move;
    std::optional<TimelineTrim> trim;
    std::string refused;              // why the clips let go did not move, in the language in use
    std::vector<std::string> remove;  // Delete was pressed: the selected clips
    std::optional<std::string> activated;
    std::optional<CanvasContext> context;  // key: a clip or empty; at.x: seconds
    std::string contextTrack;              // and the track the menu is over, if one
    std::optional<double> doubleClicked;   // on an empty place of a track, at this time
    std::string doubleClickedTrack;
    std::optional<TimelineDrop> dropped;
    bool playPause = false;  // Space was pressed and let go on the timeline
    bool viewChanged = false;
    std::size_t visible = 0;  // the clips this build drew
};

// The pointer: the ruler moves the playhead; a clip is selected and dragged, by an end it is trimmed; an empty place
// boxes; the wheel scrolls the tracks, with Mod or a pinch it zooms the time. The keyboard: the canvas's (the arrows move
// the selected clips by a frame and by a track), Space plays or stops, comma and period move the playhead by a frame,
// Home and End take it to the start and the end.
TimelineViewResult timeline_view(Ui& ui, std::string_view key, const TimelineViewProps& props);

}  // namespace fa::toolui
