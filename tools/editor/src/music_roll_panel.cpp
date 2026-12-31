// The piano roll and the drum grid of the Music panel (music_panel.h): both are canvases that draw and hit-test only
// what is in sight.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>

#include "fa/audio/song_helpers.h"
#include "fa/audio/song_theory.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/layout.h"
#include "music_panel.h"
#include "music_panel_parts.h"

namespace fa::editor {

using toolui::ColorRole;
using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

using parts::kGutter;
using parts::kPitches;
using parts::kRow;
using parts::kRuler;
using parts::kVelocityLane;

constexpr double kMinPixelsPerBeat = 16.0, kMaxPixelsPerBeat = 240.0;
constexpr double kResizeGrab = 7.0, kBarGrab = 6.0;
constexpr float kLabelWidth = 78.0f, kCellHeight = 22.0f;  // of the drum grid

constexpr std::pair<const char*, int> kSnaps[] = {
    {"1/1", 4 * kSongPpq},  {"1/2", 2 * kSongPpq},  {"1/4", kSongPpq},      {"1/8", kSongPpq / 2},
    {"1/16", kSongPpq / 4}, {"1/32", kSongPpq / 8}, {"1/8t", kSongPpq / 3}, {"1/16t", kSongPpq / 6},
};

std::int64_t snap_ticks(const std::string& label) {
    for (const auto& [name, ticks] : kSnaps)
        if (label == name) return ticks;
    return kSongPpq / 2;
}

bool black_key(int pitch) {
    const int c = pitch % 12;
    return c == 1 || c == 3 || c == 6 || c == 8 || c == 10;
}

bool contains(const std::vector<std::string>& names, const std::string& name) {
    return std::find(names.begin(), names.end(), name) != names.end();
}

std::vector<std::string> pattern_names(const MusicModel& m, const std::string& track) {
    std::vector<std::string> out;
    if (const SongTrack* t = m.track(track))
        for (const SongPattern& p : t->patterns) out.push_back(p.name);
    return out;
}

}  // namespace

void NoteIndex::set(std::vector<SongRollNote> notes) {
    notes_ = std::move(notes);
    std::stable_sort(notes_.begin(), notes_.end(), [](const SongRollNote& a, const SongRollNote& b) {
        return a.tick != b.tick ? a.tick < b.tick : a.pitch < b.pitch;
    });
    ends_.assign((notes_.size() + kChunk - 1) / kChunk, 0);
    for (std::size_t i = 0; i < notes_.size(); ++i)
        ends_[i / kChunk] = std::max(ends_[i / kChunk], notes_[i].tick + notes_[i].duration);
    reach_ = ends_;
    for (std::size_t c = 1; c < reach_.size(); ++c) reach_[c] = std::max(reach_[c], reach_[c - 1]);
}

// ---- The tab -----------------------------------------------------------------------------------------------------------

std::int64_t MusicPanel::pattern_length(const MusicModel& m, const std::string& track,
                                        const std::string& pattern) const {
    const SongPattern* p = m.pattern(track, pattern);
    const SongDoc* doc = m.doc();
    return p && doc ? std::int64_t(p->bars) * doc->meter.barTicks() : 0;
}

void MusicPanel::sync_roll(const MusicModel& m) {
    const std::string key = track_ + '\n' + pattern_;
    if (key == rollKey_ && rollDoc_ == m.doc_revision()) return;
    if (key != rollKey_) {
        selectedKeys_.clear();
        fitPitch_ = true;
        cursorTick_ = 0.0;
    }
    rollKey_ = key;
    rollDoc_ = m.doc_revision();
    drag_ = Drag::None;
    roll_.set(m.notes(track_, pattern_));
    length_ = pattern_length(m, track_, pattern_);
    selected_.assign(roll_.notes().size(), 0);
    picked_.clear();
    // What was selected is found again where it is now.
    for (const auto& [tick, pitch] : selectedKeys_) {
        std::optional<std::size_t> found;
        roll_.visit(double(tick - 40), double(tick + 40), [&](std::size_t i) {
            const SongRollNote& n = roll_.notes()[i];
            if (!found && !selected_[i] && n.pitch == pitch && std::abs(n.tick - tick) <= 40) found = i;
        });
        if (!found) continue;
        selected_[*found] = 1;
        picked_.push_back(*found);
    }
    std::sort(picked_.begin(), picked_.end());
    selectedCount_ = picked_.size();
    ++rollStamp_;
}

void MusicPanel::clear_selection() {
    for (const std::size_t i : picked_)
        if (i < selected_.size()) selected_[i] = 0;
    picked_.clear();
    selectedKeys_.clear();
    selectedCount_ = 0;
    ++rollStamp_;
}

void MusicPanel::select_only(std::size_t index) {
    clear_selection();
    selected_[index] = 1;
    picked_.push_back(index);
    selectedCount_ = 1;
    selectedKeys_.emplace_back(roll_.notes()[index].tick, roll_.notes()[index].pitch);
}

void MusicPanel::declare_roll_tab(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    const std::vector<std::string> tracks = m.pitched_tracks();
    if (tracks.empty()) {
        parts::note(ui, "no-pitched", "editor.music.noPitched"_k, false, true);
        return;
    }
    if (!contains(tracks, track_)) track_ = tracks.front();
    std::vector<std::string> patterns = pattern_names(m, track_);
    if (!contains(patterns, pattern_)) pattern_ = patterns.empty() ? std::string() : patterns.front();

    ui.row("pattern-row", parts::wrapping_row());
    if (choose(ui, "track", "mus:track", "editor.music.track"_k, tracks, track_, 110.0f, "editor.music.track"_k,
               true)) {
        patterns = pattern_names(m, track_);
        pattern_ = patterns.empty() ? std::string() : patterns.front();
    }
    choose(ui, "pattern", "mus:pattern", "editor.music.pattern"_k, patterns, pattern_, 110.0f,
           "editor.music.patternTip"_k, true);
    sync_roll(m);
    // Copies: an edit below replaces the song.
    const SongMeter meter = m.doc()->meter;
    const std::string songKey = m.doc()->key, songMode = m.doc()->mode;
    const SongPattern* pat = m.pattern(track_, pattern_);
    const int bars = pat ? pat->bars : 0;
    const bool edit = host.canEdit;
    const auto action = [&](std::string_view key, const char* name, Text label, Text tip, bool possible,
                            Text limit = {}) {
        toolui::ButtonProps props;
        props.name = std::move(label);
        props.tooltip = std::move(tip);
        parts::off_when(props, edit, possible, std::move(limit));
        return button(ui, key, name, props);
    };
    // Zoom and the octaves move the view, also while the game runs.
    const auto look = [&](std::string_view key, const char* name, Text label, Text tip) {
        toolui::ButtonProps props;
        props.name = std::move(label);
        props.tooltip = std::move(tip);
        return button(ui, key, name, props);
    };
    if (action("new-pattern", "mus:new_pattern", "editor.music.newPattern"_k, {}, true)) {
        const std::string name = m.free_name("pattern", patterns);
        report(host, m.add_pattern(track_, name, std::max(1, bars), false));
        pattern_ = name;
    }
    if (action("remove-pattern", "mus:remove_pattern", "editor.music.removePattern"_k, {}, pat != nullptr,
               "editor.music.noPattern"_k)) {
        report(host, m.remove_pattern(track_, pattern_));
        pattern_.clear();
    }
    parts::note(ui, "bars", Text("editor.music.bars"_k, Json{{"n", bars}}));
    const auto resize = [&](int to, const char* label) {
        const std::int64_t length = std::int64_t(to) * meter.barTicks();
        std::vector<SongRollNote> clipped;
        for (SongRollNote n : roll_.notes()) {
            if (n.tick >= length) continue;
            n.duration = std::min(n.duration, length - n.tick);
            clipped.push_back(n);
        }
        report(host, m.set_notes(track_, pattern_, clipped, to, label));
    };
    if (action("bars-minus", "mus:bars_minus", literal_text("-"), "editor.music.shorten"_k, bars > 1,
               "editor.music.oneBar"_k))
        resize(bars - 1, "Shorten pattern");
    if (action("bars-plus", "mus:bars_plus", literal_text("+"), "editor.music.lengthen"_k,
               bars > 0 && bars < kSongMaxBars, Text("editor.music.maxBars"_k, Json{{"n", kSongMaxBars}})))
        resize(bars + 1, "Lengthen pattern");
    std::vector<std::string> snaps;
    for (const auto& [name, ticks] : kSnaps) snaps.emplace_back(name);
    if (choose(ui, "snap", "mus:snap", "editor.music.snap"_k, snaps, snap_, 76.0f, "editor.music.snapTip"_k, true))
        ++rollStamp_;
    toolui::NumberFieldProps velocity;
    velocity.name = "editor.music.velocity"_k;
    velocity.min = 1.0;
    velocity.max = 127.0;
    velocity.step = 1.0;
    velocity.decimals = 0;
    velocity.tooltip = "editor.music.velocityTip"_k;
    velocity.enabled = edit;
    parts::note(ui, "velocity-label", "editor.music.velocity"_k);
    double v = velocity_;
    if (number(ui, "velocity", "mus:velocity", velocity, v)) {
        velocity_ = static_cast<int>(std::clamp(std::round(v), 1.0, 127.0));
        if (selectedCount_ != 0) {
            std::vector<SongRollNote> notes = roll_.notes();
            for (const std::size_t i : picked_) notes[i].velocity = velocity_;
            report(host, m.set_notes(track_, pattern_, notes, 0, "Set velocity"));
        }
    }
    if (check(ui, "scale", "mus:scale", "editor.music.scale"_k, scale_,
              Text("editor.music.scaleTip"_k, Json{{"key", songKey}, {"mode", songMode}}), true))
        ++rollStamp_;
    const auto zoom = [&](double factor) {
        const double left = view_.x + double(kGutter) / view_.zoomX;
        view_.zoomX = std::clamp(view_.zoomX * factor, kMinPixelsPerBeat / kSongPpq, kMaxPixelsPerBeat / kSongPpq);
        view_.x = left - double(kGutter) / view_.zoomX;
    };
    if (look("zoom-out", "mus:zoom_out", literal_text("-"), "editor.music.zoomOut"_k)) zoom(1.0 / 1.25);
    if (look("zoom-in", "mus:zoom_in", literal_text("+"), "editor.music.zoomIn"_k)) zoom(1.25);
    if (look("octave-up", "mus:octave_up", "editor.music.up"_k, "editor.music.upTip"_k)) view_.y -= 12.0 * kRow;
    if (look("octave-down", "mus:octave_down", "editor.music.down"_k, "editor.music.downTip"_k)) view_.y += 12.0 * kRow;
    // Delete works wherever the keyboard is in the panel.
    toolui::ButtonProps erase;
    erase.name = "editor.music.deleteNotes"_k;
    erase.tooltip = "editor.music.deleteNotesTip"_k;
    erase.shortcut = toolui::Shortcut{toolui::UiKey::Delete};
    parts::off_when(erase, edit, selectedCount_ != 0, "editor.music.noSelection"_k);
    if (button(ui, "delete", "mus:delete_notes", erase) && drag_ == Drag::None) delete_selected(host);
    ui.close();

    // What was just done to the song may have changed the pattern shown.
    patterns = pattern_names(m, track_);
    if (!contains(patterns, pattern_)) pattern_ = patterns.empty() ? std::string() : patterns.front();
    if (pattern_.empty()) {
        parts::note(ui, "no-pattern", "editor.music.noPattern"_k, false, true);
        return;
    }
    sync_roll(m);
    declare_chords(ui, host, length_);
    sync_roll(m);
    declare_roll(ui, host);
}

void MusicPanel::declare_chords(toolui::Ui& ui, const MusicHost& host, std::int64_t length) {
    MusicModel& m = *host.model;
    const SongDoc& doc = *m.doc();
    const bool edit = host.canEdit;
    const std::string mode = doc.mode;
    if (progression_.empty()) {
        const bool minor =
            mode == "minor" || mode == "aeolian" || mode == "dorian" || mode == "phrygian" || mode == "locrian";
        progression_ = minor ? "i VI III VII" : "I V vi IV";
    }
    const std::vector<std::pair<std::string, std::string>>& styles = song_bass_styles();
    if (bassStyle_.empty() && styles.size() > 1) bassStyle_ = styles[1].first;
    ui.row("chords", parts::wrapping_row());
    text(ui, "chord-name", "mus:chord_name", "editor.music.chordName"_k, chordName_, 80.0f,
         "editor.music.chordNameTip"_k, edit);
    toolui::NumberFieldProps octave;
    octave.name = "editor.music.octave"_k;
    octave.min = 0.0;
    octave.max = 7.0;
    octave.step = 1.0;
    octave.decimals = 0;
    octave.enabled = edit;
    octave.layout.width = 56.0f;
    parts::note(ui, "octave-label", "editor.music.octave"_k);
    double o = chordOctave_;
    if (number(ui, "octave", "mus:octave", octave, o))
        chordOctave_ = static_cast<int>(std::clamp(std::round(o), 0.0, 7.0));
    const auto action = [&](std::string_view key, const char* name, Text label, Text tip) {
        toolui::ButtonProps props;
        props.name = std::move(label);
        props.tooltip = std::move(tip);
        props.enabled = edit;
        props.reason = "editor.music.stopFirst"_k;
        return button(ui, key, name, props);
    };
    if (action("insert-chord", "mus:insert_chord", "editor.music.insertChord"_k, "editor.music.insertChordTip"_k)) {
        std::string why;
        const std::vector<int> pitches = m.chord_pitches(chordName_, chordOctave_, &why);
        if (pitches.empty()) {
            if (host.notify)
                host.notify(
                    toolui::Text("editor.music_roll.say.chord"_k, Json{{"chordName", chordName_}, {"why", why}}), 1);
        } else {
            const std::int64_t snap = snap_ticks(snap_);
            const std::int64_t at = std::clamp(static_cast<std::int64_t>(cursorTick_), std::int64_t{0},
                                               std::max(std::int64_t{0}, length - snap));
            const std::int64_t duration =
                std::max(std::int64_t{1}, std::min(std::max(snap, doc.meter.beatTicks()), length - at));
            std::vector<SongRollNote> notes = roll_.notes();
            for (const int pitch : pitches) {
                SongRollNote n;
                n.tick = at;
                n.duration = duration;
                n.pitch = pitch;
                n.velocity = velocity_;
                notes.push_back(n);
            }
            report(host, m.set_notes(track_, pattern_, notes, 0, "Insert chord " + chordName_));
        }
    }
    text(ui, "progression", "mus:progression", "editor.music.progression"_k, progression_, 140.0f,
         "editor.music.progressionTip"_k, edit);
    choose(ui, "direction", "mus:direction", "editor.music.direction"_k, {"up", "down", "updown", "downup", "random"},
           arpDirection_, 96.0f, "editor.music.direction"_k, edit);
    choose(ui, "rate", "mus:rate", "editor.music.rate"_k, {"4", "8", "16", "32"}, arpRate_, 60.0f,
           "editor.music.rate"_k, edit);
    if (action("arpeggio", "mus:arpeggio", "editor.music.arpeggio"_k, "editor.music.arpeggioTip"_k))
        report(host, m.generate("music.arpeggio", {{"progression", progression_},
                                                   {"track", track_},
                                                   {"pattern", pattern_},
                                                   {"direction", arpDirection_},
                                                   {"octaves", 1},
                                                   {"rate", std::atoi(arpRate_.c_str())}}));
    std::vector<std::string> names, tips;
    for (const auto& [name, what] : styles) {
        names.push_back(name);
        tips.push_back(what);
    }
    choose(ui, "bass-style", "mus:bass_style", "editor.music.bassStyle"_k, names, bassStyle_, 110.0f,
           "editor.music.bassStyle"_k, edit, &tips);
    if (action("bassline", "mus:bassline", "editor.music.bassline"_k, "editor.music.basslineTip"_k))
        report(host,
               m.generate(
                   "music.bassline",
                   {{"progression", progression_}, {"track", track_}, {"pattern", pattern_}, {"style", bassStyle_}}));
    ui.close();
    parts::note(ui, "roll-hint", "editor.music.rollHint"_k, false, true);
}

// ---- The piano roll ----------------------------------------------------------------------------------------------------

int MusicPanel::pitch_top() const {
    return std::clamp(kPitches - 1 - static_cast<int>(std::lround((view_.y + double(kRuler)) / double(kRow))), 0,
                      kPitches - 1);
}

void MusicPanel::declare_roll(toolui::Ui& ui, const MusicHost& host) {
    const MusicModel& m = *host.model;
    rollId_ = ui.child_id("roll");
    const Rect last = ui.last_rect(rollId_);
    const float scale = ui.scale();
    rollWidth_ = last.w > 0.0f ? double(last.w) / double(scale) : 600.0;
    rollHeight_ = last.h > 0.0f ? double(last.h) / double(scale) : 0.0;
    if (fitPitch_ && rollHeight_ > 0.0) {
        int low = kPitches, high = -1;
        for (const SongRollNote& n : roll_.notes()) {
            low = std::min(low, n.pitch);
            high = std::max(high, n.pitch);
        }
        const int centre = high < 0 ? 60 : (low + high) / 2;
        const int rows = std::max(1, static_cast<int>((rollHeight_ - kRuler - kVelocityLane) / kRow));
        const int top = std::clamp(centre + rows / 2, std::min(rows, kPitches - 1), kPitches - 1);
        view_.y = double(kPitches - 1 - top) * kRow - double(kRuler);
        fitPitch_ = false;
        ++rollStamp_;
    } else if (fitPitch_) {
        ui.invalidate();  // the next build knows its height
    }

    toolui::CanvasViewProps props;
    props.name = "editor.music.roll"_k;
    props.model = &noItems_;
    props.view = &view_;
    props.axes = toolui::CanvasAxes::X;
    props.limits.minZoomX = kMinPixelsPerBeat / kSongPpq;
    props.limits.maxZoomX = kMaxPixelsPerBeat / kSongPpq;
    props.grid = false;
    props.movable = false;
    props.multiple = false;
    props.wheelZooms = false;
    props.tool = &rollTool_;
    // Everything the picture shows but the view is behind rollStamp_.
    props.underlay = [this](toolui::CanvasPainter& painter) { draw_roll(painter); };
    props.drawRevision = 1;
    props.tooltip = "editor.music.rollTip"_k;
    props.layout.grow = 1.0f;
    props.layout.minHeight = 180.0f;
    const std::int64_t length = length_;
    props.constrain = [length, scale](toolui::CanvasView& view, Vec2 sizePx) {
        view.request = toolui::CanvasRequest::None;
        const double unit = view.zoomX > 0.0 ? view.zoomX : 1.0;
        // The canvas gives its size in pixels; what is kept is logical.
        const double width = double(sizePx.x / scale), height = double(sizePx.y / scale);
        const double first = -double(kGutter) / unit;
        // Scrolls until the end of the pattern is a bar's width from the right edge.
        const double last = std::max(first, double(length) + 4.0 * kSongPpq - width / unit);
        view.x = std::clamp(view.x, first, last);
        const double lowest = std::max(-double(kRuler), double(kPitches) * kRow - (height - double(kVelocityLane)));
        view.y = std::clamp(view.y, -double(kRuler), lowest);
        view.zoomY = 1.0;
    };

    std::optional<double> heard;
    if (host.preview && host.preview->playing() && host.preview->source())
        heard = m.pattern_tick(host.preview->source()->map, host.preview->position_frames(), track_, pattern_);
    props.content = [this, heard](toolui::Ui& u, const toolui::CanvasTransform& transform) {
        const Rect r = u.last_rect(rollId_);
        if (r.w > 0.0f && r.h > kVelocityLane * u.scale()) {
            toolui::NodeDesc lane;
            lane.kind = "velocityLane";
            lane.role = toolui::Role::Group;
            lane.name = "editor.music.velocityLane"_k;
            lane.placed = toolui::Placed{Vec2{0.0f, std::floor(r.h - kVelocityLane * u.scale())}};
            lane.layout.width = r.w / u.scale();
            lane.layout.height = kVelocityLane;
            lane.input.passThrough = true;
            node("mus:velocity_lane", u.child_id("velocity"));
            u.leaf("velocity", lane);
        }
        if (heard) draw_playhead(u, transform, *heard, r.h);
    };
    node("mus:roll", rollId_);
    const toolui::CanvasViewResult result = toolui::canvas_view(ui, "roll", props);
    if (result.context && host.canEdit) {
        // The right button deletes what it is over.
        const double tick = result.context->at.x;
        const int pitch = kPitches - 1 - static_cast<int>(std::floor(result.context->at.y / double(kRow)));
        std::vector<std::size_t> under;
        roll_.visit(tick, tick, [&](std::size_t i) {
            const SongRollNote& n = roll_.notes()[i];
            if (n.pitch == pitch && tick >= double(n.tick) && tick < double(n.tick + n.duration)) under.push_back(i);
        });
        if (!under.empty()) {
            clear_selection();
            for (const std::size_t i : under) selected_[i] = 1;
            picked_ = under;
            selectedCount_ = under.size();
            delete_selected(host);
        }
    }
}

void MusicPanel::draw_playhead(toolui::Ui& u, const toolui::CanvasTransform& transform, double tick, float height) {
    const float x = transform.to_px(toolui::CanvasPoint{tick, 0.0}).x;
    const float unit = std::max(1.0f, std::floor(u.scale()));
    const Color color = u.theme().color(ColorRole::Text);
    if (!(height > 0.0f)) return;
    if (!head_ || head_->height != height || head_->width != unit ||
        head_->over.front().color.to_rgba8() != color.to_rgba8()) {
        auto line = std::make_shared<toolui::Canvas>();
        line->width = unit;
        line->height = height;
        line->over.push_back({Rect{0.0f, 0.0f, unit, height}, color, 0.0f});
        head_ = std::move(line);
    }
    if (x < 0.0f) return;
    toolui::NodeDesc desc;
    desc.kind = "playhead";
    desc.canvas = head_;
    desc.placed = toolui::Placed{Vec2{std::floor(x), 0.0f}};
    desc.layout.width = unit / u.scale();
    desc.layout.height = height / u.scale();
    desc.input.passThrough = true;
    u.leaf("playhead", desc);
}

std::vector<SongRollNote> MusicPanel::edited_notes() const {
    const std::int64_t snap = snap_ticks(snap_);
    std::vector<SongRollNote> out = roll_.notes();
    for (const std::size_t i : picked_) {
        SongRollNote& n = out[i];
        switch (drag_) {
            case Drag::Move:
                n.tick =
                    std::clamp(n.tick + deltaTick_, std::int64_t{0}, std::max(std::int64_t{0}, length_ - n.duration));
                n.pitch = std::clamp(n.pitch + deltaPitch_, 0, kPitches - 1);
                break;
            case Drag::Resize: {
                const std::int64_t room = std::max(std::int64_t{1}, length_ - n.tick);
                n.duration = std::clamp(n.duration + deltaLength_, std::min(snap, room), room);
                break;
            }
            case Drag::Velocity:
                if (dragVelocity_ > 0) n.velocity = dragVelocity_;
                break;
            case Drag::Draw:
            case Drag::None: break;
        }
    }
    if (drag_ == Drag::Draw) out.push_back(draft_);
    return out;
}

void MusicPanel::commit_notes(const MusicHost& host, const std::string& label) {
    MusicModel& m = *host.model;
    const std::vector<SongRollNote> notes = edited_notes();
    if (notes == roll_.notes()) return;
    std::vector<std::pair<std::int64_t, int>> keys;
    if (drag_ == Drag::Draw)
        keys.emplace_back(draft_.tick, draft_.pitch);
    else
        for (const std::size_t i : picked_) keys.emplace_back(notes[i].tick, notes[i].pitch);
    selectedKeys_ = std::move(keys);
    drag_ = Drag::None;
    const MusicEditOutcome out = m.set_notes(track_, pattern_, notes, 0, label);
    rollDoc_ = ~std::uint64_t{0};  // read again, whether it was taken or refused
    report(host, out);
    sync_roll(m);
}

void MusicPanel::delete_selected(const MusicHost& host) {
    if (selectedCount_ == 0) return;
    std::vector<SongRollNote> kept;
    kept.reserve(roll_.notes().size() - selectedCount_);
    for (std::size_t i = 0; i < roll_.notes().size(); ++i)
        if (!selected_[i]) kept.push_back(roll_.notes()[i]);
    const char* label = selectedCount_ > 1 ? "Delete notes" : "Delete note";
    clear_selection();
    MusicModel& m = *host.model;
    const MusicEditOutcome out = m.set_notes(track_, pattern_, kept, 0, label);
    rollDoc_ = ~std::uint64_t{0};
    report(host, out);
    sync_roll(m);
}

bool MusicPanel::RollTool::press(toolui::CanvasPoint at, std::uint8_t modifiers, int) {
    MusicPanel& p = *panel;
    const MusicHost* host = p.host_;
    if (!host || !host->model) return false;
    p.pointerRead_ = 0;
    p.drag_ = Drag::None;
    const double zoom = p.view_.zoomX;
    const double sx = (at.x - p.view_.x) * zoom, sy = at.y - p.view_.y;
    if (sx < kGutter) return true;
    const std::int64_t snap = snap_ticks(p.snap_);
    const std::int64_t floored = static_cast<std::int64_t>(std::floor(std::max(0.0, at.x) / double(snap))) * snap;
    ++p.rollStamp_;
    if (sy >= p.rollHeight_ - kVelocityLane) {
        if (!host->canEdit) return true;
        std::optional<std::size_t> nearest;
        double best = kBarGrab;
        p.pointerRead_ = p.roll_.visit(at.x - (kBarGrab + 2.0) / zoom, at.x + kBarGrab / zoom, [&](std::size_t i) {
            const double off = std::abs((at.x - double(p.roll_.notes()[i].tick)) * zoom - 2.0);
            if (off <= best) {
                best = off;
                nearest = i;
            }
        });
        if (!nearest) return true;
        if (!p.selected_[*nearest]) p.select_only(*nearest);
        p.drag_ = Drag::Velocity;
        const double laneTop = p.rollHeight_ - kVelocityLane;
        p.dragVelocity_ =
            static_cast<int>(std::clamp(std::lround((1.0 - (sy - laneTop) / kVelocityLane) * 127.0), 1L, 127L));
        return true;
    }
    const std::int64_t cursor = std::clamp(floored, std::int64_t{0}, std::max(std::int64_t{0}, p.length_));
    p.cursorTick_ = double(cursor);
    if (sy < kRuler) return true;
    const int pitch = kPitches - 1 - static_cast<int>(std::floor(at.y / double(kRow)));
    if (!host->canEdit || pitch < 0 || pitch >= kPitches) return true;
    std::optional<std::size_t> hit;
    p.pointerRead_ = p.roll_.visit(at.x, at.x, [&](std::size_t i) {
        const SongRollNote& n = p.roll_.notes()[i];
        if (n.pitch == pitch && at.x >= double(n.tick) && at.x < double(n.tick + n.duration)) hit = i;
    });
    if (hit) {
        const SongRollNote& n = p.roll_.notes()[*hit];
        const bool resize =
            (double(n.tick + n.duration) - at.x) * zoom <= kResizeGrab && double(n.duration) * zoom > 16.0;
        if (modifiers & toolui::mods::kShift) {
            if (p.selected_[*hit]) {
                p.selected_[*hit] = 0;
                std::erase(p.picked_, *hit);
            } else {
                p.selected_[*hit] = 1;
                p.picked_.insert(std::lower_bound(p.picked_.begin(), p.picked_.end(), *hit), *hit);
            }
            p.selectedCount_ = p.picked_.size();
            p.selectedKeys_.clear();
            for (const std::size_t i : p.picked_)
                p.selectedKeys_.emplace_back(p.roll_.notes()[i].tick, p.roll_.notes()[i].pitch);
        } else if (!p.selected_[*hit]) {
            p.select_only(*hit);
        }
        if (!p.selected_[*hit]) return true;  // Shift took it out: it is not to be dragged, nor the others by it
        // The drag that starts here takes what is selected, with Shift too.
        p.drag_ = resize ? Drag::Resize : Drag::Move;
        p.dragNote_ = *hit;
        p.dragTick_ = at.x;
        p.dragPitch_ = pitch;
        p.deltaTick_ = p.deltaLength_ = 0;
        p.deltaPitch_ = 0;
        return true;
    }
    p.clear_selection();
    if (at.x >= 0.0 && at.x < double(p.length_)) {
        p.draft_ = SongRollNote{};
        p.draft_.tick = std::clamp(floored, std::int64_t{0}, std::max(std::int64_t{0}, p.length_ - snap));
        p.draft_.duration = std::max(std::int64_t{1}, std::min(snap, p.length_ - p.draft_.tick));
        p.draft_.pitch = pitch;
        p.draft_.velocity = p.velocity_;
        p.drag_ = Drag::Draw;
    }
    return true;
}

void MusicPanel::RollTool::drag(toolui::CanvasPoint at, bool ended, bool cancelled) {
    MusicPanel& p = *panel;
    const MusicHost* host = p.host_;
    if (cancelled || !host || !host->model) {
        p.drag_ = Drag::None;
        p.dragVelocity_ = -1;
        ++p.rollStamp_;
        return;
    }
    const std::int64_t snap = snap_ticks(p.snap_);
    const auto snapped = [snap](double ticks) {
        return static_cast<std::int64_t>(std::llround(ticks / double(snap))) * snap;
    };
    switch (p.drag_) {
        case Drag::Move: {
            const std::int64_t ticks = snapped(at.x - p.dragTick_);
            const int pitch = kPitches - 1 - static_cast<int>(std::floor(at.y / double(kRow))) - p.dragPitch_;
            if (ticks != p.deltaTick_ || pitch != p.deltaPitch_) ++p.rollStamp_;
            p.deltaTick_ = ticks;
            p.deltaPitch_ = pitch;
            break;
        }
        case Drag::Resize: {
            const SongRollNote& n = p.roll_.notes()[p.dragNote_];
            // Only once the pointer has left where it was pressed: a click keeps the length.
            const std::int64_t length =
                std::abs(at.x - p.dragTick_) * p.view_.zoomX < 1.0 ? 0 : snapped(at.x) - (n.tick + n.duration);
            if (length != p.deltaLength_) ++p.rollStamp_;
            p.deltaLength_ = length;
            break;
        }
        case Drag::Draw: {
            const std::int64_t end = static_cast<std::int64_t>(std::ceil(at.x / double(snap))) * snap;
            const std::int64_t room = std::max(std::int64_t{1}, p.length_ - p.draft_.tick);
            const std::int64_t duration = std::clamp(end - p.draft_.tick, std::min(snap, room), room);
            if (duration != p.draft_.duration) ++p.rollStamp_;
            p.draft_.duration = duration;
            break;
        }
        case Drag::Velocity: {
            const double laneTop = p.rollHeight_ - kVelocityLane;
            const int velocity = static_cast<int>(
                std::clamp(std::lround((1.0 - (at.y - p.view_.y - laneTop) / kVelocityLane) * 127.0), 1L, 127L));
            if (velocity != p.dragVelocity_) ++p.rollStamp_;
            p.dragVelocity_ = velocity;
            break;
        }
        case Drag::None: break;
    }
    if (!ended) return;
    const Drag was = p.drag_;
    if (was != Drag::None)
        p.commit_notes(*host, was == Drag::Draw     ? "Draw note"
                              : was == Drag::Move   ? "Move notes"
                              : was == Drag::Resize ? "Resize notes"
                                                    : "Set velocity");
    p.drag_ = Drag::None;
    p.dragVelocity_ = -1;
    ++p.rollStamp_;
}

// Space held over the roll or the grid pans it; let go without panning, it plays and stops as it does elsewhere.
bool MusicPanel::RollTool::space(const toolui::FieldInput& input) {
    if (input.key != toolui::UiKey::Space) return false;
    if (panel->host_) panel->toggle_play(*panel->host_);
    return true;
}

bool MusicPanel::GridTool::key(const toolui::FieldInput& input) {
    if (input.kind != toolui::FieldInput::Kind::Key || input.modifiers != 0 || input.key != toolui::UiKey::Space)
        return false;
    if (panel->host_) panel->toggle_play(*panel->host_);
    return true;
}

bool MusicPanel::RollTool::key(const toolui::FieldInput& input) {
    MusicPanel& p = *panel;
    if (input.kind != toolui::FieldInput::Kind::Key || input.modifiers != 0) return false;
    if (space(input)) return true;
    if (input.key != toolui::UiKey::Delete && input.key != toolui::UiKey::Backspace) return false;
    if (p.host_ && p.host_->canEdit && p.drag_ == Drag::None) p.delete_selected(*p.host_);
    return true;
}

void MusicPanel::draw_roll(toolui::CanvasPainter& painter) {
    ++rollsDrawn_;
    notesDrawn_ = 0;
    notesRead_ = 0;
    if (!host_ || !host_->model || !host_->model->doc()) return;
    const SongDoc& doc = *host_->model->doc();
    const toolui::CanvasTransform& t = painter.transform();
    const float s = painter.scale();
    const Vec2 size = painter.size_px();
    const toolui::CanvasRect seen = painter.visible();
    const float hair = std::max(1.0f, std::floor(s));
    const float gutter = kGutter * s, ruler = kRuler * s, lane = size.y - kVelocityLane * s;
    const float row = static_cast<float>(kRow * t.sy);
    const auto px = [&](double tick) { return t.to_px(toolui::CanvasPoint{tick, 0.0}).x; };
    const auto py = [&](int pitch) { return t.to_px(toolui::CanvasPoint{0.0, double(kPitches - 1 - pitch) * kRow}).y; };
    const int firstRow = std::clamp(static_cast<int>(std::floor(seen.y / double(kRow))), 0, kPitches - 1);
    const int lastRow = std::clamp(static_cast<int>(std::floor((seen.y + seen.h) / double(kRow))), 0, kPitches - 1);
    const int high = kPitches - 1 - firstRow, low = kPitches - 1 - lastRow;

    bool inScale[12];
    for (int c = 0; c < 12; ++c) inScale[c] = music_in_scale(doc, 60 + c);
    for (int pitch = low; pitch <= high; ++pitch) {
        const float y = py(pitch);
        if (black_key(pitch)) painter.px_box({gutter, y, size.x - gutter, row}, painter.color(ColorRole::Line, 0.35f));
        if (scale_ && !inScale[pitch % 12])
            painter.px_box({gutter, y, size.x - gutter, row}, painter.color(ColorRole::Line, 0.45f));
        else if (scale_ && pitch % 12 == doc.keyRoot)
            painter.px_box({gutter, y, size.x - gutter, row}, painter.color(ColorRole::Text, 0.06f));
        painter.px_line({gutter, y + row}, {size.x, y + row},
                        painter.color(pitch % 12 == 0 ? ColorRole::LineStrong : ColorRole::Line, 0.6f), hair);
    }

    const std::int64_t beat = doc.meter.beatTicks(), bar = doc.meter.barTicks();
    std::int64_t step = snap_ticks(snap_);
    for (const std::int64_t wider : {beat, bar, bar * 4, bar * 16, bar * 64})
        if (double(step) * t.sx < 6.0 * double(s)) step = wider;
    const std::int64_t from = std::max(std::int64_t{0}, static_cast<std::int64_t>(seen.x / double(step))) * step;
    for (std::int64_t tick = from; double(tick) <= seen.x + seen.w; tick += step) {
        const ColorRole color = tick % bar == 0    ? ColorRole::TextOff
                                : tick % beat == 0 ? ColorRole::LineStrong
                                                   : ColorRole::Line;
        painter.px_line({px(double(tick)), ruler}, {px(double(tick)), lane}, painter.color(color), hair);
    }
    const float end = px(double(length_));
    if (end < size.x)
        painter.px_box({std::max(gutter, end), ruler, size.x - std::max(gutter, end), lane - ruler},
                       painter.color(ColorRole::Surface, 0.75f));

    // The velocity lane's ground, before the notes are walked: its bars are drawn with them.
    painter.px_box({0.0f, lane, size.x, size.y - lane}, painter.color(ColorRole::Surface));
    painter.px_line({0.0f, lane}, {size.x, lane}, painter.color(ColorRole::LineStrong), hair);
    const auto& notes = roll_.notes();
    int barColumn = -1000000, barHeight = 0;
    const auto velocity_bar = [&](const SongRollNote& n, bool selected) {
        const float x = std::floor(px(double(n.tick)) + 2.0f * s);
        if (x < gutter || x > size.x) return;
        const int column = static_cast<int>(x);
        const int height = static_cast<int>(float(n.velocity) / 127.0f * (kVelocityLane - 4.0f) * s);
        // At most one bar in a column of pixels unless a taller or a selected one comes.
        if (column < barColumn + static_cast<int>(hair) && height <= barHeight && !selected) return;
        barColumn = column;
        barHeight = height;
        painter.px_box({x, size.y - float(height), 4.0f * s, float(height)},
                       painter.color(selected ? ColorRole::Selected : ColorRole::TextDim));
    };
    const auto note = [&](const SongRollNote& n, bool selected) {
        velocity_bar(n, selected);
        if (n.pitch < low || n.pitch > high) return;
        const float x = px(double(n.tick));
        const float w = std::max(2.0f * s, static_cast<float>(double(n.duration) * t.sx) - hair);
        const float y = py(n.pitch) + hair;
        const float h = std::max(2.0f, row - 2.0f * hair);
        const float alpha = 0.3f + 0.6f * float(std::clamp(n.velocity, 0, 127)) / 127.0f;
        painter.px_box({x, y, w, h},
                       selected ? painter.color(ColorRole::Selected) : painter.color(ColorRole::Text, alpha), 2.0f * s);
        if (n.accent) painter.px_box({x, y, std::min(w, 3.0f * s), h}, painter.color(ColorRole::Text), 1.0f * s);
        if (n.staccato && w > 6.0f * s)
            painter.px_dot({x + w - 3.0f * s, y + h * 0.5f}, 1.5f * s, painter.color(ColorRole::Surface));
        ++notesDrawn_;
    };
    const bool moving = drag_ == Drag::Move || drag_ == Drag::Resize || drag_ == Drag::Velocity;
    // From a few pixels left of what is in sight: the velocity bar of a note that starts there is wider than the note.
    notesRead_ = roll_.visit(seen.x, seen.x + seen.w, [&](std::size_t i) {
        if (!(moving && selected_[i])) note(notes[i], selected_[i] != 0);
    });
    if (moving) {
        const std::int64_t snap = snap_ticks(snap_);
        for (const std::size_t i : picked_) {
            SongRollNote n = notes[i];
            if (drag_ == Drag::Move) {
                n.tick =
                    std::clamp(n.tick + deltaTick_, std::int64_t{0}, std::max(std::int64_t{0}, length_ - n.duration));
                n.pitch = std::clamp(n.pitch + deltaPitch_, 0, kPitches - 1);
            } else if (drag_ == Drag::Resize) {
                const std::int64_t room = std::max(std::int64_t{1}, length_ - n.tick);
                n.duration = std::clamp(n.duration + deltaLength_, std::min(snap, room), room);
            } else if (dragVelocity_ > 0) {
                n.velocity = dragVelocity_;
            }
            note(n, true);
        }
    }
    if (drag_ == Drag::Draw) note(draft_, true);

    const float cursor = px(cursorTick_);
    if (cursor >= gutter) painter.px_line({cursor, ruler}, {cursor, lane}, painter.color(ColorRole::TextDim), hair);

    painter.px_box({0.0f, 0.0f, size.x, ruler}, painter.color(ColorRole::Surface));
    painter.px_line({0.0f, ruler}, {size.x, ruler}, painter.color(ColorRole::LineStrong), hair);
    toolui::CanvasTextLook dim;
    dim.color = ColorRole::TextDim;
    std::int64_t every = 1;
    while (double(bar * every) * t.sx < 32.0 * double(s) && every < (1 << 20)) every *= 2;
    for (std::int64_t n = std::max(std::int64_t{0}, static_cast<std::int64_t>(seen.x / double(bar))) / every * every;
         double(n * bar) <= seen.x + seen.w && n * bar <= length_; n += every) {
        const float x = px(double(n * bar));
        painter.px_line({x, 0.0f}, {x, ruler}, painter.color(ColorRole::LineStrong), hair);
        painter.px_text({x + 3.0f * s, 1.0f * s}, std::to_string(n + 1), dim);
    }
    painter.px_box({0.0f, ruler, gutter, lane - ruler}, painter.color(ColorRole::Surface));
    painter.px_line({gutter, 0.0f}, {gutter, size.y}, painter.color(ColorRole::LineStrong), hair);
    for (int pitch = low; pitch <= high; ++pitch) {
        const float y = py(pitch);
        if (y + row <= ruler || y >= lane) continue;
        if (black_key(pitch))
            painter.px_box({gutter - 14.0f * s, y + hair, 14.0f * s, row - 2.0f * hair},
                           painter.color(ColorRole::LineStrong));
        if (pitch % 12 == 0 || (scale_ && pitch % 12 == doc.keyRoot))
            painter.px_text({4.0f * s, y - 1.0f * s}, song_pitch_name(pitch), dim);
    }
    // The ruler and the lane stand over the key names.
    painter.px_box({0.0f, 0.0f, gutter, ruler}, painter.color(ColorRole::Surface));
}

std::optional<Vec2> MusicPanel::note_px(const toolui::Ui& ui, double tick, int pitch) const {
    const Rect r = ui.last_rect(rollId_);
    if (r.w <= 0.0f || r.h <= 0.0f) return std::nullopt;
    const float s = ui.scale();
    return Vec2{r.x + static_cast<float>((tick - view_.x) * view_.zoomX) * s,
                r.y + static_cast<float>(double(kPitches - 1 - pitch) * kRow + kRow * 0.5 - view_.y) * s};
}

std::optional<Vec2> MusicPanel::velocity_px(const toolui::Ui& ui, double tick, int velocity) const {
    const Rect r = ui.last_rect(rollId_);
    if (r.w <= 0.0f || r.h <= 0.0f) return std::nullopt;
    const float s = ui.scale();
    return Vec2{r.x + static_cast<float>((tick - view_.x) * view_.zoomX + 2.0) * s,
                r.y + r.h - (static_cast<float>(velocity) / 127.0f) * kVelocityLane * s};
}

// ---- The drum grid -----------------------------------------------------------------------------------------------------

void MusicPanel::declare_drums_tab(toolui::Ui& ui, const MusicHost& host) {
    MusicModel& m = *host.model;
    const std::vector<std::string> tracks = m.drum_tracks();
    if (tracks.empty()) {
        parts::note(ui, "no-drums", "editor.music.noDrums"_k, false, true);
        return;
    }
    if (!contains(tracks, drumTrack_)) drumTrack_ = tracks.front();
    std::vector<std::string> patterns = pattern_names(m, drumTrack_);
    if (!contains(patterns, drumPattern_)) drumPattern_ = patterns.empty() ? std::string() : patterns.front();
    const bool edit = host.canEdit;
    const auto action = [&](std::string_view key, const char* name, Text label, Text tip, bool possible,
                            Text limit = {}) {
        toolui::ButtonProps props;
        props.name = std::move(label);
        props.tooltip = std::move(tip);
        parts::off_when(props, edit, possible, std::move(limit));
        return button(ui, key, name, props);
    };
    ui.row("drum-row", parts::wrapping_row());
    if (choose(ui, "track", "mus:drumtrack", "editor.music.track"_k, tracks, drumTrack_, 110.0f, "editor.music.track"_k,
               true)) {
        patterns = pattern_names(m, drumTrack_);
        drumPattern_ = patterns.empty() ? std::string() : patterns.front();
    }
    choose(ui, "pattern", "mus:drumpattern", "editor.music.pattern"_k, patterns, drumPattern_, 110.0f,
           "editor.music.pattern"_k, true);
    if (action("new-pattern", "mus:new_drum_pattern", "editor.music.newPattern"_k, {}, true)) {
        const std::string name = m.free_name("groove", patterns);
        report(host, m.add_pattern(drumTrack_, name, 1, true));
        drumPattern_ = name;
    }
    if (action("remove-pattern", "mus:remove_drum_pattern", "editor.music.removePattern"_k, {}, !drumPattern_.empty(),
               "editor.music.noPattern"_k)) {
        report(host, m.remove_pattern(drumTrack_, drumPattern_));
        drumPattern_.clear();
    }
    ui.close();
    patterns = pattern_names(m, drumTrack_);
    if (!contains(patterns, drumPattern_)) drumPattern_ = patterns.empty() ? std::string() : patterns.front();
    const SongPattern* pat = m.pattern(drumTrack_, drumPattern_);
    if (!pat) {
        parts::note(ui, "no-pattern", "editor.music.noPattern"_k, false, true);
        return;
    }
    const std::string key = drumTrack_ + '\n' + drumPattern_;
    if (key != gridKey_ || gridDoc_ != m.doc_revision()) {
        gridKey_ = key;
        gridDoc_ = m.doc_revision();
        grid_ = music_drum_grid(*pat);
        ++gridStamp_;
    }
    if (!grid_) {
        parts::note(ui, "not-grid", "editor.music.notGrid"_k, false, true);
        if (action("empty-grid", "mus:empty_grid", "editor.music.emptyGrid"_k, {}, true)) {
            MusicDrumGrid empty;
            empty.bars = std::max(1, pat->bars);
            empty.lanes.emplace_back("kick", "");
            report(host, m.set_grid(drumTrack_, drumPattern_, empty, "Replace with a drum grid"));
        }
        return;
    }
    const SongMeter meter = m.doc()->meter;
    const MusicDrumGrid grid = *grid_;  // a press below changes the song, and grid_ with it
    steps_ = grid.total_steps(meter);
    perBar_ = grid.steps_per_bar(meter);
    perBeat_ = static_cast<int>(
        std::max<std::int64_t>(1, meter.beatTicks() / std::max<std::int64_t>(1, music_step_ticks(grid.step))));
    lanes_.clear();
    std::vector<std::string> free;
    for (const SongDrumLane& lane : song_drum_lanes()) {
        bool used = false;
        for (const auto& [name, steps] : grid.lanes) used = used || name == lane.name;
        if (used)
            lanes_.push_back(lane.name);
        else
            free.push_back(lane.name);
    }
    ui.row("grid-row", parts::wrapping_row());
    std::string step = grid.step;
    if (choose(ui, "step", "mus:drumstep", "editor.music.step"_k, {"8", "16", "32", "8t", "16t"}, step, 70.0f,
               "editor.music.stepTip"_k, edit)) {
        MusicDrumGrid other;
        other.step = step;
        other.bars = grid.bars;
        const std::int64_t before = music_step_ticks(grid.step), after = music_step_ticks(step);
        for (const auto& [lane, row] : grid.lanes) {
            other.lanes.emplace_back(lane, "");
            for (int i = 0; i < steps_; ++i) {
                const char c = grid.at(lane, i, meter);
                const std::int64_t tick = std::int64_t(i) * before;
                // A hit stays where the new grid has a cell for it.
                if (c != '.' && after > 0 && tick % after == 0)
                    other.set(lane, static_cast<int>(tick / after), c, meter);
            }
        }
        report(host, m.set_grid(drumTrack_, drumPattern_, other, "Change drum step"));
    }
    parts::note(ui, "bars", Text("editor.music.bars"_k, Json{{"n", grid.bars}}));
    const auto with_bars = [&](int bars, const char* label) {
        MusicDrumGrid other = grid;
        other.bars = bars;
        report(host, m.set_grid(drumTrack_, drumPattern_, other, label));
    };
    if (action("bars-minus", "mus:drumbars_minus", literal_text("-"), "editor.music.shorten"_k, grid.bars > 1,
               "editor.music.oneBar"_k))
        with_bars(grid.bars - 1, "Shorten drum pattern");
    if (action("bars-plus", "mus:drumbars_plus", literal_text("+"), "editor.music.lengthen"_k, grid.bars < kSongMaxBars,
               Text("editor.music.maxBars"_k, Json{{"n", kSongMaxBars}})))
        with_bars(grid.bars + 1, "Lengthen drum pattern");
    if (action("clear", "mus:drum_clear", "editor.music.clear"_k, {}, true)) {
        MusicDrumGrid other = grid;
        for (auto& [lane, row] : other.lanes) row.clear();
        report(host, m.set_grid(drumTrack_, drumPattern_, other, "Clear drum pattern"));
    }
    ui.close();
    if (steps_ <= 0) {
        parts::note(ui, "bad-step", Text("editor.music.badStep"_k, Json{{"step", grid.step}}), true, true);
        return;
    }
    declare_grid(ui, host, free);
}

void MusicPanel::declare_grid(toolui::Ui& ui, const MusicHost& host, const std::vector<std::string>& free) {
    MusicModel& m = *host.model;
    const bool edit = host.canEdit;
    gridId_ = ui.child_id("grid");
    const Rect last = ui.last_rect(gridId_);
    const float scale = ui.scale();
    const float width = last.w > 0.0f ? last.w / scale : 600.0f;
    const float cell =
        std::clamp((width - kLabelWidth - 24.0f) / static_cast<float>(std::max(1, steps_)), 10.0f, 34.0f);
    if (cell != cellWidth_) {
        cellWidth_ = cell;
        ++gridStamp_;
    }
    if (last.w <= 0.0f) ui.invalidate();

    toolui::CanvasViewProps props;
    props.name = "editor.music.grid"_k;
    props.model = &noItems_;
    props.view = &gridView_;
    props.axes = toolui::CanvasAxes::X;
    props.limits.minZoomX = props.limits.maxZoomX = 1.0;
    props.grid = false;
    props.movable = false;
    props.multiple = false;
    props.wheelZooms = false;
    props.tool = &gridTool_;
    props.underlay = [this](toolui::CanvasPainter& painter) { draw_grid(painter); };
    props.drawRevision = 1;
    props.tooltip = "editor.music.gridHint"_k;
    props.layout.height = kCellHeight * static_cast<float>(std::max<std::size_t>(1, lanes_.size()));
    props.layout.grow = 0.0f;
    props.layout.shrink = 0.0f;
    const double total = double(kLabelWidth) + double(cellWidth_) * steps_;
    props.constrain = [total, scale](toolui::CanvasView& view, Vec2 sizePx) {
        view.request = toolui::CanvasRequest::None;
        view.zoomX = view.zoomY = 1.0;
        view.x = std::clamp(view.x, 0.0, std::max(0.0, total - double(sizePx.x / scale)));
        view.y = 0.0;
    };
    std::optional<double> heard;
    if (host.preview && host.preview->playing() && host.preview->source())
        heard = m.pattern_tick(host.preview->source()->map, host.preview->position_frames(), drumTrack_, drumPattern_);
    const double ticks = static_cast<double>(std::max<std::int64_t>(1, music_step_ticks(grid_->step)));
    props.content = [this, heard, ticks](toolui::Ui& u, const toolui::CanvasTransform& transform) {
        if (!heard) return;
        const double x = double(kLabelWidth) + *heard / ticks * double(cellWidth_);
        draw_playhead(u, transform, x, u.last_rect(gridId_).h);
    };
    node("mus:drumgrid", gridId_);
    const toolui::CanvasViewResult result = toolui::canvas_view(ui, "grid", props);
    if (!grid_) return;  // a press changed the song into one this grid cannot show
    if (result.context && edit) {
        const int step = static_cast<int>(std::floor((result.context->at.x - kLabelWidth) / double(cellWidth_)));
        const int lane = static_cast<int>(std::floor(result.context->at.y / double(kCellHeight)));
        cycle_cell(host, lane, step, true);
    }
    parts::note(ui, "grid-hint", "editor.music.gridHint"_k, false, true);

    ui.row("lane-row", parts::wrapping_row());
    if (!free.empty()) {
        if (std::find(free.begin(), free.end(), newLane_) == free.end()) newLane_ = free.front();
        choose(ui, "new-lane", "mus:lane", "editor.music.lane"_k, free, newLane_, 110.0f, "editor.music.lane"_k, edit);
    }
    const auto action = [&](std::string_view key, const char* name, Text label, bool possible, Text limit) {
        toolui::ButtonProps made;
        made.name = std::move(label);
        parts::off_when(made, edit, possible, std::move(limit));
        return button(ui, key, name, made);
    };
    if (action("add-lane", "mus:add_lane", "editor.music.addLane"_k, !free.empty(), "editor.music.allLanes"_k)) {
        MusicDrumGrid other = *grid_;
        other.lanes.emplace_back(newLane_, "");
        report(host, m.set_grid(drumTrack_, drumPattern_, other, "Add drum lane " + newLane_));
    }
    if (action("remove-lane", "mus:remove_lane", "editor.music.removeLane"_k, grid_ && grid_->lanes.size() > 1,
               "editor.music.oneLane"_k)) {
        MusicDrumGrid other = *grid_;
        const std::string gone = other.lanes.back().first;
        other.lanes.pop_back();
        report(host, m.set_grid(drumTrack_, drumPattern_, other, "Remove drum lane " + gone));
    }
    std::vector<std::string> styles, tips;
    for (const SongDrumStyle& style : song_drum_styles()) {
        styles.push_back(style.name);
        tips.push_back(style.what);
    }
    if (drumStyle_.empty() && !styles.empty()) drumStyle_ = styles.front();
    choose(ui, "style", "mus:drum_style", "editor.music.style"_k, styles, drumStyle_, 120.0f, "editor.music.style"_k,
           edit, &tips);
    check(ui, "fill", "mus:drum_fill", "editor.music.fill"_k, drumFill_, "editor.music.fill"_k, edit);
    toolui::ButtonProps generate;
    generate.name = "editor.music.generate"_k;
    generate.tooltip = "editor.music.generateTip"_k;
    generate.enabled = edit;
    generate.reason = "editor.music.stopFirst"_k;
    if (button(ui, "generate", "mus:drum_generate", generate))
        report(host, m.generate("music.drums", {{"style", drumStyle_},
                                                {"bars", grid_ ? grid_->bars : 1},
                                                {"fill", drumFill_},
                                                {"track", drumTrack_},
                                                {"pattern", drumPattern_}}));
    ui.close();
}

void MusicPanel::cycle_cell(const MusicHost& host, int lane, int step, bool clear) {
    if (!grid_ || !host.model || !host.model->doc() || lane < 0 || lane >= static_cast<int>(lanes_.size()) ||
        step < 0 || step >= steps_)
        return;
    MusicModel& m = *host.model;
    const SongMeter meter = m.doc()->meter;
    MusicDrumGrid other = *grid_;
    const std::string& name = lanes_[static_cast<std::size_t>(lane)];
    const char now = other.at(name, step, meter);
    const char next = clear ? '.' : now == '.' ? 'x' : now == 'x' ? 'X' : now == 'X' ? 'o' : '.';
    if (next == now) return;
    other.set(name, step, next, meter);
    const MusicEditOutcome out =
        m.set_grid(drumTrack_, drumPattern_, other, "Drum " + name + " step " + std::to_string(step + 1));
    report(host, out);
    if (const SongPattern* pat = m.pattern(drumTrack_, drumPattern_)) grid_ = music_drum_grid(*pat);
    gridDoc_ = m.doc_revision();
    ++gridStamp_;
}

bool MusicPanel::GridTool::press(toolui::CanvasPoint at, std::uint8_t, int) {
    MusicPanel& p = *panel;
    const MusicHost* host = p.host_;
    if (!host || !host->canEdit) return true;
    if (at.x - p.gridView_.x < kLabelWidth) return true;
    p.cycle_cell(*host, static_cast<int>(std::floor(at.y / double(kCellHeight))),
                 static_cast<int>(std::floor((at.x - kLabelWidth) / double(p.cellWidth_))), false);
    return true;
}

void MusicPanel::draw_grid(toolui::CanvasPainter& painter) {
    ++gridsDrawn_;
    if (!grid_ || !host_ || !host_->model || !host_->model->doc()) return;
    const SongMeter meter = host_->model->doc()->meter;
    const toolui::CanvasTransform& t = painter.transform();
    const float s = painter.scale();
    const Vec2 size = painter.size_px();
    const toolui::CanvasRect seen = painter.visible();
    const float hair = std::max(1.0f, std::floor(s));
    const float w = cellWidth_ * s, h = kCellHeight * s;
    const int from = std::clamp(static_cast<int>((seen.x - kLabelWidth) / double(cellWidth_)), 0, steps_);
    const int to = std::clamp(static_cast<int>((seen.x + seen.w - kLabelWidth) / double(cellWidth_)) + 1, 0, steps_);
    for (std::size_t lane = 0; lane < lanes_.size(); ++lane) {
        const float y = static_cast<float>(lane) * h;
        if (y >= size.y) break;
        for (int step = from; step < to; ++step) {
            const float x = t.to_px(toolui::CanvasPoint{kLabelWidth + double(cellWidth_) * step, 0.0}).x;
            const bool shaded = (step / perBeat_) % 2 == 0;
            painter.px_box({x + hair, y + hair, w - 2.0f * hair, h - 2.0f * hair},
                           painter.color(ColorRole::Line, shaded ? 0.7f : 0.35f), 2.0f * s);
            const char c = grid_->at(lanes_[lane], step, meter);
            if (c == '.') continue;
            const float inset = c == 'X' ? 2.0f * s : c == 'o' ? std::min(6.0f * s, w * 0.3f) : 3.0f * s;
            painter.px_box({x + inset, y + inset, std::max(2.0f, w - 2.0f * inset), h - 2.0f * inset},
                           painter.color(ColorRole::Text, c == 'X'   ? 1.0f
                                                          : c == 'o' ? 0.45f
                                                                     : 0.75f),
                           2.0f * s);
        }
    }
    if (perBar_ > 0) {
        for (int step = from / perBar_ * perBar_; step <= to; step += perBar_) {
            const float x = t.to_px(toolui::CanvasPoint{kLabelWidth + double(cellWidth_) * step, 0.0}).x;
            painter.px_line({x, 0.0f}, {x, size.y}, painter.color(ColorRole::TextDim), hair);
        }
    }
    painter.px_box({0.0f, 0.0f, kLabelWidth * s, size.y}, painter.color(ColorRole::Surface));
    toolui::CanvasTextLook look;
    look.color = ColorRole::TextDim;
    for (std::size_t lane = 0; lane < lanes_.size(); ++lane)
        painter.px_text({4.0f * s, static_cast<float>(lane) * h + 4.0f * s}, lanes_[lane], look);
}

std::optional<Vec2> MusicPanel::drum_px(const toolui::Ui& ui, const std::string& lane, int step) const {
    const Rect r = ui.last_rect(gridId_);
    const auto found = std::find(lanes_.begin(), lanes_.end(), lane);
    if (r.w <= 0.0f || found == lanes_.end()) return std::nullopt;
    const float s = ui.scale();
    const float row = static_cast<float>(found - lanes_.begin());
    return Vec2{r.x + (kLabelWidth + (static_cast<float>(step) + 0.5f) * cellWidth_ - float(gridView_.x)) * s,
                r.y + (row + 0.5f) * kCellHeight * s};
}

}  // namespace fa::editor
