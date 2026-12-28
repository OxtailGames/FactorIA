// The Music panel on the editor's own toolkit (docs/editor/EDITOR_PANELS.md, "Music panel"): piano roll, drum grid,
// arrangement, mixer and transport of a *.song.json. It knows the song (music_model.h) and its player
// (music_preview.h) and nothing of the editor: what the editor does for it comes through MusicHost.
#pragma once

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/audio/audio_doc.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/timeline.h"
#include "music_model.h"
#include "music_preview.h"

namespace fa::editor {

// What the panel asks of the editor.
Json music_panel_strings();  // the texts of the panel (music_strings.cpp)

struct MusicHost {
    MusicModel* model = nullptr;
    MusicPreview* preview = nullptr;
    bool canEdit = true;  // false while the game runs
    const std::vector<std::string>* files = nullptr;
    std::uint64_t filesRevision = 0;  // another number: `files` changed
    std::function<void(const std::string&)> open;
    std::function<void(const std::string&, int level)> notify;  // 0: done, 1: warning, 2: error
    std::function<void()> save;
    std::function<void(const MusicEditOutcome&)> edited;
};

// The notes of one pattern sorted by when they start, with the furthest end of every run of kChunk of them: what is in
// sight or under the pointer is found without reading the others.
class NoteIndex {
public:
    static constexpr std::size_t kChunk = 128;

    void set(std::vector<SongRollNote> notes);
    const std::vector<SongRollNote>& notes() const { return notes_; }

    // Calls fn(index) for every note that overlaps the ticks [from, to], in order of start. The number of notes looked
    // at: what it costs.
    template <class Fn>
    std::size_t visit(double from, double to, Fn&& fn) const {
        std::size_t read = 0;
        const auto first = std::lower_bound(reach_.begin(), reach_.end(), from,
                                            [](std::int64_t end, double t) { return double(end) < t; });
        for (std::size_t c = static_cast<std::size_t>(first - reach_.begin()); c < ends_.size(); ++c) {
            const std::size_t begin = c * kChunk, end = std::min(notes_.size(), begin + kChunk);
            if (double(notes_[begin].tick) > to) break;
            if (double(ends_[c]) < from) continue;
            for (std::size_t i = begin; i < end; ++i) {
                const SongRollNote& n = notes_[i];
                if (double(n.tick) > to) break;
                ++read;
                if (double(n.tick + n.duration) >= from) fn(i);
            }
        }
        return read;
    }

private:
    std::vector<SongRollNote> notes_;
    std::vector<std::int64_t> ends_;   // the furthest end in each chunk
    std::vector<std::int64_t> reach_;  // and in that chunk or any before it (it only grows: searched in halves)
};

class MusicPanel {
public:
    enum class Tab { Roll, Drums, Arrangement, Mixer };

    MusicPanel();
    ~MusicPanel();
    MusicPanel(const MusicPanel&) = delete;
    MusicPanel& operator=(const MusicPanel&) = delete;

    void declare(toolui::Ui& ui, const MusicHost& host);
    // Once a frame whether the panel is in sight or not: renders are collected and the player is fed. The seconds until
    // it has to be called again: 0 is every frame, below 0 none.
    double idle(const MusicHost& host, double now);
    // Another song (or the same one anew): what is shown and selected starts over.
    void opened(const std::string& openError);
    void play(const MusicHost& host, int section, bool loop);  // section < 0: from the start
    void toggle_play(const MusicHost& host);
    void stop(const MusicHost& host);
    // Nothing is being dragged: the file may be read again.
    bool quiet() const;

    bool overwrite_baked() const { return overwrite_; }  // the box "Replace foreign file"
    bool focused() const { return focused_; }            // the keyboard is in the panel
    void focus() { wantsFocus_ = true; }

    // What the autotest and the tests look at.
    Tab tab() const { return tab_; }
    void show_tab(Tab t) { tab_ = t; }
    const std::string& track() const { return track_; }
    const std::string& pattern() const { return pattern_; }
    const std::string& drum_track() const { return drumTrack_; }
    const std::string& drum_pattern() const { return drumPattern_; }
    const std::vector<std::string>& drum_lanes() const { return lanes_; }  // as the grid shows them
    int pitch_top() const;                                                 // the highest row in sight
    int section() const { return section_; }
    void select_section(int section) { section_ = section; }
    bool loop_section() const { return loop_; }
    bool pending() const { return pendingSection_ != -2; }
    const NoteIndex& roll() const { return roll_; }
    std::size_t selected_count() const { return selectedCount_; }
    int notes_drawn() const { return notesDrawn_; }            // by the last roll drawn
    std::size_t notes_read() const { return notesRead_; }      // looked at to draw it
    std::size_t pointer_read() const { return pointerRead_; }  // looked at for the last press
    int rolls_drawn() const { return rollsDrawn_; }
    const std::vector<float>& levels() const { return levels_; }  // the meters: each stem and, last, the mix
    int grids_drawn() const { return gridsDrawn_; }
    const std::string& roll_id() const { return rollId_; }
    const std::string& grid_id() const { return gridId_; }
    double cursor_tick() const { return cursorTick_; }
    // Where the start of a note's row is, and the middle of a drum cell, in the window's pixels.
    std::optional<Vec2> note_px(const toolui::Ui& ui, double tick, int pitch) const;
    std::optional<Vec2> velocity_px(const toolui::Ui& ui, double tick, int velocity) const;
    std::optional<Vec2> drum_px(const toolui::Ui& ui, const std::string& lane, int step) const;
    // The controls of the last build by the autotest's names, and the drop-down lists whose options are named
    // "<prefix><option>" once open.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    const std::vector<std::pair<std::string, std::string>>& lists() const { return lists_; }

private:
    enum class Drag { None, Draw, Move, Resize, Velocity };
    struct RollTool : toolui::CanvasTool {
        MusicPanel* panel = nullptr;
        bool press(toolui::CanvasPoint at, std::uint8_t modifiers, int presses) override;
        void drag(toolui::CanvasPoint at, bool ended, bool cancelled) override;
        bool key(const toolui::FieldInput& input) override;
        bool space(const toolui::FieldInput& input);
        bool wants_escape() const override { return panel->drag_ != Drag::None; }
        std::uint64_t drawn() const override { return panel->rollStamp_; }
    };
    struct GridTool : toolui::CanvasTool {
        MusicPanel* panel = nullptr;
        bool press(toolui::CanvasPoint at, std::uint8_t modifiers, int presses) override;
        void drag(toolui::CanvasPoint, bool, bool) override {}  // a press is the whole gesture
        bool key(const toolui::FieldInput& input) override;
        std::uint64_t drawn() const override { return panel->gridStamp_; }
    };
    // What a number or a text holds while it is being changed: one edit when it is let go.
    struct Live {
        std::string key;
        double number = 0.0;
    };

    // The "what plays" text being typed, and the section it was typed for: another may be selected when it is kept.
    struct Typed {
        std::string section, track, value;
    };

    void keep_typed(const MusicHost& host);  // the edit of the song that `typed_` is, if it is another text
    void node(const std::string& name, const std::string& id) { nodes_.emplace_back(name, id); }
    void list(const std::string& prefix, const std::string& id) { lists_.emplace_back(prefix, id); }

    // Small controls, each with its autotest name (music_panel.cpp). `name` null or empty: none.
    bool button(toolui::Ui& ui, std::string_view key, const char* name, toolui::ButtonProps props);
    bool toggle(toolui::Ui& ui, std::string_view key, const std::string& name, toolui::Text text, bool on,
                toolui::Text tooltip, bool enabled);
    bool check(toolui::Ui& ui, std::string_view key, const std::string& name, toolui::Text text, bool& value,
               toolui::Text tooltip, bool enabled);
    // A list of names; true when another one was picked.
    bool choose(toolui::Ui& ui, std::string_view key, const std::string& name, toolui::Text label,
                const std::vector<std::string>& options, std::string& value, float width, toolui::Text tooltip,
                bool enabled, const std::vector<std::string>* tips = nullptr);
    // A number that is edited once, when the drag ends or the typing is kept: true then, with `value` the new one.
    bool number(toolui::Ui& ui, std::string_view key, const std::string& name, toolui::NumberFieldProps props,
                double& value);
    // `value` follows what is typed; an edit of the song waits for `committed` in the result.
    toolui::TextFieldResult text(toolui::Ui& ui, std::string_view key, const std::string& name, toolui::Text label,
                                 std::string& value, float width, toolui::Text tooltip, bool enabled);
    void report(const MusicHost& host, const MusicEditOutcome& out);

    void declare_toolbar(toolui::Ui& ui, const MusicHost& host);
    void declare_transport(toolui::Ui& ui, const MusicHost& host);
    void declare_roll_tab(toolui::Ui& ui, const MusicHost& host);
    void declare_chords(toolui::Ui& ui, const MusicHost& host, std::int64_t length);
    void declare_roll(toolui::Ui& ui, const MusicHost& host);
    void declare_drums_tab(toolui::Ui& ui, const MusicHost& host);
    void declare_grid(toolui::Ui& ui, const MusicHost& host, const std::vector<std::string>& free);
    void declare_arrangement(toolui::Ui& ui, const MusicHost& host);
    void declare_sections(toolui::Ui& ui, const MusicHost& host);
    void declare_layers(toolui::Ui& ui, const MusicHost& host);
    void declare_mixer(toolui::Ui& ui, const MusicHost& host);
    void declare_meters(toolui::Ui& ui, const MusicHost& host);
    void declare_strips(toolui::Ui& ui, const MusicHost& host);
    void declare_buses(toolui::Ui& ui, const MusicHost& host);
    void declare_master(toolui::Ui& ui, const MusicHost& host);
    // The chain of steps of a track, a bus or the master. `raw` is the list as the file has it; `apply` writes a new one.
    void declare_effects(toolui::Ui& ui, const MusicHost& host, const std::string& id, toolui::Text title,
                         const std::vector<AudioStep>& steps, const Json& raw,
                         const std::function<MusicEditOutcome(const Json&)>& apply);
    void sync_timeline(const MusicModel& m);
    // An edit asked for while the tree is being declared, made once it is closed: what is being declared holds
    // references into the song, and an edit replaces it.
    void later(const MusicHost& host, std::function<MusicEditOutcome()> edit);
    void then(std::function<void()> act);  // after what this build was already asked to do

    // The piano roll (music_roll_panel.cpp).
    void sync_roll(const MusicModel& m);
    std::int64_t pattern_length(const MusicModel& m, const std::string& track, const std::string& pattern) const;
    std::vector<SongRollNote> edited_notes() const;  // what is being dragged applied to the pattern's notes
    void commit_notes(const MusicHost& host, const std::string& label);
    void delete_selected(const MusicHost& host);
    void select_only(std::size_t index);
    void clear_selection();
    void draw_roll(toolui::CanvasPainter& painter);
    void draw_grid(toolui::CanvasPainter& painter);
    void cycle_cell(const MusicHost& host, int lane, int step, bool clear);
    void draw_playhead(toolui::Ui& ui, const toolui::CanvasTransform& transform, double tick, float height);

    const MusicHost* host_ = nullptr;  // only while declare() runs: the canvas tools are called from there
    Tab tab_ = Tab::Roll;
    std::string openError_;
    std::string rootId_;
    bool focused_ = false, wantsFocus_ = false;
    double lastNow_ = -1.0;

    // Transport.
    double intensity_ = 0.0;
    bool loop_ = false;
    int section_ = 0, pendingSection_ = -2;
    bool pendingLoop_ = false;

    // Piano roll.
    std::string track_, pattern_;
    std::string snap_ = "1/8";
    int velocity_ = 90;
    bool scale_ = true, fitPitch_ = true;
    toolui::CanvasView view_{0.0, 0.0, 56.0 / 960.0, 1.0};
    double rollWidth_ = 0.0, rollHeight_ = 0.0;  // logical units, of the last build
    double cursorTick_ = 0.0;
    toolui::VectorCanvasModel noItems_;
    RollTool rollTool_;
    NoteIndex roll_;
    std::string rollKey_;
    std::uint64_t rollDoc_ = ~std::uint64_t{0}, rollStamp_ = 1;
    std::vector<std::uint8_t> selected_;  // by index in roll_
    std::vector<std::size_t> picked_;     // the indices that are selected
    std::size_t selectedCount_ = 0;
    std::vector<std::pair<std::int64_t, int>> selectedKeys_;  // tick and pitch: found again after a change
    Drag drag_ = Drag::None;
    std::size_t dragNote_ = 0;
    double dragTick_ = 0.0;
    int dragPitch_ = 0;
    std::int64_t deltaTick_ = 0, deltaLength_ = 0;
    int deltaPitch_ = 0, dragVelocity_ = -1;
    SongRollNote draft_;
    std::int64_t length_ = 0;  // of the pattern shown
    int notesDrawn_ = 0, rollsDrawn_ = 0;
    std::size_t notesRead_ = 0, pointerRead_ = 0;
    std::string rollId_;
    std::shared_ptr<const toolui::Canvas> head_;

    // Chords and generators.
    std::string chordName_ = "Am7", progression_, arpDirection_ = "up", arpRate_ = "8", bassStyle_;
    int chordOctave_ = 3;

    // Drums.
    std::string drumTrack_, drumPattern_, newLane_ = "kick", drumStyle_;
    bool drumFill_ = false;
    std::optional<MusicDrumGrid> grid_;
    std::string gridKey_;
    std::uint64_t gridDoc_ = ~std::uint64_t{0}, gridStamp_ = 1;
    std::vector<std::string> lanes_;
    toolui::CanvasView gridView_;
    GridTool gridTool_;
    float cellWidth_ = 16.0f;
    int perBeat_ = 4, perBar_ = 16, steps_ = 0, gridsDrawn_ = 0;
    std::string gridId_;

    // Arrangement.
    std::string newSection_ = "bridge", newLayer_ = "extra";
    toolui::VectorTimelineModel timeline_;
    toolui::Selection timelineSelection_;
    std::uint64_t timelineDoc_ = ~std::uint64_t{0};
    int timelineSection_ = -1;  // whose clips the selection shows
    std::function<void()> act_;
    Live live_;
    std::optional<Typed> typed_;
    bool liveSeen_ = false, typedSeen_ = false;  // their field is in the last build
    bool overwrite_ = false;

    // Mixer.
    std::string newTrack_ = "keys", newInstrument_ = "pluck", newBus_ = "hall";
    std::vector<float> levels_;               // of each stem and, last, of the mix: peaks of what is heard now
    double levelsAt_ = -1.0;                  // the frame of the song they were read at
    std::map<std::string, int> openEffects_;  // the chains that are open, and which step of each (-1: none)
    Json measured_;

    std::vector<toolui::DropOption> fileOptions_;
    std::uint64_t filesRevision_ = 0;
    std::size_t filesSeen_ = 0;
    std::vector<std::pair<std::string, std::string>> nodes_, lists_;
};

}  // namespace fa::editor
