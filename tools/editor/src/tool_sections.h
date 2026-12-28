#pragma once

// The viewport tools' sections of the Inspector as the editor holds them (tool_sections.cpp): the
// views, which entity each armed tool was armed on, and the pictures they show.

#include <array>
#include <cstddef>
#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "bone_section.h"
#include "foliage_section.h"
#include "painter_pictures.h"
#include "review_loader.h"
#include "soft_body_section.h"
#include "spline_section.h"
#include "terrain_section.h"
#include "tilemap_section.h"
#include "vehicle_section.h"

namespace fa::editor {

// Vehicle has no tool to arm: its section only shows and tunes, and works in play too.
enum class ToolKind { Terrain, Foliage, Tilemap, Spline, Bone, Vehicle, SoftBody };
inline constexpr std::size_t kToolKinds = 7;
inline constexpr std::array<ToolKind, kToolKinds> kToolKindList{ToolKind::Terrain, ToolKind::Foliage, ToolKind::Tilemap,
                                                                ToolKind::Spline,  ToolKind::Bone,    ToolKind::Vehicle,
                                                                ToolKind::SoftBody};

// What a tool is called where it is opened from (the Panels list, the quick open): no window has these ids any more.
struct ToolSectionEntry {
    const char* id;       // "terrainTool"
    const char* section;  // the InspectorSection's id
    toolui::TextKey name, about;
    toolui::Icon icon;
};
const std::array<ToolSectionEntry, kToolKinds>& tool_section_entries();
// The strings of the sections.
const Json& tool_section_strings();

// The tileset image, the layers' albedos and single tiles as they are drawn, read off the main thread.
class ToolPictures {
public:
    ToolPictures();

    static constexpr int kThumbnailSide = 64;
    static constexpr std::size_t kThumbnails = 32;  // albedos kept; another one starts the list again
    static constexpr int kTileCells = 9;            // a side of the atlas of single tiles: more than a map's brushes
    static constexpr std::size_t kUploadPixels = std::size_t(1) << 21;  // a frame

    // `stamp` moves when a file of the project may have changed: what is shown is read again (and stays until then).
    const ToolTileset* tileset(const std::string& projectDir, const std::string& path, std::uint64_t stamp);
    std::optional<ToolThumbnail> albedo(const std::string& projectDir, const std::string& path, std::uint64_t stamp);
    // The tile value `value` (flips included) of the tileset: the pick's preview (`preview`) or a terrain's brush.
    std::optional<ToolThumbnail> tile(const Tilemap& tm, int value, bool preview);
    // Takes what was read and sends what is marked. True: something shown changed.
    bool update();
    bool busy() const;

    PainterPictures store;

private:
    struct Thumbnail {
        Image pixels;
        std::unique_ptr<ImagePicture> picture;
        std::uint64_t stamp = 0;
        bool failed = false;
    };
    void compose(const Tilemap& tm, int value, int cell);

    ReviewLoader loader_;
    // the tileset
    std::string tilesetPath_;
    std::uint64_t tilesetStamp_ = 0, tilesetGen_ = 0;
    Image tilesetPixels_;
    std::unique_ptr<ImagePicture> tilesetPicture_;
    ToolTileset tileset_;
    std::map<std::string, Thumbnail> thumbnails_;
    // single tiles, composed on the CPU (a picture drawn over a rect cannot be transposed)
    Image atlas_;
    std::unique_ptr<ImagePicture> atlasPicture_;
    std::map<int, int> cells_;  // tile value -> cell (cell 0 is the preview's)
    std::uint64_t atlasSerial_ = 0;
    int previewValue_ = -2;
    bool atlasRestarted_ = false;  // it filled up and began again: the rows built before that ask anew
    Vec2 cutSize_;                 // tileSize, margin and spacing the cells were composed with
    int cutGap_ = 0, cutColumns_ = 0;
};

struct ToolSections {
    TerrainSection terrain;
    FoliageSection foliage;
    TilemapSection tilemap;
    SplineSection spline;
    BoneSection bones;
    VehicleSection vehicle;
    SoftBodySection softBody;
    std::string bodyId;                            // the Inspector's body as the last build laid it out
    std::array<std::string, kToolKinds> armedFor;  // the entity an armed tool was armed on
    std::uint32_t otherTools = 0;                  // the other viewport tools that were on: one more gives ours up
    std::uint64_t focusLosses = 0;
    bool strokeSeen = false;  // a stroke was going at the last frame: its Escape gives up the stroke, not the tool
    std::string reveal;       // the section to bring into sight
    int revealTries = 0;
    std::size_t shown = 0;  // of what the sections say: another value builds them again
    std::vector<TilemapLayerRow> layers;
    ToolPictures pictures;
};

}  // namespace fa::editor
