// The Voxel panel (Panels > Voxel) on the editor's own toolkit: a voxel document (*.voxel.json,
// docs/modeling/MODELING_VOXELS.md) as its info, a palette, lists of layers and of frames, and one Y layer of the selected
// layer and frame as a picture to paint on. The panel never writes the file: every edit is a voxel.* command (VoxelHost::run),
// so an AI can make the same edit, and each edit is one step of the editor's Undo. A stroke collects its cells (VoxelStroke)
// and is sent as one voxel.set when the button is released; Escape or the window losing the keyboard gives it up.
#pragma once

#include <array>
#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/image.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "image_picture.h"
#include "voxel_ui.h"

namespace fa::editor {

// What the panel asks of the editor (or of a test).
struct VoxelHost {
    VoxelUi* state = nullptr;       // the open document and what is picked in it, shared with the viewport tool
    bool editable = false;          // the game is not running
    bool baking = false;            // a bake reads the document
    std::uint64_t focusLosses = 0;  // grows each time the window loses the keyboard: an open stroke is given up
    std::function<void(const std::string& path)> open;
    std::function<void()> reload;
    std::function<void(const std::string& command, const Json& args)> run;  // one voxel.* command, with its undo step
    std::function<void()> bake, cancelBake;
};

Json voxel_panel_strings();

class VoxelPanel {
public:
    explicit VoxelPanel(PictureStore& store);

    void declare(toolui::Ui& ui, const VoxelHost& host);
    void focus_canvas() { wantsCanvas_ = true; }
    // Another project: what was shown goes.
    void forget();

    // The widgets of the last build by a stable name ("vox:canvas", "vox:palette", ...).
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    float cell_size() const { return cell_; }
    // Where a cell's middle is in the slice canvas, logical units from its top left corner.
    Vec2 cell_middle(int x, int z) const {
        return {origin_.x + (static_cast<float>(x) + 0.5f) * cell_, origin_.y + (static_cast<float>(z) + 0.5f) * cell_};
    }

    static constexpr std::size_t kComposeCells = std::size_t{1} << 17;  // cells of the slice composed in one build

private:
    class Swatches final : public toolui::ThumbnailSource {
    public:
        std::optional<toolui::Thumbnail> thumbnail(const std::string& key) override;
        std::uint32_t view = 0;
        float u0 = 0.0f, u1 = 1.0f, v0 = 0.0f, v1 = 1.0f;
    };

    void mark(const char* name, std::string id);
    void note(toolui::Ui& ui, std::string_view key, const toolui::Text& text, bool bad = false);
    void declare_open(toolui::Ui& ui, const VoxelHost& host);
    void declare_info(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc);
    void declare_palette(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc);
    void declare_layers(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc);
    void declare_frames(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc);
    void declare_tool(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc);
    // `height`: of the canvas in logical units, 0 to take what is left.
    void declare_slice(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc, float height);
    void slice_input(const VoxelHost& host, const VoxelDoc& doc, const toolui::Response& r);
    void update_slice(toolui::Ui& ui, const VoxelHost& host, const VoxelDoc& doc);
    void update_swatches(const VoxelUi& u, const VoxelDoc& doc);
    void run(const VoxelHost& host, std::string command, Json args);
    // Before what was pressed in the same build: a text given up by a press on Remove is about what it was typed for.
    void run_first(const VoxelHost& host, std::string command, Json args);

    std::vector<std::pair<std::string, std::string>> nodes_;
    std::vector<std::function<void()>> later_;  // commands, run when the panel is declared: they reload the document
    bool wantsCanvas_ = false;
    std::string canvasId_;
    std::string shownPath_;  // the document the view and the fields below belong to

    // the slice as a picture of one pixel per cell
    ImagePicture slice_;
    Image sliceImage_;
    struct SliceKey {
        std::uint64_t version = 0, ghost = 0;
        int frame = -1, layer = -1, y = -1;
        bool stroke = false;
        bool operator==(const SliceKey&) const = default;
    };
    SliceKey sliceKey_;
    int composeRow_ = 0;       // the next row to compose; sz when done
    std::size_t painted_ = 0;  // cells of the open stroke already in the picture
    std::uint64_t ghostSerial_ = 0;
    bool draggingY_ = false;

    // the view of the slice: the side of a cell and where cell (0, 0) starts, logical units
    float cell_ = 12.0f;
    Vec2 origin_{};
    bool fitNext_ = true;
    bool moved_ = false;  // the user zoomed or panned: the view is no longer fitted to the canvas
    float canvasW_ = 0.0f, canvasH_ = 0.0f;
    std::uint64_t strokeLosses_ = 0;

    // the palette
    ImagePicture swatchPicture_;
    Image swatchImage_;
    std::uint64_t swatchVersion_ = ~std::uint64_t{0};
    Swatches swatches_;
    toolui::VectorModel colours_;
    toolui::Selection colourSelection_;
    int shownColour_ = -1;
    int editingMaterial_ = 0;  // the palette index whose sliders are held, 0 none
    VoxelMaterial material_{};

    toolui::VectorModel layers_, frames_;
    std::uint64_t listsVersion_ = ~std::uint64_t{0};
    toolui::Selection layerSelection_, frameSelection_;
    int nameLayer_ = 0;  // the layer the name field shows
};

}  // namespace fa::editor
