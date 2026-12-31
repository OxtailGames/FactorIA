// Autotest section P5: the Project panel's art actions (files_actions.cpp).
// Editor::at_section_P5(AtScript&) adds its steps to the script, called by at_build_tools_script in the order of the full run
// (autotest_sections.h). The commands run in a child `factoria` process (child_command_job.h): with no factoria next to the editor
// the section checks the error the popup shows instead and says so in the log.
#include <algorithm>
#include <filesystem>
#include <functional>
#include <memory>
#include <string>

#include "autotest_common.h"
#include "autotest_sections.h"
#include "editor_internal.h"
#include "fa/core/image.h"
#include "fa/tooling/play_auto.h"  // factoria_executable
#include "sokol_app.h"

namespace fa::editor {

namespace stdfs = std::filesystem;
using at_support::json_at;
using at_support::read_file;
using at_support::write_file;

namespace {

struct P5World {
    bool exe = false;
    bool haveVideo = false;
    std::string walk = "assets/at_p5_walk.png", flat = "assets/at_p5_flat.png", video = "assets/video/at_p5_walk.mpg";
    std::string blob = "assets/models/at_p5_blob.model.json", retopo = "assets/models/at_p5_blob_retopo.model.json";
};

void fill(Image& im, int x, int y, int w, int h, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    for (int yy = y; yy < y + h; ++yy)
        for (int xx = x; xx < x + w; ++xx) {
            if (xx < 0 || yy < 0 || xx >= im.width || yy >= im.height) continue;
            std::uint8_t* p = &im.rgba[(std::size_t(yy) * im.width + xx) * 4];
            p[0] = r;
            p[1] = g;
            p[2] = b;
            p[3] = 255;
        }
}

// A 20 x 22 frame of a walker moved by (ox, oy); `left` puts the nose on the other side (the mirrored frame).
void draw_walker(Image& sheet, int cell, int ox, int oy, int phase, bool left) {
    const int bx = cell * 20 + 3 + ox, by = 2 + oy;
    fill(sheet, bx + 7, by, 4, 4, 255, 0, 0);
    if (left)
        fill(sheet, bx + 4, by + 1, 3, 3, 255, 255, 0);
    else
        fill(sheet, bx + 11, by + 1, 3, 3, 255, 255, 0);
    fill(sheet, bx + 6, by + 4, 6, 8, 255, 0, 0);
    fill(sheet, bx + 6, by + 12, 2, 4, 0, 0, 255);
    fill(sheet, bx + 10, by + 12, 2, 4, 0, 0, 255);
    if (phase == 0) fill(sheet, bx + 4, by + 6, 2, 2, 255, 255, 0);
}

std::string png_bytes(const Image& im) {
    const std::vector<std::uint8_t> b = encode_png(im);
    return std::string(reinterpret_cast<const char*>(b.data()), b.size());
}

}  // namespace

void Editor::at_section_P5(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------- P5. Right-click a file: Fix sheet, Trace to vector, Make sprite sheet, Retopologise
    // A rough sheet (six frames that drift, one facing the other way) gets Fix sheet: Preview lists the offsets and the mirrored frame
    // and writes nothing, Apply writes <name>_fixed.png with its sheet entry. A flat two-colour picture gets Trace to vector, which
    // opens the new SVG in the Vector panel; a second trace of it stops with "already exists" and replaces nothing. A video (the
    // engine's own MPEG-1 test file) gets Make sprite sheet. A model document gets Retopologise: it writes the new model and its report
    // stays in the popup. Every wait is a state, not a frame count.
    auto w = std::make_shared<P5World>();
    auto click_widget = [this, &step](const std::string& name) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name)); });
        step(4, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name)); });
    };
    auto right_click_widget = [this, &step](const std::string& name) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), 1); });
        step(4, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), 1); });
    };
    // A click that is skipped when `when` is false (no factoria: the popup of a command that cannot run has no button to press).
    auto click_if = [this, &step](std::function<bool()> when, const std::string& name, int button = 0) {
        step(2, [this, when, name] {
            if (when()) inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name));
        });
        step(2, [this, when, name, button] {
            if (when()) inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), button);
        });
        step(4, [this, when, name, button] {
            if (when()) inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), button);
        });
    };
    auto wait_until = [this, &step](std::function<bool()> cond, int waits = 1) {
        for (int i = 0; i < waits; ++i)  // each wait ends at its condition or after the autotest's cap (60 s)
            step(1, [this, cond] {
                atWaitCount_ = 0;
                atWaitUntil_ = cond;
            });
    };
    // The popup's command has answered (a Preview's lines, a failure's message, or a Run that closed the popup).
    auto answered = [this] {
        return !browserAct_.running &&
               (!browserAct_.open || !browserAct_.message.empty() || !browserAct_.previewLines.empty());
    };
    auto has_line = [this](const std::string& part) {
        return std::any_of(browserAct_.previewLines.begin(), browserAct_.previewLines.end(),
                           [&](const toolui::Text& l) { return english(l).find(part) != std::string::npos; });
    };

    step(2, [this, w, project_file] {
        w->exe = !factoria_executable().empty();
        // The sheet: six 20 x 22 frames with the jitter of a hand-made walk, the fourth one facing the other way.
        static const int kX[6] = {0, 2, -1, 1, -2, 0}, kY[6] = {0, 1, 0, -1, 1, 0};
        Image sheet;
        sheet.width = 120;
        sheet.height = 22;
        sheet.rgba.assign(std::size_t(sheet.width) * sheet.height * 4, 0);
        for (int i = 0; i < 6; ++i) draw_walker(sheet, i, kX[i], kY[i], i % 2, i == 3);
        write_file(project_file(w->walk), png_bytes(sheet));
        Image flat;
        flat.width = flat.height = 16;
        flat.rgba.assign(std::size_t(16) * 16 * 4, 0);
        fill(flat, 0, 0, 8, 16, 220, 40, 40);
        fill(flat, 8, 0, 8, 16, 30, 60, 200);
        write_file(project_file(w->flat), png_bytes(flat));
        const std::string clip =
            read_file("engine/core/tests/data/colors.mpg");  // the working directory is the repository root
        w->haveVideo = !clip.empty();
        if (w->haveVideo) write_file(project_file(w->video), clip);
        std::error_code ec;
        stdfs::remove(stdfs::path(projectDir_) / "assets/at_p5_walk_fixed.png", ec);
        stdfs::remove(stdfs::path(projectDir_) / "assets/at_p5_flat.svg", ec);
        projBrowser_.query = BrowserQuery{};
        projBrowser_.query.search = "at_p5_";  // only this section's files: their tiles are all on screen
        projBrowser_.stale = true;
        showProject_ = true;
        focus_window("Project");
    });
    wait_until([this, w] { return at_visible("proj:file:" + w->walk) && at_visible("proj:file:" + w->flat); });

    // ---- the menu of a picture and of a video
    right_click_widget("proj:file:" + w->walk);
    step(3, [this] {
        at_check(at_visible("proj:ctx:fix-sheet") && at_visible("proj:ctx:trace"),
                 "a picture's menu has Fix sheet... and Trace to vector...");
        at_check(!at_visible("proj:ctx:sheet-from-video"), "...and no Make sprite sheet... (that is for a video)");
        at_check(at_visible("proj:ctx:reveal") && at_visible("proj:ctx:delete"), "...next to the usual items");
    });
    click_widget("proj:ctx:fix-sheet");
    wait_until([this] { return at_visible("proj:act:preview") && at_visible("proj:act:run"); });
    step(3, [this, w] {
        at_check(browserAct_.open && browserAct_.action == BrowserAction::FixSheet && browserAct_.path == w->walk,
                 "Fix sheet... opens its popup for that picture");
        at_check(at_enabled("proj:act:preview") && at_enabled("proj:act:run"), "...with Preview and Apply enabled");
        // A picture with no sheet entry: the grid is typed in (what the Columns and Rows fields set).
        browserAct_.fix.columns = 6;
        browserAct_.fix.rows = 1;
    });

    // ---- Preview: what it would do, nothing written
    click_widget("proj:act:preview");
    wait_until(answered, 4);
    step(3, [this, w, has_line] {
        if (!w->exe) {
            atLog_.push_back("NOTE no factoria next to the editor and no FA_FACTORIA_EXE: the popups' error path was "
                             "tested instead");
            at_check(browserAct_.messageBad && english(browserAct_.message).find("not found") != std::string::npos,
                     "with no factoria tool the popup says what is missing: " + english(browserAct_.message));
            return;
        }
        at_check(browserAct_.previewLines.size() >= 3 && !browserAct_.messageBad,
                 "Preview lists what the fix would do (" + english(browserAct_.message) + ")");
        at_check(has_line("Mirrored frames: 3"), "...the frame that faced the other way");
        at_check(has_line("New cell") && has_line("Frame offsets"), "...the new cell and the offset of every frame");
        at_check(!stdfs::exists(stdfs::path(projectDir_) / "assets/at_p5_walk_fixed.png"), "...and writes no file");
        const Json assets = Json::parse(read_file(projectDir_ + "/assets.json"), nullptr, false);
        at_check(json_at(assets, "/assets/assets~1at_p5_walk_fixed.png").is_null(), "...and no sheet entry");
    });
    snap("editor_project_fix_sheet.png");

    // ---- a Run that would replace the picture itself asks first (the button is off until the box is ticked)
    step(3, [this, w] {
        browserAct_.fix.out = w->walk;
        browserAct_.fix.replaceSource = false;
    });
    wait_until([this] { return at_visible("proj:act:replace"); });
    step(3, [this] {
        at_check(!at_enabled("proj:act:run"),
                 "Save as the picture itself leaves Apply off until Replace the original is ticked");
        browserAct_.fix.out.clear();
    });

    // ---- Apply
    wait_until([this] { return at_enabled("proj:act:run"); });
    click_widget("proj:act:run");
    wait_until([this, w, answered] { return !w->exe ? browserAct_.messageBad : answered() && !browserAct_.open; }, 4);
    step(3, [this, w] {
        if (!w->exe) {
            browserAct_.open = false;
            return;
        }
        at_check(!browserAct_.open && !browserAct_.running,
                 "Apply closes the popup when the command is done (" + english(browserAct_.message) + ")");
        const stdfs::path fixed = stdfs::path(projectDir_) / "assets/at_p5_walk_fixed.png";
        at_check(stdfs::exists(fixed), "the fixed sheet was written next to the original");
        at_check(stdfs::exists(stdfs::path(projectDir_) / w->walk), "...and the original is kept");
        const Json assets = Json::parse(read_file(projectDir_ + "/assets.json"), nullptr, false);
        const Json entry = json_at(assets, "/assets/assets~1at_p5_walk_fixed.png/sheet");
        at_check(entry.is_object() && entry.value("frames", 0) == 6 && entry.value("columns", 0) == 6,
                 "...with a sheet entry of six frames in six columns: " + entry.dump());
        at_check(entry.value("frameWidth", 0) >= 8 && entry.value("frameHeight", 0) >= 14,
                 "...and one uniform cell around the walker");
        at_check(projBrowser_.stale || at_visible("proj:file:assets/at_p5_walk_fixed.png"),
                 "...and the Project panel reads the folder again");
    });
    wait_until([this, w] { return !w->exe || at_visible("proj:file:assets/at_p5_walk_fixed.png"); });
    step(3, [this, w] {
        if (w->exe)
            at_check(at_visible("proj:file:assets/at_p5_walk_fixed.png"), "the fixed sheet shows up in the panel");
    });

    // ---- Trace to vector
    right_click_widget("proj:file:" + w->flat);
    click_widget("proj:ctx:trace");
    wait_until([this] { return at_visible("proj:act:run") && at_visible("proj:act:pixelart"); });
    step(3, [this, w] {
        at_check(browserAct_.open && browserAct_.action == BrowserAction::TraceToVector && browserAct_.path == w->flat,
                 "Trace to vector... opens its popup for that picture");
        browserAct_.trace.colours = 2;
        browserAct_.trace.minArea = 1;  // what the Pixel art button sets
    });
    click_widget("proj:act:preview");
    wait_until(answered, 4);
    step(3, [this, w, has_line] {
        if (!w->exe) return;
        at_check(has_line("Colours: 2."), "Preview of the trace says how many colours it found");
        at_check(!stdfs::exists(stdfs::path(projectDir_) / "assets/at_p5_flat.svg"), "...and writes no file");
    });
    click_widget("proj:act:run");
    wait_until([this, w, answered] { return !w->exe ? browserAct_.messageBad : answered() && !browserAct_.open; }, 4);
    step(3, [this, w] {
        if (!w->exe) {
            browserAct_.open = false;
            return;
        }
        at_check(!browserAct_.open, "Trace closes the popup when it is done (" + english(browserAct_.message) + ")");
        at_check(stdfs::exists(stdfs::path(projectDir_) / "assets/at_p5_flat.svg"),
                 "the SVG was written next to the picture");
        at_check(vector_ && vector_->is_open() && vector_->path() == "assets/at_p5_flat.svg" && showVector_,
                 "...and it is open in the Vector panel");
    });
    // A second trace of the same picture does not replace the SVG unless asked.
    step(3, [this, w] {
        shell_->layout().restore();  // on a small display the Vector panel opened over the Project panel
        if (w->exe) open_browser_action(BrowserAction::TraceToVector, w->flat);
    });
    wait_until([this, w] { return !w->exe || at_visible("proj:act:run"); });
    click_if([w] { return w->exe; }, "proj:act:run");
    wait_until([w, answered] { return !w->exe || answered(); }, 4);
    step(3, [this, w] {
        if (!w->exe) return;
        at_check(browserAct_.open && browserAct_.messageBad &&
                     english(browserAct_.message).find("already exists") != std::string::npos,
                 "a second trace stops with the command's own message: " + english(browserAct_.message));
        at_check(english(browserAct_.message).find("overwrite") != std::string::npos,
                 "...which says how to replace it");
    });
    click_if([w] { return w->exe; }, "proj:act:close");
    wait_until([this] { return !at_visible("proj:act:close"); });
    step(3, [this] { at_check(!browserAct_.open, "Close ends the popup"); });

    // ---- Make sprite sheet (the engine's own MPEG-1 test file; no ffmpeg is needed)
    step(2, [this, w] {
        if (!w->haveVideo) return;
        projBrowser_.query.search = "at_p5_walk.mpg";  // one tile: it is on screen whatever the panel's size
        showVector_ = false;                           // the Vector panel the trace opened would cover the tile
        focus_window("Project");
    });
    wait_until([this, w] { return !w->haveVideo || at_visible("proj:file:" + w->video); });
    step(3, [this, w] {
        if (!w->haveVideo)
            atLog_.push_back("NOTE engine/core/tests/data/colors.mpg is not reachable from the working directory: the "
                             "video case was skipped");
    });
    click_if([w] { return w->haveVideo; }, "proj:file:" + w->video, 1);
    step(3, [this, w] {
        if (!w->haveVideo) return;
        at_check(at_visible("proj:ctx:sheet-from-video") && !at_visible("proj:ctx:fix-sheet") &&
                     !at_visible("proj:ctx:trace"),
                 "a video's menu has Make sprite sheet... and neither of the picture actions");
    });
    click_if([w] { return w->haveVideo; }, "proj:ctx:sheet-from-video");
    wait_until([this, w] { return !w->haveVideo || at_visible("proj:act:run"); });
    step(3, [this, w] {
        if (!w->haveVideo) return;
        at_check(browserAct_.open && browserAct_.action == BrowserAction::SheetFromVideo &&
                     browserAct_.path == w->video,
                 "Make sprite sheet... opens its popup for the video");
        browserAct_.video.fps = 10;
        browserAct_.video.minLoopFrames = 3;
    });
    click_if([w] { return w->haveVideo; }, "proj:act:preview");
    wait_until([w, answered] { return !w->haveVideo || answered(); }, 4);
    step(3, [this, w, has_line] {
        if (!w->haveVideo) return;
        if (!w->exe) {
            at_check(browserAct_.messageBad, "with no factoria tool the video popup says what is missing");
            return;
        }
        at_check(!browserAct_.messageBad && has_line("Would write assets/video/at_p5_walk_sheet.png"),
                 "Preview of the video says where the sheet would go (" + english(browserAct_.message) + ")");
        at_check(has_line("Loop found") || has_line("No loop search"), "...and the loop it found");
        at_check(!stdfs::exists(stdfs::path(projectDir_) / "assets/video/at_p5_walk_sheet.png"),
                 "...and writes no file");
    });
    click_if([w] { return w->haveVideo && w->exe; }, "proj:act:run");
    wait_until([this, w, answered] { return !w->haveVideo || !w->exe || (answered() && !browserAct_.open); }, 4);
    step(3, [this, w] {
        if (w->haveVideo && w->exe) {
            at_check(!browserAct_.open,
                     "Make sheet closes the popup when it is done (" + english(browserAct_.message) + ")");
            at_check(stdfs::exists(stdfs::path(projectDir_) / "assets/video/at_p5_walk_sheet.png"),
                     "the sheet PNG was written");
            const Json assets = Json::parse(read_file(projectDir_ + "/assets.json"), nullptr, false);
            const Json entry = json_at(assets, "/assets/assets~1video~1at_p5_walk_sheet.png/sheet");
            at_check(entry.is_object() && entry.value("frames", 0) >= 3, "...with a sheet entry: " + entry.dump());
        }
        browserAct_.open = false;
        projBrowser_.query = BrowserQuery{};  // the filter this section set is not carried over
        projBrowser_.stale = true;
    });
    wait_until([this] { return !at_visible("proj:act:run"); });

    // ---- the menu of a model: Retopologise
    step(3, [this, w, project_file] {
        write_file(project_file(w->blob),
                   R"({"format":"factoria.model/1","materials":{"clay":{"color":[0.6,0.4,0.25,1]}},)"
                   R"("nodes":[{"op":"sphere","radius":0.5,"segments":32,"material":"clay"}]})");
        projBrowser_.query = BrowserQuery{};
        projBrowser_.query.search = "at_p5_blob";
        projBrowser_.stale = true;
        focus_window("Project");
    });
    wait_until([this, w] { return at_visible("proj:file:" + w->blob); });
    right_click_widget("proj:file:" + w->blob);
    step(3, [this] {
        at_check(at_visible("proj:ctx:retopo"), "a model's menu has Retopologise...");
        at_check(!at_visible("proj:ctx:trace"), "...and not the picture commands");
    });
    click_widget("proj:ctx:retopo");
    wait_until([this] { return at_visible("proj:act:run"); });
    step(3, [this, w] {
        at_check(browserAct_.open && browserAct_.action == BrowserAction::Retopologise && browserAct_.path == w->blob,
                 "the Retopologise popup is open for the model");
        for (const char* name : {"faces", "symmetry", "keephard", "uv", "bake", "mapsize", "out", "overwrite", "run"})
            at_check(at_visible(std::string("proj:act:") + name), std::string("the popup shows ") + name);
        at_check(!at_visible("proj:act:preview"), "...and no Preview: the command has no dry run");
        browserAct_.retopo.faces = 200;
        browserAct_.retopo.size = 64;
    });
    click_if([w] { return w->exe; }, "proj:act:run");
    wait_until([w, answered] { return !w->exe || answered(); }, 4);
    step(3, [this, w, has_line] {
        if (w->exe) {
            at_check(browserAct_.open && has_line("Wrote " + w->retopo),
                     "the report stays in the popup (" + english(browserAct_.message) + ")");
            at_check(stdfs::exists(stdfs::path(projectDir_) / w->retopo), "the new model was written");
        }
    });
    snap("editor_project_retopo.png");
    step(3, [this] {
        browserAct_.open = false;
        projBrowser_.query = BrowserQuery{};
        projBrowser_.stale = true;
    });
    wait_until([this] { return !at_visible("proj:act:run"); });
}

}  // namespace fa::editor
