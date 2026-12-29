// The Music panel (docs/editor/EDITOR_PANELS.md): the toolbar, the transport and the frame of the four views. The
// piano roll and the drum grid are in music_roll_panel.cpp, the arrangement and the mixer in music_mixer_panel.cpp.
#include "music_panel.h"

#include <cmath>
#include <format>

#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/tabs.h"
#include "music_panel_parts.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr float kPositionWidth = 190.0f;  // the line under the playhead keeps its place while it counts
constexpr double kRenderWait = 0.1;       // seconds between looks at a render under way

std::string time_text(double s) {
    return std::format("{:02}:{:04.1f}", static_cast<int>(s / 60.0), std::fmod(s, 60.0));
}

}  // namespace

MusicPanel::MusicPanel() {
    rollTool_.panel = this;
    gridTool_.panel = this;
}

MusicPanel::~MusicPanel() = default;

void MusicPanel::opened(const std::string& openError) {
    openError_ = openError;
    pendingSection_ = -2;
    drag_ = Drag::None;
    clear_selection();
    rollKey_.clear();
    rollDoc_ = ~std::uint64_t{0};
    gridKey_.clear();
    gridDoc_ = ~std::uint64_t{0};
    timelineDoc_ = ~std::uint64_t{0};
    fitPitch_ = true;
    view_.x = -double(parts::kGutter) / view_.zoomX;
    track_.clear();
    pattern_.clear();
    drumTrack_.clear();
    drumPattern_.clear();
    section_ = 0;
    cursorTick_ = 0.0;
    live_.key.clear();
    typed_.reset();
    measured_ = Json();
    levels_.clear();
}

bool MusicPanel::quiet() const { return drag_ == Drag::None && live_.key.empty(); }

double MusicPanel::idle(const MusicHost& host, double now) {
    if (!host.model || !host.preview) return -1.0;
    MusicModel& m = *host.model;
    MusicPreview& player = *host.preview;
    const double dt = lastNow_ < 0.0 ? 0.0 : std::clamp(now - lastNow_, 0.0, 0.25);
    lastNow_ = now;
    m.tick();
    player.update(static_cast<float>(dt));
    // An edit made while the song plays: the new render takes over where the old one is.
    if (player.playing() && player.source() != m.source().get() && m.source_is_fresh())
        player.replace_source(m.source());
    if (pendingSection_ != -2) {
        if (m.source()) {
            const int section = pendingSection_;
            pendingSection_ = -2;
            play(host, section, pendingLoop_);
        } else if (!m.busy()) {
            pendingSection_ = -2;
            if (host.notify)
                host.notify(
                    toolui::Text("editor.music.say.theSongCouldNotBe"_k,
                                 Json{{"renderError", (m.render_error().empty() ? m.error() : m.render_error())}}),
                    1);
        }
    }
    if (player.playing()) player.set_loop_section(loop_ ? player.loop_section() : -1);
    if (player.playing()) return 0.0;
    if (m.rendering()) return kRenderWait;
    return m.busy() || pendingSection_ != -2 ? 0.0 : -1.0;
}

void MusicPanel::play(const MusicHost& host, int section, bool loop) {
    MusicModel* m = host.model;
    if (!m || !host.preview || !m->is_open() || !m->valid()) return;
    const MusicSourcePtr source = m->source();
    if (!source) {
        pendingSection_ = section;
        pendingLoop_ = loop;
        m->request_render();
        return;
    }
    if (section >= static_cast<int>(source->map.sections.size())) section = -1;
    if (!host.preview->play(m->source(), section, static_cast<float>(intensity_))) {
        if (host.notify)
            host.notify(toolui::Text("editor.music.say.theSongCouldNotBe2"_k, Json{{"error", host.preview->error()}}),
                        1);
        return;
    }
    host.preview->set_loop_section(loop && section >= 0 ? section : -1);
}

void MusicPanel::toggle_play(const MusicHost& host) {
    if (!host.preview) return;
    if (host.preview->playing() || pendingSection_ != -2)
        stop(host);
    else
        play(host, -1, false);
}

void MusicPanel::stop(const MusicHost& host) {
    if (host.preview) host.preview->stop();
    pendingSection_ = -2;
}

void MusicPanel::report(const MusicHost& host, const MusicEditOutcome& out) {
    if (host.edited) host.edited(out);
}

// ---- Small controls ----------------------------------------------------------------------------------------------------

bool MusicPanel::button(toolui::Ui& ui, std::string_view key, const char* name, toolui::ButtonProps props) {
    if (name && *name) node(name, ui.child_id(key));
    const bool clicked = toolui::button(ui, key, props).clicked;
    if (clicked) ui.invalidate();
    return clicked;
}

bool MusicPanel::toggle(toolui::Ui& ui, std::string_view key, const std::string& name, Text label, bool on,
                        Text tooltip, bool enabled) {
    toolui::ButtonProps props;
    props.name = std::move(label);
    props.style = toolui::ButtonStyle::Toggle;
    props.on = on;
    props.tooltip = std::move(tooltip);
    props.enabled = enabled;
    props.reason = "editor.music.stopFirst"_k;
    node(name, ui.child_id(key));
    const bool clicked = toolui::button(ui, key, props).clicked;
    if (clicked) ui.invalidate();
    return clicked;
}

bool MusicPanel::check(toolui::Ui& ui, std::string_view key, const std::string& name, Text label, bool& value,
                       Text tooltip, bool enabled) {
    toolui::CheckboxProps props;
    props.name = std::move(label);
    props.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
    props.tooltip = std::move(tooltip);
    props.enabled = enabled;
    props.reason = "editor.music.stopFirst"_k;
    node(name, ui.child_id(key));
    const toolui::CheckResult r = toolui::checkbox(ui, key, props);
    if (!r.changed) return false;
    value = r.checked;
    ui.invalidate();
    return true;
}

bool MusicPanel::choose(toolui::Ui& ui, std::string_view key, const std::string& name, Text label,
                        const std::vector<std::string>& options, std::string& value, float width, Text tooltip,
                        bool enabled, const std::vector<std::string>* tips) {
    std::vector<toolui::DropOption> rows;
    rows.reserve(options.size());
    for (std::size_t i = 0; i < options.size(); ++i) {
        toolui::DropOption o;
        o.key = options[i];
        o.name = literal_text(options[i]);
        if (tips && i < tips->size()) o.tooltip = literal_text((*tips)[i]);
        rows.push_back(std::move(o));
    }
    node(name, ui.child_id(key));
    list(name + ":", ui.child_id(std::string(key) + ".list"));
    toolui::DropDownProps props;
    props.name = std::move(label);
    props.options = rows;
    props.value = value;
    props.allowNone = value.empty();
    props.tooltip = std::move(tooltip);
    props.enabled = enabled;
    props.reason = "editor.music.stopFirst"_k;
    props.layout.width = width;
    const toolui::DropDownResult picked = toolui::drop_down(ui, key, props);
    if (!picked.changed || picked.value == value) return false;
    value = picked.value;
    ui.invalidate();
    return true;
}

bool MusicPanel::number(toolui::Ui& ui, std::string_view key, const std::string& name, toolui::NumberFieldProps props,
                        double& value) {
    props.value = live_.key == name ? live_.number : value;
    props.reportsEdits = false;
    if (!props.enabled && props.reason.empty()) props.reason = "editor.music.stopFirst"_k;
    if (props.layout.width == toolui::kAuto) props.layout.width = 76.0f;
    node(name, ui.child_id(key));
    const toolui::NumberFieldResult r = toolui::number_field(ui, key, props);
    if (r.cancelled) {
        live_.key.clear();
        ui.invalidate();
        return false;
    }
    if (r.changed) live_ = Live{name, r.value};
    if (live_.key == name) liveSeen_ = true;
    if (!r.committed) return false;
    live_.key.clear();
    ui.invalidate();
    if (r.value == value) return false;
    value = r.value;
    return true;
}

toolui::TextFieldResult MusicPanel::text(toolui::Ui& ui, std::string_view key, const std::string& name, Text label,
                                         std::string& value, float width, Text tooltip, bool enabled) {
    toolui::TextFieldProps props;
    props.name = std::move(label);
    props.value = value;
    props.tooltip = std::move(tooltip);
    props.enabled = enabled;
    props.reason = "editor.music.stopFirst"_k;
    props.reportsEdits = false;
    props.maxLength = 120;
    props.layout.width = width;
    node(name, ui.child_id(key));
    const toolui::TextFieldResult r = toolui::text_field(ui, key, props);
    if (r.changed || r.committed) value = r.value;
    return r;
}

// ---- The panel ---------------------------------------------------------------------------------------------------------

void MusicPanel::declare(toolui::Ui& ui, const MusicHost& host) {
    nodes_.clear();
    lists_.clear();
    liveSeen_ = typedSeen_ = false;
    host_ = &host;
    rootId_ = ui.child_id("music");
    toolui::NodeDesc root;
    root.kind = "musicPanel";
    root.role = toolui::Role::Group;
    root.name = "editor.music.music"_k;
    root.layout.grow = 1.0f;
    root.layout.minWidth = root.layout.minHeight = 0.0f;
    root.layout.gap = toolui::Space::X4;
    root.layout.padding(toolui::Space::X6);
    root.input.focus = true;
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;
    if (wantsFocus_) {
        ui.set_focus(rootId_);
        wantsFocus_ = false;
    }
    root.input.shortcutScope = true;  // Ctrl+S saves the song while the keyboard is in the panel
    ui.open("music", root);
    const std::string& focus = ui.focus();
    focused_ = focus == rootId_ ||
               (focus.size() > rootId_.size() && focus.starts_with(rootId_) && focus[rootId_.size()] == '/');

    declare_toolbar(ui, host);
    MusicModel* m = host.model;
    if (!m || !m->is_open()) {
        parts::note(ui, "help", "editor.music.openHelp"_k, false, true);
        parts::note(ui, "create-help", "editor.music.createHelp"_k, false, true);
        if (!openError_.empty()) parts::note(ui, "open-error", literal_text(openError_), true, true);
    } else if (!m->valid()) {
        parts::note(ui, "broken", "editor.music.broken"_k, false, true);
        parts::note(ui, "error", literal_text(m->error()), true, true);
        parts::note(ui, "hint", "editor.music.brokenHint"_k, false, true);
    } else {
        if (!host.canEdit) parts::note(ui, "running", "editor.music.gameRuns"_k, false, true);
        if (!m->render_error().empty())
            parts::note(ui, "render-error", Text("editor.music.cannotRender"_k, Json{{"error", m->render_error()}}),
                        true, true);
        declare_transport(ui, host);

        const std::vector<toolui::TabItem> views = {{.key = "roll", .name = "editor.music.tabRoll"_k},
                                                    {.key = "drums", .name = "editor.music.tabDrums"_k},
                                                    {.key = "arrangement", .name = "editor.music.tabArrangement"_k},
                                                    {.key = "mixer", .name = "editor.music.tabMixer"_k}};
        toolui::TabsProps tabs;
        tabs.name = "editor.music.views"_k;
        tabs.tabs = views;
        tabs.value = views[static_cast<std::size_t>(tab_)].key;
        const std::string strip = ui.child_id("views") + "/strip/tab:";
        node("mus:tab_roll", strip + "roll");
        node("mus:tab_drums", strip + "drums");
        node("mus:tab_arrangement", strip + "arrangement");
        node("mus:tab_mixer", strip + "mixer");
        const toolui::TabsResult picked = toolui::tabs(ui, "views", tabs);
        for (std::size_t i = 0; i < views.size(); ++i)
            if (picked.value == views[i].key && static_cast<std::size_t>(tab_) != i) {
                tab_ = static_cast<Tab>(i);
                drag_ = Drag::None;
                live_.key.clear();
                ui.invalidate();
            }

        if (tab_ == Tab::Roll) {
            declare_roll_tab(ui, host);
        } else {
            toolui::ScrollAreaProps area;
            area.name = tabs.name;
            area.layout.grow = 1.0f;
            area.layout.minHeight = 0.0f;
            area.layout.gap = toolui::Space::X4;
            toolui::scroll_area(ui, "page", area, [&] {
                if (tab_ == Tab::Drums)
                    declare_drums_tab(ui, host);
                else if (tab_ == Tab::Arrangement)
                    declare_arrangement(ui, host);
                else
                    declare_mixer(ui, host);
            });
        }
    }
    ui.close();
    // A field that went away while it was typed in (another tab): the keyboard left it, so its text is kept; a number
    // that was being changed is not.
    if (!typedSeen_) keep_typed(host);
    if (!liveSeen_) live_.key.clear();
    if (act_) {
        const std::function<void()> act = std::move(act_);
        act_ = nullptr;
        act();
        ui.invalidate();
    }
    host_ = nullptr;
}

void MusicPanel::declare_toolbar(toolui::Ui& ui, const MusicHost& host) {
    MusicModel* m = host.model;
    const bool open = m && m->is_open();
    ui.row("toolbar", parts::wrapping_row());
    if (host.files && (filesRevision_ != host.filesRevision || filesSeen_ != host.files->size())) {
        fileOptions_.clear();
        fileOptions_.reserve(host.files->size());
        for (const std::string& f : *host.files) {
            toolui::DropOption o;
            o.key = f;
            o.name = literal_text(f);
            fileOptions_.push_back(std::move(o));
        }
        filesRevision_ = host.filesRevision;
        filesSeen_ = host.files->size();
    }
    parts::note(ui, "open-label", "editor.music.open"_k);
    list("mus:file:", ui.child_id("open.list"));
    node("mus:open", ui.child_id("open"));
    toolui::DropDownProps files;
    files.name = "editor.music.open"_k;
    files.options = fileOptions_;
    files.revision = filesRevision_ + 1;
    if (open) files.value = m->path();
    files.tooltip = fileOptions_.empty() ? Text("editor.music.noFiles"_k) : Text("editor.music.openTip"_k);
    files.enabled = !fileOptions_.empty();
    files.reason = "editor.music.noFiles"_k;
    files.layout.width = 220.0f;
    const toolui::DropDownResult picked = toolui::drop_down(ui, "open", files);
    const std::string wanted = picked.changed ? picked.value : std::string();
    if (open) {
        const bool editable = host.canEdit && m->valid();
        toolui::ButtonProps save;
        save.name = "editor.music.save"_k;
        save.style = overwrite_ ? toolui::ButtonStyle::Danger : toolui::ButtonStyle::Plain;
        save.enabled = editable;
        save.reason = host.canEdit ? Text("editor.music.notEditable"_k) : Text("editor.music.stopFirst"_k);
        save.tooltip = "editor.music.saveTip"_k;
        // A field takes the keyboard for itself, so the window's own Save shortcut never hears it there.
        save.shortcut = toolui::Shortcut{toolui::UiKey::S, true};
        if (button(ui, "save", "mus:save", save) && host.save) host.save();
        check(ui, "overwrite", "mus:overwrite", "editor.music.overwrite"_k, overwrite_, "editor.music.overwriteTip"_k,
              host.canEdit);
        toolui::ButtonProps reload;
        reload.name = "editor.music.reload"_k;
        reload.tooltip = "editor.music.reloadTip"_k;
        if (button(ui, "reload", "mus:reload", reload)) m->reload();
        if (m->busy()) parts::note(ui, "busy", "editor.music.rendering"_k);
        if (!m->status().empty()) parts::note(ui, "status", literal_text(m->status()));
    } else if (fileOptions_.empty()) {
        parts::note(ui, "no-songs", "editor.music.noFiles"_k);
    }
    ui.close();
    if (!wanted.empty() && host.open) {
        host.open(wanted);
        ui.invalidate();
    }
}

void MusicPanel::declare_transport(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    MusicPreview* player = host.preview;
    const bool playing = player && player->playing();
    const bool waiting = playing || pendingSection_ != -2;
    const SongDoc* doc = m.doc();
    ui.row("transport", parts::wrapping_row());
    toolui::ButtonProps run;
    run.name = waiting ? Text("editor.music.stop"_k) : Text("editor.music.play"_k);
    run.icon = waiting ? toolui::Icon::Stop : toolui::Icon::Play;
    run.style = toolui::ButtonStyle::Primary;
    run.shortcut = toolui::Shortcut{toolui::UiKey::Space};
    run.tooltip = "editor.music.playTip"_k;
    if (button(ui, "play", "mus:play", run)) toggle_play(host);

    const int sections = doc ? static_cast<int>(doc->sections.size()) : 0;
    section_ = std::clamp(section_, 0, std::max(0, sections - 1));
    std::vector<std::string> names;
    for (int i = 0; i < sections; ++i) names.push_back(doc->sections[static_cast<std::size_t>(i)].name);
    std::string chosen = names.empty() ? std::string() : names[static_cast<std::size_t>(section_)];
    if (names.empty()) {
        parts::note(ui, "no-sections", "editor.music.noSections"_k);
    } else if (choose(ui, "section", "mus:section", "editor.music.section"_k, names, chosen, 120.0f,
                      "editor.music.sectionTip"_k, true)) {
        for (int i = 0; i < sections; ++i)
            if (names[static_cast<std::size_t>(i)] == chosen) section_ = i;
    }
    toolui::ButtonProps part;
    part.name = "editor.music.playSection"_k;
    part.enabled = sections > 0;
    part.reason = "editor.music.noSections"_k;
    part.tooltip = "editor.music.playSectionTip"_k;
    if (button(ui, "play-section", "mus:play_section", part)) play(host, section_, loop_);
    if (check(ui, "loop", "mus:loop", "editor.music.loop"_k, loop_, "editor.music.loopTip"_k, true) && playing) {
        const MusicPreview::Where where = player->where();
        player->set_loop_section(loop_ ? (where.section >= 0 ? where.section : section_) : -1);
    }

    const double heard = player ? player->position_frames() : 0.0;
    if (playing || heard != 0) {
        const MusicPreview::Where where = player->where();
        const std::string section = doc && where.section >= 0 && where.section < sections
                                        ? doc->sections[static_cast<std::size_t>(where.section)].name
                                        : std::string();
        parts::note(ui, "position",
                    Text("editor.music.position"_k, Json{{"bar", where.bar},
                                                         {"beat", where.beat},
                                                         {"time", time_text(player->position_seconds())},
                                                         {"section", section}}),
                    false, false, kPositionWidth);
    } else {
        parts::note(ui, "position", "editor.music.stopped"_k, false, false, kPositionWidth);
    }

    const MusicSourcePtr source = m.source();
    const bool layered = source && source->layered;
    toolui::SliderProps level;
    level.name = "editor.music.intensity"_k;
    level.value = intensity_;
    level.decimals = 2;
    level.reset = 0.0;
    level.enabled = layered;
    level.reason = "editor.music.noLayers"_k;
    level.tooltip = "editor.music.intensityTip"_k;
    level.layout.width = 140.0f;
    node("mus:intensity", ui.child_id("intensity"));
    parts::note(ui, "intensity-label", "editor.music.intensity"_k);
    const toolui::NumberFieldResult moved = toolui::slider(ui, "intensity", level);
    const auto set = [&](double v) {
        intensity_ = std::clamp(v, 0.0, 1.0);
        if (playing) player->set_intensity(static_cast<float>(intensity_));
        ui.invalidate();
    };
    if (moved.changed || moved.committed) set(moved.value);
    const auto preset = [&](std::string_view key, const char* name, const Text& label, double v) {
        toolui::ButtonProps props;
        props.name = label;
        props.enabled = layered;
        props.reason = "editor.music.noLayers"_k;
        if (button(ui, key, name, props)) set(v);
    };
    preset("int-0", "mus:int_0", "editor.music.calm"_k, 0.0);
    preset("int-half", "mus:int_half", "editor.music.tense"_k, 0.5);
    preset("int-1", "mus:int_1", "editor.music.intense"_k, 1.0);
    if (playing && player->source_ptr()) {
        const std::vector<float> gains = player->stem_gains();
        const std::vector<MusicStem>& stems = player->source_ptr()->stems;
        for (std::size_t i = 0; i < gains.size() && i < stems.size() && stems.size() > 1; ++i) {
            toolui::ProgressProps bar;
            bar.name = Text("editor.music.layerGain"_k, Json{{"name", stems[i].name}});
            bar.value = std::clamp(gains[i], 0.0f, 1.0f);
            bar.layout.width = 90.0f;
            const std::string key = "gain." + std::to_string(i);
            parts::note(ui, key + ".name", literal_text(stems[i].name));
            toolui::progress(ui, key, bar);
        }
    }
    ui.close();
}

}  // namespace fa::editor
