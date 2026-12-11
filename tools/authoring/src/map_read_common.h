// What the Tiled and the LDtk reader share: path rules, the reading context, JSON accessors that never throw and the
// custom properties. Private to tools/authoring (see map_model.h for the model and the rules).
#pragma once

#include <cstdint>
#include <string>
#include <string_view>

#include "map_model.h"

namespace fa::maps::detail {

// ---- Paths (forward slashes, UTF-8 bytes, lexical only: no file is touched) ---------------------------------------------

std::string
normalize_path(std::string_view path);      // "a\\b/../c/./d" -> "a/c/d"; a relative path keeps its leading "../"
std::string dir_of(std::string_view path);  // "a/b/c.tmx" -> "a/b", "c.tmx" -> ""
std::string join_path(std::string_view dir, std::string_view rel);
bool is_absolute_path(std::string_view path);  // "/x", "\\x", "C:..." and "//host"
std::string file_stem(std::string_view path);
std::string lower_extension(std::string_view path);  // ".tmx"
// True when `normalized` is `root` or below it. An empty root means the current folder: no leading "..".
bool path_inside(std::string_view normalized, std::string_view root);

// ---- Where a message points -------------------------------------------------------------------------------------------

struct Where {
    std::string file;
    int line = 0, column = 0;
    std::string pointer;
};

// What one read has used against the limits. The LDtk reader shares one across all the levels of a project.
struct Budget {
    std::uint64_t files = 0, props = 0, objects = 0, cells = 0, copies = 0;
};

class Ctx {
public:
    Ctx(const MapReadOptions& options, MapModel& model, std::string mapFile);

    const MapReadOptions& options() const { return opt_; }
    const MapReadLimits& lim() const { return opt_.mapLimits; }
    MapModel& model() { return model_; }
    const std::string& map_file() const { return mapFile_; }
    void share_budget(Budget* b) { b_ = b; }

    void warn(const Where& at, std::string message, std::string hint = {});
    Error error(const Where& at, const std::string& message, const std::string& hint) const;

    // A reference found in `fromFile` (a tileset, an image, a template, a level file): the normalised path, or "" with a
    // warning when it is empty, absolute or leaves the root.
    std::string resolve(std::string_view fromFile, std::string_view ref, const Where& at, const char* what);
    // Reads a text file the map names (already resolved). Counts against maxFiles and the file size limit.
    Result<std::string> read(const std::string& path, const Where& at);

    // Counters against limits; each returns an error when the limit is over.
    Result<void> count_properties(std::uint64_t n, const Where& at);
    // Gives back `n` properties that were counted ahead of reading them (a template merge counts the lists to refuse a hostile one
    // before any work, and the merged list is counted again when it is read).
    void uncount_properties(std::uint64_t n);
    Result<void> count_objects(std::uint64_t n, const Where& at);
    Result<void> count_cells(std::uint64_t n, const Where& at);
    // Tileset entries copied into one more model (LDtk gives every level its own copy of the project's tilesets).
    Result<void> count_copies(std::uint64_t n, const Where& at);

private:
    const MapReadOptions& opt_;
    MapModel& model_;
    std::string mapFile_;
    std::string root_;
    Budget own_;
    Budget* b_ = &own_;
};

// ---- JSON accessors: missing or mistyped = the default, nothing throws ----------------------------------------------

const Json* jfind(const Json& obj, const char* key);
double jnum(const Json& obj, const char* key, double def = 0);
int jint(const Json& obj, const char* key, int def = 0);  // clamped to int
bool jbool(const Json& obj, const char* key, bool def = false);
std::string jstr(const Json& obj, const char* key, std::string def = {});
int to_int_clamped(double v);

// ---- Properties -------------------------------------------------------------------------------------------------

std::string normalize_tiled_color(std::string_view color);  // "#AARRGGBB" -> "#rrggbbaa", "#RRGGBB" -> "#rrggbb"
// Tiled JSON properties: [{name,type,value,propertytype}] or the old {"name": value} object.
Result<void> parse_tiled_properties(Ctx& ctx, const Json& node, const char* key, const Where& at, MapProperties& out);
int json_depth(const Json& v, int cap);  // levels of arrays/objects, stops counting at cap

// A global tile id from a raw value that carries Tiled's flip flags in bits 31 (horizontal), 30 (vertical), 29 (diagonal).
// `hexRotation` is set when bit 28 was on (the 120 degree flag of hexagonal maps, which the engine has no equivalent for).
std::int32_t tiled_gid_to_tile(std::uint32_t raw, bool* hexRotation = nullptr);

// Tiled and LDtk readers, called by read_map_file.
Result<void> finish_model(Ctx& ctx);  // sorts and checks the tilesets of a model (overlap, duplicates)

}  // namespace fa::maps::detail
