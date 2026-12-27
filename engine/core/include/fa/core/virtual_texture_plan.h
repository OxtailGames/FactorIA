// Which pictures of a project are virtual textures (import setting "virtual"): one rule for a development run of the
// engine and for an export (docs/assets/ASSETS_VIRTUAL_TEXTURES.md).
#pragma once

#include <functional>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa {

// Who names a picture in the files of a project.
struct VtUses {
    // The maps a mesh is drawn with, which page: a model's own materials, a MeshRenderer or GeometryCache.
    bool mesh = false;
    // Anything else, which reads the whole picture: 2D, UI, sprites, sky, decals, terrain, a script, a data file, and a
    // shader material's own textures (its sampler reads them as they are).
    bool other = false;
    bool data = false;  // every use is a shader material's data texture: its mips are not averaged as colour
    bool named() const { return mesh || other; }
};

// The text (or bytes) of a project file; nothing when it cannot be read.
using VtReadFile = std::function<std::optional<std::string>(const std::string& file)>;

// Changes when the file's content may have changed; "" when that is not known (the file is then read every time).
using VtFileStamp = std::function<std::string(const std::string& file)>;

// Who names every picture of a project: the files are read once, and again only those whose stamp changed. Skipped: what
// no export ships (hidden folders, tools/, tests/, scripts/autoplay.js, build/, types/, node_modules/, earlier exports)
// and assets.json, which only says how a file is imported.
class VtUseIndex {
public:
    void refresh(const std::vector<std::string>& files, const VtReadFile& read, const VtFileStamp& stamp = {});
    // `path`: project-relative, forward slashes.
    VtUses uses_of(const std::string& path) const;

    // What one file names.
    struct File {
        std::string stamp;
        std::set<std::string> mesh;                    // paths
        std::vector<std::string> other, colour, data;  // texts that hold a path
    };

private:
    std::map<std::string, File> files_;
};

// One question to an index made for it.
VtUses vt_texture_uses(const std::string& path, const std::vector<std::string>& files, const VtReadFile& read);

// What the rule asks about one picture. `size` reads its header; `uses` looks at the project (asked only when needed).
struct VtQuestion {
    std::string path;
    std::string mode;  // the effective "virtual": the default of the project or the file's own
    std::string own;   // the file's own "virtual", "" for none
    std::function<bool(const std::string&)> exists;
    std::function<std::optional<std::pair<int, int>>(const std::string&)> size;
    std::function<VtUses(const std::string&)> uses;
};

struct VtPlan {
    bool pages = false;   // cut into pages
    bool joined = false;  // name.1001.png and the tiles beside it are one picture
    bool hint = false;    // numbered tiles that a mesh draws, left apart because nothing says to join them
    std::vector<std::vector<std::string>> tiles;  // rows of files, tile row 0 first; "" for a tile that is left out
    int width = 0, height = 0;                    // of the picture, or of the joined set (0: not read)
    int tileWidth = 0, tileHeight = 0;            // of one file
};

// "auto": a large picture that meshes draw and nothing else names. "on": this picture, whatever its use; on the 1001 file
// of a numbered set it joins the tiles, which nothing else does. "off": never. Any other word counts as "auto".
VtPlan vt_plan(const VtQuestion& question);
bool vt_mode_known(std::string_view mode);

// What the page builder decodes a picture with: up to maxVirtualTexturePixels (or maxImagePixels when that is more), and
// the bytes those pixels unpack to.
ImportLimits vt_import_limits(const ImportLimits& limits);
// Ok when a picture (or one tile) of `width` x `height` is within that; otherwise the import limit's error, whose hint also
// names the tile set and says what memory the import takes.
Result<void> vt_check_size(const ImportLimits& limits, int width, int height, const std::string& file);

}  // namespace fa
