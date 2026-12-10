// audio.beats: where the beats and bars of a piece of music fall. A `.song.json` gives them exactly from its data; any other
// sound (.wav, .ogg, .mp3, .qoa) is analysed by detect_beats (engine/audio/src/analysis_beats.cpp). Read-only and
// deterministic: it writes nothing, so a timeline can snap its cuts to the result (docs/assets/ASSETS_GENERATE.md).
#include <algorithm>
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "fa/audio/analysis.h"
#include "fa/audio/song.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/audio_analysis.h"
#include "music_internal.h"
#include "util.h"

namespace fa {

namespace {

constexpr double kMaxAnalysedSeconds = 600.0;  // 10 minutes: the work on a long file is bounded

Json seconds_list(const std::vector<double>& v) {
    Json out = Json::array();
    for (double s : v) out.push_back(std::round(s * 1000.0) / 1000.0);
    return out;
}

double round_to(double v, double k) { return std::round(v * k) / k; }

// A numeric argument in [lo, hi], or `def` when absent; the error names the JSON pointer.
double number_arg(const Json& args, const char* key, double def, double lo, double hi) {
    auto it = args.find(key);
    if (it == args.end() || it->is_null()) return def;
    if (!it->is_number())
        throw CommandError("invalid_argument", std::format("audio.beats /{}: expected a number.", key),
                           std::format("Give a number from {} to {}.", lo, hi));
    const double v = it->get<double>();
    if (!(v >= lo && v <= hi))
        throw CommandError("invalid_argument", std::format("audio.beats /{}: {} is outside {} to {}.", key, v, lo, hi),
                           std::format("Give a number from {} to {}.", lo, hi));
    return v;
}

Json beats_command(const std::string& projectDir, const Json& args) {
    assets_detail::check_arg_keys("audio.beats", args, "", {"path", "minBpm", "maxBpm", "meter"});
    const std::string arg = tooling_detail::arg_string(args, "path", true);
    BeatOptions options;
    options.minBpm = number_arg(args, "minBpm", options.minBpm, 20.0, 400.0);
    options.maxBpm = number_arg(args, "maxBpm", options.maxBpm, 20.0, 400.0);
    if (options.maxBpm < options.minBpm * 1.2)
        throw CommandError("invalid_argument",
                           std::format("audio.beats /maxBpm: {} is not at least 1.2 times /minBpm ({}).",
                                       options.maxBpm, options.minBpm),
                           "Leave room for a tempo between them: the default range is 60 to 200 BPM.");
    const double meterAsked = number_arg(args, "meter", 4.0, 0.0, 12.0);
    if (meterAsked != std::floor(meterAsked))
        throw CommandError("invalid_argument",
                           std::format("audio.beats /meter: {} is not a whole number of beats per bar.", meterAsked),
                           "Use 2 to 12 beats per bar (3 for waltz time), or 0 to let the analysis guess 2, 3 or 4.");
    options.meter = int(meterAsked);
    if (options.meter == 1)
        throw CommandError("invalid_argument", "audio.beats /meter: 1 is not a bar length.",
                           "Use 2 to 12 beats per bar, or 0 to let the analysis guess 2, 3 or 4.");
    options.maxSeconds = kMaxAnalysedSeconds;

    Json result = Json::object();
    const bool song = ends_with(to_lower(arg), ".song.json");
    BeatGrid grid;
    std::string path;
    Json ignored = Json::array();
    if (song) {
        path = assets_detail::music::song_path(arg, "path");
        const auto loaded = assets_detail::music::load_song_file(projectDir, path);
        auto exact = song_beat_times(loaded.doc);
        if (!exact) throw CommandError("failed", path + ": " + exact.error().message, exact.error().hint);
        grid = std::move(*exact);
        // A song's grid is its own data: the analysis options do not apply, and the result says so.
        for (const char* key : {"minBpm", "maxBpm", "meter"})
            if (args.contains(key)) ignored.push_back(key);
    } else {
        if (!tooling_detail::is_audio_file(arg))
            throw CommandError("invalid_argument", "'" + arg + "' is not a sound or a song file.",
                               "Give a .song.json, or a sound: .wav, .ogg, .mp3 or .qoa.");
        auto norm = fs::normalize_checked(arg);
        if (!norm.ok() || norm->empty())
            throw CommandError("invalid_argument", "'" + arg + "' is outside the project.",
                               "Use a project-relative path such as assets/music/theme.ogg.");
        path = *norm;
        tooling_detail::ProjectRootScope root(projectDir);
        auto file = read_audio_file(path);
        if (!file)
            throw CommandError(file.error().message.find("not found") != std::string::npos ? "not_found" : "failed",
                               file.error().message, file.error().hint);
        // One second more than the cap, so a file longer than it is known to be (and reported as) cut.
        auto decoded = decode_audio(file->bytes, fs::extension(file->path), options.maxSeconds + 1.0,
                                    true);  // the analysis uses the mean of the channels: one mono buffer
        if (!decoded) throw CommandError("failed", path + ": " + decoded.error().message, decoded.error().hint);
        auto found = detect_beats(decoded->samples, decoded->channels, decoded->rate, options);
        if (!found) throw CommandError("invalid_argument", found.error().message, found.error().hint);
        grid = std::move(*found);
    }

    result["path"] = path;
    result["source"] = grid.source;
    result["exact"] = song;
    result["bpm"] = round_to(grid.bpm, 100.0);
    result["confidence"] = round_to(grid.confidence, 100.0);
    result["meter"] = grid.meter;
    result["beatsPerBar"] = grid.beatsPerBar;
    if (!song) result["meterGuess"] = grid.meterGuess;
    result["offset"] = round_to(grid.offset, 1000.0);
    result["seconds"] = round_to(grid.seconds, 1000.0);
    result["truncated"] = grid.truncated;
    result["beatCount"] = grid.beats.size();
    result["barCount"] = grid.downbeats.size();
    result["beats"] = seconds_list(grid.beats);
    result["bars"] = seconds_list(grid.downbeats);
    if (!grid.message.empty()) result["message"] = grid.message;
    if (!ignored.empty()) result["ignored"] = ignored;
    Json steps = Json::array();
    if (grid.beats.empty())
        steps.push_back("No beats to snap to: check the file with assets.spectrogram, or give a tempo range with "
                        "minBpm/maxBpm that fits the music.");
    else if (!song)
        steps.push_back("The grid is estimated: if `bpm` is half or double of what you hear, set minBpm/maxBpm around "
                        "the real tempo; if the bars start on the wrong beat, set `meter` (3 for waltz time).");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_audio_beats_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "audio.beats";
    info.category = "audio";
    info.readOnly = true;
    info.summary = "Find the beats and bars of a song or any music file, in seconds, to cut or animate on the beat.";
    info.description =
        "Where the beats fall in time, in seconds. A `.song.json` gives an exact grid from its data (`source` "
        "\"song\", "
        "`confidence` 1): a beat at every strong pulse of its meter and a bar at every bar line. A sound (.wav, .ogg, "
        ".mp3, .qoa) is estimated (`source` \"audio\"; the mean of its first two channels is analysed, so the centre "
        "and "
        "LFE of a 5.1 file do not count). Returns {path, source, exact, bpm, confidence, meter, "
        "beatsPerBar, meterGuess, offset, seconds, truncated, beatCount, barCount, beats, bars, message, ignored, "
        "nextSteps}; `beats` and `bars` are rounded to the millisecond. Silence and music with no steady beat are not "
        "errors: the lists are empty and `message` says why. Read-only and deterministic. Details: docs/assets/"
        "ASSETS_GENERATE.md, \"Beats and bars of any music: audio.beats\". Example: "
        "{\"path\":\"assets/music/theme.ogg\",\"minBpm\":70,\"maxBpm\":180,\"meter\":3}" FA_COMMAND_DETAILS
        "How a sound is analysed: the onsets of the music (spectral flux of a log-magnitude spectrum), the tempo from "
        "their "
        "autocorrelation inside minBpm..maxBpm (default 60 to 200; a tempo and its double are told apart by preferring "
        "90 to 160 BPM), the beats by dynamic programming (a steady grid is followed through a weak onset, drift is "
        "penalised), each beat moved onto its attack (accurate to a few milliseconds on clear music), and the bars "
        "from "
        "the accent of the beats on each bar phase. `meter` is the beats per bar for `bars` (default 4; 0 guesses "
        "among "
        "2, 3 and 4; `meterGuess` reports the guess either way). `confidence` (0 to 1) is how regularly the onsets "
        "repeat at `bpm`; `offset` is the time of the first beat. For a song, a beat is every strong pulse of its "
        "meter "
        "(every beat; every third eighth in 6/8, 9/8 and 12/8), up to the end of the arrangement; minBpm, maxBpm and "
        "meter do not apply to it and are listed in `ignored`. Music too short for the range (4 beats at minBpm) has "
        "no "
        "beats and says so. Only the first 10 minutes of a file are analysed (`truncated` is true and `message` says "
        "so).";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"path", Json::object({{"type", "string"},
                                      {"x-fa-path", "read"},
                                      {"description", "Project-relative music: a .song.json under assets/, or a "
                                                      ".wav, .ogg, .mp3 or .qoa file."}})},
               {"minBpm", Json::object({{"type", "number"},
                                        {"minimum", 20},
                                        {"maximum", 400},
                                        {"description", "Slowest tempo to look for, default 60 (sounds only)."}})},
               {"maxBpm", Json::object({{"type", "number"},
                                        {"minimum", 20},
                                        {"maximum", 400},
                                        {"description", "Fastest tempo to look for, default 200, at least 1.2 times "
                                                        "minBpm (sounds only)."}})},
               {"meter",
                Json::object({{"type", "integer"},
                              {"minimum", 0},
                              {"maximum", 12},
                              {"description", "Beats per bar for `bars`: 2 to 12 (default 4), or 0 to guess "
                                              "among 2, 3 and 4 (sounds only; a song has its own meter)."}})}})}});
    registry.add(info, [projectDir](const Json& args) {
        return beats_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"audio.beats", reads()}});
}

}  // namespace fa
