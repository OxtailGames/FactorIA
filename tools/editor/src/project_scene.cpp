#include "project_scene.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#include <functional>
#include <thread>
#include <unordered_set>

#include "brush.h"
#include "editor_internal.h"
#include "fa/core/log.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/render/renderer.h"
#include "fa/scene/components.h"
#include "fa/scene/tilemap.h"
#include "gizmo_model.h"
#include "shell.h"
#include "tilemap_ui.h"
#include "tool_sections.h"
#include "undo_stack.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr std::string_view kPrefix = "scene/";
constexpr const char* kAllOffSetting = "sceneDrawingsAllOff";
constexpr std::size_t kWholeList = 4096;   // a longer array of a component is not handed to a file
constexpr std::size_t kGesturesKept = 64;  // gestures a late write still finds
constexpr double kUnused = 30.0;           // a file nothing is selected for keeps its runtime this long
constexpr float kMoved = 2.0f;             // design points before a press on a handle is a drag
constexpr int kDabsPerFrame = 64;

std::uint64_t mix(std::uint64_t seed, std::uint64_t value) {
    return seed ^ (value + 0x9e3779b97f4a7c15ull + (seed << 6) + (seed >> 2));
}

std::uint64_t mix(std::uint64_t seed, float value) {
    std::uint32_t bits = 0;
    std::memcpy(&bits, &value, sizeof bits);
    return mix(seed, std::uint64_t(bits));
}

std::string stem_of(std::string_view id) { return std::string(id.substr(std::min(id.size(), kPrefix.size()))); }

double rounded(float v) { return std::isfinite(v) ? std::round(double(v) * 10000.0) / 10000.0 : 0.0; }
Json point_json(Vec3 p) { return Json::array({rounded(p.x), rounded(p.y), rounded(p.z)}); }

bool in_rect(Vec2 p, Vec2 min, Vec2 size) {
    return p.x >= min.x && p.y >= min.y && p.x < min.x + size.x && p.y < min.y + size.y;
}

// The values of one component of an entity as a file is given them.
Json component_values(const World& world, Entity e, const std::string& component) {
    const TypeInfo* type = TypeRegistry::global().find(component);
    if (!type) {  // a script's path: its properties
        const Script* script = world.get<Script>(e);
        return script && script->props.is_object() ? script->props : Json::object();
    }
    Json out = Json::object();
    const void* data = world.get(e, *type);
    if (!data) return out;
    for (const FieldInfo& f : type->fields) {
        if (f.kind == FieldKind::Entity) {
            const Entity target = *static_cast<const Entity*>(f.ptr(data));
            out[f.name] = !target.is_null() && world.alive(target) ? Json(world.id_of(target)) : Json();
        } else if (field_range(f, data, 0, 0).total > kWholeList) {
            out[f.name] = nullptr;
        } else {
            out[f.name] = field_to_json(f, data);
        }
    }
    return out;
}

// What of a file's `for` an entity has: the text of the target, "": none.
std::string fits(const World& world, Entity e, const std::vector<ControlTarget>& targets) {
    for (const ControlTarget& t : targets) {
        if (t.is_script()) {
            const Script* script = world.get<Script>(e);
            if (script && script->path == t.script) return t.script;
        } else if (const TypeInfo* type = TypeRegistry::global().find(t.component); type && world.get(e, *type)) {
            return t.component;
        }
    }
    return {};
}

bool number(const Json& v, float& out) {
    if (!v.is_number()) return false;
    const double d = v.get<double>();
    if (!std::isfinite(d)) return false;
    out = float(std::clamp(d, -1.0e9, 1.0e9));
    return true;
}

bool point_of(const Json& v, float z, Vec3& out) {
    if (!v.is_array() || v.size() < 2 || v.size() > 3) return false;
    out.z = z;
    return number(v[0], out.x) && number(v[1], out.y) && (v.size() < 3 || number(v[2], out.z));
}

}  // namespace

void SceneExtensionView::ray(Vec2 at, Vec3& origin, Vec3& dir) const {
    const Vec2 in{(at.x - imageMin.x) / imageSize.x * design.x, (at.y - imageMin.y) / imageSize.y * design.y};
    renderer->view_screen_ray(in, origin, dir, eye);
}

// The handles and the armed brush, as what an agent finds in the scene's node.
class ProjectScene::Items final : public toolui::NodeItems {
public:
    std::vector<toolui::NodeItem> list;
    ProjectScene* owner = nullptr;  // null once it is gone

    void items(std::vector<toolui::NodeItem>& out) const override { out.insert(out.end(), list.begin(), list.end()); }
    std::optional<toolui::NodeItem> item(std::string_view id) const override {
        for (const toolui::NodeItem& each : list)
            if (each.id == id) return each;
        return std::nullopt;
    }
    std::string at(Vec2 point) const override {
        for (const toolui::NodeItem& each : list)
            if (in_rect(point, {each.rect.x, each.rect.y}, {each.rect.w, each.rect.h})) return each.id;
        return {};
    }
    std::string set(std::string_view id, const Json& value) const override {
        return owner ? owner->agent_set(std::string(id), value) : std::string("the scene view is gone");
    }
};

ProjectScene::ProjectScene(ProjectWindows& host) : host_(host), editor_(host.editor_) {}

ProjectScene::~ProjectScene() {
    if (items_) const_cast<Items&>(*items_).owner = nullptr;
}

bool ProjectScene::any() const {
    const auto it = host_.extensions_.lower_bound(kPrefix);
    return it != host_.extensions_.end() && it->first.starts_with(kPrefix);
}

const ProjectWindows::File* ProjectScene::file_of(std::string_view id) const {
    const auto it = host_.extensions_.find(id);
    if (it == host_.extensions_.end()) return nullptr;
    const ProjectWindows::File& f = it->second;
    return f.text && f.extension && f.problem.empty() ? &f : nullptr;
}

ProjectWindows::Window* ProjectScene::window_of(std::string_view id) const {
    const auto it = host_.windows_.find(id);
    return it != host_.windows_.end() && it->second.kind == SourceKind::Scene ? &it->second : nullptr;
}

bool ProjectScene::visible() const {
    return editor_.engine_ && editor_.shell_ && !editor_.shell_->stage() &&
           editor_.shell_->layout().contains("viewport");
}

// ---- What the person turned off --------------------------------------------------------------------------------------

bool ProjectScene::all_shown() const {
    const Json& settings = editor_.shell_->store().settings();
    const auto off = settings.find(kAllOffSetting);
    return off == settings.end() || !off->is_boolean() || !off->get<bool>();
}

std::string ProjectScene::replaced_by(const std::string& id) const {
    if (replacedAt_ != host_.extensionsRevision_) {
        replacedAt_ = host_.extensionsRevision_;
        replaced_.clear();
        for (auto it = host_.extensions_.lower_bound(kPrefix);
             it != host_.extensions_.end() && it->first.starts_with(kPrefix); ++it) {
            const ProjectWindows::File* file = file_of(it->first);
            if (!file) continue;
            const std::string title = ProjectWindows::title_key(*file);
            std::string used = host_.winner("scene", title, host_.claimants("scene", title));
            if (!used.empty() && used != stem_of(it->first)) replaced_.emplace(it->first, std::move(used));
        }
    }
    const auto found = replaced_.find(id);
    return found == replaced_.end() ? std::string() : found->second;
}

bool ProjectScene::enabled(const std::string& id) const { return !host_.off(id) && replaced_by(id).empty(); }

void ProjectScene::show(const std::string& id, bool on) {
    if (const toolui::Text why = host_.set_off(id, !on); !why.empty()) editor_.notify(why, 1);
    ++version_;
    ++toggled_;
}

void ProjectScene::use(const std::string& id) {
    if (const ProjectWindows::File* file = file_of(id))
        host_.choose("scene", ProjectWindows::title_key(*file), stem_of(id));
}

void ProjectScene::show_all(bool on) {
    if (on && !all_shown())
        if (const toolui::Text why = host_.why_not_turn_on(); !why.empty()) {
            editor_.notify(why, 1);
            return;
        }
    editor_.shell_->store().set_setting(kAllOffSetting, !on);
    ++version_;
    ++toggled_;
    editor_.shell_->ui().invalidate();
}

std::string ProjectScene::title_of(const ProjectWindows::File& file) const {
    const Json& title = file.extension->title;
    if (title.is_null()) return stem_of(file.id);
    return std::string(editor_.shell_->strings().resolve(
        title.is_string() ? toolui::Text::literal(title.get<std::string>()) : toolui::Text::localized(title)));
}

std::uint64_t ProjectScene::menu_key() const {
    if (!any()) return 0;
    std::uint64_t key = mix(mix(std::uint64_t(1), host_.extensionsRevision_), toggled_);
    key = mix(key, editor_.shell_->strings().generation());
    for (const auto& [id, live] : live_)
        if (const ProjectWindows::Window* w = window_of(id)) key = mix(key, std::uint64_t(host_.needs_allow(*w)));
    return key;
}

std::vector<ProjectScene::Entry> ProjectScene::entries() const {
    std::vector<Entry> out;
    for (auto it = host_.extensions_.lower_bound(kPrefix);
         it != host_.extensions_.end() && it->first.starts_with(kPrefix); ++it) {
        const ProjectWindows::File* f = file_of(it->first);
        if (!f) continue;
        const ProjectWindows::Window* w = window_of(f->id);
        const std::string title = ProjectWindows::title_key(*f);
        const bool twin = host_.claimants("scene", title).size() > 1;
        out.push_back({f->id, title_of(*f), enabled(f->id), w && host_.needs_allow(*w), stem_of(f->id), twin,
                       replaced_by(f->id)});
    }
    return out;
}

void ProjectScene::allow(const std::string& id) {
    if (host_.acting()) return;  // only a person says yes
    if (ProjectWindows::Window* w = window_of(id)) host_.allow(*w);
}

// ---- Which files are alive, and what they are told -------------------------------------------------------------------

void ProjectScene::match(const ProjectWindows::File& file, Live& live) const {
    live.ids.clear();
    live.components.clear();
    const ExtensionHead& head = *file.extension;
    World& world = editor_.world();
    const Selection& selection = editor_.selection();
    std::unordered_set<std::string> taken;
    auto take = [&](Entity e, const std::string& id) {
        if (live.ids.size() >= std::size_t(kEntities) || !e || !taken.insert(id).second) return;
        std::string component;
        if (!head.targets.empty()) {
            component = fits(world, e, head.targets);
            if (component.empty()) return;
        }
        live.ids.push_back(id);
        live.components.push_back(std::move(component));
    };
    if (!selection.primary().empty()) take(world.find_by_id(selection.primary()), selection.primary());
    for (const std::string& id : selection.ids()) {
        if (live.ids.size() >= std::size_t(kEntities)) break;
        take(world.find_by_id(id), id);
    }
    if (!head.always) return;
    for (const ControlTarget& target : head.targets) {
        const TypeInfo* type = TypeRegistry::global().find(target.is_script() ? "Script" : target.component);
        if (!type || live.ids.size() >= std::size_t(kEntities)) continue;
        for (const Entity e : world.entities_with(type)) {
            if (live.ids.size() >= std::size_t(kEntities)) break;
            take(e, world.id_of(e));
        }
    }
}

void ProjectScene::tell(const ProjectWindows::File& file, ProjectWindows::Window& w, Live& live) {
    World& world = editor_.world();
    const Selection& selection = editor_.selection();
    const bool targeted = !file.extension->targets.empty();
    Json ids = Json::array(), entities = Json::array(), mixed = Json::array(), values = Json::object();
    Json schema = Json::object();
    const std::string component = targeted && !live.components.empty() ? live.components.front() : std::string();
    for (std::size_t i = 0; i < live.ids.size(); ++i) {
        const Entity e = world.find_by_id(live.ids[i]);
        if (!e) continue;
        Json each = targeted ? component_values(world, e, live.components[i]) : Json::object();
        if (i == 0) values = each;
        ids.push_back(live.ids[i]);
        entities.push_back({{"id", live.ids[i]},
                            {"name", world.info(e).name},
                            {"selected", selection.contains(live.ids[i])},
                            {"component", live.components[i]},
                            {"position", point_json(world.world_matrix(e).transform_point({0, 0, 0}))},
                            {"values", std::move(each)}});
    }
    for (const auto& item : values.items())
        for (const Json& other : entities)
            if (other["component"] == component &&
                (!other["values"].contains(item.key()) || other["values"][item.key()] != item.value())) {
                mixed.push_back(item.key());
                break;
            }
    if (const TypeInfo* type = TypeRegistry::global().find(component)) schema = type_json_schema(*type);
    Json brush;
    if (file.extension->brush) {
        const SceneBrush& b = armed_ == file.id ? brush_ : *file.extension->brush;
        brush = {{"radius", rounded(b.radius)},
                 {"strength", rounded(b.strength)},
                 {"falloff", rounded(b.falloff)},
                 {"spacing", rounded(b.spacing)}};
    }
    Json body = {
        {"component", component},    {"values", std::move(values)},     {"mixed", std::move(mixed)},
        {"ids", std::move(ids)},     {"entities", std::move(entities)}, {"schema", std::move(schema)},
        {"brush", std::move(brush)}, {"flat", editor_.view_is_flat()},  {"playing", editor_.play_ != PlayState::Edit}};
    if (live.context) {
        Json was = *live.context;
        was.erase("seq");
        if (was == body) return;
    }
    const bool sameEntities = live.context && (*live.context)["ids"] == body["ids"];
    body["seq"] = ++host_.contexts_;
    if (!sameEntities) {
        // What was drawn is of other entities: it goes until the code answers this.
        live.drawing = {};
        live.treeRevision = 0;
        ++version_;
    }
    live.primary = live.ids.empty() ? std::string() : live.ids.front();
    live.context = std::make_shared<const Json>(std::move(body));
    ++live.contextRevision;
    w.sceneContext = live.context;
    if (!w.runtime) return;  // it is given what there is when it starts
    w.runtime->send({"", "context", *live.context, false, host_.load_cause(w)});
}

void ProjectScene::frame() {
    if (!any()) {
        if (!live_.empty() || armed()) forget();
        return;
    }
    const bool seen = visible();
    if (!seen) {
        release();
        return;
    }
    if (armed()) {
        bool other = editor_.other_viewport_tools() != 0;
        for (const ToolKind kind : kToolKindList) other = other || editor_.tool_armed(kind);
        if (other || !file_of(armed_)) disarm();
    }
    const bool trusted = host_.verified();
    const bool playing = editor_.play_ != PlayState::Edit;
    World& world = editor_.world();
    std::uint64_t base = mix(mix(mix(world.scene_generation(), world.list_revision()), world.revision()),
                             editor_.selection().revision());
    base =
        mix(mix(mix(base, std::uint64_t(playing)), std::uint64_t(editor_.view_is_flat())), host_.extensionsRevision_);
    const bool all = all_shown();
    const double now = editor_.time_;
    int alive = 0;
    for (auto it = host_.extensions_.lower_bound(kPrefix);
         it != host_.extensions_.end() && it->first.starts_with(kPrefix); ++it) {
        const std::string& id = it->first;
        const ProjectWindows::File* file = file_of(id);
        if (!file) continue;
        Live& live = live_[id];
        const ExtensionHead& head = *file->extension;
        const bool was = live.alive;
        const bool brushOnly = head.targets.empty();
        const bool use = trusted && all && enabled(id) && !(brushOnly && armed_ != id);
        live.alive = false;
        if (use) {
            std::uint64_t signature = base;
            if (armed_ == id) signature = mix(mix(mix(signature, brush_.radius), brush_.strength), std::uint64_t(1));
            const bool look = signature != live.signature || (playing && now - live.lookedAt >= kPlayEvery);
            if (look) {
                match(*file, live);
                live.lookedAt = now;
            }
            if ((brushOnly || !live.ids.empty()) && alive < kFiles) {
                live.alive = true;
                live.usedAt = now;
                ++alive;
                ProjectWindows::Window& w = host_.windows_[id];
                if (w.id.empty()) {
                    w.id = w.file = id;
                    w.kind = SourceKind::Scene;
                    w.path = "tools/" + id + ".js";
                    ProjectWindows::File copy = *file;
                    host_.apply(w, copy);
                }
                if (!w.runtime || w.runtime->idle()) {  // told when it is free: nothing piles up behind a slow one
                    if (look || !live.context) tell(*file, w, live);
                    if (!w.runtime) {
                        w.sceneContext = live.context;
                        host_.start(w);
                    }
                    live.signature = signature;
                }
            } else {
                live.signature = signature;
            }
        }
        if (was != live.alive) ++version_;
    }
    if (armed()) {
        const auto found = live_.find(armed_);
        if (found == live_.end() || !found->second.alive) disarm();  // what it is for is not selected any more
    }
    // Files that are gone, turned off or long unused let go of their runtimes.
    for (auto it = live_.begin(); it != live_.end();) {
        const std::string& id = it->first;
        const bool gone = !file_of(id) || !trusted || !all || !enabled(id);
        if (gone || (!it->second.alive && now - it->second.usedAt > kUnused)) {
            if (ProjectWindows::Window* w = window_of(id)) {
                host_.close(*w);
                host_.windows_.erase(id);
            }
            it = live_.erase(it);
            ++version_;
            continue;
        }
        ++it;
    }
}

// ---- Drawing ---------------------------------------------------------------------------------------------------------

void ProjectScene::log_once(const std::string& id, Live& live, const std::string& what) {
    if (live.said == what) return;
    live.said = what;
    FA_WARN("editor", "tools/{}.js: {}", id, what);
}

void ProjectScene::resolve(const std::string& id, Live& live, bool flat) {
    const ProjectWindows::Window* w = window_of(id);
    if (!w) return;
    const WindowState& state = w->state;
    if (state.fault) {
        if (!live.drawing.lines.empty() || !live.drawing.handles.empty() || live.drawing.shapes) {
            live.drawing = {};
            ++version_;
        }
        if (drag_.active && drag_.file == id) drag_.active = false;  // never a stuck drag
        if (stroke_.active && stroke_.file == id) stroke_.active = false;
        return;
    }
    if (!state.tree || !live.context) return;
    // A list made for other entities is not placed on these.
    if (state.context != live.context->value("seq", std::uint64_t(0)) && live.treeRevision == 0) return;
    World& world = editor_.world();
    std::uint64_t placed = mix(std::uint64_t(flat), world.revision());
    if (editor_.play_ != PlayState::Edit) placed = mix(placed, editor_.uiFrame_);
    const std::uint64_t tree = mix(w->generation, state.revision);
    if (tree == live.treeRevision) {
        if (placed == live.placedAt) return;
        live.placedAt = placed;
        std::uint64_t where = std::uint64_t(flat);
        for (const std::string& of : live.referenced)
            if (const Entity e = world.find_by_id(of)) {
                const Mat4 m = world.world_matrix(e);
                for (const float v : m.m) where = mix(where, v);
            }
        if (where == live.placed) return;
    }
    live.treeRevision = tree;
    live.placedAt = placed;
    SceneShapeBudget budget;
    for (const auto& [other, each] : live_) {
        if (other == id || !each.alive) continue;
        budget.shapes -= each.drawing.shapes;
        budget.points -= int(each.drawing.points.size());
        budget.labels -= int(each.drawing.labels.size());
        budget.handles -= int(each.drawing.handles.size());
    }
    live.referenced.clear();
    SceneSpace space;
    space.primary = live.primary;
    space.flat = flat;
    space.world = [&world, &live](const std::string& of) -> std::optional<Mat4> {
        const Entity e = world.find_by_id(of);
        if (!e) return std::nullopt;
        if (std::find(live.referenced.begin(), live.referenced.end(), of) == live.referenced.end())
            live.referenced.push_back(of);
        return world.world_matrix(e);
    };
    SceneDrawing out;
    live.problem = resolve_scene_shapes(*state.tree, space, budget, out);
    live.placed = std::uint64_t(flat);
    for (const std::string& of : live.referenced)
        if (const Entity e = world.find_by_id(of)) {
            const Mat4 m = world.world_matrix(e);
            for (const float v : m.m) live.placed = mix(live.placed, v);
        }
    if (!live.problem.empty()) {
        out = {};
        log_once(id, live, live.problem);
    } else if (out.leftOut > 0) {
        log_once(id, live, "draw(ctx) has more than fits: " + std::to_string(out.leftOut) + " shapes are not drawn");
    }
    live.drawing = std::move(out);
    ++resolves_;
    ++version_;
}

const SceneHandle* ProjectScene::handle_at(const SceneExtensionView& view, Vec2 at, std::string* file) const {
    const SceneHandle* best = nullptr;
    float nearest = kGrab;
    for (const auto& [id, live] : live_) {
        if (!live.alive) continue;
        for (const SceneHandle& h : live.drawing.handles) {
            const std::optional<Vec2> on = scene_on_screen(view.camera, h.at);
            if (!on) continue;
            const float d = std::hypot(on->x - at.x, on->y - at.y);
            if (d > nearest) continue;
            nearest = d;
            best = &h;
            if (file) *file = id;
        }
    }
    return best;
}

void ProjectScene::paint_ring(SceneOverlay& into, const SceneExtensionView& view) {
    if (!armed() || !ring_) return;
    const Vec3 n = normalize(ring_->normal);
    const Vec3 side = std::abs(n.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0};
    const Vec3 u = normalize(cross(side, n)), v = cross(n, u);
    const toolui::Theme& theme = editor_.shell_->ui().theme();
    const SceneColor color{true, toolui::ColorRole::SelectedLine};
    std::vector<Vec2> points;
    const auto ring = [&](float radius, float alpha) {
        points.clear();
        for (const Vec2& p : brush_ring({0, 0}, radius, 48)) {
            const std::optional<Vec2> on = scene_on_screen(view.camera, ring_->point + u * p.x + v * p.y);
            if (!on) return;
            points.push_back(*on);
        }
        Color c = color.in(theme);
        c.a *= alpha;
        into.polyline(points, c, 1.5f, true);
    };
    ring(brush_.radius, 1.0f);
    if (brush_.falloff > 0.0f && brush_.falloff < 1.0f) ring(brush_.radius * (1.0f - brush_.falloff), 0.45f);
}

void ProjectScene::list_items(const SceneExtensionView& view, const std::string& node) {
    // The strings are made again only when a drawing, the camera, the picture's place or the armed brush changed.
    const bool same = version_ == listedVersion_ && node == itemsNode_ && armed_ == listedArmed_ &&
                      view.camera == view_.camera && view.imageMin.x == view_.imageMin.x &&
                      view.imageMin.y == view_.imageMin.y && view.imageSize.x == view_.imageSize.x &&
                      view.imageSize.y == view_.imageSize.y && view.dpi == listedDpi_;
    view_ = view;
    if (same) {
        if (items_) editor_.shell_->ui().set_items(node, items_);
        return;
    }
    listedVersion_ = version_;
    listedArmed_ = armed_;
    listedDpi_ = view.dpi;
    itemsNode_ = node;
    ++lists_;
    std::vector<toolui::NodeItem> list;
    for (const auto& [id, live] : live_) {
        if (!live.alive) continue;
        for (const SceneHandle& h : live.drawing.handles) {
            const std::optional<Vec2> on = scene_on_screen(view.camera, h.at);
            if (!on) continue;
            toolui::NodeItem item;
            item.id = node + "/handle:" + stem_of(id) + ":" + h.id + (h.entity.empty() ? "" : "@" + h.entity);
            item.name = stem_of(id) + " " + h.id + (h.entity.empty() ? "" : " of " + h.entity);
            item.rect = {(on->x - kGrab) * view.dpi, (on->y - kGrab) * view.dpi, 2.0f * kGrab * view.dpi,
                         2.0f * kGrab * view.dpi};
            item.value = point_json(h.at);
            item.takesValue = true;
            list.push_back(std::move(item));
        }
    }
    if (armed()) {
        toolui::NodeItem item;
        item.id = node + "/brush:" + stem_of(armed_);
        item.name = "brush " + stem_of(armed_);
        item.rect = {view.imageMin.x * view.dpi, view.imageMin.y * view.dpi, view.imageSize.x * view.dpi,
                     view.imageSize.y * view.dpi};
        item.selected = true;
        item.takesValue = true;
        list.push_back(std::move(item));
    }
    if (list.empty() && !items_) return;
    auto items = std::make_shared<Items>();
    items->list = std::move(list);
    items->owner = this;
    if (items_) const_cast<Items&>(*items_).owner = nullptr;
    items_ = std::move(items);
    editor_.shell_->ui().set_items(node, items_);
}

void ProjectScene::paint(SceneOverlay& into, const SceneExtensionView& view, const std::string& node) {
    if (!any()) return;
    for (auto& [id, live] : live_)
        if (live.alive) resolve(id, live, view.flat);
    toolui::Ui& ui = editor_.shell_->ui();
    const toolui::Theme& theme = ui.theme();
    const Color a = SceneColor{true, toolui::ColorRole::Text}.in(theme);
    const Color b = SceneColor{true, toolui::ColorRole::SelectedLine}.in(theme);
    const std::uint64_t colors = mix(mix(mix(mix(std::uint64_t(0), a.r), a.g), b.r), b.g);
    toolui::Canvas* target = into.canvas();
    if (!target) return;
    const Vec2 size{target->width, target->height};
    const Vec2 origin = into.origin();
    if (version_ != keptVersion_ || !(view.camera == keptCamera_) || origin.x != keptOrigin_.x ||
        origin.y != keptOrigin_.y || view.imageMin.x != keptMin_.x || view.imageMin.y != keptMin_.y ||
        size.x != keptSize_.x || size.y != keptSize_.y || into.scale() != keptScale_ || colors != keptColors_) {
        keptVersion_ = version_;
        keptCamera_ = view.camera;
        keptOrigin_ = origin;
        keptMin_ = view.imageMin;
        keptSize_ = size;
        keptScale_ = into.scale();
        keptColors_ = colors;
        SceneOverlay part;
        part.begin(*kept_, &ui, origin, size, into.scale());
        part.clip(view.imageMin, view.imageMin + view.imageSize);
        for (const auto& [id, live] : live_)
            if (live.alive) paint_scene_drawing(live.drawing, view.camera, theme, part);
        ++pictures_;
    }
    if (!kept_->ops.empty()) into.kept(kept_);
    for (const auto& [id, live] : live_) {
        if (!live.alive) continue;
        for (const SceneHandle& h : live.drawing.handles) {
            const std::optional<Vec2> on = scene_on_screen(view.camera, h.at);
            if (!on || !in_rect(*on, view.imageMin, view.imageSize)) continue;
            Vec2 along{0, -1};
            if (h.move == HandleMove::Axis)
                if (const std::optional<Vec2> tip = scene_on_screen(view.camera, h.at + h.axis)) {
                    const Vec2 d = *tip - *on;
                    const float len = std::hypot(d.x, d.y);
                    if (len > 1e-4f) along = d * (1.0f / len);
                }
            const bool held =
                drag_.active && drag_.file == id && drag_.handle.id == h.id && drag_.handle.entity == h.entity;
            const bool hot = held || (!drag_.active && hotFile_ == id && hotHandle_ == h.id && hotEntity_ == h.entity);
            paint_scene_handle(into, theme, h, *on, along, hot);
        }
    }
    paint_ring(into, view);
    list_items(view, node);
}

std::string ProjectScene::hint() const {
    std::string out;
    const auto say = [&out](const std::string& line) {
        if (!out.empty()) out += '\n';
        out += line;
    };
    if (!any()) return out;
    if (!host_.verified()) {
        if (!editor_.trustVerifiedDir_.empty() || !editor_.projectDir_.empty())
            say(editor_.menu_words().resolve("editor.project_windows.drawing.untrusted"_k));
        return out;
    }
    for (const auto& [id, live] : live_) {
        const ProjectWindows::Window* w = window_of(id);
        if (!w || !live.alive) continue;
        const std::string name = "tools/" + id + ".js";
        if (w->state.fault)
            say(editor_.menu_words().resolve(toolui::Text("editor.project_windows.drawing.stopped"_k,
                                                          Json{{"file", name}, {"why", w->state.fault->message}})));
        else if (!live.problem.empty())
            say(name + ": " + live.problem);
        else if (w->busySince >= 0.0 && editor_.time_ - w->busySince >= 1.0)
            say(editor_.menu_words().resolve(
                toolui::Text("editor.project_windows.drawing.still"_k, Json{{"file", name}})));
        else if (live.drawing.leftOut > 0)
            say(editor_.menu_words().resolve(toolui::Text("editor.project_windows.drawing.leftOut"_k,
                                                          Json{{"file", name}, {"number", live.drawing.leftOut}})));
        if (host_.needs_allow(*w))
            say(editor_.menu_words().resolve(
                toolui::Text("editor.project_windows.drawing.asks"_k, Json{{"file", name}})));
    }
    return out;
}

const SceneDrawing* ProjectScene::drawing(std::string_view id) const {
    const auto it = live_.find(id);
    return it != live_.end() && it->second.alive ? &it->second.drawing : nullptr;
}

bool ProjectScene::idle() const {
    if (holding()) return false;
    for (const auto& [id, live] : live_) {
        if (!live.alive) continue;
        const ProjectWindows::Window* w = window_of(id);
        if (w && w->runtime && (!w->runtime->idle() || w->runtime->serial() != w->state.serial)) return false;
    }
    return true;
}

// ---- The brushes as tools --------------------------------------------------------------------------------------------

const std::vector<ProjectScene::Tool>& ProjectScene::tools() {
    World& world = editor_.world();
    std::uint64_t key = menu_key();
    if (key) {
        const std::size_t arm = std::hash<std::string>{}(armed_);
        for (const std::uint64_t part : {world.scene_generation(), world.revision(), editor_.selection().revision(),
                                         std::uint64_t(host_.verified()), std::uint64_t(arm)})
            key = mix(key, part);
    }
    if (key == toolsKey_) return tools_;
    toolsKey_ = key;
    tools_.clear();
    if (!any() || !host_.verified() || !all_shown()) return tools_;
    const Selection& selection = editor_.selection();
    for (auto it = host_.extensions_.lower_bound(kPrefix);
         it != host_.extensions_.end() && it->first.starts_with(kPrefix); ++it) {
        const ProjectWindows::File* f = file_of(it->first);
        if (!f || !f->extension->brush || !enabled(f->id)) continue;
        const std::vector<ControlTarget>& targets = f->extension->targets;
        if (!targets.empty()) {
            const Entity primary = world.find_by_id(selection.primary());
            if (!primary || fits(world, primary, targets).empty()) continue;
        }
        tools_.push_back({f->id, title_of(*f), armed_ == f->id});
    }
    return tools_;
}

void ProjectScene::arm(const std::string& id) {
    if (armed_ == id) {
        disarm();
        return;
    }
    const ProjectWindows::File* f = file_of(id);
    if (!f || !f->extension->brush) return;
    disarm();
    editor_.disarm_scene_tools();
    armed_ = id;
    brush_ = *f->extension->brush;
    editor_.shell_->ui().invalidate();
}

void ProjectScene::disarm() {
    if (stroke_.active) end_stroke(false);
    if (armed_.empty()) return;
    armed_.clear();
    ring_.reset();
    surfaces_ = {};
    surfacesAt_ = 0;
    editor_.shell_->ui().invalidate();
}

// ---- Gestures and what they write ------------------------------------------------------------------------------------

bool ProjectScene::send(const std::string& file, std::uint64_t step, const std::string& path, const std::string& event,
                        Json value) {
    ProjectWindows::Window* w = window_of(file);
    if (!w || !w->runtime || w->state.fault) return false;
    const auto gesture = gestures_.find(step);
    const std::optional<ProjectWindows::Actor> by =
        gesture != gestures_.end() ? gesture->second.by : std::optional<ProjectWindows::Actor>{};
    w->runtime->send({path, event, std::move(value), false, host_.cause(*w, step, by)});
    if (w->busySince < 0.0) w->busySince = editor_.time_;
    pending_ = true;
    return true;
}

CommandResult ProjectScene::set(const std::string& id, std::uint64_t step, const Json& args) {
    CommandResult r;
    const auto refuse = [&r](const char* code, std::string message, std::string hint) {
        r.error = Json{{"code", code}, {"message", std::move(message)}, {"hint", std::move(hint)}};
        return r;
    };
    const auto drop = [&r](const char* why) {
        r.ok = true;
        r.result = Json{{"dropped", why}};
        return r;
    };
    if (const char* why = why_dropped(step)) return drop(why);
    Gesture& g = gestures_[step];
    const auto field = args.find("field");
    if (field == args.end() || !field->is_string() || field->get<std::string>().empty())
        return refuse("bad_args", "ctx.set takes the name of a field and its value", "Write ctx.set(\"speed\", 3).");
    const std::string name = field->get<std::string>();
    const Json value = args.value("value", Json());
    const auto found = live_.find(id);
    if (found == live_.end()) return drop("selection_changed");
    const Live& live = found->second;
    World& world = editor_.world();
    std::vector<std::string> ids;
    if (const auto of = args.find("id"); of != args.end() && of->is_string()) {
        ids.push_back(of->get<std::string>());
        if (!world.find_by_id(ids.front()))
            return refuse("unknown_entity", "there is no entity \"" + ids.front() + "\"",
                          "Pass the id of one of ctx.entities.");
    } else {
        for (const std::string& each : live.ids)
            if (editor_.selection().contains(each)) ids.push_back(each);
        if (ids.empty())
            return refuse("no_entity", "nothing this file is for is selected",
                          "Say which entity: ctx.set(field, value, id).");
    }
    const auto asked = args.find("component");
    // By what is written: a component's field, or a script's property.
    std::map<std::array<std::string, 3>, std::vector<std::string>> writes;
    for (const std::string& each : ids) {
        std::string component;
        if (asked != args.end() && asked->is_string()) {
            component = asked->get<std::string>();
        } else {
            const auto at = std::find(live.ids.begin(), live.ids.end(), each);
            if (at != live.ids.end()) component = live.components[std::size_t(at - live.ids.begin())];
        }
        if (component.empty())
            return refuse("no_component", "which component of " + each + " has \"" + name + "\"?",
                          "Say it: ctx.set(field, value, id, component).");
        const TypeInfo* type = TypeRegistry::global().find(component);
        if (!type) {
            writes[{"Script", "props", name}].push_back(each);
            continue;
        }
        if (!type->field(name)) {
            std::vector<std::string> names;
            for (const FieldInfo& f : type->fields) names.push_back(f.name);
            return refuse("unknown_field", component + " has no field \"" + name + "\"", did_you_mean(name, names));
        }
        writes[{component, name, ""}].push_back(each);
    }
    if (!editor_.control_surface()) editor_.sync_inspector();
    ControlSurface* surface = editor_.control_surface();
    if (!surface) return drop("closing");
    const bool playing = editor_.play_ != PlayState::Edit;
    const std::string key = "window:" + std::to_string(step);  // as ctx.call's: the two join one entry where they can
    std::string why;
    for (const auto& [what, targets] : writes) {
        if (playing) {
            for (const std::string& each : targets) {
                const bool held = std::any_of(g.before.begin(), g.before.end(), [&](const Held& h) {
                    return h.id == each && h.component == what[0] && h.field == what[1];
                });
                const Entity e = world.find_by_id(each);
                const TypeInfo* type = TypeRegistry::global().find(what[0]);
                const void* data = e && type ? world.get(e, *type) : nullptr;
                const FieldInfo* info = data ? type->field(what[1]) : nullptr;
                if (!held && info) g.before.push_back({each, what[0], what[1], field_to_json(*info, data)});
            }
        }
        note_write(step);
        const std::size_t had = editor_.undo_.size() + editor_.undo_.lost();
        if (editor_.lastEditKey_ == key) editor_.lastEditTime_ = editor_.time_;  // one step however long it takes
        {
            const ScriptCodeScope code;  // the project's code writes, never the person
            why = surface->control_write_to(targets, key, what[0], what[1], what[2], value);
        }
        // Only an entry this write pushed: another's edit in the middle of the stroke stays its own.
        if (editor_.undo_.size() + editor_.undo_.lost() > had) editor_.undo_.back().group = step;
        if (!why.empty()) break;
    }
    editor_.shell_->ui().invalidate();
    if (!why.empty()) return refuse("refused", why, "");
    r.ok = true;
    r.result = Json::object();
    return r;
}

std::uint64_t ProjectScene::open_gesture() {
    const std::uint64_t step = ++host_.steps_;
    Gesture& g = gestures_[step];
    g.by = host_.acting();
    g.scene = editor_.world().scene_generation();
    g.playing = editor_.play_ != PlayState::Edit;
    while (gestures_.size() > kGesturesKept) gestures_.erase(gestures_.begin());  // never the new one: the steps grow
    return step;
}

const char* ProjectScene::why_dropped(std::uint64_t step) const {
    const auto at = gestures_.find(step);
    if (at == gestures_.end()) return "gesture_over";
    if (at->second.cancelled) return "cancelled";
    // Another scene, or the same one read again: an id of then may be another entity's now.
    const bool there = at->second.scene == editor_.world().scene_generation() &&
                       at->second.playing == (editor_.play_ != PlayState::Edit);
    return there ? nullptr : "scene_changed";
}

void ProjectScene::note_write(std::uint64_t step) {
    const auto at = gestures_.find(step);
    if (at == gestures_.end() || (!editor_.undo_.empty() && editor_.undo_.back().group == step)) return;
    Gesture& g = at->second;
    g.depth = editor_.undo_.size() + editor_.undo_.lost();
    g.dirty = editor_.dirty_;
    g.saves = editor_.sceneSaves_;
    g.redo = editor_.redo_;
}

void ProjectScene::cancel_step(std::uint64_t step) {
    Gesture& g = gestures_[step];
    g.cancelled = true;
    if (editor_.play_ != PlayState::Edit) {  // Play keeps no steps: each field ctx.set wrote gets back what it held
        ControlSurface* surface = editor_.control_surface();
        for (const Held& h : g.before)
            if (surface)
                surface->control_write_to({h.id}, "window:" + std::to_string(step), h.component, h.field, "", h.value);
        return;
    }
    // Every entry of the step: ctx.set's, those of ctx.call's commands and the files they changed.
    if (editor_.undo_.empty() || editor_.undo_.back().group != step) return;
    const std::size_t had = editor_.undo_.size();
    editor_.step_group(false);
    if (editor_.undo_.size() == had) return;  // refused: a move is writing files
    if (editor_.undo_.size() + editor_.undo_.lost() == g.depth) {
        editor_.redo_ = std::move(g.redo);
        // Saved in the middle: the file holds what was just taken back.
        editor_.dirty_ = g.dirty || g.saves != editor_.sceneSaves_;
    } else {  // another's edit lies under what was taken back: the old redo list went with that edit
        editor_.redo_.clear();
    }
    editor_.lastEditKey_.clear();
}

std::optional<Vec3> ProjectScene::drag_point(const SceneExtensionView& view, Vec2 pointer, bool snap) {
    const SceneHandle& h = drag_.handle;
    const Vec2 at = pointer + drag_.grab;
    Vec3 origin, dir, hit;
    view.ray(at, origin, dir);
    std::optional<Vec3> out;
    if (h.move == HandleMove::Axis) {
        const ProjectFn project = [&view](Vec3 p) { return view.camera.at(p); };
        out = h.at + h.axis * axis_drag_distance(project, h.at, h.axis, drag_.press + drag_.grab, at);
    } else if (h.move == HandleMove::Plane) {
        if (ray_plane(origin, dir, h.at, h.axis, hit)) out = hit;
    } else {
        Vec3 normal{0, 0, 1};
        if (!view.flat) {
            Vec3 eye;
            view.ray(view.imageMin + view.imageSize * 0.5f, eye, normal);
        }
        if (ray_plane(origin, dir, h.at, normal, hit)) out = hit;
    }
    if (h.surface && !view.flat)
        if (const std::optional<ScenePick> pick = cast_surface_scene(surfaces_, origin, dir)) out = pick->point;
    // The move gizmo's own snap.
    if (snap && out) out = snap_move(h.at, *out, view.flat ? 1.0f : 0.25f);
    return out;
}

Json ProjectScene::drag_value(const SceneHandle& h, Vec3 point, bool done) const {
    Vec3 local = point;
    World& world = editor_.world();
    if (!h.entity.empty())
        if (const Entity e = world.find_by_id(h.entity)) local = world.world_matrix(e).inverse().transform_point(point);
    return {{"on", h.on},
            {"id", h.id},
            {"of", h.entity.empty() ? Json() : Json(h.entity)},
            {"point", point_json(point)},
            {"local", point_json(local)},
            {"delta", point_json(point - h.at)},
            {"start", point_json(h.at)},
            {"done", done}};
}

void ProjectScene::end_drag(bool cancel) {
    if (!drag_.active) return;
    drag_.active = false;
    if (cancel)
        cancel_step(drag_.step);
    else if (drag_.moved)
        send(drag_.file, drag_.step, "handle/" + drag_.handle.id + "@" + drag_.handle.entity, "commit",
             drag_value(drag_.handle, drag_.last, true));
    editor_.shell_->ui().invalidate();
}

bool ProjectScene::handles(const SceneExtensionView& view, bool free) {
    const SceneInput& in = editor_.sceneInput_;
    if (drag_.active) {
        if (why_dropped(drag_.step)) {  // another scene, or the game started or stopped
            drag_.active = false;
            return false;
        }
        if (in.cancelled()) {
            end_drag(true);
            return true;
        }
        const bool up = !in.down[0];
        if (std::hypot(in.mouse.x - drag_.press.x, in.mouse.y - drag_.press.y) > kMoved) drag_.moved = true;
        if (drag_.moved) {
            const std::optional<Vec3> p = drag_point(view, in.mouse, in.ctrl);
            const bool other = p && (p->x != drag_.last.x || p->y != drag_.last.y || p->z != drag_.last.z);
            if (p) drag_.last = *p;
            if (other && !up)
                send(drag_.file, drag_.step, "handle/" + drag_.handle.id + "@" + drag_.handle.entity, "change",
                     drag_value(drag_.handle, drag_.last, false));
        }
        if (up) end_drag(false);
        return true;
    }
    hotFile_.clear();
    hotHandle_.clear();
    hotEntity_.clear();
    if (!free || live_.empty()) return false;
    const Vec2 at = in.clicked[0] ? in.pressedAt[0] : in.mouse;
    std::string file;
    const SceneHandle* h = handle_at(view, at, &file);
    if (!h) return false;
    hotFile_ = file;
    hotHandle_ = h->id;
    hotEntity_ = h->entity;
    if (!in.clicked[0]) return true;
    const std::optional<Vec2> on = scene_on_screen(view.camera, h->at);
    drag_ = {};
    drag_.active = true;
    drag_.file = file;
    drag_.handle = *h;
    drag_.step = open_gesture();
    drag_.press = at;
    drag_.grab = *on - at;
    drag_.last = h->at;
    if (h->surface && !view.flat) {
        World& world = editor_.world();
        surfaces_ = collect_surface_scene(world, kNullEntity);
        const Entity own = world.find_by_id(h->entity);
        std::erase_if(surfaces_.items, [own](const SurfaceItem& item) { return item.entity == own; });
        surfacesAt_ = 0;
    }
    if (!in.down[0]) return handles(view, false);  // the press and the release of one frame
    return true;
}

// ---- The brush -------------------------------------------------------------------------------------------------------

std::optional<ProjectScene::BrushHit> ProjectScene::brush_hit(const SceneExtensionView& view, Vec2 at) {
    World& world = editor_.world();
    Vec3 origin, dir, hit;
    view.ray(at, origin, dir);
    if (brush_.surface && !view.flat) {
        if (surfacesAt_ != world.revision() + 1) {
            if (!stroke_.active) {  // one look for a whole stroke
                surfaces_ = collect_surface_scene(world, kNullEntity);
                surfacesAt_ = world.revision() + 1;
            }
        }
        if (const std::optional<ScenePick> pick = cast_surface_scene(surfaces_, origin, dir)) {
            BrushHit out;
            out.point = pick->point;
            out.normal = pick->normal;
            if (pick->entity && world.alive(pick->entity)) out.entity = world.id_of(pick->entity);
            return out;
        }
    }
    if (brush_.tiles) {
        for (const Entity e : world.entities_with<Tilemap>()) {
            const Tilemap* tm = world.get<Tilemap>(e);
            const Mat4 matrix = world.world_matrix(e);
            const float z = matrix.transform_point({0, 0, 0}).z;
            int col = 0, row = 0;
            if (!tm || !ray_plane(origin, dir, {0, 0, z}, {0, 0, 1}, hit) ||
                !tilemap_cell_at_world(*tm, matrix, {hit.x, hit.y}, z, col, row))
                continue;
            const TilemapSize size = tilemap_size(*tm);
            if (col < 0 || row < 0 || col >= size.width || row >= size.height) continue;
            const Vec2 centre = tilemap_cell_center(*tm, col, row);
            BrushHit out;
            out.point = matrix.transform_point({centre.x, centre.y, 0});
            out.normal = {0, 0, 1};
            out.entity = world.id_of(e);
            out.col = col;
            out.row = row;
            out.cell = true;
            return out;
        }
    }
    // A surface in a 2D view is its plane.
    if (brush_.plane || (brush_.surface && view.flat)) {
        const Vec3 normal = view.flat ? Vec3{0, 0, 1} : Vec3{0, 1, 0};
        if (ray_plane(origin, dir, {0, 0, 0}, normal, hit)) {
            BrushHit out;
            out.point = hit;
            out.normal = normal;
            return out;
        }
    }
    return std::nullopt;
}

Json ProjectScene::dab(const BrushHit& hit) const {
    const SceneInput& in = editor_.sceneInput_;
    Json out = {{"point", point_json(hit.point)},
                {"normal", point_json(hit.normal)},
                {"entity", hit.entity.empty() ? Json() : Json(hit.entity)},
                {"pressure", 1.0},
                {"buttons", Json::array({"left"})},
                {"modifiers", {{"shift", in.shift}, {"ctrl", in.ctrl}, {"alt", in.alt}}}};
    if (hit.cell) out["cell"] = Json::array({hit.col, hit.row});
    return out;
}

void ProjectScene::add_dabs(const SceneExtensionView& view, Vec2 to) {
    const std::optional<BrushHit> end = brush_hit(view, to);
    if (!end) {
        stroke_.from = to;
        return;
    }
    const float spacing = std::max(brush_.spacing * brush_.radius, 1e-3f);
    const float along = distance(end->point, stroke_.last);
    if (along < spacing) return;
    const Vec2 from = stroke_.from;
    const int count = std::min(kDabsPerFrame, int(std::min(along / spacing, 1.0e6f)));
    const float part = std::min(1.0f, spacing * float(count) / along);
    for (int i = 1; i <= count; ++i) {
        const Vec2 screen = from + (to - from) * (part * float(i) / float(count));
        const std::optional<BrushHit> hit = brush_hit(view, screen);
        if (!hit || distance(hit->point, stroke_.last) < spacing * 0.5f) continue;
        stroke_.dabs.push_back(dab(*hit));
        stroke_.last = hit->point;
    }
    stroke_.from = from + (to - from) * part;
}

void ProjectScene::flush(bool last) {
    if (!last && stroke_.dabs.empty()) return;
    const ProjectWindows::Window* w = window_of(stroke_.file);
    if (!last && w && w->runtime && !w->runtime->idle() && stroke_.dabs.size() < std::size_t(kBatch)) return;
    Json dabs = Json::array();
    for (Json& d : stroke_.dabs) dabs.push_back(std::move(d));
    stroke_.dabs.clear();
    send(stroke_.file, stroke_.step, "brush", "stroke",
         {{"dabs", std::move(dabs)}, {"stroke", {{"id", stroke_.step}, {"first", stroke_.first}, {"last", last}}}});
    stroke_.first = false;
}

void ProjectScene::end_stroke(bool cancel) {
    if (!stroke_.active) return;
    if (cancel) {
        stroke_.dabs.clear();
        cancel_step(stroke_.step);
    } else {
        flush(true);
    }
    stroke_.active = false;
    editor_.shell_->ui().invalidate();
}

bool ProjectScene::brush(const SceneExtensionView& view, bool free) {
    if (!armed()) return false;
    const SceneInput& in = editor_.sceneInput_;
    const bool keys = (editor_.vpHovered_ || editor_.vpFocused_) && !editor_.typing() && !editor_.popup_open();
    if (keys) {
        const int up = in.pressed(toolui::UiKey::RightBracket, true) ? 1 : 0;
        const int down = in.pressed(toolui::UiKey::LeftBracket, true) ? 1 : 0;
        if (up || down) {
            BrushSettings b{brush_.radius, brush_.strength, brush_.falloff};
            if (in.shift)
                brush_step_strength(b, up - down);
            else
                brush_step_radius(b, up - down, 4096.0f);
            brush_.radius = b.radius;
            brush_.strength = b.strength;
            editor_.shell_->ui().invalidate();
        }
    }
    if (stroke_.active && why_dropped(stroke_.step)) stroke_.active = false;
    if (in.abandoned || (keys && in.pressed(toolui::UiKey::Escape))) {
        if (stroke_.active)
            end_stroke(true);
        else
            disarm();
        return true;
    }
    ring_ = (free || stroke_.active) ? brush_hit(view, in.mouse) : std::nullopt;
    if (stroke_.active) {
        add_dabs(view, in.mouse);
        if (!in.down[0])
            end_stroke(false);
        else
            flush(false);
        return true;
    }
    if (!free || !in.clicked[0]) return true;
    const std::optional<BrushHit> hit = brush_hit(view, in.pressedAt[0]);
    if (!hit) return true;
    stroke_ = {};
    stroke_.active = true;
    stroke_.file = armed_;
    stroke_.step = open_gesture();
    stroke_.dabs.push_back(dab(*hit));
    stroke_.last = hit->point;
    stroke_.from = in.pressedAt[0];
    if (!in.down[0]) {
        add_dabs(view, in.mouse);
        end_stroke(false);
    } else {
        flush(false);
    }
    return true;
}

std::string ProjectScene::agent_set(const std::string& item, const Json& value) {
    if (holding()) return "a gesture is under way in the scene";
    const std::size_t slash = item.rfind("/handle:");
    if (slash != std::string::npos) {
        for (const auto& [id, live] : live_) {
            if (!live.alive) continue;
            for (const SceneHandle& h : live.drawing.handles) {
                if (item.substr(slash + 8) != stem_of(id) + ":" + h.id + (h.entity.empty() ? "" : "@" + h.entity))
                    continue;
                Vec3 point = h.at;
                float along = 0.0f;
                if (h.move == HandleMove::Axis && number(value, along)) {
                    Vec3 origin{0, 0, 0};
                    World& world = editor_.world();
                    if (const Entity e = world.find_by_id(h.entity))
                        origin = world.world_matrix(e).transform_point({0, 0, 0});
                    point = origin + h.axis * along;
                } else if (!point_of(value, h.at.z, point)) {
                    return h.move == HandleMove::Axis
                               ? "an axis handle takes a point [x, y, z] or a distance along its axis"
                               : "a handle takes a point [x, y, z] of the world";
                }
                const std::uint64_t step = open_gesture();
                if (!send(id, step, "handle/" + h.id + "@" + h.entity, "commit", drag_value(h, point, true)))
                    return "its file is not running";
                return {};
            }
        }
        return "there is no such handle any more";
    }
    if (item.rfind("/brush:") != std::string::npos && armed()) {
        if (!value.is_array() || value.empty() || value.size() > std::size_t(kBatch))
            return "a brush takes the points of one stroke, [[x, y, z], ...], 1 to 256 of them";
        Json dabs = Json::array();
        for (const Json& v : value) {
            Vec3 point{0, 0, 0};
            if (!point_of(v, 0.0f, point)) return "each point of a stroke is [x, y] or [x, y, z]";
            // As the pointer over that point of the picture: the surface, the cell or the plane under it.
            const std::optional<Vec2> on = scene_on_screen(view_.camera, point);
            const std::optional<BrushHit> hit = on ? brush_hit(view_, *on) : std::nullopt;
            if (!hit)
                return "the brush lands on nothing at " + v.dump() +
                       ": give points that the view shows over what `brush.on` names";
            dabs.push_back(dab(*hit));
        }
        const std::uint64_t step = open_gesture();
        if (!send(armed_, step, "brush", "stroke",
                  {{"dabs", std::move(dabs)}, {"stroke", {{"id", step}, {"first", true}, {"last", true}}}}))
            return "its file is not running";
        return {};
    }
    return "there is no such item any more";
}

void ProjectScene::release() {
    end_drag(false);
    end_stroke(false);
}

void ProjectScene::finish() {
    if (!pending_ || finishing_ || editor_.queue_.running()) return;
    if (stroke_.active) flush(false);
    const auto busy = [this] {
        for (const auto& [id, live] : live_) {
            const ProjectWindows::Window* w = window_of(id);
            if (w && w->runtime && !w->runtime->idle()) return true;
        }
        return false;
    };
    finishing_ = true;
    const auto ours = [](const std::string& tag) {
        return ProjectWindows::is_call_tag(tag) && tag.find(":scene/") != std::string::npos;
    };
    const auto run = [this](const std::string& name, const Json& args) { return editor_.run_queued(name, args); };
    const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(3);
    while (busy() && std::chrono::steady_clock::now() < until) {
        if (editor_.queue_.pump(run, 10.0, ours) == 0) std::this_thread::sleep_for(std::chrono::microseconds(200));
    }
    finishing_ = false;
    pending_ = busy();
}

void ProjectScene::forget() {
    drag_.active = false;
    stroke_.active = false;
    armed_.clear();
    ring_.reset();
    gestures_.clear();
    surfaces_ = {};
    surfacesAt_ = 0;
    for (const auto& [id, live] : live_)
        if (ProjectWindows::Window* w = window_of(id)) {
            host_.close(*w);
            host_.windows_.erase(id);
        }
    live_.clear();
    pending_ = false;
    ++version_;
}

}  // namespace fa::editor
