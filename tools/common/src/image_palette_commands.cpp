// image.palette.list and image.palette.import: the built-in palettes and the palette files artists already have (JASC and RIFF
// .pal, GIMP .gpl, .hex, a picture), as the "#rrggbb" lists every command that takes a palette accepts.
#include <format>

#include "fa/core/palette.h"
#include "fa/core/strings.h"
#include "fa/tooling/palette.h"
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
}

}  // namespace fa::imgedit
