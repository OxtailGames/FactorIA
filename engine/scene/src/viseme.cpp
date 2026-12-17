#include "fa/scene/viseme.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <initializer_list>
#include <limits>
#include <utility>

#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr std::array<std::string_view, kVisemeCount> kVisemeNames = {"sil", "PP", "FF", "TH", "DD", "kk", "CH", "SS",
                                                                     "nn",  "RR", "aa", "E",  "I",  "O",  "U"};
constexpr std::array<std::string_view, kVisemeCount> kVisemeMorphNames = {
    "viseme_sil", "viseme_pp", "viseme_ff", "viseme_th", "viseme_dd", "viseme_kk", "viseme_ch", "viseme_ss",
    "viseme_nn",  "viseme_rr", "viseme_aa", "viseme_e",  "viseme_i",  "viseme_o",  "viseme_u"};
constexpr std::array<std::string_view, kFaceChannelCount> kChannelNames = {
    "blinkL", "blinkR",  "squintL", "squintR", "browUpL",    "browUpR",   "browDown", "browInnerUp", "lookX",
    "lookY",  "jawOpen", "smile",   "frown",   "mouthRound", "mouthWide", "sneer",    "cheekPuff"};

std::string lower(std::string_view s) {
    std::string out(s);
    for (char& c : out)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return out;
}

// ----------------------------------------------------------------------------------------------- viseme -> channel weights --

struct VisemeRow {
    float jawOpen, mouthRound, mouthWide, smile, cheekPuff;
};
// In enum order. Rounded to what reads well on a generic face: jawOpen is the main carrier of a vowel, mouthRound of o/u/ch/rr,
// mouthWide + smile of ee/ih/ss, cheekPuff of the closed lips of pp.
constexpr std::array<VisemeRow, kVisemeCount> kRows = {{
    {0.00f, 0.00f, 0.00f, 0.00f, 0.00f},  // sil
    {0.00f, 0.00f, 0.00f, 0.00f, 0.20f},  // PP
    {0.12f, 0.00f, 0.15f, 0.10f, 0.00f},  // FF
    {0.20f, 0.00f, 0.10f, 0.00f, 0.00f},  // TH
    {0.25f, 0.00f, 0.15f, 0.00f, 0.00f},  // DD
    {0.30f, 0.00f, 0.00f, 0.00f, 0.00f},  // kk
    {0.15f, 0.55f, 0.00f, 0.00f, 0.00f},  // CH
    {0.10f, 0.00f, 0.40f, 0.20f, 0.00f},  // SS
    {0.15f, 0.00f, 0.10f, 0.00f, 0.00f},  // nn
    {0.20f, 0.40f, 0.00f, 0.00f, 0.00f},  // RR
    {0.80f, 0.00f, 0.10f, 0.00f, 0.00f},  // aa
    {0.40f, 0.00f, 0.50f, 0.30f, 0.00f},  // E
    {0.25f, 0.00f, 0.70f, 0.40f, 0.00f},  // I
    {0.50f, 0.80f, 0.00f, 0.00f, 0.00f},  // O
    {0.20f, 1.00f, 0.00f, 0.00f, 0.00f},  // U
}};

std::array<FaceWeights, kVisemeCount> build_channel_weights() {
    std::array<FaceWeights, kVisemeCount> out{};
    for (int i = 0; i < kVisemeCount; ++i) {
        out[std::size_t(i)].fill(0.0f);
        out[std::size_t(i)][std::size_t(FaceChannel::jawOpen)] = kRows[std::size_t(i)].jawOpen;
        out[std::size_t(i)][std::size_t(FaceChannel::mouthRound)] = kRows[std::size_t(i)].mouthRound;
        out[std::size_t(i)][std::size_t(FaceChannel::mouthWide)] = kRows[std::size_t(i)].mouthWide;
        out[std::size_t(i)][std::size_t(FaceChannel::smile)] = kRows[std::size_t(i)].smile;
        out[std::size_t(i)][std::size_t(FaceChannel::cheekPuff)] = kRows[std::size_t(i)].cheekPuff;
    }
    return out;
}

// -------------------------------------------------------------------------------------------------------- fallback chains --

struct Chain {
    Viseme v[4];  // Viseme::Count ends it
};
constexpr Viseme kEnd = Viseme::Count;
constexpr std::array<Chain, kVisemeCount> kChains = {{
    {{kEnd, kEnd, kEnd, kEnd}},                          // sil
    {{Viseme::sil, Viseme::nn, Viseme::DD, kEnd}},       // PP
    {{Viseme::TH, Viseme::SS, Viseme::DD, kEnd}},        // FF
    {{Viseme::DD, Viseme::SS, Viseme::nn, kEnd}},        // TH
    {{Viseme::nn, Viseme::TH, Viseme::kk, Viseme::SS}},  // DD
    {{Viseme::DD, Viseme::nn, Viseme::CH, Viseme::aa}},  // kk
    {{Viseme::SS, Viseme::DD, Viseme::kk, Viseme::nn}},  // CH
    {{Viseme::CH, Viseme::DD, Viseme::I, kEnd}},         // SS
    {{Viseme::DD, Viseme::kk, Viseme::TH, kEnd}},        // nn
    {{Viseme::O, Viseme::U, Viseme::DD, kEnd}},          // RR
    {{Viseme::E, Viseme::O, Viseme::I, kEnd}},           // aa
    {{Viseme::I, Viseme::aa, kEnd, kEnd}},               // E
    {{Viseme::E, Viseme::aa, kEnd, kEnd}},               // I
    {{Viseme::U, Viseme::aa, kEnd, kEnd}},               // O
    {{Viseme::O, Viseme::aa, kEnd, kEnd}},               // U
}};

// -------------------------------------------------------------------------------------------------------------- aliases --

enum class AliasKind : std::uint8_t { Viseme, Channel, ChannelNegative };
struct Alias {
    std::string name;  // lowercase
    AliasKind kind;
    int index;
};

void add(std::vector<Alias>& out, std::string_view name, AliasKind kind, int index) {
    out.push_back({lower(name), kind, index});
}
void add_channel(std::vector<Alias>& out, FaceChannel c, std::initializer_list<std::string_view> names,
                 AliasKind kind = AliasKind::Channel) {
    for (std::string_view n : names) add(out, n, kind, int(c));
}

std::vector<Alias> build_aliases() {
    std::vector<Alias> a;
    for (int i = 0; i < kVisemeCount; ++i) {
        add(a, kVisemeNames[std::size_t(i)], AliasKind::Viseme, i);       // "pp", "aa"
        add(a, kVisemeMorphNames[std::size_t(i)], AliasKind::Viseme, i);  // "viseme_pp" (the Oculus "viseme_PP" too)
    }
    // VRM expressions.
    add(a, "ih", AliasKind::Viseme, int(Viseme::I));
    add(a, "ou", AliasKind::Viseme, int(Viseme::U));
    add(a, "ee", AliasKind::Viseme, int(Viseme::E));
    add(a, "oh", AliasKind::Viseme, int(Viseme::O));
    for (int i = 0; i < kFaceChannelCount; ++i) add(a, kChannelNames[std::size_t(i)], AliasKind::Channel, i);
    using C = FaceChannel;
    add_channel(a, C::blinkL, {"blink_l", "blinkleft", "blink_left", "eyeblinkleft", "eye_blink_left", "blink"});
    add_channel(a, C::blinkR, {"blink_r", "blinkright", "blink_right", "eyeblinkright", "eye_blink_right", "blink"});
    add_channel(a, C::squintL, {"squint_l", "squintleft", "eyesquintleft", "eye_squint_left"});
    add_channel(a, C::squintR, {"squint_r", "squintright", "eyesquintright", "eye_squint_right"});
    add_channel(a, C::browUpL,
                {"browup_l", "browupleft", "browouterupleft", "brow_up_left", "browup", "brow_up", "browouterup"});
    add_channel(a, C::browUpR,
                {"browup_r", "browupright", "browouterupright", "brow_up_right", "browup", "brow_up", "browouterup"});
    add_channel(a, C::browDown,
                {"brow_down", "browdown_l", "browdown_r", "browdownleft", "browdownright", "brow_down_left",
                 "brow_down_right"});
    add_channel(a, C::browInnerUp, {"brow_inner_up"});
    add_channel(a, C::lookX, {"lookright", "look_right"});
    add_channel(a, C::lookX, {"lookleft", "look_left"}, AliasKind::ChannelNegative);
    add_channel(a, C::lookY, {"lookup", "look_up"});
    add_channel(a, C::lookY, {"lookdown", "look_down"}, AliasKind::ChannelNegative);
    add_channel(a, C::jawOpen, {"jaw_open"});
    add_channel(a, C::smile,
                {"mouthsmile", "mouthsmileleft", "mouthsmileright", "mouthsmile_l", "mouthsmile_r", "mouth_smile_left",
                 "mouth_smile_right"});
    add_channel(a, C::frown, {"mouthfrown", "mouthfrownleft", "mouthfrownright", "mouthfrown_l", "mouthfrown_r"});
    add_channel(a, C::mouthRound, {"mouth_round", "mouthfunnel", "mouthpucker"});
    add_channel(a, C::mouthWide, {"mouth_wide", "mouthstretchleft", "mouthstretchright"});
    add_channel(a, C::sneer, {"nosesneerleft", "nosesneerright"});
    add_channel(a, C::cheekPuff, {"cheek_puff"});
    std::sort(a.begin(), a.end(), [](const Alias& x, const Alias& y) {
        if (x.name != y.name) return x.name < y.name;
        if (x.kind != y.kind) return x.kind < y.kind;
        return x.index < y.index;
    });
    a.erase(std::unique(a.begin(), a.end(),
                        [](const Alias& x, const Alias& y) {
                            return x.name == y.name && x.kind == y.kind && x.index == y.index;
                        }),
            a.end());
    return a;
}

const std::vector<Alias>& face_alias_table() {
    static const std::vector<Alias> table = build_aliases();
    return table;
}

void push_unique(std::vector<int>& v, int i) {
    if (v.empty() || v.back() != i) v.push_back(i);
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------- visemes --

std::string_view viseme_name(Viseme v) {
    const int i = int(v);
    return i >= 0 && i < kVisemeCount ? kVisemeNames[std::size_t(i)] : std::string_view();
}

const std::vector<std::string>& viseme_names() {
    static const std::vector<std::string> names = [] {
        std::vector<std::string> n;
        for (std::string_view s : kVisemeNames) n.emplace_back(s);
        return n;
    }();
    return names;
}

std::optional<Viseme> parse_viseme(std::string_view name) {
    const std::string l = lower(name);
    for (int i = 0; i < kVisemeCount; ++i)
        if (lower(kVisemeNames[std::size_t(i)]) == l) return Viseme(i);
    return std::nullopt;
}

std::string_view viseme_morph_name(Viseme v) {
    const int i = int(v);
    return i >= 0 && i < kVisemeCount ? kVisemeMorphNames[std::size_t(i)] : std::string_view();
}

std::string_view face_channel_name(FaceChannel c) {
    const int i = int(c);
    return i >= 0 && i < kFaceChannelCount ? kChannelNames[std::size_t(i)] : std::string_view();
}

const std::vector<std::string>& face_channel_names() {
    static const std::vector<std::string> names = [] {
        std::vector<std::string> n;
        for (std::string_view s : kChannelNames) n.emplace_back(s);
        return n;
    }();
    return names;
}

std::optional<FaceChannel> parse_face_channel(std::string_view name) {
    const std::string l = lower(name);
    for (int i = 0; i < kFaceChannelCount; ++i)
        if (lower(kChannelNames[std::size_t(i)]) == l) return FaceChannel(i);
    return std::nullopt;
}

bool face_channel_is_mouth(FaceChannel c) {
    switch (c) {
        case FaceChannel::jawOpen:
        case FaceChannel::smile:
        case FaceChannel::frown:
        case FaceChannel::mouthRound:
        case FaceChannel::mouthWide:
        case FaceChannel::cheekPuff: return true;
        default: return false;
    }
}

const FaceWeights& viseme_channel_weights(Viseme v) {
    static const std::array<FaceWeights, kVisemeCount> table = build_channel_weights();
    const int i = int(v);
    return table[std::size_t(i >= 0 && i < kVisemeCount ? i : 0)];
}

VisemePuppet viseme_puppet_params(Viseme v) {
    const int i = int(v);
    const VisemeRow& r = kRows[std::size_t(i >= 0 && i < kVisemeCount ? i : 0)];
    VisemePuppet p;
    p.mouthOpen = r.jawOpen;
    p.mouthSmile = std::min(1.0f, r.smile + 0.25f * r.mouthWide);
    p.mouthRound = r.mouthRound;
    return p;
}

Viseme viseme_fallback(Viseme v, std::uint32_t presentMask) {
    const int i = int(v);
    if (i < 0 || i >= kVisemeCount) return Viseme::sil;
    if (presentMask & (1u << i)) return v;
    for (Viseme c : kChains[std::size_t(i)].v) {
        if (c == kEnd) break;
        if (presentMask & (1u << int(c))) return c;
    }
    return Viseme::sil;
}

Viseme viseme_dominant(const VisemeWeights& w) {
    int best = 0;
    float bestW = 0.0f;
    for (int i = 0; i < kVisemeCount; ++i)
        if (w[std::size_t(i)] > bestW) {
            bestW = w[std::size_t(i)];
            best = i;
        }
    return Viseme(best);
}

float viseme_activity(const VisemeWeights& w) {
    float sum = 0.0f;
    for (int i = 1; i < kVisemeCount; ++i) sum += std::max(0.0f, w[std::size_t(i)]);
    return std::min(1.0f, sum);
}

// ------------------------------------------------------------------------------------------------------------- aliases --

bool FaceMorphMap::has_visemes() const {
    for (const auto& v : viseme)
        if (!v.empty()) return true;
    return false;
}

bool FaceMorphMap::has_channels() const {
    for (const auto& v : channel)
        if (!v.empty()) return true;
    for (const auto& v : channelNegative)
        if (!v.empty()) return true;
    return false;
}

FaceMorphMap resolve_face_morphs(const std::vector<std::string>& targetNames) {
    FaceMorphMap out;
    const std::vector<Alias>& table = face_alias_table();
    for (std::size_t i = 0; i < targetNames.size(); ++i) {
        const std::string name = lower(targetNames[i]);
        auto it = std::lower_bound(table.begin(), table.end(), name,
                                   [](const Alias& a, const std::string& n) { return a.name < n; });
        for (; it != table.end() && it->name == name; ++it) {
            const int idx = int(i);
            switch (it->kind) {
                case AliasKind::Viseme: push_unique(out.viseme[std::size_t(it->index)], idx); break;
                case AliasKind::Channel: push_unique(out.channel[std::size_t(it->index)], idx); break;
                case AliasKind::ChannelNegative: push_unique(out.channelNegative[std::size_t(it->index)], idx); break;
            }
        }
    }
    return out;
}

// -------------------------------------------------------------------------------------------------------------- document --

namespace {

double round_ms(double v) { return std::round(v * 1000.0) / 1000.0; }

// A pointer token as the JSON pointer spec writes it (~ and / escaped).
std::string escape(const std::string& key) {
    std::string out;
    for (char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

std::string where(std::string_view path, const std::string& pointer) {
    return std::string(path) + ": " + (pointer.empty() ? std::string("/") : pointer);
}

std::string join_names(const std::vector<std::string>& names) {
    std::string out;
    for (const std::string& n : names) out += (out.empty() ? "" : ", ") + n;
    return out;
}

bool number_of(const Json& j, double& out) {
    if (!j.is_number()) return false;
    out = j.get<double>();
    return std::isfinite(out);
}

}  // namespace

bool is_visemes_json(const Json& json) {
    return json.is_object() && json.contains("format") && json["format"].is_string() &&
           json["format"].get<std::string>() == kVisemesFormat;
}

Result<VisemeTrack> parse_visemes(const Json& json, std::string_view path) {
    const std::string schemaHint = "schemas/visemes.schema.json describes the format.";
    if (!json.is_object())
        return make_error(
            where(path, "") + " a visemes document is a JSON object",
            "Write {\"format\": \"factoria.visemes/1\", \"seconds\": 2.5, \"cues\": [{\"t\": 0, \"viseme\": "
            "\"sil\"}]}; " +
                schemaHint);
    static const std::vector<std::string> topKeys = {"format", "audio", "seconds", "language", "cues"};
    for (auto it = json.begin(); it != json.end(); ++it) {
        if (it.key() == "$schema") continue;
        if (std::find(topKeys.begin(), topKeys.end(), it.key()) == topKeys.end())
            return make_error(where(path, "/" + escape(it.key())) + " is not a key of a visemes document",
                              did_you_mean(it.key(), topKeys));
    }
    if (!json.contains("format") || !json["format"].is_string())
        return make_error(where(path, "/format") + " is missing",
                          "Add \"format\": \"factoria.visemes/1\" to say what the file is.");
    if (json["format"].get<std::string>() != kVisemesFormat)
        return make_error(where(path, "/format") + " is '" + json["format"].get<std::string>() +
                              "', this engine reads 'factoria.visemes/1'",
                          "Regenerate the file with `audio.visemes`, or change the format if the layout is the same.");

    VisemeTrack track;
    if (json.contains("audio")) {
        if (!json["audio"].is_string())
            return make_error(where(path, "/audio") + " must be a string (the project path of the voice clip)",
                              "Use text such as \"assets/audio/hello.wav\", or leave the key out.");
        track.audio = json["audio"].get<std::string>();
    }
    if (json.contains("language")) {
        if (!json["language"].is_string() || json["language"].get<std::string>().size() > 32)
            return make_error(where(path, "/language") + " must be a language code of at most 32 characters",
                              "Use \"en\", \"es\" or another code, or leave the key out.");
        track.language = json["language"].get<std::string>();
    }
    if (!json.contains("seconds"))
        return make_error(
            where(path, "/seconds") + " is missing",
            "Add the length of the audio in seconds, for example \"seconds\": 2.5; every cue time is within it.");
    if (!number_of(json["seconds"], track.seconds) || track.seconds < 0.0 || track.seconds > kMaxVisemeSeconds)
        return make_error(where(path, "/seconds") + " must be a number from 0 to 86400 (24 hours)",
                          "It is the length of the voice clip in seconds.");
    if (!json.contains("cues") || !json["cues"].is_array())
        return make_error(where(path, "/cues") + " must be an array of {t, viseme, weight?}",
                          "Write \"cues\": [{\"t\": 0, \"viseme\": \"sil\"}, {\"t\": 0.12, \"viseme\": \"aa\"}]; an "
                          "empty array is a silent clip.");
    const Json& cues = json["cues"];
    if (cues.size() > kMaxVisemeCues)
        return make_error(where(path, "/cues") + " has " + std::to_string(cues.size()) + " cues, at most " +
                              std::to_string(kMaxVisemeCues) + " are read",
                          "Split a very long recording into several clips, one document each.");
    track.cues.reserve(cues.size());
    static const std::vector<std::string> cueKeys = {"t", "viseme", "weight"};
    double prev = -1.0;
    for (std::size_t i = 0; i < cues.size(); ++i) {
        const Json& c = cues[i];
        const std::string at = "/cues/" + std::to_string(i);
        if (!c.is_object())
            return make_error(where(path, at) + " must be an object {t, viseme, weight?}",
                              "Write {\"t\": 0.12, \"viseme\": \"aa\"}.");
        for (auto it = c.begin(); it != c.end(); ++it)
            if (std::find(cueKeys.begin(), cueKeys.end(), it.key()) == cueKeys.end())
                return make_error(where(path, at + "/" + escape(it.key())) + " is not a key of a cue",
                                  did_you_mean(it.key(), cueKeys));
        VisemeCue cue;
        if (!c.contains("t"))
            return make_error(where(path, at + "/t") + " is missing",
                              "Every cue needs its time in seconds, for example \"t\": 0.12.");
        if (!number_of(c["t"], cue.t) || cue.t < 0.0)
            return make_error(where(path, at + "/t") + " must be a finite number of seconds, 0 or more",
                              "A negative time, NaN or infinity is not a moment of the audio.");
        if (cue.t > track.seconds + kVisemeMinGap)
            return make_error(where(path, at + "/t") + " is " + std::to_string(cue.t) +
                                  ", after the end of the audio (`seconds` is " + std::to_string(track.seconds) + ")",
                              "Move the cue inside the clip or raise `seconds`.");
        if (i > 0 && cue.t - prev < kVisemeMinGap - 1e-9)
            return make_error(where(path, at + "/t") + " is " + std::to_string(cue.t) +
                                  ", not at least 1 ms after the cue before (" + std::to_string(prev) + ")",
                              "Cues go in ascending order of `t`, one millisecond or more apart: sort them and drop "
                              "one of two that coincide.");
        prev = cue.t;
        if (!c.contains("viseme") || !c["viseme"].is_string())
            return make_error(where(path, at + "/viseme") + " is missing or not a string",
                              "Name a viseme: " + join_names(viseme_names()) + ".");
        const std::string vname = c["viseme"].get<std::string>();
        const std::optional<Viseme> v = parse_viseme(vname);
        if (!v)
            return make_error(where(path, at + "/viseme") + " '" + vname + "' is not a viseme",
                              did_you_mean(vname, viseme_names(), std::size_t(kVisemeCount)));
        cue.viseme = *v;
        if (c.contains("weight")) {
            double w = 0.0;
            if (!number_of(c["weight"], w) || w < 0.0 || w > 1.0)
                return make_error(where(path, at + "/weight") + " must be a number from 0 to 1",
                                  "1 (the default) is the full shape, 0.5 a half-open mouth; leave the key out for 1.");
            cue.weight = float(w);
        }
        track.cues.push_back(cue);
    }
    return track;
}

Json write_visemes(const VisemeTrack& track) {
    Json out = Json::object();
    out["format"] = std::string(kVisemesFormat);
    if (!track.audio.empty()) out["audio"] = track.audio;
    out["seconds"] = 0.0;  // set below, once the cues are known (the key keeps its place)
    if (!track.language.empty() && track.language.size() <= 32) out["language"] = track.language;
    Json cues = Json::array();
    double prev = -1.0;
    for (const VisemeCue& c : track.cues) {
        if (cues.size() >= kMaxVisemeCues) break;
        if (!std::isfinite(c.t) || c.t < 0.0 || c.t > kMaxVisemeSeconds || int(c.viseme) < 0 ||
            int(c.viseme) >= kVisemeCount)
            continue;
        const double t = round_ms(c.t);
        if (!cues.empty() && t - prev < kVisemeMinGap - 1e-9)
            continue;  // out of order, or the same millisecond as the cue before
        prev = t;
        Json j = Json::object();
        j["t"] = t;
        j["viseme"] = std::string(viseme_name(c.viseme));
        const double w = std::isfinite(c.weight) ? round_ms(std::clamp(double(c.weight), 0.0, 1.0)) : 1.0;
        if (w != 1.0) j["weight"] = w;
        cues.push_back(std::move(j));
    }
    // The length covers the last cue (parse_visemes refuses a cue after the end).
    double seconds = round_ms(std::isfinite(track.seconds) ? std::clamp(track.seconds, 0.0, kMaxVisemeSeconds) : 0.0);
    if (!cues.empty()) seconds = std::max(seconds, prev);
    out["seconds"] = seconds;
    out["cues"] = std::move(cues);
    return out;
}

void sample_visemes(const VisemeTrack& track, double t, VisemeWeights& out) {
    out.fill(0.0f);
    if (!std::isfinite(t)) t = 0.0;
    const long n = long(track.cues.size());
    const double half = kVisemeBlendSeconds * 0.5;
    const double endT =
        std::max(std::isfinite(track.seconds) ? track.seconds : 0.0, n > 0 ? track.cues.back().t + kVisemeMinGap : 0.0);
    // Time of the virtual boundaries 0..n: the cues' own times, then the end of the clip (the mouth rests there).
    auto time_of = [&](long j) { return j >= n ? endT : track.cues[std::size_t(j)].t; };
    // Ramp j (-1..n+1): 1 before cue j is in, 0 after; smoothstep across kVisemeBlendSeconds centred on its time. The weight of
    // cue j is ramp(j) - ramp(j + 1): the weights of all cues telescope to at most 1.
    auto ramp = [&](long j) {
        if (j < 0) return 1.0;
        if (j > n) return 0.0;
        double x = (t - (time_of(j) - half)) / kVisemeBlendSeconds;
        x = std::clamp(x, 0.0, 1.0);
        return x * x * (3.0 - 2.0 * x);
    };
    // First boundary k in 0..n whose ramp has not finished (time + half > t), and first whose ramp has not started (time - half >= t).
    long lo = 0, hi = n + 1;
    while (lo < hi) {
        const long mid = lo + (hi - lo) / 2;
        if (time_of(mid) + half > t)
            hi = mid;
        else
            lo = mid + 1;
    }
    const long first = lo - 1;  // the cue still fading out of the mix (-1 = the silence before the first cue)
    lo = 0;
    hi = n + 1;
    while (lo < hi) {
        const long mid = lo + (hi - lo) / 2;
        if (time_of(mid) - half >= t)
            hi = mid;
        else
            lo = mid + 1;
    }
    const long last = lo - 1;  // the newest cue that has started to fade in (n = the silence at the end)

    std::array<double, kVisemeCount> acc{};
    for (long j = std::max(first, -1L); j <= last && j <= n; ++j) {
        const double w = ramp(j) - ramp(j + 1);
        if (w <= 0.0) continue;
        if (j >= 0 && j < n)
            acc[std::size_t(track.cues[std::size_t(j)].viseme)] += w * double(track.cues[std::size_t(j)].weight);
        else
            acc[std::size_t(Viseme::sil)] += w;
    }
    // At most three visemes: keep the three heaviest (the lowest viseme wins a tie) and give them the whole weight.
    int live = 0;
    double total = 0.0;
    for (double a : acc) {
        if (a > 0.0) ++live;
        total += a;
    }
    if (live > 3) {
        std::array<int, kVisemeCount> order{};
        for (int i = 0; i < kVisemeCount; ++i) order[std::size_t(i)] = i;
        std::stable_sort(order.begin(), order.end(),
                         [&](int a, int b) { return acc[std::size_t(a)] > acc[std::size_t(b)]; });
        double kept = 0.0;
        for (int k = 0; k < 3; ++k) kept += acc[std::size_t(order[std::size_t(k)])];
        const double scale = kept > 0.0 ? total / kept : 0.0;
        for (int k = 3; k < kVisemeCount; ++k) acc[std::size_t(order[std::size_t(k)])] = 0.0;
        for (int k = 0; k < 3; ++k) acc[std::size_t(order[std::size_t(k)])] *= scale;
    }
    float sum = 0.0f;
    for (int i = 0; i < kVisemeCount; ++i) {
        out[std::size_t(i)] = float(std::clamp(acc[std::size_t(i)], 0.0, 1.0));
        sum += out[std::size_t(i)];
    }
    if (sum > 1.0f)
        for (float& w : out) w /= sum;
}

}  // namespace fa
