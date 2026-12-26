#include "fa/toolui/layout_store.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <mutex>
#include <system_error>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/hash.h"

namespace fa::toolui {

namespace {

constexpr int kMaxCoordinate = 1 << 24;

// The ImGui editor's saved panels, by the bit of its mask (tools/editor, Editor::panels_mask).
constexpr const char* kImguiPanels[] = {
    "viewport",    "hierarchy", "inspector", "console",      "project",       "ai",       "feedback",    "audio",
    "profiler",    "animation", "boneTools", "image",        "vector",        "sound",    "music",       "modeler",
    "particle",    "levelGen",  "postFx",    "graph",        "sceneSettings", "lightmap", "terrainTool", "cells",
    "foliageTool", "graphics",  "timeline",  "modelCompare", "tilemapTool",   "dialogue", "table",       "dressup",
    "splineTool",  "worldMap",  "voxel",     "level",        "scenePaint",    "softTool", "devices",     "vehicle"};

double rounded(double v) { return std::round(v * 1e4) / 1e4; }

Json number(float v) {
    const double r = rounded(v);
    if (r == std::floor(r)) return Json(static_cast<long long>(r));
    return Json(r);
}

Json node_json(const DockNode& n) {
    Json out = Json::object();
    if (n.kind != DockNode::Kind::Group) {
        out["split"] = n.kind == DockNode::Kind::Row ? "row" : "column";
        if (n.size > 0.0f) out["size"] = number(n.size);
        Json children = Json::array();
        for (const DockNode& child : n.children) children.push_back(node_json(child));
        out["children"] = std::move(children);
        return out;
    }
    if (n.centre) out["centre"] = true;
    out["place"] = dock_place_name(n.place);
    if (n.size > 0.0f) out["size"] = number(n.size);
    if (n.active > 0) out["active"] = n.active;
    Json tabs = Json::array();
    for (const PanelTab& tab : n.tabs) {
        Json t = Json::object();
        t["panel"] = tab.panel;
        if (!tab.file.empty()) t["file"] = tab.file;
        if (tab.extra.is_object())
            for (const auto& [key, value] : tab.extra.items())
                if (!t.contains(key)) t[key] = value;
        tabs.push_back(std::move(t));
    }
    out["tabs"] = std::move(tabs);
    return out;
}

Json windows_json(const std::vector<DockWindow>& windows) {
    Json out = Json::array();
    for (const DockWindow& w : windows) {
        Json j = Json::object();
        if (!w.monitor.empty()) j["monitor"] = w.monitor;
        if (w.width > 0 || w.height > 0) j["rect"] = Json::array({w.x, w.y, w.width, w.height});
        if (w.scale != 1.0f) j["scale"] = number(w.scale);
        j["dock"] = node_json(w.root);
        out.push_back(std::move(j));
    }
    return out;
}

std::string string_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

double number_of(const Json& value, double least, double most, double otherwise) {
    if (!value.is_number()) return otherwise;
    const double v = value.get<double>();
    return std::isfinite(v) ? std::clamp(v, least, most) : otherwise;
}

double number_of(const Json& object, const char* key, double least, double most, double otherwise) {
    const auto it = object.find(key);
    return it == object.end() ? otherwise : number_of(*it, least, most, otherwise);
}

// The nesting of the text is bounded by parse_json, so the recursion is too.
DockNode node_of(const Json& j) {
    DockNode out;
    out.size = float(number_of(j, "size", 0.0, 100000.0, 0.0));
    const auto children = j.find("children");
    if (children != j.end() && children->is_array()) {
        out.kind = string_of(j, "split") == "column" ? DockNode::Kind::Column : DockNode::Kind::Row;
        for (const Json& child : *children)
            if (child.is_object()) out.children.push_back(node_of(child));
        return out;
    }
    const auto centre = j.find("centre");
    out.centre = centre != j.end() && centre->is_boolean() && centre->get<bool>();
    out.place = dock_place_from_name(string_of(j, "place")).value_or(DockPlace::Right);
    out.active = int(number_of(j, "active", 0.0, double(kMaxDockPanels), 0.0));
    const auto tabs = j.find("tabs");
    if (tabs == j.end() || !tabs->is_array()) return out;
    for (const Json& t : *tabs) {
        if (!t.is_object() || string_of(t, "panel").empty()) continue;
        PanelTab tab;
        tab.panel = string_of(t, "panel");
        tab.file = string_of(t, "file");
        for (const auto& [key, value] : t.items())
            if (key != "panel" && key != "file") tab.extra[key] = value;
        out.tabs.push_back(std::move(tab));
    }
    return out;
}

std::vector<DockWindow> windows_of(const Json& j) {
    std::vector<DockWindow> out;
    const auto it = j.find("windows");
    if (it == j.end() || !it->is_array()) return out;
    for (const Json& w : *it) {
        if (!w.is_object()) continue;
        const auto dock = w.find("dock");
        if (dock == w.end() || !dock->is_object()) continue;
        DockWindow window;
        window.monitor = string_of(w, "monitor").substr(0, 256);
        if (const auto rect = w.find("rect"); rect != w.end() && rect->is_array() && rect->size() == 4) {
            int* to[] = {&window.x, &window.y, &window.width, &window.height};
            for (std::size_t i = 0; i < 4; ++i)
                *to[i] = int(number_of((*rect)[i], -kMaxCoordinate, kMaxCoordinate, 0.0));
        }
        window.scale = float(number_of(w, "scale", 0.25, 8.0, 1.0));
        window.root = node_of(*dock);
        out.push_back(std::move(window));
    }
    return out;
}

bool usable_name(std::string_view name) {
    return !name.empty() && name.size() <= kMaxLayoutName &&
           std::none_of(name.begin(), name.end(), [](char c) { return static_cast<unsigned char>(c) < 0x20; });
}

}  // namespace

std::string layout_to_text(const LayoutData& data) {
    Json out = Json::object();
    out["version"] = kLayoutVersion;
    out["windows"] = windows_json(data.windows);
    if (!data.named.empty()) {
        Json named = Json::array();
        for (const NamedLayout& layout : data.named) {
            Json j = Json::object();
            j["name"] = layout.name;
            j["windows"] = windows_json(layout.windows);
            named.push_back(std::move(j));
        }
        out["named"] = std::move(named);
    }
    if (data.settings.is_object() && !data.settings.empty()) out["settings"] = data.settings;
    return dump_json(out);
}

Result<LayoutData> layout_from_text(std::string_view text) {
    if (text.size() > kMaxLayoutBytes)
        return Error{"the layout file is larger than " + std::to_string(kMaxLayoutBytes) + " bytes",
                     "Delete it; the default layout is used."};
    Result<Json> parsed = parse_json(text, "layout file");
    if (!parsed) return parsed.error();
    const Json& j = parsed.value();
    if (!j.is_object()) return Error{"the layout file is not a JSON object", "Delete it; the default layout is used."};
    const double version = number_of(j, "version", 0.0, 1.0e9, 0.0);
    if (version != kLayoutVersion)
        return Error{version > kLayoutVersion ? "the layout file was written by a newer version"
                                              : "the layout file has no \"version\": 1 at /version",
                     "Delete it; the default layout is used."};
    LayoutData out;
    out.windows = windows_of(j);
    if (out.windows.empty())
        return Error{"the layout file has no window with a \"dock\" at /windows",
                     "Delete it; the default layout is used."};
    if (const auto named = j.find("named"); named != j.end() && named->is_array()) {
        for (const Json& n : *named) {
            if (out.named.size() >= kMaxNamedLayouts) break;
            if (!n.is_object()) continue;
            NamedLayout layout{string_of(n, "name"), windows_of(n)};
            const bool taken = std::any_of(out.named.begin(), out.named.end(),
                                           [&](const NamedLayout& other) { return other.name == layout.name; });
            if (usable_name(layout.name) && !layout.windows.empty() && !taken) out.named.push_back(std::move(layout));
        }
    }
    if (const auto settings = j.find("settings"); settings != j.end() && settings->is_object())
        out.settings = *settings;
    return out;
}

std::filesystem::path layout_file(const std::filesystem::path& userFolder, const std::filesystem::path& project) {
    std::string key = fs::path_to_utf8(project.lexically_normal());
    while (key.size() > 1 && key.back() == '/') key.pop_back();
    return userFolder / "layouts" / (sha1_hex(key).substr(0, 16) + ".json");
}

std::optional<ImguiSwitches> read_imgui_switches(std::string_view ini) {
    constexpr std::string_view kSection = "[FactorIAEditor][Panels]";
    std::size_t at = 0;
    bool inside = false, found = false;
    ImguiSwitches out;
    while (at < ini.size()) {
        const std::size_t end = std::min(ini.find('\n', at), ini.size());
        std::string line(ini.substr(at, std::min<std::size_t>(end - at, 255)));
        at = end + 1;
        if (!line.empty() && line.back() == '\r') line.pop_back();
        if (!line.empty() && line.front() == '[') {
            inside = line == kSection;
            continue;
        }
        if (!inside) continue;
        unsigned long long mask = 0;
        int flag = 0;
        double a = 0.0, b = 0.0;
        char view[32] = {0};
        if (std::sscanf(line.c_str(), "Open=%llu", &mask) == 1) {
            found = true;
            out.panels.clear();
            for (std::size_t i = 0; i < std::size(kImguiPanels); ++i)
                out.panels.emplace_back(kImguiPanels[i], (mask >> i) & 1u);
        } else if (std::sscanf(line.c_str(), "DrawOnDemand=%d", &flag) == 1) {
            out.settings["drawOnDemand"] = flag != 0;
        } else if (std::sscanf(line.c_str(), "AiInputHeight=%lf", &a) == 1) {
            if (std::isfinite(a)) out.settings["aiInputHeight"] = rounded(std::clamp(a, 0.0, 100000.0));
        } else if (std::sscanf(line.c_str(), "ViewportView=%31s", view) == 1) {
            const std::string_view name = view;
            if (std::all_of(name.begin(), name.end(), [](char c) { return c > 0x20 && c < 0x7f; }))
                out.settings["viewportView"] = std::string(name);
        } else if (std::sscanf(line.c_str(), "Rewind=%d,%lf,%lf", &flag, &a, &b) == 3) {
            if (std::isfinite(a) && std::isfinite(b))
                out.settings["rewind"] = Json{{"keep", flag != 0},
                                              {"seconds", rounded(std::clamp(a, 0.0, 100000.0))},
                                              {"memoryMB", rounded(std::clamp(b, 0.0, 100000.0))}};
        }
    }
    if (!found) return std::nullopt;
    return out;
}

struct LayoutStore::Writing {
    std::mutex mutex;
    std::string error;
    bool failed = false;
};

LayoutStore::LayoutStore(const PanelRegistry& panels, std::filesystem::path file)
    : panels_(panels), file_(std::move(file)), layout_(DockLayout::standard(panels)),
      writing_(std::make_shared<Writing>()) {
    written_ = seen_ = stamp();
}

LayoutStore::~LayoutStore() { (void)flush(); }

void LayoutStore::set_aside(const std::string& why, LayoutLoad& out) {
    out.source = LayoutSource::Damaged;
    std::filesystem::path to = file_;
    to += ".damaged";
    std::error_code ec;
    for (int i = 2; i <= 9 && std::filesystem::exists(fs::os_path(to), ec); ++i) {
        to = file_;
        to += ".damaged-" + std::to_string(i);
    }
    fs::replace_file(fs::os_path(file_), fs::os_path(to), ec);
    if (ec) {
        readOnly_ = true;
        out.message = why + ". It could not be renamed (" + ec.message() +
                      "), so it is left as it is and the layout is not saved.";
        return;
    }
    out.keptAs = to;
    out.message = why + ". It was kept as " + fs::path_to_utf8(to) + " and the default layout is used.";
}

LayoutLoad LayoutStore::load(const std::filesystem::path& imguiIni) {
    LayoutLoad out;
    if (file_.empty()) return out;
    std::error_code ec;
    const bool there = std::filesystem::exists(fs::os_path(file_), ec);
    if (!there && ec) {
        readOnly_ = true;
        out.source = LayoutSource::Damaged;
        out.message = "The layout file cannot be looked at (" + ec.message() + "), so the layout is not saved.";
        return out;
    }
    if (!there) {
        const std::uintmax_t size = imguiIni.empty() ? 0 : std::filesystem::file_size(fs::os_path(imguiIni), ec);
        if (imguiIni.empty() || ec || size > kMaxLayoutBytes) return out;
        const Result<std::string> ini = fs::read_text(fs::path_to_utf8(imguiIni));
        if (!ini) return out;
        std::optional<ImguiSwitches> switches = read_imgui_switches(ini.value());
        if (!switches) return out;
        layout_ = DockLayout::standard(panels_, &switches->panels);
        settings_ = std::move(switches->settings);
        out.source = LayoutSource::Migrated;
        written_ = kUnwritten;  // written at the next tick, so this happens once
        return out;
    }
    const std::uintmax_t size = std::filesystem::file_size(fs::os_path(file_), ec);
    if (!ec && size > kMaxLayoutBytes) {
        set_aside("The layout file is too large", out);
        return out;
    }
    const Result<std::string> text = fs::read_text(fs::path_to_utf8(file_));
    if (!text) {
        // Not known to be damaged: it may be locked or not ours to read. It is never written over.
        readOnly_ = true;
        out.source = LayoutSource::Damaged;
        out.message = text.error().message + ". The layout is not saved.";
        return out;
    }
    Result<LayoutData> data = layout_from_text(text.value());
    if (!data) {
        set_aside(data.error().message, out);
        return out;
    }
    layout_.adopt(std::move(data.value().windows), panels_);
    if (!keepWindows_) layout_.fold_windows(panels_);
    named_ = std::move(data.value().named);
    settings_ = std::move(data.value().settings);
    written_ = seen_ = stamp();
    out.source = LayoutSource::File;
    return out;
}

Result<std::string> LayoutStore::text() const {
    std::string out = layout_to_text({layout_.windows(), named_, settings_});
    if (out.size() > kMaxLayoutBytes)
        return Error{"the layout is not saved: its file would be larger than " + std::to_string(kMaxLayoutBytes) +
                         " bytes",
                     "Remove a named layout, or close panels."};
    return out;
}

void LayoutStore::start_write() {
    firstChange_.reset();
    lastChange_.reset();
    Result<std::string> next = text();
    if (!next) {
        refused_ = stamp();
        const std::lock_guard<std::mutex> lock(writing_->mutex);
        writing_->error = next.error().message + ". " + next.error().hint;
        return;
    }
    written_ = stamp();
    job_ = jobs::submit("toolui.layout.save",
                        [state = writing_, path = fs::path_to_utf8(file_), content = std::move(next.value())] {
                            const Result<void> wrote = fs::write_text(path, content);
                            if (wrote) return;
                            const std::lock_guard<std::mutex> lock(state->mutex);
                            state->failed = true;
                            state->error = wrote.error().message;
                        });
}

std::optional<double> LayoutStore::tick(double now) {
    if (file_.empty() || readOnly_) return std::nullopt;
    {
        const std::lock_guard<std::mutex> lock(writing_->mutex);
        if (writing_->failed) {
            writing_->failed = false;
            written_ = kUnwritten;
            retryAt_ = now + kRetryDelay;
        }
    }
    const std::uint64_t current = stamp();
    if (current == written_ || current == refused_) {
        // A write still running: look again, for its error.
        if (job_.valid() && !job_.done()) return 0.25;
        return std::nullopt;
    }
    if (current != seen_ || !firstChange_) {
        if (current != seen_ || !lastChange_) lastChange_ = now;
        if (!firstChange_) firstChange_ = now;
        seen_ = current;
    }
    const double due = std::max(std::min(*lastChange_ + kSaveDelay, *firstChange_ + kSaveAtLatest), retryAt_);
    if (now < due) return due - now;
    if (job_.valid() && !job_.done()) return 0.1;  // one write at a time, so the last one is the newest
    start_write();
    return 0.25;
}

Result<void> LayoutStore::flush() {
    if (file_.empty() || readOnly_) return {};
    if (job_.valid()) (void)jobs::wait(job_);
    bool failed = false;
    {
        const std::lock_guard<std::mutex> lock(writing_->mutex);
        failed = writing_->failed;
        writing_->failed = false;
    }
    if (!failed && stamp() == written_) return {};
    const Result<std::string> next = text();
    if (!next) return next.error();
    const Result<void> wrote = fs::write_text(fs::path_to_utf8(file_), next.value());
    if (wrote) {
        written_ = stamp();
        const std::lock_guard<std::mutex> lock(writing_->mutex);
        writing_->error.clear();
    } else {
        written_ = kUnwritten;  // still to be written
    }
    return wrote;
}

std::string LayoutStore::take_error() {
    const std::lock_guard<std::mutex> lock(writing_->mutex);
    return std::exchange(writing_->error, std::string());
}

std::vector<std::string> LayoutStore::names() const {
    std::vector<std::string> out;
    for (const NamedLayout& layout : named_) out.push_back(layout.name);
    return out;
}

Result<void> LayoutStore::save_as(std::string_view name) {
    if (!usable_name(name))
        return Error{"a layout's name is 1 to " + std::to_string(kMaxLayoutName) + " bytes, without control characters",
                     "Type a shorter name."};
    const auto at =
        std::find_if(named_.begin(), named_.end(), [&](const NamedLayout& layout) { return layout.name == name; });
    if (at == named_.end() && named_.size() >= kMaxNamedLayouts)
        return Error{"there are already " + std::to_string(kMaxNamedLayouts) + " layouts",
                     "Remove one, or keep this one under the name of one of them."};
    std::vector<NamedLayout> before = named_;
    if (at == named_.end())
        named_.push_back({std::string(name), layout_.windows()});
    else
        at->windows = layout_.windows();
    if (const Result<std::string> fits = text(); !fits) {
        named_ = std::move(before);
        return fits.error();
    }
    ++changes_;
    return {};
}

bool LayoutStore::apply(std::string_view name) {
    for (const NamedLayout& layout : named_) {
        if (layout.name != name) continue;
        DockLayout next;
        next.adopt(layout.windows, panels_);
        if (!keepWindows_) next.fold_windows(panels_);
        layout_.replace(panels_, std::move(next));
        return true;
    }
    return false;
}

bool LayoutStore::remove(std::string_view name) {
    const auto at =
        std::find_if(named_.begin(), named_.end(), [&](const NamedLayout& layout) { return layout.name == name; });
    if (at == named_.end()) return false;
    named_.erase(at);
    ++changes_;
    return true;
}

void LayoutStore::set_setting(std::string_view key, Json value) {
    const std::string name(key);
    if (const auto it = settings_.find(name); it != settings_.end() && *it == value) return;
    settings_[name] = std::move(value);
    ++changes_;
}

}  // namespace fa::toolui
