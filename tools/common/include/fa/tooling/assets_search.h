// assets.search: find an asset by what it shows or sounds like ("a red potion", "footstep on gravel", "short loud sound").
//
// Read-only and offline: no network, no model. The words of the query are matched against text (the path and name parts, the
// kind, the tags, the caption, the generation prompt and the other provenance text of assets.json) and against features
// computed from the file itself (the colours an image is made of, its size, its transparency, pixel art or smooth; the length,
// loudness and timbre of a sound; the size, parts and materials of a model). The score is a sum of documented per-field weights
// (docs/ASSETS.md, "Finding an asset: assets.search"); ties keep the path order, so the same project gives the same answer.
//
// The features are computed once per file and cached in `.factoria/assets-search.json` (a versioned format), keyed by the
// file's size, times and identity, so a second search reads no asset file and a changed file is the only one measured again.
// A missing, old or damaged cache is rebuilt, never an error. search() does not touch the process-wide VFS root, so the editor
// may call it from a worker thread (the command is the same function).
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

void register_assets_search_commands(CommandRegistry& registry, const std::string& projectDir);

namespace assets_search {

inline constexpr const char* kCacheFile = ".factoria/assets-search.json";
inline constexpr const char* kCacheFormat = "factoria.assets-search/1";
inline constexpr int kCacheVersion = 1;

// Deterministic caps (counts and sizes, never time): what a search does depends on the project, not on the speed of the machine.
inline constexpr std::size_t kMaxAssets = 20000;  // files looked at; more are left out and `truncated` says so
inline constexpr std::size_t kMaxQueryChars = 500;
inline constexpr std::size_t kMaxQueryWords = 12;
inline constexpr int kDefaultLimit = 20;
inline constexpr int kMaxLimit = 200;
inline constexpr std::size_t kMaxComputePerSearch =
    1500;  // files measured in one call; the rest the next call measures
inline constexpr std::uint64_t kMaxFeatureBytes = 64ull << 20;  // a file over this is listed by its text only
inline constexpr std::uint64_t kMaxFeaturePixels = 1ull
                                                   << 24;  // a picture over this (16 MP) is listed by its text only
inline constexpr double kMaxAudioSeconds = 10.0;           // the timbre is measured on the first 10 s

struct Options {
    std::string query;
    std::string
        kind;  // "", "texture", "audio", "model", "font", "video", "hdri", "geometryCache" (also image, sound, mesh)
    int limit = kDefaultLimit;
    std::size_t maxCompute = kMaxComputePerSearch;
    bool saveCache = true;
    const std::atomic<bool>* cancel =
        nullptr;  // checked between files: set, and search() returns what it has (cancelled)
};

// One reason an asset matched: the field it matched in, the word of the asset, the word of the query and the points it adds
// (rounded to 2 decimals).
struct Why {
    std::string
        field;  // name, path, tags, caption, prompt, text, kind, colour, size, transparency, style, duration, loudness, timbre, material, part
    std::string word;   // the word of the asset ("red", "gravel", "2.4 s")
    std::string query;  // the query word it answered
    double points = 0;
};

struct Hit {
    std::string path;
    std::string kind;
    double score = 0;     // the sum of the points times (0.5 + 0.5 * coverage), 2 decimals
    double coverage = 0;  // the share of the query's words that found something, 2 decimals
    std::string caption;  // the caption of assets.json, when there is one
    std::vector<Why> why;
};

struct Stats {
    std::size_t assets = 0;    // files looked at (of the kind asked)
    std::size_t reused = 0;    // features taken from the cache
    std::size_t computed = 0;  // features measured in this call
    std::size_t pending = 0;   // files whose features wait for the next call (maxCompute reached)
    std::size_t skipped =
        0;  // files that gave no features (too large, damaged, a format it cannot read): listed by text only
    std::size_t filesRead = 0;  // asset files opened and read in this call (0 when the cache holds everything)
    bool truncated = false;     // more than kMaxAssets files: the rest is not searched
    bool cancelled = false;
    bool cacheRebuilt = false;  // the cache was missing, of another version or damaged
    bool cacheSaved = false;
    std::string cacheNote;  // why the cache was not saved (a file another program holds open, a read-only folder)
};

struct SearchResult {
    std::vector<std::string> words;  // the query as it was read: stop words dropped, lowercase
    std::size_t matches = 0;         // assets with a score above 0 (hits holds the first `limit`)
    std::vector<Hit> hits;
    Stats stats;
};

// Searches the project at `projectDir`. An empty query or an unknown kind is an error with a hint.
Result<SearchResult> search(const std::filesystem::path& projectDir, const Options& options);

// The query read as the search reads it: lowercase words (camelCase, snake_case and kebab-case split), the stop words dropped.
std::vector<std::string> query_words(const std::string& query);
// The words of a path or a name (the same split): "assets/sfx/FootstepGravel_01.wav" gives sfx footstep gravel 01 wav.
std::vector<std::string> split_words(const std::string& text);
// The colour name of an sRGB colour from the fixed table ("red", "dark green", "light grey"...).
std::string colour_name(std::uint8_t r, std::uint8_t g, std::uint8_t b);

Json hit_to_json(const Hit& hit);
Json result_to_json(const SearchResult& result);

}  // namespace assets_search
}  // namespace fa
