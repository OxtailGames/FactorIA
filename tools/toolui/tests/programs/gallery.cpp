// fa_toolui_gallery <out-dir>: everything fa::toolui draws, in the dark and the light theme at 1x and 2x, drawn off
// screen by render::UiPainter and written as toolui_<theme>_<scale>x.png, and every widget in every state as
// toolui_widgets_<theme>_<scale>x.png, and the views of many rows as toolui_views_<theme>_<scale>x.png. Exit 0: written;
// 77: no GPU here; 1: failed.
// The labels of the first page stand in for the text of fa/render/text_layout.h: one quad per label, rasterized by
// rasterize_text. The widgets are drawn as a window draws them: fa/toolui/paint.h and the glyph atlas.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <map>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/platform/app.h"
#include "fa/render/fonts.h"
#include "fa/render/renderer.h"
#include "fa/toolui/draw_list.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/paint.h"
#include "fa/toolui/theme.h"
#include "gallery_dock.h"
#include "gallery_pickers.h"
#include "gallery_text.h"
#include "gallery_canvas.h"
#include "gallery_views.h"
#include "gallery_widgets.h"
#include "ui_painter_internal.h"

namespace {

using namespace fa;
using namespace fa::toolui;

constexpr int kWidth = 760;  // logical
constexpr int kHeight = 660;
constexpr int kTextPage = 1024;

// Labels rasterized into one picture, each drawn as one glyph quad.
struct Labels {
    std::vector<std::uint8_t> page = std::vector<std::uint8_t>(std::size_t(kTextPage) * kTextPage * 4, 0);
    struct Entry {
        int x = 0, y = 0, width = 0, height = 0, originX = 0, originY = 0;
        float advance = 0;
    };
    std::map<std::pair<std::string, int>, Entry> cache;
    int shelfX = 0, shelfY = 0, shelfHeight = 0;
    render::UiTexture texture;

    void clear() {
        std::fill(page.begin(), page.end(), std::uint8_t(0));
        cache.clear();
        shelfX = shelfY = shelfHeight = 0;
    }

    const Entry& get(const std::string& text, int size) {
        const auto key = std::make_pair(text, size);
        if (const auto it = cache.find(key); it != cache.end()) return it->second;
        Entry e;
        const Result<TextBitmap> r = rasterize_text(text, "", float(size));
        if (r.ok() && r.value().width > 0 && r.value().width <= kTextPage) {
            const TextBitmap& bitmap = r.value();
            if (shelfX + bitmap.width > kTextPage) {
                shelfY += shelfHeight + 1;
                shelfX = 0;
                shelfHeight = 0;
            }
            if (shelfY + bitmap.height <= kTextPage) {
                e = {shelfX, shelfY, bitmap.width, bitmap.height, bitmap.originX, bitmap.originY, bitmap.advance};
                for (int y = 0; y < bitmap.height; ++y) {
                    for (int x = 0; x < bitmap.width; ++x) {
                        std::uint8_t* p = &page[(std::size_t(shelfY + y) * kTextPage + std::size_t(shelfX + x)) * 4];
                        p[0] = p[1] = p[2] = 255;
                        p[3] = bitmap.coverage[std::size_t(y) * std::size_t(bitmap.width) + std::size_t(x)];
                    }
                }
                shelfX += bitmap.width + 1;
                shelfHeight = std::max(shelfHeight, bitmap.height);
            }
        }
        return cache.emplace(key, e).first->second;
    }
};

struct Scene {
    const Theme& theme;
    float scale;
    DrawList& list;
    IconAtlas& icons;
    Labels& labels;
    std::uint32_t picture = 0, panel = 0;  // a small picture and a nine-slice panel

    float p(float logical) const { return std::floor(logical * scale + 0.5f); }
    Rect box(float x, float y, float w, float h) const { return {p(x), p(y), p(x + w) - p(x), p(y + h) - p(y)}; }
    Vec2 at(float x, float y) const { return {x * scale, y * scale}; }
    Color c(ColorRole role) const { return theme.color(role); }
    float line() const { return theme.lineWidth; }

    // The label with its baseline at (x, y).
    void text(float x, float y, const std::string& value, FontStep step, ColorRole role) {
        const Labels::Entry& e = labels.get(value, px(theme.font(step), scale));
        if (e.width == 0) return;
        const float left = p(x) - float(e.originX);
        const float top = p(y) - float(e.originY);
        const float unit = 1.0f / float(kTextPage);
        const GlyphQuad quad{left,
                             top,
                             left + float(e.width),
                             top + float(e.height),
                             float(e.x) * unit,
                             float(e.y) * unit,
                             float(e.x + e.width) * unit,
                             float(e.y + e.height) * unit,
                             c(role).to_rgba8(),
                             0};
        list.glyphs(std::span<const GlyphQuad>(&quad, 1), [&](int) { return labels.texture.view; });
    }
    void icon(Icon which, float x, float y, ColorRole role) {
        const int size = px(theme.iconSize, scale);
        icons.draw(list, which, {p(x), p(y), float(size), float(size)}, size, c(role));
    }
    void heading(float x, float y, const char* value) { text(x, y, value, FontStep::Strong, ColorRole::Text); }

    // A toolbar, a tree with a selected row and a field with the focus ring: the look the helpers are for.
    void mock() {
        list.rect(box(0, 0, kWidth, 36), c(ColorRole::Surface));
        list.rect({0, p(36), p(kWidth), line()}, c(ColorRole::Line));
        float x = 8;
        list.rounded_rect(box(x, 6, 66, 24), Radii(p(theme.radius(Radius::Medium))), c(ColorRole::Play));
        icon(Icon::Play, x + 8, 10, ColorRole::OnPlay);
        text(x + 30, 22, "Play", FontStep::Body, ColorRole::OnPlay);
        x += 74;
        const std::pair<Icon, const char*> tools[] = {{Icon::Pause, "Pause"}, {Icon::Step, "Step"},
                                                      {Icon::Stop, "Stop"},   {Icon::Save, "Save"},
                                                      {Icon::Undo, "Undo"},   {Icon::Redo, "Redo"}};
        for (const auto& [which, name] : tools) {
            if (which == Icon::Save) list.rounded_rect(box(x, 6, 68, 24), Radii(p(5)), c(ColorRole::Hover));
            icon(which, x + 6, 10, ColorRole::Text);
            text(x + 27, 22, name, FontStep::Body, ColorRole::Text);
            x += 70;
        }

        list.rect(box(0, 37, 190, 190), c(ColorRole::Sunken));
        list.rect({p(190), p(37), line(), p(190)}, c(ColorRole::Line));
        const std::pair<Icon, const char*> rows[] = {{Icon::Scene, "Level"},      {Icon::Camera, "Main camera"},
                                                     {Icon::Light, "Sun"},        {Icon::Model, "Player"},
                                                     {Icon::Script, "player.js"}, {Icon::Sound, "jump.wav"}};
        float y = 42;
        int row = 0;
        for (const auto& [which, name] : rows) {
            const bool selected = row == 3;
            if (selected) list.rect(box(0, y, 190, 24), c(ColorRole::Selected));
            if (row == 1) list.rect(box(0, y, 190, 24), c(ColorRole::Hover));
            const ColorRole ink = selected ? ColorRole::OnSelected : ColorRole::Text;
            if (row > 0)
                icon(Icon::ChevronRight, 10, y + 4, selected ? ink : ColorRole::TextDim);
            else
                icon(Icon::ChevronDown, 10, y + 4, ColorRole::TextDim);
            icon(which, row > 0 ? 30.0f : 28.0f, y + 4, ink);
            text(row > 0 ? 52.0f : 50.0f, y + 16, name, FontStep::Body, ink);
            y += 24;
            ++row;
        }

        // Tabs, a field with the focus ring, a button and the states of a text.
        const float left = 202;
        text(left, 56, "Scene", FontStep::Body, ColorRole::Text);
        list.rect(box(left, 62, 34, 2), c(ColorRole::SelectedLine));
        text(left + 52, 56, "Game", FontStep::Body, ColorRole::TextDim);
        list.rect({p(191), p(64), p(kWidth - 191), line()}, c(ColorRole::Line));
        const Rect field = box(left, 74, 170, 24);
        list.rounded_rect(field, Radii(p(3)), c(ColorRole::Sunken));
        const float ring = p(theme.focusWidth);
        list.border({field.x - ring, field.y - ring, field.w + 2 * ring, field.h + 2 * ring}, Radii(p(3) + ring),
                    c(ColorRole::Focus), ring);
        icon(Icon::Search, left + 4, 78, ColorRole::TextDim);
        text(left + 26, 90, "player", FontStep::Body, ColorRole::Text);
        const Rect button = box(left + 182, 74, 84, 24);
        list.rounded_rect(button, Radii(p(5)), c(ColorRole::Raised));
        list.border(button, Radii(p(5)), c(ColorRole::LineStrong), line());
        icon(Icon::Delete, left + 190, 78, ColorRole::Danger);
        text(left + 212, 90, "Delete", FontStep::Body, ColorRole::Danger);
        icon(Icon::Check, left + 282, 78, ColorRole::Ok);
        text(left + 304, 90, "Saved", FontStep::Body, ColorRole::Ok);
        text(left + 362, 90, "Disabled", FontStep::Body, ColorRole::TextOff);
        float ty = 122;
        for (const FontStep step :
             {FontStep::Small, FontStep::Body, FontStep::Strong, FontStep::Title, FontStep::Display}) {
            text(left, ty, std::to_string(int(theme.font(step))) + " px  Position 12.50", step,
                 step == FontStep::Small ? ColorRole::TextDim : ColorRole::Text);
            ty += theme.font(step) + 8;
        }
    }

    void swatches(float x, float y) {
        heading(x, y, "Colour roles");
        for (std::size_t i = 0; i < kColorRoles; ++i) {
            const float cx = x + float(i % 3) * 92;
            const float cy = y + 10 + float(i / 3) * 20;
            const Rect r = box(cx, cy, 14, 14);
            if (ColorRole(i) == ColorRole::Shadow)
                list.checkerboard(r, p(7), c(ColorRole::CheckerA), c(ColorRole::CheckerB));
            list.rounded_rect(r, Radii(p(3)), theme.colors[i]);
            list.border(r, Radii(p(3)), c(ColorRole::LineStrong), line());
            text(cx + 19, cy + 11, std::string(role_name(ColorRole(i))), FontStep::Small, ColorRole::TextDim);
        }
    }

    void shapes(float x, float y) {
        heading(x, y, "Shapes");
        y += 10;
        const Color ink = c(ColorRole::Text);
        const Color dim = c(ColorRole::TextDim);
        list.rect(box(x, y, 36, 26), c(ColorRole::Pressed));
        float rx = x + 44;
        for (const Radius step : {Radius::Small, Radius::Medium, Radius::Large}) {
            list.rounded_rect(box(rx, y, 36, 26), Radii(p(theme.radius(step))), c(ColorRole::Pressed));
            rx += 44;
        }
        list.rounded_rect(box(rx, y, 36, 26), {p(13), 0, p(13), p(3)}, c(ColorRole::Pressed));
        list.circle(at(rx + 57, y + 13), p(13), c(ColorRole::Pressed));
        y += 34;
        list.border(box(x, y, 36, 26), {}, dim, line());
        list.border(box(x + 44, y, 36, 26), Radii(p(8)), dim, line());
        list.border(box(x + 88, y, 36, 26), Radii(p(13)), ink, p(2));
        for (int i = 0; i < 7; ++i) list.line(at(x + 134, y + 13), at(x + 164, y + float(i) * 4.5f), ink, p(1));
        list.line(at(x + 172, y + 0.5f), at(x + 232, y + 0.5f), ink, line());
        list.line(at(x + 172, y + 6), at(x + 232, y + 6), ink, 0.5f);
        const Vec2 zig[5] = {at(x + 172, y + 24), at(x + 187, y + 12), at(x + 202, y + 24), at(x + 217, y + 12),
                             at(x + 232, y + 24)};
        list.polyline(zig, ink, p(1.5f));
        y += 34;
        list.cubic(at(x, y + 30), at(x + 30, y + 30), at(x + 30, y), at(x + 60, y), ink, p(1.5f));
        list.arc(at(x + 84, y + 15), p(14), -1.6f, 2.6f, ink, p(2));
        list.arc(at(x + 118, y + 15), p(14), 0, 6.3f, dim, line());
        Vec2 star[10];
        for (int i = 0; i < 10; ++i) {
            const float a = float(i) * 3.14159265f / 5.0f - 1.5707963f;
            const float r = i % 2 ? 7.0f : 16.0f;
            star[i] = at(x + 156 + std::cos(a) * r, y + 16 + std::sin(a) * r);
        }
        list.fill_polygon(star, ink);
        const Vec2 tri[3] = {at(x + 182, y + 30), at(x + 198, y + 2), at(x + 214, y + 30)};
        list.fill_convex(tri, dim);
        y += 42;

        // A picture (nearest and smoothed), a nine-slice frame, a checkerboard and a clip.
        list.image(picture, box(x, y, 40, 40), {0, 0}, {1, 1}, {1, 1, 1, 1}, true);
        list.image(picture, box(x + 46, y, 40, 40), {0, 0}, {1, 1});
        list.nine_slice(panel, {24, 24}, box(x + 92, y, 70, 40), {8, 8, 8, 8}, scale, c(ColorRole::TextDim));
        list.checkerboard(box(x + 168, y, 40, 40), p(8), c(ColorRole::CheckerA), c(ColorRole::CheckerB));
        list.push_clip(box(x + 214, y, 30, 40));
        list.circle(at(x + 214, y + 20), p(26), c(ColorRole::Pressed));
        list.push_clip(box(x + 214, y + 10, 100, 20));
        list.circle(at(x + 244, y + 20), p(18), ink);
        list.pop_clip();
        list.pop_clip();
    }

    void all_icons(float x, float y) {
        heading(x, y, "Icons");
        y += 10;
        for (std::size_t i = 0; i < kIconCount; ++i) {
            const float cx = x + float(i % 7) * 107;
            const float cy = y + float(i / 7) * 24;
            icon(Icon(i), cx, cy, ColorRole::Text);
            text(cx + 21, cy + 12, std::string(icon_name(Icon(i))), FontStep::Small, ColorRole::TextDim);
        }
    }

    // A menu over everything (with its shadow) and a tooltip over the menu.
    void floating() {
        list.set_layer(Layer::Tooltip);
        const Rect tip = box(690, 212, 56, 22);
        list.shadow(tip, Radii(p(5)), p(theme.shadowBlur), {0, p(3)}, c(ColorRole::Shadow));
        list.rounded_rect(tip, Radii(p(5)), c(ColorRole::Raised));
        list.border(tip, Radii(p(5)), c(ColorRole::LineStrong), line());
        text(698, 227, "Tooltip", FontStep::Small, ColorRole::Text);

        list.set_layer(Layer::Overlay);
        const Rect menu = box(590, 108, 150, 118);
        list.shadow(menu, Radii(p(8)), p(theme.shadowBlur), {0, p(4)}, c(ColorRole::Shadow));
        list.rounded_rect(menu, Radii(p(8)), c(ColorRole::Raised));
        list.border(menu, Radii(p(8)), c(ColorRole::Line), line());
        const std::pair<Icon, const char*> items[] = {
            {Icon::Copy, "Copy"}, {Icon::Paste, "Paste"}, {Icon::Duplicate, "Duplicate"}, {Icon::Delete, "Delete"}};
        float y = 114;
        for (const auto& [which, name] : items) {
            if (which == Icon::Paste) list.rounded_rect(box(594, y, 142, 24), Radii(p(5)), c(ColorRole::Hover));
            icon(which, 600, y + 4, ColorRole::Text);
            text(622, y + 16, name, FontStep::Body, ColorRole::Text);
            y += 26;
        }
        list.set_layer(Layer::Content);
    }

    void record() {
        list.rect(box(0, 0, kWidth, kHeight), c(ColorRole::Surface));
        mock();
        list.rect({0, p(227), p(kWidth), line()}, c(ColorRole::Line));
        swatches(10, 248);
        shapes(302, 248);
        list.rect({0, p(420), p(kWidth), line()}, c(ColorRole::Line));
        all_icons(10, 440);
        floating();
    }
};

int fail(const char* what, const std::string& why) {
    std::fprintf(stderr, "fa_toolui_gallery: %s: %s\n", what, why.c_str());
    return 1;
}

// Draws the list off screen and writes it as a PNG. 0, or the exit code of the failure.
int save(HeadlessGpu& headless, render::UiPainter& painter, DrawList& list, int width, int height,
         const std::filesystem::path& path) {
    std::string error;
    render::UiPainterImpl& impl = render::UiPainterAccess::impl(painter);
    gpu::Device& device = *impl.device;
    const render::UiFrame& frame = list.frame();
    if (!painter.upload(frame, &error)) return fail("upload", error);

    gpu::ImageDesc id;
    id.usage.colorAttachment = true;
    id.width = width;
    id.height = height;
    id.pixelFormat = gpu::PixelFormat::Rgba8;
    id.label = "toolui gallery";
    const gpu::Image target = device.make_image(id);
    gpu::ViewDesc vd;
    vd.colorAttachment.image = target;
    vd.label = "toolui gallery";
    const gpu::View view = device.make_view(vd);
    gpu::PassDesc pass;
    pass.label = "toolui gallery";
    pass.color = view;
    pass.colorLoad = gpu::LoadAction::Clear;
    pass.format.color = gpu::PixelFormat::Rgba8;
    gpu::CommandList& commands = device.begin_commands("toolui gallery");
    commands.begin_pass(pass);
    impl.draw(commands, pass.format, frame);
    commands.end_pass();
    device.submit(commands);
    device.commit();
    headless.end_frame();

    Image picture;
    picture.width = width;
    picture.height = height;
    const Result<void> read = device.read_image_rgba8(target, width, height, picture.rgba);
    device.destroy_view(view);
    device.destroy_image(target);
    if (!read.ok()) return fail("read back", read.error().to_string());
    for (std::size_t i = 3; i < picture.rgba.size(); i += 4) picture.rgba[i] = 255;

    const std::u8string utf8 = path.u8string();
    const std::string file(utf8.begin(), utf8.end());
    const Result<void> saved = save_png(picture, file);
    if (!saved.ok()) return fail("save", saved.error().to_string());
    std::printf("%s  (%zu vertices, %zu commands)\n", file.c_str(), list.vertex_count(), list.command_count());
    return 0;
}

int run(const std::filesystem::path& out) {
    HeadlessGpu headless;
    std::string error;
    if (!headless.init(&error) || !Renderer::open_context(headless.environment(), &error)) {
        std::fprintf(stderr, "fa_toolui_gallery: no GPU here, skipped: %s\n", error.c_str());
        return 77;
    }
    std::unique_ptr<render::UiPainter> painter = render::UiPainter::create(&error);
    if (!painter) return fail("painter", error);

    IconAtlas icons;
    if (!icons.create(*painter, &error)) return fail("icon atlas", error);
    Labels labels;
    labels.texture = painter->make_updatable_texture(kTextPage, kTextPage, &error);
    if (!labels.texture.valid()) return fail("label page", error);

    // A 16 x 16 pixel picture and a 24 x 24 frame with 8 pixel corners.
    std::vector<std::uint8_t> art(16 * 16 * 4, 255);
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 16; ++x) {
            std::uint8_t* texel = &art[std::size_t(y * 16 + x) * 4];
            const bool in = std::abs(2 * x - 15) + std::abs(2 * y - 15) < 16;
            texel[0] = std::uint8_t(in ? 230 : 60 + x * 8);
            texel[1] = std::uint8_t(in ? 230 : 90 + y * 6);
            texel[2] = std::uint8_t(in ? 235 : 160);
        }
    std::vector<std::uint8_t> border(24 * 24 * 4, 255);
    for (int y = 0; y < 24; ++y)
        for (int x = 0; x < 24; ++x) {
            const float dx = std::max({7.5f - float(x), float(x) - 15.5f, 0.0f});
            const float dy = std::max({7.5f - float(y), float(y) - 15.5f, 0.0f});
            const float d = std::sqrt(dx * dx + dy * dy);
            border[std::size_t(y * 24 + x) * 4 + 3] = std::uint8_t(d <= 8.0f && d > 5.0f ? 255 : d <= 5.0f ? 40 : 0);
        }
    const render::UiTexture artTexture = painter->make_texture(16, 16, art.data(), &error);
    const render::UiTexture frameTexture = painter->make_texture(24, 24, border.data(), &error);
    if (!artTexture.valid() || !frameTexture.valid()) return fail("pictures", error);

    DrawList list;
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        for (const int factor : {1, 2}) {
            const int width = kWidth * factor;
            const int height = kHeight * factor;
            icons.begin_frame();
            labels.clear();
            list.begin({width, height, float(factor)}, icons.white());
            Scene scene{theme, float(factor), list, icons, labels, artTexture.view, frameTexture.view};
            scene.record();
            if (list.dropped()) return fail("draw list", std::to_string(list.dropped()) + " shapes were dropped");
            if (!icons.flush(*painter, &error)) return fail("icon atlas", error);
            if (!painter->update_texture(labels.texture, 0, 0, kTextPage, kTextPage, labels.page.data(), 0, &error))
                return fail("label page", error);
            const std::string name =
                std::string("toolui_") + (theme.dark ? "dark" : "light") + "_" + std::to_string(factor) + "x.png";
            if (const int code = save(headless, *painter, list, width, height, out / name)) return code;
        }
    }

    // Every widget in every state.
    render::UiGlyphAtlas glyphs;
    std::vector<render::UiGlyphQuad> scratch;
    const Strings strings;
    const render::UiFont font = render::UiFont::system(SystemFontRole::Interface);
    for (const bool controls : {false, true}) {
        for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
            for (const int factor : {1, 2}) {
                const int width = toolui_gallery::kWidgetsWidth * factor;
                const int height = toolui_gallery::kWidgetsHeight * factor;
                // Every widget, and then the numbers, tabs and feedback ones on a page of their own.
                const std::string page = controls ? "controls" : "widgets";
                Ui ui(page, strings);
                ui.set_font(font);
                for (int pass = 0; pass < 3; ++pass) {
                    ui.begin({width, height, float(factor)}, theme);
                    if (controls)
                        toolui_gallery::controls_page(ui, artTexture.view);
                    else
                        toolui_gallery::widgets_page(ui);
                    ui.end();
                    if (!controls) ui.set_focus(toolui_gallery::kTypedIn);
                    if (controls && pass == 0) toolui_gallery::controls_act(ui);
                }
                if (!ui.errors().empty()) return fail("widgets", ui.errors()[0].to_string());
                icons.begin_frame();
                glyphs.begin_frame();
                list.begin({width, height, float(factor)}, icons.white());
                list.rect({0, 0, float(width), float(height)}, theme.color(ColorRole::Surface));
                paint(ui, list, icons, glyphs, scratch);
                if (list.dropped()) return fail("draw list", std::to_string(list.dropped()) + " shapes were dropped");
                if (!icons.flush(*painter, &error)) return fail("icon atlas", error);
                if (!glyphs.flush(*painter, &error)) return fail("glyph atlas", error);
                list.resolve_pages([&](int page) { return glyphs.view(page); });
                const std::string name =
                    "toolui_" + page + (theme.dark ? "_dark_" : "_light_") + std::to_string(factor) + "x.png";
                if (const int code = save(headless, *painter, list, width, height, out / name)) return code;
            }
        }
    }
    // The views of many rows.
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        for (const int factor : {1, 2}) {
            const int width = toolui_gallery::kViewsWidth * factor;
            const int height = toolui_gallery::kViewsHeight * factor;
            Ui ui("views", strings);
            ui.set_font(font);
            for (int pass = 0; pass < 4; ++pass) {
                ui.begin({width, height, float(factor)}, theme);
                toolui_gallery::views_page(ui, artTexture.view);
                ui.end();
                if (pass == 1) toolui_gallery::views_act(ui);
            }
            if (!ui.errors().empty()) return fail("views", ui.errors()[0].to_string());
            icons.begin_frame();
            glyphs.begin_frame();
            list.begin({width, height, float(factor)}, icons.white());
            list.rect({0, 0, float(width), float(height)}, theme.color(ColorRole::Surface));
            paint(ui, list, icons, glyphs, scratch);
            if (list.dropped()) return fail("draw list", std::to_string(list.dropped()) + " shapes were dropped");
            if (!icons.flush(*painter, &error)) return fail("icon atlas", error);
            if (!glyphs.flush(*painter, &error)) return fail("glyph atlas", error);
            list.resolve_pages([&](int page) { return glyphs.view(page); });
            const std::string name =
                std::string("toolui_views_") + (theme.dark ? "dark" : "light") + "_" + std::to_string(factor) + "x.png";
            if (const int code = save(headless, *painter, list, width, height, out / name)) return code;
        }
    }
    // What is built on the canvas: a node graph and a timeline.
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        for (const int factor : {1, 2}) {
            const int width = toolui_gallery::kCanvasWidth * factor;
            const int height = toolui_gallery::kCanvasHeight * factor;
            Ui ui("canvas", strings);
            ui.set_font(font);
            for (int pass = 0; pass < 3; ++pass) {
                ui.begin({width, height, float(factor)}, theme);
                toolui_gallery::canvas_page(ui);
                ui.end();
            }
            if (!ui.errors().empty()) return fail("canvas", ui.errors()[0].to_string());
            icons.begin_frame();
            glyphs.begin_frame();
            list.begin({width, height, float(factor)}, icons.white());
            list.rect({0, 0, float(width), float(height)}, theme.color(ColorRole::Surface));
            paint(ui, list, icons, glyphs, scratch);
            if (list.dropped()) return fail("draw list", std::to_string(list.dropped()) + " shapes were dropped");
            if (!icons.flush(*painter, &error)) return fail("icon atlas", error);
            if (!glyphs.flush(*painter, &error)) return fail("glyph atlas", error);
            list.resolve_pages([&](int page) { return glyphs.view(page); });
            const std::string name = std::string("toolui_canvas_") + (theme.dark ? "dark" : "light") + "_" +
                                     std::to_string(factor) + "x.png";
            if (const int code = save(headless, *painter, list, width, height, out / name)) return code;
        }
    }
    // What opens over the window: a menu, a drop-down, the search box, a popover with a sheet and a tooltip, a dialog,
    // the menu of a tab, a dialog whose buttons take two rows.
    constexpr const char* kScenes[] = {"menu", "dropdown", "search", "panels", "dialog", "tabmenu", "stacked"};
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        for (const int factor : {1, 2}) {
            for (int scene = 0; scene < int(std::size(kScenes)); ++scene) {
                const int width = toolui_gallery::kOverlaysWidth * factor;
                const int height = toolui_gallery::kOverlaysHeight * factor;
                Ui ui("overlays", strings);
                ui.set_font(font);
                toolui_gallery::OverlayScene overlay{toolui_gallery::OverlayScene::Scene(scene), {}, {}};
                for (int pass = 0; pass < toolui_gallery::kOverlayPasses; ++pass) {
                    ui.next_frame(double(pass), {width, height, float(factor)});  // a second apart: tooltips come
                    ui.begin({width, height, float(factor)}, theme);
                    overlay.declare(ui);
                    ui.end();
                    overlay.drive(ui, pass);
                }
                if (!ui.errors().empty()) return fail("overlays", ui.errors()[0].to_string());
                icons.begin_frame();
                glyphs.begin_frame();
                list.begin({width, height, float(factor)}, icons.white());
                list.rect({0, 0, float(width), float(height)}, theme.color(ColorRole::Surface));
                paint(ui, list, icons, glyphs, scratch);
                if (list.dropped()) return fail("draw list", std::to_string(list.dropped()) + " shapes were dropped");
                if (!icons.flush(*painter, &error)) return fail("icon atlas", error);
                if (!glyphs.flush(*painter, &error)) return fail("glyph atlas", error);
                list.resolve_pages([&](int page) { return glyphs.view(page); });
                const std::string name = std::string("toolui_") + kScenes[scene] + (theme.dark ? "_dark_" : "_light_") +
                                         std::to_string(factor) + "x.png";
                if (const int code = save(headless, *painter, list, width, height, out / name)) return code;
            }
        }
    }
    // The docked panels.
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        for (const int factor : {1, 2}) {
            const int width = toolui_gallery::kDockWidth * factor;
            const int height = toolui_gallery::kDockHeight * factor;
            Ui ui("dock", strings);
            ui.set_font(font);
            toolui_gallery::DockPage page;
            for (int pass = 0; pass < toolui_gallery::kDockPasses; ++pass) {
                ui.begin({width, height, float(factor)}, theme);
                page.declare(ui);
                ui.end();
                page.drive(ui, pass);
            }
            if (!ui.errors().empty()) return fail("dock", ui.errors()[0].to_string());
            icons.begin_frame();
            glyphs.begin_frame();
            list.begin({width, height, float(factor)}, icons.white());
            list.rect({0, 0, float(width), float(height)}, theme.color(ColorRole::Surface));
            paint(ui, list, icons, glyphs, scratch);
            if (list.dropped()) return fail("draw list", std::to_string(list.dropped()) + " shapes were dropped");
            if (!icons.flush(*painter, &error)) return fail("icon atlas", error);
            if (!glyphs.flush(*painter, &error)) return fail("glyph atlas", error);
            list.resolve_pages([&](int page_) { return glyphs.view(page_); });
            const std::string name =
                std::string("toolui_dock_") + (theme.dark ? "dark" : "light") + "_" + std::to_string(factor) + "x.png";
            if (const int code = save(headless, *painter, list, width, height, out / name)) return code;
        }
    }
    // The editor of several lines, also between the whole scales.
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        for (const float factor : {1.0f, 1.25f, 1.5f, 2.0f}) {
            const int width = int(float(toolui_gallery::kTextWidth) * factor);
            const int height = int(float(toolui_gallery::kTextHeight) * factor);
            Ui ui("text", strings);
            ui.set_font(font);
            ui.set_mono_font(render::UiFont::system(SystemFontRole::Monospace));
            toolui_gallery::text_page_states(ui, theme, width, height, factor);
            if (!ui.errors().empty()) return fail("text", ui.errors()[0].to_string());
            icons.begin_frame();
            glyphs.begin_frame();
            list.begin({width, height, factor}, icons.white());
            list.rect({0, 0, float(width), float(height)}, theme.color(ColorRole::Surface));
            paint(ui, list, icons, glyphs, scratch);
            if (list.dropped()) return fail("draw list", std::to_string(list.dropped()) + " shapes were dropped");
            if (!icons.flush(*painter, &error)) return fail("icon atlas", error);
            if (!glyphs.flush(*painter, &error)) return fail("glyph atlas", error);
            list.resolve_pages([&](int page) { return glyphs.view(page); });
            const char* size = factor == 1.0f ? "1x" : factor == 2.0f ? "2x" : factor == 1.5f ? "1_5x" : "1_25x";
            const std::string name =
                std::string("toolui_text_") + (theme.dark ? "dark" : "light") + "_" + size + ".png";
            if (const int code = save(headless, *painter, list, width, height, out / name)) return code;
        }
    }
    // The colour picker, the gradient editor and the plots.
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        for (const int factor : {1, 2}) {
            const int width = toolui_gallery::kPickersWidth * factor;
            const int height = toolui_gallery::kPickersHeight * factor;
            toolui_gallery::PickersPage page;
            Ui ui("pickers", strings);
            ui.set_font(font);
            for (int pass = 0; pass < toolui_gallery::kPickersPasses; ++pass) {
                ui.begin({width, height, float(factor)}, theme);
                page.declare(ui);
                ui.end();
                page.drive(ui, pass);
            }
            if (!ui.errors().empty()) return fail("pickers", ui.errors()[0].to_string());
            icons.begin_frame();
            glyphs.begin_frame();
            list.begin({width, height, float(factor)}, icons.white());
            list.rect({0, 0, float(width), float(height)}, theme.color(ColorRole::Surface));
            paint(ui, list, icons, glyphs, scratch);
            if (list.dropped()) return fail("draw list", std::to_string(list.dropped()) + " shapes were dropped");
            if (!icons.flush(*painter, &error)) return fail("icon atlas", error);
            if (!glyphs.flush(*painter, &error)) return fail("glyph atlas", error);
            list.resolve_pages([&](int index) { return glyphs.view(index); });
            const std::string name =
                std::string("toolui_pickers_") + (theme.dark ? "dark_" : "light_") + std::to_string(factor) + "x.png";
            if (const int code = save(headless, *painter, list, width, height, out / name)) return code;
        }
    }
    glyphs.release(*painter);
    painter->destroy_texture(artTexture);
    painter->destroy_texture(frameTexture);
    painter->destroy_texture(labels.texture);
    icons.release(*painter);
    painter.reset();
    return 0;
}

}  // namespace

int main(int argc, char** argv) {
    // argv is in the system's code page on Windows; the build directory the test passes is ASCII there, and a path typed
    // by hand works as long as that page can write it.
    const std::filesystem::path out = argc > 1 ? std::filesystem::path(argv[1]) : std::filesystem::path(".");
    std::error_code ec;
    std::filesystem::create_directories(out, ec);
    return run(out);
}
