// The 3D view of the Animation panel: its frame, the toolbar, the shapes and bones at the left, the dope sheet and what
// the sheet asks of its host. The picture is in anim3d_view_picture.cpp, the column at the right in
// anim3d_view_inspector.cpp.
#include <algorithm>
#include <cmath>
#include <format>
#include <unordered_map>

#include "anim3d_view_parts.h"
#include "editor_internal.h"
#include "ui_backend.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

namespace stdfs = std::filesystem;
namespace menus = toolui::menus;
using toolui::literal_text;
using toolui::operator""_k;
using anim3d::mark;
using anim3d::note;
using anim3d::sized;
using anim3d::stack;
using anim3d::wrap_row;

namespace {

constexpr const char* kMirrorFrom[] = {"swap", "left", "right"};

toolui::ButtonProps plain(toolui::Text name, toolui::Text tooltip = {}) {
    toolui::ButtonProps props;
    props.name = std::move(name);
    props.tooltip = std::move(tooltip);
    return props;
}

toolui::NumberFieldProps number(toolui::Text name, double value, double min, double max, double step, int decimals,
                                float width) {
    toolui::NumberFieldProps props;
    props.name = name;
    props.tooltip = std::move(name);
    props.value = value;
    props.min = min;
    props.max = max;
    props.step = step;
    props.decimals = decimals;
    props.layout = sized(width);
    return props;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- the bone rows --
// The bones without a chain first, then each chain under its name. Built again when the clip, the rig or the filter is
// another.
class Anim3DView::Bones final : public toolui::ListModel {
public:
    struct Row {
        std::string key, text, bone;  // bone "": the header of a chain
        int depth = 0;
        int chain = -1;  // which of the rig's chains, for its colour
    };

    std::vector<Row> items;
    std::unordered_map<std::string, std::size_t> at;
    std::string built;  // of which revision, rig and filter
    std::uint64_t stamp = 1;

    std::size_t count() const override { return items.size(); }
    std::string key(std::size_t row) const override { return items[row].key; }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        const auto it = at.find(std::string(key));
        return it == at.end() ? std::nullopt : std::optional<std::size_t>(it->second);
    }
    std::string text(std::size_t row) const override { return items[row].text; }
    std::uint64_t revision() const override { return stamp; }

    void build(const Anim3DModel& m, const std::string& filter) {
        items.clear();
        at.clear();
        ++stamp;
        std::string want = filter;
        std::transform(want.begin(), want.end(), want.begin(),
                       [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
        const std::vector<Anim3DBoneRow> bones = m.rows();
        const auto holds = [&](const std::string& name) {
            if (want.empty()) return true;
            std::string low = name;
            std::transform(low.begin(), low.end(), low.begin(),
                           [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
            return low.find(want) != std::string::npos;
        };
        const std::vector<std::string> chains = m.chain_names();
        std::vector<std::vector<const Anim3DBoneRow*>> in(chains.size());
        const auto add = [&](const Anim3DBoneRow& bone, int depth, int chain) {
            Row row;
            row.bone = bone.name;
            row.key = "b:" + menus::escaped_key(bone.name);
            row.text = bone.keys > 0 ? std::format("{}  ({})", bone.name, bone.keys) : bone.name;
            row.depth = want.empty() ? std::min(depth, 16) : 0;
            row.chain = chain;
            push(std::move(row));
        };
        for (const Anim3DBoneRow& bone : bones) {
            if (!holds(bone.name)) continue;
            const std::string chain = m.chain_of(bone.node);
            const auto it = chain.empty() ? chains.end() : std::find(chains.begin(), chains.end(), chain);
            if (it == chains.end())
                add(bone, bone.depth, -1);
            else
                in[static_cast<std::size_t>(it - chains.begin())].push_back(&bone);
        }
        for (std::size_t c = 0; c < chains.size(); ++c) {
            if (in[c].empty()) continue;
            Row header;
            header.key = "c:" + menus::escaped_key(chains[c]);
            header.text = chains[c];
            header.chain = static_cast<int>(c);
            push(std::move(header));
            const int first = in[c].front()->depth;
            for (const Anim3DBoneRow* bone : in[c])
                add(*bone, std::max(0, bone->depth - first) + 1, static_cast<int>(c));
        }
    }

private:
    void push(Row row) {
        if (at.emplace(row.key, items.size()).second) items.push_back(std::move(row));
    }
};

// -------------------------------------------------------------------------------------------------------------- the view --
Anim3DView::Anim3DView(Editor& ed) : ed_(ed), bones_(std::make_unique<Bones>()) { sheet_.host = this; }

Anim3DView::~Anim3DView() = default;

Anim3DModel& Anim3DView::model() { return ed_.anim3d_ensure_model(); }

void Anim3DView::release() {
    listJob_.cancel();
    meshJob_.cancel();
    render_.cancel();
    ++generation_;
    askedKey_ = ~std::uint64_t{0};
    built_.reset();
    builtRevision_ = seenRevision_ = ~std::uint64_t{0};
    builtKey_.clear();
    lanesKey_.clear();
    pickedKey_.clear();
    interpKey_.clear();
    held_.clear();
    heldValue_.reset();
    sheet_.cancel();
    sheet_.data = SheetData{};
    sheet_.changed();
    cache_.clear();
    tracks_.clear();
    bones_->items.clear();
    bones_->at.clear();
    bones_->built.clear();
    ++bones_->stamp;
    docRig_.clear();
    doc_.clear();
    docFiles_ = ~std::uint64_t{0};
    listsStale_ = true;
    newOpen_ = false;
    playedAt_ = springAt_ = -1.0;
}

void Anim3DView::cancel() {
    sheet_.cancel();
    cancel_gesture();
    ed_.anim3d_.playing = false;
    playedAt_ = -1.0;
    newOpen_ = false;
}

void Anim3DView::selection_changed() {
    ++ed_.anim3d_.selRevision;
    sheet_.changed();
}

const std::string& Anim3DView::doc() {
    Anim3DModel& m = model();
    const std::uint64_t files = ed_.files_revision();
    if (docRig_ != m.rig_path() || docFiles_ != files) {
        docRig_ = m.rig_path();
        docFiles_ = files;
        doc_ = anim3d::rig_document_of(ed_.projectDir_, docRig_);
    }
    return doc_;
}

void Anim3DView::sync() {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    if (m.revision() == seenRevision_) return;
    seenRevision_ = m.revision();
    for (auto it = u.selection.begin(); it != u.selection.end();)
        it = m.key_at(*it) ? std::next(it) : u.selection.erase(it);
    selection_changed();
    const auto clip = m.clip();
    if (!clip || u.selectedEvent >= static_cast<int>(clip->events.size())) u.selectedEvent = -1;
    if (u.selectedMarker >= static_cast<int>(m.markers().size())) u.selectedMarker = -1;
    if (!u.bone.empty() && m.rig() && m.node_of(u.bone) < 0) u.bone.clear();
}

void Anim3DView::update(double now) {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    if (meshJob_.ready()) {
        const MeshNode found = meshJob_.take();
        u.morphMeshPath = found.path;
        u.morphMeshStamp = found.stamp;
        u.morphMeshNode = found.node;
        ed_.wake_in(0.0, "anim shapes");
    }
    // Textures replaced a few frames ago can go now: nothing on screen draws them any more.
    std::erase_if(u.graveyard, [frame = ed_.uiFrame_](const Anim3DUi::Dead& dead) {
        if (dead.frame + 4 >= frame) return false;
        ui::destroy_texture(dead.image, dead.view);
        return true;
    });
    if (ed_.play_ != PlayState::Edit) {
        u.playing = false;
        playedAt_ = -1.0;
        cancel_gesture();
        return;
    }
    if (m.is_open() && u.drag == Anim3DUi::Drag::None && !sheet_.dragging() &&
        ed_.files_due(u.lastPoll, u.seen, 0.33)) {
        if (m.poll()) {
            u.status = toolui::Text("editor.anim3d_view.say.theFileChangedOnDisk"_k);
            ed_.wake_in(0.0, "anim file");
        }
    }
    sync();
    follow_scene();
    if (m.clip()) u.playhead = std::clamp(u.playhead, 0.0, static_cast<double>(m.clip()->duration));
    if (u.playing && m.clip()) {
        ed_.keep_previewing();
        const double duration = static_cast<double>(m.clip()->duration);
        if (playedAt_ >= 0.0) u.playhead += std::clamp(now - playedAt_, 0.0, 0.1) * static_cast<double>(u.speed);
        playedAt_ = now;
        if (duration <= 0.0) {
            u.playhead = 0.0;
            u.playing = false;
        } else if (u.playhead >= duration) {
            if (u.loopPreview) {
                u.playhead = std::fmod(u.playhead, duration);
            } else {
                u.playhead = duration;
                u.playing = false;
            }
        }
        ed_.wake_in(0.0, "anim playback");
    } else {
        playedAt_ = -1.0;
    }
    u.keysDrawn = static_cast<int>(sheet_.keys_drawn());
    take_picture();
}

// What the selected entity says about its shapes: the names and weights of its MorphWeights, and the node of its model
// that carries them (read on a thread: a model can be large).
void Anim3DView::follow_scene() {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    m.set_shape_names(ed_.anim3d_morph_names());
    const Entity e = ed_.anim3d_morph_entity();
    const MorphWeights* weights = e != kNullEntity ? ed_.world().get<MorphWeights>(e) : nullptr;
    std::map<std::string, float> values;
    if (weights && weights->names.is_array()) {
        for (std::size_t i = 0; i < weights->names.size(); ++i)
            if (weights->names[i].is_string())
                values[weights->names[i].get<std::string>()] = i < weights->weights.size() ? weights->weights[i] : 0.0f;
    }
    if (weights) m.set_shape_values(std::move(values));
    const MeshRenderer* mesh = e != kNullEntity ? ed_.world().get<MeshRenderer>(e) : nullptr;
    const std::string path = mesh ? mesh->mesh : std::string();
    if (path.empty()) {
        u.morphMeshPath.clear();
        u.morphMeshNode.clear();
        m.set_shape_node(std::string());
        return;
    }
    const bool look = ed_.files_due(u.morphMeshAt, u.morphMeshSeen, 0.5);
    if ((path != u.morphMeshPath || look) && !meshJob_.running() && !meshJob_.ready()) {
        meshJob_.start_quiet(
            "anim shapes",
            [dir = ed_.projectDir_, path, oldPath = u.morphMeshPath, oldStamp = u.morphMeshStamp,
             oldNode = u.morphMeshNode](const std::atomic<bool>&) {
                MeshNode out{path, {}, 0};
                const stdfs::path file = fs::path_from_utf8(dir) / fs::path_from_utf8(path);
                std::error_code ec;
                const auto time = stdfs::last_write_time(file, ec);
                const std::int64_t mtime = ec ? 0 : static_cast<std::int64_t>(time.time_since_epoch().count());
                const std::uintmax_t size = stdfs::file_size(file, ec);
                out.stamp = mtime ^ (ec ? 0 : static_cast<std::int64_t>(size) << 1) ^ 1;
                if (path == oldPath && out.stamp == oldStamp) {
                    out.node = oldNode;
                    return out;
                }
                const auto skeleton = load_skeleton(path);
                if (skeleton.ok() && *skeleton)
                    for (const SkelNode& n : (*skeleton)->nodes)
                        if (n.morphTargets > 0) {
                            out.node = n.name;
                            break;
                        }
                return out;
            },
            [oldPath = u.morphMeshPath, oldStamp = u.morphMeshStamp](const MeshNode& found) {
                return found.path != oldPath || found.stamp != oldStamp;
            });
    }
    m.set_shape_node(u.morphMeshNode);
}

// ----------------------------------------------------------------------------------------------------------- the frame --
void Anim3DView::declare(toolui::Ui& ui) {
    Anim3DUi& u = ed_.anim3d_;
    nodes_.clear();
    lists_.clear();
    boneRows_.clear();
    marks_.clear();
    boneList_.clear();
    pictureId_.clear();
    sheetShown_ = false;
    Anim3DModel& m = model();
    rootId_ = ui.child_id("clips3d");

    toolui::Layout root;
    root.grow = 1.0f;
    root.minHeight = 0.0f;
    root.gap = toolui::Space::X6;
    root.paddingX = toolui::Space::X8;
    root.paddingY = toolui::Space::X6;
    toolui::ScrollAreaProps area;
    area.name = "editor.anim3d.panel"_k;
    area.layout = root;
    const float scale = std::max(ui.scale(), 0.001f);
    if (const Rect r = ui.last_rect(rootId_); r.w > 0.0f && r.h > 0.0f) {
        if (std::fabs(r.w / scale - panelWidth_) > 0.5f || std::fabs(r.h / scale - panelHeight_) > 0.5f)
            ui.invalidate();
        panelWidth_ = r.w / scale;
        panelHeight_ = r.h / scale;
    }
    const float width = panelWidth_ > 0.0f ? panelWidth_ : 1100.0f;
    const float height = panelHeight_ > 0.0f ? panelHeight_ : 640.0f;
    toolui::scroll_area(ui, "clips3d", area, [&] {
        aboveId_ = ui.child_id("above");
        if (const Rect r = ui.last_rect(aboveId_); r.h > 0.0f) {
            if (std::fabs(r.h / scale - aboveHeight_) > 0.5f) ui.invalidate();
            aboveHeight_ = r.h / scale;
        }
        const bool running = ed_.play_ != PlayState::Edit;
        ui.column("above", stack(toolui::Space::X6));
        if (ed_.animClips_) ed_.animClips_->declare_motion(ui, nodes_);
        if (running) {
            u.playing = false;
            note(ui, "running", "editor.anim3d.running"_k);
        } else {
            sync();
            scan_lists(ui);
            declare_toolbar(ui);
            if (!u.status.empty()) {
                mark(nodes_, ui, "a3:status", note(ui, "status", u.status, toolui::ColorRole::TextDim));
            }
            if (!m.is_open() || !m.clip()) {
                note(ui, "choose", "editor.anim3d.choose"_k);
                note(ui, "chooseHint", "editor.anim3d.chooseHint"_k, toolui::ColorRole::TextDim);
                if (!u.openError.empty()) note(ui, "openError", literal_text(u.openError), toolui::ColorRole::Danger);
                if (!m.error().empty() && m.error() != u.openError)
                    note(ui, "error", literal_text(m.error()), toolui::ColorRole::Danger);
            } else if (!m.shown_over().empty()) {
                note(ui, "additive", {"editor.anim3d.additive"_k, Json::object({{"over", m.shown_over()}})},
                     toolui::ColorRole::TextDim);
            }
        }
        ui.close();
        if (running || !m.is_open() || !m.clip()) return;

        const float sheetHeight = std::clamp(height * 0.36f, 130.0f, 280.0f);
        const float top = std::max(160.0f, height - aboveHeight_ - sheetHeight - 56.0f);
        toolui::Layout middle;
        middle.direction = toolui::Direction::Row;
        middle.height = top;
        middle.shrink = 0.0f;
        middle.gap = toolui::Space::X8;
        ui.row("main", middle);
        {
            toolui::Layout left = stack();
            left.width = std::clamp(width * 0.17f, 150.0f, 230.0f);
            left.height = top;
            left.minHeight = 0.0f;
            ui.column("left", left);
            declare_left(ui);
            ui.close();
            declare_middle(ui, top);
            declare_inspector(ui, std::clamp(width * 0.26f, 250.0f, 340.0f), top);
        }
        ui.close();
        declare_sheet_bar(ui);
        declare_sheet(ui, sheetHeight);
    });
    take_picture();
}

// ------------------------------------------------------------------------------------------------------------- toolbar --
void Anim3DView::scan_lists(toolui::Ui& ui) {
    Anim3DUi& u = ed_.anim3d_;
    if (listJob_.ready()) {
        Lists found = listJob_.take();
        u.clipList = std::move(found.clips);
        u.rigList = std::move(found.rigs);
        ++listsRevision_;
        ui.invalidate();
    }
    const std::uint64_t files = ed_.files_revision();
    if ((!listsStale_ && files == listsFiles_) || listJob_.running()) return;
    listsStale_ = false;
    listsFiles_ = files;
    listJob_.start("anim3d lists", [dir = ed_.projectDir_](const std::atomic<bool>& cancel) {
        Lists out;
        const stdfs::path root = fs::path_from_utf8(dir);
        std::error_code ec;
        int seen = 0;
        for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
             !ec && it != end && !cancel.load(); it.increment(ec)) {
            const std::string name = fs::path_to_utf8(it->path().filename());
            std::error_code type;
            if (it->is_directory(type)) {
                if (!name.empty() && (name[0] == '.' || name == "build" || name == "node_modules" || name == "dist"))
                    it.disable_recursion_pending();
                continue;
            }
            if (++seen > 40000) break;
            const bool rig = ends_with(name, ".rig.glb") || ends_with(name, ".rig.json");
            const bool clip = ends_with(name, ".anim.json");
            if (!rig && !clip) continue;
            const std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
            if (clip) {
                if (anim3d_file_is_3d(dir, rel)) out.clips.push_back(rel);
                continue;
            }
            // A .rig.json whose .rig.glb is next to it is listed once, by the baked one.
            std::error_code exists;
            if (ends_with(rel, ".rig.json") &&
                stdfs::exists(root / fs::path_from_utf8(rel.substr(0, rel.size() - 9) + ".rig.glb"), exists))
                continue;
            out.rigs.push_back(rel);
        }
        std::sort(out.clips.begin(), out.clips.end());
        std::sort(out.rigs.begin(), out.rigs.end());
        return out;
    });
}

void Anim3DView::declare_toolbar(toolui::Ui& ui) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    const auto button = [&](std::string_view key, const std::string& at, const toolui::ButtonProps& props) {
        const auto r = toolui::button(ui, key, props);
        mark(nodes_, ui, at, r.node);
        return r.clicked;
    };
    // The clip or the rig: a drop down over the files of the project.
    const auto chooser = [&](std::string_view key, const std::string& at, const std::string& prefix,
                             const toolui::Text& name, const toolui::Text& tip, const toolui::Text& none,
                             const std::vector<std::string>& files, const std::string& current, bool& wasOpen) {
        std::vector<toolui::DropOption> options;
        options.reserve(files.size() + 1);
        if (!current.empty() && std::find(files.begin(), files.end(), current) == files.end())
            options.push_back({menus::escaped_key(current), literal_text(current)});
        for (const std::string& file : files) options.push_back({menus::escaped_key(file), literal_text(file)});
        toolui::DropDownProps props;
        props.name = name;
        props.tooltip = options.empty() ? none : tip;
        props.options = options;
        props.value = current.empty() ? std::string() : menus::escaped_key(current);
        props.allowNone = true;
        props.enabled = !options.empty() || listsRevision_ == 1;
        props.reason = none;
        props.layout = sized(220.0f);
        const auto picked = toolui::drop_down(ui, key, props);
        mark(nodes_, ui, at, picked.node);
        const bool open =
            picked.node != toolui::kNoNode && ui.find(std::string(ui.node(picked.node).id) + ".list") != nullptr;
        if (picked.node != toolui::kNoNode) lists_.emplace_back(prefix, ui.node(picked.node).id);
        if (open && !wasOpen) {
            listsStale_ = true;
            ui.invalidate();
        }
        wasOpen = open;
        std::string chosen;
        if (picked.changed)
            for (const std::string& file : files)
                if (menus::escaped_key(file) == picked.value) chosen = file;
        return chosen;
    };

    ui.row("files", wrap_row());
    {
        const std::string clip =
            chooser("clip", "a3:clip", "a3:clip:", "editor.anim3d.clip"_k, "editor.anim3d.clip"_k,
                    "editor.anim3d.noClips"_k, u.clipList, m.is_open() ? m.path() : std::string(), clipListOpen_);
        if (!clip.empty() && !(m.is_open() && clip == m.path())) {
            ed_.open_anim3d_clip(clip);
            ui.invalidate();
        }
        const std::string rig =
            chooser("rig", "a3:rig", "a3:rig:", "editor.anim3d.rig"_k, "editor.anim3d.rigTip"_k,
                    "editor.anim3d.noRigs"_k, u.rigList, m.has_rig() ? m.rig_path() : std::string(), rigListOpen_);
        if (!rig.empty() && m.is_open() && rig != m.rig_path()) {
            m.set_rig(rig);
            if (m.has_rig()) u.lastRig = rig;
            ++generation_;
            askedKey_ = ~std::uint64_t{0};
            u.frameRig.clear();
            ui.invalidate();
        }
        newAnchor_ = ui.child_id("new");
        toolui::ButtonProps make = plain("editor.anim3d.newClip"_k);
        make.icon = toolui::Icon::Add;
        if (button("new", "a3:newclip", make)) {
            newOpen_ = !newOpen_;
            newFocus_ = newOpen_;
            ui.invalidate();
        }
    }
    ui.close();
    declare_new_clip(ui);
    if (!m.is_open() || !m.clip()) return;
    const double duration = static_cast<double>(m.clip()->duration);

    ui.row("play", wrap_row());
    {
        toolui::ButtonProps play = plain(u.playing ? "editor.anim3d.pause"_k : "editor.anim3d.play"_k);
        play.icon = u.playing ? toolui::Icon::Pause : toolui::Icon::Play;
        play.style = toolui::ButtonStyle::Primary;
        if (button("play", "a3:play", play)) {
            toggle_play();
            ui.invalidate();
        }
        toolui::CheckboxProps loop;
        loop.name = "editor.anim3d.loop"_k;
        loop.value = u.loopPreview ? toolui::CheckState::On : toolui::CheckState::Off;
        const auto looped = toolui::checkbox(ui, "loop", loop);
        mark(nodes_, ui, "a3:loop", looped.node);
        if (looped.changed) u.loopPreview = looped.checked;
        toolui::NumberFieldProps speed =
            number("editor.anim3d.speed"_k, static_cast<double>(u.speed), 0.1, 2.0, 0.01, 1, 64.0f);
        speed.unit = "x";
        const auto sped = toolui::number_field(ui, "speed", speed);
        mark(nodes_, ui, "a3:speed", sped.node);
        if (sped.changed) u.speed = static_cast<float>(std::clamp(sped.value, 0.1, 2.0));
        toolui::LabelProps time;
        time.text = {"editor.anim3d.time"_k, Json::object({{"now", std::format("{:.2f}", u.playhead)},
                                                           {"end", std::format("{:.2f}", duration)}})};
        time.layout = sized(96.0f);
        toolui::label(ui, "time", time);
        toolui::CheckboxProps snap;
        snap.name = "editor.anim3d.snap"_k;
        snap.tooltip = {"editor.anim3d.snapTip"_k, Json::object({{"fps", u.fps}})};
        snap.value = u.snap ? toolui::CheckState::On : toolui::CheckState::Off;
        const auto snapped = toolui::checkbox(ui, "snap", snap);
        mark(nodes_, ui, "a3:snap", snapped.node);
        if (snapped.changed) {
            u.snap = snapped.checked;
            sheet_.changed();
            ui.invalidate();
        }
        if (u.snap) {
            const auto rate =
                toolui::number_field(ui, "fps", number("editor.anim3d.fps"_k, u.fps, 1.0, 240.0, 1.0, 0, 56.0f));
            mark(nodes_, ui, "a3:fps", rate.node);
            if (rate.changed) {
                u.fps = static_cast<int>(std::clamp(rate.value, 1.0, 240.0));
                sheet_.changed();
            }
        }
    }
    ui.close();

    ui.row("pose", wrap_row());
    {
        const bool hasBone = !u.bone.empty() && m.node_of(u.bone) >= 0;
        const auto key_button = [&](std::string_view key, const std::string& at, toolui::Text name, int channel) {
            toolui::ButtonProps props = plain(std::move(name), "editor.anim3d.keyRotationTip"_k);
            if (channel == 1) props.tooltip = "editor.anim3d.keyPositionTip"_k;
            props.enabled = hasBone && m.has_rig();
            props.reason = m.has_rig() ? "editor.anim3d.pickBone"_k : "editor.anim3d.needRig"_k;
            if (!button(key, at, props)) return;
            const double t = ed_.anim3d_snap(u.playhead);
            const Anim3DEdit edit = m.key_sampled(u.bone, channel, t);
            ed_.anim3d_commit(edit);
            if (edit.ok) {
                u.selection = {Key3D{u.bone, channel, key3d_ms(t), {}}};
                selection_changed();
            }
            ui.invalidate();
        };
        key_button("keyrot", "a3:key", "editor.anim3d.keyRotation"_k, 0);
        key_button("keypos", "a3:keypos", "editor.anim3d.keyPosition"_k, 1);

        const toolui::DropOption sides[] = {{"swap", "editor.anim3d.mirrorSwap"_k},
                                            {"left", "editor.anim3d.mirrorLeft"_k},
                                            {"right", "editor.anim3d.mirrorRight"_k}};
        toolui::DropDownProps from;
        from.name = "editor.anim3d.mirrorFrom"_k;
        from.tooltip = "editor.anim3d.mirrorFrom"_k;
        from.options = sides;
        from.value = kMirrorFrom[std::clamp(u.mirrorFrom, 0, 2)];
        from.enabled = m.has_rig();
        from.reason = "editor.anim3d.needRig"_k;
        from.layout = sized(120.0f);
        const auto side = toolui::drop_down(ui, "mirrorfrom", from);
        mark(nodes_, ui, "a3:mirrorfrom", side.node);
        if (side.node != toolui::kNoNode) lists_.emplace_back("a3:mirrorfrom:", ui.node(side.node).id);
        if (side.changed)
            for (int i = 0; i < 3; ++i)
                if (side.value == kMirrorFrom[i]) u.mirrorFrom = i;
        toolui::ButtonProps mirror = plain("editor.anim3d.mirror"_k, "editor.anim3d.mirrorTip"_k);
        mirror.enabled = m.has_rig();
        mirror.reason = "editor.anim3d.needRig"_k;
        if (button("mirror", "a3:mirror", mirror)) {
            const double t = ed_.anim3d_snap(u.playhead);
            const double to = u.mirrorOther ? ed_.anim3d_snap(static_cast<double>(u.mirrorTo)) : t;
            ed_.anim3d_commit(m.mirror(t, to, kMirrorFrom[std::clamp(u.mirrorFrom, 0, 2)]));
            ui.invalidate();
        }
        toolui::CheckboxProps other;
        other.name = "editor.anim3d.mirrorOther"_k;
        other.tooltip = "editor.anim3d.mirrorOtherTip"_k;
        other.value = u.mirrorOther ? toolui::CheckState::On : toolui::CheckState::Off;
        const auto at = toolui::checkbox(ui, "mirrorother", other);
        mark(nodes_, ui, "a3:mirrorother", at.node);
        if (at.changed) {
            u.mirrorOther = at.checked;
            ui.invalidate();
        }
        if (u.mirrorOther) {
            toolui::NumberFieldProps to = number("editor.anim3d.mirrorTo"_k, static_cast<double>(u.mirrorTo), 0.0,
                                                 std::max(0.0, duration), 0.01, 2, 64.0f);
            to.unit = "s";
            const auto r = toolui::number_field(ui, "mirrorto", to);
            mark(nodes_, ui, "a3:mirrorto", r.node);
            if (r.changed) u.mirrorTo = static_cast<float>(std::clamp(r.value, 0.0, std::max(0.0, duration)));
        }

        toolui::ButtonProps strip = plain("editor.anim3d.filmstrip"_k, "editor.anim3d.filmstripTip"_k);
        strip.enabled = m.has_rig();
        strip.reason = "editor.anim3d.needRig"_k;
        if (button("filmstrip", "a3:filmstrip", strip)) {
            ed_.anim3d_show_filmstrip();
            ui.invalidate();
        }
        toolui::ButtonProps weights = plain("editor.anim3d.weights"_k, "editor.anim3d.weightsTip"_k);
        weights.enabled = m.has_rig() && !doc().empty();
        weights.reason = m.has_rig() ? "editor.anim3d.weightsNoDoc"_k : "editor.anim3d.needRig"_k;
        if (button("weights", "a3:weights", weights)) {
            ed_.anim3d_show_weights();
            ui.invalidate();
        }
    }
    ui.close();
}

void Anim3DView::declare_new_clip(toolui::Ui& ui) {
    if (!newOpen_) return;
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    toolui::PopoverProps props;
    props.name = "editor.anim3d.newClip"_k;
    props.anchor = newAnchor_;
    props.layout.width = 240.0f;
    props.layout.gap = toolui::Space::X6;
    const auto state = toolui::popover(ui, "newclip", props, [&] {
        const bool valid = !u.newClipName.empty() && u.newClipName.find_first_of("/\\") == std::string::npos;
        toolui::TextFieldProps name;
        name.name = "editor.anim3d.name"_k;
        name.value = u.newClipName;
        const std::string nameId = ui.child_id("name");
        const auto n = toolui::text_field(ui, "name", name);
        mark(nodes_, ui, "a3:newclip:name", n.node);
        if (newFocus_) {
            ui.set_focus(nameId);
            newFocus_ = false;
        }
        if (n.changed) u.newClipName = n.value;
        toolui::NumberFieldProps seconds =
            number("editor.anim3d.seconds"_k, static_cast<double>(u.newClipDuration), 0.1, 60.0, 0.05, 2, 100.0f);
        const auto s = toolui::number_field(ui, "seconds", seconds);
        mark(nodes_, ui, "a3:newclip:seconds", s.node);
        if (s.changed) u.newClipDuration = static_cast<float>(std::clamp(s.value, 0.1, 60.0));
        toolui::ButtonProps create = plain("editor.anim3d.create"_k);
        create.enabled = valid;
        create.reason = "editor.anim3d.badName"_k;
        const auto c = toolui::button(ui, "create", create);
        mark(nodes_, ui, "a3:newclip:create", c.node);
        if (!valid) note(ui, "bad", "editor.anim3d.badName"_k, toolui::ColorRole::TextDim);
        if (!valid || !(c.clicked || n.submitted)) return;
        const std::string path = "anim/" + u.newClipName + ".anim.json";
        Json args =
            Json::object({{"path", path}, {"duration", static_cast<double>(u.newClipDuration)}, {"loop", true}});
        const std::string rig = m.rig_path().empty() ? u.lastRig : m.rig_path();
        if (!rig.empty()) args["rig"] = rig;
        const CommandResult result = ed_.engine_->commands().call("anim3d.create", args);
        ed_.after_command("anim3d.create", args, result);
        const Anim3DEdit edit = anim3d::edit_of("anim3d.create", result);
        ed_.anim3d_commit(edit);
        if (edit.ok) ed_.open_anim3d_clip(path, rig);
        newOpen_ = false;
        ui.invalidate();
    });
    if (state.closed) {
        newOpen_ = false;
        ui.invalidate();
    }
}

void Anim3DView::toggle_play() {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    if (!m.clip()) return;
    u.playing = !u.playing;
    if (u.playing && !u.loopPreview && u.playhead >= static_cast<double>(m.clip()->duration) - 1e-6) u.playhead = 0.0;
    playedAt_ = -1.0;
    ed_.wake_in(0.0, "anim playback");
}

// -------------------------------------------------------------------------------------------------- shapes and bones --
void Anim3DView::declare_left(toolui::Ui& ui) {
    declare_shapes(ui);
    declare_bones(ui);
}

void Anim3DView::declare_shapes(toolui::Ui& ui) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    const std::vector<Anim3DShapeRow> shapes = m.shapes(u.playhead);
    if (shapes.empty()) return;
    toolui::SectionProps section;
    const std::string node = m.shape_node();
    section.name = {"editor.anim3d.shapes"_k,
                    Json::object({{"node", node.empty() ? std::string("morph targets") : node}})};
    section.defaultOpen = shapes.size() <= 8;
    toolui::section(ui, "shapes", section, [&] {
        toolui::Layout column = stack();
        column.shrink = 1.0f;
        column.maxHeight = 220.0f;
        toolui::ScrollAreaProps area;
        area.name = {"editor.anim3d.shapes"_k, Json::object({{"node", node}})};
        area.layout = column;
        toolui::scroll_area(ui, "list", area, [&] {
            for (const Anim3DShapeRow& shape : shapes) {
                if (ui.full()) break;
                const std::string id = menus::escaped_key(shape.target);
                toolui::ButtonProps pick = plain(
                    literal_text(shape.keys > 0 ? std::format("{}  ({})", shape.target, shape.keys) : shape.target));
                pick.style = toolui::ButtonStyle::Toggle;
                pick.on = u.shape == shape.target;
                pick.bare = true;
                const auto picked = toolui::button(ui, "s:" + id, pick);
                mark(nodes_, ui, "a3:shape:" + shape.target, picked.node);
                if (picked.changed || picked.clicked) {
                    pick_shape(shape.target);
                    ui.invalidate();
                }
                if (shape.driven) {
                    mark(nodes_, ui, "a3:shapeval:" + shape.target,
                         note(ui, "v:" + id,
                              {"editor.anim3d.shapeDriven"_k,
                               Json::object({{"value", std::format("{:.2f}", shape.value)}})},
                              toolui::ColorRole::TextDim));
                    continue;
                }
                toolui::SliderProps slider;
                slider.name = "editor.anim3d.shapeWeight"_k;
                slider.tooltip = "editor.anim3d.shapeWeightTip"_k;
                slider.value = static_cast<double>(shape.value);
                slider.min = 0.0;
                slider.max = 1.0;
                slider.step = 0.01;
                slider.decimals = 2;
                slider.limitsTyped = false;  // a weight past 0..1 is typed, as MorphWeights allows
                const auto r = toolui::slider(ui, "w:" + id, slider);
                mark(nodes_, ui, "a3:shapeval:" + shape.target, r.node);
                if (r.changed && std::isfinite(r.value)) {
                    const float value = static_cast<float>(std::clamp(r.value, -1e6, 1e6));
                    m.set_shape_preview(shape.target, value);
                    ed_.anim3d_preview_shape(shape.target, value);
                    ui.invalidate();
                }
            }
        });
    });
}

void Anim3DView::declare_bones(toolui::Ui& ui) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    if (!m.has_rig()) {
        if (m.error().empty())
            note(ui, "norig", "editor.anim3d.chooseRig"_k);
        else
            note(ui, "norig", literal_text(m.error()), toolui::ColorRole::Danger);
        return;
    }
    toolui::TextFieldProps filter;
    filter.name = "editor.anim3d.bones"_k;
    filter.placeholder = "editor.anim3d.filter"_k;
    filter.value = u.boneFilter;
    filter.search = true;
    const auto typed = toolui::text_field(ui, "filter", filter);
    mark(nodes_, ui, "a3:boneFilter", typed.node);
    if (typed.changed) {
        u.boneFilter = typed.value;
        ui.invalidate();
    }
    const std::string built =
        std::format("{}|{}|{}|{}", m.revision(), m.rig_path(), m.chain_names().size(), u.boneFilter);
    if (bones_->built != built) {
        bones_->built = built;
        bones_->build(m, u.boneFilter);
    }
    const std::string current = u.bone.empty() ? std::string() : "b:" + menus::escaped_key(u.bone);
    if (!current.empty() && !boneSelection_.contains(current)) boneSelection_.select(current);
    if (current.empty() && boneSelection_.size() > 0) boneSelection_.clear();

    boneList_ = ui.child_id("bones");
    const float scale = ui.scale();
    toolui::ListProps props;
    props.name = "editor.anim3d.bones"_k;
    props.model = bones_.get();
    props.selection = &boneSelection_;
    props.multiple = false;
    props.placeholder = "editor.anim3d.noBoneName"_k;
    props.layout.grow = 1.0f;
    props.layout.minHeight = 80.0f;
    props.content = [this, scale](toolui::Ui& ui, const toolui::RowInfo& row) {
        if (row.row >= bones_->items.size()) return;
        const Bones::Row& r = bones_->items[row.row];
        boneRows_.emplace_back("a3:bone:" + (r.bone.empty() ? r.text : r.bone), toolui::view_row_id(boneList_, r.key));
        if (r.depth > 0) {
            toolui::NodeDesc indent;
            indent.layout.width = 10.0f * static_cast<float>(r.depth);
            indent.layout.shrink = 0.0f;
            ui.leaf("indent", indent);
        }
        if (r.chain >= 0) {
            // A dot in the chain's colour: hair, a tail or a cape read apart from the limbs.
            const float side = 6.0f * scale;
            auto dot = std::make_shared<toolui::Canvas>();
            dot->width = side;
            dot->height = side;
            dot->over.push_back({Rect{0.0f, 0.0f, side, side},
                                 ui.theme().syntax[anim3d::kChainInk[static_cast<std::size_t>(r.chain) % 4]],
                                 side * 0.5f});
            toolui::NodeDesc node;
            node.canvas = std::move(dot);
            node.layout.width = 6.0f;
            node.layout.height = 6.0f;
            node.layout.shrink = 0.0f;
            ui.leaf("dot", node);
        }
        toolui::NodeDesc text;
        text.role = toolui::Role::Text;
        text.layout.grow = 1.0f;
        text.layout.shrink = 1.0f;
        if (r.bone.empty()) {
            const int count = model().chain_bone_count(r.text);
            toolui::NodeDesc head;
            head.role = toolui::Role::Text;
            head.text = literal_text(r.text);
            head.look.bold = true;
            ui.leaf("head", head);
            text.text = {"editor.anim3d.chain"_k, Json::object({{"count", count}})};
            text.decor.ink = toolui::ColorRole::TextDim;
        } else {
            text.text = literal_text(r.text);
        }
        ui.leaf("text", text);
    };
    const toolui::ListResult result = toolui::list(ui, "bones", props);
    mark(nodes_, ui, "a3:bones", result.node);
    if (!result.changed || boneSelection_.size() == 0) return;
    const std::string key = boneSelection_.cursor;
    const std::optional<std::size_t> at = bones_->index_of(key);
    if (!at) return;
    std::size_t row = *at;
    if (bones_->items[row].bone.empty()) {  // a chain's header: the keyboard passes on to the next bone
        const std::optional<std::size_t> was = bones_->index_of(current);
        if (was && *was > row && row > 0)
            --row;
        else if (row + 1 < bones_->count())
            ++row;
        if (bones_->items[row].bone.empty()) return;
    }
    pick_bone(bones_->items[row].bone);
    ui.invalidate();
}

void Anim3DView::pick_bone(const std::string& bone) {
    Anim3DUi& u = ed_.anim3d_;
    if (u.bone == bone && u.shape.empty()) return;
    u.bone = bone;
    u.shape.clear();
    if (u.onlyBone && !u.selection.empty()) {
        u.selection.clear();
        selection_changed();
    }
}

void Anim3DView::pick_shape(const std::string& target) {
    Anim3DUi& u = ed_.anim3d_;
    u.shape = target;
    u.bone.clear();
    if (u.onlyBone && !u.selection.empty()) {
        u.selection.clear();
        selection_changed();
    }
}

// --------------------------------------------------------------------------------------------------------- the sheet --
void Anim3DView::build_rows() {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    const std::string key = std::format("{}|{}|{}|{}", m.path(), m.rig_path(), u.onlyBone,
                                        u.onlyBone ? u.bone + "|" + u.shape : std::string());
    if (builtRevision_ != m.revision() || builtKey_ != key) {
        builtRevision_ = m.revision();
        builtKey_ = key;
        built_ = m.clip();
        ++builds_;
        tracks_.clear();
        SheetData& data = sheet_.data;
        data.rows.clear();
        pickedKey_.clear();
        if (built_) {
            std::unordered_map<std::string, int> order;
            if (m.has_rig()) {
                int at = 0;
                for (const Anim3DBoneRow& bone : m.rows()) order.emplace(bone.name, at++);
            }
            struct Sorted {
                int order;
                int channel;
                int track;
            };
            std::vector<Sorted> sorted;
            sorted.reserve(built_->tracks.size());
            for (std::size_t i = 0; i < built_->tracks.size(); ++i) {
                const Anim3DTrack& track = built_->tracks[i];
                const int channel = static_cast<int>(track.channel);
                if (u.onlyBone) {
                    if (channel == kChannelWeights ? track.target != u.shape : track.bone != u.bone) continue;
                }
                const auto it = order.find(track.bone);
                sorted.push_back({it == order.end() ? 1 << 20 : it->second, channel, static_cast<int>(i)});
            }
            std::sort(sorted.begin(), sorted.end(), [&](const Sorted& a, const Sorted& b) {
                if (a.order != b.order) return a.order < b.order;
                const Anim3DTrack& x = built_->tracks[static_cast<std::size_t>(a.track)];
                const Anim3DTrack& y = built_->tracks[static_cast<std::size_t>(b.track)];
                if (x.bone != y.bone) return x.bone < y.bone;
                if (a.channel != b.channel) return a.channel < b.channel;
                return x.target < y.target;
            });
            data.rows.reserve(sorted.size());
            tracks_.reserve(sorted.size());
            std::string previous;
            for (const Sorted& s : sorted) {
                const Anim3DTrack& track = built_->tracks[static_cast<std::size_t>(s.track)];
                SheetRow row;
                const std::string id = track3d_id(track.bone, s.channel, track.target);
                row.name = "a3:row:" + id;
                row.keyName = "a3:key:" + id;
                if (s.channel == kChannelWeights) {
                    row.label = track.target;
                    row.sub = channel3d_short(s.channel);
                } else {
                    row.label = track.bone == previous ? std::string() : track.bone;  // once per bone
                    row.sub = channel3d_short(s.channel);
                }
                previous = track.bone;
                row.colour = s.channel == 0 ? -1 : s.channel == 1 ? 2 : s.channel == 2 ? 4 : 5;
                const double duration = static_cast<double>(built_->duration);
                for (const Anim3DContact& contact : built_->contacts) {
                    if (contact.bone != track.bone) continue;
                    const double from = static_cast<double>(contact.from), to = static_cast<double>(contact.to);
                    if (from <= to) {
                        row.stance.push_back({from, to});
                    } else {
                        row.stance.push_back({from, duration});
                        row.stance.push_back({0.0, to});
                    }
                }
                row.track = s.track;
                data.rows.push_back(std::move(row));
                tracks_.push_back(s.track);
            }
            if (m.has_rig()) {  // children under their parents, as the bone list has them
                std::unordered_map<std::string, int> depth;
                for (const Anim3DBoneRow& bone : m.rows()) depth.emplace(bone.name, std::min(bone.depth, 6));
                for (SheetRow& row : data.rows) {
                    const Anim3DTrack& track = built_->tracks[static_cast<std::size_t>(row.track)];
                    if (const auto it = depth.find(track.bone); it != depth.end()) row.indent = it->second;
                }
            }
        }
        cache_.assign(data.rows.size(), std::nullopt);
        sheet_.changed();
    }
    const std::string picked = u.bone + "|" + u.shape;
    if (picked != pickedKey_ && built_) {
        pickedKey_ = picked;
        for (SheetRow& row : sheet_.data.rows) {
            const Anim3DTrack& track = built_->tracks[static_cast<std::size_t>(row.track)];
            row.picked =
                static_cast<int>(track.channel) == kChannelWeights ? track.target == u.shape : track.bone == u.bone;
        }
        sheet_.changed();
    }
}

void Anim3DView::build_lanes() {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    const std::string key = std::format("{}|{}|{}|{}|{}|{}", m.revision(), m.path(), u.selectedEvent, u.selectedMarker,
                                        u.eventName, u.markerName);
    if (lanesKey_ == key) return;
    lanesKey_ = key;
    std::vector<SheetLane>& lanes = sheet_.data.lanes;
    lanes.clear();
    lanes.resize(2);
    const auto clip = m.clip();
    lanes[0].name = "a3:lane";
    lanes[0].label = "Events";
    lanes[0].tooltip = {"editor.anim3d.eventsTip"_k,
                        Json::object({{"name", u.eventName.empty() ? std::string("event") : u.eventName}})};
    lanes[0].selected = u.selectedEvent;
    if (clip)
        for (std::size_t i = 0; i < clip->events.size(); ++i) {
            SheetLaneItem item;
            item.t = static_cast<double>(clip->events[i].t);
            item.name = std::format("a3:event:{}:mark", i);
            item.label = anim3d::event_label(clip->events[i]);
            lanes[0].items.push_back(std::move(item));
        }
    lanes[1].name = "a3:markerlane";
    lanes[1].label = "Sync";
    const Json name = Json::object({{"name", u.markerName.empty() ? std::string("footL") : u.markerName}});
    lanes[1].tooltip = m.markers_derived() ? toolui::Text{"editor.anim3d.syncDerivedTip"_k, name}
                                           : toolui::Text{"editor.anim3d.syncTip"_k, name};
    lanes[1].selected = u.selectedMarker;
    const std::vector<AnimMarker>& markers = m.markers();
    for (std::size_t i = 0; i < markers.size(); ++i) {
        SheetLaneItem item;
        item.t = static_cast<double>(markers[i].time);
        item.name = std::format("a3:marker:{}:mark", i);
        item.label = markers[i].name;
        item.colour = markers[i].name.ends_with("L") ? 2 : markers[i].name.ends_with("R") ? 4 : -1;
        item.faint = m.markers_derived();
        lanes[1].items.push_back(std::move(item));
    }
    sheet_.changed();
}

void Anim3DView::declare_sheet_bar(toolui::Ui& ui) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    ui.row("sheetbar", wrap_row());
    {
        const auto fit = toolui::button(ui, "fit", plain("editor.anim3d.fit"_k));
        mark(nodes_, ui, "a3:fit", fit.node);
        if (fit.clicked) {
            u.fitNext = true;
            ui.invalidate();
        }
        toolui::ButtonProps only = plain("editor.anim3d.onlyBone"_k);
        only.style = toolui::ButtonStyle::Toggle;
        only.on = u.onlyBone;
        const auto o = toolui::button(ui, "onlybone", only);
        mark(nodes_, ui, "a3:onlybone", o.node);
        if (o.changed) {
            u.onlyBone = !u.onlyBone;
            ui.invalidate();
        }

        // The easing of the picked keys (worked out when the pick or the clip changes: there can be thousands).
        const std::string of = std::format("{}|{}|{}", m.revision(), u.selRevision, u.selection.size());
        if (interpKey_ != of) {
            interpKey_ = of;
            interp_.clear();
            interpMixed_ = false;
            for (const Key3D& key : u.selection) {
                const ClipKey* at = m.key_at(key);
                if (!at) continue;
                const std::string kind = key3d_interp(*at);
                if (interp_.empty()) {
                    interp_ = kind;
                } else if (interp_ != kind) {
                    interpMixed_ = true;
                    break;
                }
            }
        }
        std::vector<toolui::DropOption> kinds;
        kinds.push_back({"linear", toolui::Text("editor.anim3d.say.linear"_k)});
        kinds.push_back({"step", toolui::Text("editor.anim3d.say.step"_k)});
        kinds.push_back({"bezier", toolui::Text("editor.anim3d.say.bezier"_k)});
        for (const std::string_view ease : clip_ease_names())
            kinds.push_back({std::string(ease), literal_text(std::string(ease))});
        toolui::DropDownProps interp;
        interp.name = "editor.anim3d.interp"_k;
        interp.tooltip = "editor.anim3d.interpTip"_k;
        interp.options = kinds;
        interp.revision = 1;
        interp.value = interpMixed_ ? std::string() : interp_;
        interp.mixed = interpMixed_;
        interp.allowNone = true;
        interp.enabled = !u.selection.empty();
        interp.reason = "editor.anim3d.noKeys"_k;
        interp.layout = sized(128.0f);
        const auto picked = toolui::drop_down(ui, "interp", interp);
        mark(nodes_, ui, "a3:interp", picked.node);
        if (picked.node != toolui::kNoNode) lists_.emplace_back("a3:interp:", ui.node(picked.node).id);
        if (picked.changed && !picked.value.empty()) {
            ed_.anim3d_commit(m.set_interp(u.selection, picked.value));
            selection_changed();
            ui.invalidate();
        }
        toolui::ButtonProps remove = plain("editor.anim3d.deleteKeys"_k);
        remove.enabled = !u.selection.empty();
        remove.reason = "editor.anim3d.noKeys"_k;
        const auto r = toolui::button(ui, "delete", remove);
        mark(nodes_, ui, "a3:delete", r.node);
        if (r.clicked) {
            delete_picked();
            ui.invalidate();
        }
        toolui::LabelProps hint;
        if (u.selection.empty())
            hint.text = "editor.anim3d.sheetTip"_k;
        else
            hint.text = {"editor.anim3d.picked"_k, Json::object({{"count", u.selection.size()}})};
        hint.dim = true;
        hint.layout.grow = 1.0f;
        hint.layout.shrink = 1.0f;
        hint.layout.width = 0.0f;
        toolui::label(ui, "hint", hint);
    }
    ui.close();
}

void Anim3DView::declare_sheet(toolui::Ui& ui, float height) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    build_rows();
    build_lanes();
    SheetData& data = sheet_.data;
    const double duration = static_cast<double>(m.clip()->duration);
    const int fps = u.snap ? u.fps : 0;
    if (data.duration != duration || data.fps != fps) {
        data.duration = duration;
        data.fps = fps;
        sheet_.changed();
    }
    data.ruler = "a3:ruler";
    data.playhead = "a3:playhead";
    if (data.rows.empty()) note(ui, "notracks", "editor.anim3d.noTracks"_k, toolui::ColorRole::TextDim);
    toolui::Layout layout;
    layout.height = height;
    layout.minHeight = height;
    layout.shrink = 0.0f;
    SheetProps props{
        "editor.anim3d.sheet"_k, "editor.anim3d.sheetTip"_k, u.playhead, true, 220.0f, 20.0, 4000.0, layout};
    // Two builds late: a clip that opens may enlarge the panel, which takes its size at the end of the frame, and the
    // sheet knows its width from the layout before.
    if (u.fitNext && ++fitWait_ > 2) {
        sheet_.fit();
        u.fitNext = false;
        fitWait_ = 0;
    } else if (u.fitNext) {
        ui.invalidate();
    }
    sheet_.declare(ui, "sheet", props);
    sheetShown_ = true;
    named("a3:sheet", sheet_.node_id());
    if (wantsFocus_) {
        ui.set_focus(sheet_.node_id());
        wantsFocus_ = false;
    }
}

// ------------------------------------------------------------------------------------------------------ the sheet host --
const SheetKeys& Anim3DView::keys(std::size_t row) {
    static const SheetKeys kNone;
    if (row >= cache_.size() || !built_) return kNone;
    if (!cache_[row]) {
        SheetKeys out;
        const Anim3DTrack& track = built_->tracks[static_cast<std::size_t>(tracks_[row])];
        out.t.reserve(track.keys.size());
        out.shape.reserve(track.keys.size());
        for (const ClipKey& key : track.keys) {
            out.t.push_back(static_cast<double>(key.t));
            out.shape.push_back(key.interp == ClipInterp::Step ? SheetShape::Square : SheetShape::Diamond);
        }
        cache_[row] = std::move(out);
    }
    return *cache_[row];
}

Key3D Anim3DView::key_of(std::size_t row, std::size_t key) {
    const Anim3DTrack& track = built_->tracks[static_cast<std::size_t>(tracks_[row])];
    return Key3D{track.bone, static_cast<int>(track.channel), key3d_ms(keys(row).t[key]), track.target};
}

bool Anim3DView::selected(std::size_t row, std::size_t first, std::size_t last) const {
    const Key3DSet& selection = ed_.anim3d_.selection;
    if (selection.empty() || !built_ || row >= cache_.size() || !cache_[row] || first >= last) return false;
    const Anim3DTrack& track = built_->tracks[static_cast<std::size_t>(tracks_[row])];
    const int channel = static_cast<int>(track.channel);
    const std::vector<double>& t = cache_[row]->t;
    if (last > t.size()) return false;
    const auto it = selection.lower_bound(Key3D{track.bone, channel, key3d_ms(t[first]), track.target});
    return it != selection.end() && it->bone == track.bone && it->channel == channel && it->target == track.target &&
           it->ms <= key3d_ms(t[last - 1]);
}

double Anim3DView::snapped(double t) const {
    const Anim3DUi& u = ed_.anim3d_;
    return u.snap && u.fps > 0 ? std::round(t * u.fps) / u.fps : std::round(t * 1000.0) / 1000.0;
}

void Anim3DView::scrub(double t) {
    Anim3DUi& u = ed_.anim3d_;
    u.playhead = ed_.anim3d_snap(t);
    u.playing = false;
    ed_.wake_in(0.0, "anim playhead");
}

bool Anim3DView::pick_key(std::size_t row, std::size_t key, bool shift) {
    Anim3DUi& u = ed_.anim3d_;
    if (!built_ || row >= tracks_.size() || key >= keys(row).t.size()) return false;
    const Key3D picked = key_of(row, key);
    u.selectedMarker = -1;
    bool drags = true;
    if (shift) {
        if (!u.selection.erase(picked))
            u.selection.insert(picked);
        else
            drags = false;
    } else if (!u.selection.count(picked)) {
        u.selection = {picked};
    }
    pick_track(static_cast<int>(row));
    selection_changed();
    return drags;
}

void Anim3DView::narrow_key(std::size_t row, std::size_t key) {
    Anim3DUi& u = ed_.anim3d_;
    if (!built_ || row >= tracks_.size() || key >= keys(row).t.size() || u.selection.size() < 2) return;
    u.selection = {key_of(row, key)};
    selection_changed();
}

SheetMove Anim3DView::move(double dt, bool) {
    SheetMove out;
    const Key3DSet& selection = ed_.anim3d_.selection;
    if (selection.empty()) return out;
    out.dt = std::max(snapped(dt), -earliest_time3d(selection));
    return out;
}

void Anim3DView::commit_move(const SheetMove& move) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    if (move.still() || u.selection.empty() || !m.clip()) return;
    const bool extend = latest_time3d(u.selection) + move.dt > static_cast<double>(m.clip()->duration) + 1e-6;
    const Anim3DEdit edit = m.move_keys(u.selection, move.dt, extend);
    ed_.anim3d_commit(edit);
    if (edit.ok) {
        const long long by = std::llround(move.dt * 1000.0);
        Key3DSet moved;
        for (Key3D key : u.selection) {
            key.ms += by;
            moved.insert(moved.end(), std::move(key));
        }
        u.selection = std::move(moved);
    }
    sync();
    selection_changed();
}

void Anim3DView::box(std::size_t firstRow, std::size_t lastRow, double t0, double t1, bool add) {
    Anim3DUi& u = ed_.anim3d_;
    if (!add) u.selection.clear();
    u.selectedMarker = -1;
    for (std::size_t row = firstRow; row <= lastRow && row < tracks_.size(); ++row) {
        const std::vector<double>& t = keys(row).t;
        const auto from = std::lower_bound(t.begin(), t.end(), t0 - 1e-6);
        for (auto it = from; it != t.end() && *it <= t1 + 1e-6; ++it)
            u.selection.insert(key_of(row, static_cast<std::size_t>(it - t.begin())));
    }
    selection_changed();
}

void Anim3DView::pick_track(int row) {
    Anim3DUi& u = ed_.anim3d_;
    if (!built_ || row < 0 || static_cast<std::size_t>(row) >= tracks_.size()) return;
    const Anim3DTrack& track = built_->tracks[static_cast<std::size_t>(tracks_[static_cast<std::size_t>(row)])];
    if (static_cast<int>(track.channel) == kChannelWeights) {
        u.shape = track.target;
        u.bone.clear();
    } else {
        u.bone = track.bone;
        u.shape.clear();
    }
    sheet_.changed();
}

void Anim3DView::click_empty(int row, double t, bool shift) {
    Anim3DUi& u = ed_.anim3d_;
    if (!shift) {
        u.selection.clear();
        u.selectedMarker = -1;
        u.selectedEvent = -1;
    }
    if (row >= 0)
        pick_track(row);
    else if (!shift)
        scrub(t);
    selection_changed();
}

void Anim3DView::click_row(std::size_t row, bool, bool) { pick_track(static_cast<int>(row)); }

void Anim3DView::double_row(std::size_t row, double t) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    if (!built_ || row >= tracks_.size()) return;
    const Anim3DTrack track = built_->tracks[static_cast<std::size_t>(tracks_[row])];
    const int channel = static_cast<int>(track.channel);
    const double at = ed_.anim3d_snap(t);
    const Anim3DEdit edit = m.key_sampled(track.bone, channel, at, track.target);
    ed_.anim3d_commit(edit);
    if (edit.ok) u.selection = {Key3D{track.bone, channel, key3d_ms(at), track.target}};
    pick_track(static_cast<int>(row));
    sync();
    selection_changed();
}

void Anim3DView::pick_lane(std::size_t lane, int item) {
    Anim3DUi& u = ed_.anim3d_;
    if (lane == 0) {
        u.selectedMarker = -1;
        if (item >= 0) u.selectedEvent = item;
    } else {
        u.selection.clear();
        u.selectedEvent = -1;
        u.selectedMarker = item;
        selection_changed();
    }
    sheet_.changed();
}

void Anim3DView::move_lane(std::size_t lane, std::size_t item, double t) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    const auto clip = m.clip();
    if (!clip) return;
    const double at = ed_.anim3d_snap(t);
    if (lane == 0) {
        if (item >= clip->events.size() || std::fabs(static_cast<double>(clip->events[item].t) - at) < 1e-6) return;
        const std::string name = clip->events[item].name;
        const Anim3DEdit edit = m.set_event(static_cast<int>(item), Json::object({{"t", at}}));
        ed_.anim3d_commit(edit);
        u.selectedEvent = -1;
        if (edit.ok && m.clip())
            for (std::size_t i = 0; i < m.clip()->events.size(); ++i)
                if (m.clip()->events[i].name == name &&
                    std::fabs(static_cast<double>(m.clip()->events[i].t) - at) < 0.0006) {
                    u.selectedEvent = static_cast<int>(i);
                    break;
                }
    } else {
        std::vector<AnimMarker> markers = m.markers();
        if (item >= markers.size() || std::fabs(static_cast<double>(markers[item].time) - at) < 1e-6) return;
        const std::string name = markers[item].name;
        markers[item].time = static_cast<float>(at);
        const Anim3DEdit edit = m.set_markers(markers);
        ed_.anim3d_commit(edit);
        u.selectedMarker = edit.ok ? marker_index(m.markers(), name, at) : -1;
        if (edit.ok) anim3d::note_derived_markers(m, u);
    }
    sheet_.changed();
}

void Anim3DView::double_lane(std::size_t lane, int item, double t) {
    if (item >= 0) return;
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    if (!m.clip()) return;
    const double at = ed_.anim3d_snap(t);
    if (lane == 0) {
        const std::string name = u.eventName.empty() ? std::string("event") : u.eventName;
        const Anim3DEdit edit = m.add_event(at, name);
        ed_.anim3d_commit(edit);
        u.selectedEvent = -1;
        if (edit.ok && m.clip())
            for (std::size_t i = 0; i < m.clip()->events.size(); ++i)
                if (m.clip()->events[i].name == name &&
                    std::fabs(static_cast<double>(m.clip()->events[i].t) - at) < 0.0006)
                    u.selectedEvent = static_cast<int>(i);
    } else {
        std::vector<AnimMarker> markers = m.markers();
        AnimMarker marker;
        marker.time = static_cast<float>(at);
        marker.name = u.markerName.empty() ? std::string("footL") : u.markerName;
        markers.push_back(marker);
        const Anim3DEdit edit = m.set_markers(markers);
        ed_.anim3d_commit(edit);
        u.selectedMarker = edit.ok ? marker_index(m.markers(), marker.name, at) : -1;
    }
    sheet_.changed();
}

int Anim3DView::marker_index(const std::vector<AnimMarker>& markers, const std::string& name, double t) {
    for (std::size_t i = 0; i < markers.size(); ++i)
        if (markers[i].name == name && std::fabs(static_cast<double>(markers[i].time) - t) < 0.0006)
            return static_cast<int>(i);
    return -1;
}

void Anim3DView::delete_picked() {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    if (u.drag != Anim3DUi::Drag::None || sheet_.dragging()) return;
    if (!u.selection.empty()) {
        const Anim3DEdit edit = m.remove_keys(u.selection);
        ed_.anim3d_commit(edit);
        if (edit.ok) u.selection.clear();
    } else if (u.selectedMarker >= 0) {
        std::vector<AnimMarker> markers = m.markers();
        if (static_cast<std::size_t>(u.selectedMarker) >= markers.size()) return;
        markers.erase(markers.begin() + u.selectedMarker);
        const Anim3DEdit edit = m.set_markers(markers);
        ed_.anim3d_commit(edit);
        u.selectedMarker = -1;
        if (edit.ok) anim3d::note_derived_markers(m, u);
    }
    sync();
    selection_changed();
}

bool Anim3DView::sheet_key(const toolui::FieldInput& input) {
    Anim3DUi& u = ed_.anim3d_;
    Anim3DModel& m = model();
    if (!m.clip() || (input.modifiers & (toolui::mods::kCtrl | toolui::mods::kSuper)) != 0) return false;
    const double frame = 1.0 / std::max(1, u.fps);
    switch (input.key) {
        case toolui::UiKey::Space: toggle_play(); return true;
        case toolui::UiKey::Home: scrub(0.0); return true;
        case toolui::UiKey::Left: scrub(u.playhead - frame); return true;
        case toolui::UiKey::Right: scrub(u.playhead + frame); return true;
        case toolui::UiKey::Delete:
        case toolui::UiKey::Backspace: delete_picked(); return true;
        default: return false;
    }
}

}  // namespace fa::editor
