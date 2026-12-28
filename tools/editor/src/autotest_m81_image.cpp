// Autotest section I4: the Image panel's art tools and the Art check window (docs/editor/EDITOR_PANELS.md, "Image panel").
// Split from autotest_image_vector.cpp: an Editor::at_section_I4(AtScript&) that adds its steps to the script, called by
// at_build_tools_script in the order of the full run (autotest_sections.h).
#include <cmath>
#include <filesystem>
#include <fstream>
#include <memory>

#include "autotest_common.h"
#include "image_panel.h"
#include "editor_internal.h"
#include "fa/core/image.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

namespace stdfs = std::filesystem;

Image blank_picture(int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 0);
    return img;
}

void put_pixel(Image& img, int x, int y, int r, int g, int b, int a) {
    std::uint8_t* q = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
    q[0] = std::uint8_t(r), q[1] = std::uint8_t(g), q[2] = std::uint8_t(b), q[3] = std::uint8_t(a);
}

// A red square with a light, half-transparent ring around it: the halo of a cut-out made over a white matte.
Image rough_picture() {
    Image img = blank_picture(40, 40);
    for (int y = 10; y < 30; ++y)
        for (int x = 10; x < 30; ++x) put_pixel(img, x, y, 200, 30, 30, 255);
    for (int i = 9; i <= 30; ++i) {
        put_pixel(img, i, 9, 255, 215, 215, 110);
        put_pixel(img, i, 30, 255, 215, 215, 110);
        put_pixel(img, 9, i, 255, 215, 215, 110);
        put_pixel(img, 30, i, 255, 215, 215, 110);
    }
    return img;
}

// A 16 x 16 sprite of four colours drawn with cells of 8 pixels: the grid search finds cells of 8 at offset 0.
Image scaled_up_sprite() {
    static const int kColours[4][3] = {{0x1a, 0x1c, 0x2c}, {0xb0, 0x6a, 0x40}, {0xf8, 0xd0, 0xa8}, {0x38, 0xb7, 0x64}};
    Image img = blank_picture(128, 128);
    std::uint32_t state = 99;
    int cells[16][16];
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 16; ++x) {
            state = state * 1664525u + 1013904223u;
            cells[y][x] = int((state >> 16) % 4);
        }
    for (int y = 0; y < 128; ++y)
        for (int x = 0; x < 128; ++x) {
            const int* c = kColours[cells[y / 8][x / 8]];
            put_pixel(img, x, y, c[0], c[1], c[2], 255);
        }
    return img;
}

bool write_picture(const std::string& file, const Image& img) {
    std::error_code ec;
    stdfs::create_directories(stdfs::path(file).parent_path(), ec);
    const std::vector<std::uint8_t> bytes = encode_png(img);
    std::ofstream f(stdfs::path(file), std::ios::binary);
    f.write(reinterpret_cast<const char*>(bytes.data()), std::streamsize(bytes.size()));
    return bool(f);
}

}  // namespace

void Editor::at_section_I4(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // The art tools (docs/editor/EDITOR_PANELS.md, "Image panel"): a document with a picture that has a light halo opens; Check art opens
    // the Art check window, which lists fringe.partial as a problem with a button; the button runs image.clean_edges and the check
    // turns ok on the picture it wrote. A document with a pixel-art picture drawn 8x too big opens; Detect pixel grid reports cells of 8
    // and Snap to grid makes the indexed "pixel art" layer as one undo step. Every wait is a condition with a generous cap.
    {
        struct Is {
            size_t undo = 0;
        };
        auto is = std::make_shared<Is>();
        const std::string roughDoc = "assets/at-rough.image.json";
        const std::string gridDoc = "assets/at-grid.image.json";
        auto wait_until = [this, &step](std::function<bool()> cond) {
            step(1, [this, cond] {
                atWaitCount_ = 0;
                atWaitUntil_ = cond;
            });
        };
        auto click_widget = [this, &step](const std::string& name) {
            step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
            step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name)); });
            step(4, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name)); });
        };
        // The document is still the one this section opened (a result is never applied to another document's panel).
        auto current = [this](const std::string& doc) {
            return image_ && image_->is_open() && image_->path() == doc;
        };
        // Makes a document with one pixels layer "art" that shows `picture`, opens it, selects the layer and unfolds the art tools.
        auto make_doc = [this, is](const std::string& doc, const std::string& source, const Image& picture,
                                   bool palette) {
            std::error_code ec;
            stdfs::remove(projectDir_ + "/" + doc, ec);  // a leftover of an earlier run
            at_check(write_picture(projectDir_ + "/" + source, picture), "the picture was written: " + source);
            Json args = Json::object({{"path", doc}, {"width", picture.width}, {"height", picture.height}});
            if (palette) args["palette"] = Json::array({"#1a1c2c", "#b06a40", "#f8d0a8", "#38b764"});
            CommandResult r = engine_->commands().call("image.create", args);
            at_check(r.ok, "image.create made the document: " + (r.ok ? std::string() : command_error_text(r.error)));
            after_command("image.create", args, r);
            const Json add = Json::object(
                {{"path", doc}, {"layer", Json::object({{"kind", "pixels"}, {"name", "art"}, {"source", source}})}});
            r = engine_->commands().call("image.layer.add", add);
            at_check(r.ok,
                     "image.layer.add added the picture: " + (r.ok ? std::string() : command_error_text(r.error)));
            after_command("image.layer.add", add, r);
            open_image_document(doc);
            is->undo = undo_depth();
        };

        // ---- Check art on a picture with a halo
        step(2, [this, make_doc, roughDoc] {
            image_art().open = false;
            make_doc(roughDoc, "assets/at-rough-src.png", rough_picture(), false);
        });
        wait_until([this] { return at_visible("img:canvas") && at_visible("img:layer:add"); });
        step(3, [this, current, roughDoc] {
            at_check(current(roughDoc) && image_->valid(), "the rough document is open");
            image_->select_layer("0");
            image_view().artOpen = true;
        });
        wait_until([this] { return at_visible("img:art:check") && at_visible("img:art:detect"); });
        step(3, [this] {
            at_check(at_visible("img:art:pixelart") && at_visible("img:art:clean") && at_visible("img:art:background"),
                     "the Art tools section lists the pixel-art, clean edges and background actions");
        });
        click_widget("img:art:check");
        wait_until([this] { return image_art().open && image_art().ran && at_visible("art:fix:fringe.partial"); });
        step(3, [this, roughDoc] {
            at_check(image_art().error.empty(), "Check art ran assets.check_art without an error: " + image_art().error);
            at_check(image_art().fail + image_art().warn > 0, "...and found the halo as a problem");
            at_check(image_art().path.find("at-rough") != std::string::npos &&
                         image_art().path.find(".png") != std::string::npos,
                     "...on the document's baked PNG: " + image_art().path);
            at_check(at_visible("art:rule:fringe.partial") && at_visible("art:check") && at_visible("art:verdict"),
                     "...with a line per rule");
            const ArtCheckRow* row = nullptr;
            for (const ArtCheckRow& r : image_art().rows)
                if (r.rule == "fringe.partial") row = &r;
            at_check(row && row->verdict != "ok" && row->hasFix && row->fixCommand == "image.clean_edges",
                     "...the fringe rule is not ok and has the image.clean_edges fix");
            (void)roughDoc;
        });
        snap("editor_art_check.png");
        click_widget("art:fix:fringe.partial");
        wait_until([this] {
            if (!image_art().ran || image_art().path.find(".clean.png") == std::string::npos) return false;
            for (const ArtCheckRow& r : image_art().rows)
                if (r.rule == "fringe.partial") return true;
            return true;  // the rule may be gone when nothing is left to report
        });
        step(3, [this] {
            at_check(image_art().error.empty(), "the fix ran without an error: " + image_art().error);
            at_check(image_art().path.find(".clean.png") != std::string::npos,
                     "the check moved to the picture the fix wrote: " + image_art().path);
            bool ok = true;
            for (const ArtCheckRow& r : image_art().rows)
                if (r.rule == "fringe.partial" && r.verdict != "ok") ok = false;
            at_check(ok, "...where the fringe rule is ok");
            at_check(image_art().fail == 0, "...and no rule fails");
            image_art().open = false;  // the window must not cover the panel for the next part
        });

        // ---- Detect pixel grid, then Snap to grid
        step(2, [make_doc, gridDoc] { make_doc(gridDoc, "assets/at-grid-src.png", scaled_up_sprite(), true); });
        wait_until([this] { return at_visible("img:canvas") && at_visible("img:layer:add"); });
        step(3, [this, current, gridDoc] {
            at_check(current(gridDoc) && image_->valid(), "the pixel-art document is open");
            image_->select_layer("0");
            image_view().artOpen = true;
            image_view().gridKey.clear();
        });
        wait_until([this] { return at_visible("img:art:detect"); });
        click_widget("img:art:detect");
        wait_until([this] { return at_visible("img:art:grid") || at_visible("img:art:nogrid"); });
        step(3, [this] {
            const ImageModel::PixelGridInfo& g = image_view().grid;
            at_check(g.found, "Detect pixel grid found the grid: " + g.error);
            at_check(std::fabs(g.cellWidth - 8.0) < 0.1 && std::fabs(g.cellHeight - 8.0) < 0.1,
                     "...cells of 8 x 8 pixels (reported " + std::to_string(g.cellWidth) + " x " +
                         std::to_string(g.cellHeight) + ")");
            at_check(g.columns == 16 && g.rows == 16, "...16 x 16 art pixels");
            at_check(at_visible("img:art:snap"), "...and offers Snap to grid");
            at_check(image_->layer_rows().size() == 1, "detecting changed nothing");
        });
        snap("editor_art_grid.png");
        click_widget("img:art:snap");
        wait_until([this] { return image_ && image_->layer_rows().size() == 2; });
        step(3, [this, is, current, gridDoc] {
            ImageModel& m = *image_;
            at_check(current(gridDoc), "the document is still the one this section opened");
            const ImageLayer* L = m.layer(m.selected_layer());
            at_check(L && L->name == "pixel art" && L->kind == ImageLayerKind::Indexed,
                     "Snap to grid made the indexed layer \"pixel art\" and selected it");
            at_check(undo_depth() == is->undo + 1, "...as ONE undo step of the editor's stack");
        });
        step(2, [this] { undo(); });
        step(3, [this] {
            at_check(image_ && image_->layer_rows().size() == 1, "Undo took the pixel art layer away");
        });
    }
}

}  // namespace fa::editor
