#include "fa/tooling/palette_ramps.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>

#include "fa/core/palette.h"
#include "fa/tooling/colour_contrast.h"

namespace fa {

namespace {

constexpr double kPi = 3.14159265358979323846;

double wrap360(double deg) {
    deg = std::fmod(deg, 360.0);
    return deg < 0 ? deg + 360.0 : deg;
}

// Linear sRGB of an OKLab colour (Ottosson's matrices).
std::array<double, 3> linear_from_oklab(double L, double a, double b) {
    const double l = std::pow(L + 0.3963377774 * a + 0.2158037573 * b, 3);
    const double m = std::pow(L - 0.1055613458 * a - 0.0638541728 * b, 3);
    const double s = std::pow(L - 0.0894841775 * a - 1.2914855480 * b, 3);
    return {4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s};
}

bool in_gamut(const std::array<double, 3>& c) {
    return std::all_of(c.begin(), c.end(), [](double v) { return v >= -1e-4 && v <= 1.0 + 1e-4; });
}

// The largest chroma of lightness L and hue h (degrees) that is still an sRGB colour.
double max_chroma(double L, double hueDeg) {
    const double hr = hueDeg * kPi / 180.0, ca = std::cos(hr), sb = std::sin(hr);
    double lo = 0, hi = 0.4;
    for (int i = 0; i < 28; ++i) {
        const double mid = 0.5 * (lo + hi);
        if (in_gamut(linear_from_oklab(L, mid * ca, mid * sb)))
            lo = mid;
        else
            hi = mid;
    }
    return lo;
}

std::uint8_t byte_from_linear(double v) {
    v = std::clamp(v, 0.0, 1.0);
    const double s = v <= 0.0031308 ? 12.92 * v : 1.055 * std::pow(v, 1.0 / 2.4) - 0.055;
    return static_cast<std::uint8_t>(std::lround(std::clamp(s, 0.0, 1.0) * 255.0));
}

std::array<double, 3> oklab_of(const RampColour& c) {
    const float rgb[3] = {c.r / 255.0f, c.g / 255.0f, c.b / 255.0f};
    const auto lab = oklab_from_srgb(rgb);
    return {lab[0], lab[1], lab[2]};
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

std::string label(int ramp, int step) { return std::format("ramp {} step {}", ramp + 1, step + 1); }

}  // namespace

std::string ramp_colour_hex(const RampColour& c) { return std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b); }

Result<std::vector<Ramp>> generate_ramps(const RampSpec& spec) {
    auto bad = [](const std::string& pointer, const std::string& what, const std::string& hint) {
        return Error{pointer + ": " + what, hint};
    };
    if (spec.hues.empty() || spec.hues.size() > std::size_t(kMaxRamps))
        return bad("/hues", "a palette has 1 to 16 ramps.", "Pass 1 to 16 hues in degrees, or `count`.");
    for (std::size_t i = 0; i < spec.hues.size(); ++i)
        if (!std::isfinite(spec.hues[i]))
            return bad("/hues/" + std::to_string(i), "a hue must be a finite number of degrees.", "Use 0 to 360.");
    if (spec.steps < kMinRampSteps || spec.steps > kMaxRampSteps)
        return bad("/steps", std::format("{} steps per ramp is outside 2 to 16.", spec.steps), "Use 2 to 16.");
    if (!std::isfinite(spec.hueShift) || std::abs(spec.hueShift) > 180.0)
        return bad("/hueShift", "the hue shift is a number of degrees from -180 to 180.",
                   "Typical values are 10 to 30.");
    auto unit = [](double v) { return std::isfinite(v) && v >= 0.0 && v <= 1.0; };
    if (!unit(spec.satEnds) || !unit(spec.satMiddle))
        return bad("/saturation", "saturation is 0 to 1.", "Use a number, or {\"min\":0.4,\"max\":0.9}.");
    if (!unit(spec.valueMin) || !unit(spec.valueMax) || spec.valueMin >= spec.valueMax)
        return bad("/value", "value needs 0 <= min < max <= 1.", "Example: {\"min\":0.2,\"max\":0.92}.");

    std::vector<Ramp> ramps;
    for (const double baseHue : spec.hues) {
        Ramp ramp;
        ramp.baseHue = wrap360(baseHue);
        // toward OKLCh hue 90 the shorter way round
        double toWarm = wrap360(90.0 - ramp.baseHue);
        if (toWarm > 180.0) toWarm -= 360.0;
        const double dir = toWarm >= 0 ? 1.0 : -1.0;
        for (int i = 0; i < spec.steps; ++i) {
            const double t = double(i) / double(spec.steps - 1);
            const double L = spec.valueMin + (spec.valueMax - spec.valueMin) * t;
            const double hue = wrap360(ramp.baseHue + dir * spec.hueShift * (t - 0.5));
            const double bell = std::sin(kPi * t);  // 0 at the ends, 1 in the middle
            const double sat = spec.satEnds + (spec.satMiddle - spec.satEnds) * bell;
            const double chroma = sat * max_chroma(L, hue);
            const double hr = hue * kPi / 180.0;
            const auto lin = linear_from_oklab(L, chroma * std::cos(hr), chroma * std::sin(hr));
            RampColour c;
            c.r = byte_from_linear(lin[0]);
            c.g = byte_from_linear(lin[1]);
            c.b = byte_from_linear(lin[2]);
            c.lightness = L;
            c.hue = hue;
            ramp.colours.push_back(c);
        }
        ramps.push_back(std::move(ramp));
    }
    return ramps;
}

std::vector<RampWarning> check_ramps(const std::vector<Ramp>& ramps) {
    std::vector<RampWarning> out;
    for (std::size_t r = 0; r < ramps.size(); ++r) {
        const auto& cs = ramps[r].colours;
        for (std::size_t s = 0; s + 1 < cs.size(); ++s) {
            const double a = colour::relative_luminance(cs[s].r, cs[s].g, cs[s].b);
            const double b = colour::relative_luminance(cs[s + 1].r, cs[s + 1].g, cs[s + 1].b);
            const double ratio = colour::contrast_ratio(a, b);
            if (ratio >= kRampMinContrast) continue;
            RampWarning w;
            w.kind = "low_contrast";
            w.ramp = int(r);
            w.step = int(s);
            w.otherRamp = int(r);
            w.otherStep = int(s + 1);
            w.value = round3(ratio);
            w.message = std::format("ramp {} steps {} and {} are too close (contrast {:.2f}, at least {:.2f} reads as "
                                    "two shades): use fewer "
                                    "steps or a wider value range.",
                                    r + 1, s + 1, s + 2, ratio, kRampMinContrast);
            out.push_back(std::move(w));
        }
    }
    // colours that collide: two entries closer than kRampMinDistance in OKLab (the same ramp's neighbours included)
    std::vector<std::array<double, 3>> labs;
    std::vector<std::pair<int, int>> where;
    for (std::size_t r = 0; r < ramps.size(); ++r)
        for (std::size_t s = 0; s < ramps[r].colours.size(); ++s) {
            labs.push_back(oklab_of(ramps[r].colours[s]));
            where.push_back({int(r), int(s)});
        }
    for (std::size_t i = 0; i < labs.size(); ++i)
        for (std::size_t j = i + 1; j < labs.size(); ++j) {
            const double dl = labs[i][0] - labs[j][0], da = labs[i][1] - labs[j][1], db = labs[i][2] - labs[j][2];
            const double d = std::sqrt(dl * dl + da * da + db * db);
            if (d >= kRampMinDistance) continue;
            RampWarning w;
            w.kind = "collision";
            w.ramp = where[i].first;
            w.step = where[i].second;
            w.otherRamp = where[j].first;
            w.otherStep = where[j].second;
            w.value = round3(d);
            w.message = std::format("{} and {} are almost the same colour (distance {:.3f}, at least {:.2f} keeps them "
                                    "apart): move the hues "
                                    "apart or lower the step count.",
                                    label(w.ramp, w.step), label(w.otherRamp, w.otherStep), d, kRampMinDistance);
            out.push_back(std::move(w));
        }
    return out;
}

}  // namespace fa
