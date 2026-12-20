// M107.3e on a GPU: the VoxelVolume component drawn by the mesh pipeline (src/renderer_voxel.cpp). What is drawn, that a dig shows after
// the volume's update, that only the chunks that changed are uploaded again, that the level of detail follows the distance, that a
// transparent palette entry is blended, and that the picture does not depend on the number of job threads. The meshes themselves
// (chunks, LOD levels, the transparent split) are in engine/scene/tests/test_voxel_volume.cpp.
#include "test_util.h"

#include <cmath>
#include <vector>

#include "fa/core/jobs.h"
#include "fa/scene/voxel_doc.h"
#include "fa/scene/voxel_volume.h"

using namespace fa;
using namespace fa::test;

namespace {

Entity add_camera(World& w) {
    Entity cam = make(w, "cam", {0, 6, 0});
    w.get<Transform>(cam)->rotation = {-30, 0, 0};  // looks down at the ground block
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.farPlane = 500.0f;
    w.settings().ambientLight = Color{0.35f, 0.35f, 0.35f, 1};
    return cam;
}

Entity add_sun(World& w) {
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-55, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.4f;
    l.castShadows = false;
    return sun;
}

// A rolling block of ground, `size` cells of 0.25 m, deterministic (a column's height and colour come from its x and z), in front of the
// camera (6 m up, looking 30 degrees down). Its nearest corner is 5 m ahead, 1 m to the left.
Entity add_ground(World& w, VoxelCoord size, Vec3 at = {-1.0f, 0.0f, -5.0f}) {
    Entity e = make(w, "ground", at);
    VoxelVolume& v = w.add<VoxelVolume>(e);
    v.voxelSize = 0.25f;
    REQUIRE(voxel_volume_create(v, size).ok());
    for (int z = 0; z < size.z; ++z)
        for (int x = 0; x < size.x; ++x) {
            const int height = std::min(size.y, 4 + (x * 7 + z * 13) % 5 + (x / 9 + z / 7) % 3);
            for (int y = 0; y < height; ++y)
                REQUIRE(voxel_volume_set(v, {x, y, z}, std::uint8_t(1 + (x / 3 + z / 3 + y) % 6)).ok());
        }
    return e;
}

int differing(const Image& a, const Image& b) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (p.r != q.r || p.g != q.g || p.b != q.b) ++n;
        }
    return n;
}

Image render_empty(Gfx& g) {
    World e;
    add_camera(e);
    add_sun(e);
    return g.render(e);
}

// How many chunks of the volume have a mesh (each is one upload the first time it is drawn).
int meshed_chunks(const VoxelVolume& v) {
    int n = 0;
    for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) n += c.mesh ? 1 : 0;
    return n;
}

std::vector<std::uint32_t> versions(const VoxelVolume& v) {
    std::vector<std::uint32_t> out;
    for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) out.push_back(c.version);
    return out;
}

}  // namespace

TEST_CASE("voxel render: a volume is drawn, and a dig shows in the next picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image empty = render_empty(g);
    World w;
    add_camera(w);
    add_sun(w);
    Entity ground = add_ground(w, {40, 12, 40});
    const Image first = g.render(w);
    CHECK(differing(first, empty) > 2000);      // a good share of the 320 x 180 picture
    CHECK(differing(g.render(w), first) == 0);  // nothing changed: the same picture, nothing made again
    // a dig in the middle of the visible part
    VoxelVolume& v = *w.get<VoxelVolume>(ground);
    REQUIRE(voxel_volume_sphere(v, {12, 6, 12}, 6, 0).value() > 0);
    const Image dug = g.render(w);
    CHECK(differing(dug, first) > 200);
    // the volume goes away with its entity
    w.destroy(ground);
    w.flush();
    CHECK(differing(g.render(w), empty) == 0);
}

TEST_CASE("voxel render: a volume the simulation has updated once (a load and one step) is drawn in the first frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image empty = render_empty(g);
    World w;
    add_camera(w);
    add_sun(w);
    Entity ground = add_ground(w, {40, 12, 40});
    VoxelVolume& v = *w.get<VoxelVolume>(ground);
    // The fixed step's call: it only starts the jobs of a new volume, the next step adopts them.
    voxel_volume_update(v);
    REQUIRE(meshed_chunks(v) == 0);
    CHECK(differing(g.render(w), empty) > 2000);
    CHECK(meshed_chunks(v) > 0);
    w.destroy(ground);  // frees the chunks the renderer holds, for the tests after this one
    w.flush();
    g.render(w);
}

TEST_CASE(
    "voxel render: an edit uploads again only the chunks whose mesh changed, and a destroyed volume frees its chunks") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w);
    add_sun(w);
    Entity ground = add_ground(w, {70, 16, 40});  // 3 x 1 x 2 chunks
    VoxelVolume& v = *w.get<VoxelVolume>(ground);
    const std::uint64_t uploads0 = g.renderer.voxel_uploads();
    const std::size_t meshes0 = g.renderer.voxel_meshes();
    g.render(w);
    const int meshed = meshed_chunks(v);
    REQUIRE(meshed >= 4);
    CHECK(g.renderer.voxel_uploads() - uploads0 == std::uint64_t(meshed));
    CHECK(g.renderer.voxel_meshes() - meshes0 == std::size_t(meshed));
    g.render(w);
    CHECK(g.renderer.voxel_uploads() - uploads0 == std::uint64_t(meshed));  // a frame with no edit uploads nothing
    for (const VoxelCoord cell :
         {VoxelCoord{10, 3, 10}, VoxelCoord{31, 3, 10}}) {  // inside a chunk; on the border of two
        const std::vector<std::uint32_t> before = versions(v);
        const std::uint64_t uploadsBefore = g.renderer.voxel_uploads();
        REQUIRE(voxel_volume_set(v, cell, 0).value() == 1);
        g.render(w);
        const std::vector<std::uint32_t> after = versions(v);
        int changed = 0;
        for (std::size_t i = 0; i < after.size(); ++i) changed += after[i] != before[i] ? 1 : 0;
        CHECK(changed >= 1);
        CHECK(changed < meshed);
        CHECK(g.renderer.voxel_uploads() - uploadsBefore == std::uint64_t(changed));
    }
    // the renderer's asset cache emptied (a project reload): every chunk is uploaded again, none stays missing
    const std::uint64_t beforeClear = g.renderer.voxel_uploads();
    g.renderer.clear_asset_cache();
    g.render(w);
    CHECK(g.renderer.voxel_uploads() - beforeClear == std::uint64_t(meshed));
    w.destroy(ground);
    w.flush();
    g.render(w);
    CHECK(g.renderer.voxel_meshes() == meshes0);  // the chunks of a destroyed entity are freed with it
}

TEST_CASE("voxel render: two worlds one renderer draws alternately keep their chunks, and a destroyed volume frees "
          "only its own") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The edit world and a preview of the editor: entities with the same index and generation, so the same entity bits.
    World a, b;
    for (World* w : {&a, &b}) {
        add_camera(*w);
        add_sun(*w);
    }
    Entity groundA = add_ground(a, {40, 12, 40});
    Entity groundB = add_ground(b, {70, 16, 40}, {-1.0f, 0.0f, -6.0f});
    REQUIRE(groundA.bits() == groundB.bits());
    const std::uint64_t uploads0 = g.renderer.voxel_uploads();
    const std::size_t meshes0 = g.renderer.voxel_meshes();
    g.render(a);
    const std::uint64_t uploadsA = g.renderer.voxel_uploads() - uploads0;
    g.render(b);
    const std::uint64_t uploadsBoth = g.renderer.voxel_uploads() - uploads0;
    const std::size_t meshesBoth = g.renderer.voxel_meshes() - meshes0;
    REQUIRE(uploadsA > 0);
    REQUIRE(uploadsBoth > uploadsA);
    CHECK(meshesBoth == std::size_t(uploadsBoth));
    for (int i = 0; i < 4; ++i) {  // the same two, again and again: nothing is freed, nothing is uploaded
        g.render(a);
        g.render(b);
    }
    CHECK(g.renderer.voxel_uploads() - uploads0 == uploadsBoth);
    CHECK(g.renderer.voxel_meshes() - meshes0 == meshesBoth);
    // A's volume goes away: drawing A frees A's chunks and leaves B's.
    a.destroy(groundA);
    a.flush();
    g.render(a);
    CHECK(g.renderer.voxel_meshes() - meshes0 == meshesBoth - std::size_t(uploadsA));
    g.render(b);
    CHECK(g.renderer.voxel_uploads() - uploads0 == uploadsBoth);  // B's chunks were still there
    b.destroy(groundB);  // frees the chunks the renderer holds, for the tests after this one
    b.flush();
    g.render(b);
    CHECK(g.renderer.voxel_meshes() == meshes0);
}

TEST_CASE("voxel render: the level of detail follows the distance, one level for the whole volume") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto picture = [&](float distance, float z, std::uint64_t* uploads = nullptr) {
        World w;
        add_camera(w);
        add_sun(w);
        Entity ground = add_ground(w, {40, 12, 40}, {-1.0f, 0.0f, z});
        w.get<VoxelVolume>(ground)->lodDistances.push_back(distance);
        const std::uint64_t before = g.renderer.voxel_uploads();
        const Image img = g.render(w);
        if (uploads) *uploads = g.renderer.voxel_uploads() - before;
        return img;
    };
    // level 0 (the volume is nearer than 100 m) against level 1 (nearer than 1 m is never true: it is always the coarse one)
    std::uint64_t fine = 0, coarse = 0;
    const Image near = picture(100.0f, -5.0f, &fine);
    const Image far = picture(1.0f, -5.0f, &coarse);
    CHECK(differing(near, far) > 100);
    CHECK(fine > 0);
    CHECK(coarse > 0);
    // one volume, moved across the distance: the picture changes by the level (not only by the move), and the meshes are kept: going back
    // to the first level uploads nothing
    World w;
    add_camera(w);
    add_sun(w);
    Entity ground = add_ground(w, {40, 12, 40});
    w.get<VoxelVolume>(ground)->lodDistances.push_back(9.0f);  // the volume's box is 3 m from the camera, then 10.4 m
    const Image atFive = g.render(w);
    const std::uint64_t u1 = g.renderer.voxel_uploads();
    w.get<Transform>(ground)->position = {-1.0f, 0.0f, -20.0f};
    const Image atTwelve = g.render(w);
    const std::uint64_t u2 = g.renderer.voxel_uploads();
    CHECK(u2 > u1);  // the coarse meshes were uploaded when they were first drawn
    w.get<Transform>(ground)->position = {-1.0f, 0.0f, -5.0f};
    const Image back = g.render(w);
    CHECK(g.renderer.voxel_uploads() == u2);
    CHECK(differing(back, atFive) == 0);
    CHECK(differing(atTwelve, atFive) > 0);
}

TEST_CASE("voxel render: the level is picked by the distance to the volume's box, 0 for a camera inside it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // A volume 20 x 10 x 20 m with the camera (0, 6, 0) inside it, and its origin (the entity's position) 16 m from the camera: a level
    // that follows the origin would be the coarse one, the one that follows the box is the finest for any distance above 0.
    auto picture = [&](float distance) {
        World w;
        add_camera(w);
        add_sun(w);
        Entity ground = add_ground(w, {80, 40, 80}, {-10.0f, -2.0f, -10.0f});
        w.get<VoxelVolume>(ground)->lodDistances.push_back(distance);
        return g.render(w);
    };
    CHECK(differing(picture(5.0f), picture(100.0f)) == 0);
    CHECK(differing(picture(0.001f), picture(100.0f)) == 0);  // inside the box the distance is exactly 0
}

TEST_CASE("voxel render: two blended chunks of one volume sort by their own distance, from either side") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = fs::path_to_utf8(g.projectDir / fs::path_from_utf8("panes.voxel.json"));
    VoxelDoc doc = *make_voxel_doc({64, 16, 16});
    doc.frames.clear();
    doc.frames.push_back(VoxelFrame{});
    doc.grids.clear();
    VoxelGrid grid(64, 16, 16);  // two chunks along x; a red pane in the first one and a blue one in the second
    for (int y = 0; y < 16; ++y)
        for (int z = 0; z < 16; ++z) {
            grid.set(4, y, z, 1);
            grid.set(40, y, z, 2);
        }
    doc.grids.push_back(grid);
    doc.voxelSize = 0.25f;
    doc.palette[1] = VoxelColor{255, 0, 0, 255};
    doc.palette[2] = VoxelColor{0, 0, 255, 255};
    doc.materials[1].transparency = 0.5f;
    doc.materials[2].transparency = 0.5f;
    REQUIRE(fs::write_text(file, voxel_doc_to_json(doc).dump(2)).ok());
    clear_voxel_doc_cache();
    // The camera looks along the volume's x axis from one end, then from the other; the pane nearer to it is drawn over the other one.
    auto centre = [&](float x, float yaw) {
        World w;
        Entity cam = make(w, "cam", {x, 2.0f, 2.0f});
        w.get<Transform>(cam)->rotation = {0, yaw, 0};
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60;
        c.farPlane = 200.0f;
        w.settings().ambientLight = Color{1.0f, 1.0f, 1.0f, 1};
        Entity e = make(w, "panes", {0, 0, 0});
        w.add<VoxelVolume>(e).document = file;
        VoxelVolume& v = *w.get<VoxelVolume>(e);
        voxel_volume_ensure_built(v);
        int blended = 0;
        for (const VoxelChunkMesh& ch : voxel_volume_chunks(v)) blended += ch.transparent ? 1 : 0;
        CHECK(blended == 2);
        const Image img = g.render(w);
        return img.pixel(img.width / 2, img.height / 2);
    };
    const Color fromLeft = centre(-8.0f, -90.0f);  // the red pane (x = 1 m) is the nearer one
    const Color fromRight = centre(24.0f, 90.0f);  // the blue pane (x = 10 m) is the nearer one
    CHECK(fromLeft.r > fromLeft.b);
    CHECK(fromRight.b > fromRight.r);
    clear_voxel_doc_cache();
}

TEST_CASE("voxel render: a transparent palette entry is blended over what is behind it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string file = fs::path_to_utf8(g.projectDir / fs::path_from_utf8("glass.voxel.json"));
    auto make_doc = [&](float transparency) {
        VoxelDoc doc = *make_voxel_doc({24, 10, 24});
        doc.frames.clear();
        doc.frames.push_back(VoxelFrame{});
        doc.grids.clear();
        VoxelGrid grid(24, 10, 24);
        for (int z = 0; z < 24; ++z)
            for (int x = 0; x < 24; ++x) {
                grid.set(x, 0, z, 1);
            }
        for (int y = 1; y < 8; ++y)
            for (int x = 4; x < 20; ++x) grid.set(x, y, 4, 2);  // the pane: the cells nearest the camera
        for (int y = 1; y < 6; ++y)
            for (int x = 8; x < 14; ++x) grid.set(x, y, 14, 3);  // a solid block behind the pane
        doc.grids.push_back(grid);
        doc.voxelSize = 0.25f;
        doc.palette[1] = VoxelColor{90, 140, 70, 255};
        doc.palette[2] = VoxelColor{230, 60, 60, 255};
        doc.palette[3] = VoxelColor{240, 240, 80, 255};
        doc.materials[2].transparency = transparency;
        REQUIRE(fs::write_text(file, voxel_doc_to_json(doc).dump(2)).ok());
        clear_voxel_doc_cache();
    };
    auto picture = [&](float transparency, std::size_t* blended) {
        make_doc(transparency);
        World w;
        add_camera(w);
        add_sun(w);
        Entity e = make(w, "glass", {-1.5f, 0.0f, -9.0f});
        w.add<VoxelVolume>(e).document = file;
        if (blended) {
            std::size_t n = 0;
            const VoxelVolume& v = *w.get<VoxelVolume>(e);
            voxel_volume_ensure_built(*w.get<VoxelVolume>(e));
            for (const VoxelChunkMesh& c : voxel_volume_chunks(v)) n += c.transparent ? 1 : 0;
            *blended = n;
        }
        return g.render(w);
    };
    std::size_t solidChunks = 99, glassChunks = 0;
    const Image solid = picture(0.0f, &solidChunks);
    const Image glass = picture(0.7f, &glassChunks);
    CHECK(solidChunks == 0);
    CHECK(glassChunks > 0);
    CHECK(differing(solid, glass) > 150);
    clear_voxel_doc_cache();
}

TEST_CASE("voxel render: the picture is the same with no job pool, an inline one and 1 or 8 threads") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    struct Mode {
        const char* name;
        bool start;
        jobs::Settings settings;
    };
    std::vector<Mode> modes{{"stopped", false, {}}, {"inline", true, jobs::Settings::inline_jobs()}};
    if (jobs::threads_supported()) {
        modes.push_back({"1 worker", true, jobs::Settings::threads(1)});
        modes.push_back({"8 workers", true, jobs::Settings::threads(8)});
    }
    Image reference, referenceDug;
    bool have = false;
    for (const Mode& m : modes) {
        CAPTURE(m.name);
        if (m.start) {
            auto r = jobs::start(m.settings);
            REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        }
        World w;
        add_camera(w);
        add_sun(w);
        Entity ground = add_ground(w, {40, 12, 40});
        w.get<VoxelVolume>(ground)->lodDistances.push_back(9.0f);
        const Image img = g.render(w);
        // a dig, then the picture after it
        REQUIRE(voxel_volume_sphere(*w.get<VoxelVolume>(ground), {12, 6, 12}, 5, 0).value() > 0);
        const Image dug = g.render(w);
        if (m.start) jobs::stop();
        if (!have) {
            reference = img;
            referenceDug = dug;
            have = true;
            CHECK(differing(img, dug) > 100);
            continue;
        }
        CHECK(differing(img, reference) == 0);
        CHECK(differing(dug, referenceDug) == 0);
    }
}
