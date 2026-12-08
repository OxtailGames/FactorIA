// assets.directions_from_image (M81.5): the directions, the clean-up of the provider's sheets, the drift from the illustration, the redo list.
// The image provider is the fake one, or OpenAI answering with sheets these tests paint (so a sheet can be recoloured or stretched).
#include <functional>

#include "asset_test.h"
#include "fa/ai/directions.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_clean.h"

using namespace fa;
using namespace fa::ai;
using namespace fa::ai::test;

namespace {

void rect(Image& img, int x0, int y0, int x1, int y1, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    for (int y = y0; y <= y1; ++y)
        for (int x = x0; x <= x1; ++x) {
            if (x < 0 || y < 0 || x >= img.width || y >= img.height) continue;
            std::uint8_t* p = &img.rgba[(static_cast<std::size_t>(y) * img.width + x) * 4];
            p[0] = r;
            p[1] = g;
            p[2] = b;
            p[3] = 255;
        }
}

Image blank(int w, int h, std::uint8_t r = 0, std::uint8_t g = 0, std::uint8_t b = 0, std::uint8_t a = 0) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(static_cast<std::size_t>(w) * h * 4);
    for (std::size_t i = 0; i < img.rgba.size(); i += 4) {
        img.rgba[i] = r;
        img.rgba[i + 1] = g;
        img.rgba[i + 2] = b;
        img.rgba[i + 3] = a;
    }
    return img;
}

// A character in a 64x64 cell at (ox, oy): head, body (`extra` pixels wider each side), legs. `recolour` gives it other colours.
void character(Image& img, int ox, int oy, int extra = 0, bool recolour = false, int bob = 0) {
    const auto skin = recolour ? std::array<std::uint8_t, 3>{40, 220, 220} : std::array<std::uint8_t, 3>{230, 190, 150};
    const auto body = recolour ? std::array<std::uint8_t, 3>{40, 200, 40} : std::array<std::uint8_t, 3>{200, 40, 40};
    const auto legs = recolour ? std::array<std::uint8_t, 3>{230, 230, 40} : std::array<std::uint8_t, 3>{40, 60, 200};
    rect(img, ox + 26, oy + 4 + bob, ox + 37, oy + 15 + bob, skin[0], skin[1], skin[2]);
    rect(img, ox + 22 - extra, oy + 16 + bob, ox + 41 + extra, oy + 47 + bob, body[0], body[1], body[2]);
    rect(img, ox + 26, oy + 48 + bob, ox + 37, oy + 59, legs[0], legs[1], legs[2]);
}

Image illustration() {
    Image img = blank(64, 64);
    character(img, 0, 0);
    return img;
}

// The provider's sheet: 3 columns by 2 rows of 64 px cells (6 frames) on a flat white background.
Image sheet_of(int extra = 0, bool recolour = false) {
    Image img = blank(192, 128, 250, 250, 250, 255);
    for (int i = 0; i < 6; ++i) character(img, (i % 3) * 64, (i / 3) * 64, extra, recolour, i % 2);
    return img;
}

std::string as_png(const Image& img) {
    const auto png = encode_png(img);
    return std::string(png.begin(), png.end());
}

fa::ai::HttpResponse reply_with(const Image& img) {
    return Wire::reply(
        200, Json::object({{"data", Json::array({Json::object(
                                        {{"b64_json", base64_encode(as_png(img).data(), as_png(img).size())}})})}})
                 .dump());
}

// OpenAI with a price of its own (0.30 a sheet), so the cost paths run on a scripted wire, and a user folder in a temp dir.
AiConfig priced_openai(const std::string& limits = R"({"askAboveUsd":100})") {
    return config_from(Json::parse(
        R"({"providers":{"openai":{"assetPricing":{"image":0.30,"checked":"2026-11-06","source":"https://example.com/p"}}},
            "assets":{"image":{"provider":"openai"}},"limits":)" +
        limits + "}"));
}

ShareEnv temp_home(const std::string& home) {
    ShareEnv env;
    env.env = [home](const std::string& name) -> std::string {
        return name == "HOME" || name == "USERPROFILE" || name == "APPDATA" ? home : "";
    };
    env.lockWaitSec = 2.0;
    env.lockStaleSec = 600.0;
    return env;
}

AiConfig openai_config() { return config_from(R"({"assets":{"image":{"provider":"openai"}}})"); }
std::map<std::string, std::string> key() { return {{"OPENAI_API_KEY", "sk-test-0123456789abcdef"}}; }

}  // namespace

TEST_CASE("parse_directions: the four, 4 and 8, names in any spelling, and errors with a pointer") {
    const auto four = parse_directions(Json(nullptr));
    REQUIRE(four.ok());
    CHECK(*four == std::vector<std::string>{"down", "left", "right", "up"});
    CHECK(parse_directions(Json("4"))->size() == 4);
    CHECK(parse_directions(Json(8))->size() == 8);
    const auto named = parse_directions(Json::parse(R"(["Down Left","up_right","LEFT"])"));
    REQUIRE(named.ok());
    CHECK(*named == std::vector<std::string>{"down-left", "up-right", "left"});

    const auto typo = parse_directions(Json::parse(R"(["down","lefft"])"));
    REQUIRE_FALSE(typo.ok());
    CHECK(typo.error().message.find("/directions/1") != std::string::npos);
    CHECK(typo.error().hint.find("left") != std::string::npos);
    const auto twice = parse_directions(Json::parse(R"(["left","Left"])"));
    REQUIRE_FALSE(twice.ok());
    CHECK(twice.error().message.find("/directions/1") != std::string::npos);
    CHECK_FALSE(parse_directions(Json::parse("[]")).ok());
    CHECK_FALSE(parse_directions(Json(5)).ok());
}

TEST_CASE("measure_drift: the same colours and shape are fine; another palette or a stretched sheet is not") {
    const Image ref = illustration();
    std::vector<Image> same, recoloured, stretched;
    for (int i = 0; i < 4; ++i) {
        Image a = blank(64, 64), b = blank(64, 64), c = blank(64, 64);
        character(a, 0, 0, 0, false, i % 2);
        character(b, 0, 0, 0, true, i % 2);
        character(c, 0, 0, 10, false, i % 2);
        same.push_back(a);
        recoloured.push_back(b);
        stretched.push_back(c);
    }
    const auto good = measure_drift(ref, same);
    REQUIRE(good.ok());
    CHECK(good->ok);
    CHECK(good->paletteDrift < 0.02);

    const auto colours = measure_drift(ref, recoloured);
    REQUIRE(colours.ok());
    CHECK_FALSE(colours->ok);
    CHECK(colours->paletteDrift > 0.1);
    CHECK(colours->farShare > 0.9);
    CHECK(colours->reasons[0].find("colours") != std::string::npos);

    const auto wide = measure_drift(ref, stretched);
    REQUIRE(wide.ok());
    CHECK_FALSE(wide->ok);
    CHECK(wide->aspectDrift > 0.5);
    CHECK(wide->reasons[0].find("wider") != std::string::npos);
    // the numbers are reported rounded
    CHECK(wide->to_json()["aspectDrift"] == std::round(wide->aspectDrift * 1000) / 1000);

    const Image empty = blank(8, 8);
    CHECK_FALSE(measure_drift(ref, std::span<const Image>(&empty, 1)).ok());
}

TEST_CASE("faces_same_way: two sheets that show the character turned the same way, not mirror images") {
    Image right = blank(64, 64);
    rect(right, 20, 20, 40, 60, 10, 10, 10);  // body
    rect(right, 41, 24, 52, 30, 10, 10, 10);  // an arm, nose or weapon on the right
    const Image left = mirror_horizontal(right);
    CHECK(faces_same_way(std::vector<Image>{right}, std::vector<Image>{right}));
    CHECK_FALSE(faces_same_way(std::vector<Image>{right}, std::vector<Image>{left}));
}

TEST_CASE("assets.directions_from_image dryRun plans one request per direction and spends nothing") {
    const Json config = Json::parse(
        R"({"providers":{"paid":{"type":"fake","assetPricing":{"image":0.30,"checked":"2026-11-06","source":"https://example.com/p"}}},
            "assets":{"image":{"provider":"paid"}}})");
    Game game(config_from(config));
    game.put("assets/hero.png", as_png(illustration()));
    const Json r = game.ok("assets.directions_from_image", {{"image", "assets/hero.png"}, {"dryRun", true}});
    CHECK(r["dryRun"] == true);
    CHECK(r["requests"] == 4);
    REQUIRE(r["plan"].size() == 4);
    CHECK(r["plan"][1]["direction"] == "left");
    CHECK(r["plan"][1]["clip"] == "walk_left");
    CHECK(r["plan"][1]["path"] == "assets/hero_directions/walk_left.png");
    CHECK(r["plan"][1]["prompt"].get<std::string>().find("LEFT") != std::string::npos);
    CHECK(r["estimatedCostUsd"].get<double>() == doctest::Approx(1.2));
    CHECK(r["referencesSent"][0] == "assets/hero.png");
    CHECK_FALSE(game.exists("assets/hero_directions/walk_down.png"));
    CHECK_FALSE(game.exists("assets.json"));

    // mirrorMissing: right comes from left, one request fewer
    const Json m = game.ok("assets.directions_from_image", {{"image", "assets/hero.png"},
                                                            {"directions", Json::array({"left", "right"})},
                                                            {"mirrorMissing", true},
                                                            {"dryRun", true}});
    CHECK(m["requests"] == 1);
    CHECK(m["plan"][1]["mirroredFrom"] == "left");
    CHECK(m["plan"][1]["callsProvider"] == false);
}

TEST_CASE("assets.directions_from_image with the fake provider writes one sheet per direction, named clips, the "
          "illustration as reference") {
    Game game(fake_config());
    game.put("assets/hero.png", as_png(illustration()));
    const Json r = game.ok("assets.directions_from_image", {{"image", "assets/hero.png"},
                                                            {"directions", Json::array({"down", "down-left"})},
                                                            {"frames", 4},
                                                            {"fps", 10},
                                                            {"combine", true}});
    REQUIRE(r["directions"].size() == 2);
    for (const Json& d : r["directions"]) {
        const std::string path = d["path"];
        CHECK(game.exists(path));
        const Image img = decode_png(game.file(path));
        CHECK(img.width == d["columns"].get<int>() * d["frameWidth"].get<int>());
        const Json prov = game.provenance(path);
        CHECK(prov["source"] == "assets/hero.png");
        CHECK(prov["references"][0] == "assets/hero.png");
        CHECK(prov["provider"] == "fake");
        const Json sheet = game.manifest()["assets"][path]["sheet"];
        CHECK(sheet["clips"][0]["name"] == "walk_" + d["direction"].get<std::string>());
        CHECK(sheet["clips"][0]["lastFrame"] == 3);
        CHECK(sheet["clips"][0]["fps"] == 10);
        CHECK(d.contains("drift"));
        CHECK(d["$image"]["mimeType"] == "image/png");
    }
    CHECK(r["directions"][1]["path"] == "assets/hero_directions/walk_down_left.png");
    // a combined sheet: one row per direction
    REQUIRE(r.contains("combined"));
    CHECK(r["combined"]["rows"] == 2);
    const Json combined = game.manifest()["assets"]["assets/hero_directions/walk_sheet.png"]["sheet"];
    CHECK(combined["clips"][1]["name"] == "walk_down-left");
    CHECK(combined["clips"][1]["firstFrame"] == 4);
    // the folder holds files, a second call without overwrite is refused before anything is made
    auto again = game.call("assets.directions_from_image",
                           {{"image", "assets/hero.png"}, {"directions", Json::array({"down"})}});
    REQUIRE_FALSE(again.ok);
    CHECK(again.error["code"] == "exists");
}

TEST_CASE("assets.directions_from_image: the sheet that drifted is the one in redo, and the redo call makes only it") {
    Wire wire;
    wire.replies = {reply_with(sheet_of()), reply_with(sheet_of()), reply_with(sheet_of(0, true)),
                    reply_with(sheet_of())};
    Game game(openai_config(), wire.runtime(key()));
    game.put("assets/hero.png", as_png(illustration()));
    const Json r = game.ok("assets.directions_from_image", {{"image", "assets/hero.png"},
                                                            {"directions", Json::array({"down", "left", "right"})},
                                                            {"seed", 40},
                                                            {"approved", true}});
    REQUIRE(wire.requests.size() == 3);
    // the illustration was sent as a reference (the edits endpoint with the image as a multipart part)
    CHECK(wire.requests[0].url == "https://api.openai.com/v1/images/edits");
    CHECK(wire.requests[0].body.find(as_png(illustration())) != std::string::npos);
    CHECK(wire.requests[0].body.find("facing the camera") != std::string::npos);
    CHECK(wire.requests[1].body.find("facing the LEFT") != std::string::npos);

    REQUIRE(r["directions"].size() == 3);
    CHECK(r["directions"][0]["ok"] == true);
    CHECK(r["directions"][1]["ok"] == true);
    CHECK(r["directions"][2]["ok"] == false);
    CHECK(r["directions"][2]["drift"]["paletteDrift"].get<double>() > 0.1);
    REQUIRE(r["redo"].size() == 1);
    CHECK(r["redo"][0]["direction"] == "right");
    CHECK(r["redo"][0]["why"].get<std::string>().find("colours") != std::string::npos);
    const Json call = r["redo"][0]["call"];
    CHECK(call["command"] == "assets.directions_from_image");
    CHECK(call["args"]["directions"] == Json::array({"right"}));
    CHECK(call["args"]["seed"] == 42 + 1000);
    CHECK(call["args"]["overwrite"] == true);
    CHECK(r["redoCall"]["args"]["directions"] == Json::array({"right"}));
    // all three sheets are written, the bad one too (it can be looked at)
    CHECK(game.exists("assets/hero_directions/walk_right.png"));
    const std::string goodBefore = game.file("assets/hero_directions/walk_left.png");

    // running the redo call remakes only that direction
    const auto again = game.call("assets.directions_from_image", call["args"]);
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(wire.requests.size() == 4);
    CHECK(again.result["directions"].size() == 1);
    CHECK(again.result["directions"][0]["ok"] == true);
    CHECK(again.result["redo"].empty());
    CHECK(game.file("assets/hero_directions/walk_left.png") == goodBefore);
}

TEST_CASE("assets.directions_from_image: a stretched sheet is named for its proportions") {
    Wire wire;
    wire.replies = {reply_with(sheet_of(10))};
    Game game(openai_config(), wire.runtime(key()));
    game.put("assets/hero.png", as_png(illustration()));
    const Json r =
        game.ok("assets.directions_from_image", {{"image", "assets/hero.png"}, {"directions", Json::array({"left"})}});
    CHECK(r["directions"][0]["ok"] == false);
    CHECK(r["directions"][0]["drift"]["aspectDrift"].get<double>() > 0.5);
    CHECK(r["redo"][0]["why"].get<std::string>().find("proportions") != std::string::npos);
}

TEST_CASE("assets.directions_from_image: mirrorMissing flips the opposite sheet and asks the provider once") {
    Wire wire;
    wire.replies = {reply_with(sheet_of())};
    Game game(openai_config(), wire.runtime(key()));
    game.put("assets/hero.png", as_png(illustration()));
    const Json r = game.ok(
        "assets.directions_from_image",
        {{"image", "assets/hero.png"}, {"directions", Json::array({"left", "right"})}, {"mirrorMissing", true}});
    CHECK(wire.requests.size() == 1);
    CHECK(r["directions"][1]["mirroredFrom"] == "left");
    const Image left = decode_png(game.file("assets/hero_directions/walk_left.png"));
    const Image right = decode_png(game.file("assets/hero_directions/walk_right.png"));
    REQUIRE(left.width == right.width);
    // the first cell of right is the mirror image of the first cell of left
    const int cell = r["directions"][0]["frameWidth"];
    for (int y = 0; y < cell; y += 7)
        for (int x = 0; x < cell; x += 5)
            CHECK(left.rgba[(static_cast<std::size_t>(y) * left.width + x) * 4 + 3] ==
                  right.rgba[(static_cast<std::size_t>(y) * right.width + (cell - 1 - x)) * 4 + 3]);
    CHECK(game.provenance("assets/hero_directions/walk_right.png")["notes"].get<std::string>().find("Mirrored from") !=
          std::string::npos);
}

TEST_CASE("assets.directions_from_image: pixel-art illustrations give frames on one pixel size and the illustration's "
          "colours") {
    // 24x24 art pixels of 4 px: a character in 5 colours on a transparent background
    constexpr int art = 24, scale = 4;
    const std::array<std::array<int, 3>, 5> colours = {
        {{200, 40, 40}, {40, 60, 200}, {230, 190, 150}, {40, 160, 60}, {250, 220, 60}}};
    const auto draw = [&](Image& img, int ox, int oy, int px, int shift) {
        for (int ay = 2; ay < art - 1; ++ay)
            for (int ax = 6; ax < art - 6; ++ax) {
                const auto& c = colours[static_cast<std::size_t>((ax * 2 + ay * 3 + (ax / 3) * (ay / 2)) % 5)];
                rect(img, ox + (ax * px) + shift, oy + ay * px, ox + (ax + 1) * px - 1 + shift, oy + (ay + 1) * px - 1,
                     static_cast<std::uint8_t>(c[0]), static_cast<std::uint8_t>(c[1]), static_cast<std::uint8_t>(c[2]));
            }
    };
    Image ref = blank(art * scale, art * scale);
    draw(ref, 0, 0, scale, 0);
    // the provider draws it at 2 px per art pixel in 64 px cells, one pixel off from frame to frame
    Image sheet = blank(192, 128, 250, 250, 250, 255);
    for (int i = 0; i < 6; ++i) draw(sheet, (i % 3) * 64 + 8, (i / 3) * 64 + 4, 2, i % 2);

    Wire wire;
    wire.replies = {reply_with(sheet)};
    Game game(openai_config(), wire.runtime(key()));
    game.put("assets/pix.png", as_png(ref));
    const Json r =
        game.ok("assets.directions_from_image", {{"image", "assets/pix.png"}, {"directions", Json::array({"down"})}});
    const Json& d = r["directions"][0];
    const auto grid = detect_pixel_grid(ref);
    INFO((grid.ok() ? grid->to_json().dump() : grid.error().message));
    REQUIRE_MESSAGE(d["pixelArt"] == true, r.dump());
    CHECK(d["frameWidth"].get<int>() < 64);  // snapped to art pixels: about 32 columns
    const Image written = decode_png(game.file(d["path"].get<std::string>()));
    std::set<std::uint32_t> allowed;
    for (const auto& c : colours)
        allowed.insert((std::uint32_t(c[0]) << 16) | (std::uint32_t(c[1]) << 8) | std::uint32_t(c[2]));
    for (const std::uint32_t c : colours_of(written)) CHECK(allowed.count(c) == 1);
}

TEST_CASE("assets.directions_from_image: errors say what to do, before anything is spent") {
    Wire wire;
    wire.replies = {reply_with(sheet_of())};
    Game game(openai_config(), wire.runtime(key()));
    game.put("assets/hero.png", as_png(illustration()));
    game.put("assets/photo.jpg", "not a png");

    auto missing = game.call("assets.directions_from_image", {{"image", "assets/nope.png"}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error["code"] == "not_found");
    auto notPng = game.call("assets.directions_from_image", {{"image", "assets/photo.jpg"}});
    REQUIRE_FALSE(notPng.ok);
    CHECK(notPng.error["message"].get<std::string>().find("not a png") != std::string::npos);
    auto none = game.call("assets.directions_from_image", {});
    REQUIRE_FALSE(none.ok);
    auto typo = game.call("assets.directions_from_image",
                          {{"image", "assets/hero.png"}, {"directions", Json::array({"dwon"})}});
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error["message"].get<std::string>().find("/directions/0") != std::string::npos);
    CHECK(typo.error["hint"].get<std::string>().find("down") != std::string::npos);
    auto frames = game.call("assets.directions_from_image", {{"image", "assets/hero.png"}, {"frames", 99}});
    REQUIRE_FALSE(frames.ok);
    CHECK(frames.error["message"].get<std::string>().find("/frames") != std::string::npos);
    auto outside = game.call("assets.directions_from_image", {{"image", "assets/hero.png"}, {"out", "elsewhere"}});
    REQUIRE_FALSE(outside.ok);
    CHECK(wire.requests.empty());  // nothing reached the provider

    // no image provider configured: the error says how to add one
    Game bare(config_from(R"({})"));
    bare.put("assets/hero.png", as_png(illustration()));
    auto noProvider = bare.call("assets.directions_from_image", {{"image", "assets/hero.png"}});
    REQUIRE_FALSE(noProvider.ok);
    CHECK(noProvider.error["code"] == "no_provider");
    INFO(noProvider.error.dump());
    CHECK(noProvider.error["hint"].get<std::string>().find("\"provider\"") != std::string::npos);
}

TEST_CASE("assets.directions_from_image: an illustration outside assets/ gets a default folder under assets/") {
    Game game(config_from(R"({"providers":{"paid":{"type":"fake","assetPricing":{"image":0.30,"checked":"2026-11-06",
                              "source":"https://example.com/p"}}},"assets":{"image":{"provider":"paid"}}})"));
    game.put("concept/hero.png", as_png(illustration()));
    game.put("hero.png", as_png(illustration()));
    for (const char* image : {"concept/hero.png", "hero.png"}) {
        const Json r = game.ok("assets.directions_from_image",
                               {{"image", image}, {"directions", Json::array({"down"})}, {"dryRun", true}});
        CHECK_MESSAGE(r["plan"][0]["path"] == "assets/hero_directions/walk_down.png", image);
    }
    // a folder the user names outside assets/ is still refused, with the example
    auto outside = game.call("assets.directions_from_image", {{"image", "hero.png"}, {"out", "concept/sheets"}});
    REQUIRE_FALSE(outside.ok);
    CHECK(outside.error["message"].get<std::string>().find("concept/sheets") != std::string::npos);
    CHECK(outside.error["hint"].get<std::string>().find("assets/hero_directions") != std::string::npos);
}

TEST_CASE("assets.directions_from_image: a provider that fails for some directions is charged for the others only") {
    TempDir homeDir;
    ScopedShareEnv scoped(temp_home(homeDir.str()));
    Wire wire;
    wire.replies = {reply_with(sheet_of()), reply_with(sheet_of()),
                    Wire::reply(503, R"({"error":{"message":"down"}})")};
    Game game(priced_openai(), wire.runtime(key()));
    game.put("assets/hero.png", as_png(illustration()));
    AssetRunScope run("directions-part");
    asset_run_begin("directions-part");
    const Json r = game.ok("assets.directions_from_image", {{"image", "assets/hero.png"}, {"seed", 40}});
    REQUIRE(r["directions"].size() == 4);
    CHECK(r["directions"][0]["ok"] == true);
    CHECK(r["directions"][1]["ok"] == true);
    CHECK(r["directions"][2]["ok"] == false);
    CHECK(r["directions"][3]["ok"] == false);
    // the good sheets are written, the failed ones are in redo
    CHECK(game.exists("assets/hero_directions/walk_down.png"));
    CHECK(game.exists("assets/hero_directions/walk_left.png"));
    CHECK_FALSE(game.exists("assets/hero_directions/walk_right.png"));
    CHECK_FALSE(game.exists("assets/hero_directions/walk_up.png"));
    CHECK(r["redo"].size() == 2);
    CHECK(r["redoCall"]["args"]["directions"] == Json::array({"right", "up"}));
    // two of four were made: the result says what was charged, not the estimate of four
    CHECK(r["requestsMade"] == 2);
    CHECK(r["requestsFailed"] == 2);
    CHECK(r["estimatedCostUsd"].get<double>() == doctest::Approx(0.60));
    CHECK(r["cost"]["spentThisRunUsd"].get<double>() == doctest::Approx(0.60));
    CHECK(asset_run_spent("directions-part") == doctest::Approx(0.60));
    REQUIRE(asset_spent_today(game.dir.str()).has_value());
    CHECK(*asset_spent_today(game.dir.str()) ==
          doctest::Approx(0.60));  // the day's share of the failed ones is refunded
}

TEST_CASE("assets.directions_from_image: above askAboveUsd it asks first, and nothing is requested or written") {
    TempDir homeDir;
    ScopedShareEnv scoped(temp_home(homeDir.str()));
    Wire wire;
    wire.replies = {reply_with(sheet_of())};
    Game game(priced_openai(R"({"askAboveUsd":0.50})"), wire.runtime(key()));
    game.put("assets/hero.png", as_png(illustration()));
    auto r = game.call("assets.directions_from_image", {{"image", "assets/hero.png"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["needsApproval"] == true);
    CHECK(r.result["plan"]["count"] == 4);
    CHECK(r.result["plan"]["estimatedCostUsd"].get<double>() == doctest::Approx(1.20));
    CHECK(wire.requests.empty());
    CHECK_FALSE(game.exists("assets/hero_directions/walk_down.png"));
    CHECK_FALSE(game.exists("assets.json"));
}

TEST_CASE("assets.directions_from_image: a provider that runs a local program cannot take the illustration") {
    Game game(config_from(
        R"({"providers":{"mytool":{"type":"asset-command","command":"python","argv":["gen.py","{output}"],"license":"CC0"}},
            "assets":{"image":{"provider":"mytool"}}})"));
    game.put("assets/hero.png", as_png(illustration()));
    auto r = game.call("assets.directions_from_image", {{"image", "assets/hero.png"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "no_reference_support");
    CHECK(r.error["message"].get<std::string>().find("mytool") != std::string::npos);
    CHECK_FALSE(game.exists("assets/hero_directions/walk_down.png"));
}

TEST_CASE("assets.directions_from_image: limits.maxAssetCostUsd.perRun refuses the whole batch before the provider") {
    TempDir homeDir;
    ScopedShareEnv scoped(temp_home(homeDir.str()));
    Wire wire;
    wire.replies = {reply_with(sheet_of())};
    Game game(priced_openai(R"({"maxAssetCostUsd":{"perRun":0.80},"askAboveUsd":100})"), wire.runtime(key()));
    game.put("assets/hero.png", as_png(illustration()));
    AssetRunScope run("directions-limit");
    asset_run_begin("directions-limit");
    auto r = game.call("assets.directions_from_image", {{"image", "assets/hero.png"}});  // 4 x 0.30 = 1.20 > 0.80
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "asset_cost_limit");
    CHECK(r.error["message"].get<std::string>().find("limits.maxAssetCostUsd.perRun") != std::string::npos);
    CHECK(wire.requests.empty());
    CHECK_FALSE(game.exists("assets/hero_directions/walk_down.png"));
    CHECK(asset_run_spent("directions-limit") == 0);
    // two directions (0.60) fit
    auto two = game.call("assets.directions_from_image",
                         {{"image", "assets/hero.png"}, {"directions", Json::array({"down", "left"})}});
    REQUIRE_MESSAGE(two.ok, two.error.dump());
    CHECK(asset_run_spent("directions-limit") == doctest::Approx(0.60));
}
