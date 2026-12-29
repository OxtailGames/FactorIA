#include "perf_panel.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <limits>

#include "fa/core/profiler.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/tabs.h"

namespace fa::editor {

using toolui::operator""_k;
using toolui::literal_text;

namespace {

constexpr float kRow = 26.0f;  // of a table's row, about
constexpr std::size_t kRowsInSight = 12;
constexpr double kNetEvery = NetworkFeed::kEvery;

std::string ms3(double v) { return std::format("{:.3f}", v); }
std::string ms2(double v) { return std::format("{:.2f}", v); }
std::string one(double v) { return std::format("{:.1f}", v); }
std::string rate(double bytesPerSecond) {
    return bytesPerSecond >= 1024.0 ? std::format("{:.1f} KB/s", bytesPerSecond / 1024.0)
                                    : std::format("{:.0f} B/s", bytesPerSecond);
}
double megabytes(std::uint64_t bytes) { return double(bytes) / (1024.0 * 1024.0); }

std::string say(toolui::Ui& ui, const toolui::Text& text) { return ui.strings().resolve(text); }

toolui::TableColumn column(const char* key, toolui::Text name, float width) {
    toolui::TableColumn c;
    c.key = key;
    c.name = std::move(name);
    c.width = width;
    c.sortable = false;
    return c;
}

// A line of text that wraps, under its own key.
void line(toolui::Ui& ui, std::string_view key, const std::string& text, bool dim = false, toolui::Text tip = {}) {
    toolui::LabelProps p;
    p.text = literal_text(text);
    p.wrap = true;
    p.dim = dim;
    p.tooltip = std::move(tip);
    p.layout.shrink = 0.0f;
    toolui::label(ui, key, p);
}

}  // namespace

// ---- Rows --------------------------------------------------------------------------------------------------------------

void PerfRows::set(std::vector<Row> rows) {
    if (rows == rows_) return;
    rows_ = std::move(rows);
    ++revision_;
}

std::optional<std::size_t> PerfRows::index_of(std::string_view key) const {
    for (std::size_t i = 0; i < rows_.size(); ++i)
        if (rows_[i].key == key) return i;
    return std::nullopt;
}

std::string PerfRows::cell(std::size_t row, std::string_view column) const {
    for (std::size_t c = 0; c < columns.size() && c < rows_[row].cells.size(); ++c)
        if (columns[c] == column) return rows_[row].cells[c];
    return {};
}

// ---- State -------------------------------------------------------------------------------------------------------------

PerfPanel::PerfPanel() {
    gameLine_.reserve(kPerfHistory);
    editorLine_.reserve(kPerfHistory);
    systems_.columns = {"system", "ms", "share"};
    scripts_.columns = {"class", "script", "ms", "calls"};
    threads_.columns = {"thread", "jobMs", "jobs", "busy", "slowest"};
    post_.columns = {"pass", "gpu", "cpu"};
    peers_.columns = {"peer", "in", "out", "roundTrip", "loss", "values", "path"};
    compare_.columns = {"what", "chosen", "other", "diff"};
}

void PerfPanel::choose(std::size_t first, std::size_t last) {
    if (shown_.size() == 0) return;
    last = std::min(last, shown_.size() - 1);
    first = std::min(first, last);
    frozen_ = true;
    selection_ = toolui::PlotRange{first, last};
    cut_ = perf_cut(shown_, names_, first, last);
    average_ = perf_cut(shown_, names_, 0, shown_.size() - 1);
    stale_ = true;
}

void PerfPanel::freeze_worst() {
    if (shown_.size() == 0) return;
    const std::size_t at = shown_.worst();
    choose(at, at);
}

void PerfPanel::resume() {
    frozen_ = false;
    selection_.reset();
    cut_ = {};
    stale_ = true;
}

void PerfPanel::pin() {
    if (cut_.frames == 0) return;
    pinned_ = cut_;
    stale_ = true;
}

void PerfPanel::unpin() {
    pinned_ = {};
    stale_ = true;
}

void PerfPanel::open_tab(std::string tab) {
    tab_ = std::move(tab);
    netStale_ = true;
    stale_ = true;
}

bool PerfPanel::network_offered() const {
    const std::string role = net_.role();
    return source_ >= 0 || !devices_.empty() || role == "server" || role == "client" || !net_.disconnected().empty();
}

void PerfPanel::forget_project() {
    resume();
    unpin();
    shown_.clear();
    names_.clear();
    gameLine_.clear();
    editorLine_.clear();
    ++graphRevision_;
    taken_ = 0;
    takenAt_ = -1.0;
    feed_.reset();
    net_.clear();
    source_ = -1;
    asked_ = false;
    netStale_ = true;
    trafficPicked_ = {};
}

double PerfPanel::tick(const PerfHost& host) {
    devices_ = host.devices ? host.devices() : std::vector<PerfDevice>{};
    if (source_ >= 0 &&
        std::none_of(devices_.begin(), devices_.end(), [this](const PerfDevice& d) { return d.id == source_; })) {
        source_ = -1;  // it went away
        feed_.reset();
        net_.clear();
        netStale_ = true;
    }
    if (!host.ask) return -1.0;
    const std::string role = net_.role();
    const bool goesOn = source_ >= 0 || host.playing || role == "server" || role == "client";
    // With nothing going on it still asks in a frame that runs anyway, when a question is due: a session made by a
    // command shows then, and a still window stays still.
    feed_.tick(
        host.now, [this, &host](const std::string& command) { return host.ask(source_, command); }, net_);
    asked_ = true;
    return goesOn ? feed_.until_next(host.now) : -1.0;
}

// ---- What is shown -----------------------------------------------------------------------------------------------------

void PerfPanel::take(const PerfHost& host) {
    const ProfilerView& v = *host.view;
    if (v.frames < taken_) stale_ = true;  // another run
    // The first frames show at once; after them, ten times a second at most while the game runs.
    const bool soon = host.playing && shown_.size() > 0 && takenAt_ >= 0 && host.now - takenAt_ < kEvery;
    if (!stale_ && (v.frames == taken_ || soon)) return;
    stale_ = false;
    taken_ = v.frames;
    takenAt_ = host.now;
    if (frozen_ || (hovering_ && shown_.size() > 0)) return;
    shown_ = v.history;
    if (names_.size() != v.scripts.size() ||
        (!names_.empty() && (names_.back().className != v.scripts.back().className ||
                             names_.back().path != v.scripts.back().path)))
        names_ = v.scripts;
    gameLine_.clear();
    editorLine_.clear();
    for (std::size_t i = 0; i < shown_.size(); ++i) {
        gameLine_.push_back(shown_.at(i).totalMs);
        editorLine_.push_back(shown_.at(i).editorMs);
    }
    ++graphRevision_;
}

void PerfPanel::declare(toolui::Ui& ui, const PerfHost& host) {
    nodes_.clear();
    if (!host.view) return;
    take(host);

    const std::string area = ui.child_id("");
    toolui::ScrollAreaProps page;
    page.name = "editor.perf.title"_k;
    page.layout.grow = 1.0f;
    page.layout.paddingX = page.layout.paddingY = toolui::Space::X8;
    page.layout.gap = toolui::Space::X4;
    toolui::scroll_area(ui, "page", page, [&] {
        declare_toolbar(ui);
        declare_frames(ui, host);
        declare_numbers(ui, host);
        declare_tabs(ui, host);
    });
}

void PerfPanel::declare_toolbar(toolui::Ui& ui) {
    ui.row("top", toolui::Layout{.gap = toolui::Space::X4, .align = toolui::Align::Center, .wrap = true});
    const std::string area = ui.child_id("");

    toolui::ButtonProps hold;
    hold.name = "editor.perf.freeze"_k;
    hold.style = toolui::ButtonStyle::Toggle;
    hold.on = frozen_;
    hold.tooltip = "editor.perf.freezeTip"_k;
    node("perf:freeze", area + "freeze");
    if (toolui::button(ui, "freeze", hold).clicked) {
        if (frozen_)
            resume();
        else
            frozen_ = true;
        ui.invalidate();
    }

    toolui::ButtonProps worst;
    worst.name = "editor.perf.worst"_k;
    worst.tooltip = "editor.perf.worstTip"_k;
    worst.enabled = shown_.size() > 0;
    worst.reason = "editor.perf.noFrame"_k;
    node("perf:worst", area + "worst");
    if (toolui::button(ui, "worst", worst).clicked) {
        freeze_worst();
        ui.invalidate();
    }

    toolui::ButtonProps pinButton;
    pinButton.name = "editor.perf.pin"_k;
    pinButton.tooltip = "editor.perf.pinTip"_k;
    pinButton.enabled = cut_.frames > 0;
    pinButton.reason = "editor.perf.pinNone"_k;
    node("perf:pin", area + "pin");
    if (toolui::button(ui, "pin", pinButton).clicked) {
        pin();
        ui.invalidate();
    }
    if (pinned_.frames > 0) {
        toolui::ButtonProps drop;
        drop.name = "editor.perf.unpin"_k;
        node("perf:unpin", area + "unpin");
        if (toolui::button(ui, "unpin", drop).clicked) {
            unpin();
            ui.invalidate();
        }
    }

    toolui::ButtonProps keep;
    keep.name = "editor.perf.record"_k;
    keep.style = toolui::ButtonStyle::Toggle;
    keep.on = record_;
    keep.tooltip = "editor.perf.recordTip"_k;
    node("perf:record", area + "record");
    if (const toolui::ToggleResult r = toolui::button(ui, "record", keep); r.clicked) {
        record_ = !record_;
        ui.invalidate();
    }
    ui.close();
}

void PerfPanel::declare_frames(toolui::Ui& ui, const PerfHost& host) {
    const ProfilerView& v = *host.view;
    const std::string area = ui.child_id("");
    if (shown_.size() == 0) {
        hovering_ = false;
        toolui::EmptyStateProps empty;
        empty.name = "editor.perf.emptyTitle"_k;
        empty.hint = "editor.perf.emptyHint"_k;
        empty.layout.height = 130.0f;
        empty.layout.shrink = 0.0f;
        node("perf:empty", area + "empty");
        toolui::empty_state(ui, "empty", empty);
        return;
    }
    const double fps = v.smoothFrameMs > 0 ? 1000.0 / v.smoothFrameMs : 0.0;
    const toolui::Text state = frozen_ ? toolui::Text("editor.perf.held"_k)
                               : host.playing ? toolui::Text("editor.perf.live"_k)
                                              : toolui::Text("editor.perf.stopped"_k);
    toolui::LabelProps head;
    head.text = literal_text(say(ui, toolui::Text("editor.perf.frame"_k,
                                                  Json{{"ms", ms2(v.smoothFrameMs)},
                                                       {"fps", std::format("{:.0f}", fps)}})) +
                             "  " + say(ui, state));
    head.bold = true;
    head.wrap = true;
    head.tooltip = "editor.perf.frameTip"_k;
    head.layout.shrink = 0.0f;
    node("perf:frame", area + "frame");
    toolui::label(ui, "frame", head);
    if (v.editorMs >= 0)
        line(ui, "editor",
             say(ui, toolui::Text("editor.perf.editorCost"_k,
                                  Json{{"ms", ms2(v.editorMs)}, {"panel", ms2(std::max(v.panelMs, 0.0))}})),
             true, "editor.perf.editorTip"_k);

    const float budget = static_cast<float>(v.headsetBudgetMs);
    float top = std::max(16.7f, budget);
    for (const float f : gameLine_) top = std::max(top, f);
    const std::array<toolui::PlotSeries, 2> series{
        toolui::PlotSeries{"editor.perf.game"_k, gameLine_},
        toolui::PlotSeries{"editor.perf.editorSeries"_k, editorLine_}};
    toolui::PlotProps graph;
    graph.name = "editor.perf.graph"_k;
    graph.series = series;
    graph.revision = graphRevision_;
    graph.unit = "ms";
    graph.min = 0.0f;
    graph.max = top * 1.1f;
    graph.budget = budget > 0.0f ? budget : std::numeric_limits<float>::quiet_NaN();
    graph.selection = selection_;
    graph.tooltip =
        budget > 0.0f
            ? toolui::Text("editor.perf.graphBudgetTip"_k, Json{{"frames", kPerfHistory}, {"ms", ms2(budget)}})
            : toolui::Text("editor.perf.graphTip"_k, Json{{"frames", kPerfHistory}});
    graph.layout.height = 130.0f;
    graph.layout.shrink = 0.0f;
    node("perf:graph", area + "graph");
    const toolui::PlotResult r = toolui::plot(ui, "graph", graph);
    if (hovering_ && !r.hovered) stale_ = true;
    hovering_ = r.hovered;
    // A press does not move the keyboard by itself (Shell): the arrows go on from the frame pressed.
    if (r.picked) ui.set_focus(ui.child_id("graph") + "/area");
    std::optional<toolui::PlotRange> picked = r.selection;
    if (r.picked && !picked && r.cursor >= 0)
        picked = toolui::PlotRange{std::size_t(r.cursor), std::size_t(r.cursor)};
    if ((r.selectionChanged || r.picked) && picked != selection_) {
        if (picked) {
            choose(picked->first, picked->last);
        } else {
            selection_.reset();
            cut_ = {};
        }
        ui.invalidate();
    }
    declare_chosen(ui);
}

void PerfPanel::declare_chosen(toolui::Ui& ui) {
    if (cut_.frames == 0) return;
    const std::string area = ui.child_id("");
    const PerfCut& other = pinned_.frames ? pinned_ : average_;
    line(ui, "chosen",
         cut_.frames == 1
             ? say(ui, toolui::Text("editor.perf.chosenOne"_k,
                                    Json{{"first", cut_.first}, {"ms", ms2(cut_.totalMs)}}))
             : say(ui, toolui::Text("editor.perf.chosenMany"_k, Json{{"first", cut_.first},
                                                                     {"last", cut_.last},
                                                                     {"ms", ms2(cut_.totalMs)},
                                                                     {"worst", ms2(cut_.worstMs)}})));
    line(ui, "beside",
         pinned_.frames ? say(ui, toolui::Text("editor.perf.besidePinned"_k, Json{{"first", pinned_.first},
                                                                                  {"last", pinned_.last},
                                                                                  {"ms", ms2(pinned_.totalMs)}}))
                        : say(ui, toolui::Text("editor.perf.besideAverage"_k, Json{{"ms", ms2(other.totalMs)}})),
         true);

    std::vector<PerfRows::Row> rows;
    const auto add = [&rows](std::string key, std::string what, double chosen, double beside) {
        const double d = chosen - beside;
        rows.push_back({std::move(key),
                        {std::move(what), ms3(chosen), ms3(beside), (d >= 0 ? "+" : "") + ms3(d)},
                        {},
                        -1.0f});
    };
    add("frame", say(ui, "editor.perf.rowFrame"_k), cut_.totalMs, other.totalMs);
    add("editor", say(ui, "editor.perf.rowEditor"_k), cut_.editorMs, other.editorMs);
    for (std::size_t i = 0; i < cut_.systemMs.size(); ++i)
        if (cut_.systemMs[i] >= 0.0005 || other.systemMs[i] >= 0.0005)
            add(std::string("sys:") + prof_system_name(ProfSystem(i)), prof_system_name(ProfSystem(i)),
                cut_.systemMs[i], other.systemMs[i]);
    const auto beside = [&other](const PerfCut::Script& s) {
        for (const PerfCut::Script& o : other.scripts)
            if (o.className == s.className && o.path == s.path) return o.ms;
        return 0.0;
    };
    for (const PerfCut::Script& s : cut_.scripts)
        add("script:" + s.className + "/" + s.path, s.className, s.ms, beside(s));
    compare_.set(std::move(rows));

    toolui::TableProps table;
    table.name = "editor.perf.compare"_k;
    table.model = &compare_;
    table.columns = {column("what", "editor.perf.colWhat"_k, 130.0f),
                     column("chosen", "editor.perf.colChosen"_k, 62.0f),
                     column("other", "editor.perf.colOther"_k, 62.0f),
                     column("diff", "editor.perf.colDiff"_k, 70.0f)};
    table.multiple = false;
    table.panelKeys = true;
    table.layout.height = kRow * static_cast<float>(std::min(compare_.count(), kRowsInSight) + 1) + 4.0f;
    table.layout.shrink = 0.0f;
    node("perf:compare", area + "compare");
    toolui::table(ui, "compare", table);
}

void PerfPanel::declare_numbers(toolui::Ui& ui, const PerfHost& host) {
    const ProfilerView& v = *host.view;
    const std::string area = ui.child_id("");
    if (v.framesOverScriptBudget > 0) {
        ui.row("over", toolui::Layout{.gap = toolui::Space::X4, .align = toolui::Align::Center, .wrap = true});
        toolui::BadgeProps badge;
        badge.text = "editor.perf.overBudget"_k;
        badge.tone = toolui::Tone::Warning;
        badge.tooltip = "editor.perf.scriptsOverTip"_k;
        toolui::badge(ui, "badge", badge);
        node("perf:overBudget", ui.child_id("text"));
        line(ui, "text",
             say(ui, toolui::Text("editor.perf.scriptsOver"_k, Json{{"count", v.framesOverScriptBudget},
                                                                    {"worst", ms2(v.worstOverScriptBudgetMs)},
                                                                    {"limit", ms2(v.scriptBudgetMs)}})),
             false, "editor.perf.scriptsOverTip"_k);
        ui.close();
    }
    node("perf:gpu", area + "gpu");
    line(ui, "gpu",
         v.haveGpu ? say(ui, toolui::Text("editor.perf.gpu"_k, Json{{"ms", ms2(v.gpuMs)}}))
                   : say(ui, toolui::Text("editor.perf.gpuNone"_k, Json{{"why", v.gpuReason}})),
         !v.haveGpu);
    if (v.haveLatency)
        line(ui, "latency",
             say(ui, toolui::Text("editor.perf.latency"_k,
                                  Json{{"ms", ms2(v.latencyMs)}, {"driver", v.latencyDriver}})),
             false, "editor.perf.latencyTip"_k);
    else
        line(ui, "latency", say(ui, toolui::Text("editor.perf.latencyNone"_k, Json{{"why", v.latencyReason}})), true);

    // Frame generation (M78, docs/FRAME_GENERATION.md): the engine's own readout; the editor's loop never generates, so
    // it says why.
    const Json& fg = v.frameGeneration;
    const std::string fgState = fg.is_object() ? fg.value("state", std::string("off")) : std::string("off");
    const std::string fgWhy = fg.is_object() ? fg.value("reason", std::string()) : std::string();
    if (fgState == "active" || fgState == "paused" || fgState == "measuring")
        line(ui, "fg",
             say(ui, toolui::Text("editor.perf.fg"_k,
                                  Json{{"provider", fg.value("provider", std::string("none"))},
                                       {"base", one(fg.value("baseFps", 0.0))},
                                       {"presented", one(fg.value("presentedFps", 0.0))},
                                       {"generated", fg.value("generatedFrames", std::uint64_t(0))}})),
             false, literal_text(fgWhy));
    else if (fgState == "off")
        line(ui, "fg", say(ui, "editor.perf.fgOff"_k), true, literal_text(fgWhy));
    else
        line(ui, "fg",
             fgWhy.empty() ? say(ui, toolui::Text("editor.perf.fgState"_k, Json{{"state", fgState}}))
                           : say(ui, toolui::Text("editor.perf.fgStateWhy"_k, Json{{"state", fgState}, {"why", fgWhy}})),
             true);

    if (v.haveMemory) {
        const ProfMemory& m = v.memory;
        node("perf:memory", area + "memory");
        line(ui, "memory",
             say(ui, toolui::Text("editor.perf.memory"_k,
                                  Json{{"mb", std::format("{:.0f}", megabytes(m.processBytes))},
                                       {"peak", std::format("{:.0f}", megabytes(m.peakProcessBytes))},
                                       {"js", one(megabytes(m.jsHeapBytes))}})));
        line(ui, "assets",
             say(ui, toolui::Text("editor.perf.assets"_k, Json{{"textures", one(megabytes(m.textureBytes))},
                                                               {"audio", one(megabytes(m.audioDecodedBytes))},
                                                               {"music", one(megabytes(m.musicBytes))},
                                                               {"entities", m.entities}})));
        if (m.geometryCacheBytes)
            line(ui, "caches",
                 say(ui, toolui::Text("editor.perf.caches"_k, Json{{"mb", one(megabytes(m.geometryCacheBytes))}})));
    }
}

void PerfPanel::declare_tabs(toolui::Ui& ui, const PerfHost& host) {
    const ProfilerView& v = *host.view;
    const bool network = network_offered();
    if (tab_ == "network" && !network && asked_) tab_ = "systems";
    static const std::vector<toolui::TabItem> items = {
        {"systems", "editor.perf.systems"_k},
        {"threads", "editor.perf.threads"_k, std::nullopt, "editor.perf.threadsTip"_k},
        {"post", "editor.perf.post"_k, std::nullopt, "editor.perf.postTip"_k},
        {"network", "editor.perf.network"_k}};
    const std::string strip = ui.child_id("tabs");
    toolui::TabsProps tabs;
    tabs.name = "editor.perf.tabs"_k;
    tabs.tabs = std::span<const toolui::TabItem>(items.data(), network ? 4 : 3);
    tabs.value = tab_;
    for (std::size_t i = 0; i < tabs.tabs.size(); ++i)
        node("perf:tab:" + items[i].key, strip + "/strip/tab:" + items[i].key);
    if (const toolui::TabsResult r = toolui::tabs(ui, "tabs", tabs); r.value != tab_) {
        open_tab(r.value);
        ui.invalidate();
    }

    const std::string area = ui.child_id("");
    const auto table_of = [&](const char* key, const char* nodeName, toolui::Text name, PerfRows& rows,
                              std::vector<toolui::TableColumn> columns, bool bars) {
        toolui::TableProps table;
        table.name = std::move(name);
        table.model = &rows;
        table.columns = std::move(columns);
        table.multiple = false;
        table.panelKeys = true;
        if (bars)
            table.cell = [&rows](toolui::Ui& in, const toolui::CellInfo& info) {
                if (info.column == "share" || info.column == "busy") {
                    const std::optional<std::size_t> at = rows.index_of(info.key);
                    toolui::ProgressProps bar;
                    bar.name = literal_text(info.text);
                    bar.value = at ? std::max(rows.rows()[*at].share, 0.0f) : 0.0f;
                    bar.showPercent = info.column == "busy";
                    toolui::progress(in, "bar", bar);
                    return;
                }
                toolui::LabelProps p;
                p.text = literal_text(info.text);
                toolui::label(in, "text", p);
            };
        table.layout.height = kRow * static_cast<float>(std::min(rows.count(), kRowsInSight) + 1) + 4.0f;
        table.layout.shrink = 0.0f;
        node(nodeName, area + key);
        toolui::table(ui, key, table);
    };

    if (tab_ == "systems") {
        double worst = 0.001;
        for (const double ms : v.systemMs) worst = std::max(worst, ms);
        std::vector<PerfRows::Row> rows;
        rows.reserve(std::size_t(kProfSystemCount));
        for (int i = 0; i < kProfSystemCount; ++i) {
            const double ms = v.systemMs[std::size_t(i)];
            rows.push_back({prof_system_name(ProfSystem(i)),
                            {prof_system_name(ProfSystem(i)), ms3(ms), {}},
                            {},
                            static_cast<float>(std::round(ms / worst * 100.0) / 100.0)});
        }
        if (!frozen_ || systems_.count() == 0) systems_.set(std::move(rows));
        std::vector<toolui::TableColumn> columns = {column("system", "editor.perf.system"_k, 130.0f),
                                                    column("ms", "editor.perf.ms"_k, 58.0f),
                                                    column("share", "editor.perf.share"_k, 80.0f)};
        columns[2].tooltip = "editor.perf.shareTip"_k;
        table_of("systems", "perf:systems", "editor.perf.systemsTable"_k, systems_, std::move(columns), true);

        std::vector<PerfRows::Row> scripts;
        scripts.reserve(v.rows.size());
        for (const ProfilerView::Row& r : v.rows)
            scripts.push_back({r.className + "/" + r.path, {r.className, r.path, ms3(r.ms), one(r.calls)}, r.path, -1.0f});
        scripts_.set(std::move(scripts));
        if (v.rows.empty()) {
            node("perf:noScript", area + "noScript");
            line(ui, "noScript", say(ui, "editor.perf.noScript"_k), true);
        } else {
            table_of("scripts", "perf:scripts", "editor.perf.scriptsTable"_k, scripts_,
                     {column("class", "editor.perf.class"_k, 100.0f), column("script", "editor.perf.script"_k, 120.0f),
                      column("ms", "editor.perf.ms"_k, 56.0f), column("calls", "editor.perf.calls"_k, 46.0f)},
                     false);
        }
    } else if (tab_ == "threads") {
        if (v.lanes.empty()) {
            line(ui, "noFrame", say(ui, "editor.perf.noFrame"_k), true);
            return;
        }
        const toolui::Text workers(host.inlineJobs ? "editor.perf.workersInline"_k : "editor.perf.workers"_k,
                                   Json{{"count", host.workers ? host.workers() : 0}});
        line(ui, "workers", say(ui, workers), true);
        const double frameMs = std::max(v.smoothFrameMs, 0.001);
        std::vector<PerfRows::Row> rows;
        rows.reserve(v.lanes.size());
        for (std::size_t i = 0; i < v.lanes.size(); ++i) {
            const ProfilerView::LaneRow& l = v.lanes[i];
            std::string slowest, all;
            for (std::size_t k = 0; k < l.top.size(); ++k) {
                if (k < 3) slowest += std::format("{}{} {}", k ? ", " : "", l.top[k].name, ms3(l.top[k].ms));
                all += (k ? "\n" : "") + say(ui, toolui::Text("editor.perf.jobLine"_k,
                                                               Json{{"name", l.top[k].name},
                                                                    {"ms", ms3(l.top[k].ms)},
                                                                    {"count", one(l.top[k].count)}}));
            }
            if (l.top.empty())
                slowest = say(ui, i == 0 ? toolui::Text("editor.perf.mainIdle"_k) : toolui::Text("editor.perf.idle"_k));
            const double share = std::clamp(l.jobMs / frameMs, 0.0, 1.0);
            rows.push_back({l.name,
                            {l.name, ms3(l.jobMs), one(l.jobs), {}, slowest},
                            all,
                            static_cast<float>(std::round(share * 100.0) / 100.0)});
        }
        threads_.set(std::move(rows));
        std::vector<toolui::TableColumn> columns = {column("thread", "editor.perf.thread"_k, 70.0f),
                                                    column("jobMs", "editor.perf.jobMs"_k, 56.0f),
                                                    column("jobs", "editor.perf.jobs"_k, 44.0f),
                                                    column("busy", "editor.perf.busy"_k, 90.0f),
                                                    column("slowest", "editor.perf.slowest"_k, 260.0f)};
        columns[3].tooltip = "editor.perf.busyTip"_k;
        table_of("threads", "perf:threads", "editor.perf.threadsTable"_k, threads_, std::move(columns), true);
    } else if (tab_ == "post") {
        if (v.post.empty()) {
            node("perf:postNone", area + "postNone");
            line(ui, "postNone", say(ui, toolui::Text("editor.perf.postNone"_k, Json{{"why", v.postGpuReason}})), true);
            return;
        }
        line(ui, "total",
             v.postGpuMs >= 0.0
                 ? say(ui, toolui::Text("editor.perf.postTotal"_k,
                                        Json{{"gpu", ms3(v.postGpuMs)}, {"cpu", ms3(v.postCpuMs)}}))
                 : say(ui, toolui::Text("editor.perf.postTotalNoGpu"_k,
                                        Json{{"why", v.postGpuReason}, {"cpu", ms3(v.postCpuMs)}})));
        std::vector<PerfRows::Row> rows;
        rows.reserve(v.post.size());
        for (std::size_t i = 0; i < v.post.size(); ++i) {
            const ProfilerView::PostRow& p = v.post[i];
            rows.push_back({std::to_string(i),
                            {p.name, p.gpuMs >= 0.0 ? ms3(p.gpuMs) : say(ui, "editor.perf.unavailable"_k), ms3(p.cpuMs)},
                            {},
                            -1.0f});
        }
        post_.set(std::move(rows));
        table_of("passes", "perf:passes", "editor.perf.postTable"_k, post_,
                 {column("pass", "editor.perf.pass"_k, 150.0f), column("gpu", "editor.perf.gpuMs"_k, 70.0f),
                  column("cpu", "editor.perf.cpuMs"_k, 70.0f)},
                 false);
        line(ui, "note", say(ui, "editor.perf.postNote"_k), true);
    } else if (tab_ == "network") {
        declare_network(ui, host);
    }
}

// The row of the selected entity is the highlighted one, whoever selected it.
void PerfPanel::highlight(const std::string& entity) {
    std::string want;
    for (const PerfRows::Row& row : traffic_.rows()) {
        if (entity.empty() || row.hint != entity) continue;
        if (trafficPicked_.contains(row.key)) return;
        if (want.empty()) want = row.key;
    }
    if (want.empty())
        trafficPicked_.keys.clear();
    else
        trafficPicked_.select(want);
}

void PerfPanel::declare_network(toolui::Ui& ui, const PerfHost& host) {
    const std::string area = ui.child_id("");
    if (!devices_.empty()) {
        std::vector<toolui::DropOption> sources = {{"-1", "editor.perf.thisGame"_k}};
        for (const PerfDevice& d : devices_) sources.push_back({std::to_string(d.id), literal_text(d.name)});
        toolui::DropDownProps from;
        from.name = "editor.perf.source"_k;
        from.options = sources;
        from.value = std::to_string(source_);
        from.tooltip = "editor.perf.sourceTip"_k;
        from.layout.maxWidth = 260.0f;
        from.layout.shrink = 0.0f;
        node("perf:source", area + "source");
        if (const toolui::DropDownResult r = toolui::drop_down(ui, "source", from); r.value != from.value) {
            int chosen = -1;
            for (const PerfDevice& d : devices_)
                if (std::to_string(d.id) == r.value) chosen = d.id;
            source_ = chosen;
            feed_.reset();
            net_.clear();
            netStale_ = true;
            ui.invalidate();
        }
    }
    if (!feed_.error().empty()) {
        node("perf:netError", area + "error");
        line(ui, "error", feed_.error());
    }
    const std::string role = net_.role();
    if (role != "server" && role != "client") {
        node("perf:noSession", area + "noSession");
        line(ui, "noSession", say(ui, "editor.perf.noSession"_k), true);
        if (const std::string why = net_.disconnected(); !why.empty())
            line(ui, "ended", say(ui, toolui::Text("editor.perf.lastEnded"_k, Json{{"why", why}})), true);
        return;
    }
    const bool server = role == "server";
    const bool refresh = netStale_ || netAt_ < 0 || host.now - netAt_ >= kNetEvery || peers_.count() == 0;
    const NetTotals totals = net_.totals();
    const Json inOut{{"in", one(totals.inPerSecond / 1024.0)}, {"out", one(totals.outPerSecond / 1024.0)}};
    node("perf:totals", area + "totals");
    line(ui, "totals",
         say(ui, toolui::Text(server ? "editor.perf.server"_k : "editor.perf.client"_k, inOut)));
    if (totals.corrections)
        line(ui, "corrections", say(ui, toolui::Text("editor.perf.corrections"_k,
                                                     Json{{"n", one(totals.correctionsPerSecond)}})));
    if (totals.rollbacks)
        line(ui, "rollbacks",
             say(ui, toolui::Text("editor.perf.rollbacks"_k, Json{{"n", one(totals.rollbacksPerSecond)},
                                                                   {"stalls", one(totals.stallsPerSecond)}})));

    if (refresh) {
        std::vector<PerfRows::Row> rows;
        std::size_t i = 0;
        for (const NetPeerRow& p : net_.peers())
            rows.push_back({std::to_string(i++),
                            {p.who, p.connection ? rate(p.inPerSecond) : "", p.connection ? rate(p.outPerSecond) : "",
                             std::format("{:.0f} ms", p.rttMs),
                             p.connection ? std::format("{:.1f} %", p.lossPercent) : "",
                             server ? rate(p.statePerSecond) : "", p.path},
                            {},
                            -1.0f});
        peers_.set(std::move(rows));
    }
    if (peers_.count() > 0) {
        toolui::TableProps table;
        table.name = "editor.perf.peersTable"_k;
        table.model = &peers_;
        table.columns = {column("peer", "editor.perf.peer"_k, 110.0f),
                         column("in", "editor.perf.in"_k, 70.0f),
                         column("out", "editor.perf.out"_k, 70.0f),
                         column("roundTrip", "editor.perf.roundTrip"_k, 66.0f),
                         column("loss", "editor.perf.loss"_k, 52.0f),
                         column("values", "editor.perf.valuesSent"_k, 80.0f),
                         column("path", "editor.perf.path"_k, 80.0f)};
        table.frozen = 1;
        table.multiple = false;
        table.panelKeys = true;
        table.layout.height = kRow * static_cast<float>(std::min<std::size_t>(peers_.count(), 8) + 1) + 4.0f;
        table.layout.shrink = 0.0f;
        node("perf:peers", area + "peers");
        toolui::table(ui, "peers", table);
    }

    toolui::ChoiceProps what;
    what.name = "editor.perf.traffic"_k;
    what.choices = {{"entities", "editor.perf.entities"_k, std::nullopt, true, {}, "editor.perf.entitiesTip"_k}};
    if (server)
        what.choices.push_back(
            {"fields", "editor.perf.fields"_k, std::nullopt, true, {}, "editor.perf.fieldsTip"_k});
    const bool fields = showFields_ && server;
    what.value = fields ? "fields" : "entities";
    what.reportsEdits = false;
    what.layout.alignSelf = toolui::Align::Start;
    what.layout.shrink = 0.0f;
    const std::string whatId = ui.child_id("what");
    node("perf:entities", whatId + "/entities");
    if (server) node("perf:fields", whatId + "/fields");
    bool resort = false;
    if (const toolui::ChoiceResult r = toolui::segmented(ui, "what", what); r.value != what.value) {
        showFields_ = r.value == "fields";
        resort = true;
        ui.invalidate();
    }

    const bool showFields = showFields_ && server;
    if (refresh || resort) {
        std::vector<PerfRows::Row> rows;
        traffic_.columns = showFields ? std::vector<std::string>{"entity", "field", "perSecond", "bytes"}
                                      : std::vector<std::string>{"entity", "perSecond", "bytes"};
        if (showFields) {
            for (const NetFieldRow& f : net_.fields(sort_, kNetRows))
                rows.push_back({std::to_string(f.netId) + "/" + f.field,
                                {f.entity, f.field, rate(f.perSecond), std::to_string(f.bytes)},
                                f.entity,
                                -1.0f});
        } else {
            for (const NetEntityRow& e : net_.entities(sort_, kNetRows))
                rows.push_back({std::to_string(e.netId),
                                {e.entity, rate(e.perSecond), std::to_string(e.bytes)},
                                e.entity,
                                -1.0f});
        }
        traffic_.set(std::move(rows));
    }
    if (refresh) {
        netStale_ = false;
        netAt_ = host.now;
    }
    highlight(host.selectedEntity);
    toolui::TableProps table;
    table.name = "editor.perf.trafficTable"_k;
    table.model = &traffic_;
    table.columns = {column("entity", "editor.perf.entity"_k, 130.0f)};
    if (showFields) table.columns.push_back(column("field", "editor.perf.field"_k, 100.0f));
    table.columns.push_back(column("perSecond", "editor.perf.perSecond"_k, 84.0f));
    table.columns.push_back(column("bytes", "editor.perf.bytes"_k, 70.0f));
    for (toolui::TableColumn& c : table.columns) {
        if (c.key == "entity") c.sorted = sort_ == NetSort::Name ? 1 : 0;
        if (c.key == "perSecond") c.sorted = sort_ == NetSort::Rate ? -1 : 0;
        if (c.key == "bytes") c.sorted = sort_ == NetSort::Total ? -1 : 0;
    }
    table.selection = &trafficPicked_;
    table.multiple = false;
    table.panelKeys = true;
    table.layout.height = kRow * static_cast<float>(std::min(traffic_.count(), kRowsInSight) + 1) + 4.0f;
    table.layout.shrink = 0.0f;
    node("perf:traffic", area + "traffic");
    const toolui::TableResult r = toolui::table(ui, "traffic", table);
    if (r.headerClicked && r.headerClicked->column != "field") {
        sort_ = r.headerClicked->column == "entity"      ? NetSort::Name
                : r.headerClicked->column == "perSecond" ? NetSort::Rate
                                                         : NetSort::Total;
        netStale_ = true;
        ui.invalidate();
    }
    if (r.changed && !trafficPicked_.keys.empty()) {
        // The row's hint is the entity it is about.
        if (const std::optional<std::size_t> at = traffic_.index_of(*trafficPicked_.keys.begin())) {
            const std::string& entity = traffic_.rows()[*at].hint;
            if (host.hasEntity && host.selectEntity && host.hasEntity(entity)) host.selectEntity(entity);
        }
    }
}

}  // namespace fa::editor
