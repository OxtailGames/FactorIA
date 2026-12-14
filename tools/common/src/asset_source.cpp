#include "fa/tooling/asset_source.h"

#include <algorithm>
#include <cstring>
#include <span>
#include <utility>
#include <string>

#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/tooling/licenses.h"

namespace fa {

namespace {

Json provenance_part(const Json& embedded) {
    if (!embedded.is_object()) return Json::object();
    if (auto it = embedded.find("provenance"); it != embedded.end() && it->is_object()) return *it;
    if (embedded.contains("factoria")) return Json::object();
    return embedded;  // already a bare provenance object
}

Result<void> check_source(const Json& j) {
    if (!j.is_object())
        return Error{"embedded source: expected an object, got " + describe_json_value(j),
                     "Write {\"factoria\": \"assetSource/1\", \"provenance\": {...}}."};
    const std::vector<std::string> keys = {"factoria", "provenance", "recipe"};
    for (const auto& [k, v] : j.items())
        if (std::find(keys.begin(), keys.end(), k) == keys.end())
            return Error{"embedded source#/" + k + ": unknown key",
                         did_you_mean(k, keys) + " An embedded source has factoria, provenance and recipe."};
    auto f = j.find("factoria");
    if (f == j.end())
        return Error{"embedded source#/factoria: missing", "Start the object with \"factoria\": \"assetSource/1\"."};
    if (!f->is_string() || f->get<std::string>() != kAssetSourceFormat)
        return Error{"embedded source#/factoria: expected \"assetSource/1\", got " + describe_json_value(*f),
                     "This reader knows \"assetSource/1\" only; a newer one needs a newer engine."};
    auto p = j.find("provenance");
    if (p == j.end() || !p->is_object())
        return Error{
            "embedded source#/provenance: expected an object" +
                (p == j.end() ? std::string(" (missing)") : ", got " + describe_json_value(*p)),
            "Write the assets.json provenance record there: {\"origin\": \"imported\", \"date\": \"2026-12-01\"}."};
    if (auto r = validate_provenance_extras(*p, "embedded source#/provenance"); !r) return r.error();
    if (auto rc = j.find("recipe"); rc != j.end() && !rc->is_object())
        return Error{"embedded source#/recipe: expected an object, got " + describe_json_value(*rc),
                     "Write {\"command\": ..., \"args\": {...}} as in provenance.recipe, or remove the key."};
    return {};
}

// ---- PNG chunks -----------------------------------------------------------------------------------------------------

struct Chunk {
    std::size_t begin = 0;  // offset of the length field
    std::size_t end = 0;    // one past the CRC
    std::string type;
    std::size_t dataBegin = 0;
    std::size_t dataSize = 0;
};

// Every chunk of a whole PNG, or false when the bytes are not one (signature, chunks inside the bytes, IEND last).
bool read_chunks(std::span<const std::uint8_t> png, std::vector<Chunk>& out) {
    static const std::uint8_t sig[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    if (png.size() < 8 + 12 || std::memcmp(png.data(), sig, 8) != 0) return false;
    std::size_t pos = 8;
    while (pos < png.size()) {
        if (png.size() - pos < 12) return false;
        const std::uint64_t len = (std::uint64_t(png[pos]) << 24) | (std::uint64_t(png[pos + 1]) << 16) |
                                  (std::uint64_t(png[pos + 2]) << 8) | std::uint64_t(png[pos + 3]);
        if (len > png.size() - pos - 12) return false;
        Chunk c;
        c.begin = pos;
        c.type.assign(reinterpret_cast<const char*>(png.data() + pos + 4), 4);
        c.dataBegin = pos + 8;
        c.dataSize = static_cast<std::size_t>(len);
        c.end = pos + 12 + c.dataSize;
        out.push_back(c);
        pos = c.end;
        if (out.back().type == "IEND") break;
    }
    return !out.empty() && out.back().type == "IEND" && out.front().type == "IHDR" && pos == png.size();
}

bool is_text_chunk(const std::string& t) { return t == "tEXt" || t == "zTXt" || t == "iTXt"; }

bool keyword_is(std::span<const std::uint8_t> png, const Chunk& c, std::string_view key) {
    const std::string_view data(reinterpret_cast<const char*>(png.data() + c.dataBegin), c.dataSize);
    const std::size_t nul = data.find('\0');
    return nul != std::string_view::npos && data.substr(0, nul) == key;
}

}  // namespace

Json embedded_source_of(const Json& provenance, const Json* recipe) {
    Json p = provenance.is_object() ? provenance : Json::object();
    Json r;
    if (auto it = p.find("recipe"); it != p.end()) {
        if (it->is_object()) r = *it;
        p.erase("recipe");
    }
    p.erase("extras");
    // No `date`: the embedded copy is a function of the record's other fields, so making the same asset again on another day gives
    // the same bytes (assets.regenerate says "unchanged", a recipe's input hashes stay right, git sees no churn). assets.json has the date.
    p.erase("date");
    if (recipe && recipe->is_object()) r = *recipe;
    Json out = Json::object({{"factoria", kAssetSourceFormat}, {"provenance", p}});
    if (r.is_object()) out["recipe"] = r;
    return out;
}

Result<Json> parse_embedded_source(std::string_view text) {
    auto j = parse_json(text, "embedded source");
    if (!j)
        return Error{j.error().message,
                     "An embedded source is JSON: {\"factoria\": \"assetSource/1\", \"provenance\": {...}}."};
    if (auto r = check_source(*j); !r) return r.error();
    return *j;
}

Json merge_embedded_into_provenance(const Json& existing, const Json& embedded) {
    Json out = provenance_part(embedded);
    if (auto it = out.find("factoria"); it != out.end()) out.erase("factoria");
    if (existing.is_object())
        for (const auto& [k, v] : existing.items()) out[k] = v;
    if (!out.contains("recipe") && embedded.is_object()) {
        if (auto rc = embedded.find("recipe"); rc != embedded.end() && rc->is_object()) out["recipe"] = *rc;
    }
    return out;
}

SourceFromFile provenance_from_file(std::string_view path, std::span<const std::uint8_t> bytes,
                                    const Json& explicitFields) {
    SourceFromFile out;
    out.provenance = explicitFields.is_object() ? explicitFields : Json::object();
    auto read = read_source_for(path, bytes);
    if (!read) {
        out.warning = "The file carries an embedded source that cannot be read, so it was imported without it: " +
                      read.error().message + (read.error().hint.empty() ? "" : " " + read.error().hint) +
                      " Record its source with assets.set_provenance.";
        return out;
    }
    if (!read->has_value()) return out;
    const Json& embedded = **read;
    out.carried = true;
    Json merged = merge_embedded_into_provenance(out.provenance, embedded);
    // The recipe of a file made in another project names that project's paths and inputs: assets.regenerate would run it here.
    if (!out.provenance.contains("recipe") && merged.contains("recipe")) {
        merged.erase("recipe");
        out.recipeLeftOut = true;
    }
    for (const auto& [k, v] : merged.items())
        if (!out.provenance.contains(k)) out.fromFile.push_back(k);
    out.provenance = std::move(merged);
    return out;
}

Result<void> write_png_source(std::vector<std::uint8_t>& png, const Json& source) {
    if (auto r = check_source(source); !r) return r.error();
    const std::string text = source.dump(-1, ' ', false, Json::error_handler_t::replace);
    return png_text_set(png, kPngSourceKey, text);
}

Result<std::optional<Json>> read_png_source(std::span<const std::uint8_t> png) {
    const std::optional<std::string> text = png_text_get(png, kPngSourceKey);
    if (!text) return std::optional<Json>{};
    auto j = parse_embedded_source(*text);
    if (!j) return Error{"PNG chunk " + std::string(kPngSourceKey) + ": " + j.error().message, j.error().hint};
    return std::optional<Json>{*j};
}

Result<bool> strip_png_source(std::vector<std::uint8_t>& png) {
    std::vector<Chunk> chunks;
    if (!read_chunks(png, chunks))
        return Error{"not a whole PNG file (signature, chunk lengths or IEND are wrong)",
                     "Pass the bytes of a complete .png file."};
    std::vector<std::uint8_t> out(png.begin(), png.begin() + 8);
    bool removed = false;
    for (const Chunk& c : chunks) {
        if (is_text_chunk(c.type) && keyword_is(png, c, kPngSourceKey)) {
            removed = true;
            continue;
        }
        out.insert(out.end(), png.begin() + static_cast<std::ptrdiff_t>(c.begin),
                   png.begin() + static_cast<std::ptrdiff_t>(c.end));
    }
    if (removed) png = std::move(out);
    return removed;
}

}  // namespace fa
