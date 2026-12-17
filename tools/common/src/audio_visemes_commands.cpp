// audio.visemes: the mouth shapes of a voice clip, written as a `*.visemes.json` track (fa/scene/viseme.h) that a LipSync plays.
// The analysis is analyze_visemes (engine/audio/src/visemes.cpp); this file reads the clip, writes the document and records the
// recipe in assets.json so assets.regenerate and the stale check of project.validate redo the track when the clip changes.
#include <algorithm>
#include <format>

#include "assets_internal.h"
#include "fa/audio/analysis.h"
#include "fa/audio/visemes.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/audio_analysis.h"
#include "util.h"

namespace fa {

namespace {

constexpr double kMaxClipSeconds =
    7200.0;  // 2 hours decoded (about 1.3 GB of mono floats at 44.1 kHz): longer is split

std::string default_out(const std::string& clip) {
    const std::string ext = fs::extension(clip);
    return clip.substr(0, clip.size() - ext.size()) + ".visemes.json";
}

Json visemes_command(const std::string& projectDir, const Json& args) {
    assets_detail::check_arg_keys("audio.visemes", args, "",
                                  {"path", "transcript", "language", "out", "overwrite", "dryRun"});
    const std::string arg = tooling_detail::arg_string(args, "path", true);
    for (const char* key : {"transcript", "language", "out"})
        if (args.contains(key) && !args[key].is_null() && !args[key].is_string())
            throw CommandError("invalid_argument", std::format("audio.visemes /{}: expected a string.", key),
                               std::format("Give `{}` as text.", key));
    const std::string transcript = tooling_detail::arg_string(args, "transcript", false);
    const std::string language = tooling_detail::arg_string(args, "language", false);
    const bool overwrite = tooling_detail::arg_bool(args, "overwrite", false);
    const bool dryRun = tooling_detail::arg_bool(args, "dryRun", false);
    if (language.size() > 32)
        throw CommandError(
            "invalid_argument",
            std::format("audio.visemes /language: '{}...' is {} characters long; a language code has at most 32.",
                        language.substr(0, 16), language.size()),
            "Give a code such as \"en\", \"es\" or \"en-US\".");

    if (!tooling_detail::is_audio_file(arg))
        throw CommandError(
            "invalid_argument", "audio.visemes /path: '" + arg + "' is not a sound file.",
            "Give a voice clip: .wav, .ogg, .mp3 or .qoa under the project, e.g. assets/voice/hello.wav.");
    auto norm = fs::normalize_checked(arg);
    if (!norm.ok() || norm->empty())
        throw CommandError("invalid_argument", "audio.visemes /path: '" + arg + "' is outside the project.",
                           "Use a project-relative path such as assets/voice/hello.wav.");
    const std::string clip = *norm;

    std::string out = tooling_detail::arg_string(args, "out", false);
    if (out.empty()) {
        out = default_out(clip);
    } else {
        auto outNorm = fs::normalize_checked(out);
        if (!outNorm.ok() || outNorm->empty())
            throw CommandError("invalid_argument", "audio.visemes /out: '" + out + "' is outside the project.",
                               "Use a project-relative path such as assets/voice/hello.visemes.json.");
        out = *outNorm;
    }
    if (!ends_with(to_lower(out), ".visemes.json"))
        throw CommandError("invalid_argument", "audio.visemes /out: '" + out + "' does not end in .visemes.json.",
                           "Name the track <name>.visemes.json so the project and the LipSync field know it: " +
                               default_out(clip) + ".");
    const std::filesystem::path outFile = assets_detail::project_write_file(projectDir, out);
    std::error_code ec;
    const bool outExists = std::filesystem::exists(outFile, ec);
    if (outExists && !overwrite && !dryRun)
        throw CommandError("exists", "audio.visemes: '" + out + "' already exists.",
                           "Pass overwrite: true to replace it, or choose another `out`.");

    tooling_detail::ProjectRootScope root(projectDir);
    auto file = read_audio_file(clip);
    if (!file) {
        std::string hint = file.error().hint;
        if (file.error().message.find("not found") != std::string::npos) {
            const std::vector<std::string> clips = project_audio_files(projectDir);
            hint = did_you_mean(clip, clips);
            if (clips.empty()) hint = "The project has no sound files yet: import the voice clip with assets.import.";
        }
        throw CommandError(file.error().message.find("not found") != std::string::npos ? "not_found" : "failed",
                           file.error().message, hint);
    }
    auto decoded = decode_audio(file->bytes, fs::extension(file->path), kMaxClipSeconds + 1.0,
                                true);  // mono: the analysis mixes down anyway
    if (!decoded) throw CommandError("failed", clip + ": " + decoded.error().message, decoded.error().hint);
    if (double(decoded->frames()) > kMaxClipSeconds * double(std::max(decoded->rate, 1)))
        throw CommandError(
            "invalid_argument",
            std::format("audio.visemes /path: '{}' is longer than {:.0f} s.", clip, kMaxClipSeconds),
            "Cut the clip into shorter pieces (one per line of dialogue is best) and make a track for each.");

    VisemeAnalysisOptions options;
    options.transcript = transcript;
    options.language = language;
    options.audio = clip;
    std::vector<std::string> warnings;
    auto track = analyze_visemes(*decoded, options, &warnings);
    if (!track)
        throw CommandError("invalid_argument", "audio.visemes /path: " + track.error().message, track.error().hint);
    if (outExists && !overwrite && dryRun)
        warnings.push_back("'" + out + "' already exists: writing it needs overwrite: true (or another `out`).");

    std::array<bool, kVisemeCount> used{};
    for (const VisemeCue& c : track->cues) used[std::size_t(c.viseme)] = true;
    Json visemesUsed = Json::array();
    for (int v = 0; v < kVisemeCount; ++v)
        if (used[std::size_t(v)]) visemesUsed.push_back(std::string(viseme_name(Viseme(v))));

    if (!dryRun) {
        assets_detail::require_usable_manifest(projectDir);
        const std::string text = write_visemes(*track).dump(2) + "\n";
        std::string err;
        if (!tooling_detail::write_file(outFile, text, &err)) throw CommandError("failed", err);
        Json recipeArgs = Json::object({{"path", clip}, {"out", out}});
        if (!transcript.empty()) recipeArgs["transcript"] = transcript;
        if (!language.empty()) recipeArgs["language"] = language;
        Json provenance = Json::object(
            {{"origin", "original"},
             {"ai", false},
             {"provider", "factoria audio.visemes"},
             {"license", "CC0-1.0"},
             {"author", "factoria"},
             {"notes", "mouth shapes of " + clip},
             {"date", assets::today()},
             {"recipe", assets_detail::make_recipe(projectDir, "audio.visemes", recipeArgs, {file->path})}});
        assets_detail::ProjectRootGuard guard(projectDir);
        auto r = assets::update_entry(out, [&](Json& e) { e["provenance"] = provenance; });
        if (!r.ok())
            throw CommandError("failed", "The track was written, but assets.json was not updated: " + r.error().message,
                               r.error().hint);
    }

    Json result = Json::object({{"path", out},
                                {"seconds", track->seconds},
                                {"cues", track->cues.size()},
                                {"visemesUsed", visemesUsed},
                                {"language", track->language},
                                {"warnings", warnings},
                                {"written", !dryRun}});
    Json steps = Json::array();
    steps.push_back("Add a LipSync to the entity with the face: {\"visemes\": \"" + out +
                    "\", \"source\": <the entity that plays " + clip + ">} (docs/animation/ANIMATION_FACES.md).");
    if (transcript.empty())
        steps.push_back(
            "Without a `transcript` the consonants are approximate: pass what is said (and `language`) for a better "
            "mouth.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_audio_visemes_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "audio.visemes";
    info.category = "audio";
    info.readOnly = false;
    info.summary = "Make the mouth-shape track (*.visemes.json) of a voice clip, for a LipSync to play.";
    info.description =
        "Analyses the voice clip `path` (.wav, .ogg, .mp3, .qoa) and writes a `*.visemes.json` track (format "
        "factoria.visemes/1: timed visemes sil PP FF TH DD kk CH SS nn RR aa E I O U) next to it, or at `out`. Without "
        "`transcript` every 10 ms window is classified (vowels and hisses are found, consonants are approximate); with "
        "the "
        "text and its `language` (\"en\", \"es\"; another language reads with Spanish-like rules and warns) the text's "
        "phonemes are laid on the syllables of the voice. Deterministic: the same clip and text give the same track on "
        "one "
        "platform. The track's `audio` is the clip's path. Records a recipe in assets.json (the clip's SHA-256, the "
        "transcript and the language), so project.validate warns when the clip changed and assets.regenerate makes the "
        "track "
        "again. An existing `out` is kept unless `overwrite` is true; `dryRun` analyses and returns the result without "
        "writing (an existing `out` is then only a warning). Returns "
        "{path, seconds, cues, visemesUsed, language, warnings, written, nextSteps}. Errors: a file that is "
        "not a sound, a clip that is missing (with did-you-mean over the project's sounds), a clip over 2 hours or "
        "that "
        "would make more than 100000 cues (split it), a text over 100000 bytes. Details: "
        "docs/animation/ANIMATION_FACES.md, "
        "\"Making a visemes track\". Example: "
        "{\"path\":\"assets/voice/hello.wav\",\"transcript\":\"Hello, nice to meet you.\",\"language\":\"en\"}";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"path", Json::object({{"type", "string"},
                                      {"description", "Project-relative voice clip: .wav, .ogg, .mp3 or .qoa."}})},
               {"transcript",
                Json::object({{"type", "string"},
                              {"description", "What is said, up to 100000 bytes. Lays the text's phonemes on the "
                                              "voice. Default: none (the sound alone is classified)."}})},
               {"language", Json::object({{"type", "string"},
                                          {"description",
                                           "\"en\" or \"es\" (any case, \"en-US\" too): the rules that read the "
                                           "transcript. Stored in the track; at most 32 characters. Default: none."}})},
               {"out",
                Json::object({{"type", "string"},
                              {"description", "Where to write the track, project-relative, ending in .visemes.json. "
                                              "Default: the clip's path with .visemes.json."}})},
               {"overwrite", Json::object({{"type", "boolean"},
                                           {"default", false},
                                           {"description", "Replace `out` when it already exists."}})},
               {"dryRun", Json::object({{"type", "boolean"},
                                        {"default", false},
                                        {"description", "Analyse and report, write nothing."}})}})}});
    assets_detail::mark_paths(info.inputSchema, "read", {"path"});
    assets_detail::mark_paths(info.inputSchema, "write", {"out"});
    registry.add(info, [projectDir](const Json& args) {
        return visemes_command(projectDir, args.is_null() ? Json::object() : args);
    });
    declare_command_capabilities(registry, {{"audio.visemes", capability_sets::writes_project()}});
}

}  // namespace fa
