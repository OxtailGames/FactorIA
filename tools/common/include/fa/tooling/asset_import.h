// Importing files into a project: the commands assets.import and assets.slice_sheet (docs/ASSETS.md, "Importing files").
//
//   assets.import      brings a file made elsewhere into assets/ and records where it came from in assets.json:
//                      png/jpg/tga/bmp, wav/ogg/mp3, ttf/otf and glTF are copied; Aseprite and PSD become a PNG (an
//                      Aseprite file a sprite sheet with its clips); OBJ becomes a glTF; FBX is converted to glb by
//                      FBX2glTF or Blender; a video (mp4, mov, webm...) is converted to an MPEG-1 .mpg by ffmpeg.
//   assets.draw_icon   draws the game icon and the Android adaptive-icon foreground from shapes and text.
//   assets.slice_sheet makes an image playable by SpriteAnimator: checks a uniform grid, or finds the frames of a
//                      sheet with transparent gutters and repacks them into a uniform grid.
#pragma once

#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/import_limits.h"

namespace fa {

// (assets.synth_sound, assets.generate_loop and assets.convert_audio, the offline sound makers, are registered with them.)
// Registers assets.import and assets.slice_sheet for the project at `projectDir`.
void register_asset_commands(CommandRegistry& registry, const std::string& projectDir);

// What assets.import accepts: every file extension it reads (lower case, with the dot) and the importer that reads it ("aseprite",
// "psd", "obj", "copy", "midi"...), sorted by extension. The coverage test of tools/fuzz reads it: a reader of a new format brings a
// fuzz target (tools/fuzz/README.md).
struct AssetImporterInfo {
    std::string extension;
    std::string importer;
};
std::vector<AssetImporterInfo> asset_importers();

// The programs that convert an FBX file. An empty path means "not installed". Only tests change them; by default
// assets.import looks at this machine: $FACTORIA_FBX2GLTF, else FBX2glTF in PATH, and Blender in PATH or in its
// standard install folders.
struct FbxConverters {
    std::string fbx2gltf;
    std::string blender;
};
FbxConverters find_fbx_converters();
// Replaces what assets.import uses for FBX files until the next call; nullptr goes back to find_fbx_converters().
void set_fbx_converters(const FbxConverters* converters);

// The ffmpeg that converts a video (.mp4 .mov .webm .mkv .avi .m4v) to the .mpg the Video component plays. Only tests change it:
// by default assets.import uses find_ffmpeg() ($FACTORIA_FFMPEG, "publish" in export.json, PATH, then the copy `factoria setup
// ffmpeg` installs). A path replaces it until the next call, "" means "not installed", nullptr goes back to find_ffmpeg().
void set_video_ffmpeg(const std::string* path);

// The "importLimits" of the project's factoria.json (docs/assets/ASSETS_IMPORT.md, "Import limits"), for the tools above
// fa_tooling that decode a project picture (the AI review and the image providers). The defaults when the project has none, has
// no factoria.json, or its table is invalid (project.validate says which).
ImportLimits import_limits_of_project(const std::string& projectDir);
ImportLimits import_limits_of_project(const std::filesystem::path& projectDir);  // a folder held as a path

}  // namespace fa
