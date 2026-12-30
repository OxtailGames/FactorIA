#pragma once

// The vehicle tools as a section of the Inspector (a Vehicle or one of its wheels is selected): graphs of what it does in
// Play, its wheels from above, the curves of its engine and tyres, the values tuned while driving and the report of
// vehicle.tune_report, each in a fold of its own, over the editor's own toolkit. The recording, the writes and the lines
// in the viewport are vehicle_tool.cpp. What the section asks of the editor (or of a test) is VehicleHost.

#include <array>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/runtime/vehicle_telemetry.h"
#include "fa/scene/vehicle.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/curves.h"
#include "tool_parts.h"
#include "undo_stack.h"
#include "vehicle_panel_model.h"

namespace fa::editor {

// What the section and the recording keep between frames.
struct VehiclePanelState {
    std::string vehicle;  // id of the vehicle the section last showed
    Entity ownEntity = kNullEntity;
    std::shared_ptr<VehicleRecording> own;        // the recording the section started, and stops
    std::shared_ptr<VehicleRecording> recording;  // what the graphs show: kept after Stop
    std::string recordingOf;                      // the id it is of
    // Moves when the live values are to be drawn again, at most kVehicleLiveHz times a second.
    std::uint64_t sample = 0;
    std::uint64_t sampled = 0;  // recording->total() at the last move
    double sampledAt = -1.0;
    bool refused = false;   // the selected vehicle could not be recorded
    float seconds = 10.0f;  // the window of the graphs
    int wheelChannel = 0;
    std::string tyreWheel;                      // id of the wheel whose tyre curves are shown; empty: the first
    std::map<std::string, VehicleEdits> edits;  // made while playing and not applied yet, by scene; never an empty one
    Json report;                                // of reportOf, in reportScene
    std::string reportOf, reportScene;
    std::string checkingOf, checkingScene;            // the report a thread is working out (empty: none)
    EditGesture typed;                                // a tuned number being dragged or typed
    std::map<std::string, VehicleEdits> typedBefore;  // the kept changes as they were when it began
    std::vector<Json> typedStart;                     // the writes that put back what it changed
};

inline constexpr double kVehicleLiveHz = 10.0;
inline constexpr double kVehicleRecordSeconds = 30.0;

struct VehicleWheelRef {
    std::string id, name;
    const Wheel* wheel = nullptr;
};

struct VehicleHost {
    VehiclePanelState* state = nullptr;
    bool playing = false;
    std::string scene;       // the open one
    std::string worldScene;  // the one the world is in (a game may change it)
    std::string id;          // the vehicle's entity
    const Vehicle* vehicle = nullptr;
    const VehicleLayout* layout = nullptr;        // null: it has no wheels
    std::vector<VehicleWheelRef> wheels;          // of the layout, in its order
    const VehicleRecording* recording = nullptr;  // of this vehicle
    std::uint64_t revision = 0;                   // moves when the vehicle or a wheel of it may be another
    std::function<Json(const std::string& id, const char* component)> component;
    std::function<std::string(const std::string& id)> nameOf;  // "" for an entity that is gone
    // One value of the Vehicle, or of the Wheel of every id: one undo step until tuneEnd.
    std::function<void(const std::vector<std::string>& ids, const char* component, const char* field, float value)>
        tune;
    std::function<void(bool cancel)> tuneEnd;
    std::function<void()> apply, check;
    std::function<void(const std::string& scene)> discard;
    ToolNamed named;
};

class VehicleSection {
public:
    void declare(toolui::Ui& ui, const VehicleHost& host);
    void open() { open_ = true; }
    // True while the section and a fold that shows live values are open: what the recording is made for.
    bool live() const { return open_ && (graphsOpen_ || wheelsOpen_ || curvesOpen_); }

    static constexpr int kGraphPoints = 180;
    static constexpr std::size_t kListedChanges = 24;  // of the kept changes; the rest are counted

private:
    class Curve final : public toolui::CurveModel {
    public:
        std::size_t curve_count() const override { return 1; }
        toolui::CurveInfo curve(std::size_t) const override;
        std::uint64_t revision() const override { return 1; }
        std::uint64_t curve_revision(std::size_t) const override { return revision_; }
        std::size_t key_count(std::size_t) const override { return points_.size(); }
        toolui::CurveKeyPoint key(std::size_t, std::size_t k) const override;
        void sample(std::size_t, std::span<const double> times, std::span<double> values) const override;
        // A new picture and the whole of it in sight when `points` are others.
        void set(std::vector<Vec2> points, std::string name, int palette);

        toolui::CanvasView view;

    private:
        std::vector<Vec2> points_;
        std::string name_;
        int palette_ = 0;
        std::uint64_t revision_ = 1;
    };

    struct Graph {
        std::vector<std::vector<float>> series;
        std::vector<std::string> names;
        GraphRange range;
    };
    static constexpr std::size_t kGraphs = 7;  // six of the chassis and one of the wheels

    void fold(toolui::Ui& ui, const VehicleHost& host, const char* key, const toolui::Text& name, bool& open);
    void declare_status(toolui::Ui& ui, const VehicleHost& host);
    void declare_changes(toolui::Ui& ui, const VehicleHost& host);
    void declare_graphs(toolui::Ui& ui, const VehicleHost& host);
    void declare_wheels(toolui::Ui& ui, const VehicleHost& host);
    void declare_curves(toolui::Ui& ui, const VehicleHost& host);
    void declare_tune(toolui::Ui& ui, const VehicleHost& host);
    void declare_report(toolui::Ui& ui, const VehicleHost& host);
    void read_graphs(const VehicleHost& host);

    bool open_ = true, graphsOpen_ = true, wheelsOpen_ = false, curvesOpen_ = false, tuneOpen_ = false,
         reportOpen_ = false;
    std::string discarding_;  // the scene whose kept changes are asked about

    std::array<Graph, kGraphs> graphs_;
    std::uint64_t graphsSample_ = ~std::uint64_t(0);
    float graphsSeconds_ = 0.0f;
    int graphsChannel_ = -1;
    const VehicleRecording* graphsOf_ = nullptr;
    std::uint64_t graphsRevision_ = 0;

    std::array<Curve, 4> curves_;  // torque, power, grip along, grip across
};

}  // namespace fa::editor
