#pragma once
// The sheet of keys of the Animation panel (frame clips and 3D bone clips): a ruler, lanes of markers on top, a column of
// names at the left and one row of keys per track, drawn on the toolkit's canvas. Only the rows and the keys in sight are
// drawn, and keys closer than a pixel are one mark, so what it costs follows the screen and not the clip.
//
// The sheet owns the view and the pointer's gesture; what there is, what is selected and what an edit does is the
// host's (SheetHost).
#include <array>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/canvas.h"

namespace fa::editor {

enum class SheetShape : std::uint8_t { Diamond, Square, Circle, Hexagon };

struct SheetKeys {
    std::vector<double> t;          // seconds, rising
    std::vector<SheetShape> shape;  // of each; empty: diamonds
};

struct SheetRow {
    std::string name;     // what the autotest calls its label ("" none)
    std::string keyName;  // its keys are "<keyName>:<ms>" for the autotest ("" none)
    std::string label, sub;
    int indent = 0;
    bool header = false, open = true, picked = false;
    int colour = -1;                            // a colour of code of the theme (0..6); -1: the text's
    std::vector<std::array<double, 2>> stance;  // bars behind the keys, seconds
    int track = -1, group = -1;                 // the host's own numbers
};

struct SheetLaneItem {
    double t = 0.0;
    std::string name, label;
    int colour = -1;
    bool faint = false;
};

struct SheetLane {
    std::string name, label;
    toolui::Text tooltip;
    std::vector<SheetLaneItem> items;  // by time
    int selected = -1;
};

struct SheetData {
    std::vector<SheetRow> rows;
    std::vector<SheetLane> lanes;
    double duration = 1.0;
    int fps = 0;                  // lines of the frame grid; 0: none
    std::string ruler, playhead;  // what the autotest calls them
};

// Where the dragged keys go.
struct SheetMove {
    double dt = 0.0, scale = 1.0, anchor = 0.0;
    double at(double t) const { return anchor + (t - anchor) * scale + dt; }
    bool still() const { return dt == 0.0 && scale == 1.0; }
};

class SheetHost {
public:
    virtual ~SheetHost() = default;
    virtual const SheetKeys& keys(std::size_t row) = 0;
    // Whether any of the keys [first, last) of a row is selected.
    virtual bool selected(std::size_t row, std::size_t first, std::size_t last) const = 0;
    virtual double snapped(double t) const = 0;
    virtual void scrub(double t) = 0;
    // A press on a key. True: a drag may follow and moves what is selected.
    virtual bool pick_key(std::size_t row, std::size_t key, bool shift) = 0;
    virtual void narrow_key(std::size_t, std::size_t) {}  // let go without a drag on a key that was selected
    virtual SheetMove move(double dt, bool scale) = 0;    // the preview of a drag
    virtual void commit_move(const SheetMove& move) = 0;
    virtual void box(std::size_t firstRow, std::size_t lastRow, double t0, double t1, bool add) = 0;
    virtual void click_empty(int row, double t, bool shift) = 0;  // row -1: under the last one
    virtual void click_row(std::size_t row, bool shift, bool fold) = 0;
    virtual void double_row(std::size_t, double) {}
    virtual void pick_lane(std::size_t lane, int item) = 0;  // -1: the empty lane
    virtual void move_lane(std::size_t lane, std::size_t item, double t) = 0;
    virtual void double_lane(std::size_t lane, int item, double t) = 0;
    // A key the sheet did not use (Delete, Space, arrows...). True: it was the host's.
    virtual bool sheet_key(const toolui::FieldInput& input) = 0;
    virtual void escape_drag() {}
};

struct SheetHit {
    enum class Kind { None, Ruler, Lane, LaneItem, RowName, Key, Row, Below };
    Kind kind = Kind::None;
    int row = -1, key = -1, lane = -1, item = -1;
    double t = 0.0;
    bool fold = false;
};

struct SheetProps {
    toolui::Text name, tooltip;
    double playhead = 0.0;
    bool canEdit = true;
    float gutter = 220.0f;  // logical units of the column of names
    double minPps = 8.0, maxPps = 4000.0;
    toolui::Layout layout;
};

class AnimSheet final : public toolui::CanvasTool {
public:
    static constexpr float kRuler = 22.0f, kLane = 18.0f, kRow = 20.0f;

    SheetData data;
    SheetHost* host = nullptr;
    void changed() { ++stamp_; }  // data, or what is selected, is another
    void fit() {
        fit_ = true;
        ++stamp_;
    }

    // Declares the canvas and its playhead. The result's context is a right press; hit() says on what.
    toolui::CanvasViewResult declare(toolui::Ui& ui, std::string_view key, const SheetProps& props);

    const std::string& node_id() const { return id_; }
    SheetHit hit(toolui::CanvasPoint at) const;
    // The rectangle, in pixels of the window, of a thing the autotest names; nullopt when it is not there. One out of
    // sight is scrolled to.
    std::optional<Rect> rect_of(std::string_view name, bool scrollTo);
    // The names of what is in view (ruler, playhead, lanes, their items, rows, keys), at most `cap` keys.
    std::vector<std::string> visible_names(std::size_t cap);
    float pixel_x(double t) const { return rect_.x + static_cast<float>((t - view_.x) * view_.zoomX) * scale_; }
    bool dragging() const { return drag_ != Drag::None; }
    bool moving() const { return drag_ == Drag::Keys && !move_.still(); }
    void cancel();

    double pps() const { return view_.zoomX; }
    double view_start() const { return view_.x + gutter_ / std::max(1e-9, view_.zoomX); }  // time at the names' edge
    void zoom(double factor);
    std::size_t keys_drawn() const { return keysDrawn_; }
    std::size_t rows_drawn() const { return rowsDrawn_; }
    std::uint64_t pictures() const { return pictures_; }

    bool press(toolui::CanvasPoint at, std::uint8_t modifiers, int presses) override;
    void drag(toolui::CanvasPoint at, bool ended, bool cancelled) override;
    bool key(const toolui::FieldInput& input) override;
    bool first_key(const toolui::FieldInput& input) override;
    bool wants_escape() const override { return drag_ != Drag::None; }
    std::uint64_t drawn() const override { return stamp_; }

private:
    enum class Drag { None, Scrub, Keys, Box, Lane };
    float top() const { return kRuler + kLane * static_cast<float>(data.lanes.size()); }
    void paint(toolui::CanvasPainter& painter);
    void paint_keys(toolui::CanvasPainter& painter, std::size_t row, float y);
    void head(toolui::Ui& ui, const toolui::CanvasTransform& transform, double t);

    std::uint64_t stamp_ = 1, pictures_ = 0;
    std::string id_;
    toolui::CanvasView view_;
    toolui::VectorCanvasModel noItems_;
    bool fit_ = true;
    float gutter_ = 220.0f;
    double width_ = 0.0, height_ = 0.0;  // of the canvas, logical units
    Rect rect_;                          // of the canvas, pixels
    float scale_ = 1.0f;
    double minPps_ = 8.0, maxPps_ = 4000.0;
    bool canEdit_ = true;

    Drag drag_ = Drag::None;
    toolui::CanvasPoint from_, to_;
    std::uint8_t mods_ = 0;
    SheetHit pressed_;
    bool wasSelected_ = false, travelled_ = false;
    SheetMove move_;
    double laneT_ = 0.0, playhead_ = 0.0;

    std::shared_ptr<const toolui::Canvas> head_;
    std::size_t keysDrawn_ = 0, rowsDrawn_ = 0;
};

}  // namespace fa::editor
