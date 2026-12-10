// View modes and the "Model compare" window of the Model panel (M88). The mode radios and the colour legend are shared by the Model panel's
// picture and the two pictures of the window; the window shows two models (before and after an export, a LOD, a simplified or compressed
// copy) from ONE camera, so orbiting or zooming over either picture moves both, with the numbers assets.compare_models returns.
// The rules are in modeler_before_after.h (ModelerCompare) and modeler_model.h (the Model panel's mode); nothing here writes a project file.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <format>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/model_before_after.h"
#include "imgui_stdlib.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

const ImVec4 kBad(1.0f, 0.55f, 0.45f, 1);
const ImVec4 kInfo(0.6f, 0.75f, 0.95f, 1);

struct ModeLabel {
    ModelViewMode mode;
    const char* label;
    const char* tip;
};
const ModeLabel kModeLabels[] = {
    {ModelViewMode::Shaded, "Shaded", "The model as the game lights it."},
    {ModelViewMode::Normals, "Normals",
     "The world normal as a colour: flipped or faceted normals show as a colour that jumps or a hard edge."},
    {ModelViewMode::UvDensity, "UV density",
     "Texels of the base colour texture per pixel: blue is blurry, green is right, red wastes texture."},
    {ModelViewMode::Overdraw, "Overdraw", "How many triangles cover each pixel, hidden ones included."}};

bool file_exists(const std::string& projectDir, const std::string& rel) {
    std::error_code ec;
    return !rel.empty() && std::filesystem::is_regular_file(fs::path_from_utf8(projectDir + "/" + rel), ec);
}

// The .glb, .gltf and *.model.json under assets/, project-relative, sorted. A scan: only while a picker is open.
std::vector<std::string> list_model_files(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const std::filesystem::path root = fs::path_from_utf8(projectDir);
    for (std::filesystem::recursive_directory_iterator
             it(root / "assets", std::filesystem::directory_options::skip_permission_denied, ec),
         end;
         !ec && it != end; it.increment(ec)) {
        std::error_code e2;
        if (!it->is_regular_file(e2)) continue;
        const std::string rel = fs::path_to_utf8(std::filesystem::relative(it->path(), root, e2));
        if (ends_with(rel, ".glb") || ends_with(rel, ".gltf") || ends_with(rel, ".model.json")) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

std::string bytes_text(double bytes) {
    if (bytes >= 1024.0 * 1024.0) return std::format("{:.2f} MB", bytes / (1024.0 * 1024.0));
    return std::format("{:.1f} KB", bytes / 1024.0);
}

std::uint64_t hash_pixels(const std::vector<std::uint8_t>& rgba) {
    std::uint64_t h = 1469598103934665603ULL;
    for (std::uint8_t b : rgba) h = (h ^ b) * 1099511628211ULL;
    return h;
}

// "label  a -> b" from the numbers of assets.compare_models: {"before": {key}, "after": {key}}.
std::string change_text(const Json& n, const char* key, const char* label) {
    if (!n.is_object() || !n.contains("before") || !n.contains("after")) return {};
    const Json& b = n["before"];
    const Json& a = n["after"];
    if (!b.is_object() || !a.is_object() || !b.contains(key) || !a.contains(key)) return {};
    return std::format("{} {} -> {}", label, b[key].get<std::int64_t>(), a[key].get<std::int64_t>());
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------- view modes --
bool Editor::draw_model_view_modes(ModelViewMode& mode, const char* trackPrefix) {
    bool changed = false;
    ImGui::PushID(trackPrefix);
    ImGui::TextUnformatted("View");
    for (const ModeLabel& l : kModeLabels) {
        ImGui::SameLine();
        if (ImGui::RadioButton(l.label, mode == l.mode) && mode != l.mode) {
            mode = l.mode;
            changed = true;
        }
        at_track(std::string(trackPrefix) + ":mode:" + model_view_mode_name(l.mode));
        if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", l.tip);
    }
    ImGui::PopID();
    return changed;
}

void Editor::draw_model_view_legend(ModelViewMode mode) {
    const std::string text = model_view_legend_text(mode);
    if (text.empty()) return;
    const std::vector<ModelViewSwatch> swatches = model_view_legend_swatches(mode);
    if (!swatches.empty()) {
        const ImVec2 p = ImGui::GetCursorScreenPos();
        const float cw = 34.0f, ch = ImGui::GetTextLineHeight() + 2.0f;
        ImDrawList* dl = ImGui::GetWindowDrawList();
        for (std::size_t k = 0; k < swatches.size(); ++k) {
            const Color c = swatches[k].color;
            const ImVec2 a(p.x + float(k) * (cw + 2.0f), p.y), b(a.x + cw, a.y + ch);
            dl->AddRectFilled(a, b, IM_COL32(int(c.r * 255 + 0.5f), int(c.g * 255 + 0.5f), int(c.b * 255 + 0.5f), 255));
            const bool dark = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b < 0.4;
            const ImVec2 ts = ImGui::CalcTextSize(swatches[k].label.c_str());
            dl->AddText(ImVec2(a.x + (cw - ts.x) * 0.5f, a.y + 1.0f),
                        dark ? IM_COL32(255, 255, 255, 255) : IM_COL32(0, 0, 0, 255), swatches[k].label.c_str());
        }
        ImGui::Dummy(ImVec2(float(swatches.size()) * (cw + 2.0f), ch));
    }
    ImGui::PushTextWrapPos(0.0f);
    ImGui::TextDisabled("%s", text.c_str());
    ImGui::PopTextWrapPos();
}

// ------------------------------------------------------------------------------------------------------- the entry points --
ModelerCompare& Editor::modeler_ensure_pair() {
    if (!modeler_.pair) {
        modeler_.pair = std::make_unique<ModelerCompare>(projectDir_);
        if (autotest_) modeler_.pair->set_async(false);  // the autotest waits for state, not for a worker thread
    }
    return *modeler_.pair;
}

void Editor::modeler_open_pair(const std::string& before, const std::string& after) {
    ModelerUi& u = modeler_;
    ModelerCompare& c = modeler_ensure_pair();
    u.pickBefore = before;
    u.pickAfter = after;
    for (ModelerUi::Texture& t : u.panePic) t.key = ~0ULL;
    c.open(before, after);
    showModelCompare_ = true;
    focus_window("Model compare");
}

void Editor::draw_modeler_compare_buttons(ModelerModel& m) {
    const std::string glb = m.baked_path();
    std::string lod;
    if (ends_with(glb, ".glb")) lod = glb.substr(0, glb.size() - 4) + ".lod1.glb";
    ModelerUi& u = modeler_;
    if (u.compareButtonsFor != glb || uiFrame_ - u.compareButtonsFrame >= 30 || uiFrame_ < u.compareButtonsFrame) {
        u.compareButtonsFor = glb;
        u.compareButtonsFrame = uiFrame_;
        u.haveCompareGlb = file_exists(projectDir_, glb);
        u.haveCompareLod = file_exists(projectDir_, lod);
    }
    const bool haveGlb = m.valid() && u.haveCompareGlb;
    const bool haveLod = m.valid() && u.haveCompareLod;
    ImGui::BeginDisabled(!haveGlb);
    if (ImGui::Button("Compare with exported .glb")) {
        modeler_open_pair(m.path(), glb);
        modeler_ensure_pair().set_mode(m.view_mode());  // the comparison opens in the mode this panel is looking in
    }
    at_track("mod:compare_glb", haveGlb);
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            haveGlb ? "Opens Model compare: this document as it is on disk on the left, the .glb the last Save "
                      "baked on the right, from one camera.\nNothing is written."
                    : "Save bakes the .glb first (there is none next to this document yet).");
    ImGui::SameLine();
    ImGui::BeginDisabled(!haveLod);
    if (ImGui::Button("Compare with LOD 1")) {
        modeler_open_pair(m.path(), lod);
        modeler_ensure_pair().set_mode(m.view_mode());
    }
    at_track("mod:compare_lod", haveLod);
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            haveLod ? "Opens Model compare: this document on the left, its first level of detail (<name>.lod1.glb) "
                      "on the right, from one camera.\nNothing is written."
                    : "No <name>.lod1.glb next to the .glb yet: model.generate_lods (or gameReady.lodChain and a "
                      "Save) writes it.");
}

// ------------------------------------------------------------------------------------------------------------- the window --
void Editor::draw_model_compare_panel() {
    ModelerUi& u = modeler_;
    ModelerCompare& c = modeler_ensure_pair();
    c.tick();
    modeler_sweep_graveyard();
    // Closed with the window's X: both models are forgotten (their meshes can be large) and a load in flight is dropped.
    struct CloseWhenHidden {
        const bool& shown;
        ModelerCompare& pair;
        ~CloseWhenHidden() {
            if (!shown) pair.close();
        }
    } closeWhenHidden{showModelCompare_, c};

    first_floating_window(ImVec2(300, 150), ImVec2(1000, 640));
    if (!ImGui::Begin("Model compare", &showModelCompare_)) {
        ImGui::End();
        return;
    }
    // The two models: a picker each (a list of the project's models, or a typed path) and the button that loads them.
    const std::string pickLabel[2] = {"Before", "After"};
    std::string* picks[2] = {&u.pickBefore, &u.pickAfter};
    const char* const pickTrack[2] = {"cmp:before", "cmp:after"};
    for (int i = 0; i < 2; ++i) {
        ImGui::PushID(i);
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted(pickLabel[i].c_str());
        ImGui::SameLine(60.0f);
        ImGui::SetNextItemWidth(std::max(160.0f, ImGui::GetContentRegionAvail().x - 150.0f));
        ImGui::InputTextWithHint("##path", "assets/models/tree.glb", picks[i]);
        at_track(std::string(pickTrack[i]) + ":text");
        ImGui::SameLine();
        if (ImGui::Button("Pick...")) ImGui::OpenPopup("##pick");
        at_track(pickTrack[i]);
        if (ImGui::BeginPopup("##pick")) {
            const std::vector<std::string> files = list_model_files(projectDir_);
            for (const std::string& f : files)
                if (ImGui::Selectable(f.c_str(), f == *picks[i])) *picks[i] = f;
            if (files.empty()) ImGui::TextDisabled("No .glb, .gltf or *.model.json under assets/.");
            ImGui::EndPopup();
        }
        ImGui::PopID();
    }
    const bool canLoad = !u.pickBefore.empty() && !u.pickAfter.empty();
    ImGui::BeginDisabled(!canLoad);
    if (ImGui::Button("Compare")) modeler_open_pair(u.pickBefore, u.pickAfter);
    at_track("cmp:go", canLoad);
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            "Loads both models (a .glb, a .gltf or a *.model.json each) in the background and shows them from one "
            "camera.\nThe numbers are the ones assets.compare_models returns. Nothing is written.");
    if (modeler_.model && modeler_.model->is_open() && modeler_.model->valid()) {
        ImGui::SameLine();
        draw_modeler_compare_buttons(*modeler_.model);
    }

    if (c.state() == ModelerCompare::State::Empty) {
        ImGui::Spacing();
        ImGui::TextDisabled("Pick two models and press Compare, or open a model in the Model panel and use its "
                            "\"Compare with exported .glb\" or \"Compare with LOD 1\".");
        ImGui::End();
        return;
    }
    if (c.state() == ModelerCompare::State::Loading) {
        ImGui::TextDisabled("loading %s and %s...", c.before_path().c_str(), c.after_path().c_str());
        ImGui::End();
        return;
    }
    if (c.state() == ModelerCompare::State::Failed) {
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextColored(kBad, "%s", c.error().c_str());
        ImGui::PopTextWrapPos();
        ImGui::End();
        return;
    }

    // The view: one mode and one camera for both pictures.
    ModelViewMode mode = c.mode();
    if (draw_model_view_modes(mode, "cmp")) c.set_mode(mode);
    ImGui::SameLine();
    bool ortho = c.orthographic();
    if (ImGui::Checkbox("Ortho", &ortho)) c.set_orthographic(ortho);
    at_track("cmp:ortho");
    ImGui::SameLine();
    if (ImGui::Button("Reset view")) c.reset_view();
    at_track("cmp:reset_view");
    draw_model_view_legend(c.mode());

    // The numbers: the ones assets.compare_models returns (model_compare_numbers).
    const Json& n = c.numbers();
    std::string line;
    for (const std::string& part : {change_text(n, "triangles", "Triangles"), change_text(n, "vertices", "Vertices"),
                                    change_text(n, "materials", "Materials")})
        if (!part.empty()) line += (line.empty() ? "" : "   ") + part;
    if (n.is_object() && n.contains("before") && n.contains("after") && n["before"].contains("fileBytes") &&
        n["after"].contains("fileBytes")) {
        line += std::format("   File {} -> {}", bytes_text(n["before"]["fileBytes"].get<double>()),
                            bytes_text(n["after"]["fileBytes"].get<double>()));
        if (n.contains("differences") && n["differences"].is_object() &&
            n["differences"].contains("bytesSavedPercent") && n["differences"]["bytesSavedPercent"].is_number()) {
            const double pct = n["differences"]["bytesSavedPercent"].get<double>();
            line += std::format(" ({:.1f}% {})", std::fabs(pct), pct >= 0 ? "smaller" : "larger");
        } else if (c.sides() && (c.sides()->before.kind == ModelSideKind::Document ||
                                 c.sides()->after.kind == ModelSideKind::Document)) {
            line +=
                " (a model document is a recipe: no size saving)";  // the numbers give null, not a percentage of a recipe
        }
    }
    ImGui::TextColored(kInfo, "%s", line.c_str());
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip(
            "The numbers assets.compare_models returns. A file size is the named file alone: a .gltf's .bin and "
            "textures are not counted, and a *.model.json is the size of the document, not of the model it makes.");

    // Two panes of the same size, so the camera has the same scale on both whatever the window's shape.
    const ImVec2 avail = ImGui::GetContentRegionAvail();
    const float label = ImGui::GetTextLineHeightWithSpacing() * 2.0f;
    const ModelerCompareLayout lay = modeler_compare_layout(avail.x, avail.y - label, ImGui::GetStyle().ItemSpacing.x);
    const int w = lay.width, h = lay.height;
    ImVec2 origin[2];
    bool hovered[2] = {false, false};
    bool dragging = false;
    for (int i = 0; i < 2; ++i) {
        if (i == 1 && !lay.stacked) ImGui::SameLine();
        ImGui::BeginGroup();
        ImGui::TextDisabled("%s: %s", i == 0 ? "Before" : "After", (i == 0 ? c.before_path() : c.after_path()).c_str());
        origin[i] = ImGui::GetCursorScreenPos();
        ImGui::PushID(i);
        ImGui::InvisibleButton("##pane", ImVec2(float(w), float(h)),
                               ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonRight);
        ImGui::PopID();
        at_track(i == 0 ? "cmp:view0" : "cmp:view1");
        hovered[i] = ImGui::IsItemHovered();
        if (ImGui::IsItemActive() && ImGui::IsMouseDragging(ImGuiMouseButton_Left, 0.0f)) {
            dragging = true;
            c.orbit(ImGui::GetIO().MouseDelta.x, ImGui::GetIO().MouseDelta.y);  // either picture moves the one camera
        }
        if (hovered[i] && ImGui::GetIO().MouseWheel != 0.0f) c.zoom_by(ImGui::GetIO().MouseWheel);
        ImGui::EndGroup();
    }
    u.paneDragging = dragging;

    // The pictures, made again only when something they show changed; both in the same frame, so they never disagree.
    const ModelCompareSides* sides = c.sides();
    const int supersample =
        (u.paneDragging || sides->before.mesh.triangle_count() > 60000 || sides->after.mesh.triangle_count() > 60000)
            ? 1
            : 2;
    for (int i = 0; i < 2; ++i) {
        std::uint64_t key = 1469598103934665603ULL;
        for (std::uint64_t v : {c.revision(), std::uint64_t(w) * 4096 + std::uint64_t(h), std::uint64_t(supersample)})
            key = (key ^ (v + 0x9e3779b97f4a7c15ULL + (key << 6) + (key >> 2))) * 0x100000001b3ULL;
        ModelerUi::Texture& tex = u.panePic[i];
        if (key != tex.key) {
            const Image pic = c.render(ModelerCompare::Side(i), w, h, supersample);
            ModelerUi::Texture t;
            if (!pic.empty() && ui::make_texture(pic.width, pic.height, pic.rgba.data(), t.image, t.view)) {
                if (tex.image || tex.view) u.graveyard.push_back({tex.image, tex.view, uiFrame_});
                t.w = pic.width;
                t.h = pic.height;
                t.key = key;
                tex = t;
                ++u.paneRenders[i];
                u.paneRevision[i] = c.revision();
                if (autotest_) u.paneHash[i] = hash_pixels(pic.rgba);  // only the autotest reads it
            }
        }
        u.paneX0[i] = origin[i].x;
        u.paneY0[i] = origin[i].y;
        if (tex.view)
            ImGui::GetWindowDrawList()->AddImage(ImTextureRef(ImTextureID(ui::texture_from_view(tex.view, true))),
                                                 origin[i], ImVec2(origin[i].x + float(w), origin[i].y + float(h)));
    }
    u.paneW = float(w);
    u.paneH = float(h);
    if (hovered[0] || hovered[1])
        ImGui::SetTooltip(
            "Drag to orbit and wheel to zoom: both pictures move together. The camera frames both models, so a "
            "model that shrank shows smaller.");
    ImGui::End();
}

}  // namespace fa::editor
