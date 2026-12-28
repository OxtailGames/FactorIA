// The Sound panel on the tools' own interface (tools/toolui): toolbar, transport, waveform with selection, loop points and
// zoom, spectrogram, measures, the macros and fields of a patch, the chain of an audio document, A/B, variants and
// presets. What it edits and renders is SoundModel; this class only declares widgets and keeps what the view remembers
// (zoom, selection, cursor, the two A/B slots). It knows nothing of the Editor: what it needs from it comes in SoundHost,
// so the panel is tested without a window.
#pragma once

#include <cstdint>
#include <functional>
#include <future>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/menus.h"
#include "sound_model.h"
#include "sound_player.h"
#include "sound_schema.h"

namespace fa::editor {

// The strings of the panel ("editor.sound.*"), merged into the English table.
Json sound_panel_strings();

struct SoundHost {
    SoundModel* model = nullptr;  // null until a sound was opened
    SoundPlayer* player = nullptr;
    bool canEdit = true;                                  // false while the game runs
    const std::vector<std::string>* files = nullptr;      // the sounds of the project, sorted
    std::uint64_t filesRevision = 0;                      // changes when `files` does
    std::function<void(const std::string&)> open;         // opens a file in the panel
    std::function<void(const std::string&, int)> notify;  // a toast: text, level (0 info, 1 warning, 2 error)
    std::function<void()> save;                           // bakes the sound
    std::function<void(const SoundEditOutcome&)> edited;  // every edit: its undo step, its error
    // A picture for the spectrogram (RGBA, `width` x `height`): its view id, 0 when none can be made.
    std::function<std::uint32_t(int width, int height, const std::uint8_t* rgba)> picture;
    std::function<void(std::uint32_t)> dropPicture;
};

class SoundPanel {
public:
    SoundPanel();
    ~SoundPanel();
    SoundPanel(const SoundPanel&) = delete;
    SoundPanel& operator=(const SoundPanel&) = delete;

    // The panel's body. `ui` must outlive nothing here: ids are kept, not nodes.
    void declare(toolui::Ui& ui, const SoundHost& host);
    // Once a frame whether the panel is in sight or not: renders are collected and the player is fed. The seconds until it
    // has to be called again: 0 is every frame, below 0 none.
    double idle(const SoundHost& host, double now);
    // Another sound (or the same one anew): selection, cursor and zoom start over.
    void opened(const std::string& openError);
    void stop(const SoundHost& host);
    // Drops the pictures (before the graphics go).
    void release(const std::function<void(std::uint32_t)>& drop);
    void toggle_play(const SoundHost& host);
    // Nothing is being dragged or previewed: the file may be read again.
    bool quiet(const SoundHost& host) const;

    bool focused() const { return focused_; }  // the keyboard is in the panel
    void focus_wave() { wantsFocus_ = true; }

    // What the autotest and the tests look at.
    double view_start() const { return viewStart_; }
    double view_length() const { return viewLen_; }
    double shown_seconds() const { return shown_; }
    bool has_selection() const { return hasSelection_; }
    std::pair<double, double> selection() const { return {sel0_, sel1_}; }
    double cursor() const { return cursor_; }
    bool loop_play() const { return loop_; }
    int heard() const { return heard_; }  // 1: A, 2: B, 3: the sound itself, 0: nothing
    SoundSlot slot_a() const { return slotA_; }
    SoundSlot slot_b() const { return slotB_; }
    const std::string& new_step_type() const { return newStep_; }
    bool overwrite_baked() const { return overwrite_; }
    std::uint32_t spectrogram_picture() const { return picture_; }
    bool spectrogram_is_window() const { return pictureWindow_; }  // computed for what is in sight
    int windows_computed() const { return windowsComputed_; }
    bool window_pending() const { return pending_.valid(); }  // a part of the spectrogram is being computed
    void show_spectrogram(bool on) { showSpectrogram_ = on; }
    int waveform_columns_read() const { return columnsRead_; }  // of the last waveform drawn
    int waveforms_drawn() const { return wavesDrawn_; }
    const std::string& wave_id() const { return waveId_; }
    const std::string& spectrogram_id() const { return specId_; }
    // Where a time is on the waveform, in the window's pixels; y is a fraction of its height.
    std::optional<Vec2> wave_px(const toolui::Ui& ui, double seconds, double yFraction) const;
    // The controls of the last build by the autotest's names, and the drop-down lists whose options are named
    // "<prefix><option name>" once open.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    const std::vector<std::pair<std::string, std::string>>& lists() const { return lists_; }

private:
    enum class Drag { None, Select, Pan, LoopStart, LoopEnd };
    struct WaveTool : toolui::CanvasTool {
        SoundPanel* panel = nullptr;
        bool press(toolui::CanvasPoint at, std::uint8_t modifiers, int presses) override;
        void drag(toolui::CanvasPoint at, bool ended, bool cancelled) override;
        bool first_key(const toolui::FieldInput& input) override;
        bool wants_escape() const override { return panel->drag_ != Drag::None; }
        std::uint64_t drawn() const override { return panel->drawn_state(); }
    };

    void declare_toolbar(toolui::Ui& ui, const SoundHost& host);
    void declare_transport(toolui::Ui& ui, const SoundHost& host);
    void declare_wave(toolui::Ui& ui, const SoundHost& host);
    void take_window();  // collects the part computed beside the frame, once it is ready
    void declare_spectrogram(toolui::Ui& ui, const SoundHost& host);
    void declare_measures(toolui::Ui& ui, const SoundHost& host);
    void declare_macros(toolui::Ui& ui, const SoundHost& host);
    void declare_fields(toolui::Ui& ui, const SoundHost& host, const std::string& pointer, bool top);
    void declare_number(toolui::Ui& ui, const SoundHost& host, const SoundField& field);
    void declare_text_value(toolui::Ui& ui, const SoundHost& host, const SoundField& field);
    void declare_chain(toolui::Ui& ui, const SoundHost& host);
    void declare_step(toolui::Ui& ui, const SoundHost& host, const SoundChainStep& step);
    void declare_ab(toolui::Ui& ui, const SoundHost& host);
    void declare_variants(toolui::Ui& ui, const SoundHost& host);
    void declare_presets(toolui::Ui& ui, const SoundHost& host);

    void play_clip(const SoundHost& host, SoundRenderPtr clip, double gainDb, int heard, const std::string& name);
    void play_slot(const SoundHost& host, int which);
    void draw_wave(toolui::CanvasPainter& painter);
    std::uint64_t drawn_state() const;
    bool selection_drawn() const { return hasSelection_ || (drag_ == Drag::Select && sel1_ > sel0_); }
    void zoom(double factor);
    void node(const std::string& name, const std::string& id) { nodes_.emplace_back(name, id); }
    const std::vector<SoundField>& fields_of(SoundModel& m, const std::string& pointer);
    void drop_picture(const std::function<void(std::uint32_t)>& drop);

    const SoundHost* host_ = nullptr;  // only while declare() runs: the canvas tool is called from there
    std::string openError_;
    std::string rootId_, waveId_, specId_;
    bool focused_ = false, wantsFocus_ = false;
    // The view: seconds at the left edge and seconds across. `fit_` shows the whole sound at the next build.
    double viewStart_ = 0.0, viewLen_ = 0.0, shown_ = 0.0, waveWidth_ = 0.0;
    bool fit_ = true;
    toolui::CanvasView canvas_;
    toolui::VectorCanvasModel noItems_;
    WaveTool tool_;
    bool hasSelection_ = false;
    double sel0_ = 0.0, sel1_ = 0.0, cursor_ = 0.0;
    Drag drag_ = Drag::None;
    double dragAnchor_ = 0.0;
    std::pair<double, double> selectionBefore_{0.0, 0.0}, loopBefore_{0.0, 0.0};
    bool hadSelectionBefore_ = false;
    bool loop_ = false, playSelection_ = true, levelMatch_ = true, showSpectrogram_ = true, overwrite_ = false;
    SoundSlot slotA_{SoundSlotKind::Current, 0}, slotB_{SoundSlotKind::Before, 0};
    int heard_ = 0;
    std::string preset_, newStep_ = "gain";
    int openStep_ = -1;
    std::string textKey_, text_;
    double lastNow_ = -1.0;
    // What the waveform and the loop read during a build (the model may change between two).
    SoundRenderPtr current_, ghost_;
    std::optional<std::pair<double, double>> loopPoints_;
    bool editLoop_ = false, previewing_ = false;
    int columnsRead_ = 0, wavesDrawn_ = 0;
    // The spectrogram: the whole sound's picture, or one computed for what is in sight.
    struct Window {
        std::uint64_t render = 0;
        double first = 0.0, last = 0.0;  // seconds
        int columns = 0;
        std::vector<std::uint8_t> pixels;
        int width = 0, rows = 0;
    };
    std::future<Window> pending_;
    Window window_;
    std::uint32_t picture_ = 0;
    std::uint64_t pictureRender_ = 0;
    bool pictureWindow_ = false;
    double pictureFirst_ = 0.0, pictureLast_ = 0.0;
    int windowsComputed_ = 0;
    bool fieldsTried_ = false;  // the fields of the last build held a preview
    // The selection and the playhead over the spectrogram, made again only when they move.
    std::shared_ptr<const toolui::Canvas> specMarks_;
    float specHead_ = 0.0f, specFrom_ = 0.0f, specTo_ = 0.0f;
    Color specColor_{};
    // Caches: the fields of the patch and the chain of the document are read again only when what they read changes.
    std::map<std::string, std::vector<SoundField>> fields_;
    std::uint64_t fieldsRevision_ = ~std::uint64_t{0};
    std::vector<toolui::DropOption> fileOptions_;
    std::uint64_t filesRevision_ = 0;
    std::size_t filesSeen_ = 0;
    std::shared_ptr<const toolui::Canvas> cursorLine_;
    std::vector<std::pair<std::string, std::string>> nodes_, lists_;
};

}  // namespace fa::editor
