// model.compare_reference (docs/modeling/MODELING_GAME.md, "Compare with a reference picture") and the silhouette measuring behind it
// (fa/tooling/model_compare.h). The reference pictures are made in the test: from the same renderer, from a wider model, or as plain
// rectangles whose overlap is known by arithmetic.
#include <doctest.h>

#include <algorithm>
#include <fstream>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_compare.h"
#include "fa/tooling/model_view.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kPersonPath = "assets/models/person.model.json";
// A figure of boxes: a head, a torso and two legs, so the bands of its height differ.
const char* kPerson = R"({"format":"factoria.model/1","nodes":[
    {"op":"sphere","radius":0.15,"position":[0,1.55,0]},
    {"op":"box","size":[0.5,0.7,0.3],"position":[0,1.1,0]},
    {"op":"box","size":[0.2,0.75,0.2],"position":[-0.13,0.375,0]},
    {"op":"box","size":[0.2,0.75,0.2],"position":[0.13,0.375,0]}]})";
// The same figure with a much wider torso.
const char* kWideTorso = R"({"format":"factoria.model/1","nodes":[
    {"op":"sphere","radius":0.15,"position":[0,1.55,0]},
    {"op":"box","size":[1.0,0.7,0.3],"position":[0,1.1,0]},
    {"op":"box","size":[0.2,0.75,0.2],"position":[-0.13,0.375,0]},
    {"op":"box","size":[0.2,0.75,0.2],"position":[0.13,0.375,0]}]})";
// The same figure twice as big.
const char* kBigPerson = R"({"format":"factoria.model/1","nodes":[
    {"op":"sphere","radius":0.3,"position":[0,3.1,0]},
    {"op":"box","size":[1.0,1.4,0.6],"position":[0,2.2,0]},
    {"op":"box","size":[0.4,1.5,0.4],"position":[-0.26,0.75,0]},
    {"op":"box","size":[0.4,1.5,0.4],"position":[0.26,0.75,0]}]})";
const char* kBoxPath = "assets/models/slab.model.json";
const char* kSlab = R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[1,2,0.5],"position":[0,1,0]}]})";

void write_doc(const AssetsProject& p, const char* rel, const char* text) {
    std::filesystem::create_directories(p.file(rel).parent_path());
    std::ofstream(p.file(rel), std::ios::binary) << text;
}

MeshData built_mesh(const char* text) {
    auto doc = parse_model_doc(parse_json(text, "t").value(), "t.model.json");
    REQUIRE(doc.ok());
    auto b = evaluate_model(*doc);
    REQUIRE(b.ok());
    return std::move(b->data);
}

SilhouetteMask front_mask(const char* text, int side, double yaw = 0) {
    const MeshData mesh = built_mesh(text);
    ModelViewItem item;
    item.mesh = &mesh;
    const std::vector<ModelViewItem> items = {item};
    const ModelViewFrame frame = frame_model_items(items);
    ModelViewOptions o;
    o.width = o.height = side;
    o.yawDeg = yaw;
    o.pitchDeg = 0;
    o.orthographic = true;
    o.center = frame.center;
    o.radius = frame.radius;
    return model_silhouette(items, o);
}

constexpr Rgba kShape{60, 80, 200, 255};

// A reference picture of a mask: the shape on a transparent background (`alpha`) or on a flat grey one.
Image picture_of(const SilhouetteMask& m, bool alpha) {
    Image img = make_image(m.width, m.height, alpha ? Rgba{0, 0, 0, 0} : Rgba{240, 240, 240, 255});
    for (int y = 0; y < m.height; ++y)
        for (int x = 0; x < m.width; ++x)
            if (m.inside[std::size_t(y) * std::size_t(m.width) + std::size_t(x)]) fill_rect(img, x, y, 1, 1, kShape);
    return img;
}

SilhouetteMask rectangle_mask(int w, int h, int x, int y, int rw, int rh) {
    SilhouetteMask m;
    m.width = w;
    m.height = h;
    m.inside.assign(std::size_t(w) * std::size_t(h), 0);
    for (int j = y; j < y + rh; ++j)
        for (int i = x; i < x + rw; ++i) m.inside[std::size_t(j) * std::size_t(w) + std::size_t(i)] = 1;
    return m;
}

Image load_picture(const Json& result) {
    REQUIRE(result.contains("$image"));
    auto img = load_image(result["$image"]["path"].get<std::string>());
    REQUIRE_MESSAGE(img.ok(), (img.ok() ? std::string() : img.error().message));
    return std::move(*img);
}

std::size_t pixels_of(const Image& img, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    std::size_t n = 0;
    for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4)
        n += img.rgba[i] == r && img.rgba[i + 1] == g && img.rgba[i + 2] == b;
    return n;
}

const Json& region_of(const Json& result, const char* name) {
    for (const Json& r : result["regions"])
        if (r["name"] == name) return r;
    FAIL("no region " << name);
    return result;
}

}  // namespace

TEST_CASE("model.compare_reference: a reference drawn from the same model matches it") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    write_png(p.file("references/person.png"), picture_of(front_mask(kPerson, 300), true));
    const Json r = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/person.png"}});
    CHECK(r["complete"] == true);
    CHECK(r["view"]["name"] == "front");
    CHECK(r["view"]["orthographic"] == true);
    CHECK(r["reference"]["shapeFrom"] == "alpha");
    CHECK(r["silhouette"]["overlap"].get<double>() > 0.97);
    CHECK(r["silhouette"]["modelOnly"].get<double>() < 0.02);
    CHECK(r["silhouette"]["referenceOnly"].get<double>() < 0.02);
    CHECK(r["contour"]["meanDistance"].get<double>() < 0.01);
    CHECK(r["contour"]["maxDistance"].get<double>() < 0.04);
    REQUIRE(r["regions"].size() == 4);
    CHECK(r["regions"][0]["name"] == "head");
    CHECK(r["regions"][3]["name"] == "feet");
    for (const Json& region : r["regions"]) {
        CHECK(region["measured"] == true);
        CHECK(region["overlap"].get<double>() > 0.9);
        CHECK(region["angleMeasured"] == true);
        CHECK(region["contourAngleDeg"].get<double>() < 25.0);
    }
    CHECK(r["legend"].get<std::string>().find("orange") != std::string::npos);
    CHECK(r["$image"]["temporary"] == true);
    const Image pic = load_picture(r);
    CHECK(pic.width == r["picture"]["width"].get<int>());
    // the picture is almost all "both" (light grey), with the swatches of the legend in the three colours
    CHECK(pixels_of(pic, 205, 208, 214) > 20000);
    CHECK(r["nextSteps"].size() >= 1);
}

TEST_CASE(
    "model.compare_reference: a project folder with an accent: the picture's path is UTF-8 text that names the file") {
    // projectDir is a native string (path.string(), like argv); the `$image` path is JSON text (path_to_utf8) that path_from_utf8 reads back.
    TempDir tmp;
    const std::filesystem::path root = tmp.path / std::filesystem::path(u8"juego-\u00f1\u00e9 \u00e0");
    std::filesystem::create_directories(root);
    CommandRegistry registry;
    register_asset_commands(registry, root.string());
    std::filesystem::create_directories(root / "assets" / "models");
    std::ofstream(root / kPersonPath, std::ios::binary) << kPerson;
    write_png(root / "references" / "person.png", picture_of(front_mask(kPerson, 200), true));
    const CommandResult r =
        registry.call("model.compare_reference", Json{{"path", kPersonPath}, {"image", "references/person.png"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["complete"] == true);
    const std::string text = r.result["$image"]["path"].get<std::string>();
    CHECK(is_valid_utf8(text));
    const std::filesystem::path file = fs::path_from_utf8(text);
    CHECK(std::filesystem::exists(file));
    CHECK(file.parent_path().parent_path().parent_path().filename() ==
          root.filename());  // <root>/.factoria/screenshots/<file>
    CHECK(load_image(text).ok());
}

TEST_CASE("model.compare_reference: the same call gives the same numbers and the same picture") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    write_png(p.file("references/wide.png"), picture_of(front_mask(kWideTorso, 280), true));
    const Json a = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/wide.png"}});
    const Json b = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/wide.png"}});
    CHECK(a["silhouette"] == b["silhouette"]);
    CHECK(a["contour"] == b["contour"]);
    CHECK(a["regions"] == b["regions"]);
    const Image pa = load_picture(a), pb = load_picture(b);
    CHECK(pa.rgba == pb.rgba);
}

TEST_CASE("model.compare_reference: a wider torso lowers the overlap and shows in the band where it is") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    write_png(p.file("references/same.png"), picture_of(front_mask(kPerson, 300), true));
    write_png(p.file("references/wide.png"), picture_of(front_mask(kWideTorso, 300), true));
    const Json same = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/same.png"}});
    const Json wide = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/wide.png"}});
    CHECK(wide["silhouette"]["overlap"].get<double>() < same["silhouette"]["overlap"].get<double>() - 0.1);
    CHECK(wide["silhouette"]["referenceOnly"].get<double>() > 0.1);  // the reference is the wider one
    CHECK(wide["silhouette"]["modelOnly"].get<double>() < wide["silhouette"]["referenceOnly"].get<double>());
    CHECK(wide["contour"]["meanDistance"].get<double>() > same["contour"]["meanDistance"].get<double>());
    // the torso is in the upper band (20 - 55%) and the head and the feet are unchanged
    const double upper = region_of(wide, "upper")["overlap"].get<double>();
    CHECK(upper < 0.8);
    CHECK(upper < region_of(wide, "head")["overlap"].get<double>());
    CHECK(upper < region_of(wide, "feet")["overlap"].get<double>());
    CHECK(region_of(wide, "feet")["overlap"].get<double>() > 0.9);
    // and the picture marks the extra width in the colour of "reference only"
    const Image pic = load_picture(wide);
    CHECK(pixels_of(pic, 60, 150, 255) > 2000);
    // the step says it
    CHECK(has_text(wide["nextSteps"], "\"upper\""));
    CHECK(has_text(wide["nextSteps"], "narrower than the reference"));
}

TEST_CASE("model.compare_reference: the size of the reference picture does not matter, the proportions do") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    write_png(p.file("references/big.png"), picture_of(front_mask(kBigPerson, 500), true));
    write_png(p.file("references/small.png"), picture_of(front_mask(kPerson, 120), true));
    const Json big = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/big.png"}});
    const Json small = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/small.png"}});
    CHECK(big["silhouette"]["overlap"].get<double>() > 0.95);
    CHECK(small["silhouette"]["overlap"].get<double>() > 0.9);
    CHECK(big["alignment"]["commonHeight"].get<int>() > 0);
    CHECK(big["alignment"]["referenceScale"].get<double>() != small["alignment"]["referenceScale"].get<double>());
}

TEST_CASE("model.compare_reference: a picture with alpha and one on a flat background give the same numbers") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    const SilhouetteMask mask = front_mask(kWideTorso, 300);
    write_png(p.file("references/alpha.png"), picture_of(mask, true));
    write_png(p.file("references/flat.png"), picture_of(mask, false));
    const Json alpha = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/alpha.png"}});
    const Json flat = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/flat.png"}});
    CHECK(alpha["reference"]["shapeFrom"] == "alpha");
    CHECK(flat["reference"]["shapeFrom"] == "background");
    CHECK(flat["reference"]["background"] == Json::array({240, 240, 240}));
    CHECK(flat["reference"]["tolerance"].get<int>() > 0);
    CHECK(alpha["silhouette"] == flat["silhouette"]);
    CHECK(alpha["contour"] == flat["contour"]);
    CHECK(alpha["regions"] == flat["regions"]);
}

TEST_CASE("model.compare_reference: rectangles whose overlap is known") {
    AssetsProject p;
    write_doc(p, kBoxPath, kSlab);  // seen from the front: 1 wide, 2 tall
    // the same proportions in another size: a match
    write_png(p.file("references/same.png"), picture_of(rectangle_mask(300, 300, 100, 50, 100, 200), false));
    // 1.5 times as wide at the same height: the model covers 2/3 of the reference
    write_png(p.file("references/wider.png"), picture_of(rectangle_mask(300, 300, 75, 50, 150, 200), false));
    const Json same = p.ok("model.compare_reference", {{"path", kBoxPath}, {"image", "references/same.png"}});
    CHECK(same["silhouette"]["overlap"].get<double>() > 0.97);
    CHECK(same["contour"]["meanDistance"].get<double>() < 0.01);
    const Json wider = p.ok("model.compare_reference", {{"path", kBoxPath}, {"image", "references/wider.png"}});
    CHECK(wider["silhouette"]["overlap"].get<double>() == doctest::Approx(2.0 / 3.0).epsilon(0.02));
    CHECK(wider["silhouette"]["referenceOnly"].get<double>() == doctest::Approx(1.0 / 3.0).epsilon(0.03));
    CHECK(wider["silhouette"]["modelOnly"].get<double>() < 0.02);
    // the outlines run the same way (up and down) on the sides, the top and the bottom edges are across none: small angles
    CHECK(region_of(wider, "upper")["contourAngleDeg"].get<double>() < 30.0);
    CHECK(has_text(wider["nextSteps"], "narrower than the reference"));
    // with a view the reference does not show, the same model gives another silhouette (its side is 0.5 wide)
    const Json side =
        p.ok("model.compare_reference", {{"path", kBoxPath}, {"image", "references/same.png"}, {"view", "left"}});
    CHECK(side["view"]["yaw"].get<double>() == 90.0);
    CHECK(side["silhouette"]["overlap"].get<double>() < 0.6);
}

TEST_CASE("model.compare_reference: a view is a name or {yaw, pitch, orthographic}") {
    AssetsProject p;
    write_doc(p, kBoxPath, kSlab);
    write_png(p.file("references/r.png"), picture_of(rectangle_mask(200, 200, 50, 20, 100, 160), false));
    const Json custom =
        p.ok("model.compare_reference", {{"path", kBoxPath},
                                         {"image", "references/r.png"},
                                         {"view", {{"yaw", 20}, {"pitch", 10}, {"orthographic", false}}}});
    CHECK(custom["view"]["name"] == "custom");
    CHECK(custom["view"]["yaw"].get<double>() == 20.0);
    CHECK(custom["view"]["pitch"].get<double>() == 10.0);
    CHECK(custom["view"]["orthographic"] == false);
    CHECK(custom["complete"] == true);
    for (const char* name : {"front", "back", "left", "right", "three_quarter", "top"}) {
        CAPTURE(name);
        const Json r =
            p.ok("model.compare_reference", {{"path", kBoxPath}, {"image", "references/r.png"}, {"view", name}});
        CHECK(r["view"]["name"] == name);
        CHECK(r["complete"] == true);
    }
}

TEST_CASE("model.compare_reference: your own regions") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    write_png(p.file("references/person.png"), picture_of(front_mask(kPerson, 300), true));
    const Json r = p.ok("model.compare_reference",
                        {{"path", kPersonPath},
                         {"image", "references/person.png"},
                         {"regions", Json::array({{{"name", "top half"}, {"from", 0}, {"to", 0.5}},
                                                  {{"name", "bottom half"}, {"from", 0.5}, {"to", 1}}})}});
    REQUIRE(r["regions"].size() == 2);
    CHECK(r["regions"][0]["name"] == "top half");
    CHECK(r["regions"][1]["from"].get<double>() == 0.5);
    CHECK(r["regions"][1]["overlap"].get<double>() > 0.9);
}

TEST_CASE("model.compare_reference: a reference with no shape is incomplete, with the reason, never a pass") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    write_png(p.file("references/transparent.png"), make_image(100, 100, {0, 0, 0, 0}));
    write_png(p.file("references/blank.png"), make_image(100, 100, {240, 240, 240, 255}));
    Image gradient = make_image(100, 100, {0, 0, 0, 255});
    for (int y = 0; y < 100; ++y)
        for (int x = 0; x < 100; ++x)
            fill_rect(gradient, x, y, 1, 1,
                      {std::uint8_t(x * 2 + y), std::uint8_t(y * 2), std::uint8_t(255 - x * 2), 255});
    write_png(p.file("references/gradient.png"), gradient);
    for (const char* name : {"transparent", "blank", "gradient"}) {
        CAPTURE(name);
        const Json r = p.ok("model.compare_reference",
                            {{"path", kPersonPath}, {"image", std::string("references/") + name + ".png"}});
        CHECK(r["complete"] == false);
        CHECK_FALSE(r["reason"].get<std::string>().empty());
        CHECK(r["silhouette"]["measured"] == false);
        CHECK_FALSE(r["silhouette"].contains("overlap"));
        CHECK(r["contour"]["measured"] == false);
        CHECK(r["regions"].empty());
        CHECK(r["$image"]["path"].is_string());  // the picture still shows the model
    }
    const Json blank = p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/blank.png"}});
    CHECK(blank["reason"].get<std::string>().find("background colour") != std::string::npos);
    const Json gradient2 =
        p.ok("model.compare_reference", {{"path", kPersonPath}, {"image", "references/gradient.png"}});
    CHECK(gradient2["reason"].get<std::string>().find("flat colour") != std::string::npos);
}

TEST_CASE("model.compare_reference: a model that renders nothing is incomplete") {
    const SilhouetteMask reference = rectangle_mask(100, 100, 20, 20, 40, 60);
    const ModelCompareResult r = compare_silhouettes(SilhouetteMask{}, reference, default_model_compare_bands());
    CHECK_FALSE(r.complete);
    CHECK(r.reason.find("model renders nothing") != std::string::npos);
    CHECK(r.regions.empty());
    CHECK(r.frameWidth > 0);  // the picture still shows the reference
    const ModelCompareResult none =
        compare_silhouettes(SilhouetteMask{}, SilhouetteMask{}, default_model_compare_bands());
    CHECK_FALSE(none.complete);
    CHECK(none.cells.empty());
}

TEST_CASE("reference silhouette: the largest shape is kept, a big picture is reduced") {
    Image img = make_image(200, 100, {255, 255, 255, 255});
    fill_rect(img, 10, 10, 60, 80, {20, 20, 20, 255});
    fill_rect(img, 120, 40, 10, 10, {20, 20, 20, 255});
    const ReferenceSilhouette r = reference_silhouette(img);
    REQUIRE(r.measured);
    CHECK(r.source == "background");
    CHECK(r.otherShapes == 1);
    CHECK(r.mask.count() == 60u * 80u);
    CHECK(r.reducedBy == 1);

    Image wide = make_image(kReferenceMaxSide * 2 + 5, 40, {255, 255, 255, 255});
    fill_rect(wide, 100, 5, 1000, 30, {0, 0, 0, 255});
    const ReferenceSilhouette big = reference_silhouette(wide);
    REQUIRE(big.measured);
    CHECK(big.reducedBy == 3);
    CHECK(big.mask.width == (wide.width + 2) / 3);
}

TEST_CASE("model.compare_reference: very different widths stay inside the frame") {
    const ModelCompareResult r =
        compare_silhouettes(rectangle_mask(3000, 100, 0, 0, 3000, 100), rectangle_mask(40, 400, 0, 0, 40, 400),
                            default_model_compare_bands());
    CHECK(r.complete);
    CHECK(r.frameWidth <= 1536 + 16);
    CHECK(r.commonHeight >= 16);
    CHECK(r.commonHeight < 320);
    CHECK(r.overlap < 0.1);
}

TEST_CASE("model.compare_reference: mistakes say what is wrong and what was meant") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    write_png(p.file("references/person.png"), picture_of(front_mask(kPerson, 100), true));
    auto missing = p.call("model.compare_reference", {{"path", kPersonPath}, {"image", "references/persn.png"}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error["code"] == "not_found");
    CHECK(missing.error["hint"].get<std::string>().find("references/person.png") != std::string::npos);

    auto noImage = p.call("model.compare_reference", {{"path", kPersonPath}});
    REQUIRE_FALSE(noImage.ok);
    CHECK(noImage.error["code"] == "invalid_arguments");
    CHECK(noImage.error["message"].get<std::string>().find("image") != std::string::npos);

    auto badView = p.call("model.compare_reference",
                          {{"path", kPersonPath}, {"image", "references/person.png"}, {"view", "fron"}});
    REQUIRE_FALSE(badView.ok);
    CHECK(badView.error["code"] == "invalid_arguments");
    CHECK(badView.error["message"].get<std::string>().find("/view") != std::string::npos);
    CHECK(badView.error["hint"].get<std::string>().find("front") != std::string::npos);

    auto badPitch = p.call("model.compare_reference",
                           {{"path", kPersonPath}, {"image", "references/person.png"}, {"view", {{"pitch", 120}}}});
    REQUIRE_FALSE(badPitch.ok);
    CHECK(badPitch.error["message"].get<std::string>().find("/view/pitch") != std::string::npos);

    auto badRegion =
        p.call("model.compare_reference", {{"path", kPersonPath},
                                           {"image", "references/person.png"},
                                           {"regions", Json::array({{{"name", "x"}, {"from", 0.6}, {"to", 0.4}}})}});
    REQUIRE_FALSE(badRegion.ok);
    CHECK(badRegion.error["message"].get<std::string>().find("/regions/0") != std::string::npos);

    auto twice =
        p.call("model.compare_reference", {{"path", kPersonPath},
                                           {"image", "references/person.png"},
                                           {"regions", Json::array({{{"name", "x"}, {"from", 0}, {"to", 0.4}},
                                                                    {{"name", "x"}, {"from", 0.4}, {"to", 1}}})}});
    REQUIRE_FALSE(twice.ok);
    CHECK(twice.error["message"].get<std::string>().find("/regions/1/name") != std::string::npos);

    auto notPicture =
        p.call("model.compare_reference", {{"path", kPersonPath}, {"image", "assets/models/person.model.json"}});
    REQUIRE_FALSE(notPicture.ok);
    CHECK(notPicture.error["code"] == "invalid_argument");

    auto unknown = p.call("model.compare_reference",
                          {{"path", kPersonPath}, {"image", "references/person.png"}, {"vew", "front"}});
    REQUIRE_FALSE(unknown.ok);
    CHECK(unknown.error["hint"].get<std::string>().find("view") != std::string::npos);

    auto noModel = p.call("model.compare_reference",
                          {{"path", "assets/models/persn.model.json"}, {"image", "references/person.png"}});
    REQUIRE_FALSE(noModel.ok);
    CHECK(noModel.error["code"] == "not_found");
}

TEST_CASE("model.compare_reference: `out` keeps the difference picture, and does not replace a file unasked") {
    AssetsProject p;
    write_doc(p, kPersonPath, kPerson);
    write_png(p.file("references/wide.png"), picture_of(front_mask(kWideTorso, 200), true));
    const Json r = p.ok("model.compare_reference",
                        {{"path", kPersonPath}, {"image", "references/wide.png"}, {"out", "docs/review/compare.png"}});
    CHECK(r["written"] == "docs/review/compare.png");
    CHECK_FALSE(r["$image"].contains("temporary"));
    CHECK(p.exists("docs/review/compare.png"));
    auto again = p.call("model.compare_reference",
                        {{"path", kPersonPath}, {"image", "references/wide.png"}, {"out", "docs/review/compare.png"}});
    REQUIRE_FALSE(again.ok);
    CHECK(again.error["code"] == "exists");
    p.ok("model.compare_reference", {{"path", kPersonPath},
                                     {"image", "references/wide.png"},
                                     {"out", "docs/review/compare.png"},
                                     {"overwrite", true}});
    auto badOut = p.call("model.compare_reference",
                         {{"path", kPersonPath}, {"image", "references/wide.png"}, {"out", "docs/review/compare.jpg"}});
    REQUIRE_FALSE(badOut.ok);
    CHECK(badOut.error["code"] == "invalid_argument");
}

TEST_CASE("model.compare_reference: a document given inline is compared like a file") {
    AssetsProject p;
    write_png(p.file("references/slab.png"), picture_of(rectangle_mask(200, 300, 50, 50, 100, 200), false));
    const Json r =
        p.ok("model.compare_reference", {{"document", Json::parse(kSlab)}, {"image", "references/slab.png"}});
    CHECK(r["path"] == "document");
    CHECK(r["silhouette"]["overlap"].get<double>() > 0.97);
}

TEST_CASE(
    "model.compare_reference: pieces of the reference that do not touch the main shape are counted, not measured") {
    AssetsProject p;
    write_doc(p, kBoxPath, kSlab);
    Image img = picture_of(rectangle_mask(300, 300, 100, 50, 100, 200), false);
    fill_rect(img, 10, 10, 20, 20, kShape);  // a signature in a corner
    write_png(p.file("references/signed.png"), img);
    const Json r = p.ok("model.compare_reference", {{"path", kBoxPath}, {"image", "references/signed.png"}});
    CHECK(r["reference"]["otherShapesIgnored"] == 1);
    CHECK(r["silhouette"]["overlap"].get<double>() > 0.97);
}

TEST_CASE("model.compare_reference: a few soft edge pixels on an opaque picture do not make it an alpha picture") {
    AssetsProject p;
    write_doc(p, kBoxPath, kSlab);
    Image img = picture_of(rectangle_mask(300, 300, 100, 50, 100, 200), false);
    for (int i = 0; i < 4; ++i) fill_rect(img, 98, 60 + i, 1, 1, {240, 240, 240, 100});  // soft pixels beside the shape
    write_png(p.file("references/soft.png"), img);
    const Json r = p.ok("model.compare_reference", {{"path", kBoxPath}, {"image", "references/soft.png"}});
    CHECK(r["reference"]["shapeFrom"] == "background");
    CHECK(r["complete"] == true);
    CHECK(r["silhouette"]["overlap"].get<double>() > 0.97);

    // a picture whose background is transparent is read by its alpha
    Image cut = picture_of(rectangle_mask(300, 300, 100, 50, 100, 200), true);
    const ReferenceSilhouette alpha = reference_silhouette(cut);
    CHECK(alpha.source == "alpha");
}

TEST_CASE("model.compare_reference: a shape that fills the picture has no background to be cut from: not measured") {
    AssetsProject p;
    write_doc(p, kBoxPath, kSlab);
    // all opaque shape except half of the top row, which is transparent: 0.5% of the picture, 12% of its border
    Image img = make_image(100, 100, {20, 20, 20, 255});
    fill_rect(img, 0, 0, 50, 1, {0, 0, 0, 0});
    const ReferenceSilhouette shape = reference_silhouette(img);
    CHECK_FALSE(shape.measured);
    CHECK(shape.source == "alpha");
    CHECK(shape.reason.find("covers") != std::string::npos);
    CHECK(shape.reason.find("margin") != std::string::npos);
    write_png(p.file("references/full.png"), img);
    const Json r = p.ok("model.compare_reference", {{"path", kBoxPath}, {"image", "references/full.png"}});
    CHECK(r["complete"] == false);
    CHECK(r["silhouette"]["measured"] == false);
    CHECK(r["reason"].get<std::string>().find("margin") != std::string::npos);
}

TEST_CASE("model.compare_reference: a tight crop is told apart from a patterned background by its message") {
    // the shape fills the top 40 rows: 45% of the border is shape, so the median is the background and more than a quarter differs
    Image img = make_image(100, 100, {240, 240, 240, 255});
    fill_rect(img, 0, 0, 100, 40, {20, 20, 20, 255});
    const ReferenceSilhouette r = reference_silhouette(img);
    CHECK_FALSE(r.measured);
    CHECK(r.reason.find("not a flat colour") != std::string::npos);
    CHECK(r.reason.find("cropped so tight") != std::string::npos);
    CHECK(r.reason.find("margin") != std::string::npos);
}

TEST_CASE("model.compare_reference: `knobs` change the silhouette and are listed in the result") {
    AssetsProject p;
    const char* kitPath = "assets/models/kit.model.json";
    write_doc(p, kitPath,
              R"({"format":"factoria.model/1","knobs":{"width":{"default":2,"min":1,"max":4,"doc":"Width."}},
        "nodes":[{"op":"box","size":[{"$knob":"width"},1,1],"position":[0,0.5,0]}]})");
    // a reference 2 wide and 1 tall
    write_png(p.file("references/wide.png"), picture_of(rectangle_mask(300, 300, 50, 100, 200, 100), false));
    const Json plain = p.ok("model.compare_reference", {{"path", kitPath}, {"image", "references/wide.png"}});
    CHECK(plain["silhouette"]["overlap"].get<double>() > 0.95);
    REQUIRE(plain["knobs"].size() == 1);
    CHECK(plain["knobs"][0]["name"] == "width");
    CHECK(plain["knobs"][0]["value"] == 2);
    const Json wider = p.ok("model.compare_reference",
                            {{"path", kitPath}, {"image", "references/wide.png"}, {"knobs", {{"width", 4}}}});
    REQUIRE(wider["knobs"].size() == 1);
    CHECK(wider["knobs"][0]["value"] == 4);
    CHECK(wider["knobs"][0]["overridden"] == true);
    CHECK(wider["silhouette"]["overlap"].get<double>() == doctest::Approx(0.5).epsilon(0.05));
}
