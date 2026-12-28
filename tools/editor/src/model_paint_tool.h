// The paint mode of the Model panel without a window: the brush, the session it paints on (opened on a worker, since it
// evaluates and unwraps the model), the live stroke with its preview, and the undo steps. model_paint_panel.cpp draws it;
// modeler_tests.cpp and the autotest drive it.
//
// The preview adds up the coverage of the whole drag and puts it ONCE over the layer as it was when the stroke began, so it is
// the picture that the one model.paint.stroke at button up writes. Every edit that is kept is a model.paint command; its undo
// step holds the files that command changed, before and after.
//
// Undo is a table of steps; the editor's undo stack holds only {"$modelpaint": {"step": id}} entries that point into it.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <future>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/tooling/model_paint_session.h"
#include "modeler_jobs.h"
#include "modeler_model.h"

namespace fa::editor {

struct ModelPaintSettings {
    PaintChannel view = PaintChannel::Base;              // the channel the viewport shows
    float radius = 0.05f, hardness = 0.5f, opacity = 1;  // metres, 0..1, 0..1
    bool erase = false;                                  // the ticked channels are erased instead of painted
    bool mirrorX = false, mirrorY = false, mirrorZ = false;
    std::array<bool, kPaintChannels.size()> on{true, false, false, false, false};  // the channels the brush paints
    std::array<float, 3> baseColor{0.78f, 0.19f, 0.13f}, emissionColor{1.0f, 0.6f, 0.2f};  // encoded values
    float roughness = 0.3f, metal = 1.0f, height = 0.75f;
    std::string layer = "paint";
    bool stencil = false;  // a picture projected from where it was placed
    bool stencilPlaced = false, stencilTint = false;
    std::string stencilImage;  // project-relative
    Vec3 stencilPosition{}, stencilNormal{0, 0, 1};
    float stencilSize = 0.25f, stencilRotation = 0;  // metres, degrees

    float& grey_value(PaintChannel channel);  // roughness, metal or height
    // The arguments of model.paint.stroke that describe the brush: everything but the model and the path.
    Json brush_args() const;
};

struct ModelPaintOutcome {
    bool ok = true;
    bool later = false;  // the command runs on its thread: take_outcome() gives the result
    std::string error;   // the command's message and hint
    int step = 0;       // the undo step it recorded (0 = it changed no file)
    std::vector<std::string> warnings;
    std::vector<std::string> files;  // the project files it wrote, for the renderer to read again
};

// What the panel and the viewport give the brush: the surface under a screen point, and where a point of the model is on
// the screen (false: it cannot be shown).
using PaintHitAt = std::function<std::optional<PaintHit>(float x, float y)>;
using PaintToScreen = std::function<bool(Vec3 point, float& x, float& y)>;

class ModelPaintTool {
public:
    ModelPaintTool(std::string projectDir, ModelerCommandFn call);
    ~ModelPaintTool();  // waits for the workers
    ModelPaintTool(const ModelPaintTool&) = delete;
    ModelPaintTool& operator=(const ModelPaintTool&) = delete;

    ModelPaintSettings settings;
    bool overwrite = false;  // the commands may replace a baked file edited by hand

    void set_async(bool on) { async_ = on; }
    // With this set, the model.paint commands run on a thread of their own and `written` is called (from tick, on the
    // caller's thread) when one has ended. Without it, or with set_async(false), they run through `call` at once.
    using Written = std::function<void(const std::string& name, const Json& args, const CommandResult& result)>;
    void set_written(Written written) { written_ = std::move(written); }
    bool writing() const { return write_.running(); }  // a command is on its thread
    void finish_write();                               // waits for it and takes its result (undo, closing)

    // ---- the session ------------------------------------------------------------------------------------------------
    // Once per frame: `rel` is the model the panel shows ("" = none) and `docRevision` its document's. Opens in the
    // background what settings.view asks for, and writes a released stroke once no worker reads the project.
    void tick(const std::string& rel, std::uint64_t docRevision);
    void invalidate() { ++generation_; }  // the model's files changed: the session is opened again
    bool loading() const { return job_.valid(); }
    const ModelPaintSession* session() const { return session_.get(); }  // may be of the previous channel while loading
    std::shared_ptr<const ModelPaintSession> shared_session() const { return session_; }  // for a picture drawn aside
    bool ready() const;                                                  // a stroke may start
    const std::string& error() const { return error_; }                  // why the model cannot be painted
    const std::string& message() const { return message_; }              // why the last action was refused
    void say(std::string message) { message_ = std::move(message); }
    // The channel of the session as the image document composes it, the stroke in progress included.
    // What the stroke changed since the last call is composed here, so once per frame however far the mouse went.
    const Image& picture() {
        compose_stroke();
        return picture_;
    }
    std::uint64_t revision() const { return revision_; }  // changes with picture() and session()
    // What shows where picture() is transparent, per submesh of the session's mesh (encoded values).
    std::vector<Color> under_colors() const;

    // ---- a stroke ---------------------------------------------------------------------------------------------------
    bool begin(Vec3 point);  // false: message() says why
    void add(Vec3 point);    // ignored when too close to the last one
    void release();          // the button went up: the next tick with a free worker writes the stroke
    void cancel();           // drops the stroke in progress; nothing was written
    bool stroking() const { return stroking_; }
    bool pending() const { return pending_; }
    std::size_t point_count() const { return points_.size(); }
    std::optional<ModelPaintOutcome> take_outcome();  // of the stroke the last tick wrote, once

    // ---- other edits (each one command and one undo step) ------------------------------------------------------------
    // With set_written() these two answer `later` and the outcome comes from take_outcome().
    ModelPaintOutcome stamp();                // the whole stencil as it is placed
    ModelPaintOutcome layer_edit(Json args);  // model.paint.layer; `path` is filled in

    // ---- picking ----------------------------------------------------------------------------------------------------
    std::optional<PaintHit> raycast(Vec3 origin, Vec3 direction) const;
    bool pick(const PaintHit& hit);  // the brush takes the value of the viewed channel there

    // ---- undo -------------------------------------------------------------------------------------------------------
    bool has_step(int id) const { return steps_.count(id) != 0; }
    std::string step_document(int id) const;
    ModelPaintOutcome apply_step(int id, bool forward);
    void retain_steps(const std::set<int>& keep);
    std::size_t step_count() const { return steps_.size(); }
    std::size_t history_bytes() const;  // of the file contents the steps hold, shared ones once
    // The oldest steps go while the contents are larger than this; the newest is always kept.
    void set_history_cap(std::size_t bytes) { historyCap_ = bytes; }

private:
    struct Key {
        std::string rel;
        PaintChannel channel = PaintChannel::Base;
        std::uint64_t docRevision = 0, generation = 0;
        bool operator==(const Key&) const = default;
    };
    struct Opened {
        std::shared_ptr<const ModelPaintSession> session;
        Image picture;
        std::string error;
    };
    struct Step {
        std::string rel;
        std::vector<PaintFileChange> files;
    };

    Key wanted() const { return {rel_, settings.view, docRevision_, generation_}; }
    void start_job();
    void collect();
    void merge(const PaintCoverage& coverage);
    void compose_stroke();
    void end_stroke();  // frees the buffers of the stroke
    void write_stroke();
    void wrote_stroke(ModelPaintOutcome out, bool current);
    ModelPaintOutcome run(const std::string& name, const Json& args);
    ModelPaintOutcome outcome_of(const CommandResult& result, const Json& args, std::vector<PaintFileChange> files);
    bool aside() const;  // commands run on their own thread
    void take_write(FileCommandDone done);
    void record(Step step, ModelPaintOutcome& out);

    std::string projectDir_;
    ModelerCommandFn call_;
    bool async_ = true;

    // the session
    std::string rel_;
    std::uint64_t docRevision_ = 0, generation_ = 0, revision_ = 0;
    std::shared_ptr<const ModelPaintSession> session_;
    Key sessionKey_, jobKey_;
    std::future<Opened> job_;
    Image picture_;
    std::string error_, message_;

    // the stroke
    bool stroking_ = false, pending_ = false, full_ = false;
    int staleTicks_ = 0;  // ticks since the session's files were last asked for their size and time
    int pendingTicks_ = 0;
    PaintBrush brush_;
    Json strokeArgs_;
    std::string strokeLayer_;
    std::vector<Vec3> points_;
    Image original_, work_;                            // the painted layer before the stroke and with it
    PaintRect uncomposed_;                             // what of work_ picture_ does not show yet
    std::vector<float> amount_;                        // the whole drag's coverage, one per texel of the atlas
    std::vector<std::array<std::uint8_t, 4>> colors_;  // ...and the stencil's colour there
    std::int64_t work_done_ = 0;                       // what the command will count for the segments so far
    std::size_t pairs_done_ = 0;
    std::optional<ModelPaintOutcome> outcome_;
    Written written_;
    FileCommandJob write_;
    bool writeCurrent_ = false;  // the session was that of the files when the stroke being written started

    // undo
    std::map<int, Step> steps_;
    int nextStep_ = 1;
    std::size_t historyCap_ = std::size_t(256) << 20;
};

}  // namespace fa::editor
