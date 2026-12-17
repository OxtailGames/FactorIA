#include "fa/scene/moods.h"

#include <algorithm>
#include <cmath>

#include "fa/core/strings.h"

namespace fa {

namespace {

std::string lower(std::string_view s) {
    std::string out(s);
    for (char& c : out)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return out;
}

std::string where(std::string_view path, const std::string& pointer) {
    return std::string(path) + ": " + (pointer.empty() ? std::string("/") : pointer);
}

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

Mood make_mood(const char* name, std::initializer_list<std::pair<FaceChannel, float>> channels) {
    Mood m;
    m.name = name;
    for (auto& [c, w] : channels) m.channels[std::size_t(c)] = w;
    return m;
}

MoodsDoc build_builtins() {
    using C = FaceChannel;
    MoodsDoc d;
    d.moods.push_back(make_mood("neutral", {}));
    d.moods.push_back(make_mood("happy", {{C::smile, 0.8f},
                                          {C::squintL, 0.35f},
                                          {C::squintR, 0.35f},
                                          {C::browUpL, 0.1f},
                                          {C::browUpR, 0.1f},
                                          {C::browInnerUp, 0.1f}}));
    d.moods.push_back(make_mood("sad", {{C::frown, 0.7f},
                                        {C::browInnerUp, 0.8f},
                                        {C::browDown, 0.15f},
                                        {C::squintL, 0.15f},
                                        {C::squintR, 0.15f}}));
    d.moods.push_back(make_mood("angry", {{C::browDown, 0.9f},
                                          {C::frown, 0.4f},
                                          {C::squintL, 0.4f},
                                          {C::squintR, 0.4f},
                                          {C::sneer, 0.3f}}));
    d.moods.push_back(make_mood("surprised", {{C::browUpL, 0.9f},
                                              {C::browUpR, 0.9f},
                                              {C::browInnerUp, 0.7f},
                                              {C::jawOpen, 0.5f},
                                              {C::mouthRound, 0.3f}}));
    d.moods.push_back(make_mood("afraid", {{C::browInnerUp, 0.9f},
                                           {C::browUpL, 0.5f},
                                           {C::browUpR, 0.5f},
                                           {C::jawOpen, 0.25f},
                                           {C::mouthWide, 0.5f}}));
    d.moods.push_back(make_mood("disgusted", {{C::sneer, 0.9f},
                                              {C::browDown, 0.4f},
                                              {C::frown, 0.5f},
                                              {C::squintL, 0.4f},
                                              {C::squintR, 0.4f}}));
    d.moods.push_back(make_mood("thinking", {{C::browUpL, 0.55f},
                                             {C::browDown, 0.2f},
                                             {C::squintR, 0.35f},
                                             {C::mouthRound, 0.25f},
                                             {C::frown, 0.15f}}));
    return d;
}

double round_milli(double v) { return std::round(v * 1000.0) / 1000.0; }

}  // namespace

bool is_moods_json(const Json& json) {
    return json.is_object() && json.contains("format") && json["format"].is_string() &&
           json["format"].get<std::string>() == kMoodsFormat;
}

Result<MoodsDoc> parse_moods(const Json& json, std::string_view path) {
    const std::string schemaHint = "schemas/moods.schema.json describes the format.";
    if (!json.is_object())
        return make_error(where(path, "") + " a moods document is a JSON object",
                          "Write {\"format\": \"factoria.moods/1\", \"moods\": {\"smug\": {\"channels\": {\"smile\": 0.4}}}}; " +
                              schemaHint);
    static const std::vector<std::string> topKeys = {"format", "moods"};
    for (auto it = json.begin(); it != json.end(); ++it) {
        if (it.key() == "$schema") continue;
        if (std::find(topKeys.begin(), topKeys.end(), it.key()) == topKeys.end())
            return make_error(where(path, "/" + escape(it.key())) + " is not a key of a moods document",
                              did_you_mean(it.key(), topKeys));
    }
    if (!json.contains("format") || !json["format"].is_string())
        return make_error(where(path, "/format") + " is missing", "Add \"format\": \"factoria.moods/1\" to say what the file is.");
    if (json["format"].get<std::string>() != kMoodsFormat)
        return make_error(where(path, "/format") + " is '" + json["format"].get<std::string>() +
                              "', this engine reads 'factoria.moods/1'",
                          "Change the format if the layout is the same as " + schemaHint);
    if (!json.contains("moods") || !json["moods"].is_object())
        return make_error(where(path, "/moods") + " must be an object that maps a mood name to {channels: {...}}",
                          "Write \"moods\": {\"smug\": {\"channels\": {\"smile\": 0.4, \"browUpL\": 0.5}}}.");
    const Json& moods = json["moods"];
    if (moods.size() > kMaxMoods)
        return make_error(where(path, "/moods") + " has " + std::to_string(moods.size()) + " moods, at most " +
                              std::to_string(kMaxMoods) + " are read",
                          "Keep the moods a face really uses; split the rest into another document.");
    MoodsDoc doc;
    std::vector<std::string> seen;  // lowercase names
    static const std::vector<std::string> moodKeys = {"channels"};
    for (auto it = moods.begin(); it != moods.end(); ++it) {
        const std::string name = it.key();
        const std::string at = "/moods/" + escape(name);
        if (name.empty() || name.size() > kMaxMoodNameLength)
            return make_error(where(path, at) + " has a name of " + std::to_string(name.size()) + " characters",
                              "A mood name is 1 to 64 characters, such as \"smug\".");
        const std::string low = lower(name);
        if (std::find(seen.begin(), seen.end(), low) != seen.end())
            return make_error(where(path, at) + " repeats a mood name (names are not case-sensitive)",
                              "Rename or remove one of the two spellings of '" + name + "'.");
        seen.push_back(low);
        const Json& m = it.value();
        if (!m.is_object())
            return make_error(where(path, at) + " must be an object {channels: {channel: weight}}",
                              "Write {\"channels\": {\"smile\": 0.4}}.");
        for (auto k = m.begin(); k != m.end(); ++k)
            if (k.key() != "channels")
                return make_error(where(path, at + "/" + escape(k.key())) + " is not a key of a mood", did_you_mean(k.key(), moodKeys));
        Mood mood;
        mood.name = name;
        if (m.contains("channels")) {
            const Json& ch = m["channels"];
            if (!ch.is_object())
                return make_error(where(path, at + "/channels") + " must be an object that maps a channel name to a weight",
                                  "Write {\"smile\": 0.4, \"browUpL\": 0.5}.");
            for (auto c = ch.begin(); c != ch.end(); ++c) {
                const std::optional<FaceChannel> channel = parse_face_channel(c.key());
                const std::string cat = at + "/channels/" + escape(c.key());
                if (!channel)
                    return make_error(where(path, cat) + " is not a face channel", did_you_mean(c.key(), face_channel_names()));
                if (!c.value().is_number() || !std::isfinite(c.value().get<double>()) || c.value().get<double>() < -1.0 ||
                    c.value().get<double>() > 1.0)
                    return make_error(where(path, cat) + " must be a number from -1 to 1",
                                      "0 leaves the channel alone and 1 is its full shape (lookX and lookY go both ways).");
                mood.channels[std::size_t(*channel)] = float(c.value().get<double>());
            }
        }
        doc.moods.push_back(std::move(mood));
    }
    return doc;
}

Json write_moods(const MoodsDoc& doc) {
    Json out = Json::object();
    out["format"] = std::string(kMoodsFormat);
    Json moods = Json::object();
    for (const Mood& m : doc.moods) {
        Json channels = Json::object();
        for (int i = 0; i < kFaceChannelCount; ++i) {
            const float w = m.channels[std::size_t(i)];
            if (!std::isfinite(w)) continue;
            const double r = round_milli(std::clamp(double(w), -1.0, 1.0));
            if (r != 0.0) channels[std::string(face_channel_name(FaceChannel(i)))] = r;
        }
        Json entry = Json::object();
        entry["channels"] = std::move(channels);
        moods[m.name] = std::move(entry);
    }
    out["moods"] = std::move(moods);
    return out;
}

const MoodsDoc& builtin_moods() {
    static const MoodsDoc doc = build_builtins();
    return doc;
}

Result<const Mood*> mood_lookup(const MoodsDoc* doc, std::string_view name) {
    const std::string low = lower(name);
    if (doc)
        for (const Mood& m : doc->moods)
            if (lower(m.name) == low) return &m;
    for (const Mood& m : builtin_moods().moods)
        if (m.name == low) return &m;
    std::vector<std::string> names;
    for (const Mood& m : builtin_moods().moods) names.push_back(m.name);
    if (doc)
        for (const Mood& m : doc->moods)
            if (std::find(names.begin(), names.end(), m.name) == names.end()) names.push_back(m.name);
    return make_error("Unknown mood '" + std::string(name) + "'. " + did_you_mean(name, names),
                      "Use a built-in mood or define it in a *.moods.json document (Face.moods).");
}

}  // namespace fa
