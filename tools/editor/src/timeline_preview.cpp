#include "timeline_preview.h"

#include <algorithm>
#include <cmath>

#include "anim_model.h"
#include "fa/audio/audio.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa::editor {

namespace {

// The channel a spelled field names ("rotation.z" -> "rotation", 2), -1 when it names the whole field.
std::pair<std::string, int> split_field(const std::string& spelled) {
    const std::size_t dot = spelled.find('.');
    if (dot == std::string::npos) return {spelled, -1};
    const std::string c = spelled.substr(dot + 1);
    int ch = -1;
    if (c == "x" || c == "r") ch = 0;
    if (c == "y" || c == "g") ch = 1;
    if (c == "z" || c == "b") ch = 2;
    if (c == "w" || c == "a") ch = 3;
    return {spelled.substr(0, dot), ch};
}

// Puts back the rest values the pose replaced (the entities that are gone are skipped).
void restore_rest(World& w, const std::vector<CutscenePreview::Saved>& saved) {
    for (const CutscenePreview::Saved& sv : saved) {
        const Entity e = w.find_by_id(sv.entityId);
        if (e.is_null() || !w.alive(e)) continue;
        void* obj = w.get(e, *sv.type);
        if (!obj) continue;
        if (sv.stepped) {
            (void)field_from_json(*sv.info, obj, sv.restJson);
        } else {
            float* p = static_cast<float*>(sv.info->ptr(obj));
            if (sv.channel >= 0)
                p[sv.channel] = sv.rest[0];
            else
                for (int k = 0; k < sv.channels; ++k) p[k] = sv.rest[std::size_t(k)];
        }
    }
}

}  // namespace

std::optional<Json> live_value(World& w, Entity e, const std::string& component, const std::string& spelled) {
    const TypeInfo* type = TypeRegistry::global().find(component);
    if (!type || e.is_null() || !w.alive(e)) return std::nullopt;
    const auto [name, channel] = split_field(spelled);
    const FieldInfo* f = type->field(name);
    void* obj = w.get(e, *type);
    if (!f || !obj) return std::nullopt;
    if (channel >= 0) return Json(double(static_cast<float*>(f->ptr(obj))[channel]));
    return field_to_json(*f, obj);
}

bool CutscenePreview::seek(double t, double duration) {
    t = std::clamp(clip_round_time(t), 0.0, std::max(0.0, duration));
    active = true;
    if (t == playhead && posed && !dirty) return false;
    const bool jump = t != playhead && sound.running;
    playhead = t;
    dirty = true;
    return jump;
}

void CutscenePreview::pose(World& w, Entity root, const TimelineDoc& doc) {
    dirty = false;
    if (posed && posedGeneration != w.scene_generation()) {  // the world was replaced: what was saved is not in it
        saved.clear();
        posed = false;
    }
    restore_rest(w, saved);  // a track that stopped driving a field leaves it at rest
    const TimelineSample sample = sample_timeline(doc, playhead);
    posedFields = 0;
    for (const TimelinePropertyValue& pv : sample.properties) {
        if (pv.track < 0 || std::size_t(pv.track) >= doc.tracks.size()) continue;
        const TimelineTrack& tr = doc.tracks[std::size_t(pv.track)];
        const ClipTrack& ct = tr.property;
        if (!ct.type || !ct.info) continue;
        const Result<Entity> ent = resolve_timeline_entity(w, root, tr.entity);
        if (!ent.ok()) continue;
        void* obj = w.get(*ent, *ct.type);
        if (!obj) continue;
        const std::string id = w.id_of(*ent);
        const bool known = std::any_of(saved.begin(), saved.end(), [&](const Saved& sv) {
            return sv.entityId == id && sv.component == ct.component && sv.spelled == ct.spelled;
        });
        if (!known) {
            Saved sv;
            sv.entityId = id;
            sv.component = ct.component;
            sv.spelled = ct.spelled;
            sv.type = ct.type;
            sv.info = ct.info;
            sv.stepped = ct.stepped;
            sv.channel = ct.channel;
            sv.channels = std::clamp(ct.channels, 1, 4);
            if (ct.stepped) {
                sv.restJson = field_to_json(*ct.info, obj);
            } else {
                const float* p = static_cast<const float*>(ct.info->ptr(obj));
                if (ct.channel >= 0)
                    sv.rest[0] = p[ct.channel];
                else
                    for (int k = 0; k < sv.channels; ++k) sv.rest[std::size_t(k)] = p[k];
            }
            saved.push_back(std::move(sv));
        }
        if (ct.stepped) {
            if (pv.raw) (void)field_from_json(*ct.info, obj, *pv.raw);
        } else {
            float* p = static_cast<float*>(ct.info->ptr(obj));
            if (ct.channel >= 0)
                p[ct.channel] = pv.value[0];
            else
                for (int k = 0; k < std::clamp(ct.channels, 1, 4); ++k) p[k] = pv.value[std::size_t(k)];
        }
        ++posedFields;
    }
    posed = true;
    posedGeneration = w.scene_generation();
}

bool CutscenePreview::unpose(World* world) {
    if (!posed) return false;
    posed = false;
    if (world && posedGeneration == world->scene_generation()) restore_rest(*world, saved);
    saved.clear();
    posedFields = 0;
    return true;
}

// The mixer cannot start a music file in the middle, so pressing Play inside a music item plays the file from its
// beginning. Song files are not played.
void CutscenePreview::step_sound(Audio& audio, const TimelineDoc& doc, double from, double dt, bool loop) {
    if (!sound.running) sound.note.clear();
    const TimelineStep st = step_timeline(doc, from, dt, loop, !sound.running);
    sound.running = true;
    for (const TimelineFire& f : st.fires) {
        if (f.track < 0 || std::size_t(f.track) >= doc.tracks.size()) continue;
        const TimelineTrack& tr = doc.tracks[std::size_t(f.track)];
        if (tr.kind != TimelineTrackKind::Sound || f.item < 0 || std::size_t(f.item) >= tr.items.size()) continue;
        const TimelineItem& it = tr.items[std::size_t(f.item)];
        PlayParams pp;
        pp.volume = it.volume;
        pp.bus = it.bus;
        ++soundFires;
        const VoiceId v = audio.play(it.file, pp);
        if (v != 0) {
            std::erase_if(sound.voices,
                          [&](VoiceId old) { return !audio.is_playing(old); });  // only what still sounds is kept
            sound.voices.push_back(v);
        } else {
            sound.note = "The preview could not play the sound '" + it.file + "'.";
        }
    }
    if (st.wraps > 0 && !sound.musicFile.empty()) {  // a lap: the music item starts over
        audio.stop_music(0.0f);
        sound.musicFile.clear();
        sound.musicTrack = sound.musicItem = -1;
    }
    const TimelineSample sample = sample_timeline(doc, st.time);
    if (!sample.music.empty()) {
        const TimelineMusicState& m = sample.music.front();
        if (m.track >= 0 && std::size_t(m.track) < doc.tracks.size() && m.item >= 0 &&
            std::size_t(m.item) < doc.tracks[std::size_t(m.track)].items.size()) {
            const TimelineItem& it = doc.tracks[std::size_t(m.track)].items[std::size_t(m.item)];
            const float gain = std::clamp(float(m.gain), 0.0f, 1.0f);
            if (it.file.ends_with(".song.json")) {
                sound.note = "The preview does not play songs ('" + it.file + "'): the game does.";
            } else if (sound.musicTrack != m.track || sound.musicItem != m.item) {
                audio.play_music(it.file, gain, 0.0f, false);
                sound.musicFile = it.file;
                sound.musicTrack = m.track;
                sound.musicItem = m.item;
                sound.musicGain = gain;
                ++musicStarts;
            } else if (std::fabs(gain - sound.musicGain) > 0.002f) {  // the same file again only retunes its volume
                audio.play_music(it.file, gain, 0.0f, false);
                sound.musicGain = gain;
            }
        }
    } else if (!sound.musicFile.empty()) {
        audio.stop_music(0.0f);
        sound.musicFile.clear();
        sound.musicTrack = sound.musicItem = -1;
    }
}

void CutscenePreview::stop_sound(Audio* audio, bool letSoundsFinish) {
    if (audio) {
        if (!letSoundsFinish)
            for (const VoiceId v : sound.voices)
                if (audio->is_playing(v)) audio->stop(v);
        if (!sound.musicFile.empty()) audio->stop_music(0.0f);
    }
    std::string note = std::move(sound.note);  // what could not play stays on screen until the next Play
    sound = Sound{};
    sound.note = std::move(note);
}

}  // namespace fa::editor
