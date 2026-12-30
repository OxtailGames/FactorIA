// What a live paint tool needs on top of the model.paint.* commands (assets_model_paint.cpp): the brush read by the
// command's own reader, a session that holds a model's paint canvas and draws one channel as its image document composes it,
// and the undo of what the commands wrote. A preview made with these is the picture model.paint.stroke writes.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/model_paint.h"

namespace fa {

// The arguments of model.paint.stroke without the model and the path of the stroke.
struct PaintBrush {
    PaintStroke stroke;                                                   // no points and no normals
    std::array<std::optional<PaintValue>, kPaintChannels.size()> values;  // what goes on each channel, by PaintChannel
    std::string layer;
};

// Reads `radius`, `hardness`, `maxAngle`, `mirror`, `stencil`, `parts`, `faces`, `paint`, `erase`, `opacity` and `layer`
// as model.paint.stroke does, with its errors. Loads the stencil's picture.
Result<PaintBrush> read_paint_brush(const std::string& projectDir, const Json& args);

struct PaintSessionLayer {
    std::string name, blend = "normal";
    float opacity = 1;
    bool visible = true;
};

// The model document whose bake wrote `mesh` (a MeshRenderer.mesh): what painting on an entity paints. An error that says
// what to do when there is none (a built-in shape, a mesh made at run time, an imported file). Reads assets.json.
Result<std::string> paint_model_of_mesh(const std::string& projectDir, const std::string& mesh);

// For the tests: how many strokes took the canvas an open session holds instead of preparing it again.
std::uint64_t paint_canvases_reused();

// A model ready to be painted on: its mesh as painting sees it (textured, unwrapped), the canvas and the pictures of one
// channel. Immutable once open.
//
// open() reads files and may take seconds (it evaluates and unwraps the model), so a tool runs it on a worker. It holds a
// ProjectRootGuard: when it runs on a worker, the project root must already be `projectDir`, and stay so.
class ModelPaintSession {
public:
    // `previous`: a session of the same model; its canvas is used again while the mesh and the atlas are the same.
    static Result<std::shared_ptr<const ModelPaintSession>>
    open(const std::string& projectDir, const std::string& rel, PaintChannel channel,
         const std::shared_ptr<const ModelPaintSession>& previous = nullptr);
    ~ModelPaintSession();

    const std::string& path() const;
    PaintChannel channel() const;
    Vec3
    origin_offset() const;  // what the bake moves the mesh by (gameReady.origin): where the .glb has a point of mesh()
    int size() const;       // of the atlas
    // compose() of a rectangle costs what the rectangle does; false: it composes the whole picture and copies it.
    bool composes_by_rect() const;
    bool textured() const;  // the texture's image document exists
    const MeshData& mesh() const;
    const PaintCanvas& canvas() const;
    const std::vector<PaintSessionLayer>& layers() const;  // the user's, bottom first

    // The atlas-sized picture of `layer` on the session's channel (transparent when it has none yet). An error when the
    // command would refuse to paint it.
    Result<Image> layer_picture(const std::string& layer) const;
    // The channel as its image document composes it, size() x size(), with `painted` (from layer_picture) in place of the
    // picture of `layer` when given. Only `rect` of `into` is made again; an empty rect, or an `into` of another size,
    // makes all of it.
    Result<void> compose(const std::string& layer, const Image* painted, PaintRect rect, Image& into) const;
    // This session with `picture` (from layer_picture, then painted on) as the picture of `layer`: what a stroke that was
    // written leaves, without reading the files again. Null when the layer or the size does not fit.
    std::shared_ptr<const ModelPaintSession> with_layer(const std::string& layer, Image picture) const;
    // True when a file this session read (the model, its image documents, their pictures) has another size or time than
    // then: something else wrote it, and what the session holds is old. It only asks the file system about each.
    bool stale() const;

private:
    struct Data;
    explicit ModelPaintSession(std::unique_ptr<Data> data);
    std::unique_ptr<Data> d_;
};

// One file a model.paint command changed.
struct PaintFileChange {
    std::string path;     // project-relative
    bool source = false;  // somebody's work (a document, a layer's picture), not a file a bake makes again
    std::shared_ptr<const std::string> before, after;  // null: there was no file
    Json entryBefore, entryAfter;                      // its record in assets.json
};

// Collects what the model.paint.* commands called on this thread change, while it lives.
class PaintRecorder {
public:
    PaintRecorder();
    ~PaintRecorder();
    PaintRecorder(const PaintRecorder&) = delete;
    PaintRecorder& operator=(const PaintRecorder&) = delete;
    std::vector<PaintFileChange>& files() { return files_; }

private:
    std::vector<PaintFileChange> files_;
    PaintRecorder* outer_ = nullptr;
};

// Puts the files of one recorded command back as they were before it (`forward` false) or after it. When a source file is
// not what the step left, nothing is written and the error names it. A file that a bake made and that changed since is not
// overwritten: the model `rel` and the pictures of its documents are baked again instead. Returns warnings.
Result<std::vector<std::string>> apply_paint_step(const std::string& projectDir, const std::string& rel,
                                                  const std::vector<PaintFileChange>& files, bool forward);

}  // namespace fa
