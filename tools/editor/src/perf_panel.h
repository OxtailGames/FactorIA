// The Performance panel (docs/editor/EDITOR_REVIEW.md, "Panels > Performance"): what a frame of the game costs, the editor's own
// interface apart from it, the last frames as a graph that can be held still, looked at and compared, and the tables of
// systems, scripts, threads, post-processing and, with a session, the network. It asks its host for everything else and
// knows no editor: tools/editor/tests/perf_panel_tests.cpp covers it.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/plot.h"
#include "network_model.h"
#include "perf_model.h"

namespace fa::editor {

const Json& perf_strings();

struct PerfDevice {
    int id = 0;
    std::string name;
};

struct PerfHost {
    const ProfilerView* view = nullptr;
    bool playing = false;
    double now = 0.0;  // the editor's clock, seconds
    // What is linked with project.live; asked once a turn while the panel is in sight.
    std::function<std::vector<PerfDevice>()> devices;
    // net.info or net.stats of the game played here (device < 0) or of a linked one; it never waits.
    std::function<std::shared_ptr<DeviceCall>(int device, const std::string& command)> ask;
    std::function<int()> workers;  // the job system's worker threads
    bool inlineJobs = false;       // every job runs on the main thread
    std::function<bool(const std::string& id)> hasEntity;
    std::function<void(const std::string& id)> selectEntity;
    std::string selectedEntity;
};

// The rows of one of the panel's tables, kept as they are shown: another revision only when a row is another one.
class PerfRows final : public toolui::TableModel {
public:
    struct Row {
        std::string key;
        std::vector<std::string> cells;  // in the order of `columns`
        std::string hint;                // what the pointer resting on the row says
        float share = -1.0f;             // of a column drawn as a bar, 0 to 1
        bool operator==(const Row&) const = default;
    };
    std::vector<std::string> columns;

    void set(std::vector<Row> rows);
    const std::vector<Row>& rows() const { return rows_; }
    std::size_t count() const override { return rows_.size(); }
    std::string key(std::size_t row) const override { return rows_[row].key; }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t row) const override { return rows_[row].cells.empty() ? "" : rows_[row].cells[0]; }
    std::string cell(std::size_t row, std::string_view column) const override;
    std::string tip(std::size_t row) const override { return rows_[row].hint; }
    std::uint64_t revision() const override { return revision_; }

private:
    std::vector<Row> rows_;
    std::uint64_t revision_ = 0;
};

class PerfPanel {
public:
    static constexpr double kEvery = 0.1;  // while the game runs, the numbers are taken 10 times a second at most
    static constexpr std::size_t kNetRows = 100;  // the entities or fields listed

    PerfPanel();
    // One build of the panel, in front.
    void declare(toolui::Ui& ui, const PerfHost& host);
    // Once a turn while the panel is in sight: asks for the network's numbers when they are due. In how many seconds it
    // has something to do again; < 0: not on its own, a still window stays still.
    double tick(const PerfHost& host);
    bool recording() const { return record_; }  // the frames are kept while the panel is out of sight too
    void set_recording(bool on) { record_ = on; }
    bool frozen() const { return frozen_; }
    void resume();
    void freeze_worst();  // holds the graph still with the slowest frame of it chosen
    void pin();           // what is chosen is what the next choice is compared with
    void unpin();
    const PerfCut& cut() const { return cut_; }  // what is chosen; frames 0: nothing
    const PerfCut& pinned() const { return pinned_; }
    void choose(std::size_t first, std::size_t last);  // of the frames shown; holds the graph still
    const PerfHistory& shown() const { return drawn_.history; }
    const std::string& tab() const { return tab_; }
    void open_tab(std::string tab);  // "systems", "threads", "post", "network"
    bool network_offered() const;    // there is a session, one just ended, or a device to measure
    const NetworkModel& network() const { return net_; }
    int network_source() const { return source_; }
    void forget_project();
    // The nodes of the last build, by what an autotest and an agent call them.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }

private:
    void take(const PerfHost& host);
    void highlight(const std::string& entity);
    void declare_toolbar(toolui::Ui& ui);
    void declare_frames(toolui::Ui& ui, const PerfHost& host);
    void declare_chosen(toolui::Ui& ui);
    void declare_numbers(toolui::Ui& ui, const PerfHost& host);
    void declare_tabs(toolui::Ui& ui, const PerfHost& host);
    void declare_network(toolui::Ui& ui, const PerfHost& host);
    void node(std::string name, std::string id) { nodes_.emplace_back(std::move(name), std::move(id)); }

    // What is drawn, the graph and every figure: a copy of the view, taken kEvery seconds at most, not while held still.
    ProfilerView drawn_;
    std::vector<PerfScriptName> names_;
    std::vector<float> gameLine_, editorLine_;
    std::uint64_t graphRevision_ = 0, taken_ = 0;
    double takenAt_ = -1.0;
    bool stale_ = true;  // take again whatever the clock says
    bool hovering_ = false, frozen_ = false, record_ = false;
    std::optional<toolui::PlotRange> selection_;
    PerfCut cut_, pinned_, average_;

    PerfRows systems_, scripts_, threads_, post_, peers_, traffic_, compare_;

    std::string tab_ = "systems";

    NetworkFeed feed_;
    NetworkModel net_;
    std::vector<PerfDevice> devices_;
    int source_ = -1;  // a linked device; -1: the game played here
    bool asked_ = false, netStale_ = true, showFields_ = false;
    double netAt_ = -1.0;
    NetSort sort_ = NetSort::Rate;
    toolui::Selection trafficPicked_;

    std::vector<std::pair<std::string, std::string>> nodes_;
};

}  // namespace fa::editor
