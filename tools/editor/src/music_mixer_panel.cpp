// The Arrangement and Mixer tabs of the Music panel (music_panel.h): the sections of the song with their repeats, what
// each track plays in them, the layers the intensity fades, the strips of the mixer and what is heard now. Every change
// is one music.edit op made by MusicModel, so it is one undo step and the Console and an AI make the same edit.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>

#include "fa/audio/song_instruments.h"

#include "editor_strings.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/layout.h"
#include "music_panel.h"
#include "music_panel_parts.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr double kMeterEvery = 0.1;         // seconds between two readings
constexpr std::size_t kMeterWindow = 4410;  // frames of a reading (a tenth of a second)
constexpr std::size_t kMeterStride = 4;

std::string entries_text(const SongSection& s, const std::string& track) {
    for (const SongSectionTrack& t : s.play) {
        if (t.track != track) continue;
        std::string out;
        for (const SongPlayEntry& e : t.entries) {
            if (!out.empty()) out += ' ';
            out += e.pattern.empty() ? "rest" : e.pattern;
            if (e.repeat > 1) out += "*" + std::to_string(e.repeat);
        }
        return out;
    }
    return "";
}

std::vector<std::string> section_names(const SongDoc& doc) {
    std::vector<std::string> out;
    for (const SongSection& s : doc.sections) out.push_back(s.name);
    return out;
}

std::vector<std::string> track_names(const SongDoc& doc) {
    std::vector<std::string> out;
    for (const SongTrack& t : doc.tracks) out.push_back(t.name);
    return out;
}

// The value at a.b.c of the song file, or null.
// (Pointers, not strings: GCC takes a returned reference beside a temporary argument for a dangling one.)
const Json& json_at(const Json& root, const char* a, const char* b = nullptr, const char* c = nullptr) {
    static const Json none;
    if (!root.is_object() || !root.contains(a)) return none;
    const Json& x = root.at(a);
    if (!b) return x;
    if (!x.is_object() || !x.contains(b)) return none;
    if (!c) return x.at(b);
    return x.at(b).is_object() && x.at(b).contains(c) ? x.at(b).at(c) : none;
}

double round2(double v) { return std::round(v * 100.0) / 100.0; }
double round1(double v) { return std::round(v * 10.0) / 10.0; }

toolui::NumberFieldProps number_props(Text name, double lo, double hi, double step, int decimals, bool enabled) {
    toolui::NumberFieldProps props;
    props.name = std::move(name);
    props.min = lo;
    props.max = hi;
    props.step = step;
    props.decimals = decimals;
    props.enabled = enabled;
    props.layout.width = 64.0f;
    return props;
}

toolui::ButtonProps plain(Text name, bool enabled, Text tooltip = {}) {
    toolui::ButtonProps props;
    props.name = std::move(name);
    props.tooltip = std::move(tooltip);
    props.enabled = enabled;
    props.reason = "editor.music.stopFirst"_k;
    return props;
}

// Off while the game runs, or because there is no further to go that way.
toolui::ButtonProps limited(Text name, bool edit, bool possible, Text limit) {
    toolui::ButtonProps props = plain(std::move(name), true);
    parts::off_when(props, edit, possible, std::move(limit));
    return props;
}

}  // namespace

void MusicPanel::later(const MusicHost& host, std::function<MusicEditOutcome()> edit) {
    then([this, &host, edit = std::move(edit)] { report(host, edit()); });
}

void MusicPanel::then(std::function<void()> act) {
    // One build can ask for two things: a tap on a button also takes the focus from a text, which keeps it.
    if (!act_) {
        act_ = std::move(act);
        return;
    }
    act_ = [first = std::move(act_), second = std::move(act)] {
        first();
        second();
    };
}

void MusicPanel::keep_typed(const MusicHost& host) {
    if (!typed_) return;
    const Typed typed = std::move(*typed_);
    typed_.reset();
    MusicModel* model = host.model;
    if (!host.canEdit || !model || !model->doc()) return;
    for (const SongSection& s : model->doc()->sections) {
        if (s.name != typed.section || entries_text(s, typed.track) == typed.value) continue;
        const bool empty = typed.value.find_first_not_of(" \t") == std::string::npos;
        const Json change = Json::object({{"op", "arrange"},
                                          {"section", typed.section},
                                          {"track", typed.track},
                                          {"entries", empty ? Json() : Json(typed.value)}});
        // The text goes first: a button of this same build may move or remove its section.
        std::function<void()> asked = std::move(act_);
        act_ = nullptr;
        later(host, [model, change, label = "Arrange " + typed.track + " in " + typed.section] {
            return model->edit(label, Json::array({change}));
        });
        if (asked) then(std::move(asked));
    }
}

// ---- Arrangement -----------------------------------------------------------------------------------------------------

// The song on the timeline: a track for each of its tracks, a clip for each time a pattern plays, a marker where each
// section starts. Read again only when the song changes.
void MusicPanel::sync_timeline(const MusicModel& m) {
    if (timelineDoc_ == m.doc_revision()) return;
    timelineDoc_ = m.doc_revision();
    timelineSection_ = -1;
    timelineSelection_.clear();
    timeline_.tracks.clear();
    timeline_.markers.clear();
    timeline_.seconds = 0.0;
    const SongDoc& doc = *m.doc();
    for (const SongTrack& t : doc.tracks) timeline_.tracks.push_back({t.name, t.name, {}});
    const SongTimeline* song = m.timeline();
    if (song) {
        timeline_.seconds = doc.ticks_to_seconds(song->totalTicks);
        const std::int64_t bar = doc.meter.barTicks();
        std::size_t clips = 0;
        for (std::size_t si = 0; si < song->spans.size(); ++si) {
            const SongSpan& span = song->spans[si];
            if (span.section < 0 || static_cast<std::size_t>(span.section) >= doc.sections.size()) continue;
            const SongSection& section = doc.sections[static_cast<std::size_t>(span.section)];
            if (span.pass == 0 && timeline_.markers.size() < toolui::kMaxTimelineMarkers)
                timeline_.markers.push_back({section.name, doc.ticks_to_seconds(span.startTick)});
            const std::int64_t length = span.endTick - span.startTick;
            for (const SongSectionTrack& st : section.play) {
                if (std::find(section.mute.begin(), section.mute.end(), st.track) != section.mute.end()) continue;
                const int ti = doc.track_index(st.track);
                if (ti < 0 || static_cast<std::size_t>(ti) >= timeline_.tracks.size()) continue;
                const SongTrack& track = doc.tracks[static_cast<std::size_t>(ti)];
                std::int64_t offset = 0;
                int count = 0;
                // The list again and again until the section is full, as the song is read.
                while (offset < length && clips < toolui::kMaxTimelineClips) {
                    const std::int64_t before = offset;
                    for (const SongPlayEntry& e : st.entries) {
                        for (int r = 0; r < e.repeat && offset < length && clips < toolui::kMaxTimelineClips; ++r) {
                            if (e.pattern.empty()) {
                                offset += bar;
                                continue;
                            }
                            const SongPattern* pattern = track.find_pattern(e.pattern);
                            if (!pattern) continue;
                            toolui::TimelineClip clip;
                            clip.key = std::to_string(si) + ":" + std::to_string(ti) + ":" + std::to_string(count++);
                            clip.name = e.pattern;
                            clip.start = doc.ticks_to_seconds(span.startTick + offset);
                            clip.length = doc.ticks_to_seconds(std::min(pattern->lengthTicks, length - offset));
                            clip.movable = clip.trimmable = false;
                            timeline_.tracks[static_cast<std::size_t>(ti)].clips.push_back(std::move(clip));
                            offset += pattern->lengthTicks;
                            ++clips;
                        }
                    }
                    if (offset == before) break;
                }
            }
        }
    }
    timeline_.changed();
}

void MusicPanel::declare_arrangement(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    const SongDoc& doc = *m.doc();
    section_ = std::clamp(section_, 0, std::max(0, static_cast<int>(doc.sections.size()) - 1));
    sync_timeline(m);

    // The section that is selected shows as its clips selected.
    if (timelineSection_ != section_) {
        timelineSection_ = section_;
        timelineSelection_.clear();
        const SongTimeline* song = m.timeline();
        for (const auto& track : timeline_.tracks)
            for (const toolui::TimelineClip& clip : track.clips) {
                const std::size_t span = static_cast<std::size_t>(std::atoi(clip.key.c_str()));
                if (song && span < song->spans.size() && song->spans[span].section == section_)
                    timelineSelection_.keys.insert(clip.key);
            }
    }
    toolui::TimelineViewProps view;
    view.name = "editor.music.timeline"_k;
    view.model = &timeline_;
    view.selection = &timelineSelection_;
    if (host.preview && host.preview->playing()) view.playhead = host.preview->position_seconds();
    view.snap = false;
    view.names = 110.0f;
    view.placeholder = "editor.music.noTracks"_k;
    view.tooltip = "editor.music.timelineTip"_k;
    view.layout.height = toolui::kTimelineRuler +
                         static_cast<float>(toolui::kTimelineRow) *
                             static_cast<float>(std::clamp<std::size_t>(timeline_.tracks.size(), 1, 6)) +
                         8.0f;
    view.layout.shrink = 0.0f;
    node("mus:timeline", ui.child_id("timeline"));
    const toolui::TimelineViewResult seen = toolui::timeline_view(ui, "timeline", view);
    const auto section_of_span = [&](std::size_t span) {
        const SongTimeline* song = m.timeline();
        return song && span < song->spans.size() ? song->spans[span].section : -1;
    };
    if (seen.seek) {
        const SongTimeline* song = m.timeline();
        for (std::size_t i = 0; song && i < song->spans.size(); ++i)
            if (*seen.seek >= doc.ticks_to_seconds(song->spans[i].startTick) &&
                *seen.seek < doc.ticks_to_seconds(song->spans[i].endTick))
                section_ = song->spans[i].section;
    }
    if (seen.changed && !timelineSelection_.cursor.empty()) {
        const int section = section_of_span(static_cast<std::size_t>(std::atoi(timelineSelection_.cursor.c_str())));
        if (section >= 0) section_ = section;
        timelineSection_ = -1;
    }
    if (seen.activated) {
        const int section = section_of_span(static_cast<std::size_t>(std::atoi(seen.activated->c_str())));
        if (section >= 0) {
            section_ = section;
            play(host, section_, loop_);
        }
    }
    if (seen.playPause) toggle_play(host);
    if (timelineSection_ != section_) ui.invalidate();

    declare_sections(ui, host);
    declare_layers(ui, host);
}

void MusicPanel::declare_sections(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    MusicModel* model = &m;
    const SongDoc& doc = *m.doc();
    const bool edit = host.canEdit;
    parts::note(ui, "sections-help", "editor.music.sectionsHelp"_k, false, true);
    const std::vector<std::string> kinds = {"section", "intro", "loop", "outro"};
    for (std::size_t i = 0; i < doc.sections.size(); ++i) {
        const SongSection& s = doc.sections[i];
        const std::string name = s.name;
        const auto set = [&](Json fields, std::string label) {
            later(host, [model, name, fields = std::move(fields), label = std::move(label)] {
                return label.empty() ? model->set_section(name, fields) : model->set_section(name, fields, label);
            });
        };
        const auto op = [&](Json change, std::string label) {
            later(host, [model, change = std::move(change), label = std::move(label)] {
                return model->edit(label, Json::array({change}));
            });
        };
        ui.row("sec." + std::to_string(i), parts::wrapping_row());
        if (toggle(ui, "name", "mus:sec:" + name, literal_text(name), static_cast<int>(i) == section_,
                   "editor.music.sectionTip"_k, true))
            section_ = static_cast<int>(i);
        std::string kind = s.kind;
        if (choose(ui, "kind", "mus:sec_kind:" + name, "editor.music.kind"_k, kinds, kind, 84.0f,
                   "editor.music.kindTip"_k, edit))
            set(Json::object({{"kind", kind}}), "");
        parts::note(ui, "repeat-label", "editor.music.repeat"_k);
        const auto repeat = [&](int to) {
            set(Json::object({{"repeat", to}}), "Repeat " + name + " " + std::to_string(to) + "x");
        };
        if (button(ui, "less", ("mus:repeat_minus:" + name).c_str(),
                   limited(literal_text("-"), edit, s.repeat > 1, "editor.music.oneRepeat"_k)))
            repeat(s.repeat - 1);
        node("mus:repeat_value:" + name, ui.child_id("repeat"));
        parts::note(ui, "repeat", literal_text(std::to_string(s.repeat)));
        if (button(ui, "more", ("mus:repeat_plus:" + name).c_str(),
                   limited(literal_text("+"), edit, s.repeat < 64, "editor.music.maxRepeat"_k)))
            repeat(s.repeat + 1);
        parts::note(ui, "bars", Text("editor.music.bars"_k, Json{{"n", s.bars}}));
        if (button(ui, "up", ("mus:sec_up:" + name).c_str(),
                   limited("editor.music.up"_k, edit, i > 0, "editor.music.firstSection"_k)))
            op(Json::object({{"op", "move_section"}, {"section", name}, {"index", static_cast<int>(i)}}),
               "Move section " + name);
        if (button(ui, "down", ("mus:sec_down:" + name).c_str(),
                   limited("editor.music.down"_k, edit, i + 1 < doc.sections.size(), "editor.music.lastSection"_k)))
            op(Json::object({{"op", "move_section"}, {"section", name}, {"index", static_cast<int>(i) + 2}}),
               "Move section " + name);
        if (button(ui, "remove", ("mus:sec_remove:" + name).c_str(),
                   limited("editor.music.remove"_k, edit, doc.sections.size() > 1, "editor.music.oneSection"_k)))
            op(Json::object({{"op", "remove_section"}, {"section", name}}), "Remove section " + name);
        if (button(ui, "play", ("mus:sec_play:" + name).c_str(), plain("editor.music.play"_k, true))) {
            section_ = static_cast<int>(i);
            play(host, section_, loop_);
        }
        ui.close();
    }

    const std::vector<std::string> tracks = track_names(doc);
    ui.row("new-section", parts::wrapping_row());
    text(ui, "name", "mus:new_section_name", "editor.music.newSection"_k, newSection_, 110.0f,
         "editor.music.newSection"_k, edit);
    if (button(ui, "add", "mus:add_section", plain("editor.music.addSection"_k, edit))) {
        Json op = Json::object({{"op", "add_section"}, {"section", newSection_}});
        // The new section plays what the selected one does, so it makes sound from the start.
        if (section_ >= 0 && static_cast<std::size_t>(section_) < doc.sections.size()) {
            Json playing = Json::object();
            for (const std::string& t : tracks) {
                const std::string entries = entries_text(doc.sections[static_cast<std::size_t>(section_)], t);
                if (!entries.empty()) playing[t] = entries;
            }
            op["play"] = playing;
        }
        then([this, &host, model, op] {
            const MusicEditOutcome out = model->edit("Add section " + newSection_, Json::array({op}));
            report(host, out);
            if (out.ok && model->doc()) newSection_ = model->free_name("section", section_names(*model->doc()));
        });
    }
    ui.close();

    // What each track plays in the selected section.
    if (doc.sections.empty()) return;
    const SongSection& sel = doc.sections[static_cast<std::size_t>(section_)];
    const std::string section = sel.name;
    toolui::heading(ui, "plays-title", {.text = Text("editor.music.plays"_k, Json{{"name", section}})});
    parts::note(ui, "plays-help", "editor.music.playsHelp"_k, false, true);
    for (std::size_t i = 0; i < tracks.size(); ++i) {
        const std::string& t = tracks[i];
        ui.row("plays." + std::to_string(i), parts::wrapping_row());
        parts::note(ui, "track", literal_text(t));
        // The field shows the file's entries until it is typed in, and the song is edited only when the text is kept
        // (Enter, or the keyboard leaving), so Escape takes it back and typing adds no undo steps.
        std::string entries = entries_text(sel, t);
        const std::string field = ui.child_id("entries");
        const toolui::TextFieldResult typing = text(ui, "entries", "mus:entries:" + section + ":" + t, literal_text(t),
                                                    entries, 260.0f, "editor.music.playsHelp"_k, edit);
        if (typed_ && typed_->track == t) typedSeen_ = true;
        if (typing.changed && !typing.cancelled) {
            if (!typed_ || typed_->track != t) typed_ = Typed{section, t, {}};
            typed_->value = typing.value;
            typedSeen_ = true;
        }
        if (typed_ && typed_->track == t) {
            if (typing.committed) keep_typed(host);
            if (typing.cancelled || ui.focus() != field) typed_.reset();
        }
        bool muted = std::find(sel.mute.begin(), sel.mute.end(), t) != sel.mute.end();
        if (check(ui, "muted", "mus:smute:" + section + ":" + t, "editor.music.muted"_k, muted,
                  "editor.music.mutedTip"_k, edit)) {
            const Json change =
                Json::object({{"op", "mute"}, {"section", section}, {"tracks", Json::array({t})}, {"muted", muted}});
            later(host, [model, change, label = std::string(muted ? "Mute " : "Unmute ") + t + " in " + section] {
                return model->edit(label, Json::array({change}));
            });
        }
        ui.close();
    }
}

void MusicPanel::declare_layers(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    MusicModel* model = &m;
    const SongDoc& doc = *m.doc();
    const bool edit = host.canEdit;
    const std::vector<std::string> tracks = track_names(doc);
    toolui::heading(ui, "layers-title", {.text = "editor.music.layers"_k});
    parts::note(ui, "layers-help", "editor.music.layersHelp"_k, false, true);
    const std::vector<SongLayer> shown = song_layers(doc);
    const auto set = [&](Json layers) {
        later(host, [model, layers = std::move(layers)] { return model->set_layers(layers); });
    };
    for (std::size_t i = 0; i < shown.size(); ++i) {
        const SongLayer& l = shown[i];
        const bool written =
            std::any_of(doc.layers.begin(), doc.layers.end(), [&](const SongLayer& w) { return w.name == l.name; });
        ui.row("layer." + std::to_string(i), parts::wrapping_row());
        parts::note(ui, "name", literal_text(l.name));
        parts::note(ui, "from", "editor.music.from"_k);
        toolui::NumberFieldProps props = number_props("editor.music.from"_k, 0.0, 1.0, 0.01, 2, edit && written);
        props.tooltip = written ? Text("editor.music.fromTip"_k) : Text("editor.music.restTip"_k);
        if (!written) props.reason = "editor.music.restTip"_k;
        double intensity = l.intensity;
        if (number(ui, "intensity", "mus:layer_intensity:" + l.name, props, intensity)) {
            Json names = Json::array();
            for (const std::string& t : l.tracks) names.push_back(t);
            set(Json::object({{l.name, Json::object({{"tracks", names}, {"intensity", round2(intensity)}})}}));
        }
        for (std::size_t k = 0; k < tracks.size(); ++k) {
            const std::string& t = tracks[k];
            bool in = std::find(l.tracks.begin(), l.tracks.end(), t) != l.tracks.end();
            if (!check(ui, "track." + std::to_string(k), "mus:layer_track:" + l.name + ":" + t, literal_text(t), in,
                       written ? Text() : Text("editor.music.restTip"_k), edit && written))
                continue;
            Json names = Json::array();
            for (const std::string& x : l.tracks)
                if (x != t) names.push_back(x);
            if (in) names.push_back(t);
            if (names.empty()) {
                if (host.notify) host.notify("editor.music_mixer.say.aLayerNeedsAtLeast"_k, 1);
                continue;
            }
            const Json& raw = json_at(m.json(), "layers", l.name.c_str());
            Json body = raw.is_object() ? raw : Json::object();
            body["tracks"] = names;
            if (!body.contains("intensity") && l.intensityWritten) body["intensity"] = l.intensity;
            set(Json::object({{l.name, body.contains("intensity") ? body : names}}));
        }
        if (button(ui, "remove", ("mus:layer_remove:" + l.name).c_str(),
                   limited("editor.music.remove"_k, edit, written, "editor.music.restTip"_k)))
            set(Json::object({{l.name, Json()}}));
        ui.close();
    }
    ui.row("new-layer", parts::wrapping_row());
    text(ui, "name", "mus:new_layer_name", "editor.music.newLayer"_k, newLayer_, 110.0f, "editor.music.newLayer"_k,
         edit);
    if (button(ui, "add", "mus:add_layer", plain("editor.music.addLayer"_k, edit && !tracks.empty()))) {
        // The first track no layer has yet, or the last track.
        std::string pick = tracks.back();
        for (const std::string& t : tracks) {
            bool used = false;
            for (const SongLayer& l : doc.layers)
                used = used || std::find(l.tracks.begin(), l.tracks.end(), t) != l.tracks.end();
            if (!used) {
                pick = t;
                break;
            }
        }
        set(Json::object({{newLayer_, Json::array({pick})}}));
    }
    ui.close();
    if (doc.layers.empty()) parts::note(ui, "no-layers", "editor.music.declaresNone"_k, false, true);
}

// ---- Mixer -----------------------------------------------------------------------------------------------------------

void MusicPanel::declare_mixer(toolui::Ui& ui, const MusicHost& host) {
    declare_meters(ui, host);
    declare_strips(ui, host);
    declare_buses(ui, host);
    declare_master(ui, host);
}

// The peaks of what is heard now, of each stem and of their sum, read from the rendered samples at the playhead ten
// times a second.
void MusicPanel::declare_meters(toolui::Ui& ui, const MusicHost& host) {
    const MusicSource* source = host.preview ? host.preview->source() : nullptr;
    if (!source || source->stems.empty()) return;
    const std::size_t stems = source->stems.size();
    if (!host.preview->playing()) {
        levels_.assign(stems + 1, 0.0f);
        levelsAt_ = -1.0;
    } else if (const double heard = std::max(0.0, host.preview->position_frames());
               levels_.size() != stems + 1 || levelsAt_ < 0.0 ||
               std::abs(heard - levelsAt_) >= kMeterEvery * kMusicRate) {
        // Ten times a second of what is heard, however often the panel is declared.
        levelsAt_ = heard;
        levels_.assign(stems + 1, 0.0f);
        const std::vector<float> gains = host.preview->stem_gains();
        const std::size_t from = static_cast<std::size_t>(heard);
        for (std::size_t f = from; f < from + kMeterWindow; f += kMeterStride) {
            float left = 0.0f, right = 0.0f;
            for (std::size_t i = 0; i < stems; ++i) {
                const MusicStem& stem = source->stems[i];
                if (f >= stem.pcm.size() / 2) continue;  // a streamed stem holds no samples to read
                const float scale = stem.scale * (i < gains.size() ? gains[i] : 1.0f);  // sample = pcm * scale
                const float a = static_cast<float>(stem.pcm[2 * f]) * scale;
                const float b = static_cast<float>(stem.pcm[2 * f + 1]) * scale;
                levels_[i] = std::max({levels_[i], std::abs(a), std::abs(b)});
                left += a;
                right += b;
            }
            levels_[stems] = std::max({levels_[stems], std::abs(left), std::abs(right)});
        }
    }
    toolui::heading(ui, "meters-title", {.text = "editor.music.meters"_k});
    for (std::size_t i = 0; i <= stems; ++i) {
        const Text name = i == stems ? Text("editor.music.mix"_k) : literal_text(source->stems[i].name);
        ui.row("meter." + std::to_string(i), parts::wrapping_row());
        parts::note(ui, "name", name);
        toolui::ProgressProps bar;
        bar.name = name;
        bar.value = std::min(1.0f, levels_[i]);
        bar.showPercent = false;
        bar.layout.width = 180.0f;
        node("mus:meter:" + (i == stems ? std::string("mix") : source->stems[i].name), ui.child_id("level"));
        toolui::progress(ui, "level", bar);
        parts::note(ui, "db",
                    levels_[i] > 0.0001f
                        ? Text("editor.music.db"_k, Json{{"db", std::format("{:.1f}", 20.0 * std::log10(levels_[i]))}})
                        : Text("editor.music.silent"_k));
        ui.close();
    }
}

void MusicPanel::declare_strips(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    MusicModel* model = &m;
    const SongDoc& doc = *m.doc();
    const Json& file = m.json();
    const bool edit = host.canEdit;
    toolui::heading(ui, "tracks-title", {.text = "editor.music.tracks"_k});
    parts::note(ui, "tracks-help", "editor.music.tracksHelp"_k, false, true);
    for (std::size_t i = 0; i < doc.tracks.size(); ++i) {
        const SongTrack& t = doc.tracks[i];
        const std::string name = t.name;
        const auto set = [&](Json fields, std::string label) {
            later(host, [model, name, fields = std::move(fields), label = std::move(label)] {
                return model->set_track(name, fields, label);
            });
        };
        ui.row("trk." + std::to_string(i), parts::wrapping_row());
        parts::note(ui, "name", literal_text(name));
        parts::note(ui, "volume-label", "editor.music.volume"_k);
        double volume = t.volume;
        if (number(ui, "volume", "mus:volume:" + name, number_props("editor.music.volume"_k, 0.0, 2.0, 0.01, 2, edit),
                   volume))
            set(Json::object({{"volume", round2(volume)}}), "Volume of " + name);
        parts::note(ui, "pan-label", "editor.music.pan"_k);
        double pan = t.pan;
        if (number(ui, "pan", "mus:pan:" + name, number_props("editor.music.pan"_k, -1.0, 1.0, 0.01, 2, edit), pan))
            set(Json::object({{"pan", round2(pan)}}), "Pan of " + name);
        if (toggle(ui, "mute", "mus:mute:" + name, "editor.music.mute"_k, t.mute, "editor.music.muteTip"_k, edit))
            set(Json::object({{"mute", !t.mute}}), std::string(t.mute ? "Unmute " : "Mute ") + name);
        if (toggle(ui, "solo", "mus:solo:" + name, "editor.music.solo"_k, t.solo, "editor.music.soloTip"_k, edit))
            set(Json::object({{"solo", !t.solo}}), std::string(t.solo ? "Unsolo " : "Solo ") + name);
        parts::note(ui, "instrument", literal_text(t.instrument));
        if (button(ui, "remove", ("mus:track_remove:" + name).c_str(),
                   limited("editor.music.remove"_k, edit, doc.tracks.size() > 1, "editor.music.oneTrack"_k))) {
            const Json change = Json::object({{"op", "remove_track"}, {"track", name}});
            later(host, [model, change, label = "Remove track " + name] {
                return model->edit(label, Json::array({change}));
            });
        }
        ui.close();
        ui.row("trk-more." + std::to_string(i), parts::wrapping_row());
        for (std::size_t k = 0; k < doc.mixer.buses.size(); ++k) {
            const std::string bus = doc.mixer.buses[k].name;
            const auto found = t.sends.find(bus);
            double send = found == t.sends.end() ? 0.0 : found->second;
            const std::string key = std::to_string(k);
            parts::note(ui, "send-label." + key, Text("editor.music.send"_k, Json{{"bus", bus}}));
            if (number(ui, "send." + key, "mus:send:" + name + ":" + bus,
                       number_props(Text("editor.music.send"_k, Json{{"bus", bus}}), 0.0, 2.0, 0.01, 2, edit), send)) {
                const Json& raw = json_at(file, "tracks", name.c_str(), "sends");
                Json sends = raw.is_object() ? raw : Json::object();
                sends[bus] = round2(send);
                set(Json::object({{"sends", sends}}), "Send of " + name + " to " + bus);
            }
        }
        ui.close();
        declare_effects(ui, host, "fxt:" + name, Text("editor.music.effects"_k, Json{{"n", t.effects.size()}}),
                        t.effects, json_at(file, "tracks", name.c_str(), "effects"), [model, name](const Json& list) {
                            return model->set_track(name, Json::object({{"effects", list}}), "Effects of " + name);
                        });
    }

    std::vector<std::string> instruments = {"kit"}, what = {""};
    for (const SongInstrumentInfo& info : song_instruments()) {
        instruments.push_back(info.name);
        what.push_back(info.family + ": " + info.what);
    }
    ui.row("new-track", parts::wrapping_row());
    text(ui, "name", "mus:new_track_name", "editor.music.newTrack"_k, newTrack_, 90.0f, "editor.music.newTrack"_k,
         edit);
    choose(ui, "instrument", "mus:new_track_instrument", "editor.music.instrument"_k, instruments, newInstrument_,
           110.0f, "editor.music.instrument"_k, edit, &what);
    if (button(ui, "add", "mus:add_track", plain("editor.music.addTrack"_k, edit))) {
        const Json change = Json::object({{"op", "add_track"}, {"track", newTrack_}, {"instrument", newInstrument_}});
        then([this, &host, model, change] {
            const MusicEditOutcome out = model->edit("Add track " + newTrack_, Json::array({change}));
            report(host, out);
            if (out.ok && model->doc()) newTrack_ = model->free_name("track", track_names(*model->doc()));
        });
    }
    ui.close();
}

void MusicPanel::declare_buses(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    MusicModel* model = &m;
    const SongDoc& doc = *m.doc();
    const Json& file = m.json();
    const bool edit = host.canEdit;
    toolui::heading(ui, "buses-title", {.text = "editor.music.buses"_k});
    parts::note(ui, "buses-help", "editor.music.busesHelp"_k, false, true);
    for (std::size_t i = 0; i < doc.mixer.buses.size(); ++i) {
        const SongBus& b = doc.mixer.buses[i];
        const std::string name = b.name;
        const auto set = [&](Json bus, std::string label) {
            later(host, [model, name, bus = std::move(bus), label = std::move(label)] {
                return model->set_mixer(Json::object({{"buses", Json::object({{name, bus}})}}), label);
            });
        };
        ui.row("bus." + std::to_string(i), parts::wrapping_row());
        parts::note(ui, "name", literal_text(name));
        parts::note(ui, "volume-label", "editor.music.volume"_k);
        double volume = b.volume;
        if (number(ui, "volume", "mus:busvol:" + name, number_props("editor.music.volume"_k, 0.0, 2.0, 0.01, 2, edit),
                   volume))
            set(Json::object({{"volume", round2(volume)}}), "Volume of bus " + name);
        if (toggle(ui, "mute", "mus:busmute:" + name, "editor.music.mute"_k, b.mute, "editor.music.busMuteTip"_k, edit))
            set(Json::object({{"mute", !b.mute}}), std::string(b.mute ? "Unmute bus " : "Mute bus ") + name);
        if (button(ui, "remove", ("mus:bus_remove:" + name).c_str(), plain("editor.music.remove"_k, edit)))
            set(Json(), "Remove bus " + name);
        ui.close();
        const Json& raw = json_at(file, "mixer", "buses", name.c_str());
        declare_effects(ui, host, "fxb:" + name, Text("editor.music.effects"_k, Json{{"n", b.effects.size()}}),
                        b.effects, raw.is_object() && raw.contains("effects") ? raw.at("effects") : Json(),
                        [model, name](const Json& list) {
                            return model->set_mixer(
                                Json::object({{"buses", Json::object({{name, Json::object({{"effects", list}})}})}}),
                                "Effects of bus " + name);
                        });
    }
    ui.row("new-bus", parts::wrapping_row());
    text(ui, "name", "mus:new_bus_name", "editor.music.newBus"_k, newBus_, 90.0f, "editor.music.newBus"_k, edit);
    if (button(ui, "add", "mus:add_bus", plain("editor.music.addBus"_k, edit))) {
        const Json change = Json::object({{"buses", Json::object({{newBus_, Json::object({{"volume", 1.0}})}})}});
        later(host, [model, change, label = "Add bus " + newBus_] { return model->set_mixer(change, label); });
    }
    ui.close();
}

void MusicPanel::declare_master(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    MusicModel* model = &m;
    const SongDoc& doc = *m.doc();
    const SongMaster& master = doc.mixer.master;
    const Json& file = m.json();
    const bool edit = host.canEdit;
    const auto set = [&](Json change, std::string label) {
        later(host, [model, change = std::move(change), label = std::move(label)] {
            return model->set_mixer(Json::object({{"master", change}}), label);
        });
    };
    toolui::heading(ui, "master-title", {.text = "editor.music.master"_k});
    ui.row("master", parts::wrapping_row());
    parts::note(ui, "volume-label", "editor.music.songVolume"_k);
    double volume = doc.volume;
    if (number(ui, "song-volume", "mus:song_volume", number_props("editor.music.songVolume"_k, 0.0, 1.5, 0.01, 2, edit),
               volume))
        later(host,
              [model, v = round2(volume)] { return model->set_song(Json::object({{"volume", v}}), "Song volume"); });
    bool limiter = master.limiter;
    if (check(ui, "limiter", "mus:limiter", "editor.music.limiter"_k, limiter, "editor.music.limiterTip"_k, edit))
        set(Json::object({{"limiter", limiter}}), limiter ? "Limiter on" : "Limiter off");
    parts::note(ui, "ceiling-label", "editor.music.ceiling"_k);
    toolui::NumberFieldProps ceiling =
        number_props("editor.music.ceiling"_k, -24.0, 0.0, 0.1, 1, edit && master.limiter);
    ceiling.unit = "dB";
    if (edit && !master.limiter) ceiling.reason = "editor.music.limiterOff"_k;
    double db = master.ceilingDb;
    if (number(ui, "ceiling", "mus:ceiling", ceiling, db))
        set(Json::object({{"limiter", Json::object({{"ceilingDb", round1(db)}, {"release", master.limiterRelease}})}}),
            "Limiter ceiling");
    parts::note(ui, "loudness-label", "editor.music.loudness"_k);
    const std::vector<std::string> modes = {"style", "off", "target"};
    const int mode = master.loudness == SongMaster::Loudness::Style ? 0
                     : master.loudness == SongMaster::Loudness::Off ? 1
                                                                    : 2;
    std::string picked = modes[static_cast<std::size_t>(mode)];
    if (choose(ui, "loudness", "mus:loudness", "editor.music.loudness"_k, modes, picked, 90.0f,
               "editor.music.loudnessTip"_k, edit))
        set(Json::object({{"loudness", picked == "target" ? Json(master.loudnessLufs) : Json(picked)}}),
            "Loudness: " + picked);
    if (mode == 2) {
        toolui::NumberFieldProps target = number_props("editor.music.target"_k, -40.0, -5.0, 0.1, 1, edit);
        target.unit = "LUFS";
        double lufs = master.loudnessLufs;
        if (number(ui, "lufs", "mus:lufs", target, lufs))
            set(Json::object({{"loudness", round1(lufs)}}), "Loudness target");
    }
    ui.close();
    declare_effects(ui, host, "fxm", Text("editor.music.masterEffects"_k, Json{{"n", master.effects.size()}}),
                    master.effects, json_at(file, "mixer", "master", "effects"), [model](const Json& list) {
                        return model->set_mixer(Json::object({{"master", Json::object({{"effects", list}})}}),
                                                "Master effects");
                    });
    ui.row("measure", parts::wrapping_row());
    toolui::ButtonProps measure = plain("editor.music.measure"_k, true, "editor.music.measureTip"_k);
    if (button(ui, "run", "mus:measure", measure)) {
        measured_ = m.measure();
        if (measured_.is_null() && host.notify)
            host.notify(toolui::Text("editor.music_mixer.say.theLoudnessCouldNotBe"_k, Json{{"status", m.status()}}),
                        1);
    }
    if (measured_.is_object() && measured_.contains("master") && measured_["master"].is_object()) {
        const Json& mm = measured_["master"];
        const double lufs = mm.value("lufs", 0.0), peak = mm.value("peakDb", 0.0),
                     reduction = mm.value("limiterReductionDb", 0.0);
        parts::note(ui, "measured",
                    Text("editor.music.measured"_k, Json{{"lufs", std::format("{:.1f}", lufs)},
                                                         {"peak", std::format("{:.1f}", peak)},
                                                         {"limiter", std::format("{:.1f}", reduction)}}));
        if (peak > -0.5 && !master.limiter) parts::note(ui, "clipping", "editor.music.clipping"_k, true);
    } else {
        parts::note(ui, "measured", "editor.music.notMeasured"_k);
    }
    ui.close();
}

void MusicPanel::declare_effects(toolui::Ui& ui, const MusicHost& host, const std::string& id, toolui::Text title,
                                 const std::vector<AudioStep>& steps, const Json& raw,
                                 const std::function<MusicEditOutcome(const Json&)>& apply) {
    const bool edit = host.canEdit;
    Json list;  // filled below, only for a chain that is open
    const auto change = [&](Json next) { later(host, [apply, next = std::move(next)] { return apply(next); }); };
    const auto found = openEffects_.find(id);
    const bool open = found != openEffects_.end();
    const int openStep = open ? found->second : -1;
    ui.row("fx-head." + id, parts::wrapping_row());
    if (toggle(ui, "open", "mus:fx:" + id, std::move(title), open, "editor.music.effectsTip"_k, true)) {
        if (open)
            openEffects_.erase(id);
        else
            openEffects_.emplace(id, -1);
    }
    ui.close();
    if (!open) return;
    list = raw.is_array() ? raw : Json::array();
    while (list.size() < steps.size()) list.push_back(Json::object({{"type", steps[list.size()].type}}));
    toolui::Layout inner;
    inner.direction = toolui::Direction::Column;
    inner.paddingX = toolui::Space::X16;
    inner.gap = toolui::Space::X2;
    inner.shrink = 0.0f;
    ui.column("fx-open." + id, inner);
    for (std::size_t i = 0; i < steps.size(); ++i) {
        const AudioStep& st = steps[i];
        const std::string base = id + ":" + std::to_string(i);
        const AudioStepInfo* info = nullptr;
        for (const AudioStepInfo& si : audio_step_types())
            if (si.type == st.type) info = &si;
        ui.row("step." + std::to_string(i), parts::wrapping_row());
        const bool stepOpen = openStep == static_cast<int>(i);
        if (toggle(ui, "type", "mus:fx:" + base, literal_text(st.type), stepOpen,
                   info ? described(ui.strings(), "audioStep", st.type, info->doc) : Text(), true))
            openEffects_[id] = stepOpen ? -1 : static_cast<int>(i);
        if (button(ui, "remove", ("mus:fx_remove:" + base).c_str(), plain("editor.music.remove"_k, edit))) {
            Json next = list;
            next.erase(next.begin() + static_cast<std::ptrdiff_t>(i));
            openEffects_[id] = -1;
            change(std::move(next));
        }
        ui.close();
        if (!stepOpen || !info) continue;
        for (const AudioFieldInfo& f : info->fields) {
            if (f.key == "type" || !st.params.is_object() || !st.params.contains(f.key)) continue;
            const Json& current = st.params.at(f.key);
            const std::string name = "mus:fx:" + base + ":" + f.key;
            const Text tip = described(ui.strings(), "audioStep", st.type + "." + f.key, f.doc);
            const auto put = [&](Json value) {
                Json next = list;
                next[i][f.key] = std::move(value);
                change(std::move(next));
            };
            ui.row("field." + std::to_string(i) + "." + f.key, parts::wrapping_row());
            const bool numeric = (f.type == "number" || f.type == "integer") && current.is_number();
            if (f.type == "boolean" && current.is_boolean()) {
                bool value = current.get<bool>();
                if (check(ui, "value", name, literal_text(f.key), value, tip, edit)) put(value);
            } else {
                parts::note(ui, "label", literal_text(f.key));
                if (numeric) {
                    const bool integer = f.type == "integer";
                    const double span = f.min && f.max ? *f.max - *f.min : 100.0;
                    toolui::NumberFieldProps props =
                        number_props(literal_text(f.key), f.min.value_or(-1e6), f.max.value_or(1e6),
                                     integer ? 1.0 : span / 200.0, integer ? 0 : 3, edit);
                    props.tooltip = tip;
                    double value = current.get<double>();
                    if (number(ui, "value", name, props, value))
                        put(integer ? Json(static_cast<std::int64_t>(std::llround(std::clamp(value, -1e15, 1e15))))
                                    : Json(value));
                } else if (f.type == "string" && !f.choices.empty() && current.is_string()) {
                    std::string value = current.get<std::string>();
                    if (choose(ui, "value", name, literal_text(f.key), f.choices, value, 110.0f, tip, edit)) put(value);
                } else {
                    parts::note(ui, "value", literal_text(current.dump()));
                }
            }
            ui.close();
        }
    }
    std::vector<std::string> effects, docs;
    for (const AudioStepInfo& si : audio_step_types()) {
        if (!audio_step_is_effect(si.type)) continue;
        effects.push_back(si.type);
        docs.push_back(si.doc);
    }
    ui.row("add", parts::wrapping_row());
    parts::note(ui, "label", "editor.music.addEffect"_k);
    std::string added;
    if (choose(ui, "type", "mus:fx_add:" + id, "editor.music.addEffect"_k, effects, added, 120.0f,
               "editor.music.addEffect"_k, edit, &docs)) {
        Json next = list;
        next.push_back(Json::object({{"type", added}}));
        change(std::move(next));
    }
    ui.close();
    ui.close();
}

}  // namespace fa::editor
