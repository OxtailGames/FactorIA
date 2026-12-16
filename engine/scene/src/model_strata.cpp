// The `strata` field of an `sdf` node: see fa/scene/model_strata.h.
#include "fa/scene/model_strata.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/strings.h"
#include "fa/scene/model_texture.h"

namespace fa {

namespace {

const std::vector<std::string> kKeys = {"height", "color", "hardness", "erosion"};

void check_unit(const Json& layer, const char* key, const std::string& at, std::vector<ModelIssue>& out) {
    auto it = layer.find(key);
    if (it == layer.end()) return;
    const std::string where = at + "/" + key;
    if (!it->is_number())
        out.push_back({where, std::format("{} must be a number from 0 to 1, got {}", key, describe_json_value(*it)),
                       "Example: 0.5."});
    else if (!std::isfinite(it->get<double>()) || it->get<double>() < 0 || it->get<double>() > 1)
        out.push_back({where, std::format("{} {} is outside 0 to 1", key, it->get<double>()),
                       "Use a value from 0 (soft, or no wear) to 1 (hard, or full wear)."});
}

}  // namespace

std::vector<ModelIssue> model_strata_problems(const Json& strata) {
    std::vector<ModelIssue> out;
    if (!strata.is_array()) {
        out.push_back({"", "strata must be a list of layers, got " + describe_json_value(strata),
                       "Example: [{\"height\": 0.2, \"color\": \"#8a7a62\", \"hardness\": 0.9}, {\"height\": 0.5, "
                       "\"hardness\": 0.2, \"erosion\": 0.8}]."});
        return out;
    }
    if (strata.size() > kModelStrataMax) {
        out.push_back({"", std::format("strata has {} layers, at most {} are allowed", strata.size(), kModelStrataMax),
                       "Merge thin layers; the colours blend between layers anyway."});
        return out;
    }
    double previous = 0;
    bool havePrevious = false;
    for (std::size_t i = 0; i < strata.size(); ++i) {
        const std::string at = "/" + std::to_string(i);
        const Json& layer = strata[i];
        if (!layer.is_object()) {
            out.push_back({at, "a layer must be an object, got " + describe_json_value(layer),
                           "Example: {\"height\": 0.2, \"color\": \"#8a7a62\", \"hardness\": 0.9, \"erosion\": 0.5}."});
            continue;
        }
        for (auto it = layer.begin(); it != layer.end(); ++it)
            if (std::find(kKeys.begin(), kKeys.end(), it.key()) == kKeys.end())
                out.push_back({at + "/" + it.key(), "unknown layer field \"" + it.key() + "\"",
                               did_you_mean(it.key(), kKeys) + " Fields: " + join(kKeys, ", ") + "."});
        auto h = layer.find("height");
        if (h == layer.end())
            out.push_back({at + "/height", "a layer needs `height`, the top of the layer in metres",
                           "Example: {\"height\": 0.2}. Layers go from the bottom up, each top higher than the last."});
        else if (!h->is_number() || !std::isfinite(h->get<double>()))
            out.push_back({at + "/height", "height must be a number (metres), got " + describe_json_value(*h),
                           "The top of the layer along `strataAxis`, in the sdf's own space."});
        else {
            const double v = h->get<double>();
            if (havePrevious && v <= previous)
                out.push_back({at + "/height",
                               std::format("height {} is not above the layer before it ({})", v, previous),
                               "List the layers from the bottom up with a higher `height` each; the last layer "
                               "extends upwards."});
            previous = v;
            havePrevious = true;
        }
        if (auto c = layer.find("color"); c != layer.end() && !model_parse_color(*c))
            out.push_back({at + "/color", "color must be [r, g, b] or \"#rrggbb\", got " + describe_json_value(*c),
                           "Example: \"#8a7a62\"."});
        check_unit(layer, "hardness", at, out);
        check_unit(layer, "erosion", at, out);
    }
    return out;
}

std::vector<ModelSdfStratum> model_strata_parse(const Json& strata) {
    std::vector<ModelSdfStratum> out;
    if (!model_strata_problems(strata).empty()) return out;
    for (const Json& layer : strata) {
        ModelSdfStratum s;
        s.height = layer["height"].get<float>();
        if (auto c = layer.find("color"); c != layer.end()) s.color = model_parse_color(*c).value_or(s.color);
        if (auto it = layer.find("hardness"); it != layer.end()) s.hardness = it->get<float>();
        if (auto it = layer.find("erosion"); it != layer.end()) s.erosion = it->get<float>();
        out.push_back(s);
    }
    return out;
}

}  // namespace fa
