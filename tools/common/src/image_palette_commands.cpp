// image.palette.list and image.palette.import: the built-in palettes and the palette files artists already have (JASC and RIFF
// .pal, GIMP .gpl, .hex, a picture), as the "#rrggbb" lists every command that takes a palette accepts; and
// image.palette.generate, which builds colour ramps by parameters (fa/tooling/palette_ramps.h).
#include <algorithm>
#include <cctype>
#include <cmath>
#include <format>

#include "fa/core/palette.h"
#include "fa/core/strings.h"
#include "fa/tooling/palette.h"
#include "fa/tooling/palette_ramps.h"
#include "fa/tooling/project_fs.h"
#include "image_edit.h"
#include "util.h"

namespace fa::imgedit {

namespace {

using assets_detail::arg_error;
using tooling_detail::arg_bool;
using tooling_detail::arg_string;

std::string colour_text(const PaletteColor& c) {
    return c.a == 255 ? std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b)
                      : std::format("#{:02x}{:02x}{:02x}{:02x}", c.r, c.g, c.b, c.a);
}

Json palette_json(const Palette& p, bool withColours) {
    Json out = Json::object({{"name", p.name}, {"count", p.size()}});
    if (withColours) {
        Json list = Json::array();
        for (const PaletteColor& c : p.colors) list.push_back(colour_text(c));
        out["colors"] = std::move(list);
    }
    return out;
}

Json palette_list(const std::string&, const Json& a) {
    const char* cmd = "image.palette.list";
    assets_detail::check_arg_keys(cmd, a, "", {"name"});
    Json out = Json::object();
    Json list = Json::array();
    const std::string only = arg_string(a, "name", false);
    if (!only.empty() && builtin_palette(only) == nullptr)
        arg_error(cmd, "/name", "'" + only + "' is not a built-in palette.",
                  did_you_mean(only, builtin_palette_names()) +
                      " Built-in palettes: " + join(builtin_palette_names(), ", ") + ".");
    for (const std::string& name : builtin_palette_names()) {
        if (!only.empty() && to_lower(only) != name) continue;
        list.push_back(palette_json(*builtin_palette(name), true));
    }
    out["palettes"] = std::move(list);
    out["formats"] =
        Json::array({".pal (JASC text or RIFF binary)", ".gpl (GIMP)", ".hex / .txt (one #rrggbb per line)",
                     ".png / .jpg / .bmp / .tga (the distinct colours of a picture, at most 256)"});
    out["nextSteps"] = Json::array(
        {"Use a name wherever a palette is taken: \"palette\":\"pc16\" in an image document, a quantize or dither "
         "adjustment, image.export {indexed:true}, style.palette.",
         "Bring your own palette file in with image.palette.import."});
    return out;
}

Json palette_import(const std::string& projectDir, const Json& a) {
    const char* cmd = "image.palette.import";
    assets_detail::check_arg_keys(cmd, a, "", {"path", "out", "overwrite"});
    const std::string pathArg = arg_string(a, "path", true);
    std::string outRel;
    if (a.contains("out") && !a["out"].is_null()) {
        const std::string outArg = arg_string(a, "out", true);
        auto norm = fs::normalize_checked(outArg);
        if (!norm.ok() || norm->empty() || !ends_with(to_lower(*norm), ".hex"))
            arg_error(cmd, "/out", "'" + outArg + "' is not a project-relative .hex path.",
                      "Example: \"assets/palettes/pico8.hex\".");
        check_write_target(projectDir, *norm, cmd, "out");
        auto path = resolve_project_path(projectDir, *norm);
        if (!path.ok()) fail("invalid_argument", path.error().message, path.error().hint);
        std::error_code ec;
        if (!arg_bool(a, "overwrite", false) && stdfs::exists(*path, ec))
            fail("exists", "'" + *norm + "' already exists.",
                 "Pass overwrite: true to replace it, or choose another `out`.");
        outRel = *norm;
    }
    assets_detail::ProjectRootGuard root(projectDir);
    auto read = read_palette(pathArg);
    if (!read) arg_error(cmd, "/path", read.error().message, read.error().hint);
    Json out = palette_json(*read, true);
    out["source"] = pathArg;
    bool alpha = false;
    for (const PaletteColor& c : read->colors) alpha = alpha || c.a != 255;
    if (!outRel.empty()) {
        std::string text = "; " + (read->name.empty() ? std::string("palette") : read->name) + "\n";
        for (const PaletteColor& c : read->colors) text += colour_text(c) + "\n";
        auto path = resolve_project_path(projectDir, outRel);
        std::string err;
        if (!path.ok() || !tooling_detail::write_file(*path, text, &err))
            fail("failed", "Cannot write '" + outRel + "': " + err, "Check that the folder is writable.");
        out["path"] = outRel;
        out["nextSteps"] = Json::array({"Use \"" + outRel +
                                        "\" as a `palette` (style.palette, quantize, image.export "
                                        "{indexed:true}), or paste `colors` into a document's `palette`."});
    } else {
        out["nextSteps"] = Json::array(
            {"Paste `colors` into a document's `palette` (image.palette), a quantize adjustment or style.palette; "
             "or pass out: \"assets/palettes/<name>.hex\" to keep a project file that every palette argument "
             "accepts by its path."});
    }
    if (alpha)
        out["warnings"] = Json::array({"Some colours carry alpha (#rrggbbaa); a document's `palette` and "
                                       "style.palette hold opaque colours (the alpha is dropped there)."});
    return out;
}

// A number argument at `pointer`, or `def` when absent.
double num_arg(const char* cmd, const Json& obj, const char* key, const std::string& pointer, double def) {
    if (!obj.contains(key) || obj[key].is_null()) return def;
    if (!obj[key].is_number()) arg_error(cmd, pointer, "must be a number.", std::format("Example: {}.", def));
    return obj[key].get<double>();
}

// `saturation` / `value`: a number, or {min, max}. Returns (min, max); a number is both.
std::pair<double, double> range_arg(const char* cmd, const Json& a, const char* key, std::pair<double, double> def) {
    if (!a.contains(key) || a[key].is_null()) return def;
    const std::string pointer = std::string("/") + key;
    const Json& v = a[key];
    if (v.is_number()) return {v.get<double>(), v.get<double>()};
    if (!v.is_object())
        arg_error(cmd, pointer, "must be a number or {\"min\", \"max\"}.", "Example: {\"min\":0.4,\"max\":0.9}.");
    assets_detail::check_arg_keys(cmd, v, pointer, {"min", "max"});
    return {num_arg(cmd, v, "min", pointer + "/min", def.first), num_arg(cmd, v, "max", pointer + "/max", def.second)};
}

// The names Windows keeps for devices (CON, PRN, AUX, NUL, COM1-9, LPT1-9): a file or folder named so, with or without an
// extension ("con.pal"), trailing dots or spaces included, cannot be made there. Only the part before the first dot counts.
bool is_device_name(std::string part) {
    part = part.substr(0, part.find('.'));
    while (!part.empty() && part.back() == ' ') part.pop_back();
    const std::string lower = to_lower(part);
    if (lower == "con" || lower == "prn" || lower == "aux" || lower == "nul") return true;
    return (lower.starts_with("com") || lower.starts_with("lpt")) && lower.size() == 4 && lower[3] >= '1' &&
           lower[3] <= '9';
}

Json palette_generate(const std::string& projectDir, const Json& a) {
    const char* cmd = "image.palette.generate";
    assets_detail::check_arg_keys(
        cmd, a, "",
        {"hues", "count", "steps", "hueShift", "saturation", "value", "name", "out", "format", "overwrite"});
    RampSpec spec;
    // hues or count
    const bool hasHues = a.contains("hues") && !a["hues"].is_null();
    const bool hasCount = a.contains("count") && !a["count"].is_null();
    if (hasCount && (!a["count"].is_number() || a["count"].get<double>() != std::floor(a["count"].get<double>()) ||
                     a["count"].get<double>() < 1 || a["count"].get<double>() > kMaxRamps))
        arg_error(cmd, "/count", "must be a whole number from 1 to 16.", "Example: {\"count\":4}.");
    if (hasHues) {
        if (!a["hues"].is_array() || a["hues"].empty() || a["hues"].size() > std::size_t(kMaxRamps))
            arg_error(cmd, "/hues", "must be a list of 1 to 16 hues in degrees.", "Example: {\"hues\":[25,140,260]}.");
        for (std::size_t i = 0; i < a["hues"].size(); ++i) {
            if (!a["hues"][i].is_number())
                arg_error(cmd, "/hues/" + std::to_string(i), "a hue is a number of degrees.", "Use 0 to 360.");
            spec.hues.push_back(a["hues"][i].get<double>());
        }
        if (hasCount && std::size_t(a["count"].get<int>()) != spec.hues.size())
            arg_error(cmd, "/count",
                      std::format("count {} contradicts the {} hues listed.", a["count"].get<int>(), spec.hues.size()),
                      "Pass only `hues`, or only `count` (hues are then spread evenly round the wheel).");
    } else {
        const int count = hasCount ? a["count"].get<int>() : 4;
        for (int i = 0; i < count; ++i) spec.hues.push_back(25.0 + 360.0 * i / count);
    }
    if (a.contains("steps") && !a["steps"].is_null()) {
        const Json& st = a["steps"];
        if (!st.is_number() || st.get<double>() != std::floor(st.get<double>()) || st.get<double>() < kMinRampSteps ||
            st.get<double>() > kMaxRampSteps)
            arg_error(cmd, "/steps", "must be a whole number from 2 to 16 (shades per ramp).",
                      "Example: {\"steps\":5}.");
        spec.steps = st.get<int>();
    }
    spec.hueShift = num_arg(cmd, a, "hueShift", "/hueShift", spec.hueShift);
    const auto sat = range_arg(cmd, a, "saturation", {spec.satEnds, spec.satMiddle});
    // {min,max}: min at the dark and light ends, max in the middle
    spec.satEnds = std::min(sat.first, sat.second);
    spec.satMiddle = std::max(sat.first, sat.second);
    const auto val = range_arg(cmd, a, "value", {spec.valueMin, spec.valueMax});
    spec.valueMin = val.first;
    spec.valueMax = val.second;
    auto made = generate_ramps(spec);
    if (!made) arg_error(cmd, "", made.error().message, made.error().hint);

    // name, format and where it goes (checked before anything is written)
    std::string name = arg_string(a, "name", false);
    if (name.empty()) name = "ramps";
    for (const char ch : name)
        if (!(std::isalnum(static_cast<unsigned char>(ch)) || ch == '_' || ch == '-' || ch == ' '))
            arg_error(cmd, "/name", "'" + name + "' has a character that is not a letter, digit, space, '-' or '_'.",
                      "Example: \"forest\".");
    std::string format = to_lower(arg_string(a, "format", false));
    const std::vector<std::string> formats = {"gpl", "hex"};
    if (!format.empty() && std::find(formats.begin(), formats.end(), format) == formats.end())
        arg_error(cmd, "/format", "'" + format + "' is not a palette file format this command writes.",
                  did_you_mean(format, formats) + " Use \"hex\" (one #rrggbb per line) or \"gpl\" (GIMP).");
    std::string outRel;
    if (a.contains("out") && !a["out"].is_null()) {
        const std::string outArg = arg_string(a, "out", true);
        auto norm = fs::normalize_checked(outArg);
        const std::string lower = norm.ok() ? to_lower(*norm) : std::string();
        const bool isGpl = ends_with(lower, ".gpl"), isHex = ends_with(lower, ".hex");
        if (!norm.ok() || norm->empty() || (!isGpl && !isHex))
            arg_error(cmd, "/out", "'" + outArg + "' is not a project-relative .hex or .gpl path.",
                      "Example: \"assets/palettes/forest.hex\".");
        const std::string byExt = isGpl ? "gpl" : "hex";
        if (format.empty()) format = byExt;
        if (format != byExt)
            arg_error(cmd, "/format", "format \"" + format + "\" contradicts the extension of out '" + outArg + "'.",
                      "Use format \"" + byExt + "\", or give `out` the extension ." + format + ".");
        outRel = *norm;
    } else {
        if (format.empty()) format = "hex";
        std::string stem = name;
        std::replace(stem.begin(), stem.end(), ' ', '_');
        if (is_device_name(stem))
            arg_error(cmd, "/name", "'" + name + "' is a device name Windows does not allow as a file name.",
                      "Pick another `name` (\"" + name + "_colours\"), or give the file with `out`.");
        outRel = "assets/palettes/" + stem + "." + format;
    }
    if (a.contains("out") && !a["out"].is_null()) {  // every folder and the file of a given path
        std::size_t from = 0;
        while (from <= outRel.size()) {
            const std::size_t slash = outRel.find('/', from);
            const std::string part = outRel.substr(from, slash == std::string::npos ? std::string::npos : slash - from);
            if (is_device_name(part))
                arg_error(cmd, "/out", "'" + part + "' in '" + outRel + "' is a device name Windows does not allow.",
                          "Pick another name for that part of the path.");
            if (slash == std::string::npos) break;
            from = slash + 1;
        }
    }
    check_write_target(projectDir, outRel, cmd, "out");
    auto path = resolve_project_path(projectDir, outRel);
    if (!path.ok()) fail("invalid_argument", path.error().message, path.error().hint);
    std::error_code ec;
    if (!arg_bool(a, "overwrite", false) && stdfs::exists(*path, ec))
        fail("exists", "'" + outRel + "' already exists.",
             "Pass overwrite: true to replace it, or choose another `name` or `out`.");

    // the colours, ramp by ramp, and the file
    const std::vector<Ramp>& ramps = *made;
    Json rampsJson = Json::array(), colours = Json::array();
    std::string text = format == "gpl"
                           ? "GIMP Palette\nName: " + name + "\nColumns: " + std::to_string(spec.steps) + "\n#\n"
                           : "; " + name + "\n";
    for (std::size_t r = 0; r < ramps.size(); ++r) {
        Json rc = Json::array(), lightness = Json::array();
        for (std::size_t s = 0; s < ramps[r].colours.size(); ++s) {
            const RampColour& c = ramps[r].colours[s];
            const std::string hexText = ramp_colour_hex(c);
            rc.push_back(hexText);
            colours.push_back(hexText);
            lightness.push_back(std::round(c.lightness * 1000.0) / 1000.0);
            text += format == "gpl" ? std::format("{:3} {:3} {:3} ramp{}_{}\n", c.r, c.g, c.b, r + 1, s + 1)
                                    : hexText + "\n";
        }
        rampsJson.push_back(Json::object({{"name", "ramp" + std::to_string(r + 1)},
                                          {"hue", std::round(ramps[r].baseHue * 10.0) / 10.0},
                                          {"colors", std::move(rc)},
                                          {"lightness", std::move(lightness)}}));
    }
    std::string err;
    if (!tooling_detail::write_file(*path, text, &err))
        fail("failed", "Cannot write '" + outRel + "': " + err, "Check that the folder is writable.");

    Json warnings = Json::array(), details = Json::array();
    const auto found = check_ramps(ramps);
    constexpr std::size_t kListed = 50;
    for (std::size_t i = 0; i < found.size() && i < kListed; ++i) {
        const RampWarning& w = found[i];
        warnings.push_back(w.message);
        details.push_back(Json::object({{"kind", w.kind},
                                        {"ramp", w.ramp + 1},
                                        {"step", w.step + 1},
                                        {"otherRamp", w.otherRamp + 1},
                                        {"otherStep", w.otherStep + 1},
                                        {"value", w.value}}));
    }
    if (found.size() > kListed)
        warnings.push_back(std::format("{} more warnings are not listed.", found.size() - kListed));
    Json out = Json::object({{"name", name},
                             {"path", outRel},
                             {"format", format},
                             {"count", colours.size()},
                             {"colors", std::move(colours)},
                             {"ramps", std::move(rampsJson)},
                             {"warnings", std::move(warnings)},
                             {"warningDetails", std::move(details)}});
    out["nextSteps"] =
        Json::array({"Use \"" + outRel +
                     "\" as a `palette` (style.palette, quantize, image.export {indexed:true}), or paste `colors` "
                     "into a document's `palette` (image.palette)."});
    return out;
}

}  // namespace

void register_palette_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo info;
        info.name = "image.palette.list";
        info.category = "assets";
        info.readOnly = true;
        info.summary = "List the built-in colour palettes (1bit, handheld4, pc16, ...) with their colours.";
        info.description =
            "Returns every built-in palette with its name, size and \"#rrggbb\" colours in order, and the palette file "
            "formats the commands read (.pal, .gpl, .hex, pictures). A built-in name is a valid palette wherever a "
            "command, a quantize or dither adjustment, an image document or style.palette takes one. `name` lists "
            "only that palette. Example: {\"name\":\"pc16\"}";
        info.inputSchema = Json::parse(
            R"({"type":"object","properties":{"name":{"type":"string","description":"List only this built-in palette (1bit, handheld4, grey4, grey8, pc16, rgb332, websafe216)."}}})");
        add_image_command(
            registry, info, [projectDir](const Json& args) { return palette_list(projectDir, args); }, false);
    }
    {
        CommandInfo info;
        info.name = "image.palette.import";
        info.category = "assets";
        info.readOnly = false;
        info.summary =
            "Read a palette file (.pal, .gpl, .hex, a picture) or a built-in palette and return its colours; "
            "optionally keep it as a .hex file of the project.";
        info.description =
            "Reads `path`: the project-relative path of a JASC or RIFF .pal, a GIMP .gpl, a .hex/.txt list (one "
            "#rrggbb or #rrggbbaa per line, \";\" comments) or a picture (its distinct colours in reading order, at "
            "most 256), or the name of a built-in palette. Returns the colours in file order as \"#rrggbb\" strings. "
            "With `out` (a .hex path) it also writes them as a hex list, the format every palette argument accepts by "
            "path (style.palette, quantize, dither, image.export {indexed:true}). A bad file is an error naming the "
            "file and the line. Refuses to replace `out` unless overwrite is true. "
            "Example: {\"path\":\"assets/palettes/pico8.gpl\",\"out\":\"assets/palettes/pico8.hex\"}";
        info.inputSchema = Json::parse(
            R"({"type":"object","required":["path"],"properties":{
              "path":{"type":"string","description":"The palette file (.pal, .gpl, .hex, .txt, .png, .jpg, .bmp, .tga), project-relative, or a built-in palette name."},
              "out":{"type":"string","description":"A project-relative .hex path to write the colours to."},
              "overwrite":{"type":"boolean","default":false,"description":"Replace `out` when it exists."}}})");
        add_image_command(
            registry, info, [projectDir](const Json& args) { return palette_import(projectDir, args); }, false);
    }
    {
        CommandInfo info;
        info.name = "image.palette.generate";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Build a palette of colour ramps by parameters (hues, shades per ramp, hue shift, saturation, "
                       "value), check "
                       "it and save it as a palette file.";
        info.description =
            "Makes `hues` (or `count` hues spread evenly) ramps of `steps` shades each, darkest first, the way pixel "
            "artists "
            "build a palette: the shades are evenly spaced in perceived lightness (OKLab), `hueShift` degrees turn the "
            "hue "
            "from the darkest to the lightest shade (toward yellow by default: cool shadows, warm lights), and the "
            "saturation swells toward the middle of each ramp; every colour is a valid sRGB colour. Warns when two "
            "neighbouring shades of a ramp are too close to read as two (WCAG contrast under 1.15) and when two "
            "colours of "
            "the palette, in one ramp or two, are almost the same (OKLab distance under 0.03). Saves the palette as a "
            "hex "
            "list or a GIMP .gpl at `out` (default assets/palettes/<name>.<format>), a file every palette argument and "
            "image.palette.import reads. Refuses to replace a file unless overwrite is true. Returns the colours, the "
            "ramps and the warnings. Example: {\"hues\":[25,140,260],\"steps\":5,\"hueShift\":20,\"name\":\"forest\"}";
        info.inputSchema = Json::parse(
            R"({"type":"object","properties":{
              "hues":{"type":"array","minItems":1,"maxItems":16,"items":{"type":"number","description":"The hue of one ramp in OKLCh degrees (0 pink-red, 90 yellow, 180 cyan, 270 blue)."},"description":"The hue of each ramp, 1 to 16. Give this or `count`."},
              "count":{"type":"integer","minimum":1,"maximum":16,"description":"How many ramps, their hues spread evenly round the wheel (default 4 when `hues` is absent). With `hues` it must equal their number."},
              "steps":{"type":"integer","minimum":2,"maximum":16,"description":"Shades per ramp, darkest first (default 5)."},
              "hueShift":{"type":"number","minimum":-180,"maximum":180,"description":"Degrees the hue turns from the darkest to the lightest shade: positive toward yellow (cool shadows, warm lights), negative the other way (default 20)."},
              "saturation":{"description":"How colourful, 0 to 1, as a share of the most colourful sRGB colour of that lightness. A number, or {min, max}: min at the two ends of a ramp, max in the middle (default {min 0.45, max 0.85}).","oneOf":[{"type":"number","minimum":0,"maximum":1},{"type":"object","properties":{"min":{"type":"number","minimum":0,"maximum":1,"description":"Saturation of the darkest and the lightest shade."},"max":{"type":"number","minimum":0,"maximum":1,"description":"Saturation of the middle shade."}}}]},
              "value":{"type":"object","description":"OKLab lightness of the darkest and the lightest shade, 0 to 1 (default {min 0.2, max 0.92}).","properties":{"min":{"type":"number","minimum":0,"maximum":1,"description":"The darkest shade."},"max":{"type":"number","minimum":0,"maximum":1,"description":"The lightest shade."}}},
              "name":{"type":"string","description":"The palette's name: letters, digits, space, '-' and '_' (default ramps). Names the file when `out` is absent."},
              "out":{"type":"string","description":"Project-relative .hex or .gpl path to write (default assets/palettes/<name>.<format>)."},
              "format":{"type":"string","enum":["hex","gpl"],"description":"The file format: hex (one #rrggbb per line, default) or gpl (GIMP palette). Must match the extension of `out`."},
              "overwrite":{"type":"boolean","default":false,"description":"Replace the file when it exists."}}})");
        add_image_command(
            registry, info, [projectDir](const Json& args) { return palette_generate(projectDir, args); }, false);
    }
}

}  // namespace fa::imgedit
