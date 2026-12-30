// The time bar of the toolbar: takes a running game back (docs/REWIND.md, "In the editor"). What it shows and what a
// drag asks for is timebar_model.cpp; this file declares it, passes the clicks on and carries the requests out.
#include <algorithm>
#include <cmath>

#include "editor_internal.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {
namespace {

using toolui::operator""_k;

// Logical units.
constexpr float kSliderMin = 110.0f, kSliderMax = 360.0f, kPopupSlider = 280.0f;
constexpr float kBarHeight = 22.0f, kBarInset = 8.0f, kWhenWidth = 56.0f;
constexpr float kCompactBelow = 420.0f;  // the room under which the toolbar has one button instead of the bar

// The id of a node, as timebar_note takes it.
std::string id_of(toolui::Ui& ui, toolui::NodeIndex node) { return std::string(ui.node(node).id); }

}  // namespace

// ------------------------------------------------------------------------------------------
// Carrying out

void Editor::timebar_host() {
    if (!engine_) return;
    if (play_ == PlayState::Edit) {  // the next game starts with nothing open
        timebarPopup_ = false;
        timebarMenu_.clear();
        timebarRename_.clear();
        timebarForget_.clear();
    }
    std::optional<ProjectSettings::RewindSettings> host;
    if (play_ != PlayState::Edit && timebarPrefs_.keep) {
        host.emplace();
        host->present = true;
        host->seconds = timebarPrefs_.seconds;
        host->memoryMB = timebarPrefs_.memoryMB;
    }
    const bool looking = play_ != PlayState::Edit && timebar_.looking_back();
    engine_->set_host_rewind(host);
    if (!looking || host) return;
    timebar_read();                       // the engine went to the newest moment before it dropped the past
    if (timebar_.looking_back()) return;  // (a project's own ring stays)
    notify("editor.timebar.say.backAtTheNewestMoment"_k, 0);
    timebar_moved();
}

void Editor::timebar_read() {
    if (!engine_ || play_ == PlayState::Edit) return;
    timebar_.update(engine_->rewind_status(), engine_->fixed_dt());
    if (const std::string note = timebar_.take_note(); !note.empty()) notify(toolui::literal_text(note), 0);
}

// The moment on screen changed under the editor.
void Editor::timebar_moved() {
    sync_scene_path();
    // What was selected when Play started stays in the set even while the moment on screen has no such entity: Stop
    // gives the scene back with it. Anything else that does not exist at this moment is deselected.
    World& w = world();
    selection_.prune([this, &w](const std::string& id) {
        const Entity e = w.find_by_id(id);
        return (!e.is_null() && w.alive(e)) ||
               std::find(timebarSelected_.begin(), timebarSelected_.end(), id) != timebarSelected_.end();
    });
    if (const std::string note = timebar_.jumped(); !note.empty()) notify(toolui::literal_text(note), 0);
}

void Editor::timebar_apply() {
    if (!engine_ || play_ == PlayState::Edit) return;
    const std::optional<TimebarRequest> ask = timebar_.take();
    if (ask) {
        Json args = Json::object({{"keepLater", true}});
        if (ask->byName)
            args["name"] = ask->name;
        else
            args["step"] = ask->step;
        const CommandResult r = engine_->commands().call("play.restore", args);
        if (!r.ok) {
            // One message per drag, not one per frame of it.
            if (!(timebarDragging_ && timebarFailed_))
                notify(
                    toolui::Text("editor.timebar.say.couldNotGoThere"_k, Json{{"error", command_error_text(r.error)}}),
                    2);
            timebarFailed_ = timebarDragging_;
            return;
        }
        timebar_read();
        timebar_moved();
        timebarJumped_ = true;
    }
    if (!timebarDragging_) timebarFailed_ = false;
    // One console line per jump, once the drag ends: not one per frame of it.
    if (timebarJumped_ && !timebarDragging_) {
        timebarJumped_ = false;
        FA_INFO("rewind", "showing step {} ({}). The steps played again to get there log nothing and are not profiled.",
                timebar_.now(), timebar_.when(timebar_.now()));
    }
}

void Editor::timebar_step_back() {
    if (!engine_ || play_ == PlayState::Edit) return;
    pause();
    if (timebar_.ask_step_back()) return;
    if (timebar_.other_run())
        notify("editor.timebar.say.thisMomentIsOfAnother"_k, 0);
    else
        notify(timebar_.why().empty() ? toolui::Text("editor.timebar.say.nothingOlder"_k)
                                      : toolui::literal_text(timebar_.why()),
               0);
}

void Editor::timebar_toggle_keep() {
    timebarPrefs_.keep = !timebarPrefs_.keep;  // save_shell writes it with the layout
}

void Editor::timebar_keep_moment() {
    if (!engine_ || play_ == PlayState::Edit) return;
    const std::string name = timebar_.free_name();
    const CommandResult r = engine_->commands().call("play.snapshot", Json::object({{"name", name}}));
    if (!r.ok) {
        notify(
            toolui::Text("editor.timebar.say.couldNotKeepThisMoment"_k, Json{{"error", command_error_text(r.error)}}),
            2);
        return;
    }
    timebar_read();
    timebar_.kept_moment();
    notify(toolui::Text("editor.timebar.say.keptAs"_k, Json{{"name", name}}), 0);
}

// ------------------------------------------------------------------------------------------
// Declaring

void Editor::timebar_note(std::string name, std::string node, std::optional<Rect> px) {
    if (at_recording()) timebarNodes_.push_back({std::move(name), std::move(node), px});
}

// After the build: during it a node has no rectangle yet.
void Editor::track_timebar() {
    for (const TimebarNode& noted : timebarNodes_) {
        if (noted.px)
            at_track_rect(noted.name, *noted.px, noted.node);
        else
            at_track_node(noted.name, noted.node);
    }
    timebarNodes_.clear();
}

const TimebarModel::Figures& Editor::timebar_figures() {
    const std::vector<TimebarMark>& marks = timebar_.marks();
    TimebarModel::Figures& out = timebarFigures_;
    bool same = out.moments.size() == marks.size();
    for (std::size_t i = 0; same && i < marks.size(); ++i) same = out.moments[i].first == marks[i].name;
    if (play_ == PlayState::Playing && same && timebarFiguresAt_ >= 0.0 && time_ - timebarFiguresAt_ < 0.1) return out;
    timebarFiguresAt_ = time_;
    out.reach = timebar_.reach_text();
    out.moments.resize(marks.size());
    for (std::size_t i = 0; i < marks.size(); ++i) out.moments[i] = {marks[i].name, timebar_.when(marks[i].step)};
    return out;
}

void Editor::declare_timebar_slider(toolui::Ui& ui, float width) {
    const std::string& why = timebar_.why();
    if (!timebar_.draggable() || (!why.empty() && play_ == PlayState::Playing)) {
        // Why there is no bar to drag, in one line, cut at its width; the tooltip has all of it.
        toolui::LabelProps off;
        off.text = toolui::literal_text(why);
        off.tooltip = off.text;
        off.dim = true;
        off.layout.width = width;
        off.layout.grow = width > 0.0f ? 0.0f : 1.0f;
        off.layout.minWidth = kSliderMin;
        off.layout.maxWidth = kSliderMax;
        const toolui::WidgetResult shown = toolui::label(ui, "why", off);
        timebar_note("timebar:why", id_of(ui, shown.node));
        return;
    }

    const std::string id = ui.child_id("bar");
    const toolui::Response response = ui.response(id);
    const float s = ui.scale();
    const Rect at = ui.last_rect(id);
    const float x0 = kBarInset * s, x1 = std::max(at.w - kBarInset * s, x0);
    const auto value_at = [&](float px) { return x1 > x0 ? std::clamp((px - x0) / (x1 - x0), 0.0f, 1.0f) : 1.0f; };
    const auto go = [&](std::uint64_t step) {
        timebar_.ask_step(step);
        ui.invalidate();
    };
    // Let go at the right end while looking back: the newest moment, also when the knob never left the end.
    const auto aim = [&](float px) {
        const std::uint64_t step = timebar_.step_at(value_at(px));
        go(timebar_.looking_back() && step == timebar_.latest() ? timebar_.latest() : step);
    };
    bool used = false;
    for (const toolui::FieldInput& in : response.input) {
        if (in.kind == toolui::FieldInput::Kind::Press) {
            pause();  // a press stops the game at what it shows
            aim(in.at.x * s);
            used = true;
        } else if (in.kind == toolui::FieldInput::Kind::Key) {
            const auto perSecond = static_cast<std::uint64_t>(std::max(1.0, std::round(1.0 / engine_->fixed_dt())));
            const std::uint64_t now = timebar_.now(), oldest = timebar_.oldest(), latest = timebar_.latest();
            std::uint64_t to = now;
            switch (in.key) {
                case toolui::UiKey::Left: to = now > oldest ? now - 1 : oldest; break;
                case toolui::UiKey::Right: to = std::min(now + 1, latest); break;
                case toolui::UiKey::PageDown: to = now > oldest + perSecond ? now - perSecond : oldest; break;
                case toolui::UiKey::PageUp: to = std::min(now + perSecond, latest); break;
                case toolui::UiKey::Home: to = oldest; break;
                case toolui::UiKey::End: to = latest; break;
                default: continue;
            }
            pause();
            go(to);
        }
    }
    if (response.dragging) aim(response.pointer.x * s);
    if (response.pressed || response.dragging) timebarDragging_ = true;
    // In the whole window the keys are the game's again once the pointer lets go.
    if ((used || response.dragEnded) && !response.pressed && shell_->stage()) ui.set_focus(Shell::kStage);

    const std::vector<TimebarMark>& marks = timebar_.marks();  // nothing below changes the model
    const int w = static_cast<int>(at.w), h = static_cast<int>(std::lround(kBarHeight * s));
    const auto x_of = [&](float v) { return static_cast<int>(std::lround(x0 + (x1 - x0) * v)); };
    const int knobAt = x_of(timebar_.at_step(timebar_.now()));
    const toolui::Theme& theme = ui.theme();
    // What the picture shows, in one number: nothing is built while it stays.
    std::uint64_t shows = 1469598103934665603ull;
    const auto mix = [&shows](std::uint64_t v) { shows = (shows ^ v) * 1099511628211ull; };
    mix(static_cast<std::uint64_t>(w));
    mix(static_cast<std::uint64_t>(h));
    mix(static_cast<std::uint64_t>(knobAt));
    mix(theme.color(toolui::ColorRole::Text).to_rgba8());
    for (const TimebarMark& m : marks)
        if (!m.otherRun) mix(static_cast<std::uint64_t>(x_of(m.at)));
    if (!timebarPicture_ || timebarPictureOf_ != shows) {
        auto picture = std::make_shared<toolui::Canvas>();
        picture->width = static_cast<float>(w);
        picture->height = static_cast<float>(h);
        const float mid = static_cast<float>(h) * 0.5f, knob = static_cast<float>(knobAt);
        picture->under.push_back(
            {Rect{x0, mid - 2.0f * s, x1 - x0, 4.0f * s}, theme.color(toolui::ColorRole::LineStrong), 2.0f * s});
        picture->under.push_back(
            {Rect{x0, mid - 2.0f * s, knob - x0, 4.0f * s}, theme.color(toolui::ColorRole::TextDim), 2.0f * s});
        picture->over.push_back({Rect{knob - 6.0f * s, mid - 6.0f * s, 12.0f * s, 12.0f * s},
                                 theme.color(toolui::ColorRole::Text), 6.0f * s});
        for (const TimebarMark& m : marks)
            if (!m.otherRun)
                picture->over.push_back(
                    {Rect{static_cast<float>(x_of(m.at)) - 1.5f * s, s, 3.0f * s, static_cast<float>(h) - 2.0f * s},
                     theme.color(toolui::ColorRole::Text), s});
        timebarPicture_ = std::move(picture);
        timebarPictureOf_ = shows;
    }

    toolui::NodeDesc bar;
    bar.kind = "timebar";
    bar.role = toolui::Role::Slider;
    bar.name = "editor.app.time.bar"_k;
    bar.value = timebar_.when(timebar_.now());
    // The words are made only for the pointer over the bar: the bar is built at every frame of a game.
    if (response.hovered)
        bar.tooltip =
            toolui::Text("editor.timebar.say.dragToTakeTheGame"_k,
                         Json{{"why", why}, {"empty", (why.empty() ? "" : "\n")}, {"reach", timebar_figures().reach}});
    bar.input.drag = bar.input.focus = bar.input.arrows = bar.input.presses = true;
    bar.input.keepsKeyboard = true;  // a press on it or on a mark gives it the arrows
    bar.layout.height = kBarHeight;
    bar.layout.width = width;
    bar.layout.grow = width > 0.0f ? 0.0f : 1.0f;
    bar.layout.minWidth = kSliderMin;
    bar.layout.maxWidth = width > 0.0f ? width : kSliderMax;
    bar.layout.shrink = 1.0f;
    bar.canvas = timebarPicture_;
    const toolui::NodeIndex node = ui.open("bar", bar);
    if (at.w != ui.last_rect(id).w || at.w < 1.0f) ui.invalidate();
    for (std::size_t i = 0; i < marks.size(); ++i) {
        const TimebarMark& m = marks[i];
        if (m.otherRun) continue;  // no place on this run's bar: "Moments" lists it
        const std::string markKey = "mark" + std::to_string(i);
        const toolui::Response mark = ui.response(ui.child_id(markKey));
        if (mark.clicked()) {
            pause();
            timebar_.ask_mark(m.name);
            ui.invalidate();
            if (shell_->stage()) ui.set_focus(Shell::kStage);
        }
        if (mark.context) {
            timebarMenu_ = m.name;
            const Rect on = ui.last_rect(ui.child_id(markKey));
            timebarMenuAt_ = Vec2{on.x + on.w * 0.5f, on.y + on.h};
            ui.invalidate();
        }
        toolui::NodeDesc point;
        point.kind = "timemark";
        point.role = toolui::Role::Button;
        point.name = toolui::literal_text(m.name);
        if (mark.hovered)
            point.tooltip = toolui::Text("editor.timebar.say.clickToGoThereRight"_k,
                                         Json{{"name", m.name}, {"second", timebar_figures().moments[i].second}});
        point.input.click = point.input.focus = point.input.context = true;
        // A moment at the step on screen sits on the knob: only its upper part takes the pointer, the knob still drags.
        point.layout.width = 8.0f;
        point.layout.height = m.step == timebar_.now() ? kBarHeight * 0.35f : kBarHeight;
        point.placed = toolui::Placed{Vec2{(static_cast<float>(x_of(m.at))) / s - 4.0f, 0.0f}, 1.0f};
        const toolui::NodeIndex pointed = ui.open(markKey, point);
        ui.close();
        if (at_recording()) timebar_note("timebar:mark:" + m.name, id_of(ui, pointed));
    }
    ui.close();
    if (!at_recording()) return;
    timebar_note("timebar:bar", id_of(ui, node));
    // Its two ends and its middle: where a script drags from and to.
    const Rect now = ui.last_rect(id);
    const float mid = now.y + now.h * 0.5f;
    const auto point = [&](const char* name, float px) {
        timebar_note(name, id, Rect{now.x + px - 1.0f, mid - 1.0f, 2.0f, 2.0f});
    };
    point("timebar:oldest", x0);
    point("timebar:middle", (x0 + x1) * 0.5f);
    point("timebar:newest", x1);
}

void Editor::declare_timebar_mark_row(toolui::Ui& ui, const TimebarMark& m, std::size_t index, bool inMenu) {
    // (a mark's menu and the list can both show the row: the autotest tells them apart)
    const std::string tag = inMenu ? "timebar:menu-" : "timebar:";
    toolui::Layout across;
    across.direction = toolui::Direction::Row;
    across.align = toolui::Align::Center;
    across.gap = toolui::Space::X4;
    across.wrap = true;
    across.shrink = 0.0f;
    ui.row("row" + std::to_string(index), across);  // (a name can hold what a key cannot)
    const auto press = [&](std::string_view key, const toolui::Text& name, const std::string& track) {
        toolui::ButtonProps props;
        props.name = name;
        const toolui::ToggleResult r = toolui::button(ui, key, props);
        if (!track.empty()) timebar_note(track, id_of(ui, r.node));
        return r.clicked;
    };
    if (timebarRename_ == m.name) {
        toolui::TextFieldProps field;
        field.name = "editor.app.time.newName"_k;
        field.value = timebarRenameText_;
        field.maxLength = 64;
        field.layout.width = 180.0f;
        field.reportsEdits = false;
        const toolui::TextFieldResult typed = toolui::text_field(ui, "name", field);
        if (typed.changed || typed.committed || typed.submitted) timebarRenameText_ = typed.value;
        timebar_note(tag + "rename-text", id_of(ui, typed.node));
        const bool ok = press("ok", "editor.app.time.ok"_k, tag + "rename-ok");
        if (press("cancel", "editor.app.cancel"_k, tag + "rename-cancel")) timebarRename_.clear(), ui.invalidate();
        if ((typed.submitted || ok) && !timebarRename_.empty()) {
            const CommandResult r =
                engine_->commands().call("play.rename", Json::object({{"name", m.name}, {"to", timebarRenameText_}}));
            if (r.ok)
                timebarRename_.clear();
            else
                notify(
                    toolui::Text("editor.timebar.say.couldNotRenameIt"_k, Json{{"error", command_error_text(r.error)}}),
                    2);
            timebar_read();
            ui.invalidate();
        }
    } else {
        toolui::LabelProps says;
        const TimebarModel::Figures& figures = timebar_figures();
        const bool said = index < figures.moments.size() && figures.moments[index].first == m.name;
        says.text = toolui::literal_text(m.name + "  (" +
                                         (m.otherRun ? menu_words().resolve("editor.timebar.say.otherRun"_k)
                                          : said     ? figures.moments[index].second
                                                     : timebar_.when(m.step)) +
                                         ")");
        says.layout.grow = 1.0f;
        toolui::label(ui, "says", says);
        if (press("go", "editor.app.time.go"_k, tag + "go:" + m.name)) {
            pause();
            timebar_.ask_mark(m.name);
            ui.invalidate();
        }
        if (press("rename", "editor.app.time.rename"_k, tag + "rename:" + m.name)) {
            timebarRename_ = m.name;
            timebarRenameText_ = m.name;
            timebarForget_.clear();
            ui.invalidate();
        }
        const bool armed = timebarForget_ == m.name;
        if (press("forget", armed ? "editor.app.time.reallyForget"_k : "editor.app.time.forget"_k,
                  tag + "forget:" + m.name)) {
            if (armed) {  // the second click: a forgotten moment cannot be had back
                timebarForget_.clear();
                const CommandResult r = engine_->commands().call("play.forget", Json::object({{"name", m.name}}));
                if (!r.ok)
                    notify(toolui::Text("editor.timebar.say.couldNotForgetIt"_k,
                                        Json{{"error", command_error_text(r.error)}}),
                           2);
                timebar_read();
            } else {
                timebarForget_ = m.name;
            }
            ui.invalidate();
        }
    }
    ui.close();
}

void Editor::declare_timebar_popup(toolui::Ui& ui, const std::string& anchor, bool withBar) {
    toolui::PopoverProps props;
    props.name = "editor.app.time.moments"_k;
    props.anchor = anchor;
    props.layout.width = 420.0f;
    props.layout.gap = toolui::Space::X4;
    const toolui::PopoverResult open = toolui::popover_begin(ui, "list", props);  // (not the button's key)
    if (open.node != toolui::kNoNode) {
        const auto note = [&ui](std::string_view key, const toolui::Text& text) {
            toolui::LabelProps says;
            says.text = text;
            says.dim = true;
            says.wrap = true;
            says.font = toolui::FontStep::Small;
            toolui::label(ui, key, says);
        };
        const auto title = [&ui](std::string_view key, const toolui::Text& text) {
            toolui::LabelProps says;
            says.text = text;
            says.bold = true;
            toolui::label(ui, key, says);
        };
        if (withBar) {
            toolui::ButtonProps keep;
            keep.name = "editor.app.time.keep"_k;
            keep.tooltip = "editor.app.time.keepTip"_k;
            const toolui::ToggleResult r = toolui::button(ui, "keep", keep);
            timebar_note("timebar:keep", id_of(ui, r.node));
            if (r.clicked) timebar_keep_moment(), ui.invalidate();
            toolui::Layout across;
            across.direction = toolui::Direction::Row;
            across.align = toolui::Align::Center;
            across.gap = toolui::Space::X4;
            ui.row("bar-row", across);
            declare_timebar_slider(ui, kPopupSlider);
            toolui::LabelProps when;
            when.text = toolui::literal_text(timebar_.when(timebar_.now()));
            when.layout.width = kWhenWidth;
            toolui::label(ui, "when", when);
            ui.close();
        }
        if (!timebar_.why().empty()) note("why", toolui::literal_text(timebar_.why()));
        if (timebar_.kept()) note("reach", toolui::literal_text(timebar_figures().reach));

        title("kept-title", "editor.app.time.kept"_k);
        const std::vector<TimebarMark> marks = timebar_.marks();  // a row may forget one
        if (marks.empty()) note("none", "editor.app.time.none"_k);
        if (!marks.empty()) {
            toolui::ScrollAreaProps area;
            area.name = "editor.app.time.kept"_k;
            area.layout.maxHeight = 180.0f;
            area.layout.gap = toolui::Space::X2;
            toolui::scroll_area_begin(ui, "rows", area);
            for (std::size_t i = 0; i < marks.size(); ++i) declare_timebar_mark_row(ui, marks[i], i, false);
            toolui::scroll_area_end(ui);
        }

        title("keeping-title", "editor.app.time.keeping"_k);
        toolui::CheckboxProps keepPast;
        keepPast.name = "editor.app.time.keepPast"_k;
        keepPast.value = timebarPrefs_.keep ? toolui::CheckState::On : toolui::CheckState::Off;
        const toolui::CheckResult kept = toolui::checkbox(ui, "keep-past", keepPast);
        timebar_note("timebar:keep-past", id_of(ui, kept.node));
        if (kept.changed) timebarPrefs_.keep = kept.checked, ui.invalidate();
        const auto number = [&](std::string_view key, const toolui::Text& name, double& value, double lo, double hi,
                                const char* track) {
            toolui::Layout across;
            across.direction = toolui::Direction::Row;
            across.align = toolui::Align::Center;
            across.gap = toolui::Space::X4;
            ui.row(std::string(key) + "-row", across);
            toolui::NumberFieldProps field;
            field.name = name;
            field.value = value;
            field.min = lo;
            field.max = hi;
            field.decimals = 0;
            field.layout.width = 100.0f;
            field.reportsEdits = false;
            const toolui::NumberFieldResult r = toolui::number_field(ui, key, field);
            timebar_note(track, id_of(ui, r.node));
            toolui::LabelProps says;
            says.text = name;
            toolui::label(ui, "name", says);
            ui.close();
            if (r.changed || r.committed) {
                value = r.value;
                timebarPrefs_ = timebar_clamped(timebarPrefs_);
                ui.invalidate();
            }
        };
        number("seconds", "editor.app.time.seconds"_k, timebarPrefs_.seconds, kTimebarMinSeconds, kTimebarMaxSeconds,
               "timebar:seconds");
        number("memory", "editor.app.time.memory"_k, timebarPrefs_.memoryMB, kTimebarMinMB, kTimebarMaxMB,
               "timebar:memory");
        const ProjectSettings::RewindSettings& own = engine_->project().rewind;
        if (own.seconds > 0.0) {
            const auto whole = [](double v) { return std::to_string(std::llround(v)); };
            note("own", toolui::Text("editor.timebar.say.thisProjectSRuntimeRewind"_k,
                                     Json{{"seconds", whole(own.seconds)}, {"memoryMB", whole(own.memoryMB)}}));
        }
        note("local", "editor.app.time.local"_k);
    }
    toolui::popover_end(ui, open);
    if (open.closed) timebarPopup_ = false, ui.invalidate();
}

void Editor::declare_timebar(toolui::Ui& ui) {
    toolui::Layout across;
    across.direction = toolui::Direction::Row;
    across.align = toolui::Align::Center;
    across.justify = toolui::Justify::Center;
    across.gap = toolui::Space::X8;
    across.grow = 1.0f;
    across.minWidth = 0.0f;
    const std::string rowId = ui.child_id("time");
    const float room = ui.last_rect(rowId).w / ui.scale();
    ui.row("time", across);
    const bool compact = room > 0.0f && room < kCompactBelow;
    if (room <= 0.0f) ui.invalidate();  // the next build knows the room
    std::string anchor;
    const auto opener = [&](std::string_view key, const toolui::Text& name, const toolui::Text& tip,
                            const char* track) {
        toolui::ButtonProps props;
        props.name = name;
        props.tooltip = tip;
        props.layout.shrink = 0.0f;
        const toolui::ToggleResult r = toolui::button(ui, key, props);
        anchor = id_of(ui, r.node);
        timebar_note(track, anchor);
        if (r.clicked) timebarPopup_ = !timebarPopup_, ui.invalidate();
    };
    if (compact) {
        opener("open", "editor.app.time.open"_k,
               toolui::Text("editor.timebar.say.takeTheRunningGameBack"_k,
                            Json{{"why", (timebar_.why().empty() ? timebar_figures().reach : timebar_.why())}}),
               "toolbar:timebar");
    } else {
        toolui::ButtonProps keep;
        keep.name = "editor.app.time.keep"_k;
        keep.tooltip = "editor.app.time.keepTip"_k;
        keep.layout.shrink = 0.0f;
        const toolui::ToggleResult r = toolui::button(ui, "keep", keep);
        timebar_note("timebar:keep", id_of(ui, r.node));
        if (r.clicked) timebar_keep_moment(), ui.invalidate();
        declare_timebar_slider(ui, 0.0f);
        toolui::LabelProps when;
        when.text = toolui::literal_text(timebar_.when(timebar_.now()));
        when.layout.width = kWhenWidth;
        when.layout.shrink = 0.0f;
        toolui::label(ui, "when", when);
        opener("moments", "editor.app.time.moments"_k, "editor.app.time.momentsTip"_k, "toolbar:timebar-moments");
    }
    // While the toolbar has its own bar, the popup does not repeat it.
    if (timebarPopup_) declare_timebar_popup(ui, anchor, compact);
    if (!timebarMenu_.empty()) {
        const std::vector<TimebarMark>& marks = timebar_.marks();
        const auto it =
            std::find_if(marks.begin(), marks.end(), [this](const TimebarMark& m) { return m.name == timebarMenu_; });
        if (it == marks.end() && timebarRename_.empty()) {
            timebarMenu_.clear();
        } else if (it != marks.end()) {
            const TimebarMark mark = *it;  // the row may forget it
            toolui::PopoverProps props;
            props.name = toolui::literal_text(mark.name);
            props.anchor = anchor;
            props.at = Rect{timebarMenuAt_.x, timebarMenuAt_.y, 0.0f, 0.0f};
            props.layout.width = 420.0f;
            const toolui::PopoverResult open = toolui::popover_begin(ui, "mark-menu", props);
            if (open.node != toolui::kNoNode)
                declare_timebar_mark_row(ui, mark, static_cast<std::size_t>(it - marks.begin()), true);
            toolui::popover_end(ui, open);
            if (open.closed) timebarMenu_.clear(), ui.invalidate();
        }
    }
    // A rename or a first "Forget" ends with the menu it was in: the popup or a mark's right click.
    if (!timebarPopup_ && timebarMenu_.empty()) {
        timebarRename_.clear();
        timebarForget_.clear();
    }
    ui.close();
}

}  // namespace fa::editor
