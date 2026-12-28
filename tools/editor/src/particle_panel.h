// The Particles panel on the tools' toolkit (docs/editor/EDITOR_PARTICLES.md): the toolbar, the timeline of the effect's
// parts, the preview (particle_preview.h) drawn on a canvas, the list of parts and the fields of the selected one (the
// Inspector's drawers, so curves and gradients have their editors). Every edit goes to particle_model.h as a preview and
// is committed as one vfx.edit when the gesture ends.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <optional>
#include <span>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/timeline.h"
#include "inspector_drawers.h"
#include "particle_model.h"
#include "particle_preview.h"

namespace fa::editor {

Json particle_panel_strings();  // the texts of the panel (particle_strings.cpp)

// How the preview plays and is looked at, and which part is edited. The editor keeps it; the panel changes it.
struct ParticlePlayback {
    bool playing = true;     // the preview advances with the clock
    bool loop = true;        // starts again after the last particle is gone
    float speed = 1.0f;      // playback speed (0.1 .. 2)
    double loopWait = 0.0;   // seconds of pause before a loop restarts
    bool scrubbing = false;  // the playhead is being dragged
    float zoom = 1.0f;       // logical pixels per world unit of the preview
    bool grid = true;
    int selectedPart = -1;
};

// Moves the preview on by `dt` seconds of the clock. True while it needs another frame: it plays, or it still has steps
// of a seek to run. A paused preview that has caught up answers false, and costs no frame.
bool particle_tick(ParticlePlayback& state, const ParticleModel& model, ParticlePreview& preview, double dt);

// What the panel asks of the editor.
struct ParticleHost {
    ParticleModel* model = nullptr;
    ParticlePreview* preview = nullptr;
    ParticlePlayback* state = nullptr;
    bool hasProject = false;
    bool canEdit = false;  // the game is not running
    std::string openError;
    const std::vector<std::string>* files = nullptr;  // the effect documents of the project
    std::uint64_t filesRevision = 0;
    std::function<void(const std::string& rel)> open;
    std::function<void()> create;
    std::function<void()> reload;
    std::function<void(const ParticleEditOutcome&)> edited;  // after an edit: the undo step, or why it was refused
    std::function<void(const std::string& text, int level)> notify;
    std::function<std::string()> firstSound;  // an audio file of the project, "": none
    std::function<std::span<const toolui::DropOption>(const std::string& type, bool looked, std::uint64_t& revision)>
        assets;
    toolui::ColorAt dropper;
};

class ParticlePanel {
public:
    ParticlePanel();

    void declare(toolui::Ui& ui, const ParticleHost& host);
    void opened();      // another document: what was looked at in the last one is forgotten
    void focus_keys();  // the next build gives the keyboard to the timeline

    // The controls of the last build by the names tools click them by.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    const std::string& canvas_id() const { return canvasId_; }
    const std::string& timeline_id() const { return timelineId_; }
    const std::string& files_list_id() const { return filesListId_; }
    double timeline_length() const { return clips_.seconds; }
    // The pixel of the framebuffer of a moment on the timeline (`yFraction` of its height) and of a point of the effect
    // (+y up); nothing before the first build.
    std::optional<Vec2> time_px(const toolui::Ui& ui, double seconds, double yFraction) const;
    std::optional<Vec2> world_px(const toolui::Ui& ui, float x, float y) const;

private:
    class Fields;
    void declare_toolbar(toolui::Ui& ui, const ParticleHost& host);
    void declare_timeline(toolui::Ui& ui, const ParticleHost& host);
    void declare_preview(toolui::Ui& ui, const ParticleHost& host);
    void declare_side(toolui::Ui& ui, const ParticleHost& host);
    void declare_parts(toolui::Ui& ui, const ParticleHost& host);
    void declare_part(toolui::Ui& ui, const ParticleHost& host);
    void declare_object(toolui::Ui& ui, const ParticleHost& host, const std::string& base, const TypeInfo& type,
                        const Json& patch, int group);
    void field(toolui::Ui& ui, const ParticleHost& host, const TypeInfo& type, const FieldInfo& f,
               const std::string& pointer, const Json& cur, bool present, const InspectorDrawer* drawer = nullptr);
    void remove_parts(const ParticleHost& host, const std::vector<int>& parts);
    void toggle_play(const ParticleHost& host);
    void node(std::string name, std::string id) { nodes_.emplace_back(std::move(name), std::move(id)); }
    const Json& defaults(const TypeInfo& type);

    InspectorDrawers drawers_;
    std::map<std::string, Json> defaults_;
    std::vector<std::pair<std::string, std::string>> nodes_;
    std::vector<toolui::DropOption> fileOptions_;
    std::uint64_t filesRevision_ = 0;

    toolui::CanvasView view_;          // of the preview: the effect's position is its centre
    toolui::CanvasView timelineView_;  // of the timeline
    toolui::VectorTimelineModel clips_;
    toolui::Selection clipSelection_;
    toolui::VectorModel parts_;
    toolui::Selection partSelection_;
    std::uint64_t clipsAt_ = 0;  // ParticleModel::doc_revision() the clips were made of
    int synced_ = -2;            // the part the two selections were last given
    std::string fieldFilter_, rootId_, canvasId_, timelineId_, filesListId_, scrollId_;
    bool wantsFocus_ = false;
    // What was pressed that changes the parts or picks another: done once the fields of the part shown were declared.
    std::vector<std::function<void()>> after_;
};

}  // namespace fa::editor
