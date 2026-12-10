// What is wrong with a game recording or a trailer, found without watching it: black and frozen stretches, text that is hard
// to read (low contrast, too small at the size a store shows the video, cut off by the frame edge), text and UI outside the
// safe margins of a store, and a soundtrack that is too loud, too quiet, clipping or silent. Every finding has its time, the
// time of a picture that shows it, the rectangle in that picture, the measured value against its limit, and how to fix it.
//
// This is the library under the commands `video.check` and `play.check` (registered with them, not here): pure analysis of
// a FrameSource, so the frames can come from an .avi (source_from_avi), from frames ffmpeg extracted of an .mp4, or from the
// screenshots of a play session. It reads no clock and no random numbers: the same frames and options give the same report,
// and the work is bounded by counts (Options::maxFrames, textFrames), never by time.
//
// Every number below is a heuristic with a stated meaning: the text detector finds text-LIKE areas (clusters of edges in a
// row with the stroke density of letters), so a busy HUD or a pattern can be taken for text; the fix text of each finding
// says what to look at. Known text (a timeline's cards) is passed in Options::known and is checked without detecting.
#pragma once

#include <cstdint>
#include <filesystem>
#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/avi.h"
#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::video_check {

// ---- Stores -------------------------------------------------------------------------------------------------------

// Margins as fractions of the frame's width (left, right) and height (top, bottom).
struct Margins {
    double left = 0, top = 0, right = 0, bottom = 0;
};

// What a store (or a kind of video) expects of a video. Where the numbers come from is in the table (video_check.cpp): only
// `published` rows have numbers of a published standard; the others are conventions, careful general values for the
// overlays of that kind of player, and a store's own page is the last word.
struct StoreTarget {
    std::string_view id;     // "youtube", "steam", "app_store", "google_play", "tiktok", "vertical", "broadcast"
    std::string_view label;  // for messages
    Margins titleSafe;       // text stays inside
    Margins actionSafe;      // anything that matters (UI, the subject) stays inside
    int viewHeight =
        0;  // pixels high the video is usually seen at (a small embedded player, a phone), for "too small to read"
    double targetLufs = -14;  // integrated loudness the soundtrack aims at
    bool portrait = false;    // the video is expected to be taller than wide
    bool published = false;   // the margins and the loudness follow a published standard
    std::string_view basis;   // where the numbers come from, in general terms
};
std::span<const StoreTarget> store_targets();
const StoreTarget* find_store_target(std::string_view id);

// ---- Input -----------------------------------------------------------------------------------------------------------

// The frames of a recording, or a set of pictures. `frame(i)` gives picture i (0 .. count-1); its time is times[i] when `times`
// has one per frame, else i / fps. `audio` is the soundtrack when there is one.
struct FrameSource {
    std::uint64_t count = 0;
    double fps = 0;
    std::vector<double> times;
    std::function<Result<Image>(std::uint64_t)> frame;
    std::optional<AviAudio> audio;
    std::vector<std::string>
        notes;  // what the source could not give (a soundtrack that could not be read): joins the report's notes
    double time_of(std::uint64_t i) const { return i < times.size() ? times[i] : double(i) / fps; }
};
// The frames of an open AVI (the reader must outlive the source) and its audio, at most `maxAudioSeconds` of it (0 = all,
// below 0 = the audio is not read). A soundtrack that cannot be read (it is over the import limits, or damaged) is a note of the
// source, not an error: the pictures are still checked.
Result<FrameSource> source_from_avi(AviReader& avi, double maxAudioSeconds = 0.0);

struct TimeRange {
    double t0 = 0, t1 = 0;  // seconds
};

// A rectangle the caller knows holds text or UI during [t0, t1], as fractions of the frame (x, y from the top left).
struct KnownRect {
    double t0 = 0, t1 = 0;
    double x = 0, y = 0, w = 0, h = 0;
    std::string kind = "text";  // "text": contrast, size and title-safe are checked; "ui": the action-safe area only
    std::string label;          // what it is ("title card"), named in the messages
};

struct Options {
    std::string store = "youtube";  // a StoreTarget id

    // Frames. sampleStep 0 = about ten pictures a second; the pictures analysed never exceed maxFrames (the step grows).
    // The pictures searched for text are some of the analysed ones, and each known rect adds at most one more (at most
    // kMaxKnownRects of them), so a check decodes at most maxFrames + kMaxKnownRects pictures. maxFrames is 1 to kMaxFramesLimit.
    int sampleStep = 0;
    int maxFrames = 3000;
    double blackLevel =
        0.03;  // mean luminance (0..1) under which a picture is black (and no cell of its 64 x 36 grid is above 0.2)
    double blackMinSeconds = 0.5;  // shortest black stretch reported
    double frozenDiff = 0.002;  // mean luminance change (0..1, on a 64 x 36 grid) under which two pictures are the same
    double frozenMinSeconds = 1.0;  // shortest frozen stretch reported
    std::vector<TimeRange>
        intended;  // fades, cuts to black and holds the author meant: nothing is reported inside them

    // Text and safe zones. textFrames pictures spread over the recording are searched for text (plus one per known rect).
    bool checkText = true;
    int textFrames = 24;              // 0 to kMaxTextFrames; more than there are analysed pictures means all of them
    double minTextHeightPx = 12;      // shortest text line (px, at the store's view height) a viewer can read
    double minContrast = 4.5;         // WCAG 2.x, normal text
    double minContrastLarge = 3.0;    // WCAG 2.x, large text
    double largeTextFraction = 0.04;  // text lines this tall (of the frame height) count as large text
    bool checkSafeZones = true;
    std::vector<KnownRect> known;

    // Sound. A soundtrack longer than maxAudioSeconds is checked up to there (a note says so); 0 = all of it (the import limits
    // still refuse a soundtrack of more than their decompressed-bytes cap). The default 300 s keeps a 48 kHz stereo check near
    // 350 MB, the samples being held a few times (read, as a WAV for the loudness, as floats).
    bool checkAudio = true;
    double maxAudioSeconds = 300;
    double loudnessAbove = 2.0;      // LU over the store's target that is reported
    double loudnessBelow = 6.0;      // LU under it
    double truePeakLimitDb = -1.0;   // dBTP above which the peak is reported (EBU R128)
    double silenceLufs = -60.0;      // momentary loudness under which the sound is silent
    double silenceMinSeconds = 1.5;  // shortest silent stretch reported

    // At most this many findings of one kind (the report says how many more there were).
    int maxPerKind = 20;
};

// Limits of Options, so that the work stays bounded by counts whatever the caller passes.
inline constexpr int kMaxFramesLimit = 20000;  // Options::maxFrames
inline constexpr int kMaxTextFrames = 500;     // Options::textFrames
inline constexpr std::size_t kMaxKnownRects = 1000;
inline constexpr double kMaxKnownTime =
    1e7;  // seconds (a KnownRect's t0 and t1); its x, y, w, h are fractions of up to 100 frames

// ---- Output ----------------------------------------------------------------------------------------------------------

struct PixelRect {
    int x = 0, y = 0, w = 0, h = 0;
};

// kinds: "black", "frozen", "low_contrast", "text_too_small", "text_cut_off", "outside_title_safe", "outside_action_safe",
// "loudness_high", "loudness_low", "true_peak", "clipping", "silence".
struct Finding {
    std::string kind;
    double t0 = 0, t1 = 0;  // seconds the problem lasts (a text seen in several pictures: first and last)
    double frame = -1;      // time of the picture that shows it; -1 for a finding of the sound
    std::uint64_t frameIndex = ~std::uint64_t(0);
    std::optional<PixelRect> rect;  // in that picture
    double value = 0, limit = 0;    // measured, and the limit it broke (units in `message`)
    std::string message, fix;
    Json to_json() const;
};

struct Report {
    std::vector<Finding> findings;  // by time, then kind
    std::vector<std::string>
        notes;  // what was not checked or was cut (sampling step, unreadable frames, counts over the cap)
    double duration = 0;
    std::uint64_t frames = 0;
    std::uint64_t framesAnalysed = 0;
    int sampleStep = 1;
    std::string store;
    std::optional<double> integratedLufs, truePeakDb;  // of the sound, when it has one
    Json to_json() const;
};

// Checks the frames and the sound of `source`. An error for options that contradict each other or a source with nothing in it
// (unknown store: did you mean ...; maxFrames outside 1..kMaxFramesLimit; a known rect that is not finite or is far outside the
// frame, with its JSON pointer; no frames); a picture that cannot be read is a note, not an error.
Result<Report> check(const FrameSource& source, const Options& options = {});
// Opens the .avi and checks it; the reader's warnings (a cut file) join the notes.
Result<Report> check_avi(std::string_view path, const Options& options = {});

// The picture of a finding with its rectangle drawn (a 3 px red frame just outside it, and a thin white line a little further out so
// that it shows on a red picture), written as
// `<folder>/<number>_<kind>_<time>s.png`. `number` keeps the files in the order of the report. Returns the file's path.
// A finding of the sound has no picture: an error.
Result<std::string> write_finding_frame(const FrameSource& source, const Finding& finding, int number,
                                        const std::filesystem::path& folder);

// ---- The pieces, for tests and for other checks -----------------------------------------------------------------------

// Text-like areas of a picture (pixels): clusters of luminance edges in a row with the stroke density of letters. Cheap
// (one pass over a picture of at most about 1280 px), deterministic.
std::vector<PixelRect> detect_text_regions(const Image& image);
struct ContrastEstimate {
    double ratio = 1;           // WCAG contrast ratio of the text colour against its background
    std::uint8_t text[4] = {};  // RGBA
    std::uint8_t background[4] = {};
};
// Splits the pixels of `rect` into the colour of the text (the smaller part) and of its background (Otsu on luminance) and
// measures their contrast. A region of one colour gives 1.
ContrastEstimate estimate_text_contrast(const Image& image, const PixelRect& rect);

}  // namespace fa::video_check
