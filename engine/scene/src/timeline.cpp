#include "fa/scene/timeline.h"

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>
#include <mutex>
#include <set>
#include <tuple>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/vfx.h"

namespace fa {

namespace {

constexpr const char* kFormat = "factoria.timeline/1";
constexpr double kEps = 1e-9;

struct KindRow {
    TimelineTrackKind kind;
    const char* name;
};
constexpr KindRow kKinds[] = {{TimelineTrackKind::Property, "property"}, {TimelineTrackKind::Animation, "animation"},
                              {TimelineTrackKind::Card, "card"},         {TimelineTrackKind::Fade, "fade"},
                              {TimelineTrackKind::Sound, "sound"},       {TimelineTrackKind::Music, "music"},
                              {TimelineTrackKind::Event, "event"},       {TimelineTrackKind::Command, "command"}};

std::vector<std::string> kind_names() {
    std::vector<std::string> out;
    for (const KindRow& k : kKinds) out.push_back(k.name);
    return out;
}

// The keys an item of each kind may have besides `at`.
const std::vector<std::string>& item_keys(TimelineTrackKind k) {
    static const std::vector<std::string> none,
        animation = {"clip", "entity", "speed", "loop"},
        card = {"duration", "text", "style", "position", "fadeIn", "fadeOut", "words"},
        fade = {"duration", "color", "from", "to"}, sound = {"sound", "volume", "bus"},
        music = {"music", "volume", "fadeIn", "fadeOut", "duration"}, event = {"name", "data"},
        command = {"command", "args"};
    switch (k) {
        case TimelineTrackKind::Animation: return animation;
        case TimelineTrackKind::Card: return card;
        case TimelineTrackKind::Fade: return fade;
        case TimelineTrackKind::Sound: return sound;
        case TimelineTrackKind::Music: return music;
        case TimelineTrackKind::Event: return event;
        case TimelineTrackKind::Command: return command;
        case TimelineTrackKind::Property: return none;
    }
    return none;
}

struct Parser {
    std::string file;
    std::vector<TimelineIssue> issues;
    double duration = 0.0;  // the timeline's, once read

    void err(std::string pointer, std::string message, std::string hint = {}) {
        issues.push_back({true, std::move(pointer), std::move(message), std::move(hint)});
    }
    void warn(std::string pointer, std::string message, std::string hint = {}) {
        issues.push_back({false, std::move(pointer), std::move(message), std::move(hint)});
    }
    bool has_error() const {
        return std::any_of(issues.begin(), issues.end(), [](const TimelineIssue& i) { return i.error; });
    }
};

// A finite number inside [lo, hi]; says what is wrong otherwise. Absent keys leave `out` alone and return true.
bool read_number(Parser& p, const Json& obj, const char* key, const std::string& pointer, double lo, double hi,
                 double& out, const char* what) {
    auto it = obj.find(key);
    if (it == obj.end()) return true;
    if (!it->is_number() || !std::isfinite(it->get<double>()) || it->get<double>() < lo || it->get<double>() > hi) {
        p.err(pointer + "/" + key, std::string(key) + " must be " + what + ", got " + describe_json_value(*it),
              std::format("Example: \"{}\": {}", key, std::clamp(1.0, lo, hi)));
        return false;
    }
    out = it->get<double>();
    return true;
}

bool read_string(Parser& p, const Json& obj, const char* key, const std::string& pointer, std::string& out,
                 bool required, const char* example) {
    auto it = obj.find(key);
    if (it == obj.end()) {
        if (required) p.err(pointer + "/" + key, std::string("`") + key + "` is missing", example);
        return !required;
    }
    if (!it->is_string() || it->get<std::string>().empty()) {
        p.err(pointer + "/" + key, std::string(key) + " must be a non-empty string, got " + describe_json_value(*it),
              example);
        return false;
    }
    out = it->get<std::string>();
    return true;
}

bool read_color(Parser& p, const Json& obj, const char* key, const std::string& pointer, Color& out) {
    auto it = obj.find(key);
    if (it == obj.end()) return true;
    std::string why;
    Color c;
    if (!json_to(*it, c, &why)) {
        p.err(pointer + "/" + key, std::string(key) + " is not a colour: " + why,
              "Write \"#rrggbb\", \"#rrggbbaa\", a colour name (\"black\") or [r, g, b, a] with each 0..1.");
        return false;
    }
    out = c;
    return true;
}

// An entity reference: an id, or names joined with '/'. Empty segments are a mistake.
bool check_entity_text(Parser& p, const std::string& pointer, const Json& value, std::string& out) {
    if (!value.is_string()) {
        p.err(pointer, "entity must be a string, got " + describe_json_value(value),
              "An entity id, or the names of entities below the one with the Timeline joined with '/' (\"cam\", "
              "\"body/arm\"); \"\" is the entity with the Timeline.");
        return false;
    }
    const std::string text = value.get<std::string>();
    if (!text.empty() && (text.front() == '/' || text.back() == '/' || text.find("//") != std::string::npos)) {
        p.err(pointer, "entity '" + text + "' has an empty name (a leading, trailing or doubled '/')",
              "Join the names with a single '/': \"body/arm_l\".");
        return false;
    }
    out = text;
    return true;
}

void unknown_item_keys(Parser& p, const Json& obj, const std::string& pointer, TimelineTrackKind kind) {
    std::vector<std::string> allowed = {"at"};
    for (const std::string& k : item_keys(kind)) allowed.push_back(k);
    for (auto it = obj.begin(); it != obj.end(); ++it) {
        if (std::find(allowed.begin(), allowed.end(), it.key()) != allowed.end()) continue;
        std::string hint = did_you_mean(it.key(), allowed);
        for (const KindRow& other : kKinds) {
            const auto& ks = item_keys(other.kind);
            if (other.kind != kind && std::find(ks.begin(), ks.end(), it.key()) != ks.end()) {
                hint = "'" + it.key() + "' belongs to an item of a " + other.name + " track; this track is a " +
                       timeline_track_kind_name(kind) + " track. Keys of its items: at" +
                       (item_keys(kind).empty() ? std::string() : ", " + join(item_keys(kind), ", ")) + ".";
                break;
            }
        }
        p.err(pointer + "/" + it.key(),
              "unknown key '" + it.key() + "' in an item of a " + timeline_track_kind_name(kind) + " track", hint);
    }
}

// The fade in and fade out of a card or music must fit in the time it lasts.
bool check_fades(Parser& p, const std::string& ptr, double fadeIn, double fadeOut, double length, const char* what) {
    if (fadeIn + fadeOut > length + kEps) {
        p.err(ptr + "/fadeOut",
              std::format("fadeIn {:.2f} s plus fadeOut {:.2f} s is longer than the {} ({:.2f} s)", fadeIn, fadeOut,
                          what, length),
              "Shorten the fades, or make the item longer.");
        return false;
    }
    return true;
}

bool parse_style(Parser& p, const Json& style, const std::string& ptr, TimelineCardStyle& out) {
    if (!style.is_object()) {
        p.err(ptr, "style must be an object, got " + describe_json_value(style),
              "Example: \"style\": {\"size\": 0.08, \"color\": \"#ffffff\", \"align\": \"center\", \"background\": "
              "\"#00000099\"}.");
        return false;
    }
    bool ok = true;
    static const std::vector<std::string> keys = {"size", "color", "font", "align", "background"};
    for (auto it = style.begin(); it != style.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end()) {
            p.err(ptr + "/" + it.key(), "unknown key '" + it.key() + "' in a card style", did_you_mean(it.key(), keys));
            ok = false;
        }
    double size = out.size;
    ok = read_number(p, style, "size", ptr, 0.01, 0.5, size, "a fraction of the screen height from 0.01 to 0.5") && ok;
    out.size = float(size);
    ok = read_color(p, style, "color", ptr, out.color) && ok;
    ok = read_color(p, style, "background", ptr, out.background) && ok;
    if (auto it = style.find("font"); it != style.end()) {
        if (!it->is_string()) {
            p.err(ptr + "/font", "font must be a font file path, got " + describe_json_value(*it),
                  "Example: \"font\": \"assets/fonts/title.ttf\"; leave it out for the default font.");
            ok = false;
        } else {
            out.font = it->get<std::string>();
        }
    }
    if (auto it = style.find("align"); it != style.end()) {
        const std::string a = it->is_string() ? it->get<std::string>() : std::string();
        if (a == "left")
            out.align = TimelineAlign::Left;
        else if (a == "center")
            out.align = TimelineAlign::Center;
        else if (a == "right")
            out.align = TimelineAlign::Right;
        else {
            p.err(ptr + "/align", "align must be \"left\", \"center\" or \"right\", got " + describe_json_value(*it),
                  it->is_string() ? did_you_mean(a, std::vector<std::string>{"left", "center", "right"}) : "");
            ok = false;
        }
    }
    return ok;
}

// `cardDuration` bounds each word's `t`; 0 or less means the card's own duration failed (already reported): the words are then
// checked against the timeline's, so one bad duration does not become one more error per word.
bool parse_words(Parser& p, const Json& words, const std::string& ptr, double cardDuration,
                 std::vector<TimelineWord>& out) {
    if (cardDuration <= 0.0) cardDuration = p.duration;
    if (!words.is_array() || words.empty()) {
        p.err(ptr,
              words.is_array() ? "words must have at least one word"
                               : "words must be an array, got " + describe_json_value(words),
              "Example: \"words\": [{\"t\": 0, \"text\": \"Find\"}, {\"t\": 0.4, \"text\": \"the\"}, {\"t\": 0.7, "
              "\"text\": \"light\"}] (t is seconds after the card's `at`).");
        return false;
    }
    if (words.size() > std::size_t(kTimelineMaxWords)) {
        p.err(ptr, std::format("a card has at most {} words, this one has {}", kTimelineMaxWords, words.size()),
              "Split the text into two cards.");
        return false;
    }
    bool ok = true;
    for (std::size_t i = 0; i < words.size(); ++i) {
        const Json& w = words[i];
        const std::string wp = ptr + "/" + std::to_string(i);
        if (!w.is_object()) {
            p.err(wp, "a word must be an object, got " + describe_json_value(w),
                  "Example: {\"t\": 0.4, \"text\": \"the\"}.");
            ok = false;
            continue;
        }
        for (auto it = w.begin(); it != w.end(); ++it)
            if (it.key() != "t" && it.key() != "text") {
                p.err(wp + "/" + it.key(), "unknown key '" + it.key() + "' in a word",
                      did_you_mean(it.key(), std::vector<std::string>{"t", "text"}));
                ok = false;
            }
        TimelineWord word;
        auto t = w.find("t");
        if (t == w.end()) {
            p.err(wp + "/t", "a word needs `t`, its start in seconds after the card's `at`",
                  "Example: {\"t\": 0.4, \"text\": \"the\"}.");
            ok = false;
        } else if (!read_number(p, w, "t", wp, 0.0, cardDuration, word.t, "seconds from 0 to the card's duration")) {
            ok = false;
        } else if (!out.empty() && word.t < out.back().t) {
            p.err(wp + "/t", std::format("t {:.2f} is before the previous word's ({:.2f})", word.t, out.back().t),
                  "Words are in the order they are said: ascending t.");
            ok = false;
        }
        if (!read_string(p, w, "text", wp, word.text, true, "Example: {\"t\": 0.4, \"text\": \"the\"}.")) {
            ok = false;
        } else if (word.text.size() > std::size_t(kTimelineMaxTextBytes)) {
            p.err(wp + "/text",
                  std::format("a word is {} bytes, a card holds at most {} in all", word.text.size(),
                              kTimelineMaxTextBytes),
                  "A word is a word: split the text into several cards.");
            ok = false;
        }
        if (ok) out.push_back(std::move(word));
    }
    return ok;
}

void parse_item(Parser& p, const Json& j, const std::string& ptr, std::size_t index, const TimelineTrack& track,
                std::vector<TimelineItem>& out) {
    const TimelineTrackKind kind = track.kind;
    if (!j.is_object()) {
        p.err(ptr, "an item must be an object, got " + describe_json_value(j),
              std::string("Example: {\"at\": 1.5, ...} (a ") + timeline_track_kind_name(kind) + " item).");
        return;
    }
    unknown_item_keys(p, j, ptr, kind);
    TimelineItem item;
    item.source = int(index);
    bool ok = true;

    if (!j.contains("at")) {
        p.err(ptr + "/at", "an item needs `at`, its time in seconds from the start of the timeline",
              std::format("Example: \"at\": 1.5 (the timeline lasts {:.2f} s).", p.duration));
        ok = false;
    } else if (!read_number(p, j, "at", ptr, 0.0, p.duration, item.at,
                            "a number of seconds from 0 to the timeline's duration")) {
        ok = false;
    }

    // Length: required for a card and a fade, optional for music.
    if (kind == TimelineTrackKind::Card || kind == TimelineTrackKind::Fade) {
        if (!j.contains("duration")) {
            p.err(ptr + "/duration", std::string("a ") + timeline_track_kind_name(kind) + " needs `duration` above 0",
                  "Example: \"duration\": 2 (seconds).");
            ok = false;
        } else if (!read_number(p, j, "duration", ptr, 0.0, p.duration, item.duration,
                                "a number of seconds up to the timeline's duration")) {
            ok = false;
        } else if (item.duration <= 0.0) {
            p.err(ptr + "/duration", "duration must be above 0", "Example: \"duration\": 2 (seconds).");
            ok = false;
        }
    } else if (kind == TimelineTrackKind::Music) {
        ok = read_number(p, j, "duration", ptr, 0.0, p.duration, item.duration,
                         "seconds from 0 to the timeline's duration (0 or left out: until the timeline ends)") &&
             ok;
    }
    if (ok && item.duration > 0.0 && item.at + item.duration > p.duration + kEps) {
        p.err(
            ptr + "/duration",
            std::format("it ends at {:.2f} s, after the timeline's duration {:.2f} s", item.at + item.duration,
                        p.duration),
            std::format("Shorten it to at most {:.2f} s, or raise the timeline's \"duration\".", p.duration - item.at));
        ok = false;
    }

    switch (kind) {
        case TimelineTrackKind::Property: break;
        case TimelineTrackKind::Animation: {
            ok = read_string(p, j, "clip", ptr, item.clip, true,
                             "Example: \"clip\": \"walk\" (a clip of the entity's Animator).") &&
                 ok;
            item.entity = track.entity;
            if (auto it = j.find("entity"); it != j.end())
                ok = check_entity_text(p, ptr + "/entity", *it, item.entity) && ok;
            double speed = item.speed;
            ok = read_number(p, j, "speed", ptr, 0.05, 20.0, speed, "a number from 0.05 to 20") && ok;
            item.speed = float(speed);
            if (auto it = j.find("loop"); it != j.end()) {
                if (!it->is_boolean()) {
                    p.err(ptr + "/loop", "loop must be true or false, got " + describe_json_value(*it),
                          "true repeats the clip, false (default) plays it once.");
                    ok = false;
                } else {
                    item.loop = it->get<bool>();
                }
            }
            break;
        }
        case TimelineTrackKind::Card: {
            std::string text;
            bool hasText = false;
            if (auto it = j.find("text"); it != j.end()) {
                if (!it->is_string() || it->get<std::string>().empty()) {
                    p.err(ptr + "/text", "text must be a non-empty string, got " + describe_json_value(*it),
                          "Example: \"text\": \"Coming 2027\".");
                    ok = false;
                } else if (it->get<std::string>().size() > std::size_t(kTimelineMaxTextBytes)) {
                    p.err(ptr + "/text",
                          std::format("text is {} bytes, a card holds at most {}", it->get<std::string>().size(),
                                      kTimelineMaxTextBytes),
                          "Split it into several cards.");
                    ok = false;
                } else {
                    text = it->get<std::string>();
                    hasText = true;
                }
            }
            if (auto it = j.find("words"); it != j.end()) {
                // a failed duration leaves item.duration at 0 (read_number keeps `out` on error)
                if (parse_words(p, *it, ptr + "/words", item.duration, item.words)) {
                    std::vector<std::string> parts;
                    for (const TimelineWord& w : item.words) parts.push_back(w.text);
                    const std::string joined = join(parts, " ");
                    if (joined.size() > std::size_t(kTimelineMaxTextBytes)) {
                        p.err(ptr + "/words",
                              std::format("the words joined are {} bytes, a card holds at most {}", joined.size(),
                                          kTimelineMaxTextBytes),
                              "Split the words over several cards.");
                        ok = false;
                    } else if (hasText && text != joined) {
                        p.err(ptr + "/text", "text and words say different things: the words read \"" + joined + "\"",
                              "Leave `text` out (it is the words joined with a space), or make the words spell it.");
                        ok = false;
                    }
                    text = joined;
                    hasText = true;
                } else {
                    ok = false;
                }
            }
            if (!hasText && ok) {
                p.err(ptr + "/text", "a card needs `text` (or `words`)",
                      "Example: \"text\": \"Coming 2027\", or \"words\": [{\"t\": 0, \"text\": \"Coming\"}, {\"t\": "
                      "0.5, \"text\": \"2027\"}] to show it word by word.");
                ok = false;
            }
            item.text = text;
            if (auto it = j.find("style"); it != j.end()) ok = parse_style(p, *it, ptr + "/style", item.style) && ok;
            if (auto it = j.find("position"); it != j.end()) {
                bool pok = it->is_array() && it->size() == 2;
                if (pok)
                    for (const Json& c : *it)
                        pok = pok && c.is_number() && std::isfinite(c.get<double>()) && c.get<double>() >= 0.0 &&
                              c.get<double>() <= 1.0;
                if (!pok) {
                    p.err(ptr + "/position",
                          "position must be [x, y] with each from 0 to 1, got " + describe_json_value(*it),
                          "Fractions of the screen from its top left: [0.5, 0.85] is bottom centre, [0.5, 0.5] the "
                          "middle.");
                    ok = false;
                } else {
                    item.position = {(*it)[0].get<float>(), (*it)[1].get<float>()};
                }
            }
            ok = read_number(p, j, "fadeIn", ptr, 0.0, p.duration, item.fadeIn,
                             "seconds from 0 up to the timeline's duration") &&
                 ok;
            ok = read_number(p, j, "fadeOut", ptr, 0.0, p.duration, item.fadeOut,
                             "seconds from 0 up to the timeline's duration") &&
                 ok;
            if (ok) ok = check_fades(p, ptr, item.fadeIn, item.fadeOut, item.duration, "card's duration");
            break;
        }
        case TimelineTrackKind::Fade: {
            ok = read_color(p, j, "color", ptr, item.color) && ok;
            double from = item.from, to = item.to;
            ok = read_number(p, j, "from", ptr, 0.0, 1.0, from, "an opacity from 0 (clear) to 1 (solid)") && ok;
            ok = read_number(p, j, "to", ptr, 0.0, 1.0, to, "an opacity from 0 (clear) to 1 (solid)") && ok;
            item.from = float(from);
            item.to = float(to);
            if (ok && item.from == item.to)
                p.warn(ptr + "/to", "from and to are the same, so this fade does not change anything",
                       "A fade to black is \"from\": 0, \"to\": 1; a fade in from black is \"from\": 1, \"to\": 0.");
            break;
        }
        case TimelineTrackKind::Sound: {
            ok = read_string(p, j, "sound", ptr, item.file, true, "Example: \"sound\": \"assets/sfx/whoosh.wav\".") &&
                 ok;
            double v = item.volume;
            ok = read_number(p, j, "volume", ptr, 0.0, 1.0, v, "a number from 0 to 1") && ok;
            item.volume = float(v);
            if (auto it = j.find("bus"); it != j.end()) {
                if (!it->is_string() || it->get<std::string>().empty()) {
                    p.err(ptr + "/bus", "bus must be the name of a mixer bus, got " + describe_json_value(*it),
                          "\"sfx\" (default), \"music\" or \"ui\".");
                    ok = false;
                } else {
                    item.bus = it->get<std::string>();
                }
            }
            break;
        }
        case TimelineTrackKind::Music: {
            ok = read_string(p, j, "music", ptr, item.file, true,
                             "Example: \"music\": \"assets/music/theme.song.json\" (or an audio file).") &&
                 ok;
            double v = item.volume;
            ok = read_number(p, j, "volume", ptr, 0.0, 1.0, v, "a number from 0 to 1") && ok;
            item.volume = float(v);
            ok = read_number(p, j, "fadeIn", ptr, 0.0, p.duration, item.fadeIn,
                             "seconds from 0 up to the timeline's duration") &&
                 ok;
            ok = read_number(p, j, "fadeOut", ptr, 0.0, p.duration, item.fadeOut,
                             "seconds from 0 up to the timeline's duration") &&
                 ok;
            if (ok && item.at >= p.duration) {
                p.err(ptr + "/at", "the music would start at the very end of the timeline and play nothing",
                      "Start it earlier than the timeline's duration.");
                ok = false;
            }
            if (ok)
                ok = check_fades(p, ptr, item.fadeIn, item.fadeOut,
                                 (item.duration > 0.0 ? item.at + item.duration : p.duration) - item.at,
                                 "time the music plays");
            break;
        }
        case TimelineTrackKind::Event: {
            ok = read_string(p, j, "name", ptr, item.name, true,
                             "Example: \"name\": \"title_shown\" (scripts: world.on(\"title_shown\", ...)).") &&
                 ok;
            if (auto it = j.find("data"); it != j.end()) {
                if (!it->is_object()) {
                    p.err(ptr + "/data", "data must be an object, got " + describe_json_value(*it),
                          "Example: \"data\": {\"scene\": 2}.");
                    ok = false;
                } else {
                    item.data = *it;
                }
            }
            break;
        }
        case TimelineTrackKind::Command: {
            if (read_string(p, j, "command", ptr, item.command, true, "Example: \"command\": \"feel.shake\".") &&
                !timeline_command_allowed(item.command)) {
                p.err(ptr + "/command", "a timeline may not call '" + item.command + "'",
                      did_you_mean(item.command, timeline_allowed_commands()) +
                          " A timeline calls only the game feel effects, the mixer's playback commands, feel.fade, "
                          "vfx.play and "
                          "ui.caption, so a file you did not write cannot write files or change the player's settings. "
                          "To run "
                          "your own code use an `event` item and a script that listens for it.");
                ok = false;
            }
            if (auto it = j.find("args"); it != j.end()) {
                if (!it->is_object()) {
                    p.err(ptr + "/args",
                          "args must be an object of the command's arguments, got " + describe_json_value(*it),
                          "Example: \"args\": {\"amount\": 0.5}.");
                    ok = false;
                } else {
                    item.data = *it;
                }
            }
            break;
        }
    }
    if (ok) out.push_back(std::move(item));
}

void parse_track(Parser& p, const Json& j, std::size_t index, TimelineDoc& doc, std::set<std::string>& names) {
    const std::string ptr = "/tracks/" + std::to_string(index);
    if (!j.is_object()) {
        p.err(ptr, "a track must be an object, got " + describe_json_value(j),
              "Example: {\"kind\": \"card\", \"items\": [{\"at\": 1, \"duration\": 2, \"text\": \"Hello\"}]}");
        return;
    }
    TimelineTrack track;
    auto ki = j.find("kind");
    if (ki == j.end() || !ki->is_string() || !timeline_track_kind_from_name(ki->get<std::string>(), track.kind)) {
        p.err(ptr + "/kind",
              ki == j.end() ? "a track needs a `kind`" : "unknown track kind " + describe_json_value(*ki),
              ki != j.end() && ki->is_string() ? did_you_mean(ki->get<std::string>(), kind_names())
                                               : "kind is one of: " + join(kind_names(), ", ") + ".");
        return;
    }
    const bool isProperty = track.kind == TimelineTrackKind::Property;
    const bool hasEntity = isProperty || track.kind == TimelineTrackKind::Animation;
    std::vector<std::string> allowed = {"kind", "name", "muted"};
    if (hasEntity) allowed.push_back("entity");
    if (isProperty)
        for (const char* k : {"component", "field", "keys"}) allowed.push_back(k);
    else
        allowed.push_back("items");
    for (auto it = j.begin(); it != j.end(); ++it) {
        if (std::find(allowed.begin(), allowed.end(), it.key()) != allowed.end()) continue;
        std::string hint = did_you_mean(it.key(), allowed);
        if (it.key() == "items" && isProperty)
            hint = "A property track has `keys` (and `component`, `field`), not `items`.";
        else if ((it.key() == "keys" || it.key() == "field" || it.key() == "component") && !isProperty)
            hint = "`" + it.key() + "` belongs to a property track; this track is a " +
                   timeline_track_kind_name(track.kind) + " track and has `items`.";
        else if (it.key() == "entity" && !hasEntity)
            hint = "Only property and animation tracks name an entity.";
        p.err(ptr + "/" + it.key(),
              "unknown key '" + it.key() + "' in a " + timeline_track_kind_name(track.kind) + " track", hint);
    }
    bool ok = true;
    track.name = std::string(timeline_track_kind_name(track.kind)) + std::to_string(index);
    if (auto it = j.find("name"); it != j.end()) {
        if (!it->is_string() || it->get<std::string>().empty() || it->get<std::string>().size() > 64) {
            p.err(ptr + "/name", "name must be a text of 1 to 64 characters, got " + describe_json_value(*it),
                  "Commands and the editor find a track by its name. Example: \"name\": \"Title cards\".");
            ok = false;
        } else {
            track.name = it->get<std::string>();
        }
    }
    if (!names.insert(track.name).second) {
        if (j.contains("name"))
            p.err(ptr + "/name", "two tracks are called '" + track.name + "'",
                  "Give each track its own `name` (or leave it out).");
        else
            p.err(ptr,
                  "this track has no `name`, so it is called '" + track.name +
                      "' (its kind and position), and another track already has that name",
                  "Give this track a `name`, or rename the other one.");
        ok = false;
    }
    if (auto it = j.find("muted"); it != j.end()) {
        if (!it->is_boolean()) {
            p.err(ptr + "/muted", "muted must be true or false, got " + describe_json_value(*it),
                  "true keeps the track in the file but plays nothing of it.");
            ok = false;
        } else {
            track.muted = it->get<bool>();
        }
    }
    if (auto it = j.find("entity"); it != j.end() && hasEntity)
        ok = check_entity_text(p, ptr + "/entity", *it, track.entity) && ok;

    if (isProperty) {
        auto keys = j.find("keys");
        if (keys != j.end() && keys->is_array() && keys->size() > std::size_t(kTimelineMaxKeys)) {
            p.err(ptr + "/keys",
                  std::format("a track has at most {} keys, this one has {}", kTimelineMaxKeys, keys->size()),
                  "Fewer keys: bezier and ease interpolation need far fewer than one per frame.");
            ok = false;
        }
        if (ok) {
            // The clip reader takes the entity as the clip `path` (it also detects two tracks on one channel of one entity).
            Json clipTrack = Json::object();
            clipTrack["path"] = track.entity;
            for (const char* k : {"component", "field", "keys"})
                if (j.contains(k)) clipTrack[k] = j[k];
            // The clip reader only compares the channel of earlier tracks: key-less copies, so 64 tracks of 20000 keys
            // are not copied 64 times.
            std::vector<ClipTrack> earlier;
            for (const TimelineTrack& o : doc.tracks) {
                if (o.kind != TimelineTrackKind::Property) continue;
                ClipTrack& stub = earlier.emplace_back();
                stub.path = o.property.path;
                stub.pathIndex = o.property.pathIndex;
                stub.component = o.property.component;
                stub.field = o.property.field;
                stub.spelled = o.property.spelled;
                stub.channel = o.property.channel;
                stub.channels = o.property.channels;
            }
            std::vector<ClipIssue> clipIssues;
            ClipTrack parsed;
            if (parse_clip_track(clipTrack, ptr, float(p.duration), earlier, parsed, clipIssues)) {
                track.property = std::move(parsed);
            } else {
                for (ClipIssue& c : clipIssues) p.err(std::move(c.pointer), std::move(c.message), std::move(c.hint));
                ok = false;
            }
        }
    } else {
        auto items = j.find("items");
        if (items != j.end()) {
            if (!items->is_array()) {
                p.err(ptr + "/items", "items must be an array, got " + describe_json_value(*items),
                      "Example: \"items\": [{\"at\": 1, \"duration\": 2, \"text\": \"Hello\"}].");
                ok = false;
            } else if (items->size() > std::size_t(kTimelineMaxItems)) {
                p.err(ptr + "/items",
                      std::format("a track has at most {} items, this one has {}", kTimelineMaxItems, items->size()),
                      "Split them over two tracks of the same kind.");
                ok = false;
            } else {
                for (std::size_t i = 0; i < items->size(); ++i)
                    parse_item(p, (*items)[i], ptr + "/items/" + std::to_string(i), i, track, track.items);
                std::stable_sort(track.items.begin(), track.items.end(),
                                 [](const TimelineItem& a, const TimelineItem& b) { return a.at < b.at; });
                // Items that may not overlap.
                if (track.kind == TimelineTrackKind::Fade || track.kind == TimelineTrackKind::Music) {
                    const bool fade = track.kind == TimelineTrackKind::Fade;
                    for (std::size_t i = 1; i < track.items.size(); ++i) {
                        const TimelineItem& prev = track.items[i - 1];
                        const TimelineItem& cur = track.items[i];
                        const double prevEnd = prev.duration > 0.0 ? prev.at + prev.duration : p.duration;
                        if (cur.at < prevEnd - kEps) {
                            p.err(ptr + "/items/" + std::to_string(cur.source) + "/at",
                                  fade ? std::format("this fade starts at {:.2f} s, while the fade at /items/{} lasts "
                                                     "until {:.2f} s: two fades cannot overlap in one track",
                                                     cur.at, prev.source, prevEnd)
                                       : std::format("this music starts at {:.2f} s, while the music at /items/{} {} "
                                                     "until {:.2f} s: one track plays one song at a time",
                                                     cur.at, prev.source,
                                                     prev.duration > 0.0 ? "plays" : "has no duration and plays",
                                                     prevEnd),
                                  fade ? "Start it when the previous fade ends, or put it on another fade track (they "
                                         "stack)."
                                       : "Give the first music a `duration` that ends before this one starts (with a "
                                         "fadeOut for a cross-fade), or use a second music track.");
                            ok = false;
                        }
                    }
                }
            }
        }
    }
    if (ok) doc.tracks.push_back(std::move(track));
}

}  // namespace

const char* timeline_track_kind_name(TimelineTrackKind k) {
    for (const KindRow& row : kKinds)
        if (row.kind == k) return row.name;
    return "property";
}

bool timeline_track_kind_from_name(std::string_view name, TimelineTrackKind& out) {
    for (const KindRow& row : kKinds)
        if (name == row.name) {
            out = row.kind;
            return true;
        }
    return false;
}

const std::vector<std::string>& timeline_allowed_commands() {
    static const std::vector<std::string> names = [] {
        std::vector<std::string> v = vfx_allowed_commands();
        for (const char* extra : {"feel.fade", "vfx.play", "ui.caption"}) v.push_back(extra);
        return v;
    }();
    return names;
}

bool timeline_command_allowed(std::string_view command) {
    const auto& names = timeline_allowed_commands();
    return std::find(names.begin(), names.end(), command) != names.end();
}

Result<std::shared_ptr<const TimelineDoc>> parse_timeline(const Json& json, std::string_view fileView,
                                                          std::vector<TimelineIssue>* issuesOut) {
    Parser p;
    p.file = std::string(fileView);
    auto doc = std::make_shared<TimelineDoc>();
    doc->path = p.file;

    auto finish = [&]() -> Result<std::shared_ptr<const TimelineDoc>> {
        if (issuesOut) *issuesOut = p.issues;
        const TimelineIssue* first = nullptr;
        std::size_t errors = 0;
        for (const TimelineIssue& i : p.issues)
            if (i.error) {
                if (!first) first = &i;
                ++errors;
            }
        if (!first) return std::shared_ptr<const TimelineDoc>(doc);
        std::string msg = (p.file.empty() ? "<timeline>" : p.file) + " " +
                          (first->pointer.empty() ? "/" : first->pointer) + ": " + first->message;
        if (errors > 1) msg += std::format(" (and {} more problem{})", errors - 1, errors == 2 ? "" : "s");
        return make_error(msg, first->hint);
    };

    if (!json.is_object()) {
        p.err("", "a timeline file must be a JSON object, got " + describe_json_value(json),
              "Start from {\"format\": \"factoria.timeline/1\", \"duration\": 10, \"tracks\": []} "
              "(schemas/timeline.schema.json).");
        return finish();
    }
    static const std::vector<std::string> topKeys = {"$schema", "format", "doc", "duration", "tracks", "markers"};
    for (auto it = json.begin(); it != json.end(); ++it)
        if (std::find(topKeys.begin(), topKeys.end(), it.key()) == topKeys.end())
            p.err("/" + it.key(), "unknown key '" + it.key() + "'", did_you_mean(it.key(), topKeys));
    if (auto it = json.find("format"); it == json.end() || !it->is_string() || it->get<std::string>() != kFormat)
        p.err("/format",
              it == json.end() ? "missing `format`"
                               : "format is " + describe_json_value(*it) + ", expected \"factoria.timeline/1\"",
              "Add \"format\": \"factoria.timeline/1\" at the top of the file.");
    if (auto it = json.find("doc"); it != json.end() && it->is_string()) doc->description = it->get<std::string>();

    auto dur = json.find("duration");
    if (dur == json.end() || !dur->is_number() || !std::isfinite(dur->get<double>()) || dur->get<double>() <= 0.0 ||
        dur->get<double>() > kTimelineMaxDuration) {
        p.err("/duration",
              dur == json.end()
                  ? "missing `duration`"
                  : "duration must be a number of seconds above 0 and up to 3600, got " + describe_json_value(*dur),
              "Add \"duration\": 30, the length of the timeline in seconds (no item may start after it).");
        return finish();
    }
    doc->duration = p.duration = dur->get<double>();

    auto tracks = json.find("tracks");
    if (tracks == json.end() || !tracks->is_array()) {
        p.err(
            "/tracks",
            tracks == json.end() ? "missing `tracks`" : "tracks must be an array, got " + describe_json_value(*tracks),
            "Write \"tracks\": [] for a timeline with nothing on it yet, or [{\"kind\": \"card\", \"items\": [...]}].");
    } else if (tracks->size() > std::size_t(kTimelineMaxTracks)) {
        p.err("/tracks",
              std::format("a timeline has at most {} tracks, this one has {}", kTimelineMaxTracks, tracks->size()),
              "Merge tracks of the same kind (items of a card track may overlap), or split the timeline in two.");
    } else {
        std::set<std::string> names;
        for (std::size_t i = 0; i < tracks->size(); ++i) parse_track(p, (*tracks)[i], i, *doc, names);
    }

    if (auto it = json.find("markers"); it != json.end()) {
        if (!it->is_array()) {
            p.err("/markers", "markers must be an array, got " + describe_json_value(*it),
                  "Example: \"markers\": [{\"t\": 4.0, \"name\": \"drop\"}].");
        } else if (it->size() > std::size_t(kTimelineMaxMarkers)) {
            p.err("/markers",
                  std::format("a timeline has at most {} markers, this one has {}", kTimelineMaxMarkers, it->size()),
                  "Keep the markers that matter: a drop, a title, a cut.");
        } else {
            std::set<std::string> seen;
            for (std::size_t i = 0; i < it->size(); ++i) {
                const Json& m = (*it)[i];
                const std::string mp = "/markers/" + std::to_string(i);
                if (!m.is_object()) {
                    p.err(mp, "a marker must be an object, got " + describe_json_value(m),
                          "Example: {\"t\": 4.0, \"name\": \"drop\"}.");
                    continue;
                }
                for (auto k = m.begin(); k != m.end(); ++k)
                    if (k.key() != "t" && k.key() != "name")
                        p.err(mp + "/" + k.key(), "unknown key '" + k.key() + "' in a marker",
                              did_you_mean(k.key(), std::vector<std::string>{"t", "name"}));
                TimelineMarker marker;
                bool ok = true;
                if (!m.contains("t")) {
                    p.err(mp + "/t", "a marker needs `t`, its time in seconds",
                          "Example: {\"t\": 4.0, \"name\": \"drop\"}.");
                    ok = false;
                } else {
                    ok = read_number(p, m, "t", mp, 0.0, p.duration, marker.t,
                                     "seconds from 0 to the timeline's duration");
                }
                ok = read_string(p, m, "name", mp, marker.name, true, "Example: {\"t\": 4.0, \"name\": \"drop\"}.") &&
                     ok;
                if (!ok) continue;
                if (!seen.insert(marker.name).second)
                    p.warn(mp + "/name", "another marker is called '" + marker.name + "'",
                           "Commands that jump to a marker by name take the first one.");
                doc->markers.push_back(std::move(marker));
            }
            std::stable_sort(doc->markers.begin(), doc->markers.end(),
                             [](const TimelineMarker& a, const TimelineMarker& b) { return a.t < b.t; });
        }
    }
    return finish();
}

// -------------------------------------------------------------------------------------------------------------- loading --

namespace {

struct CacheEntry {
    std::int64_t mtime = 0;
    std::int64_t size = 0;
    std::uint64_t hash = 0;
    std::shared_ptr<const TimelineDoc> doc;
};
std::mutex g_mutex;
std::map<std::string, CacheEntry>& cache() {
    static auto* c =
        new std::map<std::string, CacheEntry>();  // leaked: a timeline may play while statics are destroyed
    return *c;
}

std::uint64_t content_hash(std::string_view text) {
    std::uint64_t h = 1469598103934665603ULL;  // FNV-1a
    for (unsigned char c : text) h = (h ^ c) * 1099511628211ULL;
    return h;
}

}  // namespace

Result<std::shared_ptr<const TimelineDoc>> load_timeline(std::string_view pathView,
                                                         std::vector<TimelineIssue>* issues) {
    return load_timeline_at(pathView, issues, fs::file_time_ns(std::filesystem::file_time_type::clock::now()));
}

Result<std::shared_ptr<const TimelineDoc>> load_timeline_at(std::string_view pathView,
                                                            std::vector<TimelineIssue>* issues, std::int64_t nowNs) {
    const std::string path(pathView);
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    std::shared_ptr<const TimelineDoc> cached;
    std::uint64_t cachedHash = 0;
    VfxCacheUse use = VfxCacheUse::Parse;
    {
        std::lock_guard lock(g_mutex);
        auto it = cache().find(path);
        if (it != cache().end()) {
            use = vfx_cache_use(mtime, size, nowNs, true, it->second.mtime, it->second.size, issues != nullptr);
            if (use != VfxCacheUse::Parse) {
                cached = it->second.doc;
                cachedHash = it->second.hash;
            }
        }
    }
    if (use == VfxCacheUse::Trust) return cached;
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the timeline: " + text.error().message,
                          text.error().hint.empty() ? "Timelines are *.timeline.json files; check the path."
                                                    : text.error().hint);
    const std::uint64_t hash = content_hash(*text);
    if (cached && hash == cachedHash) return cached;
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    auto parsed = parse_timeline(*json, path, issues);
    if (!parsed) return parsed.error();
    auto doc = std::make_shared<TimelineDoc>(**parsed);
    doc->mtime = mtime;
    std::shared_ptr<const TimelineDoc> shared = doc;
    std::lock_guard lock(g_mutex);
    cache()[path] = CacheEntry{mtime, size, hash, shared};
    return shared;
}

void clear_timeline_cache() {
    std::lock_guard lock(g_mutex);
    cache().clear();
}

std::vector<TimelineIssue> timeline_missing_assets(const TimelineDoc& doc,
                                                   const std::function<bool(const std::string&)>& exists) {
    std::vector<TimelineIssue> out;
    for (std::size_t t = 0; t < doc.tracks.size(); ++t) {
        const TimelineTrack& track = doc.tracks[t];
        for (const TimelineItem& item : track.items) {
            const std::string ptr = "/tracks/" + std::to_string(t) + "/items/" + std::to_string(item.source);
            if ((track.kind == TimelineTrackKind::Sound || track.kind == TimelineTrackKind::Music) &&
                !exists(item.file))
                out.push_back(
                    {true, ptr + (track.kind == TimelineTrackKind::Sound ? "/sound" : "/music"),
                     std::string(track.kind == TimelineTrackKind::Sound ? "the sound '" : "the music '") + item.file +
                         "' does not exist",
                     "Put the audio file there (sfx.bake and the audio tools write them), or name another file."});
            if (track.kind == TimelineTrackKind::Card && !item.style.font.empty() && !exists(item.style.font))
                out.push_back({true, ptr + "/style/font", "the font '" + item.style.font + "' does not exist",
                               "Put the font file there, or leave `font` out for the default font."});
        }
    }
    return out;
}

Result<Entity> resolve_timeline_entity(const World& world, Entity root, std::string_view entity) {
    if (!world.alive(root)) return make_error("the entity that plays the timeline does not exist");
    if (entity.empty()) return root;
    const Entity byId = world.find_by_id(entity);
    if (!byId.is_null() && world.alive(byId)) return byId;
    return resolve_clip_path(world, root, entity);
}

std::vector<TimelineIssue> timeline_check_entities(const World& world, Entity root, const TimelineDoc& doc) {
    std::vector<TimelineIssue> out;
    auto check = [&](const std::string& entity, const std::string& pointer, const TypeInfo* needs,
                     const std::string& what) {
        auto r = resolve_timeline_entity(world, root, entity);
        if (!r) {
            out.push_back({true, pointer, r.error().message, r.error().hint});
            return;
        }
        if (needs && !world.get(*r, *needs))
            out.push_back({true, pointer,
                           std::format("the entity '{}' has no {} component, so {} cannot move it",
                                       entity.empty() ? "the Timeline's own" : entity, needs->name, what),
                           "Add the component to the entity, or name another entity."});
    };
    for (std::size_t t = 0; t < doc.tracks.size(); ++t) {
        const TimelineTrack& track = doc.tracks[t];
        const std::string ptr = "/tracks/" + std::to_string(t);
        if (track.kind == TimelineTrackKind::Property)
            check(track.entity, ptr + "/entity", track.property.type, "this property track");
        else if (track.kind == TimelineTrackKind::Animation)
            for (const TimelineItem& item : track.items)
                check(item.entity, ptr + "/items/" + std::to_string(item.source) + "/entity", nullptr,
                      "this animation");
    }
    return out;
}

// ------------------------------------------------------------------------------------------------------------ sampling --

namespace {

double ramp(double local, double length, double fadeIn, double fadeOut) {
    double a = 1.0;
    if (fadeIn > 0.0) a = std::min(a, local / fadeIn);
    if (fadeOut > 0.0) a = std::min(a, (length - local) / fadeOut);
    return std::clamp(a, 0.0, 1.0);
}

bool one_shot(TimelineTrackKind k) {
    return k == TimelineTrackKind::Animation || k == TimelineTrackKind::Sound || k == TimelineTrackKind::Music ||
           k == TimelineTrackKind::Event || k == TimelineTrackKind::Command;
}

}  // namespace

TimelineSample sample_timeline(const TimelineDoc& doc, double t) {
    TimelineSample out;
    t = std::clamp(t, 0.0, doc.duration);
    for (std::size_t ti = 0; ti < doc.tracks.size(); ++ti) {
        const TimelineTrack& track = doc.tracks[ti];
        if (track.muted) continue;
        switch (track.kind) {
            case TimelineTrackKind::Property: {
                TimelinePropertyValue v;
                v.track = int(ti);
                sample_clip_track(track.property, float(t), v.value, &v.raw);
                out.properties.push_back(v);
                break;
            }
            case TimelineTrackKind::Card:
                for (std::size_t ii = 0; ii < track.items.size(); ++ii) {
                    const TimelineItem& item = track.items[ii];
                    if (t < item.at || t >= item.at + item.duration) continue;
                    TimelineCardState c;
                    c.track = int(ti);
                    c.item = int(ii);
                    c.localTime = t - item.at;
                    c.alpha = ramp(c.localTime, item.duration, item.fadeIn, item.fadeOut);
                    if (item.words.empty()) {
                        c.text = item.text;
                    } else {
                        int shown = 0;
                        for (const TimelineWord& w : item.words) {
                            if (w.t > c.localTime) break;
                            c.text += (shown ? " " : "") + w.text;
                            ++shown;
                        }
                        c.wordsShown = shown;
                    }
                    out.cards.push_back(std::move(c));
                }
                break;
            case TimelineTrackKind::Fade: {
                // The last fade that has started: running, or holding its `to`.
                const TimelineItem* cur = nullptr;
                for (const TimelineItem& item : track.items)
                    if (item.at <= t) cur = &item;
                if (!cur) break;
                const int index = int(cur - track.items.data());
                const double f = std::clamp((t - cur->at) / cur->duration, 0.0, 1.0);
                const double opacity = double(cur->from) + (double(cur->to) - double(cur->from)) * f;
                if (opacity <= 0.0) break;
                out.fades.push_back({int(ti), index, cur->color.with_alpha(float(double(cur->color.a) * opacity))});
                break;
            }
            case TimelineTrackKind::Music:
                for (std::size_t ii = 0; ii < track.items.size(); ++ii) {
                    const TimelineItem& item = track.items[ii];
                    const double end = item.duration > 0.0 ? item.at + item.duration : doc.duration;
                    if (t < item.at || t >= end) continue;
                    out.music.push_back(
                        {int(ti), int(ii),
                         double(item.volume) * ramp(t - item.at, end - item.at, item.fadeIn, item.fadeOut)});
                }
                break;
            default: break;
        }
    }
    return out;
}

namespace {

// The one-shot items with `at` in (lo, hi] (or [lo, hi] when `includeLo`), appended in time order.
void collect_fires(const TimelineDoc& doc, double lo, double hi, bool includeLo, std::vector<TimelineFire>& out) {
    const std::size_t first = out.size();
    for (std::size_t ti = 0; ti < doc.tracks.size(); ++ti) {
        const TimelineTrack& track = doc.tracks[ti];
        if (track.muted || !one_shot(track.kind)) continue;
        for (std::size_t ii = 0; ii < track.items.size(); ++ii) {
            const double at = track.items[ii].at;
            if (at > hi) break;  // items are ascending
            if (at > lo || (includeLo && at >= lo)) out.push_back({int(ti), int(ii), at});
        }
    }
    std::sort(out.begin() + std::ptrdiff_t(first), out.end(), [](const TimelineFire& a, const TimelineFire& b) {
        return std::tie(a.at, a.track, a.item) < std::tie(b.at, b.track, b.item);
    });
}

}  // namespace

TimelineStep step_timeline(const TimelineDoc& doc, double time, double dt, bool loop, bool fromStart) {
    TimelineStep r;
    const double dur = doc.duration;
    r.time = time;
    if (!(dur > 0.0)) return r;
    // A NaN or infinite dt or time (a script wrote one) counts as 0: the timeline stays where it is and fires nothing new.
    if (!std::isfinite(dt)) dt = 0.0;
    if (!std::isfinite(time)) time = 0.0;
    dt = std::max(dt, 0.0);
    time = std::clamp(time, 0.0, dur);
    r.time = time;
    const double target = time + dt;
    if (!loop) {
        const double hi = std::min(target, dur);
        collect_fires(doc, time, hi, fromStart, r.fires);
        r.time = hi;
        r.ended = target >= dur;
        return r;
    }
    double lo = time, rest = target;
    bool include = fromStart, truncated = false;
    while (rest >= dur) {
        if (r.wraps >= kTimelineMaxWraps) {
            rest = std::fmod(rest, dur);
            truncated = true;
            break;
        }
        collect_fires(doc, lo, dur, include, r.fires);
        rest -= dur;
        lo = 0.0;
        include = true;  // the first instant of a new lap belongs to it
        ++r.wraps;
    }
    if (!truncated) collect_fires(doc, lo, rest, include, r.fires);
    r.time = rest;
    return r;
}

// ------------------------------------------------------------------------------------------------------------ system --

namespace {

// A problem that comes back every step (or every play) is logged once.
void warn_once(const std::string& key, const std::string& text) {
    static auto* seen = new std::set<std::string>();
    static auto* mutex = new std::mutex();
    std::lock_guard lock(*mutex);
    if (seen->size() >= 256 || !seen->insert(key).second) return;
    FA_WARN("timeline", "{}", text);
}

bool usable(const World& w, Entity e) { return !e.is_null() && w.alive(e) && !w.pending_destroy(e); }

std::string describe(const Error& e) { return e.message + (e.hint.empty() ? "" : " (hint: " + e.hint + ")"); }

// Ends what the timeline started: its music, and the cards and fades it put on screen.
void release(World& world, Entity e, TimelineRuntime& rt, const TimelineHost& host) {
    if (rt.musicTrack >= 0) {
        if (host.stop_music) host.stop_music(e);
        rt.musicTrack = rt.musicItem = -1;
        rt.musicSeeked = true;  // switched on again, the music starts where the picture is, not at its beginning
    }
    rt.musicMuted = false;
    if (rt.presented) {
        rt.presented = false;
        if (host.present) host.present(e, TimelineSample{});
    }
    (void)world;
}

Json event_data(const World& world, Entity e, const Timeline& tl, double time) {
    Json d = Json::object();
    d["id"] = world.id_of(e);
    d["path"] = tl.path;
    d["time"] = std::round(time * 1000.0) / 1000.0;
    return d;
}

void send(World& world, Entity e, const TimelineHost& host, const std::string& name, Json data) {
    if (host.send_event)
        host.send_event(name, data);
    else
        world.events().game.push_back(GameEvent{name, std::move(data), e});
}

// The entity a property track writes, resolved once and again when it died.
Entity track_target(World& world, Entity root, TimelineRuntime& rt, const TimelineDoc& doc, std::size_t ti) {
    if (rt.targets.size() != doc.tracks.size()) rt.targets.assign(doc.tracks.size(), kNullEntity);
    Entity& cached = rt.targets[ti];
    if (!cached.is_null() && usable(world, cached)) return cached;
    auto r = resolve_timeline_entity(world, root, doc.tracks[ti].entity);
    if (!r) {
        warn_once(doc.path + "|" + std::to_string(ti) + "|entity|" + std::to_string(doc.mtime),
                  std::format("entity '{}' Timeline {}: track {} ('{}'): {}{}", world.id_of(root), doc.path, ti,
                              doc.tracks[ti].name, r.error().message,
                              r.error().hint.empty() ? "" : " (hint: " + r.error().hint + ")"));
        cached = kNullEntity;
        return kNullEntity;
    }
    cached = *r;
    return cached;
}

void write_properties(World& world, Entity root, TimelineRuntime& rt, const TimelineDoc& doc,
                      const TimelineSample& sample) {
    if (rt.lastRaw.size() != doc.tracks.size()) rt.lastRaw.assign(doc.tracks.size(), nullptr);
    for (const TimelinePropertyValue& pv : sample.properties) {
        const std::size_t ti = std::size_t(pv.track);
        const ClipTrack& tr = doc.tracks[ti].property;
        if (!tr.type || !tr.info) continue;
        const Entity target = track_target(world, root, rt, doc, ti);
        if (target.is_null()) continue;
        void* obj = world.get(target, *tr.type);
        if (!obj) {
            warn_once(doc.path + "|" + std::to_string(ti) + "|component|" + std::to_string(doc.mtime),
                      std::format("entity '{}' Timeline {}: track {} ('{}'): the entity '{}' has no {} component",
                                  world.id_of(root), doc.path, ti, doc.tracks[ti].name, world.id_of(target),
                                  tr.type->name));
            continue;
        }
        if (tr.stepped) {
            if (!pv.raw || rt.lastRaw[ti] == pv.raw) continue;
            auto r = field_from_json(*tr.info, obj, *pv.raw);
            if (!r)
                warn_once(doc.path + "|" + std::to_string(ti) + "|value|" + std::to_string(doc.mtime),
                          std::format("entity '{}' Timeline {}: track {} ('{}'): {}", world.id_of(root), doc.path, ti,
                                      doc.tracks[ti].name, describe(r.error())));
            rt.lastRaw[ti] = pv.raw;
        } else {
            float* p = static_cast<float*>(tr.info->ptr(obj));
            if (tr.channel >= 0)
                p[tr.channel] = pv.value[0];
            else
                for (int k = 0; k < tr.channels && k < 4; ++k) p[k] = pv.value[std::size_t(k)];
        }
    }
}

void apply_fire(World& world, Entity e, Timeline& tl, const TimelineDoc& doc, const TimelineFire& fire,
                const TimelineHost& host) {
    const TimelineTrack& track = doc.tracks[std::size_t(fire.track)];
    const TimelineItem& item = track.items[std::size_t(fire.item)];
    const std::string where = std::format("entity '{}' Timeline {}: track {} ('{}') item at {:.2f} s", world.id_of(e),
                                          doc.path, fire.track, track.name, item.at);
    const std::string key = doc.path + "|" + std::to_string(fire.track) + "|" + std::to_string(fire.item) + "|" +
                            std::to_string(doc.mtime) + "|";
    switch (track.kind) {
        case TimelineTrackKind::Animation: {
            auto target = resolve_timeline_entity(world, e, item.entity);
            if (!target) {
                warn_once(key + "entity", where + ": " + describe(target.error()));
                break;
            }
            if (host.play_animation && !host.play_animation(*target, item.clip, item.speed, item.loop))
                warn_once(key + "clip", where + ": the clip '" + item.clip + "' could not start on '" +
                                            world.id_of(*target) + "' (it needs an Animator with that clip)");
            break;
        }
        case TimelineTrackKind::Sound:
            if (host.play_sound && !host.play_sound(item.file, item.volume, item.bus))
                warn_once(key + "sound",
                          where + ": the sound '" + item.file + "' could not start (is the file there?)");
            break;
        case TimelineTrackKind::Event: {
            Json data = item.data.is_object() ? item.data : Json::object();
            data["timeline"] = world.id_of(e);
            data["time"] = std::round(fire.at * 1000.0) / 1000.0;
            send(world, e, host, item.name, std::move(data));
            break;
        }
        case TimelineTrackKind::Command: {
            if (!timeline_command_allowed(item.command)) {
                warn_once(key + "allowed", where + ": a timeline may not call '" + item.command + "'");
                break;
            }
            if (!host.call) break;
            const std::string why = host.call(item.command, item.data.is_object() ? item.data : Json::object());
            if (!why.empty()) warn_once(key + "call", where + ": " + item.command + ": " + why);
            break;
        }
        default: break;  // music follows the sampled state, not the fires; the other kinds do not fire
    }
    (void)tl;
}

}  // namespace

void update_timeline(World& world, float dt, const TimelineHost& host) {
    if (host.sweep) host.sweep();
    for (Entity e : world.entities_with(&World::type_of<Timeline>())) {
        if (!usable(world, e)) continue;
        Timeline* tp = world.get<Timeline>(e);
        if (!tp) continue;
        if (!world.active_in_hierarchy(e)) {
            // A Timeline that is switched off shows nothing and plays no music; it starts them again when it is switched on.
            if (tp->rt.presented || tp->rt.musicTrack >= 0) release(world, e, tp->rt, host);
            continue;
        }
        Timeline& tl = *tp;
        TimelineRuntime& rt = tl.rt;
        if (!rt.seen) {
            rt.seen = true;
            if (tl.autoplay) tl.playing = true;
        }
        if (rt.stopRequested) {
            rt.stopRequested = false;
            release(world, e, rt, host);
        }
        // A new `path`, a replay of a timeline that ended, or the first look: read the document (the file may have changed on disk).
        const bool pathChanged = rt.tried && tl.path != rt.loadedPath;
        const bool replay = tl.playing && rt.finished && rt.tried;
        if (!rt.tried || pathChanged || replay) {
            if (rt.tried) release(world, e, rt, host);
            rt.tried = true;
            rt.loadedPath = tl.path;
            rt.doc.reset();
            rt.targets.clear();
            rt.lastRaw.clear();
            rt.finished = false;
            rt.started = false;
            tl.duration = 0.0f;
            if (pathChanged || replay) tl.time = 0.0f;
            if (tl.path.empty()) {
                tl.playing = false;
            } else {
                auto doc =
                    host.load ? Result<std::shared_ptr<const TimelineDoc>>(host.load(tl.path)) : load_timeline(tl.path);
                if (doc && !*doc)
                    doc = make_error("the document '" + tl.path + "' is not available", "Check the path.");
                if (!doc) {
                    warn_once(tl.path + "|" + std::to_string(fs::modified_time(tl.path)) + "|load",
                              std::format("entity '{}' Timeline: {}", world.id_of(e), describe(doc.error())));
                    tl.playing = false;
                    rt.finished = true;
                } else {
                    rt.doc = *doc;
                    tl.duration = float(rt.doc->duration);
                    tl.time = std::clamp(tl.time, 0.0f, tl.duration);
                    rt.clock = double(tl.time);
                    // A `time` set before the document was read (timeline.seek) is a seek the picture has not seen yet.
                    rt.lastTime = tl.time > 0.0f ? -1.0f : tl.time;
                }
            }
        }
        if (!rt.doc) continue;
        const TimelineDoc& doc = *rt.doc;
        const bool wasPlaying = tl.playing;

        // A `time` that is not what the system wrote last was assigned: jump there, fire nothing.
        bool seeked = false;
        if (tl.time != rt.lastTime) {
            seeked = true;
            rt.clock = std::isfinite(tl.time) ? std::clamp(double(tl.time), 0.0, doc.duration) : 0.0;
            rt.started = true;
            rt.musicSeeked = true;
            rt.lastRaw.assign(doc.tracks.size(), nullptr);
            if (rt.clock < doc.duration) rt.finished = false;
        }

        std::vector<TimelineFire> fires;
        bool ended = false;
        if (tl.playing && dt > 0.0f) {
            bool loop = tl.loop;
            if (loop && doc.duration < kTimelineMinLoop) {
                warn_once(doc.path + "|loop|" + std::to_string(doc.mtime),
                          std::format("entity '{}' Timeline {}: the timeline lasts {:.3f} s, less than {} s, so it "
                                      "plays once instead "
                                      "of looping (it would restart every step)",
                                      world.id_of(e), doc.path, doc.duration, kTimelineMinLoop));
                loop = false;
            }
            const double speed = std::clamp(double(tl.speed), 0.05, 20.0);
            TimelineStep step = step_timeline(doc, rt.clock, double(dt) * speed, loop, !rt.started);
            rt.started = true;
            rt.clock = step.time;
            fires = std::move(step.fires);
            ended = step.ended;
        }
        tl.time = float(rt.clock);
        rt.lastTime = tl.time;

        if (wasPlaying || seeked) {
            for (const TimelineFire& f : fires) apply_fire(world, e, tl, doc, f, host);
            const TimelineSample sample = sample_timeline(doc, rt.clock);
            write_properties(world, e, rt, doc, sample);
            if (wasPlaying) {
                // Music follows the sampled state: it starts when its item begins and stops when the item ends. While the clock does
                // not move (time.scale 0, a paused game) it is silenced, and it gets its volume back when the clock runs again.
                const bool silent = !(dt > 0.0f);
                const TimelineMusicState* m = sample.music.empty() ? nullptr : &sample.music.front();
                // After a jump of the clock the music starts as far into the file as the picture is into the item; a seek inside
                // the item that already plays starts it again there. An item that begins on its own starts at 0.
                const bool jumped = rt.musicSeeked;
                rt.musicSeeked = false;
                const bool changed = m && (rt.musicTrack != m->track || rt.musicItem != m->item);
                if (m && (changed || jumped)) {
                    const TimelineItem& item = doc.tracks[std::size_t(m->track)].items[std::size_t(m->item)];
                    const double offset = jumped ? std::max(0.0, rt.clock - item.at) : 0.0;
                    if (rt.musicTrack >= 0 && host.stop_music) host.stop_music(e);
                    const bool started =
                        !host.play_music || host.play_music(e, item.file, silent ? 0.0f : float(m->gain), offset);
                    if (!started) {
                        warn_once(doc.path + "|music|" + item.file,
                                  "Timeline " + doc.path + ": the music '" + item.file +
                                      "' could not start (is the file there?); it is tried again at every step");
                        rt.musicSeeked = true;  // the retry starts as far into the file as the picture is into the item
                    } else {
                        rt.musicTrack = m->track;
                        rt.musicItem = m->item;
                    }
                } else if (m) {
                    if (host.set_music_gain) host.set_music_gain(e, silent ? 0.0f : float(m->gain));
                } else if (rt.musicTrack >= 0) {
                    if (host.stop_music) host.stop_music(e);
                    rt.musicTrack = rt.musicItem = -1;
                }
                rt.musicMuted = silent && rt.musicTrack >= 0;
            }
            if (host.present && (!sample.cards.empty() || !sample.fades.empty() || rt.presented)) {
                host.present(e, sample);
                rt.presented = !sample.cards.empty() || !sample.fades.empty();
            }
        }
        if (!wasPlaying && rt.musicTrack >= 0 && !rt.musicMuted) {
            // `playing` was set to false (a pause): the music goes silent until it plays again.
            if (host.set_music_gain) host.set_music_gain(e, 0.0f);
            rt.musicMuted = true;
        }
        if (ended) {
            if (rt.musicTrack >= 0) {
                if (host.stop_music) host.stop_music(e);
                rt.musicTrack = rt.musicItem = -1;
                rt.musicMuted = false;
            }
            tl.playing = false;
            rt.finished = true;
            send(world, e, host, "timeline.ended", event_data(world, e, tl, rt.clock));
        }
    }
}

namespace {

Result<Timeline*> need_timeline(World& world, Entity e) {
    if (!usable(world, e))
        return make_error("the entity is gone (destroyed, or about to be)", "Pass an entity that is alive.");
    Timeline* tl = world.get<Timeline>(e);
    if (!tl)
        return make_error(std::format("'{}' has no Timeline component", world.id_of(e)),
                          "Add one (scene.add_component {\"entity\": ..., \"component\": \"Timeline\"}) or use "
                          "timeline.play with a `path`.");
    return tl;
}

// Reads the document of `tl` into its runtime state now, so the caller can seek and the duration is known.
Result<std::shared_ptr<const TimelineDoc>> prepare(Timeline& tl) {
    if (tl.path.empty())
        return make_error("the Timeline has no `path`",
                          "Set `path` to a *.timeline.json, e.g. \"assets/timelines/trailer.timeline.json\".");
    auto doc = load_timeline(tl.path);
    if (!doc) return doc.error();
    TimelineRuntime& rt = tl.rt;
    if (!rt.tried || rt.loadedPath != tl.path || rt.doc != *doc) {
        rt.tried = true;
        rt.loadedPath = tl.path;
        rt.doc = *doc;
        rt.targets.clear();
        rt.lastRaw.clear();
        tl.duration = float((*doc)->duration);
    }
    return *doc;
}

}  // namespace

Result<void> timeline_play(World& world, Entity e, double from, std::optional<bool> loop) {
    auto need = need_timeline(world, e);
    if (!need) return need.error();
    Timeline& tl = **need;
    if (!std::isfinite(from) || from < 0.0)
        return make_error("`from` must be a number of seconds from 0, got " + std::to_string(from),
                          "Example: \"from\": 5.");
    auto doc = prepare(tl);
    if (!doc) return doc.error();
    TimelineRuntime& rt = tl.rt;
    const bool wasOn = rt.musicTrack >= 0 || rt.presented;
    if (wasOn) rt.stopRequested = true;  // starting over: the next step removes what the last play left
    rt.seen = true;
    rt.finished = false;
    rt.started = false;
    rt.clock = std::min(from, (*doc)->duration);
    rt.musicSeeked = rt.clock > 0.0;  // a music item that is already running at `from` starts that far into the file
    tl.time = float(rt.clock);
    rt.lastTime = tl.time;
    if (loop) tl.loop = *loop;
    tl.playing = true;
    return {};
}

void timeline_stop(World& world, Entity e) {
    if (!usable(world, e)) return;
    Timeline* tl = world.get<Timeline>(e);
    if (!tl) return;
    tl->playing = false;
    tl->rt.seen = true;
    tl->rt.finished = true;
    tl->rt.stopRequested = true;
}

Result<void> timeline_seek(World& world, Entity e, double t) {
    auto need = need_timeline(world, e);
    if (!need) return need.error();
    Timeline& tl = **need;
    auto doc = prepare(tl);
    if (!doc) return doc.error();
    if (!std::isfinite(t) || t < 0.0)
        return make_error("`t` must be a number of seconds from 0, got " + std::to_string(t), "Example: \"t\": 12.5.");
    tl.rt.seen = true;
    tl.time = float(std::min(t, (*doc)->duration));
    if (tl.time == tl.rt.lastTime) tl.rt.lastTime = -1.0f;  // seeking to where it is still shows that picture
    return {};
}

}  // namespace fa
