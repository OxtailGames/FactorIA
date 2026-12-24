#include "validate_anim.h"

#include <algorithm>
#include <format>
#include <map>
#include <string>
#include <vector>

#include "fa/audio/analysis.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_motion_db.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/anim_layers.h"
#include "fa/scene/components.h"
#include "fa/scene/feel.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/sprite_animator.h"

namespace fa::validate_detail {

namespace {

void collect_pointers(const Json& entity, const std::string& pointer, std::map<std::string, std::string>& out) {
    if (!entity.is_object()) return;
    if (entity.contains("id") && entity["id"].is_string()) out.emplace(entity["id"].get<std::string>(), pointer);
    if (entity.contains("children") && entity["children"].is_array()) {
        int i = 0;
        for (const Json& c : entity["children"]) collect_pointers(c, pointer + "/children/" + std::to_string(i++), out);
    }
}

std::vector<std::string> project_files_ending(std::string_view suffix) {
    std::vector<std::string> out;
    for (const std::string& f : fs::list(".", true, ".json")) {
        if (!ends_with(to_lower(f), suffix)) continue;
        const std::vector<std::string> parts = split(f, '/');
        bool skip = false;
        for (std::size_t i = 0; i + 1 < parts.size(); ++i)
            if ((!parts[i].empty() && parts[i][0] == '.') || parts[i] == "node_modules" ||
                (i == 0 && parts[i] == "build"))
                skip = true;
        if (!skip) out.push_back(f);
    }
    return out;
}

std::vector<std::string> project_clip_files() { return project_files_ending(".anim.json"); }

// True when a prefab ends itself without a `lifetime`: it carries a Script (which can destroy it), a ParticleEmitter with `autoDestroy`
// or a Vfx with `autoDestroy`, in the prefab itself, in a child, or in a prefab it instances (`{"prefab": "prefabs/x.prefab.json"}`, followed
// up to 8 levels, a cycle ends the walk). Anything else lives as long as the scene unless the spawn action gives a `lifetime`. Read from the files, no scene.
bool prefab_ends_itself(const Json& node, std::vector<std::string>& stack) {
    if (node.is_array()) {
        for (const Json& n : node)
            if (prefab_ends_itself(n, stack)) return true;
        return false;
    }
    if (!node.is_object()) return false;
    if (const auto comps = node.find("components"); comps != node.end() && comps->is_object()) {
        if (comps->contains("Script")) return true;
        for (const char* type : {"ParticleEmitter", "Vfx"}) {
            const auto c = comps->find(type);
            if (c != comps->end() && c->is_object() && c->value("autoDestroy", false)) return true;
        }
    }
    if (const auto inst = node.find("prefab"); inst != node.end() && inst->is_string() && stack.size() < 8) {
        const std::string path = inst->get<std::string>();
        if (std::find(stack.begin(), stack.end(), path) == stack.end()) {
            if (auto nested = load_json_file(path); nested.ok()) {
                stack.push_back(path);
                const bool ends = prefab_ends_itself(*nested, stack);
                stack.pop_back();
                if (ends) return true;
            }
        }
    }
    for (auto it = node.begin(); it != node.end(); ++it)
        if ((it.key() == "children" || it.key() == "entity" || it.key() == "entities") &&
            prefab_ends_itself(*it, stack))
            return true;
    return false;
}

bool prefab_ends_itself(const Json& node, const std::string& path) {
    std::vector<std::string> stack{path};
    return prefab_ends_itself(node, stack);
}

// The files a clip event's game feel actions name (a spawn's prefab, a sound's path) must exist, and a spawn that never ends is a
// warning. `event` is the event object, `pointer` its place in `file`.
void check_feel_files(const std::string& file, const std::string& pointer, const Json& event,
                      ValidationReport& report) {
    if (!event.is_object() || !event.contains("feel")) return;
    const Json& feel = event["feel"];
    std::size_t index = 0;
    auto one = [&](const Json& action) {
        const std::string ap = feel.is_array() ? pointer + "/feel/" + std::to_string(index) : pointer + "/feel";
        ++index;
        if (!action.is_object()) return;
        const std::string kind = action.value("action", std::string());
        const char* key = kind == "spawn" ? "prefab" : kind == "sound" ? "path" : nullptr;
        if (!key || !action.contains(key) || !action[key].is_string()) return;
        const std::string path = action[key].get<std::string>();
        if (path.empty()) return;
        // A sound is found as the audio system finds it: an export replaces assets/x.wav by assets/x.wav.qoa, and the game still plays "assets/x.wav".
        if (kind == "spawn" ? fs::exists(path) : !resolve_audio_path(path).empty()) {
            if (kind != "spawn") return;
            const auto life = action.find("lifetime");
            if (life != action.end() && life->is_number() && life->get<double>() > 0.0) return;
            auto prefab = load_json_file(path);
            if (prefab.ok() && prefab_ends_itself(*prefab, path)) return;
            report.warnings.push_back(
                {file, ap + "/prefab",
                 std::format(
                     "the spawn of '{}' has no `lifetime` and the prefab has no Script or autoDestroy particles or "
                     "effect to end it: every time the event fires an effect stays for the rest of the scene",
                     path),
                 "Add \"lifetime\": 0.5 (seconds) to the action, or end the effect from a script or with "
                 "ParticleEmitter.autoDestroy."});
            return;
        }
        std::vector<std::string> existing;
        if (kind == "spawn") {
            for (const std::string& f : fs::list(".", true, ".json"))
                if (ends_with(to_lower(f), ".prefab.json")) existing.push_back(f);
        } else {
            for (const char* ext : {".wav", ".ogg", ".mp3", ".qoa"})
                for (const std::string& f : fs::list(".", true, ext)) existing.push_back(f);
        }
        report.errors.push_back({file, ap + "/" + key,
                                 std::format("the {} '{}' does not exist. {}", kind == "spawn" ? "prefab" : "sound",
                                             path, did_you_mean(path, existing)),
                                 kind == "spawn"
                                     ? "Name an existing prefab (prefabs/*.prefab.json)."
                                     : "Name an existing sound file of the project (audio/*.wav, .ogg, .mp3)."});
    };
    if (feel.is_array()) {
        for (const Json& a : feel) one(a);
    } else {
        one(feel);
    }
}

// Clip events written inside scenes and prefabs: the `events` of an Animator ({clip, time, name?, feel?}) and of a SpriteAnimator
// ({frame, clip?, name?, data?, feel?}) are checked like the ones of a clip file, and the files their actions name must exist.
void check_inline_events(const std::string& file, const World& world, const Json& source, ValidationReport& report) {
    std::map<std::string, std::string> pointers;
    if (source.is_object()) {
        if (source.contains("entities") && source["entities"].is_array()) {
            int i = 0;
            for (const Json& e : source["entities"]) collect_pointers(e, "/entities/" + std::to_string(i++), pointers);
        }
        if (source.contains("entity")) collect_pointers(source["entity"], "/entity", pointers);
    }
    auto base_of = [&](Entity e) {
        auto at = pointers.find(world.id_of(e));
        return at == pointers.end() ? std::string() : at->second;
    };
    for (Entity e : world.entities_with(TypeRegistry::global().of<Animator>())) {
        const Animator* an = world.get<Animator>(e);
        if (!an || an->events.is_null() || (an->events.is_array() && an->events.empty())) continue;
        const std::string base = base_of(e) + "/components/Animator/events";
        const std::vector<ClipIssue> issues = check_animator_events(an->events, base);
        for (const ClipIssue& p : issues)
            report.errors.push_back({file, p.pointer, "Animator '" + world.id_of(e) + "': " + p.message, p.hint});
        if (issues.empty())
            for (std::size_t i = 0; i < an->events.size(); ++i)
                check_feel_files(file, base + "/" + std::to_string(i), an->events[i], report);
    }
    for (Entity e : world.entities_with(TypeRegistry::global().of<SpriteAnimator>())) {
        const SpriteAnimator* sa = world.get<SpriteAnimator>(e);
        if (!sa || !sa->events.is_array() || sa->events.empty()) continue;
        const std::string base = base_of(e) + "/components/SpriteAnimator/events";
        const Sprite* sprite = world.get<Sprite>(e);
        const auto sheet = sprite && !sprite->texture.empty() ? assets::sheet(sprite->texture) : nullptr;
        const std::vector<ClipIssue> issues = check_sprite_events(sa->events, base, sheet);
        for (const ClipIssue& p : issues)
            report.errors.push_back({file, p.pointer, "SpriteAnimator '" + world.id_of(e) + "': " + p.message, p.hint});
        if (issues.empty())
            for (std::size_t i = 0; i < sa->events.size(); ++i)
                check_feel_files(file, base + "/" + std::to_string(i), sa->events[i], report);
    }
}

// The glTF an Animator plays: its `model`, else the mesh of the MeshRenderer on the same entity ("" when it has none).
std::string animator_model(const World& world, Entity e, const Animator& an) {
    if (!an.model.empty()) return an.model;
    if (const MeshRenderer* mr = world.get<MeshRenderer>(e)) {
        const std::string lower = to_lower(mr->mesh);
        if (ends_with(lower, ".glb") || ends_with(lower, ".gltf")) return mr->mesh;
    }
    return {};
}

// An Animator on a glTF: its `clips` are 3D bone clips (docs/ANIMATION.md, "3D bone clips"). Each file must exist, be a 3D clip and
// name bones the model has.
void check_bone_clips(const std::string& file, const World& world, Entity e, const Animator& an,
                      const std::string& model, const Json&, const std::map<std::string, std::string>& pointers,
                      std::set<std::string>& named, const std::vector<std::string>& existing, ValidationReport& report,
                      const ImportLimits& limits) {
    auto at = pointers.find(world.id_of(e));
    const std::string entityPointer = at == pointers.end() ? std::string() : at->second;
    const std::string who = "'" + world.id_of(e) + "'";
    std::shared_ptr<const SkeletonAsset> skeleton;
    if (fs::exists(model)) {
        auto sk = load_skeleton(model, limits);
        if (sk.ok()) skeleton = *sk;
    }
    for (auto it = an.clips.begin(); it != an.clips.end(); ++it) {
        const std::string pointer =
            entityPointer.empty() ? std::string() : entityPointer + "/components/Animator/clips/" + it.key();
        if (!it.value().is_string() || it.value().get<std::string>().empty()) {
            report.errors.push_back({file, pointer,
                                     "Animator clip '" + it.key() + "' of " + who +
                                         " must be the path of a clip file, got " + describe_json_value(it.value()) +
                                         ".",
                                     "Example: \"" + it.key() + "\": \"anim/" + it.key() +
                                         ".anim.json\". anim3d.generate or anim3d.create makes one for a rig."});
            continue;
        }
        const std::string path = it.value().get<std::string>();
        named.insert(path);
        if (!fs::exists(path)) {
            report.errors.push_back(
                {file, pointer,
                 "Animator clip '" + it.key() + "' of " + who + " names '" + path + "', which does not exist. " +
                     did_you_mean(path, existing),
                 "Create it with anim3d.generate {rig, kind, out} or anim3d.create, or fix the path."});
            continue;
        }
        auto text = fs::read_text(path);
        if (!text.ok()) continue;
        auto json = parse_json(*text, path);
        if (!json.ok() || !is_anim3d_json(*json)) continue;  // reported on the clip file itself
        auto clip = load_anim3d(path);
        if (!clip.ok() || !skeleton) continue;
        const Rig3D rig = make_rig3d(*skeleton, 0);
        for (const ClipIssue& p : check_anim3d_rig(**clip, rig))
            report.errors.push_back(
                {file, pointer, "Clip '" + it.key() + "' (" + path + ") on " + who + ": " + p.message, p.hint});
    }
}

}  // namespace

void check_animator_clips(const std::string& file, const World& world, const Json& source, std::set<std::string>& named,
                          ValidationReport& report, const ImportLimits& limits) {
    std::map<std::string, std::string> pointers;
    if (source.is_object()) {
        if (source.contains("entities") && source["entities"].is_array()) {
            int i = 0;
            for (const Json& e : source["entities"]) collect_pointers(e, "/entities/" + std::to_string(i++), pointers);
        }
        if (source.contains("entity")) collect_pointers(source["entity"], "/entity", pointers);
    }
    check_inline_events(file, world, source, report);
    const TypeInfo* type = TypeRegistry::global().of<Animator>();
    const std::vector<std::string> existing = project_clip_files();
    for (Entity e : world.entities_with(type)) {
        const Animator* an = world.get<Animator>(e);
        if (!an || !an->clips.is_object() || an->clips.empty()) continue;
        if (const std::string model = animator_model(world, e, *an); !model.empty()) {
            check_bone_clips(file, world, e, *an, model, source, pointers, named, existing, report, limits);
            continue;
        }
        if (const MeshRenderer* mr = world.get<MeshRenderer>(e); mr && !mr->mesh.empty())
            continue;  // a model animates it
        auto at = pointers.find(world.id_of(e));
        const std::string entityPointer = at == pointers.end() ? std::string() : at->second;
        const std::string who = "'" + world.id_of(e) + "'";
        for (auto it = an->clips.begin(); it != an->clips.end(); ++it) {
            const std::string pointer =
                entityPointer.empty() ? std::string() : entityPointer + "/components/Animator/clips/" + it.key();
            if (!it.value().is_string() || it.value().get<std::string>().empty()) {
                report.errors.push_back({file, pointer,
                                         "Animator clip '" + it.key() + "' of " + who +
                                             " must be the path of a clip file, got " +
                                             describe_json_value(it.value()) + ".",
                                         "Example: \"" + it.key() + "\": \"anim/" + it.key() +
                                             ".anim.json\". anim.create_clip makes one."});
                continue;
            }
            const std::string path = it.value().get<std::string>();
            named.insert(path);
            if (!fs::exists(path)) {
                report.errors.push_back({file, pointer,
                                         "Animator clip '" + it.key() + "' of " + who + " names '" + path +
                                             "', which does not exist. " + did_you_mean(path, existing),
                                         "Create it with anim.create_clip {path, duration}, or fix the path."});
                continue;
            }
            auto clip = load_anim_clip(path);
            if (!clip.ok()) continue;  // reported on the clip file itself, with the pointer inside it
            std::vector<ClipIssue> problems = check_clip_paths(world, e, **clip);
            for (const ClipIssue& p : problems)
                report.errors.push_back(
                    {file, pointer, "Clip '" + it.key() + "' (" + path + ") on " + who + ": " + p.message, p.hint});
            for (const ClipTrack& tr : (*clip)->tracks) {
                auto part = resolve_clip_path(world, e, tr.path);
                if (part.ok() && tr.type && !world.get(*part, *tr.type))
                    report.errors.push_back({file, pointer,
                                             "Clip '" + it.key() + "' (" + path + ") on " + who + ": the part '" +
                                                 (tr.path.empty() ? world.id_of(e) : tr.path) + "' has no " +
                                                 tr.component + " component, so the track " + tr.component + "." +
                                                 tr.spelled + " drives nothing.",
                                             "Add the component to that part, or change the track's component."});
            }
        }
    }
}

namespace {

// One problem of a graph, once: the same graph file is checked for every Animator that names it.
void report_graph_issue(ValidationReport& report, const AnimGraphIssue& issue, const std::string& file,
                        const std::string& pointer, const std::string& who) {
    std::vector<ValidationIssue>& out = issue.warning ? report.warnings : report.errors;
    const std::string message = who.empty() ? issue.message : who + ": " + issue.message;
    for (const ValidationIssue& v : out)
        if (v.file == file && v.pointer == pointer && v.message == message) return;
    out.push_back({file, pointer, message, issue.hint});
}

// Reads a graph file; false when it cannot be merged (what is wrong is reported by check_anim_graph_files).
bool read_graph(const std::string& path, AnimGraphAsset& out) {
    if (!fs::exists(path)) return false;
    auto text = fs::read_text(path);
    if (!text.ok()) return false;
    auto json = parse_json(*text, path);
    if (!json.ok()) return false;
    out.path = path;
    for (const AnimGraphIssue& issue : parse_anim_graph(*json, out))
        if (!issue.warning) return false;
    return true;
}

// What only the clip files of a 3D Animator can tell: the graph file's `markers` of a clip lie inside it, and the clips
// of a blend all loop or none does (unless the state has `loop`).
void check_blend_clips(const std::string& file, const World& world, Entity e, const Animator& an,
                       const AnimGraphAsset* graph, const SkeletonAsset& skeleton, const std::string& base,
                       ValidationReport& report) {
    Json params, states, transitions;
    merge_anim_graph(graph, an.params, an.states, an.transitions, params, states, transitions);
    // Every state with a `blend`, those of a machine inside another one too.
    std::vector<std::pair<std::string, const Json*>> blendStates;
    for (const std::string& path : anim_state_paths(states))
        if (const Json* state = anim_find_state(states, path); state && state->contains("blend"))
            blendStates.emplace_back(path, state);
    const bool blends = !blendStates.empty();
    if (!blends && !(graph && graph->markers.is_object() && !graph->markers.empty())) return;
    const std::string who = "Animator '" + world.id_of(e) + "'";
    // Each clip's `loop` (-1: the file says nothing, as a glTF does) and length, the clip files over the model's own.
    std::map<std::string, std::pair<int, float>> clips;
    for (const AnimClip& clip : skeleton.clips) clips[clip.name] = {clip.loop, clip.duration};
    if (an.clips.is_object())
        for (auto it = an.clips.begin(); it != an.clips.end(); ++it) {
            if (!it.value().is_string() || !fs::exists(it.value().get<std::string>())) continue;
            if (auto clip = load_anim3d(it.value().get<std::string>()); clip.ok())
                clips[it.key()] = {(*clip)->loop ? 1 : 0, (*clip)->duration};
        }
    for (const auto& [path, state] : blendStates) {
        if (state->contains("loop")) continue;
        AnimBlendDef def;
        read_anim_blend((*state)["blend"], "", def);
        std::string looping, once;
        for (const AnimBlendPoint& point : def.points)
            if (const auto clip = clips.find(point.clip); clip != clips.end()) {
                if (clip->second.first == 1) looping = point.clip;
                if (clip->second.first == 0) once = point.clip;
            }
        if (looping.empty() || once.empty()) continue;
        // Inline states replace those of the graph file by their name at the top level.
        const bool inlined = an.states.is_object() && an.states.contains(path.substr(0, path.find('/')));
        std::string pointer = "/states/";
        for (const char c : path)
            if (c == '/')
                pointer += "/states/";
            else
                pointer += c;
        report.errors.push_back(
            {inlined ? file : an.graph, (inlined ? base : std::string()) + pointer + "/blend/points",
             std::format("{}: the blend of state '{}' mixes '{}', which loops, with '{}', which does not.", who, path,
                         looping, once),
             "Give every clip of the blend the same `loop`, or say it on the state: \"loop\": true."});
    }
    if (graph && graph->markers.is_object())
        for (auto it = graph->markers.begin(); it != graph->markers.end(); ++it) {
            const auto clip = clips.find(it.key());
            if (clip == clips.end() || !it->is_array()) continue;
            for (std::size_t i = 0; i < it->size(); ++i) {
                const Json& marker = (*it)[i];
                const auto time = marker.is_object() ? marker.find("time") : marker.end();
                if (time == marker.end() || !time->is_number()) continue;
                if (time->get<double>() <= double(clip->second.second) + 1e-6) continue;
                report.warnings.push_back(
                    {an.graph, "/markers/" + it.key() + "/" + std::to_string(i) + "/time",
                     std::format("The marker is after the end of '{}' ({} s).", it.key(), clip->second.second),
                     "Give it a time inside the clip, in seconds from its start."});
            }
        }
    if (blends && world.get<MotionMatcher>(e))
        report.warnings.push_back(
            {file, base,
             who + " has blend states and the entity a MotionMatcher: the MotionMatcher writes the pose, so the "
                   "blends do not show.",
             "Remove the MotionMatcher, or the blend states."});
}

// Where the layer called `name` is in a `layers` array; -1 when it is not there.
int layer_index(const Json& layers, const std::string& name) {
    if (!layers.is_array()) return -1;
    for (std::size_t i = 0; i < layers.size(); ++i) {
        if (!layers[i].is_object()) continue;
        const auto n = layers[i].find("name");
        const bool named = n != layers[i].end() && n->is_string() && !n->get_ref<const std::string&>().empty();
        if (named ? n->get_ref<const std::string&>() == name : "layer" + std::to_string(i) == name) return int(i);
    }
    return -1;
}

// The names in Animator.clips of the clip files that are additive (their keys are differences).
std::set<std::string> additive_clip_names(const Animator& an) {
    std::set<std::string> out;
    if (!an.clips.is_object()) return out;
    for (auto it = an.clips.begin(); it != an.clips.end(); ++it) {
        if (!it.value().is_string() || !fs::exists(it.value().get<std::string>())) continue;
        if (auto clip = load_anim3d(it.value().get<std::string>()); clip.ok() && (*clip)->is_additive())
            out.insert(it.key());
    }
    return out;
}

// The clips the states of a machine play, by their `clip` or the points of their `blend`.
std::set<std::string> clips_of_states(const Json& states) {
    std::set<std::string> out;
    for (const std::string& path : anim_state_paths(states)) {
        const Json* state = anim_find_state(states, path);
        if (!state || !state->is_object()) continue;
        if (const auto blend = state->find("blend"); blend != state->end()) {
            AnimBlendDef def;
            read_anim_blend(*blend, "", def);
            for (const AnimBlendPoint& point : def.points) out.insert(point.clip);
        } else if (const auto clip = state->find("clip"); clip != state->end() && clip->is_string()) {
            out.insert(clip->get<std::string>());
        }
    }
    return out;
}

// An additive clip played where a pose is expected.
void warn_additive_as_pose(const std::set<std::string>& played, const std::set<std::string>& additive,
                           const std::string& file, const std::string& pointer, const std::string& who,
                           ValidationReport& report) {
    for (const std::string& clip : played)
        if (additive.count(clip))
            report.warnings.push_back(
                {file, pointer,
                 who + ": '" + clip +
                     "' is an additive clip, played as a pose: it shows only its differences, over "
                     "the rest pose.",
                 "Play it on a layer with \"mode\": \"additive\" (Animator.layers or the graph's `layers`)."});
}

// The layers of a glTF Animator, inline and of its graph file (docs/animation/ANIMATION_3D_LAYERS.md).
void check_layers_3d(const std::string& file, const Animator& an, const AnimGraphAsset* graph, const SkeletonAsset& rig,
                     const std::vector<std::string>& clips, const std::set<std::string>& additive, const Json& params,
                     const std::string& base, const std::string& who, ValidationReport& report) {
    static const Json none;
    const Json& masks = graph ? graph->masks : none;
    std::vector<AnimLayerDef> fileDefs, ownDefs, defs;
    if (graph) read_anim_layers(graph->layers, masks, "/layers", fileDefs);  // the file's own check reports these
    const std::vector<AnimGraphIssue> own = read_anim_layers(an.layers, masks, "/layers", ownDefs, fileDefs);
    merge_anim_layers(fileDefs, ownDefs, defs);
    for (const AnimGraphIssue& issue : own)
        report_graph_issue(report, issue, file, base.empty() ? base : base + issue.pointer, who);
    for (const AnimLayerDef& def : defs) {
        const int inlined = layer_index(an.layers, def.name);
        const int index = inlined >= 0 ? inlined : layer_index(graph ? graph->layers : none, def.name);
        if (index < 0) continue;
        const std::string in = inlined >= 0 ? file : an.graph;
        const std::string at =
            inlined >= 0 && base.empty() ? base : (inlined >= 0 ? base : "") + "/layers/" + std::to_string(index);
        const std::string about = who + " layer '" + def.name + "'";
        auto add = [&](AnimGraphIssue issue) {
            report_graph_issue(report, issue, in, at.empty() ? at : at + issue.pointer, about);
        };
        if (def.masked) {
            std::vector<float> weights;
            for (AnimGraphIssue issue : anim_mask_weights(rig, def.mask, "/mask", weights)) add(std::move(issue));
        }
        if (!def.weightParam.empty() && !params.contains(def.weightParam)) {
            std::vector<std::string> names;
            for (auto it = params.begin(); it != params.end(); ++it) names.push_back(it.key());
            const std::string meant = did_you_mean(def.weightParam, names);
            add({false, "/weight", "there is no parameter '" + def.weightParam + "' for `weight` to follow",
                 meant + (meant.empty() ? "" : " ") + "Declare it in `params`."});
        }
        // A plain clip or blend is checked as the one state of a machine.
        Json states = def.states;
        const bool plain = states.empty();
        if (plain) {
            Json state = Json::object();
            if (!def.blend.is_null())
                state["blend"] = def.blend;
            else if (!def.clip.empty())
                state["clip"] = def.clip;
            if (def.hasLoop) state["loop"] = def.loop;
            states["layer"] = std::move(state);
        }
        AnimGraphCheck check;
        check.states = &states;
        check.transitions = &def.transitions;
        check.values = &params;
        check.state = def.state;
        check.clips = &clips;
        for (AnimGraphIssue issue : check_anim_graph(check)) {
            if (plain) {
                if (issue.pointer.starts_with("/states/layer")) issue.pointer.erase(0, 13);
                const std::string stand = "state 'layer'";  // the one state the plain clip was checked as
                for (std::size_t pos = issue.message.find(stand); pos != std::string::npos;
                     pos = issue.message.find(stand))
                    issue.message.replace(pos, stand.size(), "the layer");
            }
            add(std::move(issue));
        }
        const std::set<std::string> played = clips_of_states(states);
        if (!def.additive) {
            warn_additive_as_pose(played, additive, in, at, about, report);
        } else {
            std::string ordinary;
            for (const std::string& clip : played)
                if (!additive.count(clip)) ordinary += (ordinary.empty() ? "'" : ", '") + clip + "'";
            if (!ordinary.empty()) {
                AnimGraphIssue note{false, "/mode",
                                    "an additive layer adds what an ordinary clip changes from its first frame (" +
                                        ordinary + ")",
                                    "anim3d.make_additive writes the difference from the pose you choose as a clip of "
                                    "its own, which the layer adds as it is."};
                note.warning = true;
                add(std::move(note));
            }
        }
    }
}

}  // namespace

void check_animator_graphs(const std::string& file, const World& world, const Json& source, std::set<std::string>& used,
                           ValidationReport& report, const ImportLimits& limits) {
    std::map<std::string, std::string> pointers;
    if (source.is_object()) {
        if (source.contains("entities") && source["entities"].is_array()) {
            int i = 0;
            for (const Json& e : source["entities"]) collect_pointers(e, "/entities/" + std::to_string(i++), pointers);
        }
        if (source.contains("entity")) collect_pointers(source["entity"], "/entity", pointers);
    }
    for (Entity e : world.entities_with(TypeRegistry::global().of<Animator>())) {
        const Animator* an = world.get<Animator>(e);
        if (!an) continue;
        bool layered = an->layers.is_array() && !an->layers.empty();
        const bool machine = !an->graph.empty() || !an->states.empty() || !an->transitions.empty();
        auto at = pointers.find(world.id_of(e));
        const std::string base = at == pointers.end() ? std::string() : at->second + "/components/Animator";
        const std::string who = "Animator '" + world.id_of(e) + "'";
        const std::set<std::string> additive = additive_clip_names(*an);
        if (!machine) warn_additive_as_pose({an->clip}, additive, file, base, who, report);
        if (!machine && !layered) continue;

        // The clips a state may name: those of the model and of `clips` (null: not known here).
        std::vector<std::string> names;
        const std::vector<std::string>* clips = nullptr;
        std::shared_ptr<const SkeletonAsset> rig;
        bool flat = false;  // a 2D clip Animator
        if (an->clips.is_object())
            for (auto it = an->clips.begin(); it != an->clips.end(); ++it) names.push_back(it.key());
        if (const std::string model = animator_model(world, e, *an); !model.empty()) {
            if (fs::exists(model))
                if (auto skeleton = load_skeleton(model, limits); skeleton.ok()) {
                    for (const AnimClip& clip : (*skeleton)->clips) names.push_back(clip.name);
                    clips = &names;
                    rig = *skeleton;
                }
        } else if (const MeshRenderer* mr = world.get<MeshRenderer>(e); (!mr || mr->mesh.empty()) && !names.empty()) {
            clips = &names;
            flat = true;
        }

        AnimGraphAsset graph;
        const bool hasGraph = !an->graph.empty() && read_graph(an->graph, graph);
        if (!an->graph.empty()) used.insert(an->graph);
        Json params = an->params.is_object() ? an->params : Json::object();
        if (machine && (an->graph.empty() || hasGraph)) {  // a graph that does not read leaves nothing to judge
            AnimGraphCheck check;
            check.file = hasGraph ? &graph : nullptr;
            check.params = &an->params;
            check.states = &an->states;
            check.transitions = &an->transitions;
            check.values = &an->values;
            check.state = an->state;
            check.clips = clips;
            check.clips2d = flat;
            for (const AnimGraphIssue& issue : check_anim_graph(check)) {
                if (issue.inFile)  // one that depends on this Animator says which, so another's is not taken for it
                    report_graph_issue(report, issue, an->graph, issue.pointer,
                                       issue.ofEntity ? who + " (" + file + ")" : std::string());
                else
                    report_graph_issue(report, issue, file, base.empty() ? base : base + issue.pointer, who);
            }
        }
        if (rig && (an->graph.empty() || hasGraph))
            check_blend_clips(file, world, e, *an, hasGraph ? &graph : nullptr, *rig, base, report);
        if (machine && !additive.empty() && (an->graph.empty() || hasGraph)) {
            Json merged, states, transitions;
            merge_anim_graph(hasGraph ? &graph : nullptr, an->params, an->states, an->transitions, merged, states,
                             transitions);
            warn_additive_as_pose(clips_of_states(states), additive, file, base, who, report);
        }
        const bool fileLayers = hasGraph && !graph.layers.is_null();
        if (flat && fileLayers)
            report.warnings.push_back({an->graph, "/layers",
                                       who + " is a 2D Animator: it reads its layers from `Animator.layers`, not "
                                             "from the graph file.",
                                       "Move the layers to the Animator."});
        if (fileLayers && rig) layered = true;
        if (!layered) continue;
        // The layers' conditions read the same parameters as the main machine's.
        if (hasGraph)
            for (auto it = graph.params.begin(); it != graph.params.end(); ++it)
                if (!params.contains(it.key())) params[it.key()] = it.value();
        if (an->values.is_object())
            for (auto it = an->values.begin(); it != an->values.end(); ++it)
                if (!params.contains(it.key())) params[it.key()] = it.value();
        if (rig) {
            if (an->graph.empty() || hasGraph)
                check_layers_3d(file, *an, hasGraph ? &graph : nullptr, *rig, names, additive, params, base, who,
                                report);
            continue;
        }
        for (std::size_t i = 0; i < an->layers.size(); ++i) {
            const Json& layer = an->layers[i];
            if (!layer.is_object()) continue;
            const auto states = layer.find("states");
            const auto transitions = layer.find("transitions");
            if (states == layer.end() && transitions == layer.end()) continue;
            AnimGraphCheck check;
            check.states = states == layer.end() ? nullptr : &*states;
            check.transitions = transitions == layer.end() ? nullptr : &*transitions;
            check.values = &params;
            if (auto s = layer.find("state"); s != layer.end() && s->is_string()) check.state = s->get<std::string>();
            check.clips = clips;
            check.clips2d = flat;
            const std::string prefix = base.empty() ? base : base + "/layers/" + std::to_string(i);
            for (const AnimGraphIssue& issue : check_anim_graph(check))
                report_graph_issue(report, issue, file, prefix.empty() ? prefix : prefix + issue.pointer,
                                   who + " layer " + std::to_string(i));
        }
    }
}

void check_anim_graph_files(const std::set<std::string>& used, ValidationReport& report) {
    std::set<std::string> files(used.begin(), used.end());
    for (const std::string& f : project_files_ending(".animgraph.json")) files.insert(f);
    for (const std::string& f : files) {
        if (!fs::exists(f)) continue;  // an Animator names it: reported there
        auto text = fs::read_text(f);
        if (!text.ok()) {
            report.errors.push_back({f, "", text.error().message, text.error().hint});
            continue;
        }
        auto json = parse_json(*text, f);
        if (!json.ok()) {
            report.errors.push_back({f, "", json.error().message, "Fix the JSON syntax of the graph."});
            continue;
        }
        AnimGraphAsset graph;
        graph.path = f;
        bool sound = true;
        for (const AnimGraphIssue& issue : parse_anim_graph(*json, graph)) {
            sound = sound && issue.warning;
            report_graph_issue(report, issue, f, issue.pointer, "");
        }
        if (!sound || used.count(f)) continue;  // one in use was checked with the Animators' own fields
        AnimGraphCheck check;
        check.file = &graph;
        for (const AnimGraphIssue& issue : check_anim_graph(check))
            report_graph_issue(report, issue, f, issue.pointer, "");
    }
}

void check_ik3d(const std::string& file, const World& world, const Json& source, ValidationReport& report,
                const ImportLimits& limits) {
    std::map<std::string, std::string> pointers;
    if (source.is_object()) {
        if (source.contains("entities") && source["entities"].is_array()) {
            int i = 0;
            for (const Json& e : source["entities"]) collect_pointers(e, "/entities/" + std::to_string(i++), pointers);
        }
        if (source.contains("entity")) collect_pointers(source["entity"], "/entity", pointers);
    }
    for (Entity e : world.entities_with(TypeRegistry::global().of<IK3D>())) {
        const IK3D* ik = world.get<IK3D>(e);
        if (!ik) continue;
        auto at = pointers.find(world.id_of(e));
        const std::string base = (at == pointers.end() ? std::string() : at->second) + "/components/IK3D";
        const std::string who = "'" + world.id_of(e) + "'";
        const Animator* an = world.get<Animator>(e);
        const std::string model = an ? animator_model(world, e, *an) : std::string();
        if (!an || model.empty()) {
            report.errors.push_back(
                {file, base,
                 "IK3D on " + who + " needs an Animator on the same entity that plays a skinned model (a .rig.glb).",
                 "Add an Animator and a MeshRenderer whose mesh is the rig.bake output, or remove the IK3D."});
            continue;
        }
        std::shared_ptr<const SkeletonAsset> skeleton;
        if (fs::exists(model)) {
            auto sk = load_skeleton(model, limits);
            if (sk.ok()) skeleton = *sk;
        }
        const Rig3D rig = skeleton ? make_rig3d(*skeleton, 0) : Rig3D{};
        for (const IKIssue& i : ik3d_check_solvers(ik->solvers, skeleton ? &rig : nullptr))
            report.errors.push_back({file, base + "/solvers" + i.pointer, "IK3D on " + who + ": " + i.message, i.hint});
        if (ik->weight < 0.0f || ik->weight > 1.0f)
            report.errors.push_back(
                {file, base + "/weight",
                 "IK3D on " + who + ": weight is " + std::to_string(ik->weight) + ", expected 0..1.",
                 "Use 0 for the animated pose and 1 for the solved one."});
    }
}

void check_spring_bones(const std::string& file, const World& world, const Json& source, ValidationReport& report,
                        const ImportLimits& limits) {
    std::map<std::string, std::string> pointers;
    if (source.is_object()) {
        if (source.contains("entities") && source["entities"].is_array()) {
            int i = 0;
            for (const Json& e : source["entities"]) collect_pointers(e, "/entities/" + std::to_string(i++), pointers);
        }
        if (source.contains("entity")) collect_pointers(source["entity"], "/entity", pointers);
    }
    for (Entity e : world.entities_with(TypeRegistry::global().of<SpringBones>())) {
        const SpringBones* sb = world.get<SpringBones>(e);
        if (!sb) continue;
        auto at = pointers.find(world.id_of(e));
        const std::string base = (at == pointers.end() ? std::string() : at->second) + "/components/SpringBones";
        const std::string who = "'" + world.id_of(e) + "'";
        const Animator* an = world.get<Animator>(e);
        const std::string model = an ? animator_model(world, e, *an) : std::string();
        if (!an || model.empty()) {
            report.errors.push_back(
                {file, base,
                 "SpringBones on " + who +
                     " needs an Animator on the same entity that plays a skinned model (a .rig.glb).",
                 "Add an Animator and a MeshRenderer whose mesh is the rig.bake output, or remove the SpringBones."});
            continue;
        }
        std::shared_ptr<const SkeletonAsset> skeleton;
        if (fs::exists(model)) {
            auto sk = load_skeleton(model, limits);
            if (sk.ok()) skeleton = *sk;
        }
        for (const SpringIssue& i : spring_bones_check(sb->chains, sb->colliders, skeleton.get()))
            report.errors.push_back({file, base + i.pointer, "SpringBones on " + who + ": " + i.message, i.hint});
    }
}

void check_bone_constraints(const std::string& file, const World& world, const Json& source, ValidationReport& report,
                            const ImportLimits& limits) {
    std::map<std::string, std::string> pointers;
    if (source.is_object()) {
        if (source.contains("entities") && source["entities"].is_array()) {
            int i = 0;
            for (const Json& e : source["entities"]) collect_pointers(e, "/entities/" + std::to_string(i++), pointers);
        }
        if (source.contains("entity")) collect_pointers(source["entity"], "/entity", pointers);
    }
    for (Entity e : world.entities_with(TypeRegistry::global().of<BoneConstraints>())) {
        const BoneConstraints* bc = world.get<BoneConstraints>(e);
        if (!bc) continue;
        auto at = pointers.find(world.id_of(e));
        const std::string base = (at == pointers.end() ? std::string() : at->second) + "/components/BoneConstraints";
        const std::string who = "'" + world.id_of(e) + "'";
        const Animator* an = world.get<Animator>(e);
        const std::string model = an ? animator_model(world, e, *an) : std::string();
        if (!an || model.empty()) {
            report.errors.push_back(
                {file, base,
                 "BoneConstraints on " + who + " needs an Animator on the same entity that plays a skinned model.",
                 "Add an Animator and a MeshRenderer with the model, or remove the BoneConstraints."});
            continue;
        }
        std::shared_ptr<const SkeletonAsset> skeleton;
        if (fs::exists(model)) {
            auto sk = load_skeleton(model, limits);
            if (sk.ok()) skeleton = *sk;
        }
        for (const BoneConstraintIssue& i : bone_constraints_check(bc->constraints, skeleton.get()))
            report.errors.push_back(
                {file, base + "/constraints" + i.pointer, "BoneConstraints on " + who + ": " + i.message, i.hint});
    }
}

namespace {
struct JsonNode {
    std::string pointer;
    const Json* node = nullptr;
};
void collect_nodes(const Json& entity, const std::string& pointer, std::map<std::string, JsonNode>& out) {
    if (!entity.is_object()) return;
    if (entity.contains("id") && entity["id"].is_string())
        out.emplace(entity["id"].get<std::string>(), JsonNode{pointer, &entity});
    if (entity.contains("children") && entity["children"].is_array()) {
        int i = 0;
        for (const Json& c : entity["children"]) collect_nodes(c, pointer + "/children/" + std::to_string(i++), out);
    }
}
}  // namespace

void check_puppet2d(const std::string& file, const World& world, const Json& source, ValidationReport& report) {
    std::map<std::string, JsonNode> nodes;
    if (source.is_object()) {
        if (source.contains("entities") && source["entities"].is_array()) {
            int i = 0;
            for (const Json& e : source["entities"]) collect_nodes(e, "/entities/" + std::to_string(i++), nodes);
        }
        if (source.contains("entity")) collect_nodes(source["entity"], "/entity", nodes);
    }
    // The JSON of this file's own Puppet2D of `e`, or null when the component comes from a prefab (the prefab file reports it,
    // at a pointer that exists there) or the file does not write its `deformations`.
    auto own_table = [&](Entity e) -> const JsonNode* {
        auto at = nodes.find(world.id_of(e));
        if (at == nodes.end() || !at->second.node->contains("components")) return nullptr;
        const Json& comps = (*at->second.node)["components"];
        if (!comps.is_object() || !comps.contains("Puppet2D") || !comps["Puppet2D"].is_object() ||
            !comps["Puppet2D"].contains("deformations"))
            return nullptr;
        return &at->second;
    };
    const std::string kind = "/components/Puppet2D";
    std::map<u64, std::map<u64, std::size_t>> byBone;  // Entity::bits()  // bone -> owner -> first entry that names it
    for (Entity e : world.entities_with(TypeRegistry::global().of<Puppet2D>())) {
        const Puppet2D* pd = world.get<Puppet2D>(e);
        if (!pd) continue;
        const JsonNode* own = own_table(e);
        if (own) {
            for (const std::string& problem : puppet2d_problems(world, e)) {
                // the message holds the entry's pointer ("...: /deformations/1/bone 'x' ..."): the issue points at it
                std::string tail;
                const std::size_t at = problem.find(": /deformations");
                // the pointer ends at a space ("/bone 'x' ...") or a colon ("/bone: IK2D turns it")
                if (at != std::string::npos)
                    tail = problem.substr(at + 2, problem.find_first_of(" :", at + 2) - (at + 2));
                if (tail.empty()) tail = "/deformations";
                report.warnings.push_back({file, own->pointer + kind + tail, problem,
                                           "The engine leaves that entry out and applies the rest. Fix the table with "
                                           "scene.set_component (docs_read {\"name\":\"animation\"}, \"Puppet2D\")."});
            }
        }
        if (!pd->deformations.is_array()) continue;
        for (std::size_t i = 0; i < pd->deformations.size(); ++i) {
            const Json& d = pd->deformations[i];
            if (!d.is_object() || !d.contains("bone") || !d["bone"].is_string()) continue;
            const Entity bone = find_bone2d(world, e, d["bone"].get<std::string>());
            if (!bone.is_null()) byBone[bone.bits()].emplace(e.bits(), i);
        }
    }
    // Two Puppet2D that deform the same bone: the engine skips the later one's entry (puppet2d_problems only sees it once the
    // game has stepped), so it is reported here, at the first owner that writes its table in this file.
    for (const auto& [boneBits, owners] : byBone) {
        const Entity bone = Entity::from_bits(boneBits);
        if (owners.size() < 2) continue;
        std::string names;
        for (const auto& [ownerBits, entry] : owners) {
            (void)entry;
            names += (names.empty() ? "'" : " and '") + world.id_of(Entity::from_bits(ownerBits)) + "'";
        }
        for (const auto& [ownerBits, entry] : owners) {
            const Entity owner = Entity::from_bits(ownerBits);
            const JsonNode* own = own_table(owner);
            if (!own) continue;
            report.warnings.push_back({file, own->pointer + kind + "/deformations/" + std::to_string(entry) + "/bone",
                                       "Puppet2D on '" + world.id_of(owner) + "': the bone '" + world.id_of(bone) +
                                           "' is also deformed by another Puppet2D (" + names +
                                           "), so only one of them can move it.",
                                       "Deform each bone from one Puppet2D: remove the entry from one table, or deform "
                                       "the parent of the bone."});
            break;
        }
    }
}

void check_clip_files(const std::set<std::string>& named, ValidationReport& report) {
    std::set<std::string> files(named.begin(), named.end());
    for (const std::string& f : project_clip_files()) files.insert(f);
    for (const std::string& f : files) {
        if (!fs::exists(f)) continue;  // an Animator names it: reported there
        auto text = fs::read_text(f);
        if (!text.ok()) {
            report.errors.push_back({f, "", text.error().message, text.error().hint});
            continue;
        }
        auto json = parse_json(*text, f);
        if (!json.ok()) {
            report.errors.push_back({f, "", json.error().message, "Fix the JSON syntax of the clip."});
            continue;
        }
        std::vector<ClipIssue> issues;
        std::string message, hint;
        bool ok = false;
        if (is_anim3d_json(*json)) {
            auto clip = parse_anim3d(*json, f, &issues);
            ok = clip.ok();
            if (!ok) {
                message = clip.error().message;
                hint = clip.error().hint;
            }
        } else {
            auto clip = parse_anim_clip(*json, f, &issues);
            ok = clip.ok();
            if (!ok) {
                message = clip.error().message;
                hint = clip.error().hint;
            }
        }
        if (ok) {
            if (json->is_object() && json->contains("events") && (*json)["events"].is_array())
                for (std::size_t i = 0; i < (*json)["events"].size(); ++i)
                    check_feel_files(f, "/events/" + std::to_string(i), (*json)["events"][i], report);
            continue;
        }
        if (issues.empty()) report.errors.push_back({f, "", message, hint});
        for (const ClipIssue& i : issues) report.errors.push_back({f, i.pointer, i.message, i.hint});
    }
}

void check_motion_db_files(ValidationReport& report) {
    for (const std::string& f : project_files_ending(".motiondb.json")) {
        auto text = fs::read_text(f);
        if (!text.ok()) {
            report.errors.push_back({f, "", text.error().message, text.error().hint});
            continue;
        }
        auto json = parse_json(*text, f);
        if (!json.ok()) {
            report.errors.push_back(
                {f, "", json.error().message, "Fix the JSON syntax, or build the file again with anim3d.motion_db."});
            continue;
        }
        auto db = motion_db_from_json(*json, f);
        if (!db.ok()) {
            report.errors.push_back({f, "", db.error().message, db.error().hint});
            continue;
        }
        for (std::size_t i = 0; i < db->clips.size(); ++i) {
            const MotionDbClip& c = db->clips[i];
            const std::string pointer = "/clips/" + std::to_string(i) + "/hash";
            const std::string rebuild =
                "Build the database again: anim3d.motion_db with the same clips and overwrite true "
                "(assets.regenerate does it from the recipe).";
            std::string why;
            if (!fs::exists(c.path)) {
                why = "the clip '" + c.path + "' it was built from does not exist any more";
            } else if (auto clipText = fs::read_text(c.path); !clipText.ok()) {
                why = "the clip '" + c.path + "' cannot be read";
            } else if (auto clipJson = parse_json(*clipText, c.path); !clipJson.ok() || !is_anim3d_json(*clipJson)) {
                why = "the clip '" + c.path + "' is not a valid 3D clip any more";
            } else if (auto clip = parse_anim3d(*clipJson, c.path); !clip.ok()) {
                why = "the clip '" + c.path + "' is not a valid 3D clip any more";
            } else if (anim3d_content_hash(**clip) != c.hash) {
                why = "the clip '" + c.path + "' changed after the database was built";
            }
            if (!why.empty()) report.warnings.push_back({f, pointer, "Stale motion database: " + why + ".", rebuild});
        }
    }
}

}  // namespace fa::validate_detail
