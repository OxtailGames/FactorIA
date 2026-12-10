// Autotest section X3: the My games tab of the start window (project_wall.h, wall_panel.cpp).
// Split from autotest_tools.cpp: Editor::at_section_X3(AtScript&) adds its steps to the script, called by at_build_tools_script in the
// order of the full run (autotest_sections.h).
#include <ctime>
#include <filesystem>
#include <memory>
#include <string>

#include "autotest_common.h"
#include "autotest_sections.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "recent_projects.h"

namespace fa::editor {

namespace stdfs = std::filesystem;
using at_support::write_file;

namespace {

struct X3World {
    std::string root, fixtureDir, a, b, c;
};

}  // namespace

void Editor::at_section_X3(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ---------------------------------------------------------------------------------- X3. The My games tab
    // Three scratch projects in the recent list: A has a cover picture and a scene that draws something, B has none (the
    // generated tile), C has a cover.png that is not a picture (the tile falls back, no crash). The tab is the first one; a click
    // on A's tile opens it; the Play button of B opens it and starts Play once it is loaded; Stop writes B's cover.
    auto w = std::make_shared<X3World>();
    auto wait_for = [this, &step](std::function<bool()> done, const char* what) {
        step(1, [this, done, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = done;
            atWaitWhat_ = what;
        });
    };
    auto project_ready = [this](const std::string& dir) {
        std::error_code ec;
        return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0 && stdfs::exists(dir, ec) &&
               stdfs::equivalent(projectDir_, dir, ec);
    };

    step(2, [this, w] {
        std::error_code ec;
        w->root = atOutDir_ + "/x3";
        stdfs::remove_all(w->root, ec);
        w->fixtureDir = projectDir_;
        const std::string names[3] = {"wall-a", "wall-b", "wall-c"};
        std::string* dirs[3] = {&w->a, &w->b, &w->c};
        for (int i = 0; i < 3; ++i) {
            ScaffoldOptions so;
            so.name = names[i];
            *dirs[i] = w->root + "/" + names[i];
            auto r = create_project(*dirs[i], "2d-empty", so);
            at_check(bool(r), "the scratch project " + names[i] + " was created");
        }
        // A scene that draws a red block on a dark clear colour (a flat frame would be refused as a cover).
        const std::string scene =
            R"({"format":"factoria.scene/1","entities":[
  {"id":"camera","name":"Main Camera","components":{"Camera":{"projection":"orthographic","clearColor":[0.08,0.09,0.14,1],"primary":true}}},
  {"id":"block","name":"Block","components":{"Transform":{"position":[0,0,0]},"Sprite":{"size":[120,80],"color":"#cc2222"}}}]})";
        write_file(w->b + "/scenes/main.scene.json", scene);
        // A: a cover made by the editor's own writer from a two-colour picture.
        Image pic;
        pic.width = 64;
        pic.height = 36;
        pic.rgba.resize(std::size_t(64) * 36 * 4);
        for (int y = 0; y < 36; ++y)
            for (int x = 0; x < 64; ++x) {
                std::uint8_t* p = &pic.rgba[(std::size_t(y) * 64 + std::size_t(x)) * 4];
                p[0] = x < 32 ? 230 : 30;
                p[1] = 120;
                p[2] = y < 18 ? 40 : 200;
                p[3] = 255;
            }
        std::string err;
        at_check(write_cover(w->a, pic, &err) == CoverWrite::Written,
                 "a cover picture was written for A (" + err + ")");
        write_file(w->c + "/.factoria/cover.png", "this is not a png");
        // The recent list: C, B, A, newest first (the autotest never touches ~/.factoria).
        const std::int64_t now = std::int64_t(std::time(nullptr));
        recentProjects_ = {normalize_project_path(w->c), normalize_project_path(w->b), normalize_project_path(w->a)};
        recentTimes_.clear();
        recentTimes_[normalize_project_path(w->c)] = now - 10;
        recentTimes_[normalize_project_path(w->b)] = now - 3600;
        recentTimes_[normalize_project_path(w->a)] = now - 3 * 86400;
        wallStale_ = true;
        // No folder scan: what other sections left next to the output folder would crowd the three tiles out of the view.
        detectedProjects_.clear();
        dlgScanned_ = true;
        dlgSelectTab_ = 0;
        showProjectDialog_ = true;
    });
    // The first tab is My games; the tiles load a few per frame.
    wait_for(
        [this, w] {
            for (const std::string& d : {w->a, w->b, w->c}) {
                auto it = wallTiles_.find(normalize_project_path(d));
                if (it == wallTiles_.end() || !it->second.resolved) return false;
            }
            return true;
        },
        "the three tiles to load");
    step(3, [this, w] {
        at_check(at_visible("project:tab-games"), "the start window has a My games tab");
        at_check(at_visible("wall:tile:wall-a") && at_visible("wall:play:wall-a"),
                 "...with a tile and a Play button for each project");
        const auto tile = [&](const std::string& d) -> const WallTile& {
            return wallTiles_[normalize_project_path(d)];
        };
        at_check(tile(w->a).pick.kind == CoverKind::Cover && tile(w->a).tex.view != 0,
                 "A shows its .factoria/cover.png as a texture");
        at_check(tile(w->b).pick.kind == CoverKind::Generated && tile(w->b).tex.view == 0,
                 "B has no picture: the generated tile (initials on a colour) is drawn");
        at_check(tile(w->c).pick.kind == CoverKind::Generated && tile(w->c).tex.view == 0,
                 "C's cover.png is not a picture: it falls back to the generated tile and nothing crashes");
        at_check(wall_.size() >= 3 && wall_[0].dir == normalize_project_path(w->c) &&
                     wall_[1].dir == normalize_project_path(w->b) && wall_[2].dir == normalize_project_path(w->a),
                 "the tiles are ordered by when each was last opened");
        at_check(wall_[0].name == "wall-c", "a tile carries the name from factoria.json");
    });
    snap("editor_my_games.png");

    // A click on A's tile opens the project.
    click("wall:tile:wall-a");
    wait_for([w, project_ready] { return project_ready(w->a); }, "the project of A's tile to open");
    step(3, [this, w] {
        at_check(!showProjectDialog_, "a click on a tile opens that project and closes the window");
        at_check(playAfterOpen_.empty() && play_ == PlayState::Edit, "...without starting Play");
        detectedProjects_.clear();
        dlgScanned_ = true;
        showProjectDialog_ = true;
        dlgSelectTab_ = 0;
        wallStale_ = true;
    });

    // The Play button of B opens it and plays once it is loaded.
    click("wall:play:wall-b");
    wait_for([w, project_ready] { return project_ready(w->b); }, "the project of B's Play button to open");
    wait_for([this] { return play_ != PlayState::Edit; }, "Play to start once B is loaded");
    step(30, [this, w] {
        at_check(play_ == PlayState::Playing && playAfterOpen_.empty(),
                 "the Play button opens the project and starts Play");
        atCoverOn_ = true;  // the autotest does not write covers unless a section asks
    });
    step(1, [this] { stop(); });
    step(3, [this, w] {
        std::error_code ec;
        at_check(stdfs::exists(w->b + "/" + kCoverFile, ec), "stopping Play writes B's .factoria/cover.png");
        const Image cover = load_cover_picture(w->b + "/" + kCoverFile);
        at_check(cover.width == kCoverWidth && cover.height == kCoverHeight, "...320 x 180");
        atCoverOn_ = false;
    });

    // Back on the fixture; the dialog opens on its first tab, which is no longer the wall's own tests.
    step(2, [this, w] { open_project(w->fixtureDir); });
    wait_for([w, project_ready] { return project_ready(w->fixtureDir); }, "the fixture project to open again");
    step(2, [this, w] {
        wall_release_textures();
        recentProjects_.clear();
        recentTimes_.clear();
        wallStale_ = true;
        showProjectDialog_ = false;
        dlgScanned_ = false;
        std::error_code ec;
        stdfs::remove_all(w->root, ec);
    });
}

}  // namespace fa::editor
