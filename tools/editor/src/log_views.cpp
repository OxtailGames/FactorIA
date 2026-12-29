#include "log_views.h"

#include <algorithm>
#include <charconv>
#include <cstdio>
#include <map>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/tabs.h"
#include "fa/toolui/widgets/text.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;

namespace {

constexpr double kAudioEvery = 0.1;        // how often the plays are read, seconds
constexpr std::size_t kIssues = 5000;      // of a report shown, at most
constexpr std::size_t kIssueBytes = 4000;  // of an issue's message or hint kept
constexpr float kSeq = 44.0f, kFrame = 56.0f, kBus = 64.0f, kVolume = 56.0f, kSource = 120.0f, kResult = 56.0f;

std::string fixed(double value, int places) {
    char buf[48];
    std::snprintf(buf, sizeof buf, "%.*f", places, value);
    return buf;
}

void put(std::string& into, std::string_view what, const std::string& value) {
    if (const std::size_t at = into.find(what); at != std::string::npos) into.replace(at, what.size(), value);
}

void cell(toolui::Ui& ui, const char* key, const toolui::Text& text, float width, toolui::ColorRole ink,
          bool tabular = false) {
    toolui::NodeDesc d;
    d.kind = "text";
    d.role = toolui::Role::Text;
    d.text = text;
    d.look.tabular = tabular;
    d.decor.ink = ink;
    d.layout.width = width;
    d.layout.minWidth = 0.0f;
    ui.leaf(key, d);
}

void stretch_cell(toolui::Ui& ui, const char* key, const toolui::Text& text, toolui::ColorRole ink) {
    toolui::NodeDesc d;
    d.kind = "text";
    d.role = toolui::Role::Text;
    d.text = text;
    d.decor.ink = ink;
    d.layout.grow = 1.0f;
    d.layout.minWidth = 0.0f;
    ui.leaf(key, d);
}

void icon_cell(toolui::Ui& ui, std::optional<toolui::Icon> icon, toolui::ColorRole ink) {
    toolui::NodeDesc d;
    d.kind = "icon";
    d.layout.width = d.layout.height = ui.theme().iconSize;
    d.layout.shrink = 0.0f;
    if (icon) d.decor.icon = *icon;
    d.decor.ink = ink;
    ui.leaf("icon", d);
}

std::string clipped_to(const Json& j, const char* key) {
    const auto it = j.find(key);
    if (it == j.end() || !it->is_string()) return {};
    std::string text = it->get<std::string>();
    if (text.size() > kIssueBytes) {
        std::size_t end = kIssueBytes;
        while (end > 0 && (static_cast<unsigned char>(text[end]) & 0xC0) == 0x80) --end;
        text.resize(end);
        text += "...";
    }
    return text;
}

std::size_t count_of(const Json& j, const char* key) {
    const auto it = j.find(key);
    return it != j.end() && it->is_number_unsigned() ? it->get<std::size_t>() : 0;
}

toolui::Text kind_word(int kind) {
    if (kind == 0) return "editor.log.word.error"_k;
    if (kind == 1) return "editor.log.word.warning"_k;
    return "editor.validation.note"_k;
}

}  // namespace

ConsoleView console_tabs(toolui::Ui& ui, ConsoleView view) {
    static const toolui::TabItem items[] = {{"log", "editor.log.tab.log"_k, toolui::Icon::Console},
                                            {"audio", "editor.log.tab.audio"_k, toolui::Icon::Sound},
                                            {"validation", "editor.log.tab.validation"_k, toolui::Icon::Warning}};
    toolui::TabsProps tabs;
    tabs.name = "editor.log.tab.name"_k;
    tabs.tabs = items;
    tabs.value = view == ConsoleView::Audio ? "audio" : view == ConsoleView::Validation ? "validation" : "log";
    const toolui::TabsResult r = toolui::tabs(ui, "views", tabs);
    if (r.value == "audio") return ConsoleView::Audio;
    if (r.value == "validation") return ConsoleView::Validation;
    return ConsoleView::Log;
}

// ---- Audio -----------------------------------------------------------------------------------------------------------

std::string AudioView::Rows::key(std::size_t row) const { return std::to_string(play(row).seq); }

std::optional<std::size_t> AudioView::Rows::index_of(std::string_view key) const {
    std::uint64_t seq = 0;
    const auto read = std::from_chars(key.data(), key.data() + key.size(), seq);
    if (read.ec != std::errc() || !state) return std::nullopt;
    const auto it = std::lower_bound(shown.begin(), shown.end(), seq,
                                     [this](std::size_t i, std::uint64_t s) { return state->plays[i].seq < s; });
    if (it == shown.end() || state->plays[*it].seq != seq) return std::nullopt;
    return static_cast<std::size_t>(it - shown.begin());
}

std::string AudioView::Rows::tip(std::size_t row) const {
    const AudioPlay& p = play(row);
    std::string tip = tipFormat;
    put(tip, "{time}", fixed(p.time, 3));
    put(tip, "{pitch}", fixed(p.pitch, 2));
    put(tip, "{pan}", fixed(p.pan, 2));
    tip = p.path + "\n" + tip;
    if (!p.ok) tip += "\n" + failedTip;
    return tip;
}

void AudioView::reset() {
    rows_.shown.clear();
    ++rows_.changed;
    selection_.clear();
    polledAt_ = -1.0;
    size_ = 0;
    first_ = last_ = 0;
    failed_ = 0;
}

void AudioView::refresh(const AudioLogState& state) {
    const std::uint64_t first = state.plays.empty() ? 0 : state.plays.front().seq;
    const std::uint64_t last = state.plays.empty() ? 0 : state.plays.back().seq;
    rows_.state = &state;
    if (first == first_ && last == last_ && state.plays.size() == size_ && state.filter == filter_ &&
        state.onlyFailed == onlyFailed_)
        return;
    first_ = first;
    last_ = last;
    size_ = state.plays.size();
    filter_ = state.filter;
    onlyFailed_ = state.onlyFailed;
    failed_ = 0;
    rows_.shown.clear();
    for (std::size_t i = 0; i < state.plays.size(); ++i) {
        failed_ += state.plays[i].ok ? 0 : 1;
        if (audio_play_visible(state.plays[i], state)) rows_.shown.push_back(i);
    }
    ++rows_.changed;
}

void AudioView::row_content(toolui::Ui& ui, const toolui::RowInfo& row) {
    const std::optional<std::size_t> i = rows_.index_of(row.key);
    if (!i) return;
    const AudioPlay& p = rows_.play(*i);
    const toolui::ColorRole ink = p.ok ? toolui::ColorRole::Text : toolui::ColorRole::Danger;
    const toolui::ColorRole quiet = p.ok ? toolui::ColorRole::TextDim : toolui::ColorRole::Danger;
    icon_cell(ui, p.ok ? toolui::Icon::Sound : toolui::Icon::Error, ink);
    cell(ui, "seq", literal_text(std::to_string(p.seq)), kSeq, quiet, true);
    cell(ui, "frame", literal_text(std::to_string(p.frame)), kFrame, quiet, true);
    stretch_cell(ui, "path", literal_text(p.path), ink);
    if (p.music || p.loop)
        ui.text("tag", p.music && p.loop ? toolui::Text("editor.audio.musicLoop"_k)
                       : p.music         ? toolui::Text("editor.audio.music"_k)
                                         : toolui::Text("editor.audio.loop"_k));
    cell(ui, "bus", literal_text(p.bus), kBus, ink);
    cell(ui, "volume", literal_text(fixed(p.volume, 2)), kVolume, ink, true);
    cell(ui, "source", literal_text(p.source.empty() ? "-" : p.source), kSource, ink);
    cell(ui, "result", p.ok ? toolui::Text("editor.audio.ok"_k) : toolui::Text("editor.audio.failed"_k), kResult, ink);
}

void AudioView::declare(toolui::Ui& ui, AudioLogState& state, const AudioHost& host) {
    nodes_.clear();
    const double now = ui.now();
    if (polledAt_ >= 0.0 && now >= polledAt_ && now - polledAt_ < kAudioEvery) {
        ui.wake_in(kAudioEvery - (now - polledAt_));
    } else {
        if (host.poll) host.poll();
        polledAt_ = now;
        if (host.live) ui.wake_in(kAudioEvery);
    }

    ui.row("top", toolui::Layout{.gap = toolui::Space::X4,
                                 .paddingX = toolui::Space::X4,
                                 .paddingY = toolui::Space::X2,
                                 .align = toolui::Align::Center});
    const std::string area = ui.child_id("");
    toolui::TextFieldProps search;
    search.name = "editor.audio.search"_k;
    search.value = state.filter;
    search.placeholder = "editor.audio.searchHint"_k;
    search.tooltip = "editor.audio.searchTip"_k;
    search.search = true;
    search.reportsEdits = false;
    search.layout.grow = 1.0f;
    search.layout.minWidth = 60.0f;
    node("audio:search", area + "search");
    if (const toolui::TextFieldResult r = toolui::text_field(ui, "search", search); r.value != state.filter) {
        state.filter = r.value;
        ui.invalidate();
    }
    toolui::CheckboxProps only;
    only.name = "editor.audio.failedOnly"_k;
    only.value = state.onlyFailed ? toolui::CheckState::On : toolui::CheckState::Off;
    only.tooltip = "editor.audio.failedOnlyTip"_k;
    node("audio:failed", area + "failed");
    if (const bool checked = toolui::checkbox(ui, "failed", only).checked; checked != state.onlyFailed) {
        state.onlyFailed = checked;
        ui.invalidate();
    }
    toolui::ButtonProps clear;
    clear.name = "editor.audio.clear"_k;
    clear.tooltip = "editor.audio.clearTip"_k;
    node("audio:clear", area + "clear");
    if (toolui::button(ui, "clear", clear).clicked) {
        clear_audio_log(state);
        selection_.clear();
        ui.invalidate();
    }
    ui.close();

    refresh(state);

    // What the columns hold.
    ui.row("head",
           toolui::Layout{.gap = toolui::Space::X4, .paddingX = toolui::Space::X4, .align = toolui::Align::Center});
    icon_cell(ui, std::nullopt, toolui::ColorRole::TextDim);
    constexpr toolui::ColorRole kHead = toolui::ColorRole::TextDim;
    cell(ui, "seq", "editor.audio.column.seq"_k, kSeq, kHead);
    cell(ui, "frame", "editor.audio.column.frame"_k, kFrame, kHead);
    stretch_cell(ui, "path", "editor.audio.column.path"_k, kHead);
    cell(ui, "bus", "editor.audio.column.bus"_k, kBus, kHead);
    cell(ui, "volume", "editor.audio.column.volume"_k, kVolume, kHead);
    cell(ui, "source", "editor.audio.column.source"_k, kSource, kHead);
    cell(ui, "result", "editor.audio.column.result"_k, kResult, kHead);
    ui.close();

    if (rows_.tipFrom != ui.strings().generation()) {
        rows_.tipFrom = ui.strings().generation();
        rows_.tipFormat = ui.strings().resolve(
            toolui::Text("editor.audio.tip"_k, Json{{"time", "{time}"}, {"pitch", "{pitch}"}, {"pan", "{pan}"}}));
        rows_.failedTip = ui.strings().resolve("editor.audio.failedTip"_k);
    }
    toolui::ListProps list;
    list.name = "editor.audio.plays"_k;
    list.model = &rows_;
    list.selection = &selection_;
    list.multiple = false;
    list.typeToFind = false;
    list.followEnd = selection_.size() == 0;
    list.placeholder =
        state.plays.empty() ? toolui::Text("editor.audio.empty"_k) : toolui::Text("editor.audio.noMatch"_k);
    list.content = [this](toolui::Ui& u, const toolui::RowInfo& row) { row_content(u, row); };
    list.layout.grow = 1.0f;
    list.layout.minHeight = 40.0f;
    node("audio:list", ui.child_id("plays"));
    toolui::list(ui, "plays", list);

    ui.row("bottom", toolui::Layout{.gap = toolui::Space::X4,
                                    .paddingX = toolui::Space::X4,
                                    .paddingY = toolui::Space::X2,
                                    .align = toolui::Align::Center});
    const std::string bottom = ui.child_id("");
    const auto say = [&](const char* key, const toolui::Text& text, toolui::ColorRole ink) {
        toolui::NodeDesc d;
        d.kind = "text";
        d.role = toolui::Role::Text;
        d.text = text;
        d.decor.ink = ink;
        d.look.tabular = true;
        d.layout.minWidth = 0.0f;
        node(std::string("audio:") + key, bottom + key);
        ui.leaf(key, d);
    };
    say("count", toolui::Text("editor.audio.count"_k, Json{{"count", state.plays.size()}}), toolui::ColorRole::TextDim);
    if (failed_ > 0)
        say("failures", toolui::Text("editor.audio.failures"_k, Json{{"count", failed_}}), toolui::ColorRole::Danger);
    if (host.live) say("live", "editor.audio.live"_k, toolui::ColorRole::Ok);
    if (state.dropped > 0)
        say("dropped", toolui::Text("editor.audio.dropped"_k, Json{{"count", state.dropped}}),
            toolui::ColorRole::TextDim);
    if (!state.error.empty())
        say("error", toolui::Text("editor.log_views.say.audioLog"_k, Json{{"error", state.error}}),
            toolui::ColorRole::Danger);
    ui.close();
}

// ---- Validation ------------------------------------------------------------------------------------------------------

LogLocation validation_place(const std::string& file, const std::string& pointer, const std::string& message) {
    LogLocation at = log_location(message);
    if (!at.file.empty() && (file.empty() || at.file == file)) return at;
    at.file = file;
    at.pointer = pointer;
    at.line = at.column = 0;
    // "12:5: what is wrong": a line and column of the issue's own file.
    const char* from = message.data();
    const char* end = from + message.size();
    int line = 0, column = 0;
    const auto first = std::from_chars(from, end, line);
    if (first.ec == std::errc() && line > 0 && first.ptr != end && *first.ptr == ':') {
        const auto second = std::from_chars(first.ptr + 1, end, column);
        if (second.ec == std::errc() && second.ptr != end && *second.ptr == ':') {
            at.line = line;
            at.column = std::max(0, column);
        }
    }
    return at;
}

std::optional<std::size_t> ValidationView::Rows::index_of(std::string_view key) const {
    const auto it = at.find(std::string(key));
    if (it == at.end()) return std::nullopt;
    return it->second;
}

void ValidationView::set_report(const Json& report) {
    error_.clear();
    hint_.clear();
    issues_.clear();
    errors_ = warnings_ = notes_ = 0;
    hasReport_ = true;
    ok_ = report.is_object() && report.value("ok", false);
    static const char* const kinds[] = {"errors", "warnings", "notes"};
    std::size_t* const counts[] = {&errors_, &warnings_, &notes_};
    std::map<std::string, std::vector<Issue>> byFile;  // the errors of a file before its warnings and notes
    std::size_t kept = 0;
    for (int kind = 0; kind < 3 && report.is_object(); ++kind) {
        const auto list = report.find(kinds[kind]);
        if (list == report.end() || !list->is_array()) continue;
        *counts[kind] = list->size();
        for (const Json& j : *list) {
            if (kept == kIssues || !j.is_object()) continue;
            ++kept;
            Issue issue{kind, clipped_to(j, "file"), clipped_to(j, "pointer"), clipped_to(j, "message"),
                        clipped_to(j, "hint")};
            byFile[issue.file].push_back(std::move(issue));
        }
    }
    for (auto& [file, list] : byFile) {
        std::stable_sort(list.begin(), list.end(), [](const Issue& a, const Issue& b) { return a.kind < b.kind; });
        for (Issue& issue : list) issues_.push_back(std::move(issue));
    }
    scenes_ = report.is_object() ? count_of(report, "scenesChecked") : 0;
    scripts_ = report.is_object() ? count_of(report, "scriptsChecked") : 0;
    selection_.clear();
    looked_.clear();
    stale_ = true;
}

void ValidationView::set_failure(std::string error, std::string hint) {
    reset();
    error_ = std::move(error);
    hint_ = std::move(hint);
}

void ValidationView::reset() {
    hasReport_ = ok_ = false;
    error_.clear();
    hint_.clear();
    issues_.clear();
    errors_ = warnings_ = notes_ = scenes_ = scripts_ = 0;
    selection_.clear();
    looked_.clear();
    message_.set_text({});
    place_.clear();
    stale_ = true;
}

void ValidationView::build_rows(toolui::Ui& ui) {
    if (!stale_) return;
    stale_ = false;
    rows_.items.clear();
    std::string file;
    for (std::size_t i = 0; i < issues_.size(); ++i) {
        const Issue& issue = issues_[i];
        if (i == 0 || issue.file != file) {
            file = issue.file;
            std::string name = file.empty() ? ui.strings().resolve("editor.validation.project"_k) : file;
            rows_.items.push_back({"file:" + file, std::move(name), -1});
        }
        std::string text = (issue.pointer.empty() ? "" : "#" + issue.pointer + "  ") + issue.message;
        rows_.items.push_back({"issue:" + std::to_string(i), std::move(text), static_cast<std::ptrdiff_t>(i)});
    }
    rows_.at.clear();
    for (std::size_t i = 0; i < rows_.items.size(); ++i) rows_.at.emplace(rows_.items[i].key, i);
    ++rows_.changed;
}

const ValidationView::Issue* ValidationView::selected() const {
    if (selection_.size() == 0) return nullptr;
    const std::optional<std::size_t> i = rows_.index_of(*selection_.keys.begin());
    if (!i || rows_.items[*i].issue < 0) return nullptr;
    return &issues_[static_cast<std::size_t>(rows_.items[*i].issue)];
}

void ValidationView::look_at(const ValidationHost& host, const Issue& issue) {
    const std::string key = *selection_.keys.begin();
    if (looked_ == key) return;
    looked_ = key;
    at_ = validation_place(issue.file, issue.pointer, issue.message);
    message_.set_text(issue.hint.empty() ? issue.message : issue.message + "\n\n" + issue.hint);
    place_.show(host.root, at_.file, at_.pointer, at_.line, at_.column);
}

// Enter or a double click: the entity the issue names, else its file where the editor has a window for it.
void ValidationView::activate(const ValidationHost& host) {
    const Issue* issue = selected();
    if (!issue) return;
    look_at(host, *issue);
    if (!at_.entity.empty() && host.hasEntity && host.selectEntity && host.hasEntity(at_.entity))
        host.selectEntity(at_.entity);
    else if (place_.file && host.open && host.canOpen && host.canOpen(*place_.file))
        host.open(*place_.file);
}

void ValidationView::row_content(toolui::Ui& ui, const toolui::RowInfo& row) {
    const std::optional<std::size_t> i = rows_.index_of(row.key);
    if (!i) return;
    const Rows::Row& item = rows_.items[*i];
    if (item.issue < 0) {
        icon_cell(ui, toolui::Icon::File, toolui::ColorRole::Text);
        toolui::NodeDesc d;
        d.kind = "text";
        d.role = toolui::Role::Text;
        d.text = literal_text(item.text);
        d.look.bold = true;
        d.layout.grow = 1.0f;
        d.layout.minWidth = 0.0f;
        ui.leaf("file", d);
        return;
    }
    const Issue& issue = issues_[static_cast<std::size_t>(item.issue)];
    const toolui::ColorRole ink = issue.kind == 0 ? toolui::ColorRole::Danger : toolui::ColorRole::Text;
    toolui::NodeDesc indent;  // under the file's name
    indent.kind = "spacer";
    indent.layout.width = 12.0f;
    indent.layout.shrink = 0.0f;
    ui.leaf("in", indent);
    icon_cell(ui,
              issue.kind == 0   ? toolui::Icon::Error
              : issue.kind == 1 ? toolui::Icon::Warning
                                : toolui::Icon::Info,
              ink);
    cell(ui, "kind", kind_word(issue.kind), 56.0f, ink);
    stretch_cell(ui, "message", literal_text(item.text.substr(0, item.text.find('\n'))), ink);
}

void ValidationView::declare_detail(toolui::Ui& ui, const ValidationHost& host, float height) {
    const Issue* issue = selected();
    if (!issue) return;
    look_at(host, *issue);

    toolui::Layout layout;
    layout.height = height;
    layout.minHeight = 0.0f;
    layout.gap = toolui::Space::X2;
    layout.paddingX = toolui::Space::X4;
    layout.paddingY = toolui::Space::X2;
    ui.column("detail", layout);
    ui.row("head", toolui::Layout{.gap = toolui::Space::X4, .align = toolui::Align::Center});
    const std::string head = ui.child_id("");
    stretch_cell(ui, "title",
                 literal_text(issue->file.empty() ? ui.strings().resolve("editor.validation.project"_k) : issue->file),
                 toolui::ColorRole::Text);
    const auto button = [&](const char* at, const char* key, toolui::Text name, toolui::Text tip,
                            std::optional<toolui::Icon> icon = std::nullopt) {
        toolui::ButtonProps p;
        p.name = std::move(name);
        p.tooltip = std::move(tip);
        p.icon = icon;
        p.bare = icon == toolui::Icon::Close;
        node(at, head + key);
        return toolui::button(ui, key, p).clicked;
    };
    if (!at_.entity.empty() && host.hasEntity && host.selectEntity && host.hasEntity(at_.entity) &&
        button("validation:entity", "entity", "editor.log.selectEntity"_k, "editor.log.selectEntityTip"_k))
        host.selectEntity(at_.entity);
    if (place_.file && host.open && host.canOpen && host.canOpen(*place_.file) &&
        button("validation:open", "open", "editor.log.open"_k, "editor.log.openTip"_k))
        host.open(*place_.file);
    if (place_.file && host.showInFolder &&
        button("validation:show", "show", "editor.log.showInFolder"_k, "editor.log.showInFolderTip"_k))
        host.showInFolder(*place_.file);
    const bool close =
        button("validation:close", "close", "editor.log.close"_k, "editor.log.closeTip"_k, toolui::Icon::Close);
    ui.close();

    toolui::Layout texts;
    texts.gap = toolui::Space::X4;
    texts.grow = 1.0f;
    texts.minHeight = 0.0f;
    ui.row("texts", texts);
    const std::string boxes = ui.child_id("");
    const auto box = [&](const char* at, const char* key, toolui::TextEditor& text, toolui::Text name, bool code) {
        toolui::TextEditorProps p;
        p.name = std::move(name);
        p.readOnly = true;
        p.wrap = !code;
        p.lineNumbers = code;
        p.currentLine = code;
        p.rows = 1;
        p.layout.grow = 1.0f;
        p.layout.minWidth = 0.0f;
        p.layout.minHeight = 0.0f;
        node(at, boxes + key);
        toolui::text_editor(ui, key, text, p);
    };
    box("validation:message", "message", message_, "editor.log.message"_k, false);
    if (place_.shown)
        box("validation:code", "code", place_.code, toolui::Text("editor.log.code"_k, Json{{"file", at_.file}}), true);
    ui.close();
    ui.close();
    if (close) {
        selection_.clear();
        ui.set_focus(listId_);
        ui.invalidate();
    }
}

void ValidationView::declare(toolui::Ui& ui, const ValidationHost& host) {
    nodes_.clear();
    build_rows(ui);
    const std::string area = ui.child_id("");
    ui.row("top", toolui::Layout{.gap = toolui::Space::X4,
                                 .paddingX = toolui::Space::X4,
                                 .paddingY = toolui::Space::X2,
                                 .align = toolui::Align::Center});
    const std::string top = ui.child_id("");
    toolui::Text status = "editor.validation.never"_k;
    toolui::ColorRole ink = toolui::ColorRole::TextDim;
    if (host.running) {
        status = "editor.validation.running"_k;
    } else if (!error_.empty()) {
        status = "editor.validation.failed"_k;
        ink = toolui::ColorRole::Danger;
    } else if (hasReport_) {
        status = ok_ ? toolui::Text("editor.validation.valid"_k) : toolui::Text("editor.validation.invalid"_k);
        ink = ok_ ? toolui::ColorRole::Ok : toolui::ColorRole::Danger;
    }
    icon_cell(ui,
              host.running || !hasReport_ ? (error_.empty() ? toolui::Icon::Info : toolui::Icon::Error)
              : ok_                       ? toolui::Icon::Check
                                          : toolui::Icon::Error,
              ink);
    node("validation:status", top + "status");
    stretch_cell(ui, "status", status, ink);
    if (host.running && host.cancel) {
        // Beside the other button, not in its place: a double click on that one must not stop what it started.
        toolui::ButtonProps cancel;
        cancel.name = toolui::Text("editor.validation.cancel"_k);
        node("validation:cancel", top + "cancel");
        if (toolui::button(ui, "cancel", cancel).clicked) {
            host.cancel();
            ui.invalidate();
        }
    }
    toolui::ButtonProps run;
    run.name = hasReport_ || !error_.empty() ? toolui::Text("editor.validation.again"_k)
                                             : toolui::Text("editor.validation.run"_k);
    run.tooltip = "editor.validation.runTip"_k;
    run.enabled = !host.running && !host.root.empty();
    run.reason =
        host.root.empty() ? toolui::Text("editor.validation.noProject"_k) : toolui::Text("editor.validation.busy"_k);
    node("validation:run", top + "run");
    if (toolui::button(ui, "run", run).clicked && host.run) {
        host.run();
        ui.invalidate();
    }
    ui.close();

    if (!error_.empty()) {
        node("validation:error", area + "error");
        ui.text("error", literal_text(hint_.empty() ? error_ : error_ + "\n" + hint_), toolui::TextLook{.wrap = true});
    }
    if (hasReport_) {
        node("validation:counts", area + "counts");
        ui.text("counts",
                toolui::Text("editor.validation.counts"_k, Json{{"errors", errors_},
                                                                {"warnings", warnings_},
                                                                {"notes", notes_},
                                                                {"scenes", scenes_},
                                                                {"scripts", scripts_}}),
                toolui::TextLook{.wrap = true});
    }

    listId_ = ui.child_id("issues");
    node("validation:list", listId_);
    toolui::ListProps list;
    list.name = "editor.validation.issues"_k;
    list.model = &rows_;
    list.selection = &selection_;
    list.multiple = false;
    list.typeToFind = false;
    list.placeholder =
        hasReport_ ? toolui::Text("editor.validation.nothing"_k) : toolui::Text("editor.validation.hint"_k);
    list.content = [this](toolui::Ui& u, const toolui::RowInfo& row) { row_content(u, row); };
    list.layout.grow = 1.0f;
    list.layout.minHeight = 40.0f;
    const toolui::ListResult r = toolui::list(ui, "issues", list);
    if (r.clicked || r.changed || r.activated) ui.set_focus(listId_);
    if (r.activated) {
        activate(host);
        ui.invalidate();
    }
    const float body = ui.last_rect(std::string_view(area).substr(0, area.size() - 1)).h / ui.scale();
    declare_detail(ui, host, std::clamp(body * 0.45f, 90.0f, 260.0f));
}

}  // namespace fa::editor
