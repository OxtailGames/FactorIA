// What `project.export {server: true}` does differently (docs/EXPORTING.md, "A server of its own"): the pictures and
// sounds only a client draws or plays ship as small stand-ins, the player is a console program on Windows, and a marker
// file beside it makes it start as a dedicated server.
//
// A stand-in keeps everything the game's logic can ask about the file: a picture keeps its size (sprite sheets, tile
// rules and scene bounds are computed from it) and a sound keeps its length (a script may wait for its end). Only the
// pixels and the samples go. The pictures the simulation reads pixel by pixel (the heights, holes and splat of a
// Terrain) ship as they are.
#include <algorithm>
#include <cstring>
#include <set>

#include "export_internal.h"
#include "fa/audio/analysis.h"
#include "fa/audio/convert.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/tooling/pe_icon.h"

namespace fa::export_detail {

namespace {

constexpr std::uint64_t kMaxStandInPixels = 64ull << 20;  // a picture past this ships as it is (no huge buffer here)
constexpr int kStandInRate = 8000;

bool is_picture(const std::string& ext) {
    return ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".tga" || ext == ".bmp";
}

// Every string anywhere inside `value`, into `out`.
void collect_strings(const Json& value, std::set<std::string>& out) {
    if (value.is_string()) out.insert(value.get<std::string>());
    if (value.is_structured())
        for (const auto& item : value) collect_strings(item, out);
}

// The strings of every Terrain component under `value`, however a scene, a prefab or an override spells it.
void collect_terrain_strings(const Json& value, std::set<std::string>& out) {
    if (value.is_object()) {
        for (auto it = value.begin(); it != value.end(); ++it) {
            const std::string& key = it.key();
            if (key == "Terrain" || key.starts_with("Terrain.") || key.starts_with("Terrain/"))
                collect_strings(it.value(), out);
            else
                collect_terrain_strings(it.value(), out);
        }
    } else if (value.is_array()) {
        for (const auto& item : value) collect_terrain_strings(item, out);
    }
}

// The pictures of `files` the simulation reads: the ones a Terrain names, and the ones named by a script or data file
// that also speaks of a terrain's maps (a map set while the game runs).
std::set<std::string> simulation_pictures(const ExportAssets& ea) {
    std::set<std::string> pictures;
    for (const std::string& f : ea.files)
        if (is_picture(fs::extension(f))) pictures.insert(f);
    std::set<std::string> kept;
    if (pictures.empty()) return kept;
    for (const std::string& f : ea.files) {
        const std::string ext = fs::extension(f);
        const bool script = ext == ".js" || ext == ".ts" || ext == ".mjs";
        if (!script && ext != ".json") continue;
        const auto text = read_file(ea.project.dir / stdfs::path(std::u8string(f.begin(), f.end())));
        if (!text) continue;
        if (!script) {
            if (auto json = parse_json(*text, f); json.ok()) {
                std::set<std::string> named;
                collect_terrain_strings(*json, named);
                for (std::string name : named) {
                    if (name.starts_with("./")) name.erase(0, 2);
                    if (pictures.count(name)) kept.insert(name);
                }
            }
            if (f.ends_with(".scene.json") || f.ends_with(".prefab.json") || f == "assets.json") continue;
        }
        if (text->find("heightmap") == std::string::npos && text->find("holes") == std::string::npos &&
            text->find("splat") == std::string::npos)
            continue;
        for (const std::string& picture : pictures)
            if (text->find(picture) != std::string::npos) kept.insert(picture);
    }
    return kept;
}

// A WAV of `frames` silent mono samples at kStandInRate, 8 or 16 bits each.
std::vector<std::uint8_t> silent_wav(std::uint32_t frames, int bits) {
    const std::uint32_t dataBytes = frames * static_cast<std::uint32_t>(bits / 8);
    std::vector<std::uint8_t> wav;
    wav.reserve(44 + static_cast<std::size_t>(dataBytes));
    const auto text = [&](const char* four) { wav.insert(wav.end(), four, four + 4); };
    const auto number = [&](std::uint32_t v, int bytes) {
        for (int i = 0; i < bytes; ++i) wav.push_back(static_cast<std::uint8_t>(v >> (8 * i)));
    };
    text("RIFF");
    number(36 + dataBytes, 4);
    text("WAVE");
    text("fmt ");
    number(16, 4);
    number(1, 2);  // PCM
    number(1, 2);  // mono
    number(kStandInRate, 4);
    number(static_cast<std::uint32_t>(kStandInRate * (bits / 8)), 4);
    number(static_cast<std::uint32_t>(bits / 8), 2);
    number(static_cast<std::uint32_t>(bits), 2);
    text("data");
    number(dataBytes, 4);
    wav.resize(wav.size() + dataBytes, bits == 8 ? 128 : 0);  // unsigned 8-bit silence is the middle
    return wav;
}

// The stand-in of the picture or sound `bytes`; empty when there is none (the file then ships as it is).
std::vector<std::uint8_t> stand_in(const std::string& ext, const std::vector<std::uint8_t>& bytes) {
    if (is_picture(ext)) {
        const auto size = image_size(bytes.data(), bytes.size());
        if (!size.ok() || size->width <= 0 || size->height <= 0) return {};
        const std::uint64_t pixels = static_cast<std::uint64_t>(size->width) * static_cast<std::uint64_t>(size->height);
        if (pixels > kMaxStandInPixels) return {};
        const std::vector<std::uint8_t> black(static_cast<std::size_t>(pixels), 0);
        // PNG under any of the names: the engine reads a picture by its bytes, not by its extension.
        return encode_png_gray8(size->width, size->height, black.data());
    }
    if (ext != ".wav" && ext != ".ogg" && ext != ".qoa") return {};  // no encoder writes the others (.mp3)
    const auto sound = decode_audio(bytes, ext);
    if (!sound.ok() || sound->rate <= 0 || sound->channels <= 0) return {};
    const double seconds = static_cast<double>(sound->samples.size()) / sound->channels / sound->rate;
    if (seconds > 4.0 * 3600.0) return {};
    const auto frames = static_cast<std::uint32_t>(seconds * kStandInRate + 0.5);
    if (frames == 0) return {};
    if (ext == ".wav") return silent_wav(frames, 8);
    auto encoded = ext == ".ogg" ? encode_vorbis(silent_wav(frames, 16), 0.0) : encode_qoa(silent_wav(frames, 16));
    return encoded.ok() ? std::move(*encoded) : std::vector<std::uint8_t>{};
}

}  // namespace

Result<void> stand_in_client_assets(ExportAssets& ea) {
    std::set<std::string> read = simulation_pictures(ea);
    for (std::string name : ea.project.serverKeep) {
        if (name.starts_with("./")) name.erase(0, 2);
        const std::string folder = name.ends_with('/') ? name : name + "/";
        bool any = false;
        for (const std::string& f : ea.files)
            if (f == name || f.starts_with(folder)) {
                read.insert(f);
                any = true;
            }
        if (!any)
            ea.report.warnings.push_back("net.server.keep in factoria.json names '" + name +
                                         "', and the export has no file with that name nor in that folder.");
    }
    Json standIns = Json::array(), leftOut = Json::array(), kept = Json::array();
    for (const std::string& name : read) kept.push_back(name);
    std::uint64_t saved = 0;
    const std::vector<std::string> files = ea.files;  // a copy: the steps below add and remove entries of ea.files
    for (const std::string& path : files) {
        const std::string ext = fs::extension(path);
        const bool environment = ext == ".hdr" || ext == ".exr";  // only the renderer reads an environment map
        if (!environment && !is_picture(ext) && ext != ".wav" && ext != ".ogg" && ext != ".qoa") continue;
        if (read.count(path)) continue;
        const stdfs::path source = ea.project.dir / stdfs::path(std::u8string(path.begin(), path.end()));
        const auto data = read_file(source);
        if (!data) return err("export: cannot read '" + path + "'");
        if (environment) {
            ea.files.erase(std::remove(ea.files.begin(), ea.files.end(), path), ea.files.end());
            leftOut.push_back(path);
            saved += data->size();
            continue;
        }
        const std::vector<std::uint8_t> original(data->begin(), data->end());
        const std::vector<std::uint8_t> standIn = stand_in(ext, original);
        if (standIn.empty() || standIn.size() >= original.size()) continue;
        const stdfs::path cached = ea.cacheDir / "server" / (sha256_hex(standIn.data(), standIn.size()) + ext);
        std::string e;
        if (!write_file(cached, std::string_view(reinterpret_cast<const char*>(standIn.data()), standIn.size()), &e))
            return err("export: " + e);
        ea.replace(path, path, cached);
        standIns.push_back(path);
        saved += original.size() - standIn.size();
    }
    std::sort(ea.files.begin(), ea.files.end());
    ea.report.server = Json::object({{"standIns", std::move(standIns)},
                                     {"leftOut", std::move(leftOut)},
                                     {"keptForSimulation", std::move(kept)},
                                     {"savedBytes", saved}});
    return {};
}

Result<void> make_console_program(const stdfs::path& exe, ExportReport& report, bool& signatureRemoved) {
    const auto data = read_file(exe);
    if (!data) return err("export: cannot read '" + fs::path_to_utf8(exe) + "'");
    std::vector<std::uint8_t> bytes(data->begin(), data->end());
    const auto u32 = [&](std::size_t at) {
        return static_cast<std::size_t>(bytes[at]) | static_cast<std::size_t>(bytes[at + 1]) << 8 |
               static_cast<std::size_t>(bytes[at + 2]) << 16 | static_cast<std::size_t>(bytes[at + 3]) << 24;
    };
    // The DOS header's offset of the PE header; the optional header starts 24 bytes into it and its Subsystem field
    // (2 = window, 3 = console) is 68 bytes into that, in 32 and 64 bit alike.
    std::size_t subsystem = 0;
    if (bytes.size() > 0x40 && bytes[0] == 'M' && bytes[1] == 'Z') {
        const std::size_t pe = u32(0x3C);
        if (pe < bytes.size() && bytes.size() - pe > 24 + 70 && std::memcmp(bytes.data() + pe, "PE\0\0", 4) == 0)
            subsystem = pe + 24 + 68;
    }
    if (subsystem == 0) {
        report.warnings.push_back("The player " + fs::path_to_utf8(exe.filename()) +
                                  " is not a Windows program this export can read, so it was not made a console "
                                  "program: it may print nothing in a terminal.");
        return {};
    }
    if (bytes[subsystem] == 3) return {};
    bytes[subsystem] = 3;
    bytes[subsystem + 1] = 0;
    auto refreshed = refresh_pe_after_patch(bytes);
    if (!refreshed.ok()) return err("export: " + refreshed.error().message, refreshed.error().hint);
    signatureRemoved = signatureRemoved || *refreshed;
    std::string e;
    if (!write_file(exe, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()), &e))
        return err("export: " + e);
    return {};
}

std::string server_marker_text(const Project& p, const std::string& exeName) {
    return "This folder is the dedicated server of " + p.name +
           ". While this file is beside the program, the program starts as a\n"
           "server: no window, no graphics, no sound.\n"
           "\n"
           "    " +
           exeName +
           " [--port N] [--address A] [--max-peers N] [--scene PATH]\n"
           "\n"
           "Without them it uses \"net\": {\"server\": {...}} of factoria.json. The port is UDP. Ctrl+C or a stop\n"
           "signal ends it cleanly. Docs: docs/EXPORTING.md, \"A server of its own\".\n";
}

}  // namespace fa::export_detail
