// The logic of the Model panel's "Before and after" view, with no drawing: two models side by side (before and after an export, a LOD, a simplified or
// compressed copy), looked at from ONE camera, in the same view mode. modeler_panel_view.cpp and modeler_panel_more.cpp show it; modeler_tests.cpp and the
// autotest drive it.
//
// Orbiting or zooming on either picture changes the one camera, so both pictures move together. The camera frames the union of both bounds
// (the same sphere assets.compare_models frames), so a model that shrank shows smaller instead of rescaled, and both pictures have the same
// size, so the same pixels-per-metre whatever the window's shape. The numbers are the ones assets.compare_models returns (they come from the
// same function, model_compare_numbers). Viewing is local: nothing in the project is written.
//
// The two models are read in a worker thread (a document is evaluated, a .glb is parsed), never on the UI thread, while the VFS is on
// this project (the usual case); a window whose project is not the VFS's reads them where tick() runs, with the root set for the load and
// put back. A load that is replaced while it runs is dropped when it ends: only the latest request ever shows.
#pragma once

#include <cstdint>
#include <future>
#include <memory>
#include <string>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/tooling/model_before_after.h"
#include "fa/tooling/model_view.h"

namespace fa::editor {

// Two panes of the same size inside `availW` x `availH` pixels with `gap` between them: side by side, or one above the other, whichever
// leaves the larger panes (the camera scales with the smaller side). Each side is clamped to [minSize, maxSize].
struct ModelerCompareLayout {
    int width = 0, height = 0;
    bool stacked = false;
};
ModelerCompareLayout modeler_compare_layout(float availW, float availH, float gap, int minSize = 64, int maxSize = 640);

class ModelerCompare {
public:
    enum class State { Empty, Loading, Ready, Failed };
    enum class Side { Before = 0, After = 1 };

    explicit ModelerCompare(std::string projectDir);
    ~ModelerCompare();
    ModelerCompare(const ModelerCompare&) = delete;
    ModelerCompare& operator=(const ModelerCompare&) = delete;

    // ---- the two models -----------------------------------------------------------------------------------------
    // Asks for `before` and `after` (project-relative .glb, .gltf or .model.json). Returns at once; tick() collects the result.
    void open(const std::string& before, const std::string& after);
    void close();  // forgets both models and drops a load in flight
    // Called every UI frame: takes a finished load.
    void tick();
    void settle();  // blocks until the latest request finished (tests, the autotest)
    void set_async(bool async) { async_ = async; }
    State state() const { return state_; }
    bool ready() const { return state_ == State::Ready; }
    bool busy() const {
        return running_.future.valid();
    }  // a worker is still reading (or its result was not collected yet)
    const std::string& error() const { return error_; }  // why the last load failed, with the command's hint
    const std::string& before_path() const { return before_; }
    const std::string& after_path() const { return after_; }
    std::uint64_t request() const { return request_; }  // counts open() calls
    // The two meshes, null until a load is ready.
    const ModelCompareSides* sides() const { return sides_.get(); }
    std::shared_ptr<const ModelCompareSides> shared_sides() const { return sides_; }  // for a picture drawn aside
    // {"before", "after", "differences"} as assets.compare_models returns them (null until ready).
    const Json& numbers() const { return numbers_; }
    // The sphere that frames both models: the union of their bounds.
    ModelViewFrame frame() const { return frame_; }

    // ---- the one view -------------------------------------------------------------------------------------------
    ModelViewMode mode() const { return mode_; }
    bool set_mode(ModelViewMode mode);  // false: it was the mode already
    float yaw() const { return yaw_; }
    float pitch() const { return pitch_; }
    float zoom() const { return zoom_; }
    bool orthographic() const { return ortho_; }
    // The mouse dragged `dx`, `dy` pixels over either picture: both move.
    void orbit(float dx, float dy);
    // The wheel turned `steps` notches over either picture: both zoom.
    void zoom_by(float steps);
    void set_orthographic(bool on);
    void reset_view();
    // Changes whenever anything a picture shows changes (a load, the mode, the camera): a picture is made again only when it does.
    std::uint64_t revision() const { return rev_; }

    // The options of a picture `w` x `h`: the same for both sides, so both pictures are made by the same camera.
    ModelViewOptions options(int w, int h, int supersample = 2) const;
    ModelViewCamera camera(int w, int h) const;
    // The picture of one side (empty until ready).
    Image render(Side side, int w, int h, int supersample = 2) const;

private:
    struct Loaded {
        std::shared_ptr<const ModelCompareSides> sides;
        Json numbers;
        ModelViewFrame frame;
        std::string error;
    };
    static Loaded load(const std::string& projectDir, const std::string& before, const std::string& after,
                       bool projectRootHeld);
    void apply(Loaded&& loaded);
    void start();
    void collect();

    std::string projectDir_;
    bool async_ = true;
    State state_ = State::Empty;
    std::string before_, after_, error_;
    std::uint64_t request_ = 0, rev_ = 1;
    std::shared_ptr<const ModelCompareSides> sides_;
    Json numbers_;
    ModelViewFrame frame_;
    ModelViewMode mode_ = ModelViewMode::Shaded;
    float yaw_ = 30.0f, pitch_ = 20.0f, zoom_ = 1.0f;
    bool ortho_ = false;
    struct Running {
        std::future<Loaded> future;
        std::uint64_t request = 0;
    } running_;
};

}  // namespace fa::editor
