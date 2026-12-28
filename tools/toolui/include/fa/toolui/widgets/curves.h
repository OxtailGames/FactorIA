// A curve editor on the canvas (docs/design/TOOLUI_CANVAS.md, "The curve editor"): several curves of keys over time, with
// tangent handles, box selection, moving and scaling many keys, snapping, fit, a background strip and number fields for the
// selected keys. The curves are the host's: the widget reads them through CurveModel, draws them with the model's own
// evaluation (the engine's, so the picture is what plays) and reports what was done to them.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/canvas.h"

namespace fa::toolui {

inline constexpr std::size_t kMaxCurves = 256;
inline constexpr std::size_t kMaxCurveEditorKeys = kMaxCanvasItems;  // of all the curves together

// How a key goes on to the next one.
enum class CurveSegment : std::uint8_t { Linear, Step, Smooth, Bezier, Ease };
// Where the slopes of a bezier key come from: its neighbours, one given slope, or one each side.
enum class CurveHandles : std::uint8_t { Auto, Free, Broken };

// What a person picks for a key: Auto, Free and Broken are a bezier segment with those handles; the others are the
// segment and leave the handles as they are. The bits of CurveInfo::modes are 1 << mode.
enum class CurveMode : std::uint8_t { Auto, Free, Broken, Linear, Step, Smooth };
inline constexpr std::uint32_t kAllCurveModes = 0x3Fu;
constexpr std::uint32_t curve_mode_bit(CurveMode m) { return 1u << std::uint32_t(m); }

struct CurveKeyPoint {
    std::uint32_t id = 0;  // of this key, in its curve: it stays when the key moves past others
    double t = 0.0, value = 0.0;
    double in = 0.0, out = 0.0;  // slopes (value per unit of t) arriving and leaving, of a bezier segment
    CurveSegment segment = CurveSegment::Linear;
    CurveHandles handles = CurveHandles::Auto;
    friend bool operator==(const CurveKeyPoint&, const CurveKeyPoint&) = default;
};

struct CurveInfo {
    std::string key, name;  // the key is unique among the curves
    int palette = -1;       // -1: the colour of text; 0 to 6: a colour of code of the theme (x, y, z...)
    bool editable = true;
    std::uint32_t modes = kAllCurveModes;  // what a key of it can be, curve_mode_bit()
};

class CurveModel : public ModelLife {
public:
    virtual ~CurveModel() = default;
    virtual std::size_t curve_count() const = 0;
    virtual CurveInfo curve(std::size_t i) const = 0;
    // Changes when the curves are others, or their names, colours or modes.
    virtual std::uint64_t revision() const = 0;
    // Changes when the keys of curve `i` are others: only that curve is read again.
    virtual std::uint64_t curve_revision(std::size_t i) const = 0;
    virtual std::size_t key_count(std::size_t i) const = 0;
    virtual CurveKeyPoint key(std::size_t i, std::size_t k) const = 0;  // rising in t
    // The value of curve `i` at each of `times` (rising), as what plays it computes it. `values` is as long as `times`.
    virtual void sample(std::size_t i, std::span<const double> times, std::span<double> values) const = 0;
    // The times a key of curve `i` may have, and the least two of its keys are apart.
    virtual double min_time(std::size_t) const { return -kCanvasLimit; }
    virtual double max_time(std::size_t) const { return kCanvasLimit; }
    virtual double min_gap(std::size_t) const { return 0.001; }
};

// What a key is to be, all of it.
struct CurveKeyState {
    std::size_t curve = 0;  // in the model, as it is at this report
    CurveKeyPoint key;
};

// One edit of one or many keys. A host keeps what is there at `started`, gives the keys these states at every report,
// makes one step of Undo at `ended`; at `cancelled` the states are the ones from before. A step typed, nudged or picked
// is started and ended at once. A step that changes nothing is not reported. A gesture whose keys are taken out of the
// model is cancelled once, with the states of those still there.
struct CurveEdit {
    bool started = false, ended = false, cancelled = false;
    std::span<const CurveKeyState> keys;  // good until the next build of the widget
    std::string_view target{};            // Ui::edit_target() when the gesture began, as long as `keys`
};

// A key asked for. The slopes are those the curve has there, so that between neighbours whose handles are free or
// broken a bezier curve keeps its shape. A neighbour with automatic handles takes its slope from the keys beside it,
// this one included, so its side of the curve may change.
struct CurveAdd {
    std::size_t curve = 0;
    CurveKeyPoint key;  // without an id: the host gives one
};
struct CurveRemove {
    std::size_t curve = 0;
    std::uint32_t id = 0;
};

struct CurveEditorProps {
    Text name;
    const CurveModel* model = nullptr;
    // x is time and y values, both zoomed on their own; y grows upwards. Null: the widget keeps it. A view nobody has
    // touched shows all the keys at first.
    CanvasView* view = nullptr;
    Selection* selection = nullptr;  // of curve_key_name(); null: the widget keeps it
    // Another value whenever the host changed selection->keys (CanvasViewProps::selectionRevision). 0: they are
    // compared at every build, which with tens of thousands of keys selected is worth saving.
    std::uint64_t selectionRevision = 0;
    double fps = 0.0;                // over 0: moved keys land on frames of this many a second (Alt: not)
    bool snapValues = false;         // and on the lines of the grid of values (Alt: not)
    std::optional<double> playhead;  // a line at this time
    bool fields = true;              // the number fields and the mode of the selected keys under the picture
    bool takesWheel = true;          // false: the wheel scrolls what holds the editor, and neither zooms nor pans
    // A band under the ruler of the times for the host to draw (markers, a gradient, a waveform): `area` is in pixels
    // of the canvas, painter.transform() says where a time is. `stripRevision` changes when what it draws does.
    std::function<void(CanvasPainter& painter, const Rect& area)> strip;
    float stripHeight = 20.0f;  // logical units
    std::uint64_t stripRevision = 0;
    Text placeholder;  // shown while there are no keys
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

struct CurveEditorResult : WidgetResult {  // `changed`: what is selected is another set
    std::optional<CurveEdit> edit;
    std::optional<CurveAdd> add;
    std::vector<CurveRemove> remove;       // Delete was pressed
    std::optional<CanvasContext> context;  // key: curve_key_name() or empty
    bool viewChanged = false;
    std::size_t visible = 0;  // the keys this build drew
};

// The key of a key in a Selection, in CanvasContext and in the registry ("<widget>/view/<name>").
std::string curve_key_name(std::string_view curve, std::uint32_t id);

// Pointer: a click selects, a drag on keys moves the selected ones (Shift: along one axis), on the empty canvas a box;
// the handles of a selected bezier key set its slopes (Alt: each side on its own); the handles of the box around several
// selected keys scale them; a double click adds a key; the wheel zooms. Keyboard: the canvas's (arrows move the selected
// keys, Alt+arrows go to the next one, Delete removes, Mod+A selects all, F fits), 1 to 6 pick the mode (auto, free,
// broken, linear, step, smooth), N adds a key at the playhead or the middle, [ and ] scale the times of the selection
// (Shift: the values).
CurveEditorResult curve_editor(Ui& ui, std::string_view key, const CurveEditorProps& props);

}  // namespace fa::toolui
