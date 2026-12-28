#include "anim3d_model.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <fstream>
#include <sstream>

#include "fa/core/strings.h"
#include "fa/scene/anim3d_additive.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/rig3d.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

// ------------------------------------------------------------------------------------------------------------------ keys --
long long key3d_ms(double seconds) { return std::llround(seconds * 1000.0); }

const char* channel3d_name(int channel) {
    return channel == 1 ? "translation" : channel == 2 ? "scale" : channel == kChannelWeights ? "weights" : "rotation";
}
const char* channel3d_short(int channel) {
    return channel == 1 ? "pos" : channel == 2 ? "scl" : channel == kChannelWeights ? "shape" : "rot";
}

std::string track3d_id(const std::string& bone, int channel, const std::string& target) {
    return bone + ":" + std::to_string(channel) + (channel == kChannelWeights ? ":" + target : std::string());
}

Json key3d_refs(const Key3DSet& keys) {
    Json out = Json::array();
    for (const Key3D& k : keys) {
        Json ref =
            Json::object({{"bone", k.bone}, {"channel", channel3d_name(k.channel)}, {"t", double(k.ms) / 1000.0}});
        if (k.channel == kChannelWeights) ref["target"] = k.target;
        out.push_back(ref);
    }
    return out;
}

double earliest_time3d(const Key3DSet& keys) {
    long long best = 0;
    bool first = true;
    for (const Key3D& k : keys)
        if (first || k.ms < best) best = k.ms, first = false;
    return double(best) / 1000.0;
}

double latest_time3d(const Key3DSet& keys) {
    long long best = 0;
    bool first = true;
    for (const Key3D& k : keys)
        if (first || k.ms > best) best = k.ms, first = false;
    return double(best) / 1000.0;
}

std::string key3d_interp(const ClipKey& key) {
    switch (key.interp) {
        case ClipInterp::Step: return "step";
        case ClipInterp::Bezier: return "bezier";
        case ClipInterp::Ease: {
            const auto& names = clip_ease_names();
            return key.ease >= 0 && std::size_t(key.ease) < names.size() ? names[std::size_t(key.ease)] : "linear";
        }
        default: return "linear";
    }
}

bool anim3d_file_is_3d(const std::string& projectDir, const std::string& rel) {
    std::ifstream in(stdfs::path(projectDir) / rel, std::ios::binary);
    if (!in) return false;
    std::stringstream buf;
    buf << in.rdbuf();
    const Json json = Json::parse(buf.str(), nullptr, false);
    return !json.is_discarded() && is_anim3d_json(json);
}

// ---------------------------------------------------------------------------------------------------------------- results --
namespace {

std::string error_text(const Json& error) {
    if (!error.is_object()) return error.dump();
    std::string s = error.value("message", std::string());
    const std::string hint = error.value("hint", std::string());
    if (!hint.empty()) s += " " + hint;
    return s.empty() ? error.dump() : s;
}

int channel_of(Anim3DChannel c) {
    switch (c) {
        case Anim3DChannel::Translation: return 1;
        case Anim3DChannel::Scale: return 2;
        case Anim3DChannel::Weights: return kChannelWeights;
        default: return 0;
    }
}

// The only place the editor writes Pose::weights (the container of the engine's pose), so a change of it touches one function.
// `overwrite` false leaves a target the pose already has.
void pose_set_weight(Pose& pose, const std::string& target, float value, bool overwrite) {
    if (overwrite || pose.find_weight(target) == nullptr) pose.set_weight(target, value);
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------- the model --
Anim3DModel::Anim3DModel(std::string projectDir, Anim3DCommandFn call)
    : projectDir_(std::move(projectDir)), call_(std::move(call)) {}

void Anim3DModel::stat_file() {
    std::error_code ec;
    mtime_ = stdfs::last_write_time(stdfs::path(projectDir_) / clipRel_, ec);
    size_ = stdfs::file_size(stdfs::path(projectDir_) / clipRel_, ec);
}

bool Anim3DModel::open(const std::string& clipRel, const std::string& rigRel) {
    close();
    clipRel_ = clipRel;
    open_ = true;
    if (!reload()) {
        const std::string why = clipError_;
        close();
        clipError_ = why;
        return false;
    }
    std::string rig = rigRel;
    if (rig.empty()) rig = clip_->rig;
    if (rig.empty()) {
        rigError_ = "The clip names no rig: choose the baked rig (*.rig.glb) to pose with it.";
        return true;
    }
    if (!load_rig(rig)) return true;  // the clip is open, error() says what the rig lacks
    return true;
}

bool Anim3DModel::load_rig(const std::string& rigRel) {
    rig_.reset();
    binding_ = Anim3DBinding{};
    rigRel_ = rigRel;
    auto loaded = load_anim3d_rig_model(projectDir_, rigRel);
    if (!loaded.ok()) {
        rigError_ = "Cannot pose the clip with " + rigRel + ": " + loaded.error().message +
                    (loaded.error().hint.empty() ? "" : " " + loaded.error().hint);
        return false;
    }
    rig_ = *loaded;
    rigError_.clear();
    bind();
    ++revision_;
    return true;
}

bool Anim3DModel::set_rig(const std::string& rigRel) {
    if (!open_) return false;
    return load_rig(rigRel);
}

void Anim3DModel::bind() {
    binding_ = rig_ && clip_ ? bind_anim3d(*clip_, *rig_->skeleton) : Anim3DBinding{};
    under_ = Pose{};
    over_.clear();
    if (!rig_ || !clip_ || !clip_->is_additive()) return;
    std::string problem;
    under_ = anim3d_reference_pose(projectDir_, *rig_, *clip_, &problem);
    const Json reference = clip_->additive.value("reference", Json("rest"));
    if (!problem.empty())
        over_ = "the rest pose: " + problem;
    else if (reference.is_object())
        over_ = std::format("{} at {:g} s", reference.value("clip", std::string()), reference.value("time", 0.0));
    else if (reference == "first")
        over_ = "the first frame of " + clip_->additive.value("source", std::string());
    else
        over_ = "the rest pose";
}

Pose Anim3DModel::keyed(const Pose& shown) const {
    if (!rig_ || !clip_ || !clip_->is_additive()) return shown;
    return pose_difference(rig_->rig.rest, under_, shown);
}

void Anim3DModel::close() {
    open_ = false;
    clipRel_.clear();
    rigRel_.clear();
    clipError_.clear();
    rigError_.clear();
    clip_.reset();
    rig_.reset();
    binding_ = Anim3DBinding{};
    ++revision_;
}

bool Anim3DModel::reload() {
    if (!open_) return false;
    std::ifstream in(stdfs::path(projectDir_) / clipRel_, std::ios::binary);
    if (!in) {
        clipError_ = "Cannot read " + clipRel_ + ".";
        clip_.reset();
        return false;
    }
    std::stringstream buf;
    buf << in.rdbuf();
    Json json = Json::parse(buf.str(), nullptr, false);
    if (json.is_discarded()) {
        clipError_ = clipRel_ + " is not valid JSON.";
        clip_.reset();
        return false;
    }
    if (!is_anim3d_json(json)) {
        clipError_ = clipRel_ + " is not a 3D bone clip (its format is not " + std::string(kAnim3DFormat) +
                     "); the 2D mode edits 2D clips.";
        clip_.reset();
        return false;
    }
    auto parsed = parse_anim3d(json, clipRel_);
    if (!parsed.ok()) {
        clipError_ = parsed.error().message + (parsed.error().hint.empty() ? "" : " " + parsed.error().hint);
        clip_.reset();
        return false;
    }
    clip_ = *parsed;
    clipError_.clear();
    bind();
    stat_file();
    ++revision_;
    return true;
}

bool Anim3DModel::poll() {
    if (!open_) return false;
    std::error_code ec;
    const auto t = stdfs::last_write_time(stdfs::path(projectDir_) / clipRel_, ec);
    const auto s = stdfs::file_size(stdfs::path(projectDir_) / clipRel_, ec);
    if (ec) return false;
    if (t == mtime_ && s == size_) return false;
    return reload();
}

Pose Anim3DModel::pose_at(double t) const {
    Pose pose;
    if (rig_) {
        pose = rig_->rig.rest;
        if (clip_) sample_anim3d(*clip_, binding_, *rig_->skeleton, float(t), pose);
        if (clip_ && clip_->is_additive()) {
            Pose over = under_;
            add_pose_difference(rig_->rig.rest, pose, over);
            pose = std::move(over);
        }
    }
    // The morph weights: the clip's (the same numbers sample_anim3d writes; also with no rig or a node the rig lacks), and the slider
    // values of the targets it does not drive. The panel's picture (skin_rig_mesh) does not draw morphs; the scene viewport shows them
    // through the picked entity's MorphWeights, which the Shapes slider writes (Editor::anim3d_preview_shape).
    if (clip_ && !(rig_ && clip_->is_additive()))  // an additive clip's weights are added above
        for (const Anim3DTrack& tr : clip_->tracks)
            if (tr.channel == Anim3DChannel::Weights && !tr.keys.empty())
                pose_set_weight(pose, tr.target,
                                sample_anim3d_track(tr, false, float(std::clamp(t, 0.0, double(clip_->duration))))[0],
                                true);
    for (const auto& [target, value] : shapeHeld_)
        pose_set_weight(pose, target, value, false);  // keeps what the clip wrote
    return pose;
}

MeshData Anim3DModel::skin(const Pose& pose) const { return rig_ ? skin_rig_mesh(*rig_, pose) : MeshData{}; }

int Anim3DModel::node_of(const std::string& bone) const { return rig_ ? rig_->rig.find(bone) : -1; }

std::string Anim3DModel::bone_name(int node) const {
    return rig_ && node >= 0 && node < rig_->rig.node_count() ? rig_->rig.node(node).name : std::string();
}

int Anim3DModel::track_index(const std::string& bone, int channel, const std::string& target) const {
    if (!clip_) return -1;
    for (std::size_t i = 0; i < clip_->tracks.size(); ++i) {
        const Anim3DTrack& t = clip_->tracks[i];
        if (t.bone == bone && channel_of(t.channel) == channel && (channel != kChannelWeights || t.target == target))
            return int(i);
    }
    return -1;
}

const ClipKey* Anim3DModel::key_at(const Key3D& key) const {
    // A selection of thousands asks key after key of the same track, and its keys are in ascending order of time.
    int i = static_cast<int>(lastTrack_);
    if (!clip_ || lastTrack_ >= clip_->tracks.size() || clip_->tracks[lastTrack_].bone != key.bone ||
        channel_of(clip_->tracks[lastTrack_].channel) != key.channel ||
        (key.channel == kChannelWeights && clip_->tracks[lastTrack_].target != key.target))
        i = track_index(key.bone, key.channel, key.target);
    if (i < 0) return nullptr;
    lastTrack_ = static_cast<std::size_t>(i);
    const std::vector<ClipKey>& keys = clip_->tracks[lastTrack_].keys;
    const auto it = std::lower_bound(keys.begin(), keys.end(), key.ms,
                                     [](const ClipKey& k, long long ms) { return key3d_ms(k.t) < ms; });
    return it != keys.end() && key3d_ms(it->t) == key.ms ? &*it : nullptr;
}

int Anim3DModel::key_count(const std::string& bone) const {
    int n = 0;
    if (clip_)
        for (const Anim3DTrack& t : clip_->tracks)
            if (t.bone == bone && t.channel != Anim3DChannel::Weights) n += int(t.keys.size());
    return n;
}

void Anim3DModel::build_bone_cache() const {
    // A failed reload drops the clip or the rig without a new revision, so both are part of the key.
    const std::uint64_t key = revision_ * 4 + (clip_ ? 1 : 0) + (rig_ ? 2 : 0);
    if (key == bonesKey_) return;
    bonesKey_ = key;
    boneRows_.clear();
    chains_.clear();
    chainBones_.clear();
    if (!rig_) return;
    const Rig3D& rig = rig_->rig;
    std::map<std::string, int> keys;
    if (clip_)
        for (const Anim3DTrack& t : clip_->tracks)
            if (t.channel != Anim3DChannel::Weights) keys[t.bone] += int(t.keys.size());
    std::vector<int> depth(std::size_t(rig.node_count()), -1);  // of the bones already listed
    for (int node : rig.bones) {
        Anim3DBoneRow r;
        r.node = node;
        r.name = rig.node(node).name;
        for (int p = rig.node(node).parent; p >= 0; p = rig.node(p).parent) {
            if (!rig.is_bone(p)) continue;
            if (depth[std::size_t(p)] >= 0) {
                r.depth += depth[std::size_t(p)] + 1;
                break;
            }
            ++r.depth;
        }
        depth[std::size_t(node)] = r.depth;
        if (const auto it = keys.find(r.name); it != keys.end()) r.keys = it->second;
        if (const std::string chain = chain_of(node); !chain.empty() && ++chainBones_[chain] == 1)
            chains_.push_back(chain);
        boneRows_.push_back(std::move(r));
    }
}

std::vector<Anim3DBoneRow> Anim3DModel::rows() const {
    build_bone_cache();
    return boneRows_;
}

// -------------------------------------------------------------------------------------------------------------- shapes --
std::vector<std::string> Anim3DModel::shape_names() const {
    std::vector<std::string> out;
    auto add = [&](const std::string& n) {
        if (!n.empty() && std::find(out.begin(), out.end(), n) == out.end()) out.push_back(n);
    };
    for (const std::string& n : shapeNames_) add(n);
    if (clip_)
        for (const Anim3DTrack& t : clip_->tracks)
            if (t.channel == Anim3DChannel::Weights) add(t.target);
    return out;
}

std::string Anim3DModel::shape_node() const {
    if (clip_)
        for (const Anim3DTrack& t : clip_->tracks)
            if (t.channel == Anim3DChannel::Weights) return t.bone;
    if (!shapeNode_.empty()) return shapeNode_;
    if (rig_ && rig_->skeleton)
        for (const SkelNode& n : rig_->skeleton->nodes)
            if (n.morphTargets > 0) return n.name;
    return {};
}

bool Anim3DModel::shape_driven(const std::string& target) const {
    if (clip_)
        for (const Anim3DTrack& t : clip_->tracks)
            if (t.channel == Anim3DChannel::Weights && t.target == target && !t.keys.empty()) return true;
    return false;
}

float Anim3DModel::shape_value(const std::string& target, double t) const {
    if (clip_)
        for (const Anim3DTrack& tr : clip_->tracks)
            if (tr.channel == Anim3DChannel::Weights && tr.target == target && !tr.keys.empty())
                return sample_anim3d_track(tr, false, float(std::clamp(t, 0.0, double(clip_->duration))))[0];
    const auto it = shapeHeld_.find(target);
    return it == shapeHeld_.end() ? 0.0f : it->second;
}

std::vector<Anim3DShapeRow> Anim3DModel::shapes(double t) const {
    std::vector<Anim3DShapeRow> out;
    for (const std::string& n : shape_names()) {
        Anim3DShapeRow r;
        r.target = n;
        r.driven = shape_driven(n);
        r.value = shape_value(n, t);
        if (clip_)
            for (const Anim3DTrack& tr : clip_->tracks)
                if (tr.channel == Anim3DChannel::Weights && tr.target == n) r.keys += int(tr.keys.size());
        out.push_back(std::move(r));
    }
    return out;
}

// -------------------------------------------------------------------------------------------------------------- springs --
std::string Anim3DModel::chain_of(int node) const {
    if (!rig_ || !rig_->skeleton || node < 0 || std::size_t(node) >= rig_->skeleton->nodes.size()) return {};
    return rig_->skeleton->nodes[std::size_t(node)].chain;
}

std::vector<std::string> Anim3DModel::chain_names() const {
    build_bone_cache();
    return chains_;
}

int Anim3DModel::chain_bone_count(const std::string& chain) const {
    build_bone_cache();
    const auto it = chainBones_.find(chain);
    return it == chainBones_.end() ? 0 : it->second;
}

void Anim3DModel::set_spring_settings(const SpringBones& settings) {
    spring_.enabled = true;
    spring_.stiffness = settings.stiffness;
    spring_.damping = settings.damping;
    spring_.gravity = settings.gravity;
    spring_.chains = settings.chains;
    spring_.colliders = settings.colliders;
}

void Anim3DModel::springs_reset() { springStarted_ = false; }

bool Anim3DModel::springs_settled() const {
    if (!springStarted_ || spring_.rt.chains.empty()) return springStarted_;
    for (const SpringChainState& c : spring_.rt.chains)
        if (!spring_chain_settled(c)) return false;
    return true;
}

const Pose& Anim3DModel::springs_step(double t, double seconds, const Pose* held) {
    constexpr float kStep = 1.0f / 60.0f;
    constexpr int kMaxFollowSteps = 15, kMaxStillSteps = 6;
    if (!rig_ || !rig_->skeleton) {
        springPose_ = held ? *held : pose_at(t);
        return springPose_;
    }
    if (springRevision_ != revision_ || springRig_ != rigRel_) {
        springRevision_ = revision_;
        springRig_ = rigRel_;
        springStarted_ = false;
    }
    const double duration = clip_ ? double(clip_->duration) : 0.0;
    // The simulation runs at the fixed 1/60 s: `springAcc_` collects the time that passed in steps (the real time when the playhead is
    // still or a pose is held, the clip's time when it plays) and keeps what is left of a step for the next call, so the speed does not
    // depend on the frame rate. What a cap drops is dropped, not carried.
    int steps = 0, cap = kMaxStillSteps;
    double from = t;  // the clip time the steps start from
    if (!springStarted_) {
        steps = 1;
        springAcc_ = 0;
    } else if (held || std::fabs(t - springT_) <= 1e-9) {
        springAcc_ += std::max(seconds, 0.0) * 60.0;
        if (!held && springs_settled()) springAcc_ = 0;
    } else {
        double delta = t - springT_;
        if (delta < 0.0 && clip_ && clip_->loop && duration > 0.0) delta += duration;  // the loop wrapped
        if (delta > 0.0 && delta <= 0.25) {
            springAcc_ += delta * 60.0;
            from = springT_;
            cap = kMaxFollowSteps;
        } else {
            springStarted_ = false;  // a scrub or a jump: the chains start from the pose again
            steps = 1;
            springAcc_ = 0;
        }
    }
    if (springStarted_) {
        steps = int(std::min(std::floor(springAcc_), double(cap)));
        springAcc_ = std::max(springAcc_ - std::floor(springAcc_), 0.0);
    }
    if (steps > 0) {
        if (!springStarted_) {
            const bool warned = spring_.rt.warned;  // an invalid SpringBones warns once, not at every scrub
            spring_.rt = {};
            spring_.rt.warned = warned;
        }
        const double span = (from == t) ? 0.0 : (t - from + (t < from ? duration : 0.0));
        for (int i = 0; i < steps; ++i) {
            Pose solved;
            if (held) {
                solved = *held;
            } else {
                double at = from + span * double(i + 1) / double(steps);
                if (duration > 0.0 && at > duration) at -= duration;
                solved = pose_at(at);
            }
            springPose_ = spring_bones_step_pose(spring_, rig_->skeleton, solved, Mat4::identity(), kStep);
        }
        springStarted_ = true;
        ++springSerial_;
    } else if (springPose_.rotation.size() == rig_->skeleton->nodes.size()) {
        // No step is due: the bones outside the chains follow the pose now (a drag, the playhead), the chains keep their swing.
        const Pose anim = held ? *held : pose_at(t);
        for (std::size_t n = 0; n < springPose_.rotation.size(); ++n) {
            if (!chain_of(int(n)).empty()) continue;
            springPose_.rotation[n] = anim.rotation[n];
            springPose_.translation[n] = anim.translation[n];
            springPose_.scale[n] = anim.scale[n];
        }
    }
    springT_ = t;
    if (springPose_.rotation.size() != rig_->skeleton->nodes.size()) springPose_ = held ? *held : pose_at(t);
    return springPose_;
}

// ---------------------------------------------------------------------------------------------------------------- edits --
Anim3DEdit Anim3DModel::run(const std::string& command, Json args) {
    Anim3DEdit out;
    if (!open_) {
        out.ok = false;
        out.error = "No 3D clip is open.";
        return out;
    }
    if (!args.is_object()) args = Json::object();
    if (!args.contains("path")) args["path"] = clipRel_;
    const CommandResult r = call_(command, args);
    if (!r.ok) {
        out.ok = false;
        out.error = command + ": " + error_text(r.error);
        return out;
    }
    out.result = r.result;
    if (r.result.is_object() && r.result.contains("undo")) out.undo = r.result["undo"];
    reload();
    return out;
}

Anim3DEdit Anim3DModel::move_keys(const Key3DSet& keys, double dt, bool extend) {
    Json a = Json::object({{"keys", key3d_refs(keys)}, {"dt", dt}});
    if (extend) a["extendDuration"] = true;
    return run("anim3d.move_keys", a);
}

Anim3DEdit Anim3DModel::remove_keys(const Key3DSet& keys) {
    return run("anim3d.remove_keys", Json::object({{"keys", key3d_refs(keys)}}));
}

Anim3DEdit Anim3DModel::set_interp(const Key3DSet& keys, const std::string& interp) {
    return run("anim3d.set_interp", Json::object({{"keys", key3d_refs(keys)}, {"interp", interp}}));
}

Anim3DEdit Anim3DModel::set_key(const std::string& bone, int channel, double t, const std::array<float, 4>& value,
                                const std::string& interp, const std::string& target) {
    const bool weights = channel == kChannelWeights;
    const bool quat = channel == 0 && clip_ && clip_->quat;
    Json v = Json::array();
    for (int i = 0; i < (quat ? 4 : 3); ++i)
        v.push_back(double(std::round(value[std::size_t(i)] * 10000.0f)) / 10000.0);
    // a weights key holds one bare number
    Json key =
        Json::object({{"t", t}, {"value", weights ? Json(double(std::round(value[0] * 10000.0f)) / 10000.0) : v}});
    if (!interp.empty()) key["interp"] = interp;
    Json args = Json::object({{"bone", bone}, {"channel", channel3d_name(channel)}, {"keys", Json::array({key})}});
    if (weights) args["target"] = target;
    return run("anim3d.set_keys", args);
}

Anim3DEdit Anim3DModel::key_sampled(const std::string& bone, int channel, double t, const std::string& target) {
    Anim3DEdit none;
    if (channel == kChannelWeights) {  // a morph weight needs no rig
        if (!clip_) {
            none.ok = false;
            none.error = "No 3D clip is open.";
            return none;
        }
        return set_key(bone, channel, t, {shape_value(target, t), 0, 0, 0}, {}, target);
    }
    if (!clip_ || !rig_) {
        none.ok = false;
        none.error = "Pose a rig with the clip first.";
        return none;
    }
    const int track = track_index(bone, channel);
    std::array<float, 4> v{};
    if (track >= 0) {
        v = sample_anim3d_track(clip_->tracks[std::size_t(track)], clip_->quat && channel == 0, float(t));
    } else if (channel == 0 && clip_->quat) {
        v = {0, 0, 0, 1};
    } else if (channel == 2) {
        v = {1, 1, 1, 0};
    }
    return set_key(bone, channel, t, v);
}

Anim3DEdit Anim3DModel::ik_key(double t, const Json& solver) {
    Json a = Json::object({{"time", t}, {"solver", solver}});
    if (!rigRel_.empty()) a["rig"] = rigRel_;
    return run("ik3d.key", a);
}

Anim3DEdit Anim3DModel::mirror(double t, double to, const std::string& from) {
    Json a = Json::object({{"time", t}, {"to", to}, {"from", from}});
    if (!rigRel_.empty()) a["rig"] = rigRel_;
    return run("anim3d.mirror_pose", a);
}

Anim3DEdit Anim3DModel::add_event(double t, const std::string& name, const Json& data, const Json& feel) {
    Json a = Json::object({{"t", t}});
    if (!name.empty()) a["name"] = name;
    if (data.is_object() && !data.empty()) a["data"] = data;
    if (feel.is_object() || feel.is_array()) a["feel"] = feel;
    return run("anim3d.add_event", a);
}

Anim3DEdit Anim3DModel::set_event(int index, const Json& changes) {
    Json a = changes.is_object() ? changes : Json::object();
    a["event"] = index;
    return run("anim3d.set_event", a);
}

Anim3DEdit Anim3DModel::remove_event(int index) { return run("anim3d.remove_event", Json::object({{"event", index}})); }

Anim3DEdit Anim3DModel::set_clip(const Json& changes) { return run("anim3d.set_clip", changes); }

void Anim3DModel::refresh_markers() const {
    if (markersRevision_ == revision_) return;
    markersRevision_ = revision_;
    markers_.clear();
    markersDerived_ = false;
    if (!clip_) return;
    markers_ = clip_->markers;
    if (!markers_.empty()) return;
    markers_ = anim3d_contact_markers(*clip_, rig_ ? rig_->skeleton.get() : nullptr);
    markersDerived_ = !markers_.empty();
}

const std::vector<AnimMarker>& Anim3DModel::markers() const {
    refresh_markers();
    return markers_;
}

bool Anim3DModel::markers_derived() const {
    refresh_markers();
    return markersDerived_;
}

Anim3DEdit Anim3DModel::set_markers(const std::vector<AnimMarker>& list) {
    Json markers = Json::array();
    for (const AnimMarker& k : list)
        markers.push_back(Json::object({{"name", k.name}, {"time", std::round(double(k.time) * 1e6) / 1e6}}));
    Json a = Json::object({{"markers", std::move(markers)}});
    if (!rigRel_.empty() && rig_) a["rig"] = rigRel_;
    return run("anim3d.sync_markers", std::move(a));
}

Anim3DEdit Anim3DModel::detect_markers() {
    Json a = Json::object({{"detect", true}});
    if (!rigRel_.empty() && rig_) a["rig"] = rigRel_;
    return run("anim3d.sync_markers", std::move(a));
}

Anim3DEdit Anim3DModel::generate(const std::string& kind, const Json& params, const std::string& out, bool overwrite) {
    Anim3DEdit e;
    if (rigRel_.empty()) {
        e.ok = false;
        e.error = "Choose a rig first: a clip is generated for one.";
        return e;
    }
    Json a = Json::object({{"rig", rigRel_}, {"kind", kind}, {"out", out}});
    if (params.is_object() && !params.empty()) a["params"] = params;
    if (overwrite) a["overwrite"] = true;
    const CommandResult r = call_("anim3d.generate", a);
    if (!r.ok) {
        e.ok = false;
        e.error = "anim3d.generate: " + error_text(r.error);
        return e;
    }
    e.result = r.result;
    if (r.result.contains("undo")) e.undo = r.result["undo"];
    return e;
}

Anim3DEdit Anim3DModel::retarget(const std::string& toRig, const std::string& out, bool overwrite, bool matchRest) {
    Anim3DEdit e;
    if (!open_) {
        e.ok = false;
        e.error = "No 3D clip is open.";
        return e;
    }
    Json a = Json::object({{"path", clipRel_}, {"to", toRig}, {"out", out}});
    if (!rigRel_.empty()) a["from"] = rigRel_;
    if (overwrite) a["overwrite"] = true;
    if (!matchRest) a["matchRest"] = false;
    const CommandResult r = call_("anim3d.retarget", a);
    if (!r.ok) {
        e.ok = false;
        e.error = "anim3d.retarget: " + error_text(r.error);
        return e;
    }
    e.result = r.result;
    if (r.result.contains("undo")) e.undo = r.result["undo"];
    return e;
}

// ------------------------------------------------------------------------------------------------------------------ maths --
namespace {

constexpr double kPi = 3.14159265358979323846;

Quat parent_global(const Anim3DRigModel& rig, const Pose& pose, int node) {
    const SkeletonAsset& sk = *rig.skeleton;
    const int parent = sk.nodes[std::size_t(node)].parent;
    if (parent < 0) return Quat{};
    const PoseFrame f = pose_frame(sk, pose);
    return f.rot[std::size_t(parent)];
}

// Two directions perpendicular to `axis` (the same pair for the same axis: ring_angle and ring_point agree).
void plane_basis(Vec3 axis, Vec3& u, Vec3& v) {
    const Vec3 a = normalize(axis);
    const Vec3 helper = std::fabs(a.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0};
    u = normalize(cross(helper, a));
    v = cross(a, u);
}

}  // namespace

Vec3 gizmo_axis_world(const Anim3DRigModel& rig, const Pose& pose, int node, int axis) {
    const Vec3 unit = axis == 0 ? Vec3{1, 0, 0} : axis == 1 ? Vec3{0, 1, 0} : Vec3{0, 0, 1};
    return normalize(parent_global(rig, pose, node).rotate(unit));
}

Quat rotated_local(const Anim3DRigModel& rig, const Pose& pose, int node, int axis, double angle) {
    const Vec3 unit = axis == 0 ? Vec3{1, 0, 0} : axis == 1 ? Vec3{0, 1, 0} : Vec3{0, 0, 1};
    (void)rig;
    return normalize(Quat::axis_angle_deg(unit, float(angle * 180.0 / kPi)) * pose.rotation[std::size_t(node)]);
}

Vec3 bone_head(const Anim3DRigModel& rig, const Pose& pose, int node) {
    const PoseFrame f = pose_frame(*rig.skeleton, pose);
    return f.pos[std::size_t(node)];
}

Vec3 bone_tail(const Anim3DRigModel& rig, const Pose& pose, int node) {
    const PoseFrame f = pose_frame(*rig.skeleton, pose);
    const Rig3D& r = rig.rig;
    for (int c : r.bones)
        if (r.node(c).parent == node) return f.pos[std::size_t(c)];
    const float len = r.length[std::size_t(node)] > 0 ? r.length[std::size_t(node)] : 0.1f;
    Vec3 axis = r.axis[std::size_t(node)];
    if (length_sq(axis) < 1e-8f) axis = {0, 1, 0};
    return f.pos[std::size_t(node)] + f.rot[std::size_t(node)].rotate(axis) * len;
}

bool ring_angle(const ModelViewCamera& cam, double sx, double sy, Vec3 center, Vec3 axis, double& angle) {
    Vec3 hit;
    if (!plane_hit(cam, sx, sy, center, axis, hit)) return false;
    Vec3 u, v;
    plane_basis(axis, u, v);
    const Vec3 d = hit - center;
    angle = std::atan2(double(dot(d, v)), double(dot(d, u)));
    return true;
}

double angle_delta(double from, double to) {
    double d = to - from;
    while (d > kPi) d -= 2 * kPi;
    while (d < -kPi) d += 2 * kPi;
    return d;
}

bool plane_hit(const ModelViewCamera& cam, double sx, double sy, Vec3 point, Vec3 normal, Vec3& out) {
    Vec3 o, d;
    cam.ray(sx, sy, o, d);
    const Vec3 n = normalize(normal);
    const double denom = double(dot(n, d));
    if (std::fabs(denom) < 1e-6) return false;
    const double s = double(dot(n, point - o)) / denom;
    if (s < 0 && !cam.orthographic) return false;
    out = o + d * float(s);
    return true;
}

bool line_param(const ModelViewCamera& cam, double sx, double sy, Vec3 origin, Vec3 direction, double& s) {
    Vec3 o, d;
    cam.ray(sx, sy, o, d);
    const Vec3 l = normalize(direction);
    const Vec3 w = origin - o;
    const double a = double(dot(l, l)), b = double(dot(l, d)), c = double(dot(d, d));
    const double e = double(dot(l, w)), f = double(dot(d, w));
    const double den = a * c - b * b;
    if (std::fabs(den) < 1e-8) return false;
    s = (b * f - c * e) / den;
    return true;
}

double segment_distance(double px, double py, double ax, double ay, double bx, double by) {
    const double dx = bx - ax, dy = by - ay;
    const double len2 = dx * dx + dy * dy;
    double t = len2 > 1e-12 ? ((px - ax) * dx + (py - ay) * dy) / len2 : 0.0;
    t = std::clamp(t, 0.0, 1.0);
    const double cx = ax + dx * t - px, cy = ay + dy * t - py;
    return std::sqrt(cx * cx + cy * cy);
}

Vec3 ring_point(Vec3 center, Vec3 axis, double radius, double angle) {
    Vec3 u, v;
    plane_basis(axis, u, v);
    return center + u * float(std::cos(angle) * radius) + v * float(std::sin(angle) * radius);
}

Anim3DLimb limb_of(const Anim3DRigModel& rig, int endNode) {
    Anim3DLimb l;
    const Rig3D& r = rig.rig;
    if (!r.is_bone(endNode)) return l;
    const int mid = r.node(endNode).parent;
    if (mid < 0 || !r.is_bone(mid)) return l;
    const int root = r.node(mid).parent;
    if (root < 0 || !r.is_bone(root)) return l;
    l.root = root;
    l.mid = mid;
    l.end = endNode;
    return l;
}

Vec3 default_pole(const Anim3DRigModel& rig, const Pose& pose, const Anim3DLimb& limb) {
    const PoseFrame f = pose_frame(*rig.skeleton, pose);
    const Vec3 a = f.pos[std::size_t(limb.root)], b = f.pos[std::size_t(limb.mid)], c = f.pos[std::size_t(limb.end)];
    const Vec3 line = c - a;
    const float len2 = std::max(length_sq(line), 1e-8f);
    const Vec3 onLine = a + line * (dot(b - a, line) / len2);
    Vec3 bend = b - onLine;
    const float upper = length(b - a), lower = length(c - b);
    const float reach = std::max(std::min(upper, lower), 0.2f);
    if (length(bend) < 1e-3f) {
        // A straight limb: bend towards the character's front (+Z), else up.
        bend = std::fabs(normalize(line).z) < 0.9f ? Vec3{0, 0, 1} : Vec3{0, 1, 0};
        bend = bend - normalize(line) * dot(bend, normalize(line));
    }
    return b + normalize(bend) * reach;
}

namespace {
Json vec_json(Vec3 v) { return Json::array({double(v.x), double(v.y), double(v.z)}); }
}  // namespace

Json two_bone_solver(const Anim3DRigModel& rig, const Anim3DLimb& limb, Vec3 target, Vec3 pole) {
    return Json::object({{"type", "twoBone"},
                         {"root", rig.rig.node(limb.root).name},
                         {"mid", rig.rig.node(limb.mid).name},
                         {"end", rig.rig.node(limb.end).name},
                         {"target", vec_json(target)},
                         {"pole", vec_json(pole)}});
}

Json look_at_solver(const Anim3DRigModel& rig, int node, Vec3 target) {
    return Json::object({{"type", "lookAt"}, {"bone", rig.rig.node(node).name}, {"target", vec_json(target)}});
}

bool aims_like_a_head(const Anim3DRigModel& rig, int node) {
    if (node < 0 || node >= rig.rig.node_count()) return false;
    const std::string& role = rig.rig.node(node).role;
    return role == "head" || role == "neck" || role == "eye";
}

}  // namespace fa::editor
