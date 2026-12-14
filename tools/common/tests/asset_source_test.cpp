// Licence ids (fa/tooling/licenses.h), the embedded source of an asset file (fa/tooling/asset_source.h) and the provenance
// fields of schemas/assets.schema.json that M117 adds: caption, licenseId, attribution.
#include <doctest.h>

#include <algorithm>

#include "fa/core/compress.h"
#include "fa/core/image.h"
#include "fa/tooling/asset_source.h"
#include "fa/tooling/licenses.h"
#include "fa_test_paths.h"
#include "test_helpers.h"

using namespace fa;

namespace {

Json parse(const char* text) {
    auto j = parse_json(text, "test");
    REQUIRE(j.ok());
    return *j;
}

std::vector<std::uint8_t> small_png() {
    Image img;
    img.width = 2;
    img.height = 2;
    img.rgba.assign(16, 200);
    return encode_png(img);
}

}  // namespace

TEST_CASE("schema: provenance has caption, licenseId and attribution, each with a doc string, all optional") {
    const std::string text = testing::read_all(std::string(FA_REPO_ROOT) + "/schemas/assets.schema.json");
    const Json schema = parse(text.c_str());
    const Json* prov = json_at(schema, "/properties/assets/additionalProperties/properties/provenance");
    if (!prov) prov = json_at(schema, "/$defs/provenance");
    REQUIRE(prov != nullptr);
    for (const char* key : {"caption", "licenseId", "attribution"}) {
        INFO(key);
        const Json* f = json_at(*prov, std::string("/properties/") + key);
        REQUIRE(f != nullptr);
        CHECK((*f)["type"] == "string");
        CHECK((*f)["description"].get<std::string>().size() > 40);
    }
    CHECK((*prov)["required"] == Json::parse(R"(["origin","date"])"));  // old files stay valid
}

TEST_CASE("licenses: the table has the common ids with their flags") {
    CHECK(license_info("CC0-1.0")->needsAttribution == false);
    CHECK(license_info("CC-BY-4.0")->needsAttribution);
    CHECK(license_info("CC-BY-4.0")->allowsCommercial);
    CHECK(license_info("CC-BY-SA-4.0")->shareAlike);
    CHECK_FALSE(license_info("CC-BY-NC-4.0")->allowsCommercial);
    CHECK_FALSE(license_info("CC-BY-NC-SA-4.0")->allowsCommercial);
    CHECK(license_info("CC-BY-NC-SA-4.0")->shareAlike);
    CHECK(license_info("CC-BY-ND-4.0")->noDerivatives);
    CHECK(license_info("MIT")->needsAttribution);
    CHECK_FALSE(license_info("Zlib")->needsAttribution);
    CHECK(license_info("GPL-3.0-only")->shareAlike);
    CHECK(known_licenses().size() == 17);
    for (const LicenseInfo& l : known_licenses()) {
        CHECK(l.known);
        CHECK_FALSE(l.name.empty());
        CHECK(license_info(l.id).has_value());
    }
    auto ref = license_info("LicenseRef-Proprietary");
    REQUIRE(ref.has_value());
    CHECK_FALSE(ref->known);
    CHECK_FALSE(license_info("nonsense").has_value());
}

TEST_CASE("licenses: validation names the id and suggests the near miss") {
    CHECK(validate_license_id("CC-BY-4.0").ok());
    CHECK(validate_license_id("LicenseRef-My-Studio.Pack1").ok());
    auto near = validate_license_id("CC-BY-4", "/provenance/licenseId");
    REQUIRE_FALSE(near.ok());
    CHECK(near.error().message.find("/provenance/licenseId") != std::string::npos);
    CHECK(near.error().message.find("'CC-BY-4'") != std::string::npos);
    CHECK(near.error().hint.find("CC-BY-4.0") != std::string::npos);
    CHECK(near.error().hint.find("LicenseRef-") != std::string::npos);
    auto badRef = validate_license_id("LicenseRef-");
    REQUIRE_FALSE(badRef.ok());
    CHECK(badRef.error().hint.find("LicenseRef-Proprietary") != std::string::npos);
    CHECK_FALSE(validate_license_id("LicenseRef-a b").ok());
}

TEST_CASE("licenses: provenance extras are checked field by field") {
    CHECK(validate_provenance_extras(parse(R"({"origin":"imported","date":"2026-12-01"})")).ok());
    CHECK(validate_provenance_extras(
              parse(R"j({"licenseId":"CC-BY-4.0","caption":"a knight","attribution":"By A (CC-BY-4.0)"})j"), "p")
              .ok());
    auto bad = validate_provenance_extras(parse(R"({"licenseId":"CC-BY-4"})"), "assets/a.png/provenance");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("assets/a.png/provenance/licenseId") != std::string::npos);
    auto notString = validate_provenance_extras(parse(R"({"caption":3})"));
    REQUIRE_FALSE(notString.ok());
    CHECK(notString.error().message.find("provenance/caption") != std::string::npos);
    CHECK_FALSE(validate_provenance_extras(parse(R"({"attribution":""})")).ok());
    Json huge = Json::object({{"caption", std::string(1001, 'x')}});
    CHECK_FALSE(validate_provenance_extras(huge).ok());
}

TEST_CASE("asset source: embedded_source_of moves the recipe out and drops the project's bookkeeping") {
    const Json prov = parse(R"({"origin":"generated","ai":true,"licenseId":"CC0-1.0","extras":["a.glb"],
                                "recipe":{"command":"assets.rasterize_svg","args":{"path":"a.svg"}}})");
    const Json src = embedded_source_of(prov);
    CHECK(src["factoria"] == "assetSource/1");
    CHECK_FALSE(src["provenance"].contains("recipe"));
    CHECK_FALSE(src["provenance"].contains("extras"));
    CHECK(src["provenance"]["licenseId"] == "CC0-1.0");
    CHECK(src["recipe"]["command"] == "assets.rasterize_svg");

    const Json own = parse(R"({"command":"x","args":{}})");
    CHECK(embedded_source_of(parse(R"({"origin":"original"})"), &own)["recipe"]["command"] == "x");
    CHECK_FALSE(embedded_source_of(parse(R"({"origin":"original"})")).contains("recipe"));
}

TEST_CASE("asset source: parse_embedded_source round-trips and teaches") {
    const Json src = embedded_source_of(parse(R"({"origin":"imported","date":"2026-12-01","caption":"a tree"})"));
    auto back = parse_embedded_source(src.dump());
    REQUIRE(back.ok());
    CHECK(*back == src);

    auto notJson = parse_embedded_source("{nope");
    REQUIRE_FALSE(notJson.ok());
    CHECK_FALSE(notJson.error().hint.empty());
    auto noFormat = parse_embedded_source(R"({"provenance":{}})");
    REQUIRE_FALSE(noFormat.ok());
    CHECK(noFormat.error().message.find("#/factoria") != std::string::npos);
    auto wrongVersion = parse_embedded_source(R"({"factoria":"assetSource/9","provenance":{}})");
    REQUIRE_FALSE(wrongVersion.ok());
    CHECK(wrongVersion.error().message.find("assetSource/1") != std::string::npos);
    auto typo = parse_embedded_source(R"({"factoria":"assetSource/1","provenence":{}})");
    REQUIRE_FALSE(typo.ok());
    CHECK(typo.error().hint.find("provenance") != std::string::npos);
    auto badLicence = parse_embedded_source(R"({"factoria":"assetSource/1","provenance":{"licenseId":"MIT License"}})");
    REQUIRE_FALSE(badLicence.ok());
    CHECK(badLicence.error().message.find("#/provenance/licenseId") != std::string::npos);
    CHECK_FALSE(parse_embedded_source(R"({"factoria":"assetSource/1","provenance":{},"recipe":[]})").ok());
}

TEST_CASE("asset source: merge keeps what assets.json says and adds what only the file has") {
    const Json embedded = embedded_source_of(
        parse(R"({"origin":"imported","author":"File Author","licenseId":"CC-BY-4.0","caption":"from the file"})"),
        nullptr);
    const Json existing = parse(R"({"origin":"original","author":"Explicit","date":"2026-12-02"})");
    const Json merged = merge_embedded_into_provenance(existing, embedded);
    CHECK(merged["origin"] == "original");
    CHECK(merged["author"] == "Explicit");
    CHECK(merged["date"] == "2026-12-02");
    CHECK(merged["licenseId"] == "CC-BY-4.0");
    CHECK(merged["caption"] == "from the file");
    CHECK_FALSE(merged.contains("factoria"));

    const Json withRecipe =
        parse(R"({"factoria":"assetSource/1","provenance":{"origin":"original"},"recipe":{"command":"c","args":{}}})");
    CHECK(merge_embedded_into_provenance(Json(), withRecipe)["recipe"]["command"] == "c");
    CHECK(merge_embedded_into_provenance(parse(R"({"recipe":{"command":"mine","args":{}}})"),
                                         withRecipe)["recipe"]["command"] == "mine");
    CHECK(merge_embedded_into_provenance(existing, parse(R"({"licenseId":"MIT"})"))["licenseId"] ==
          "MIT");  // bare provenance
}

TEST_CASE("asset source: a PNG carries the source, keeps its recipe chunk, and strips back to the original bytes") {
    std::vector<std::uint8_t> png = small_png();
    const std::string recipe = R"({"command":"assets.bake_sheet","args":{"path":"a.png"}})";
    REQUIRE(png_text_set(png, "factoria.recipe", recipe).ok());
    const std::vector<std::uint8_t> before = png;

    auto none = read_png_source(png);
    REQUIRE(none.ok());
    CHECK_FALSE(none->has_value());

    const Json src =
        embedded_source_of(parse(R"({"origin":"generated","ai":true,"date":"2026-12-01","licenseId":"CC0-1.0",
                                                  "caption":"Ünïcode caption"})"));
    REQUIRE(write_png_source(png, src).ok());
    CHECK(png != before);
    auto got = read_png_source(png);
    REQUIRE(got.ok());
    REQUIRE(got->has_value());
    CHECK(**got == src);
    CHECK(png_text_get(png, "factoria.recipe") == recipe);
    CHECK(decode_image(png.data(), png.size()).ok());

    // Writing again replaces: one chunk only.
    Json second = src;
    second["provenance"]["caption"] = "changed";
    REQUIRE(write_png_source(png, second).ok());
    CHECK((**read_png_source(png))["provenance"]["caption"] == "changed");

    auto stripped = strip_png_source(png);
    REQUIRE(stripped.ok());
    CHECK(*stripped);
    CHECK_FALSE(png_text_get(png, kPngSourceKey).has_value());
    CHECK(png_text_get(png, "factoria.recipe") == recipe);
    CHECK(png == before);  // the rest of the file, byte for byte
    auto again = strip_png_source(png);
    REQUIRE(again.ok());
    CHECK_FALSE(*again);
}

TEST_CASE("asset source: PNG functions refuse what is not a PNG or not a source and leave the bytes alone") {
    std::vector<std::uint8_t> junk = {1, 2, 3, 4};
    CHECK_FALSE(write_png_source(junk, embedded_source_of(parse(R"({"origin":"original"})"))).ok());
    CHECK_FALSE(strip_png_source(junk).ok());
    CHECK(junk.size() == 4);

    std::vector<std::uint8_t> png = small_png();
    const auto before = png;
    CHECK_FALSE(write_png_source(png, parse(R"({"provenance":{}})")).ok());
    CHECK(png == before);

    REQUIRE(png_text_set(png, kPngSourceKey, "not json").ok());
    auto bad = read_png_source(png);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("factoria.source") != std::string::npos);
    CHECK(strip_png_source(png).ok());  // a broken source can still be removed
    CHECK(png == before);
}

TEST_CASE("asset source: the embedded copy has no date, so two bakes on different days are the same bytes") {
    const Json mondayProv = parse(R"({"origin":"generated","date":"2026-12-14","prompt":"a coin"})");
    const Json fridayProv = parse(R"({"origin":"generated","date":"2026-12-18","prompt":"a coin"})");
    CHECK_FALSE(embedded_source_of(mondayProv).contains("date"));
    CHECK_FALSE(embedded_source_of(mondayProv)["provenance"].contains("date"));
    CHECK(embedded_source_of(mondayProv) == embedded_source_of(fridayProv));

    std::vector<std::uint8_t> monday = small_png();
    std::vector<std::uint8_t> friday = small_png();
    REQUIRE(*embed_source_in_bytes("a.png", monday, mondayProv));
    REQUIRE(*embed_source_in_bytes("a.png", friday, fridayProv));
    CHECK(monday == friday);
}

namespace {
bool has_item(const Json& list, const std::string& what) {
    if (!list.is_array()) return false;
    for (const Json& v : list)
        if (v == what) return true;
    return false;
}
}  // namespace

TEST_CASE("asset source: provenance_from_file says which fields the file gave, and the explicit ones win") {
    std::vector<std::uint8_t> png = small_png();
    const Json made = parse(R"({"origin":"generated","author":"File Author","licenseId":"CC-BY-4.0","caption":"a tree",
                                "prompt":"a tree","model":"m1","date":"2020-01-01",
                                "recipe":{"command":"assets.rasterize_svg","args":{"path":"a.svg"}}})");
    REQUIRE(write_png_source(png, embedded_source_of(made)).ok());

    const Json explicitFields = parse(R"({"author":"Explicit","source":"https://example.com/tree.png"})");
    SourceFromFile sf = provenance_from_file("assets/tree.png", png, explicitFields);
    CHECK(sf.carried);
    CHECK(sf.warning.empty());
    CHECK(sf.provenance["author"] == "Explicit");  // the explicit field wins
    CHECK(sf.provenance["source"] == "https://example.com/tree.png");
    CHECK(sf.provenance["licenseId"] == "CC-BY-4.0");  // no licence from the caller: the file's claim is kept
    CHECK(sf.provenance["caption"] == "a tree");
    CHECK(sf.provenance["origin"] == "imported");  // the file's claim of "generated" does not make the import generated
    CHECK(sf.claimed["origin"] == "generated");
    CHECK_FALSE(sf.provenance.contains("prompt"));  // generation fields are for origin "generated" only
    CHECK_FALSE(sf.provenance.contains("model"));
    CHECK_FALSE(sf.provenance.contains("date"));
    CHECK(has_item(sf.claimed["notCopied"], "prompt"));
    CHECK(has_item(sf.claimed["notCopied"], "model"));
    const std::vector<std::string> expected = {"caption", "licenseId"};
    std::vector<std::string> got = sf.fromFile;
    std::sort(got.begin(), got.end());
    CHECK(got == expected);
    CHECK(sf.recipeLeftOut);  // its paths and inputs belong to the project that made it
    CHECK_FALSE(sf.provenance.contains("recipe"));

    // The caller's licence replaces the file's licence information as a whole, whichever spelling each uses.
    SourceFromFile lic = provenance_from_file("assets/tree.png", png, parse(R"({"license":"CC-BY-NC 4.0"})"));
    CHECK(lic.provenance["license"] == "CC-BY-NC 4.0");
    CHECK_FALSE(lic.provenance.contains("licenseId"));
    CHECK(has_item(lic.claimed["notCopied"], "licenseId"));
    // The caller's author replaces the file's attribution.
    std::vector<std::uint8_t> credited = small_png();
    REQUIRE(
        write_png_source(credited, embedded_source_of(parse(R"({"origin":"imported","attribution":"by Them"})"))).ok());
    CHECK(provenance_from_file("a.png", credited, parse(R"({"author":"Me"})")).provenance.contains("attribution") ==
          false);
    CHECK(provenance_from_file("a.png", credited, parse(R"({})")).provenance["attribution"] == "by Them");
    // A caller that says the origin is generated gets the generation fields.
    SourceFromFile gen = provenance_from_file("assets/tree.png", png, parse(R"({"origin":"generated","ai":true})"));
    CHECK(gen.provenance["origin"] == "generated");
    CHECK(gen.provenance["prompt"] == "a tree");
    CHECK_FALSE(gen.claimed.is_object());

    const std::vector<std::uint8_t> plain = small_png();  // no source: the explicit fields as they are
    SourceFromFile none = provenance_from_file("assets/plain.png", plain, explicitFields);
    CHECK_FALSE(none.carried);
    CHECK(none.warning.empty());
    CHECK(none.provenance == explicitFields);

    std::vector<std::uint8_t> broken = small_png();  // a source that is not JSON: a warning, the explicit fields kept
    REQUIRE(png_text_set(broken, kPngSourceKey, "{nope").ok());
    SourceFromFile bad = provenance_from_file("assets/broken.png", broken, explicitFields);
    CHECK_FALSE(bad.carried);
    CHECK(bad.provenance == explicitFields);
    CHECK(bad.warning.find("cannot be read") != std::string::npos);
    CHECK(bad.warning.find("assets.set_provenance") != std::string::npos);
}

namespace {

std::uint32_t crc32_of(const std::vector<std::uint8_t>& bytes) {
    std::uint32_t crc = 0xFFFFFFFFu;
    for (std::uint8_t b : bytes) {
        crc ^= b;
        for (int k = 0; k < 8; ++k) crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1u)));
    }
    return ~crc;
}

// `png` with one more chunk of `type` and `body` right after IHDR (25 bytes into the file: signature 8 + IHDR 25 - 8).
std::vector<std::uint8_t> with_chunk(std::vector<std::uint8_t> png, const std::string& type, const std::string& body) {
    std::vector<std::uint8_t> chunk;
    auto be32 = [&](std::uint32_t v) {
        for (int shift = 24; shift >= 0; shift -= 8) chunk.push_back(std::uint8_t(v >> shift));
    };
    be32(std::uint32_t(body.size()));
    chunk.insert(chunk.end(), type.begin(), type.end());
    chunk.insert(chunk.end(), body.begin(), body.end());
    be32(crc32_of(std::vector<std::uint8_t>(chunk.begin() + 4, chunk.end())));
    png.insert(png.begin() + 33, chunk.begin(), chunk.end());
    return png;
}

const std::string kSourceJson = R"({"factoria":"assetSource/1","provenance":{"origin":"original","caption":"hello"}})";

}  // namespace

TEST_CASE(
    "embedded source in a PNG: tEXt, zTXt and iTXt (plain or compressed) are all read; a bad stream is an error") {
    const std::vector<std::uint8_t> base = small_png();
    const std::string key(kPngSourceKey);
    const std::string z = zlib_compress(kSourceJson);
    const std::vector<std::pair<std::string, std::string>> forms = {
        {"tEXt", key + std::string(1, '\0') + kSourceJson},
        {"zTXt", key + std::string(2, '\0') + z},
        {"iTXt", key + std::string(5, '\0') + kSourceJson},
        {"iTXt", key + std::string("\0\1\0\0\0", 5) + z},
    };
    for (const auto& [type, body] : forms) {
        INFO(type);
        const auto png = with_chunk(base, type, body);
        auto got = read_png_source(png);
        REQUIRE_MESSAGE(got.ok(), got.error().message);
        REQUIRE(got->has_value());
        CHECK((**got)["provenance"]["caption"] == "hello");
        // Strip removes it whatever its kind, and gives back the file as it was.
        std::vector<std::uint8_t> copy = png;
        auto stripped = strip_png_source(copy);
        REQUIRE(stripped.ok());
        CHECK(*stripped);
        CHECK(copy == base);
    }
    // A compressed chunk whose stream does not unpack is an error that says so, not "no source".
    for (const auto& [type, body] : std::vector<std::pair<std::string, std::string>>{
             {"zTXt", key + std::string(2, '\0') + "not a zlib stream"},
             {"iTXt", key + std::string("\0\1\0\0\0", 5) + "not a zlib stream"}}) {
        INFO(type);
        auto got = read_png_source(with_chunk(base, type, body));
        REQUIRE_FALSE(got.ok());
        CHECK(got.error().message.find("cannot be unpacked") != std::string::npos);
        CHECK_FALSE(got.error().hint.empty());
    }
}

TEST_CASE("embedded source in a PNG: bytes after IEND are kept by writing and stripping, never read as source") {
    std::vector<std::uint8_t> png = small_png();
    const std::vector<std::uint8_t> trailer = {'t', 'r', 'a', 'i', 'l'};
    png.insert(png.end(), trailer.begin(), trailer.end());
    const std::vector<std::uint8_t> before = png;
    const Json src = embedded_source_of(parse(R"({"origin":"original","caption":"x"})"));
    REQUIRE(write_png_source(png, src).ok());
    CHECK(std::equal(trailer.begin(), trailer.end(), png.end() - std::ptrdiff_t(trailer.size())));
    auto got = read_png_source(png);
    REQUIRE(got.ok());
    CHECK(got->has_value());
    auto stripped = strip_png_source(png);
    REQUIRE(stripped.ok());
    CHECK(*stripped);
    CHECK(png == before);
    // A source-shaped chunk after IEND is not read.
    std::vector<std::uint8_t> late = before;
    const auto withSource =
        with_chunk(small_png(), "iTXt", std::string(kPngSourceKey) + std::string(5, '\0') + kSourceJson);
    const auto chunkLen = std::ptrdiff_t(withSource.size() - small_png().size());
    late.insert(late.end(), withSource.begin() + 33, withSource.begin() + 33 + chunkLen);
    auto none = read_png_source(late);
    REQUIRE(none.ok());
    CHECK_FALSE(none->has_value());
}

TEST_CASE("embedded source in a PNG: invalid UTF-8 in a caption never reaches the file as bad JSON") {
    std::vector<std::uint8_t> png = small_png();
    Json prov = parse(R"({"origin":"original"})");
    prov["caption"] = std::string("bad \xC3\x28 caption");  // not UTF-8 (a lone lead byte)
    auto r = write_png_source(png, embedded_source_of(prov));
    if (r.ok()) {
        // Replaced by U+FFFD: what is written parses and carries the replacement.
        auto got = read_png_source(png);
        REQUIRE_MESSAGE(got.ok(), got.error().message);
        REQUIRE(got->has_value());
        CHECK((**got)["provenance"]["caption"].get<std::string>().find("\xEF\xBF\xBD") != std::string::npos);
    } else {
        CHECK_FALSE(r.error().message.empty());
        CHECK_FALSE(r.error().hint.empty());
        CHECK(png == small_png());
    }
}
