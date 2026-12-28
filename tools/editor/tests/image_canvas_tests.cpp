// The Image panel's canvas picture without a window: what changed goes in, the texels come out of a recording store
// (image_picture.h), a stroke painted as it goes equals the stroke painted at once, and a frame of a gesture blends and sends
// only its rectangles whatever the number of layers (image_feed.h).
#include <algorithm>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <map>
#include <memory>

#include "doctest.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/tooling/asset_import.h"
#include "fa/tooling/image_paint.h"
#include "image_feed.h"
#include "image_model.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

// Textures that keep their texels, and what was sent to them.
struct FakeStore : PictureStore {
    struct Texture {
        int w = 0, h = 0;
        std::vector<std::uint8_t> rgba;
    };
    std::map<std::uint64_t, Texture> textures;
    std::uint64_t next = 0;
    std::size_t sent = 0, updates = 0;
    std::uint64_t make(int w, int h) override {
        textures[++next] = {w, h, std::vector<std::uint8_t>(std::size_t(w) * h * 4, 123)};
        return next;
    }
    void update(std::uint64_t id, int x, int y, int w, int h, const std::uint8_t* rgba, int bytesPerRow) override {
        Texture& t = textures.at(id);
        REQUIRE(x >= 0);
        REQUIRE(y >= 0);
        REQUIRE(x + w <= t.w);
        REQUIRE(y + h <= t.h);
        for (int row = 0; row < h; ++row)
            std::memcpy(&t.rgba[(std::size_t(y + row) * t.w + x) * 4], rgba + std::size_t(row) * bytesPerRow,
                        std::size_t(w) * 4);
        sent += std::size_t(w) * h;
        ++updates;
    }
    void destroy(std::uint64_t id) override { CHECK(textures.erase(id) == 1); }
    std::uint32_t view(std::uint64_t id) const override { return std::uint32_t(id); }

    // The picture the pieces draw, put back together; a pixel no piece covers stays (1, 2, 3, 4).
    Image drawn(const ImagePicture& picture) const {
        Image out;
        out.width = picture.width();
        out.height = picture.height();
        out.rgba.resize(std::size_t(out.width) * out.height * 4);
        for (std::size_t i = 0; i < out.rgba.size(); ++i) out.rgba[i] = std::uint8_t(1 + i % 4);
        std::vector<ImagePicture::Piece> pieces;
        picture.pieces({0, 0, out.width, out.height}, pieces);
        for (const ImagePicture::Piece& p : pieces) {
            const Texture& t = textures.at(p.view);
            const int x = int(std::lround(p.u0 * float(t.w))), y = int(std::lround(p.v0 * float(t.h)));
            for (int row = 0; row < p.rect.h; ++row)
                std::memcpy(&out.rgba[(std::size_t(p.rect.y + row) * out.width + p.rect.x) * 4],
                            &t.rgba[(std::size_t(y + row) * t.w + x) * 4], std::size_t(p.rect.w) * 4);
        }
        return out;
    }
};

Image noise(int w, int h, unsigned seed) {
    Image out;
    out.width = w;
    out.height = h;
    out.rgba.resize(std::size_t(w) * h * 4);
    unsigned s = seed;
    for (std::uint8_t& b : out.rgba) {
        s = s * 1103515245u + 12345u;
        b = std::uint8_t(s >> 16);
    }
    return out;
}

int worst_difference(const Image& a, const Image& b) {
    if (a.width != b.width || a.height != b.height || a.rgba.size() != b.rgba.size()) return 999;
    int worst = 0;
    for (std::size_t i = 0; i < a.rgba.size(); ++i) worst = std::max(worst, std::abs(int(a.rgba[i]) - int(b.rgba[i])));
    return worst;
}

struct Project {
    stdfs::path dir;
    CommandRegistry registry;
    std::unique_ptr<ImageModel> model;
    FakeStore store;
    std::unique_ptr<ImageFeed> feed;
    Project() {
        dir = fs::make_temp_dir("fa_image_canvas").value();
        register_asset_commands(registry, dir.string());
        model = std::make_unique<ImageModel>(
            dir.string(), [this](const std::string& name, const Json& args) { return registry.call(name, args); });
        feed = std::make_unique<ImageFeed>(store, false);
    }
    ~Project() {
        feed.reset();
        model.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    // Frames until nothing is left to send.
    int settle() {
        int frames = 0;
        while (feed->update(*model) && frames < 1000) ++frames;
        return frames;
    }
    Image exact() {
        ImageModel other(dir.string(),
                         [this](const std::string& name, const Json& args) { return registry.call(name, args); });
        REQUIRE(other.open(model->path()));
        return other.picture();
    }
    // The composite of the model as it is now, gesture and onion skin included, drawn apart from the shown picture.
    Image of_state() {
        ImagePictureJob job = model->picture_job();
        job.options.pictures = &job.pictures;
        job.options.keepProjectRoot = false;
        auto r = composite_image_document(job.doc, job.options);
        REQUIRE(r.ok());
        return std::move(r->image);
    }
};

constexpr const char* kDoc = "assets/art/c.image.json";

// `below` fills under an empty pixels layer "paint" (selected) and `above` translucent ones over it.
void make_layers(Project& p, int size, int below, int above) {
    Json layers = Json::array();
    for (int i = 0; i < below; ++i)
        layers.push_back(Json::object(
            {{"kind", "fill"}, {"name", "under" + std::to_string(i)}, {"color", "#20406080"}, {"width", size - i}}));
    CommandResult r = p.registry.call(
        "image.create", Json::object({{"path", kDoc}, {"width", size}, {"height", size}, {"layers", layers}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(p.model->open(kDoc));
    p.model->select_layer(std::to_string(below - 1));
    REQUIRE(p.model->add_layer("pixels").ok);
    for (int i = 0; i < above; ++i) {
        r = p.registry.call("image.layer.add",
                            Json::object({{"path", kDoc},
                                          {"layer", Json::object({{"kind", "fill"},
                                                                  {"name", "over" + std::to_string(i)},
                                                                  {"color", "#ff800020"},
                                                                  {"height", 40 + i}})}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
    REQUIRE(p.model->reload());
    p.model->select_layer(std::to_string(below));
    REQUIRE(p.model->layer(p.model->selected_layer())->name == "pixels");
}

ImageBrushSettings brush(double size) {
    ImageBrushSettings b;
    b.size = size;
    b.hardness = 0.5;
    b.opacity = 0.8;
    b.color = Color{0.9f, 0.1f, 0.2f, 1};
    return b;
}

}  // namespace

TEST_CASE("only the marked rectangles of the canvas picture reach the textures, a budget at a time") {
    FakeStore store;
    Image source = noise(1100, 700, 7);
    {
        ImagePicture picture(store, 512);
        picture.resize(source.width, source.height);
        CHECK(store.textures.size() == 6);  // 3 x 2 textures of at most 512
        std::vector<ImagePicture::Piece> pieces;
        picture.pieces({0, 0, 1100, 700}, pieces);
        CHECK(pieces.empty());  // nothing sent, nothing drawn
        picture.mark_all();
        CHECK(picture.upload(source, 1) == std::size_t(kImageTile) * kImageTile);  // at least one tile
        CHECK(picture.pending());
        while (picture.pending()) picture.upload(source, 100'000);
        CHECK(store.sent == std::size_t(1100) * 700);
        CHECK(worst_difference(store.drawn(picture), source) == 0);

        // a rectangle across four tiles and two textures: its texels and no more
        for (int y = 500; y < 520; ++y)
            for (int x = 500; x < 530; ++x) source.rgba[(std::size_t(y) * 1100 + x) * 4] ^= 0xFF;
        store.sent = 0;
        picture.mark({500, 500, 30, 20});
        CHECK(picture.upload(source, 1'000'000) == 600);
        CHECK(store.sent == 600);
        CHECK_FALSE(picture.pending());
        CHECK(worst_difference(store.drawn(picture), source) == 0);
        // only the visible part is drawn
        pieces.clear();
        picture.pieces({0, 0, 10, 10}, pieces);
        CHECK(pieces.size() == 1);

        // another size: the old textures go once the frame that drew them has passed
        picture.resize(8192, 16);
        CHECK(store.textures.size() == 6 + 16);
        picture.collect();
        CHECK(store.textures.size() == 16);
    }
    CHECK(store.textures.empty());
}

TEST_CASE("a stroke painted point by point is the stroke painted at once") {
    const Image base = noise(90, 60, 3);
    ImageSelection selection(90, 60, 255);
    for (int y = 0; y < 60; ++y)
        for (int x = 40; x < 50; ++x) selection.ref(x, y) = 100;
    const std::vector<std::pair<double, double>> points = {{5, 5},   {30.5, 12},  {31, 13}, {60, 50},
                                                           {20, 40}, {20, 40.25}, {85, 3}};
    TileGrid tiles;
    tiles.on = true;
    tiles.tw = 32;
    tiles.th = 24;
    for (const bool wrap : {false, true})
        for (const bool erase : {false, true})
            for (const double size : {1.0, 7.0, 40.0}) {
                INFO("wrap ", wrap, " erase ", erase, " size ", size);
                ImageBrush b;
                b.size = size;
                b.hardness = 0.3;
                b.opacity = 0.7;
                b.color = Color{0.2f, 0.8f, 0.4f, 0.9f};
                b.erase = erase;
                Image work = base;
                ImageStrokeRaster raster(base, 2, 1, b, &selection, wrap ? &tiles : nullptr);
                for (std::size_t n = 0; n < points.size(); ++n) {
                    const Image before = work;
                    const ImagePixelRect changed = raster.add(&points[n], 1, work);
                    Image whole = base;
                    const std::vector<std::pair<double, double>> so(points.begin(),
                                                                    points.begin() + std::ptrdiff_t(n) + 1);
                    const std::size_t stamps =
                        paint_image_stroke(whole, 2, 1, so, b, &selection, wrap ? &tiles : nullptr);
                    REQUIRE(worst_difference(work, whole) == 0);
                    CHECK(raster.stamps() == stamps);
                    for (int y = 0; y < 60; ++y)
                        for (int x = 0; x < 90; ++x)
                            if (x < changed.x || y < changed.y || x >= changed.x + changed.w ||
                                y >= changed.y + changed.h)
                                REQUIRE(std::memcmp(&before.rgba[(std::size_t(y) * 90 + x) * 4],
                                                    &work.rgba[(std::size_t(y) * 90 + x) * 4], 4) == 0);
                }
            }
}

TEST_CASE("a stroke between a hundred layers blends and sends its rectangle, and ends on the exact picture") {
    Project p;
    make_layers(p, 600, 60, 40);
    p.settle();
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), p.exact()) == 0);

    REQUIRE(p.model->begin_stroke(false, brush(24), 100, 20));
    p.store.sent = 0;
    p.feed->update(*p.model);
    CHECK(p.feed->live());
    for (int i = 1; i <= 10; ++i) {
        p.model->stroke_to(100 + i * 6, 20 + i * 4);
        CHECK_FALSE(p.feed->update(*p.model));
        CHECK(p.feed->blended_last_frame() > 0);
        CHECK(p.feed->blended_last_frame() < 60 * 60);
    }
    CHECK(p.store.sent < 40'000);
    // what is shown while painting is what the command writes, within the rounding of the last step
    const Image live = p.store.drawn(p.feed->picture());
    REQUIRE(p.model->end_stroke().ok);
    p.settle();
    const Image done = p.exact();
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), done) == 0);
    CHECK(worst_difference(live, done) <= 1);
}

TEST_CASE("a cancelled stroke gives the canvas its pixels back; an indexed layer paints by rectangles too") {
    Project p;
    make_layers(p, 300, 2, 2);
    p.settle();
    const Image before = p.store.drawn(p.feed->picture());
    REQUIRE(p.model->begin_stroke(false, brush(30), 50, 20));
    p.feed->update(*p.model);
    p.model->stroke_to(250, 30);
    p.settle();
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), before) > 20);
    p.model->cancel_stroke();
    p.settle();
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), before) == 0);

    Project q;
    CommandResult r = q.registry.call(
        "image.create",
        Json::object({{"path", kDoc},
                      {"width", 64},
                      {"height", 64},
                      {"palette", Json::array({"#000000", "#ffcc00"})},
                      {"layers", Json::array({Json::object({{"kind", "indexed"}, {"name", "ink"}})})}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(q.model->open(kDoc));
    q.model->select_layer("0");
    q.settle();
    ImageBrushSettings ink = brush(3);
    ink.paletteIndex = 1;
    REQUIRE(q.model->begin_stroke(false, ink, 4, 4));
    q.feed->update(*q.model);
    q.model->stroke_to(40, 9);
    q.settle();
    CHECK(q.feed->live());
    const Image live = q.store.drawn(q.feed->picture());
    REQUIRE(q.model->end_stroke().ok);
    q.settle();
    CHECK(worst_difference(live, q.exact()) == 0);
}

TEST_CASE("a stroke on an indexed layer that has pixels keeps them on screen while it goes") {
    Project p;
    CommandResult r = p.registry.call(
        "image.create",
        Json::object({{"path", kDoc},
                      {"width", 64},
                      {"height", 64},
                      {"palette", Json::array({"#000000", "#ffcc00"})},
                      {"layers", Json::array({Json::object({{"kind", "indexed"}, {"name", "ink"}})})}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(p.model->open(kDoc));
    p.model->select_layer("0");
    p.settle();
    ImageBrushSettings ink = brush(3);
    ink.paletteIndex = 1;
    // what the layer has: a line across the middle
    REQUIRE(p.model->begin_stroke(false, ink, 4, 32));
    p.model->stroke_to(60, 32);
    REQUIRE(p.model->end_stroke().ok);
    p.settle();
    REQUIRE(p.store.drawn(p.feed->picture()).rgba[(32 * 64 + 32) * 4 + 3] == 255);

    // Two segments in one frame, an angle around that line: the tile's box holds both and the middle, which neither crosses.
    REQUIRE(p.model->begin_stroke(false, ink, 4, 4));
    p.feed->update(*p.model);
    REQUIRE(p.feed->live());
    p.model->stroke_to(60, 4);
    p.model->stroke_to(60, 60);
    p.settle();
    const Image live = p.store.drawn(p.feed->picture());
    CHECK(live.rgba[(32 * 64 + 32) * 4 + 3] == 255);
    REQUIRE(p.model->end_stroke().ok);
    p.settle();
    CHECK(worst_difference(live, p.exact()) == 0);
}

TEST_CASE("an opaque stroke shows as the command writes it; a file changing around the layer makes a new stack") {
    Project p;
    make_layers(p, 120, 2, 2);
    const stdfs::path other = p.dir / "assets" / "art" / "other.png";
    const auto write = [&](const Image& img) {
        const std::vector<std::uint8_t> png = encode_png(img);
        std::ofstream out(other, std::ios::binary | std::ios::trunc);
        out.write(reinterpret_cast<const char*>(png.data()), static_cast<std::streamsize>(png.size()));
    };
    write(noise(120, 120, 7));
    CommandResult r = p.registry.call(
        "image.layer.add",
        Json::object(
            {{"path", kDoc},
             {"layer", Json::object({{"kind", "pixels"}, {"name", "other"}, {"source", "assets/art/other.png"}})}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(p.model->reload());
    p.model->select_layer("2");
    REQUIRE(p.model->layer("2")->name == "pixels");
    p.settle();

    ImageBrushSettings solid = brush(20);
    solid.hardness = 1;
    solid.opacity = 1;
    REQUIRE(p.model->begin_stroke(false, solid, 30, 30));
    p.feed->update(*p.model);
    p.model->stroke_to(90, 80);
    p.feed->update(*p.model);
    CHECK(p.feed->live());
    const Image live = p.store.drawn(p.feed->picture());
    REQUIRE(p.model->end_stroke().ok);
    p.settle();
    CHECK(worst_difference(live, p.exact()) <= 1);

    const std::string key = p.model->stack_key();
    REQUIRE_FALSE(key.empty());
    p.model->select_layer("0");
    p.model->select_layer("2");
    CHECK(p.model->stack_key() == key);  // nothing changed: the same stack
    Image flat;
    flat.width = flat.height = 120;
    flat.rgba.assign(std::size_t(120) * 120 * 4, 255);  // another size on disk, whatever the file clock says
    write(flat);
    REQUIRE(p.model->poll_external());
    p.model->select_layer("2");
    CHECK(p.model->stack_key() != key);
}

TEST_CASE("a layer the stack cannot hold is composed whole and still reaches the canvas; so does a moved layer") {
    Project p;
    make_layers(p, 200, 2, 0);
    REQUIRE(p.model->add_operation(p.model->selected_layer(), true, "outline").ok);
    CHECK(p.model->stack_key().empty());
    p.settle();
    REQUIRE(p.model->begin_stroke(false, brush(10), 50, 50));
    p.model->stroke_to(120, 60);
    p.settle();
    CHECK_FALSE(p.feed->live());
    const Image live = p.store.drawn(p.feed->picture());
    REQUIRE(p.model->end_stroke().ok);
    p.settle();
    CHECK(worst_difference(live, p.exact()) <= 1);

    p.model->select_layer("0");
    REQUIRE(p.model->begin_move());
    p.model->move_by(7, 9);
    p.settle();
    const Image moved = p.store.drawn(p.feed->picture());
    REQUIRE(p.model->end_move().ok);
    p.settle();
    CHECK(worst_difference(moved, p.exact()) <= 1);
}

TEST_CASE("onion skin turned on or off in the middle of a Transform is drawn at once") {
    Project p;
    make_layers(p, 64, 1, 0);
    REQUIRE(p.model->begin_stroke(false, brush(10), 10, 10));
    REQUIRE(p.model->end_stroke().ok);
    REQUIRE(p.model->add_frame(false).ok);  // an empty second frame, painted elsewhere
    p.model->select_layer("1");
    REQUIRE(p.model->begin_stroke(false, brush(10), 40, 40));
    REQUIRE(p.model->end_stroke().ok);
    p.settle();

    REQUIRE(p.model->begin_transform());
    p.settle();
    p.model->set_transform(1, 1, 0, false, false, 4, 0);
    p.settle();
    REQUIRE(p.feed->live());
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), p.of_state()) <= 1);

    p.model->set_onion(true);
    p.settle();
    CHECK_FALSE(p.feed->live());
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), p.of_state()) == 0);
    p.model->set_transform(1, 1, 0, false, false, 9, 3);
    p.settle();
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), p.of_state()) == 0);

    // and off again: the ghosts leave the whole canvas, not only the rectangles the Transform touches
    p.model->set_onion(false);
    p.settle();
    CHECK(p.feed->live());
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), p.of_state()) <= 1);
    p.model->cancel_transform();
    p.settle();
    CHECK(worst_difference(p.store.drawn(p.feed->picture()), p.of_state()) == 0);
}

TEST_CASE("a composite older than the one the model shows is dropped") {
    Project p;
    make_layers(p, 64, 2, 1);
    p.settle();
    ImagePictureJob old = p.model->picture_job();
    const Image oldPicture = p.of_state();
    REQUIRE(p.model->begin_stroke(false, brush(10), 30, 30));
    REQUIRE(p.model->end_stroke().ok);
    const Image shown = p.model->picture();  // drawn on the spot, ahead of the old job
    REQUIRE(worst_difference(shown, oldPicture) > 0);
    CHECK_FALSE(p.model->adopt_picture(old.serial, old.base, oldPicture));
    CHECK(worst_difference(p.model->shown_picture(), shown) == 0);
    ImagePictureJob now = p.model->picture_job();
    CHECK(p.model->adopt_picture(now.serial, now.base, shown));
}
