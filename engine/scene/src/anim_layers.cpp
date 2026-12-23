#include "fa/scene/anim_layers.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/strings.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/skeleton.h"

namespace fa {

namespace {

using Issues = std::vector<AnimGraphIssue>;

// A feather longer than any chain says the same as this one.
constexpr int kMaxFeather = 4096;

void problem(Issues& out, std::string pointer, std::string message, std::string hint, bool warning = false) {
    out.push_back({false, std::move(pointer), std::move(message), std::move(hint), warning, 0, false});
}

std::string escaped_key(const std::string& key) {
    std::string out;
    for (const char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

void check_keys(Issues& out, const std::string& pointer, const Json& object, const std::vector<std::string>& valid,
                const char* what) {
    for (auto it = object.begin(); it != object.end(); ++it)
        if (std::find(valid.begin(), valid.end(), it.key()) == valid.end())
            problem(out, pointer + "/" + escaped_key(it.key()), std::format("unknown key '{}' in {}", it.key(), what),
                    did_you_mean(it.key(), valid));
}

void read_names(Issues& out, const Json& value, const std::string& pointer, const char* what, const char* example,
                std::vector<std::string>& names) {
    if (value.is_string()) {
        names.push_back(value.get<std::string>());
        return;
    }
    if (!value.is_array()) {
        problem(out, pointer, std::format("{} must be a list of names, got {}", what, describe_json_value(value)),
                example);
        return;
    }
    for (std::size_t i = 0; i < value.size(); ++i) {
        if (value[i].is_string() && !value[i].get_ref<const std::string&>().empty())
            names.push_back(value[i].get<std::string>());
        else
            problem(out, pointer + "/" + std::to_string(i),
                    std::format("an entry of {} must be a name, got {}", what, describe_json_value(value[i])), example);
    }
}

float unit(double v) {
    if (!std::isfinite(v)) return 0.0f;
    return float(std::clamp(v, 0.0, 1.0));
}

}  // namespace

std::vector<AnimGraphIssue> read_anim_mask(const Json& mask, const std::string& pointer, AnimMaskDef& out) {
    out = AnimMaskDef{};
    Issues issues;
    static const char* kBones = "Example: \"bones\": [\"spine*\", \"role:arm_upper.L\"].";
    if (mask.is_array()) {
        read_names(issues, mask, pointer, "`mask`", kBones, out.bones);
        return issues;
    }
    if (!mask.is_object()) {
        problem(issues, pointer,
                "`mask` must be an object, a list of bones or the name of a mask, got " + describe_json_value(mask),
                "Example: \"mask\": {\"bones\": [\"spine*\"]}.");
        return issues;
    }
    check_keys(issues, pointer, mask, {"bones", "without", "weights", "children", "feather", "morphs"}, "a mask");
    if (auto it = mask.find("bones"); it != mask.end())
        read_names(issues, *it, pointer + "/bones", "`bones`", kBones, out.bones);
    if (auto it = mask.find("without"); it != mask.end())
        read_names(issues, *it, pointer + "/without", "`without`", "Example: \"without\": [\"role:head\"].",
                   out.without);
    if (auto it = mask.find("morphs"); it != mask.end())
        read_names(issues, *it, pointer + "/morphs", "`morphs`", "Example: \"morphs\": [\"*\"].", out.morphs);
    if (auto it = mask.find("weights"); it != mask.end()) {
        if (!it->is_object())
            problem(issues, pointer + "/weights",
                    "`weights` must be an object, bone -> 0..1, got " + describe_json_value(*it),
                    "Example: \"weights\": {\"spine_1\": 0.3}.");
        else
            for (auto w = it->begin(); w != it->end(); ++w) {
                const std::string at = pointer + "/weights/" + escaped_key(w.key());
                if (!w->is_number() || !(w->get<double>() >= 0.0 && w->get<double>() <= 1.0))
                    problem(issues, at, "the weight of '" + w.key() + "' must be a number from 0 to 1",
                            "Example: \"spine_1\": 0.3.");
                if (w->is_number()) out.weights.emplace_back(w.key(), unit(w->get<double>()));
            }
    }
    if (auto it = mask.find("children"); it != mask.end()) {
        if (it->is_boolean())
            out.children = it->get<bool>();
        else
            problem(issues, pointer + "/children", "`children` must be true or false, got " + describe_json_value(*it),
                    "Example: \"children\": false.");
    }
    if (auto it = mask.find("feather"); it != mask.end()) {
        if (it->is_number() && it->get<double>() >= 0.0)
            out.feather = int(std::min(it->get<double>(), double(kMaxFeather)));
        else
            problem(issues, pointer + "/feather", "`feather` must be a number of bones, 0 or more",
                    "Example: \"feather\": 2.");
    }
    return issues;
}

std::vector<AnimGraphIssue> read_anim_layers(const Json& layers, const Json& masks, const std::string& pointer,
                                             std::vector<AnimLayerDef>& out,
                                             const std::vector<AnimLayerDef>& elsewhere) {
    out.clear();
    Issues issues;
    static const char* kExample =
        "Example: [{\"name\": \"upper\", \"mask\": {\"bones\": [\"spine*\"]}, \"clip\": \"Aim\"}].";
    if (layers.is_null()) return issues;
    if (!layers.is_array()) {
        problem(issues, pointer, "`layers` must be an array, got " + describe_json_value(layers), kExample);
        return issues;
    }
    static const std::vector<std::string> keys{"name",   "weight",      "mode",  "space", "mask", "clip", "blend",
                                               "states", "transitions", "state", "speed", "loop", "sync", "root"};
    std::vector<std::size_t> from;  // the index in `layers` of every entry of `out`
    for (std::size_t i = 0; i < layers.size(); ++i) {
        const Json& l = layers[i];
        const std::string at = pointer + "/" + std::to_string(i);
        if (!l.is_object()) {
            problem(issues, at, "a layer must be an object, got " + describe_json_value(l), kExample);
            continue;
        }
        check_keys(issues, at, l, keys, "a layer");
        AnimLayerDef d;
        d.name = std::format("layer{}", i);
        auto text = [&](const char* key, std::string& into, const char* example) {
            auto it = l.find(key);
            if (it == l.end()) return false;
            if (!it->is_string()) {
                problem(issues, at + "/" + key,
                        std::format("`{}` of a layer must be a text, got {}", key, describe_json_value(*it)), example);
                return false;
            }
            into = it->get<std::string>();
            return true;
        };
        std::string name;
        if (text("name", name, "Example: \"name\": \"upper\".") && !name.empty()) d.name = name;
        for (const AnimLayerDef& other : out)
            if (other.name == d.name)
                problem(issues, at + "/name", "two layers are called '" + d.name + "'", "Give each its own name.");
        if (auto it = l.find("weight"); it != l.end()) {
            if (it->is_number()) {
                const double v = it->get<double>();
                if (!(v >= 0.0 && v <= 1.0))
                    problem(issues, at + "/weight",
                            "`weight` of a layer must be a number from 0 to 1, got " + describe_json_value(*it),
                            "Example: \"weight\": 1 or \"weight\": \"aim\".");
                d.weight = unit(v);
            } else if (it->is_boolean())
                d.weight = it->get<bool>() ? 1.0f : 0.0f;
            else if (it->is_string() && !it->get_ref<const std::string&>().empty())
                d.weightParam = it->get<std::string>();
            else
                problem(issues, at + "/weight", "`weight` must be a number from 0 to 1 or the name of a parameter",
                        "Example: \"weight\": 1 or \"weight\": \"aim\".");
        }
        auto choice = [&](const char* key, const char* first, const char* second) {
            std::string value = first;
            if (!text(key, value, "")) return false;
            if (value != first && value != second)
                problem(issues, at + "/" + key,
                        std::format("`{}` of a layer is \"{}\" or \"{}\", not '{}'", key, first, second, value),
                        did_you_mean(value, std::vector<std::string>{first, second}));
            return value == second;
        };
        d.additive = choice("mode", "override", "additive");
        d.modelSpace = choice("space", "local", "model");
        text("clip", d.clip, "Example: \"clip\": \"Aim\".");
        text("state", d.state, "Example: \"state\": \"idle\".");
        text("sync", d.sync, "Example: \"sync\": \"base\".");
        if (auto it = l.find("states"); it != l.end()) {
            if (it->is_object())
                d.states = *it;
            else
                problem(issues, at + "/states", "`states` must be an object of named states",
                        "Example: \"states\": {\"idle\": {\"clip\": \"Idle\"}}.");
        }
        if (auto it = l.find("transitions"); it != l.end()) {
            if (it->is_array())
                d.transitions = *it;
            else
                problem(issues, at + "/transitions", "`transitions` must be an array",
                        "Example: \"transitions\": [{\"from\": \"idle\", \"to\": \"aim\", \"when\": \"aiming\"}].");
        }
        if (auto it = l.find("blend"); it != l.end()) {
            AnimBlendDef blend;
            for (AnimGraphIssue& issue : read_anim_blend(*it, at + "/blend", blend)) issues.push_back(std::move(issue));
            if (it->is_object()) d.blend = *it;
        }
        if (auto it = l.find("speed"); it != l.end()) {
            if (it->is_number() && std::isfinite(it->get<double>()))
                d.speed = float(std::clamp(it->get<double>(), 0.0, 1000.0));
            else
                problem(issues, at + "/speed", "`speed` of a layer must be a number", "Example: \"speed\": 1.5.");
        }
        if (auto it = l.find("loop"); it != l.end()) {
            if (it->is_boolean()) {
                d.hasLoop = true;
                d.loop = it->get<bool>();
            } else {
                problem(issues, at + "/loop", "`loop` must be true or false", "Example: \"loop\": false.");
            }
        }
        if (auto it = l.find("root"); it != l.end()) {
            if (it->is_boolean())
                d.root = it->get<bool>();
            else
                problem(issues, at + "/root", "`root` must be true or false", "Example: \"root\": true.");
        }
        if (auto it = l.find("mask"); it != l.end() && !it->is_null()) {
            d.masked = true;
            if (it->is_string()) {
                const std::string& mask = it->get_ref<const std::string&>();
                const auto named = masks.is_object() ? masks.find(mask) : masks.end();
                if (masks.is_object() && named != masks.end()) {
                    // What is wrong inside a named mask is reported where the masks are.
                    read_anim_mask(*named, at + "/mask", d.mask);
                } else {
                    std::vector<std::string> names;
                    if (masks.is_object())
                        for (auto m = masks.begin(); m != masks.end(); ++m) names.push_back(m.key());
                    const std::string close = did_you_mean(mask, names);
                    problem(issues, at + "/mask", "there is no mask called '" + mask + "'",
                            (close.empty() ? std::string() : close + " ") +
                                "Named masks are the `masks` of the graph file; for bones write {\"bones\": [\"" +
                                mask + "\"]}.");
                    d.mask.bones = {mask};  // the likely meaning: the layer is not let loose on the whole body
                }
            } else {
                for (AnimGraphIssue& issue : read_anim_mask(*it, at + "/mask", d.mask))
                    issues.push_back(std::move(issue));
            }
        }
        if (!d.states.empty() && (!d.clip.empty() || !d.blend.is_null()))
            problem(issues, at, "layer '" + d.name + "' has `states` and also `clip` or `blend`; the states are used",
                    "Keep one of them.", true);
        else if (!d.clip.empty() && !d.blend.is_null())
            problem(issues, at, "layer '" + d.name + "' has both `clip` and `blend`; the blend is used",
                    "Keep one of them.", true);
        out.push_back(std::move(d));
        from.push_back(i);
    }
    for (std::size_t i = 0; i < out.size(); ++i) {
        AnimLayerDef& d = out[i];
        if (d.sync.empty() || d.sync == "base") continue;
        std::vector<std::string> others{"base"};
        for (std::size_t j = 0; j < out.size(); ++j)
            if (j != i) others.push_back(out[j].name);
        for (const AnimLayerDef& other : elsewhere)
            if (other.name != d.name) others.push_back(other.name);
        // A graph file does not know the inline layers of the Animators that use it, so this only warns.
        if (std::find(others.begin(), others.end(), d.sync) == others.end())
            problem(issues, pointer + "/" + std::to_string(from[i]) + "/sync",
                    "there is no other layer called '" + d.sync + "' to sync with", did_you_mean(d.sync, others), true);
    }
    return issues;
}

void merge_anim_layers(const std::vector<AnimLayerDef>& file, const std::vector<AnimLayerDef>& own,
                       std::vector<AnimLayerDef>& out) {
    out = file;
    for (const AnimLayerDef& d : own) {
        const auto same = std::find_if(out.begin(), out.end(), [&](const AnimLayerDef& o) { return o.name == d.name; });
        if (same != out.end())
            *same = d;
        else
            out.push_back(d);
    }
}

std::vector<AnimGraphIssue> anim_mask_weights(const SkeletonAsset& sk, const AnimMaskDef& mask,
                                              const std::string& pointer, std::vector<float>& out) {
    Issues issues;
    const std::size_t n = sk.nodes.size();
    out.assign(n, 0.0f);

    // The names a suggestion is drawn from: the joints, or every node of a model with no skin.
    std::vector<std::string> names;
    if (!sk.skins.empty())
        for (const int j : sk.skins.front().joints)
            if (j >= 0 && std::size_t(j) < n) names.push_back(sk.nodes[std::size_t(j)].name);
    if (names.empty())
        for (const SkelNode& node : sk.nodes) names.push_back(node.name);

    std::vector<int> found;
    auto match = [&](const std::string& entry, const std::string& at) {
        found.clear();
        if (entry.starts_with("role:")) {
            std::string role = entry.substr(5), side;
            if (role.size() > 2 && role[role.size() - 2] == '.') {
                const char s = role.back();
                if (s == 'L' || s == 'l') side = "l";
                if (s == 'R' || s == 'r') side = "r";
                if (!side.empty()) role.resize(role.size() - 2);
            }
            for (std::size_t i = 0; i < n; ++i)
                if (!role.empty() && sk.nodes[i].role == role && (side.empty() || sk.nodes[i].side == side))
                    found.push_back(int(i));
            if (!found.empty()) return;
            std::vector<std::string> roles;
            for (const SkelNode& node : sk.nodes) {
                if (node.role.empty()) continue;
                std::string r = "role:" + node.role;
                if (node.side == "l") r += ".L";
                if (node.side == "r") r += ".R";
                if (std::find(roles.begin(), roles.end(), r) == roles.end()) roles.push_back(std::move(r));
            }
            problem(issues, at, "no bone of the model has the rig role of '" + entry + "'",
                    roles.empty() ? "This model carries no rig roles (rig.bake writes them): name its bones."
                                  : did_you_mean(entry, roles));
            return;
        }
        const bool glob = entry.find('*') != std::string::npos;
        for (std::size_t i = 0; i < n; ++i)
            if (glob ? glob_match(entry, sk.nodes[i].name) : sk.nodes[i].name == entry) found.push_back(int(i));
        if (found.empty())
            problem(issues, at, (glob ? "no bone of the model matches '" : "the model has no bone '") + entry + "'",
                    did_you_mean(entry, names));
    };
    auto mark = [&](const std::vector<std::string>& entries, const char* key, std::vector<char>& set) {
        for (std::size_t e = 0; e < entries.size(); ++e) {
            match(entries[e], pointer + "/" + key + "/" + std::to_string(e));
            for (const int i : found) set[std::size_t(i)] = 1;
        }
        if (!mask.children) return;
        for (const int i : sk.order) {  // parents first
            const int p = sk.nodes[std::size_t(i)].parent;
            if (p >= 0 && set[std::size_t(p)]) set[std::size_t(i)] = 1;
        }
    };

    const bool onlyWeights = mask.bones.empty() && mask.without.empty() && !mask.weights.empty();
    std::vector<char> in(n, mask.bones.empty() && !onlyWeights ? 1 : 0), taken(n, 0);
    if (!mask.bones.empty()) mark(mask.bones, "bones", in);
    if (!mask.without.empty()) mark(mask.without, "without", taken);
    for (std::size_t i = 0; i < n; ++i)
        if (taken[i]) in[i] = 0;

    // The weight ramps over the first `feather` bones of every chain the mask starts.
    std::vector<int> depth(n, 0);
    for (const int i : sk.order) {
        const std::size_t k = std::size_t(i);
        if (!in[k]) continue;
        const int p = sk.nodes[k].parent;
        depth[k] = p >= 0 && in[std::size_t(p)] ? std::min(depth[std::size_t(p)] + 1, kMaxFeather) : 0;
        out[k] = std::min(1.0f, float(depth[k] + 1) / float(mask.feather + 1));
    }
    for (const auto& [entry, weight] : mask.weights) {
        match(entry, pointer + "/weights/" + escaped_key(entry));
        for (const int i : found) out[std::size_t(i)] = weight;
    }
    if (std::none_of(out.begin(), out.end(), [](float w) { return w > 0.0f; }) && issues.empty())
        problem(issues, pointer, "the mask leaves no bone with a weight", "Check `bones` against `without`.");
    return issues;
}

}  // namespace fa
