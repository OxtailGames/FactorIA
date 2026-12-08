// Drawing the knob values of model variants (fa/tooling/model_variants.h).
#include "fa/tooling/model_variants.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>
#include <optional>
#include <set>

#include "fa/core/math.h"
#include "fa/core/strings.h"
#include "fa/scene/model_texture.h"

namespace fa {

namespace {

double round_to(double v, int decimals) {
    const double k = std::pow(10.0, decimals);
    return std::round(v * k) / k;
}

std::string num(double v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%g", round_to(v, 4));
    return buf;
}

bool whole(double v) { return std::isfinite(v) && v == std::floor(v); }

// What a knob is drawn from.
struct Plan {
    const ModelKnob* knob = nullptr;
    double lo = 0, hi = 0;  // numbers
    double anchor = 0, step = 0;
    double first = 0, last = 0;  // the grid indexes inside [lo, hi] when `step` > 0
};

std::string why_not_varied(const ModelKnob& k) {
    if (k.type == "string" && k.choices.empty())
        return "it is free text with no `choices`, so there is nothing to draw from";
    if (k.type == "number" && k.choices.empty() && !(k.min && k.max))
        return "it has no min and max, so its range is unknown";
    return "";
}

void rgb_to_hsv(double r, double g, double b, double& h, double& s, double& v) {
    const double mx = std::max({r, g, b}), mn = std::min({r, g, b}), d = mx - mn;
    v = mx;
    s = mx <= 0 ? 0 : d / mx;
    if (d <= 0) {
        h = 0;
    } else if (mx == r) {
        h = std::fmod((g - b) / d, 6.0) / 6.0;
    } else if (mx == g) {
        h = ((b - r) / d + 2.0) / 6.0;
    } else {
        h = ((r - g) / d + 4.0) / 6.0;
    }
    if (h < 0) h += 1.0;
}

void hsv_to_rgb(double h, double s, double v, double& r, double& g, double& b) {
    h = h - std::floor(h);
    const double c = v * s, x = c * (1.0 - std::fabs(std::fmod(h * 6.0, 2.0) - 1.0)), m = v - c;
    const int sector = int(h * 6.0) % 6;
    double rr = 0, gg = 0, bb = 0;
    switch (sector) {
        case 0: rr = c, gg = x; break;
        case 1: rr = x, gg = c; break;
        case 2: gg = c, bb = x; break;
        case 3: gg = x, bb = c; break;
        case 4: rr = x, bb = c; break;
        default: rr = c, bb = x; break;
    }
    r = rr + m, g = gg + m, b = bb + m;
}

double clamp01(double v) { return std::min(1.0, std::max(0.0, v)); }

// A colour near `def`: the hue moves up to 0.08 of the circle either way, the saturation and value by up to 20% and 25%.
Json jitter_color(const Json& def, Rng& rng) {
    const auto parsed = model_parse_color(def);
    const double hueDraw = rng.next_float(), satDraw = rng.next_float(), valDraw = rng.next_float();
    if (!parsed) return def;
    double h = 0, s = 0, v = 0;
    rgb_to_hsv(parsed->x, parsed->y, parsed->z, h, s, v);
    h += (hueDraw - 0.5) * 0.16;
    s = clamp01(s * (0.8 + 0.4 * satDraw));
    v = clamp01(v * (0.75 + 0.5 * valDraw));
    double r = 0, g = 0, b = 0;
    hsv_to_rgb(h, s, v, r, g, b);
    if (def.is_string()) {
        char buf[16];
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x", int(std::lround(clamp01(r) * 255)),
                      int(std::lround(clamp01(g) * 255)), int(std::lround(clamp01(b) * 255)));
        return buf;
    }
    Json out = Json::array({round_to(clamp01(r), 3), round_to(clamp01(g), 3), round_to(clamp01(b), 3)});
    if (def.is_array() && def.size() == 4) out.push_back(def[3]);
    return out;
}

Json draw_number(const Plan& p, Rng& rng) {
    const double u = rng.next_float();
    double v;
    if (p.step > 0) {
        const double count = p.last - p.first + 1;
        const double idx = p.first + std::min(p.last - p.first, std::floor(u * count));
        v = p.anchor + idx * p.step;
    } else {
        v = p.lo + (p.hi - p.lo) * u;
    }
    v = std::min(p.hi, std::max(p.lo, round_to(v, 4)));
    return whole(v) ? Json(static_cast<long long>(v)) : Json(v);
}

}  // namespace

Result<std::vector<ModelKnobValues>> draw_model_variants(const ModelDoc& doc, const ModelVariantRequest& request,
                                                         std::vector<std::string>& warnings) {
    if (request.count < 1 || request.count > kModelVariantsMax)
        return make_error(
            std::format("/count: {} variants asked for; a call draws 1 to {}.", request.count, kModelVariantsMax),
            "Draw fewer, or call again with another seed.");
    if (doc.knobs.empty())
        return make_error("The document declares no knobs, so there is nothing to vary.",
                          "Add a knob and bind a field to it: model.edit "
                          "{\"op\":\"knob\",\"knob\":\"width\",\"values\":{\"default\":2,"
                          "\"min\":1,\"max\":4,\"doc\":\"Width in metres.\"}} then model.edit "
                          "{\"op\":\"bind\",\"target\":\"<node id>\","
                          "\"param\":\"size/0\",\"knob\":\"width\"}.");
    std::vector<std::string> names;
    for (const ModelKnob& k : doc.knobs) names.push_back(k.name);

    // which knobs vary
    std::set<std::string> chosen;
    if (!request.vary.empty()) {
        for (std::size_t i = 0; i < request.vary.size(); ++i) {
            const std::string& name = request.vary[i];
            const ModelKnob* k = doc.knob(name);
            if (!k)
                return make_error(std::format("/vary/{}: the document has no knob \"{}\".", i, name),
                                  did_you_mean(name, names) + " Knobs: " + join(names, ", ") + ".");
            if (const std::string why = why_not_varied(*k);
                !why.empty() && !(k->type == "number" && request.ranges.count(name)))
                return make_error(std::format("/vary/{}: knob \"{}\" cannot be varied: {}.", i, name, why),
                                  k->type == "number"
                                      ? "Give `ranges` {\"" + name +
                                            "\": [min, max]}, or declare min and max (model.edit "
                                            "{\"op\":\"knob\",\"knob\":\"" +
                                            name + "\",\"values\":{\"min\":..,\"max\":..}})."
                                      : "Give the knob `choices` (model.edit {\"op\":\"knob\",\"knob\":\"" + name +
                                            "\",\"values\":{\"choices\":[..]}}), or leave it out of `vary`.");
            chosen.insert(name);
        }
    } else {
        for (const ModelKnob& k : doc.knobs) {
            if (k.type == "boolean") continue;  // a switch varies only when it is named
            if (const std::string why = why_not_varied(k); !why.empty()) {
                if (!(k.type == "number" && request.ranges.count(k.name))) {
                    warnings.push_back("Knob \"" + k.name + "\" is not varied: " + why + ".");
                    continue;
                }
            }
            chosen.insert(k.name);
        }
        if (chosen.empty())
            return make_error(
                "None of the document's knobs can be varied (" + join(names, ", ") + ").",
                "Numbers need min and max, text needs `choices`; model.edit {\"op\":\"knob\",...} changes a "
                "knob. Name a switch in `vary` to flip it.");
    }
    for (const auto& [name, range] : request.ranges)
        if (const ModelKnob* k = doc.knob(name); k && chosen.count(name) && k->type != "number")
            return make_error(
                "/ranges/" + name + ": knob \"" + name + "\" is " +
                    (k->type == "boolean" ? "a switch" : "a " + k->type) + ", and a range narrows a number.",
                "Remove the range" +
                    std::string(k->choices.empty() ? "." : ", or narrow the knob's `choices` with model.edit."));
    for (const auto& [name, range] : request.ranges)
        if (!chosen.count(name)) {
            const ModelKnob* k = doc.knob(name);
            return make_error("/ranges/" + name +
                                  (k ? ": knob \"" + name + "\" is not varied, so a range does nothing."
                                     : ": the document has no knob \"" + name + "\"."),
                              k ? "Add it to `vary`, or remove the range."
                                : did_you_mean(name, names) + " Knobs: " + join(names, ", ") + ".");
        }

    // what each draws from
    std::vector<Plan> plans;
    for (const ModelKnob& k : doc.knobs) {
        if (!chosen.count(k.name)) continue;
        Plan p;
        p.knob = &k;
        if (k.type == "number" && k.choices.empty()) {
            std::optional<double> lo = k.min, hi = k.max;
            if (const auto r = request.ranges.find(k.name); r != request.ranges.end()) {
                const double a = r->second.first, b = r->second.second;
                if (!(a <= b) || !std::isfinite(a) || !std::isfinite(b))
                    return make_error("/ranges/" + k.name + ": [" + num(a) + ", " + num(b) + "] is not a range.",
                                      "Give [min, max] with min not above max.");
                if ((k.min && a < *k.min) || (k.max && b > *k.max))
                    return make_error(
                        "/ranges/" + k.name + ": [" + num(a) + ", " + num(b) + "] is outside what the knob allows (" +
                            (k.min ? num(*k.min) : "-inf") + " to " + (k.max ? num(*k.max) : "inf") + ").",
                        "A range narrows the declared one: stay inside it, or change the knob's min and max "
                        "with model.edit.");
                lo = a, hi = b;
            }
            p.lo = *lo, p.hi = *hi;
            p.step = k.step.value_or(0);
            if (p.step <= 0 && whole(k.def.get<double>()) && whole(p.lo) && whole(p.hi)) p.step = 1;  // an integer knob
            if (p.step > 0) {
                p.anchor = k.min.value_or(p.lo);
                p.first = std::ceil((p.lo - p.anchor) / p.step - 1e-9);
                p.last = std::floor((p.hi - p.anchor) / p.step + 1e-9);
                if (p.first > p.last)
                    return make_error("/ranges/" + k.name + ": no step of " + num(p.step) + " falls in [" + num(p.lo) +
                                          ", " + num(p.hi) + "].",
                                      "Widen the range, or change the knob's step.");
            }
        } else if (k.type == "number") {
            // choices narrowed by a range
            if (const auto r = request.ranges.find(k.name); r != request.ranges.end()) {
                bool any = false;
                for (const Json& c : k.choices)
                    any = any ||
                          (c.is_number() && c.get<double>() >= r->second.first && c.get<double>() <= r->second.second);
                if (!any)
                    return make_error("/ranges/" + k.name + ": none of the choices of \"" + k.name + "\" is inside [" +
                                          num(r->second.first) + ", " + num(r->second.second) + "].",
                                      "Widen the range.");
            }
        }
        plans.push_back(p);
    }

    // draw
    Rng rng(request.seed);
    std::vector<ModelKnobValues> out;
    std::set<std::string> seen;
    const int maxAttempts = request.count * 50 + 50;  // a work count, not time: the same on every machine
    for (int attempt = 0; attempt < maxAttempts && int(out.size()) < request.count; ++attempt) {
        ModelKnobValues values;
        for (const Plan& p : plans) {
            const ModelKnob& k = *p.knob;
            Json v;
            if (k.type == "boolean") {
                v = rng.chance(0.5f);
            } else if (!k.choices.empty()) {
                std::vector<const Json*> pool;
                const auto r = request.ranges.find(k.name);
                for (const Json& c : k.choices)
                    if (k.type != "number" || r == request.ranges.end() ||
                        (c.is_number() && c.get<double>() >= r->second.first && c.get<double>() <= r->second.second))
                        pool.push_back(&c);
                v = *pool[std::size_t(rng.range_int(0, int(pool.size()) - 1))];
            } else if (k.type == "number") {
                v = draw_number(p, rng);
            } else {
                v = jitter_color(k.def, rng);
            }
            values[k.name] = v;
        }
        if (seen.insert(Json(values).dump()).second) out.push_back(std::move(values));
    }
    if (int(out.size()) < request.count)
        warnings.push_back(std::format("Only {} distinct variants came out of {} asked for: the varied knobs allow few "
                                       "combinations. Vary more knobs, widen the ranges, or ask for fewer.",
                                       out.size(), request.count));
    return out;
}

Json model_variant_document(const Json& source, const ModelKnobValues& values) {
    Json doc = source;
    for (const auto& [name, value] : values)
        if (doc.contains("knobs") && doc["knobs"].is_object() && doc["knobs"].contains(name) &&
            doc["knobs"][name].is_object())
            doc["knobs"][name]["default"] = value;
    doc.erase("output");
    return doc;
}

}  // namespace fa
