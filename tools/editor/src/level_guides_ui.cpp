// The character guides of the Level tool and the Check button (M113, package 2c). The pure maths is level_guides.h and the surface under
// the mouse is surface_pick.h; this file is what the editor does with them: the body read from the scene, the overlay drawn over the
// viewport, the Level panel's "Character guides" and "Check" sections, and the background run of fa::level_check.
//
// The guides cast their rays at the BUILT cells of the level (the meshes the viewport shows), in world space, so they see what the
// player will touch: a ceiling made by a subtract brush is a ceiling here too.
#include <algorithm>
#include <cmath>
#include <cstdio>

#include "brush_view.h"
#include "editor_internal.h"
#include "level_guides.h"
#include "surface_pick.h"
#include "fa/platform/app.h"

namespace fa::editor {

namespace {

constexpr std::size_t kMaxSegments = 20000;      // line segments of the overlay in one frame
constexpr std::size_t kMaxFindingsDrawn = 400;   // findings the viewport draws (the panel lists kMaxFindingsListed)
constexpr std::size_t kMaxFindingsListed = 200;  // rows of the findings list
constexpr float kMaxEdgeSearch = 12.0f;          // metres the jump arc looks for the end of the floor

Vec3 unit3(Vec3 v, Vec3 fallback) {
    const float l = length(v);
    return l > 1.0e-9f ? v * (1.0f / l) : fallback;
}

std::string fmt(const char* format, double a, double b = 0.0, double c = 0.0) {
    char buf[160];
    std::snprintf(buf, sizeof buf, format, a, b, c);
    return buf;
}

const char* source_word(const LevelBody& body, LevelBodySource s) {
    switch (s) {
        case LevelBodySource::Document: return "document";
        case LevelBodySource::GuideEntity: return body.guideEntity.empty() ? "guide entity" : body.guideEntity.c_str();
        case LevelBodySource::FirstCharacter: return "first character";
        case LevelBodySource::Default: return "default";
    }
    return "default";
}

LevelCharacterBody character_body(World& w, Entity e, const CharacterController3D& cc) {
    LevelCharacterBody b;
    b.entity = w.info(e).name;
    Vec3 scale{1, 1, 1};
    if (const Transform* t = w.get<Transform>(e)) scale = t->scale;
    const float sy = std::max(1.0e-4f, std::fabs(scale.y));
    const float sr = std::max(1.0e-4f, std::max(std::fabs(scale.x), std::fabs(scale.z)));
    b.height = cc.height * sy;
    b.radius = cc.radius * sr;
    b.stepHeight = cc.stepOffset * sy;
    b.slopeLimit = cc.slopeLimit;
    return b;
}

ImU32 severity_colour(const std::string& severity, int alpha) {
    if (severity == "error") return IM_COL32(255, 95, 85, alpha);
    if (severity == "warning") return IM_COL32(255, 190, 70, alpha);
    return IM_COL32(120, 190, 255, alpha);
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------- the body --
Entity Editor::level_geometry_entity() {
    Entity found = kNullEntity;
    if (level_.openPath.empty()) return found;
    const std::string doc =
        level_normal_path(level_.openPath);  // "levels\\a.level.json" and "./levels/a.level.json" name one file
    world().each<LevelGeometry>([&](Entity e, LevelGeometry& lg) {
        if (found.is_null() && level_normal_path(lg.document) == doc) found = e;
    });
    return found;
}

LevelBody Editor::level_body() {
    std::optional<LevelCharacterBody> guide, first;
    const Entity lg = level_geometry_entity();
    if (!lg.is_null())
        if (const LevelGeometry* g = world().get<LevelGeometry>(lg))
            if (!g->guideEntity.is_null() && world().alive(g->guideEntity))
                if (const CharacterController3D* cc = world().get<CharacterController3D>(g->guideEntity))
                    guide = character_body(world(), g->guideEntity, *cc);
    world().each<CharacterController3D>([&](Entity e, CharacterController3D& cc) {
        if (!first) first = character_body(world(), e, cc);
    });
    const LevelDoc none;
    return level_guide_body(level_.doc ? *level_.doc : none, guide, first);
}

// ----------------------------------------------------------------------------------------------------------------- check --
bool Editor::level_check_running() const {
    const LevelCheckJob* job = level_.checkJob.get();
    return job && !job->done.load(std::memory_order_acquire);
}

bool Editor::level_check_stale() const {
    const LevelCheckJob* job = level_.checkJob.get();
    return job && (job->docVersion != level_.docVersion || job->path != level_.openPath);
}

void Editor::level_check_start() {
    LevelUi& u = level_;
    if (!u.doc || level_check_running()) return;
    auto job = std::make_shared<LevelCheckJob>();
    job->doc = u.doc;
    job->body = level_body();
    job->options = level_check_options_for(job->body);
    job->path = u.openPath;
    job->docVersion = u.docVersion;
    LevelCheckJob* raw = job.get();
    try {
        raw->thread = std::thread([raw] {
            const AppWakeOnExit wake("level check");
            try {
                auto r = level_check(*raw->doc, raw->options);
                if (r.ok()) {
                    raw->report = std::move(r.value());
                    raw->ok = true;
                } else {
                    raw->error = r.error().to_string();
                }
            } catch (const std::exception& e) {
                raw->error = std::string("the check stopped: ") + e.what();
            } catch (...) {
                raw->error = "the check stopped";
            }
            raw->done.store(true, std::memory_order_release);
        });
    } catch (const std::exception& e) {
        notify(std::string("Could not start the check: ") + e.what(), 2);
        return;
    }
    u.checkJob = std::move(job);  // a finished earlier job ends here (its thread has ended)
    u.checkFocus = -1;
    u.checkNote.clear();
}

void Editor::level_focus_finding(int index) {
    LevelUi& u = level_;
    const LevelCheckJob* job = u.checkJob.get();
    if (!job || !job->done.load(std::memory_order_acquire) || !job->ok || !u.doc) return;
    if (index < 0 || std::size_t(index) >= job->report.findings.size()) return;
    if (level_check_stale()) {  // its brushes and spots belong to a document that is gone
        u.checkNote =
            "This result is out of date: the document changed since the check. Run Check level again, then Focus.";
        return;
    }
    const LevelFinding& f = job->report.findings[std::size_t(index)];
    u.checkFocus = index;
    u.checkShow = true;
    u.selected.clear();
    u.selectedGroup.clear();
    for (const std::string& id : f.brushes)
        if (level_brush_index(*u.doc, id) >= 0) u.selected.push_back(id);
    const Vec3 w = level_space_matrix().transform_point(f.position);
    u.checkNote = std::string(level_check_kind_name(f.kind)) + " at " +
                  fmt("%.2f, %.2f, %.2f", double(w.x), double(w.y), double(w.z)) + " (world). " +
                  (u.selected.empty() ? "No brush is named for it." : "Its brushes are selected.") +
                  " The viewport marks the spot; point the scene's camera at it to see it.";
}

// ---------------------------------------------------------------------------------------------------------------- panel --
void Editor::draw_level_guides_section(const LevelDoc& doc, const std::string& path) {
    LevelUi& u = level_;
    const ImVec4 warn(1.0f, 0.8f, 0.4f, 1);
    const LevelBody body = level_body();

    ImGui::SeparatorText("Character guides");
    // The body: where each number comes from, and a field that writes it into the document's `guides` (one Undo step).
    auto row = [&](const char* label, const char* which, float value, LevelBodySource from, bool optional,
                   const char* unit, const char* tip, float lo, float hi) {
        ImGui::PushID(which);
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted(label);
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) ImGui::SetTooltip("%s", tip);
        ImGui::SameLine(110.0f);
        float v = value;
        ImGui::SetNextItemWidth(90.0f);
        ImGui::InputFloat("##value", &v, 0.0f, 0.0f, "%.4g");
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip(
                "%s\nNow from %s. Typing a number writes it into the document's guides (%g to %g, a number outside "
                "is set to the nearest one).",
                tip, level_body_source_text(body, from).c_str(), double(lo), double(hi));
        if (ImGui::IsItemDeactivatedAfterEdit() && v != value) {
            if (!(v >= lo && v <= hi))
                notify(std::string(label) + " " + fmt("%.4g", double(v)) + " is outside " + fmt("%g", double(lo)) +
                           " to " + fmt("%g", double(hi)) + ": it was set to " +
                           fmt("%g", double(std::clamp(v, lo, hi))) + ".",
                       1);
            level_run_from("level.restore", level_replace_args(path, level_set_guide(doc, which, v)), doc);
        }
        ImGui::SameLine();
        ImGui::TextDisabled("%s  (%s)", unit, source_word(body, from));
        if (optional && from == LevelBodySource::Document) {
            ImGui::SameLine();
            if (ImGui::SmallButton("Clear"))
                level_run_from("level.restore", level_replace_args(path, level_set_guide(doc, which, std::nullopt)),
                               doc);
            if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                ImGui::SetTooltip("Take this number out of the document, so the scene's character gives it again.");
        }
        ImGui::PopID();
    };
    row("Height", "height", body.height, body.heightFrom, true, "m",
        "How tall the character is: the capsule must fit under a ceiling this far over the floor.", 0.01f, 100.0f);
    row("Radius", "radius", body.radius, body.radiusFrom, true, "m",
        "The capsule's radius: a gap narrower than twice this is too tight.", 0.01f, 50.0f);
    row("Step height", "stepHeight", body.stepHeight, body.stepHeightFrom, true, "m",
        "The highest step the character walks up.", 0.01f, 50.0f);
    row("Slope limit", "slopeLimit", body.slopeLimit, body.slopeLimitFrom, true, "deg",
        "The steepest slope the character stands on.", 0.1f, 89.0f);
    row("Jump height", "jumpHeight", body.jumpHeight, body.jumpHeightFrom, false, "m",
        "How high the character's jump peaks.", 0.0f, 20.0f);
    row("Reach", "reach", body.reach, body.reachFrom, false, "m", "How far one jump carries, on the level.", 0.0f,
        100.0f);
    ImGui::BeginDisabled(!doc.guides);
    if (ImGui::Button("Clear guides")) {
        LevelDoc copy = doc;
        copy.guides.reset();
        level_run_from("level.restore", level_replace_args(path, copy), doc);
    }
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("Remove the guides from the document: the body comes from the scene's CharacterController3D "
                          "again. One Undo step.");

    ImGui::Checkbox("Character capsule", &u.guideCapsule);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("Draw the character standing where the mouse points: green when it fits under the ceiling "
                          "there, red when it does not.");
    ImGui::Checkbox("Step height", &u.guideStep);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("Mark the height the character steps up, over the floor under the mouse.");
    ImGui::Checkbox("Jump arc", &u.guideJump);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("Draw a jump from the end of the floor under the mouse, away from the camera: green when it "
                          "lands on a floor.");
    ImGui::Checkbox("Reach", &u.guideReach);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("Draw a circle on the floor of the reach, around the point under the mouse.");
    ImGui::Checkbox("Slope", &u.guideSlope);
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip("Say how steep the surface under the mouse is, against the slope limit.");
    if (level_geometry_entity().is_null())
        ImGui::TextColored(warn, "No LevelGeometry entity shows this document: Add to scene to see the guides.");
    else
        ImGui::TextDisabled("Point the mouse at the level in the viewport.");
}

// The Check button and its findings (its own header in the panel: a result must not hide under the collapsed guides).
void Editor::draw_level_check_section() {
    LevelUi& u = level_;
    const ImVec4 warn(1.0f, 0.8f, 0.4f, 1), bad(1.0f, 0.55f, 0.45f, 1);
    const bool running = level_check_running();
    ImGui::BeginDisabled(running);
    if (ImGui::Button(running ? "Checking..." : "Check level")) level_check_start();
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
        ImGui::SetTooltip(
            "Run level.check on a copy of the document with the body above, in the background: leaks, thin walls and "
            "gaps, places the "
            "character cannot reach or fit.\nIf the document changes while it runs, the result is marked out of date.");
    const LevelCheckJob* job = u.checkJob.get();
    if (running) ImGui::TextDisabled("Checking the level...");
    if (job && !running) {
        if (!job->ok) {
            ImGui::TextColored(bad, "The check failed: %s", job->error.c_str());
        } else {
            const LevelCheckReport& rep = job->report;
            if (level_check_stale()) ImGui::TextColored(warn, "The document changed since this check: run it again.");
            ImGui::Text("%d errors, %d warnings, %d notes", int(rep.errors), int(rep.warnings), int(rep.infos));
            ImGui::TextDisabled(
                "Measured with height %s m, radius %s m, step %s m, slope %s deg, jump %s m, reach %s m.",
                fmt("%.3g", double(job->body.height)).c_str(), fmt("%.3g", double(job->body.radius)).c_str(),
                fmt("%.3g", double(job->body.stepHeight)).c_str(), fmt("%.3g", double(job->body.slopeLimit)).c_str(),
                fmt("%.3g", double(job->body.jumpHeight)).c_str(), fmt("%.3g", double(job->body.reach)).c_str());
            ImGui::Checkbox("Show in the viewport", &u.checkShow);
            if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                ImGui::SetTooltip("Outline each finding's bounds in the viewport (red errors, amber warnings, blue "
                                  "notes). Not drawn when the result is out of date.");
            if (!u.checkNote.empty()) ImGui::TextWrapped("%s", u.checkNote.c_str());
            if (rep.findings.empty()) ImGui::TextDisabled("Nothing found.");
            if (!rep.findings.empty() && ImGui::BeginChild("##levfindings", ImVec2(0, 200), ImGuiChildFlags_Borders)) {
                const std::size_t shown = std::min(rep.findings.size(), kMaxFindingsListed);
                for (std::size_t i = 0; i < shown; ++i) {
                    const LevelFinding& f = rep.findings[i];
                    ImGui::PushID(int(i));
                    ImGui::PushStyleColor(ImGuiCol_Text,
                                          ImGui::ColorConvertU32ToFloat4(severity_colour(f.severity, 255)));
                    ImGui::Text("%s %s", f.severity.c_str(), level_check_kind_name(f.kind));
                    ImGui::PopStyleColor();
                    fit_same_line("Focus");
                    const bool on = int(i) == u.checkFocus;
                    if (on) ImGui::PushStyleColor(ImGuiCol_Button, ImGui::GetStyleColorVec4(ImGuiCol_ButtonActive));
                    ImGui::BeginDisabled(level_check_stale());
                    if (ImGui::Button("Focus")) level_focus_finding(int(i));
                    ImGui::EndDisabled();
                    if (on) ImGui::PopStyleColor();
                    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
                        ImGui::SetTooltip("Select the brushes of this finding and mark its spot in the viewport. Not "
                                          "while the result is "
                                          "out of date: run Check level again.");
                    ImGui::TextWrapped("%s", f.message.c_str());
                    if (!f.hint.empty()) {
                        ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
                        ImGui::TextWrapped("%s", f.hint.c_str());
                        ImGui::PopStyleColor();
                    }
                    ImGui::Separator();
                    ImGui::PopID();
                }
                if (rep.findings.size() > shown)
                    ImGui::TextDisabled("%d more findings are not listed (the first %d are).",
                                        int(rep.findings.size() - shown), int(shown));
            }
            if (!rep.findings.empty()) ImGui::EndChild();
        }
    }
}

// --------------------------------------------------------------------------------------------------------------- overlay --
void Editor::level_guides_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    LevelUi& u = level_;
    if (!level_tool_available() || r.target_width() <= 0) return;
    const ViewMap map{&r, imgMin, size};
    const ImVec2 imgMax(imgMin.x + size.x, imgMin.y + size.y);
    std::size_t drawn = 0;
    auto project = [&](Vec3 w, ImVec2& out) {
        if (!r.view_in_front(w)) return false;
        out = map.to_screen(w);
        return true;
    };
    auto line = [&](Vec3 a, Vec3 b, ImU32 col, float thickness) {
        if (drawn >= kMaxSegments) return;
        ImVec2 pa, pb;
        if (!project(a, pa) || !project(b, pb)) return;
        dl->AddLine(pa, pb, col, thickness);
        ++drawn;
    };
    auto ring = [&](Vec3 centre, float radius, ImU32 col, float thickness) {
        const int n = 48;
        for (int i = 0; i < n; ++i) {
            const float a0 = 6.2831853f * float(i) / float(n), a1 = 6.2831853f * float(i + 1) / float(n);
            line(centre + Vec3{radius * std::cos(a0), 0, radius * std::sin(a0)},
                 centre + Vec3{radius * std::cos(a1), 0, radius * std::sin(a1)}, col, thickness);
        }
    };
    dl->PushClipRect(imgMin, imgMax, true);

    // ---- the findings of the last Check
    const LevelCheckJob* job = u.checkJob.get();
    if (u.checkShow && job && job->done.load(std::memory_order_acquire) && job->ok && !level_check_stale()) {
        const Mat4 wm = level_space_matrix();
        const std::vector<LevelFinding>& findings = job->report.findings;
        for (std::size_t i = 0; i < findings.size() && i < kMaxFindingsDrawn; ++i) {
            const LevelFinding& f = findings[i];
            const bool focused = int(i) == u.checkFocus;
            const ImU32 col = severity_colour(f.severity, focused ? 255 : 190);
            const float thick = focused ? 3.0f : 1.5f;
            const bool box =
                f.bmax.x - f.bmin.x > 1.0e-4f || f.bmax.y - f.bmin.y > 1.0e-4f || f.bmax.z - f.bmin.z > 1.0e-4f;
            if (box) {
                Vec3 c[8];
                for (int k = 0; k < 8; ++k)
                    c[k] = wm.transform_point(Vec3{(k & 1) ? f.bmax.x : f.bmin.x, (k & 2) ? f.bmax.y : f.bmin.y,
                                                   (k & 4) ? f.bmax.z : f.bmin.z});
                static const int edges[12][2] = {{0, 1}, {2, 3}, {4, 5}, {6, 7}, {0, 2}, {1, 3},
                                                 {4, 6}, {5, 7}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};
                for (const auto& e : edges) line(c[e[0]], c[e[1]], col, thick);
            }
            const Vec3 at = wm.transform_point(f.position);
            ImVec2 sp;
            const bool visible =
                project(at, sp) && sp.x >= imgMin.x && sp.x <= imgMax.x && sp.y >= imgMin.y && sp.y <= imgMax.y;
            if (visible) {
                dl->AddCircle(sp, focused ? 9.0f : 6.0f, col, 16, thick);
                if (focused) {
                    const std::string text = level_check_kind_name(f.kind);
                    dl->AddText(ImVec2(sp.x + 12, sp.y - 7), col, text.c_str());
                }
            } else if (focused) {
                // off screen: an arrow at the edge of the view that points at it (down when the spot is behind the camera)
                const ImVec2 centre((imgMin.x + imgMax.x) * 0.5f, (imgMin.y + imgMax.y) * 0.5f);
                ImVec2 dir(0.0f, 1.0f);
                if (r.view_in_front(at)) {
                    dir = ImVec2(sp.x - centre.x, sp.y - centre.y);
                    const float l = std::sqrt(dir.x * dir.x + dir.y * dir.y);
                    dir = l > 1.0e-3f ? ImVec2(dir.x / l, dir.y / l) : ImVec2(0.0f, 1.0f);
                }
                const float hx = size.x * 0.5f - 28.0f, hy = size.y * 0.5f - 28.0f;
                const float tx = std::fabs(dir.x) > 1.0e-4f ? hx / std::fabs(dir.x) : 1.0e9f;
                const float ty = std::fabs(dir.y) > 1.0e-4f ? hy / std::fabs(dir.y) : 1.0e9f;
                const float t = std::max(0.0f, std::min(tx, ty));
                const ImVec2 tip(centre.x + dir.x * t, centre.y + dir.y * t);
                const ImVec2 back(tip.x - dir.x * 22.0f, tip.y - dir.y * 22.0f), side(-dir.y * 9.0f, dir.x * 9.0f);
                dl->AddTriangleFilled(tip, ImVec2(back.x + side.x, back.y + side.y),
                                      ImVec2(back.x - side.x, back.y - side.y), col);
                const std::string text =
                    std::string(level_check_kind_name(f.kind)) + (r.view_in_front(at) ? "" : " (behind)");
                dl->AddText(ImVec2(back.x - 20.0f, back.y + (dir.y > 0 ? -18.0f : 6.0f)), col, text.c_str());
            }
        }
    }

    // ---- the guides under the mouse
    const bool any = u.guideCapsule || u.guideStep || u.guideJump || u.guideReach || u.guideSlope;
    if (hovered && any && !u.gesture.active) {
        const Entity lg = level_geometry_entity();
        if (!lg.is_null()) {
            const ImGuiIO& io = ImGui::GetIO();
            Vec3 wo, wd;
            r.view_screen_ray(map.design(io.MousePos), wo, wd);
            wd = unit3(wd, Vec3{0, 0, -1});
            // the cells are collected again only when the document, the hierarchy or a cell changed (not on every frame)
            std::uint64_t key = 1469598103934665603ull;
            auto mix = [&key](std::uint64_t v) { key = (key ^ v) * 1099511628211ull; };
            mix(u.docVersion);
            mix(lg.bits());
            mix(world().hierarchy_version());
            {
                const World& reader = world();
                for (Entity kid : reader.children(lg)) {
                    mix(kid.bits());
                    if (const MeshRenderer* mr = reader.get<MeshRenderer>(kid)) mix(std::hash<std::string>{}(mr->mesh));
                }
            }
            // a scene that skipped a mesh it could not load is collected again, at most every 120 frames
            const int frame = ImGui::GetFrameCount();
            const bool retry = u.guideSceneValid && u.guideScene.skipped && frame - u.guideSceneRetry >= 120;
            if (!u.guideSceneValid || u.guideSceneKey != key || retry) {
                u.guideScene = collect_surface_scene(world(), lg);
                u.guideSceneKey = key;
                u.guideSceneValid = true;
                u.guideSceneRetry = frame;
            }
            const SurfaceScene& scene = u.guideScene;
            const auto hit = cast_surface_scene(scene, wo, wd);
            if (hit) {
                const LevelRayCast cast = [&scene](Vec3 o, Vec3 d) -> std::optional<float> {
                    if (const auto h = cast_surface_scene(scene, o, d)) return h->t;
                    return std::nullopt;
                };
                const LevelBody body = level_body();
                const Vec3 feet = hit->point;
                const float degrees = level_slope_degrees(hit->normal);
                const bool floorLike = hit->normal.y > 0.05f;
                const bool walkable = level_slope_walkable(hit->normal, body.slopeLimit);
                const ImU32 good = IM_COL32(90, 230, 120, 255), badc = IM_COL32(255, 90, 80, 255),
                            info = IM_COL32(90, 200, 255, 235), warm = IM_COL32(255, 200, 70, 235);
                std::vector<std::string> text;
                if (scene.truncated)
                    text.push_back("The level has more meshes than the guides look at: some are missing here.");
                if (u.guideSlope) {
                    text.push_back(fmt("Slope %.0f deg (limit %.0f deg)", double(degrees), double(body.slopeLimit)) +
                                   (!floorLike ? ": a wall or ceiling"
                                    : walkable ? ""
                                               : ": too steep"));
                    const Vec3 tip = feet + hit->normal * 0.6f;
                    line(feet, tip, walkable && floorLike ? good : badc, 2.0f);
                }
                if (!floorLike || !walkable) {
                    if (u.guideCapsule && floorLike)
                        text.push_back(fmt("The character cannot stand here: %.0f deg is steeper than %.0f deg",
                                           double(degrees), double(body.slopeLimit)));
                }
                if (floorLike) {
                    if (u.guideCapsule) {
                        const LevelCapsuleFit fit = level_capsule_fit(cast, feet, body);
                        const bool ok = fit.fits && walkable;
                        for (const LevelSegment& s : level_capsule_lines(feet, body.height, body.radius))
                            line(s.a, s.b, ok ? good : badc, 1.5f);
                        if (!fit.fits) {
                            line(feet, fit.blockedAt, badc, 1.0f);
                            text.push_back(fmt("Does not fit: %.2f m under the ceiling, the body needs %.2f m",
                                               double(fit.headroom), double(body.height)));
                        } else if (walkable) {
                            text.push_back(fit.headroom < body.height + 1.0e-3f && fit.headroom > body.height - 1.0e-3f
                                               ? fmt("Fits (height %.2f m)", double(body.height))
                                               : fmt("Fits: %.2f m of headroom (needs %.2f m)", double(fit.headroom),
                                                     double(body.height)));
                        }
                    }
                    if (u.guideStep) {
                        const Vec3 top = feet + Vec3{0, body.stepHeight, 0};
                        line(feet, top, info, 2.0f);
                        ring(top, body.radius * 1.4f, info, 1.5f);
                        text.push_back(fmt("Step height %.2f m", double(body.stepHeight)));
                    }
                    if (u.guideReach) {
                        ring(feet + Vec3{0, 0.02f, 0}, body.reach, warm, 1.5f);
                        text.push_back(fmt("Reach %.2f m", double(body.reach)));
                    }
                    if (u.guideJump) {
                        Vec3 dir = unit3(Vec3{wd.x, 0, wd.z}, Vec3{0, 0, -1});
                        const auto edge = level_find_floor_edge(cast, feet, dir, kMaxEdgeSearch, body.stepHeight);
                        const Vec3 from = edge ? edge->point : feet;
                        const std::vector<Vec3> arc = level_jump_arc(from, dir, body.jumpHeight, body.reach);
                        // it lands when a floor lies under the end of the arc, from a step above the take-off height down to 3 m below it
                        const Vec3 end = arc.back();
                        const Vec3 probe{end.x, from.y + body.stepHeight + 0.05f, end.z};
                        const auto down = cast(probe, Vec3{0, -1, 0});
                        const bool lands = down && probe.y - *down >= from.y - 3.0f;
                        const ImU32 col = lands ? good : badc;
                        for (std::size_t i = 1; i < arc.size(); ++i) line(arc[i - 1], arc[i], col, 2.0f);
                        ImVec2 pe;
                        if (project(end, pe)) dl->AddCircle(pe, 5.0f, col, 12, 2.0f);
                        text.push_back(
                            fmt("Jump %.2f m high, %.2f m far: ", double(body.jumpHeight), double(body.reach)) +
                            (lands ? "lands on a floor" : "no floor at the landing") +
                            (edge ? ", from the end of the floor" : ", from this point"));
                    }
                }
                if (!text.empty()) {
                    float w = 0.0f;
                    for (const std::string& t : text) w = std::max(w, ImGui::CalcTextSize(t.c_str()).x);
                    const float lh = ImGui::GetTextLineHeight() + 2.0f;
                    ImVec2 p(std::min(io.MousePos.x + 18.0f, imgMax.x - w - 12.0f),
                             std::min(io.MousePos.y + 18.0f, imgMax.y - lh * float(text.size()) - 8.0f));
                    p.x = std::max(p.x, imgMin.x + 4.0f);
                    p.y = std::max(p.y, imgMin.y + 4.0f);
                    dl->AddRectFilled(ImVec2(p.x - 4, p.y - 3), ImVec2(p.x + w + 4, p.y + lh * float(text.size()) + 1),
                                      IM_COL32(0, 0, 0, 175), 3.0f);
                    for (std::size_t i = 0; i < text.size(); ++i)
                        dl->AddText(ImVec2(p.x, p.y + lh * float(i)), IM_COL32(255, 255, 255, 240), text[i].c_str());
                }
            }
        }
    }
    dl->PopClipRect();
}

}  // namespace fa::editor
