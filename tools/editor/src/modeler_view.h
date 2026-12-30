// The pictures of the Model panel, drawn by the software view (fa/tooling/model_view.h) on a thread of its own: the panel
// says what it wants to see, the newest wish is drawn next, and the last picture stays until it arrives. No window here:
// tools/editor/tests/modeler_view_tests.cpp covers it.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "background_job.h"
#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/tooling/model_view.h"

namespace fa::editor {

// A picture taken while the view moves draws a coarse copy of a mesh with more triangles than this.
inline constexpr std::size_t kModelCoarseAbove = 60000;

// Vertex clustering: a copy of `mesh` with about `target` triangles or fewer, its submeshes and their parts kept. For
// pictures while the view moves, never for anything measured or saved.
std::shared_ptr<const MeshData> model_coarse_mesh(const MeshData& mesh, std::size_t target = 30000);

struct ModelPictureRequest {
    std::uint64_t key = 0;      // names everything it shows: the same key is not drawn twice
    std::uint64_t subject = 0;  // of what (a document, a model of a pair): the picture of another one is not kept
    ModelViewOptions options;   // size and supersample included; radius <= 0 frames what is drawn
    std::shared_ptr<const void> hold;  // what `mesh` belongs to (a build, a paint session, a comparison)
    const MeshData* mesh = nullptr;
    bool coarse = false;                    // draw the coarse copy of a big mesh: the view is moving
    std::shared_ptr<const MeshData> proxy;  // that copy, when an earlier picture made it
    std::string highlight;                  // the part drawn in the accent colour ("" = none)
    bool figure = false;                    // the 1.8 m figure beside the model
    std::shared_ptr<const Image> atlas;     // the painted channel, drawn through the uvs
    std::vector<Color> under;
    bool grey = false, lit = true;
};

struct ModelPicture {
    std::uint64_t key = 0, subject = 0;
    Image image;
    std::shared_ptr<const void> hold;
    const MeshData* mesh = nullptr;         // the one that was asked for
    std::shared_ptr<const MeshData> proxy;  // its coarse copy, when there is one
    ModelViewFrame frame;                   // what the camera looked at: the overlays project with it
    ModelViewOptions options;               // as it was drawn
    bool coarse = false;
    double ms = 0;
};

// Draws `request` here, on the calling thread. Once `cancel` is set the picture is of no use: it may come back empty.
ModelPicture draw_model_picture(const ModelPictureRequest& request, const std::atomic<bool>* cancel = nullptr);

// One picture at a time on a thread, then the newest one wished for meanwhile.
class ModelPictureMaker {
public:
    explicit ModelPictureMaker(bool threaded = true) : threaded_(threaded) {}
    void set_threaded(bool on) { threaded_ = on; }
    // Replaces the wish waiting. A key already shown, being drawn or waiting is not drawn again.
    void want(ModelPictureRequest request);
    // Takes a finished picture and starts the one waiting. True: picture() is another one than at the last call. Never
    // waits.
    bool pump();
    const ModelPicture* picture() const { return picture_ ? &*picture_ : nullptr; }
    bool busy() const { return job_.valid() || next_.has_value(); }
    // Blocks until nothing is wished for or being drawn (tests, the autotest).
    void settle();
    // Forgets the picture, the wish and the work in flight.
    void clear();
    std::uint64_t drawn() const { return drawn_; }  // pictures taken so far

private:
    void start();

    bool threaded_;
    BackgroundJob<ModelPicture> job_;
    std::optional<ModelPictureRequest> next_;
    std::optional<ModelPicture> picture_;
    std::uint64_t running_ = 0, subject_ = 0, drawn_ = 0;
    std::uint64_t seen_ = 0;  // drawn_ at the last pump()
};

}  // namespace fa::editor
