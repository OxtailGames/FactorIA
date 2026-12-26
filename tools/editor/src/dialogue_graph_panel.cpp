// The flow graph of the Dialogue panel and its "Play from this node" preview (docs/DIALOGUE.md, section 10; docs/editor/EDITOR_PANELS.md,
// "Dialogue panel"). The rules (links, boxes, the stable layout, the sidecar, the preview driver) are in dialogue_graph.h and
// dialogue_preview.h with no window; this file draws them.
//
// The graph is a second view of the SAME buffer: it is made again (dialogue_graph_sync) only when the buffer was parsed again, never per
// frame. A frame draws the boxes and links that touch the canvas and skips the rest (500 nodes cost a few hundred rectangle tests). A
// click on a box puts the text cursor on its node, a drag moves it and the place is saved in the sidecar
// `.factoria/dialogue-layout/<file>.json` (the editor's own state of the project: never in the `.dialogue` text, not an asset).
// The preview runs a DialogueRunner on the buffer in a World of its own: no game and no scene are involved.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "imgui_internal.h"
#include "imgui_stdlib.h"

namespace fa::editor {

namespace {

constexpr float kMinZoom = 0.15f, kMaxZoom = 2.5f;
constexpr float kStubW = 150.0f, kStubH = 24.0f,
                kStubGap = 70.0f;  // the "missing" box of a link whose node does not exist

float clampf(float v, float lo, float hi) { return std::max(lo, std::min(hi, v)); }

struct Colors {
    ImU32 box, title, border, text, textDim, link, linkLit, linkMissing, selected, visited, current, start, error,
        warning;
};

Colors make_colors() {
    Colors c;
    const bool light = ImGui::GetStyle().Colors[ImGuiCol_WindowBg].x > 0.6f;
    c.box = ImGui::GetColorU32(ImGuiCol_FrameBg);
    c.title = ImGui::GetColorU32(ImGuiCol_FrameBgHovered);
    c.border = ImGui::GetColorU32(ImGuiCol_Border, 1.0f);
    c.text = ImGui::GetColorU32(ImGuiCol_Text);
    c.textDim = ImGui::GetColorU32(ImGuiCol_TextDisabled);
    c.link = light ? IM_COL32(90, 100, 120, 255) : IM_COL32(150, 165, 190, 255);
    c.linkLit = IM_COL32(255, 170, 60, 255);
    c.linkMissing = IM_COL32(235, 80, 70, 255);
    c.selected = IM_COL32(255, 205, 90, 255);
    c.visited = IM_COL32(80, 200, 160, 255);
    c.current = IM_COL32(255, 150, 40, 255);
    c.start = IM_COL32(110, 205, 120, 255);
    c.error = IM_COL32(235, 80, 70, 255);
    c.warning = IM_COL32(235, 180, 60, 255);
    return c;
}

ImVec2 bezier_mid(ImVec2 a, ImVec2 b, ImVec2 c, ImVec2 d) {
    return ImVec2((a.x + 3 * b.x + 3 * c.x + d.x) * 0.125f, (a.y + 3 * b.y + 3 * c.y + d.y) * 0.125f);
}

void add_text(ImDrawList* dl, float size, ImVec2 pos, ImU32 col, const std::string& text) {
    dl->AddText(ImGui::GetFont(), size, pos, col, text.c_str(), text.c_str() + text.size());
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------- sync --
void Editor::dialogue_graph_sync() {
    DialogueUi& u = dialogue_;
    DialogueGraphUi& g = u.graph;
    DialogueModel& m = u.model;
    if (!m.is_open()) return;
    if (g.synced && g.syncedPath == m.path() && g.syncedRevision == m.parsed_revision()) return;
    const DialogueDoc& doc = m.doc();
    if (!g.synced ||
        g.syncedPath != m.path()) {  // a document the graph has not seen: its dragged places come from the sidecar
        g.layout.clear();
        const std::string side = dialogue_layout_path(m.path());
        if (fs::exists(side)) {
            auto text = fs::read_text(side);
            Json json = text.ok() ? parse_json_lenient(*text) : Json(Json::value_t::discarded);
            auto pins = json.is_discarded()
                            ? Result<std::map<std::string, DialoguePoint>>(
                                  make_error(side + " is not valid JSON.", "Delete it: the boxes are laid out again."))
                            : dialogue_layout_from_json(json);
            if (pins.ok())
                g.layout.set_pins(*pins);
            else
                u.note = "Ignored the saved box places: " + side + ": " + pins.error().message;
        }
    }
    g.links = dialogue_links(doc);
    const std::size_t n = doc.nodes.size();
    g.outCount.assign(n, 0);
    g.linkOrdinal.assign(g.links.size(), 0);
    for (std::size_t i = 0; i < g.links.size(); ++i) g.linkOrdinal[i] = g.outCount[std::size_t(g.links[i].from)]++;
    g.layout.update(doc, g.links);
    g.summaries.clear();
    g.errors.assign(n, 0);
    g.warnings.assign(n, 0);
    g.startNode = -1;
    const std::string start = doc.start_node();
    for (std::size_t i = 0; i < n; ++i) {
        g.summaries.push_back(dialogue_node_summary(doc.nodes[i]));
        m.node_counts(i, &g.errors[i], &g.warnings[i]);
        if (g.startNode < 0 && doc.nodes[i].name == start) g.startNode = int(i);
    }
    g.synced = true;
    g.syncedPath = m.path();
    g.syncedRevision = m.parsed_revision();
    if (g.layout.take_pins_changed()) dialogue_graph_save_pins();  // a renamed node took its pin along
}

void Editor::dialogue_graph_save_pins() {
    DialogueUi& u = dialogue_;
    const std::string path = u.model.path();
    const std::string side = dialogue_layout_path(path);
    const std::map<std::string, DialoguePoint> pins = u.graph.layout.pins();
    if (pins.empty() && !fs::exists(side)) return;  // nothing to remember and nothing to forget
    const Json json = dialogue_layout_to_json(path, pins);
    const Result<void> r = fs::write_text(side, json.dump(2) + "\n");
    if (!r.ok()) u.error = "Could not save the box places to " + side + ": " + r.error().message;
}

void Editor::dialogue_select_node(int node) {
    DialogueUi& u = dialogue_;
    const std::vector<DialogueNode>& nodes = u.model.doc().nodes;
    if (node < 0 || std::size_t(node) >= nodes.size()) return;
    const int line = nodes[std::size_t(node)].line;
    u.cursorLine = line;  // the text field may not be drawn (Graph): the cursor is known here already
    u.cursorColumn = 1;
    u.selFirstLine = u.selLastLine = line;
    dialogue_jump(line, 1);
}

void Editor::dialogue_play(const std::string& node) {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    if (!engine_ || !m.is_open()) return;
    m.flush();  // the buffer as it is now, parsed now: not the file and not an older parse
    if (!u.preview) u.preview = std::make_unique<DialoguePreview>();
    u.preview->load(m.doc(), m.path());
    u.previewTextRevision = m.revision();
    u.previewOpen = true;
    u.previewSeen = ~std::uint64_t(0);
    u.preview->start(node);
    if (m.errors() > 0)
        u.note = std::format("Playing a text with {} error{}: the preview plays what the parser understood.",
                             m.errors(), m.errors() == 1 ? "" : "s");
}

// ------------------------------------------------------------------------------------------------------------ graph --
void Editor::draw_dialogue_graph(ImVec2 size) {
    DialogueUi& u = dialogue_;
    DialogueGraphUi& g = u.graph;
    DialogueModel& m = u.model;
    DialogueLayout& lay = g.layout;
    const std::vector<DialogueNode>& nodes = m.doc().nodes;
    const int n = std::min(lay.node_count(), int(nodes.size()));
    const bool playing = u.previewOpen && u.preview;

    ImGui::BeginChild("##dlggraph", size, ImGuiChildFlags_Borders,
                      ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse);
    // ---- the row above the canvas
    bool fitAll = ImGui::Button("Fit");
    at_track("dlg:graph:fit");
    ImGui::SetItemTooltip("Zoom to show every box");
    ImGui::SameLine();
    const bool hasPins = lay.has_pins();
    ImGui::BeginDisabled(!hasPins);
    if (ImGui::Button("Auto layout")) ImGui::OpenPopup("Reset the box places?");
    ImGui::EndDisabled();
    at_track("dlg:graph:autolayout", hasPins);
    ImGui::SetItemTooltip("Forget the places you dragged and lay every box out again (asks first)");
    ImGui::SetNextWindowPos(ImGui::GetMainViewport()->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    if (ImGui::BeginPopupModal("Reset the box places?", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        ImGui::Text("Forget the %d place%s you set by dragging and lay every box out again?", int(lay.pin_count()),
                    lay.pin_count() == 1 ? "" : "s");
        if (ImGui::Button("Reset")) {
            lay.clear();
            lay.update(m.doc(), g.links);
            dialogue_graph_save_pins();
            g.fitRequested = true;
            ImGui::CloseCurrentPopup();
        }
        at_track("dlg:graph:reset");
        ImGui::SameLine();
        if (ImGui::Button("Cancel")) ImGui::CloseCurrentPopup();
        ImGui::EndPopup();
    }
    ImGui::SameLine();
    ImGui::TextDisabled("%d node%s, %d%%", n, n == 1 ? "" : "s", int(std::lround(g.zoom * 100.0f)));
    ImGui::SameLine();
    int missing = 0;
    for (const DialogueLink& l : g.links) missing += l.dangling ? 1 : 0;
    if (missing > 0) {
        ImGui::TextColored(ImGui::ColorConvertU32ToFloat4(IM_COL32(235, 80, 70, 255)), "%d missing target%s", missing,
                           missing == 1 ? "" : "s");
        ImGui::SameLine();
    }
    ImGui::TextDisabled("wheel zooms, drag the background to pan");

    // ---- the canvas
    const ImVec2 p0 = ImGui::GetCursorScreenPos();
    ImVec2 csz = ImGui::GetContentRegionAvail();
    csz.x = std::max(csz.x, 60.0f);
    csz.y = std::max(csz.y, 60.0f);
    const ImVec2 p1(p0.x + csz.x, p0.y + csz.y);
    ImGui::InvisibleButton("##dlgcanvas", csz,
                           ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonRight |
                               ImGuiButtonFlags_MouseButtonMiddle);
    at_track("dlg:graph");
    const bool hovered = ImGui::IsItemHovered();
    ImGuiIO& io = ImGui::GetIO();
    g.canvasMinX = p0.x;
    g.canvasMinY = p0.y;
    g.canvasMaxX = p1.x;
    g.canvasMaxY = p1.y;

    // the first view of a document, and "Fit"
    if (!g.viewSet || g.fitRequested || fitAll) {
        const bool all = fitAll || g.fitRequested;
        float x0, y0, x1, y1;
        lay.bounds(&x0, &y0, &x1, &y1);
        const float w = std::max(1.0f, x1 - x0 + 80.0f), h = std::max(1.0f, y1 - y0 + 80.0f);
        const float fit = std::min(csz.x / w, csz.y / h);
        if (all || fit >= 0.5f) {
            g.zoom = clampf(std::min(fit, 1.0f), kMinZoom, kMaxZoom);
            g.panX = (csz.x - (x1 - x0) * g.zoom) * 0.5f - x0 * g.zoom;
            g.panY = (csz.y - (y1 - y0) * g.zoom) * 0.5f - y0 * g.zoom;
        } else {  // too many boxes to read when all are shown: start at the start node
            g.zoom = 0.8f;
            DialoguePoint s{0, 0};
            if (g.startNode >= 0 && g.startNode < n) s = lay.position(g.startNode);
            g.panX = 40.0f - s.x * g.zoom;
            g.panY = 40.0f - s.y * g.zoom;
        }
        g.viewSet = true;
        g.fitRequested = false;
    }
    auto to_screen = [&](float wx, float wy) {
        return ImVec2(p0.x + g.panX + wx * g.zoom, p0.y + g.panY + wy * g.zoom);
    };
    auto to_world = [&](ImVec2 s) {
        return DialoguePoint{(s.x - p0.x - g.panX) / g.zoom, (s.y - p0.y - g.panY) / g.zoom};
    };

    // zoom with the wheel around the mouse
    if (hovered && io.MouseWheel != 0.0f) {
        const DialoguePoint before = to_world(io.MousePos);
        g.zoom = clampf(g.zoom * std::pow(1.1f, io.MouseWheel), kMinZoom, kMaxZoom);
        g.panX = io.MousePos.x - p0.x - before.x * g.zoom;
        g.panY = io.MousePos.y - p0.y - before.y * g.zoom;
    }
    // mouse: press on a box (drag moves it, a click selects it) or on the background (drag pans)
    if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
        g.pressNode = lay.node_at(to_world(io.MousePos));
        if (g.pressNode < 0) g.pressNode = -2;
        g.dragging = false;
        g.pressX = io.MousePos.x;
        g.pressY = io.MousePos.y;
        if (g.pressNode >= 0) {
            g.pressNodeX = lay.position(g.pressNode).x;
            g.pressNodeY = lay.position(g.pressNode).y;
        }
    }
    if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Right)) {
        g.menuNode = lay.node_at(to_world(io.MousePos));
        if (g.menuNode >= 0) ImGui::OpenPopup("##dlgboxmenu");
    }
    if (g.pressNode != -1 && ImGui::IsMouseDown(ImGuiMouseButton_Left)) {
        const float dx = io.MousePos.x - g.pressX, dy = io.MousePos.y - g.pressY;
        if (!g.dragging && dx * dx + dy * dy > 16.0f) g.dragging = true;
        if (g.dragging) {
            if (g.pressNode >= 0 && g.pressNode < n)
                lay.move(g.pressNode, DialoguePoint{g.pressNodeX + dx / g.zoom, g.pressNodeY + dy / g.zoom});
            else if (g.pressNode == -2) {
                g.panX += io.MouseDelta.x;
                g.panY += io.MouseDelta.y;
            }
        }
    }
    if (hovered && ImGui::IsMouseDragging(ImGuiMouseButton_Middle, 0.0f)) {
        g.panX += io.MouseDelta.x;
        g.panY += io.MouseDelta.y;
    }
    if (g.pressNode != -1 && ImGui::IsMouseReleased(ImGuiMouseButton_Left)) {
        if (g.pressNode >= 0 && g.pressNode < n && !g.dragging) dialogue_select_node(g.pressNode);
        if (lay.take_pins_changed()) dialogue_graph_save_pins();
        g.pressNode = -1;
        g.dragging = false;
    }

    // ---- draw
    const Colors col = make_colors();
    ImDrawList* dl = ImGui::GetWindowDrawList();
    dl->PushClipRect(p0, p1, true);
    dl->AddRectFilled(p0, p1, ImGui::GetColorU32(ImGuiCol_ChildBg, 1.0f));
    const float fs0 = ImGui::GetFontSize();
    const float fs = fs0 * g.zoom;
    const bool text = g.zoom >= 0.35f;
    const float bw = DialogueLayout::kBoxW, bh = DialogueLayout::kBoxH;
    DialoguePreview* pv = playing ? u.preview.get() : nullptr;
    auto name_of = [&](int i) -> const std::string& { return nodes[std::size_t(i)].name; };

    // links first, under the boxes
    for (std::size_t li = 0; li < g.links.size(); ++li) {
        const DialogueLink& l = g.links[li];
        if (l.from < 0 || l.from >= n) continue;
        const DialoguePoint a = lay.position(l.from);
        const int cnt = std::max(1, g.outCount[std::size_t(l.from)]);
        const float yOff =
            clampf(bh * 0.5f + (float(g.linkOrdinal[li]) - float(cnt - 1) * 0.5f) * 9.0f, 14.0f, bh - 14.0f);
        float ex, ey;
        if (l.dangling) {
            ex = a.x + bw + kStubGap;
            ey = a.y + 6.0f + float(g.linkOrdinal[li]) * (kStubH + 6.0f) + kStubH * 0.5f;
        } else if (l.to >= 0 && l.to < n) {
            const DialoguePoint b = lay.position(l.to);
            ex = b.x;
            ey = b.y + bh * 0.5f;
        } else {
            continue;
        }
        const ImVec2 s = to_screen(a.x + bw, a.y + yOff);
        const ImVec2 e = to_screen(ex, ey);
        const float off = std::max(50.0f, std::fabs(ex - (a.x + bw)) * 0.45f) * g.zoom;
        const float minX = std::min(s.x, e.x) - off, maxX = std::max(s.x, e.x) + off;
        const float minY = std::min(s.y, e.y) - 40.0f * g.zoom, maxY = std::max(s.y, e.y) + 40.0f * g.zoom;
        if (maxX < p0.x || minX > p1.x || maxY < p0.y || minY > p1.y) continue;  // culled
        const ImVec2 c1(s.x + off, s.y), c2(e.x - off, e.y);
        const bool walked = pv && !l.dangling && l.to >= 0 && pv->traversed(name_of(l.from), name_of(l.to));
        const ImU32 lc = l.dangling ? col.linkMissing : walked ? col.linkLit : col.link;
        dl->AddBezierCubic(s, c1, c2, e, lc, clampf((walked ? 3.0f : 1.6f) * g.zoom, 1.0f, 4.0f));
        const float as = clampf(7.0f * g.zoom, 4.0f, 12.0f);
        dl->AddTriangleFilled(ImVec2(e.x, e.y), ImVec2(e.x - as, e.y - as * 0.5f), ImVec2(e.x - as, e.y + as * 0.5f),
                              lc);
        if (l.dangling) {  // the stub the link points at
            const ImVec2 sa = to_screen(ex, ey - kStubH * 0.5f), sb = to_screen(ex + kStubW, ey + kStubH * 0.5f);
            dl->AddRectFilled(sa, sb, IM_COL32(120, 30, 30, 90), 4.0f * g.zoom);
            dl->AddRect(sa, sb, col.linkMissing, 4.0f * g.zoom, 0, 1.5f);
            if (text) {
                dl->PushClipRect(sa, sb, true);
                add_text(dl, fs, ImVec2(sa.x + 5.0f * g.zoom, sa.y + (sb.y - sa.y - fs) * 0.5f), col.linkMissing,
                         "missing: " + dialogue_clip(l.target, 14));
                dl->PopClipRect();
            }
        }
        if (g.zoom >= 0.5f && !l.label.empty()) {  // the choice text or the condition, on the link
            const std::string label = dialogue_clip(l.label, 26);
            const ImVec2 mid = bezier_mid(s, c1, c2, e);
            const ImVec2 ts = ImGui::GetFont()->CalcTextSizeA(fs, 10000.0f, 0.0f, label.c_str());
            dl->AddRectFilled(ImVec2(mid.x - 3.0f, mid.y - ts.y * 0.5f - 1.0f),
                              ImVec2(mid.x + ts.x + 3.0f, mid.y + ts.y * 0.5f + 1.0f),
                              ImGui::GetColorU32(ImGuiCol_ChildBg, 0.85f), 3.0f);
            add_text(dl, fs, ImVec2(mid.x, mid.y - ts.y * 0.5f), l.dangling ? col.linkMissing : col.textDim, label);
        }
    }

    // the boxes
    g.drawnBoxes = 0;
    const float pad = 6.0f * g.zoom;
    const float titleH = fs0 * 1.7f * g.zoom;
    const float lineH = fs0 * 1.15f * g.zoom;
    for (int i = 0; i < n; ++i) {
        const DialoguePoint wp = lay.position(i);
        const ImVec2 a = to_screen(wp.x, wp.y), b = to_screen(wp.x + bw, wp.y + bh);
        if (b.x < p0.x || a.x > p1.x || b.y < p0.y || a.y > p1.y) continue;  // culled
        ++g.drawnBoxes;
        const DialogueNode& node = nodes[std::size_t(i)];
        const DialogueNodeSummary& sum = g.summaries[std::size_t(i)];
        const bool lit = node.line <= u.selLastLine && std::max(node.line, node.endLine) >= u.selFirstLine;
        const bool seen = pv && pv->visited(node.name);
        const bool here = pv && pv->running() && pv->node() == node.name;
        const float round = 5.0f * g.zoom;
        dl->AddRectFilled(a, b, col.box, round);
        dl->AddRectFilled(a, ImVec2(b.x, a.y + titleH), col.title, round, ImDrawFlags_RoundCornersTop);
        if (at_recording()) at_track_at("dlg:box:" + node.name, Vec2{(a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f});
        dl->PushClipRect(a, b, true);
        const bool isStart = i == g.startNode;
        if (text) {
            float right = b.x - pad;
            const int errs = g.errors[std::size_t(i)], warns = g.warnings[std::size_t(i)];
            if (errs > 0 || warns > 0) {  // the badge of the worst issue, with its count
                const std::string badge = std::to_string(errs > 0 ? errs : warns);
                const float r = titleH * 0.36f;
                const ImVec2 c(right - r, a.y + titleH * 0.5f);
                dl->AddCircleFilled(c, r, errs > 0 ? col.error : col.warning);
                const ImVec2 ts = ImGui::GetFont()->CalcTextSizeA(fs * 0.9f, 1000.0f, 0.0f, badge.c_str());
                add_text(dl, fs * 0.9f, ImVec2(c.x - ts.x * 0.5f, c.y - ts.y * 0.5f), IM_COL32(20, 20, 20, 255), badge);
                right -= r * 2.0f + pad;
            }
            if (isStart) {
                const ImVec2 ts = ImGui::GetFont()->CalcTextSizeA(fs * 0.85f, 1000.0f, 0.0f, "START");
                add_text(dl, fs * 0.85f, ImVec2(right - ts.x, a.y + (titleH - ts.y) * 0.5f), col.start, "START");
                right -= ts.x + pad;
            }
            dl->PushClipRect(a, ImVec2(std::max(a.x + 4.0f, right), b.y), true);
            add_text(dl, fs, ImVec2(a.x + pad, a.y + (titleH - fs) * 0.5f), col.text, node.name);
            dl->PopClipRect();
            if (g.zoom >= 0.5f) {
                float y = a.y + titleH + pad * 0.6f;
                for (const std::string& line : sum.preview) {
                    add_text(dl, fs, ImVec2(a.x + pad, y), col.textDim, line);
                    y += lineH;
                }
                std::string foot = std::format("{} line{}, {} choice{}", sum.lines, sum.lines == 1 ? "" : "s",
                                               sum.choices, sum.choices == 1 ? "" : "s");
                if (sum.ends) foot += ", ends";
                add_text(dl, fs * 0.9f, ImVec2(a.x + pad, b.y - lineH - pad * 0.4f), col.textDim, foot);
            }
        }
        dl->PopClipRect();
        if (isStart) {  // a short arrow into the start node
            const ImVec2 t(a.x, a.y + titleH * 0.5f);
            dl->AddLine(ImVec2(t.x - 22.0f * g.zoom, t.y), t, col.start, 2.0f);
            dl->AddTriangleFilled(t, ImVec2(t.x - 7.0f * g.zoom, t.y - 4.0f * g.zoom),
                                  ImVec2(t.x - 7.0f * g.zoom, t.y + 4.0f * g.zoom), col.start);
        }
        if (here)
            dl->AddRect(a, b, col.current, round, 0, 3.5f);
        else if (lit)
            dl->AddRect(a, b, col.selected, round, 0, 2.5f);
        else if (seen)
            dl->AddRect(a, b, col.visited, round, 0, 2.5f);
        else
            dl->AddRect(a, b, col.border, round, 0, 1.0f);
        if (lay.pinned(i)) dl->AddCircleFilled(ImVec2(b.x - 5.0f, b.y - 5.0f), 2.5f, col.textDim);  // a place you set
    }
    dl->PopClipRect();

    // ---- hover tip and the menu of a box
    if (hovered && !g.dragging) {
        const int hit = lay.node_at(to_world(io.MousePos));
        if (hit >= 0 && hit < n && ImGui::BeginItemTooltip()) {
            const DialogueNode& node = nodes[std::size_t(hit)];
            ImGui::Text("%s: line %d to %d", node.name.c_str(), node.line, std::max(node.line, node.endLine));
            ImGui::TextDisabled("Click: cursor to this node. Drag: move it. Right click: play from here.");
            ImGui::EndTooltip();
        }
    }
    if (ImGui::BeginPopup("##dlgboxmenu")) {
        if (g.menuNode >= 0 && g.menuNode < n) {
            const std::string name = nodes[std::size_t(g.menuNode)].name;
            ImGui::TextDisabled("%s", name.c_str());
            if (ImGui::MenuItem("Play from this node")) dialogue_play(name);
            at_track("dlg:menu:play");
            if (ImGui::MenuItem("Go to its text")) dialogue_select_node(g.menuNode);
            at_track("dlg:menu:goto");
            if (ImGui::MenuItem("Reset its place", nullptr, false, lay.pinned(g.menuNode))) {
                lay.unpin(g.menuNode);
                lay.update(m.doc(), g.links);
                dialogue_graph_save_pins();
            }
            at_track("dlg:menu:unpin");
        }
        ImGui::EndPopup();
    }
    ImGui::EndChild();
}

// ---------------------------------------------------------------------------------------------------------- preview --
void Editor::draw_dialogue_preview(ImVec2 size) {
    DialogueUi& u = dialogue_;
    DialogueModel& m = u.model;
    if (!u.preview) return;
    DialoguePreview& pv = *u.preview;
    ImGui::BeginChild("##dlgpreview", size, ImGuiChildFlags_Borders);
    // ---- the header: where it started, where it is, and the buttons that act on the whole conversation
    ImGui::TextUnformatted("Preview");
    ImGui::SameLine();
    const char* state = pv.state() == DialoguePreview::State::Line      ? "a line"
                        : pv.state() == DialoguePreview::State::Choices ? "choices"
                        : pv.state() == DialoguePreview::State::Ended   ? "ended"
                                                                        : "not started";
    ImGui::TextDisabled("from %s, at %s (%s)", pv.started_at().empty() ? "the start node" : pv.started_at().c_str(),
                        pv.node().empty() ? "-" : pv.node().c_str(), state);
    ImGui::SameLine();
    if (ImGui::Button("Restart")) dialogue_play(pv.started_at());
    at_track("dlg:pv:restart");
    ImGui::SetItemTooltip("Begin again from the same node with the text as it is now and the first values below");
    ImGui::SameLine();
    ImGui::BeginDisabled(!pv.running());
    if (ImGui::Button("Stop")) pv.stop();
    ImGui::EndDisabled();
    at_track("dlg:pv:stop", pv.running());
    ImGui::SetItemTooltip("End the conversation where it is");
    ImGui::SameLine();
    if (ImGui::Button("Close")) {
        pv.stop();
        u.previewOpen = false;
    }
    at_track("dlg:pv:close");
    ImGui::SetItemTooltip("Close the preview (the first values you typed are kept until you open another file)");
    if (m.revision() != u.previewTextRevision) {
        ImGui::SameLine();
        ImGui::TextDisabled("The text changed since this started: Restart plays the new text.");
    }
    if (!pv.error().empty() && pv.transcript().empty())
        ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", pv.error().c_str());

    const ImVec2 avail = ImGui::GetContentRegionAvail();
    const float varsW = std::clamp(avail.x * 0.34f, 180.0f, 380.0f);
    const float logW = std::max(120.0f, avail.x - varsW - ImGui::GetStyle().ItemSpacing.x);

    // ---- what was said, then what can be done now
    ImGui::BeginChild("##pvlog", ImVec2(logW, avail.y), ImGuiChildFlags_None);
    ImGui::PushTextWrapPos(0.0f);
    for (const DialoguePreview::Entry& e : pv.transcript()) {
        switch (e.kind) {
            case DialoguePreview::Entry::Kind::Line:
                if (!e.speaker.empty()) {
                    ImGui::TextColored(ImVec4(0.45f, 0.78f, 1.0f, 1), "%s:", e.speaker.c_str());
                    ImGui::SameLine();
                }
                ImGui::TextUnformatted(e.text.c_str());
                if (!e.tags.empty()) {
                    ImGui::SameLine();
                    ImGui::TextDisabled("%s", e.tags.c_str());
                }
                break;
            case DialoguePreview::Entry::Kind::Chosen:
                ImGui::TextColored(ImVec4(0.96f, 0.72f, 0.31f, 1), "> %s", e.text.c_str());
                break;
            case DialoguePreview::Entry::Kind::Call: ImGui::TextDisabled("call %s", e.text.c_str()); break;
            case DialoguePreview::Entry::Kind::Ended: ImGui::TextDisabled("-- %s --", e.text.c_str()); break;
            case DialoguePreview::Entry::Kind::Error:
                ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", e.text.c_str());
                if (e.line > 0) {
                    ImGui::PushID(&e);
                    if (ImGui::SmallButton(std::format("Go to line {}", e.line).c_str())) {
                        const int line = std::min(e.line, std::max(1, m.line_count()));
                        dialogue_jump(line, dialogue_error_column(e.text, m.line_view(line - 1)));
                    }
                    at_track("dlg:pv:goto");
                    ImGui::SetItemTooltip(
                        "Put the text cursor on the line the runner names (the text may have changed since)");
                    ImGui::PopID();
                }
                break;
        }
    }
    ImGui::PopTextWrapPos();
    if (pv.state() == DialoguePreview::State::Line) {
        if (ImGui::Button("Continue")) pv.advance();
        at_track("dlg:pv:continue");
    } else if (pv.state() == DialoguePreview::State::Choices) {
        const std::vector<DialoguePreview::Choice> choices = pv.choices();  // choosing replaces the list
        for (const DialoguePreview::Choice& c : choices) {
            std::string label = c.text;
            if (!c.tags.empty()) label += "  " + c.tags;
            if (!c.enabled) label += c.reason.empty() ? "  (not available)" : "  (" + c.reason + ")";
            ImGui::BeginDisabled(!c.enabled);
            if (ImGui::Button((label + "##choice" + std::to_string(c.index)).c_str())) pv.choose(c.index);
            ImGui::EndDisabled();
            at_track("dlg:pv:choice:" + std::to_string(c.index), c.enabled);
        }
    }
    if (pv.pushed() != u.previewSeen) {
        ImGui::SetScrollHereY(1.0f);
        u.previewSeen = pv.pushed();
    }
    ImGui::EndChild();
    ImGui::SameLine();

    // ---- the variables: first values before Play (while nothing runs), the live values while it does
    ImGui::BeginChild("##pvvars", ImVec2(varsW, avail.y), ImGuiChildFlags_Borders);
    const std::vector<DialoguePreview::Var> vars = pv.variables();  // editing replaces the list
    if (vars.empty()) {
        ImGui::TextDisabled("This dialogue declares no variables (@var name = value).");
    } else {
        ImGui::TextDisabled(pv.running() ? "Variables (live: edits change them now)"
                                         : "Variables (first values of the next start)");
        if (ImGui::BeginTable("##pvvartable", 2, ImGuiTableFlags_RowBg | ImGuiTableFlags_SizingStretchProp)) {
            ImGui::TableSetupColumn("name", ImGuiTableColumnFlags_WidthStretch, 0.4f);
            ImGui::TableSetupColumn("value", ImGuiTableColumnFlags_WidthStretch, 0.6f);
            for (const DialoguePreview::Var& v : vars) {
                ImGui::TableNextRow();
                ImGui::TableNextColumn();
                ImGui::AlignTextToFramePadding();
                if (v.changed && pv.running())
                    ImGui::TextColored(ImVec4(1.0f, 0.67f, 0.24f, 1), "%s", v.name.c_str());
                else
                    ImGui::TextUnformatted(v.name.c_str());
                if (ImGui::BeginItemTooltip()) {
                    ImGui::Text("%s variable", expr_kind_name(v.kind));
                    ImGui::EndTooltip();
                }
                ImGui::TableNextColumn();
                ImGui::PushID(v.name.c_str());
                ImGui::SetNextItemWidth(-1.0f);
                const ImGuiInputTextFlags flags =
                    ImGuiInputTextFlags_EnterReturnsTrue | ImGuiInputTextFlags_AutoSelectAll;
                if (v.kind == ExprValue::Kind::Number) {
                    double d = v.value.is_number() ? v.value.get<double>() : 0.0;
                    if (ImGui::InputDouble("##value", &d, 0.0, 0.0, "%.15g", flags)) pv.set_variable(v.name, d);
                } else if (v.kind == ExprValue::Kind::Bool) {
                    bool b = v.value.is_boolean() && v.value.get<bool>();
                    if (ImGui::Checkbox("##value", &b)) pv.set_variable(v.name, b);
                } else {
                    std::string& buf = u.varEdit[v.name];
                    if (ImGui::GetActiveID() != ImGui::GetID("##value"))
                        buf = v.value.is_string() ? v.value.get<std::string>() : std::string();
                    if (ImGui::InputText("##value", &buf, flags)) pv.set_variable(v.name, buf);
                }
                at_track("dlg:pv:var:" + v.name);
                ImGui::PopID();
            }
            ImGui::EndTable();
        }
    }
    if (!pv.error().empty() && !pv.transcript().empty() &&
        pv.transcript().back().kind != DialoguePreview::Entry::Kind::Error)
        ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", pv.error().c_str());
    ImGui::EndChild();
    ImGui::EndChild();
}

}  // namespace fa::editor
