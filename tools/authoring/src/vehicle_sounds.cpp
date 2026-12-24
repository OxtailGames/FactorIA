// vehicle_sounds.h: patches of the sfx synthesizer, rendered a little long and crossfaded into seamless loops.
#include "vehicle_sounds.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/audio/sfx.h"
#include "fa/core/command.h"

namespace fa::authoring {

namespace {

constexpr int kRate = 22050;

Json envelope(double release = 0.001) {
    return {{"attack", 0.0}, {"decay", 0.0}, {"sustain", 1.0}, {"release", release}};
}

Json patch_of(double length, Json layers, double lufs) {
    return {{"format", "factoria.sfx/1"},
            {"sampleRate", kRate},
            {"length", length},
            {"fadeOut", 0.0},
            {"master", {{"normalize", {{"mode", "lufs"}, {"target", lufs}}}}},
            {"layers", std::move(layers)}};
}

Json noise_layer(const char* color, const char* mode, double cutoff, double gain) {
    return {{"gain", gain},
            {"oscillators", {{{"wave", "noise"}, {"color", color}}}},
            {"filter", {{"mode", mode}, {"cutoff", cutoff}}},
            {"amp", envelope()}};
}

Json tone_layer(const char* wave, double freq, double gain, double cutoff) {
    return {{"gain", gain},
            {"oscillators", {{{"wave", wave}}}},
            {"pitch", {{"freq", freq}}},
            {"filter", {{"mode", "lowpass"}, {"cutoff", cutoff}}},
            {"amp", envelope()}};
}

// A piston engine at `rpm`: the firing frequency and its harmonics, half of it for the uneven beat, and breath.
VehicleSound engine(const std::string& preset, const char* which, float rpm, int cylinders) {
    const double fire = std::max(double(rpm) / 60.0 * cylinders / 2.0, 20.0);
    const double beat = fire / 2.0;
    const double length = std::max(1.0, std::round(1.2 * beat)) / beat;  // whole beats
    const double bright = std::clamp(fire * 9.0, 350.0, 3500.0);
    Json breath = noise_layer("pink", "lowpass", std::clamp(fire * 8.0, 500.0, 2500.0), 0.35);
    breath["tremolo"] = {{"rate", std::clamp(fire, 0.1, 100.0)}, {"depth", 0.7}};
    Json layers = {tone_layer("saw", fire, 0.55, bright), tone_layer("square", beat, 0.2, bright * 0.5),
                   tone_layer("sine", fire, 0.6, 4000.0), tone_layer("triangle", fire * 2.0, 0.25, bright),
                   std::move(breath)};
    // The speed is in the name: a car tuned to rev higher gets a loop of its own.
    return {std::format("assets/audio/vehicles/{}_engine_{}_{}.wav", preset, which, std::lround(rpm)),
            "engineLoops",
            rpm,
            patch_of(length, std::move(layers), -19.0),
            0.15f,
            false};
}

VehicleSound shared(const char* name, const char* field, Json patch, float overlap, bool noise) {
    return {std::format("assets/audio/vehicles/{}.wav", name), field, 0.0f, std::move(patch), overlap, noise};
}

}  // namespace

std::vector<VehicleSound> vehicle_sounds(const std::string& preset, float maxRpm) {
    const int cylinders = preset == "kart"                                                    ? 1
                          : preset == "motorbike"                                             ? 2
                          : preset == "lorry" || preset == "sportsCar" || preset == "offRoad" ? 6
                                                                                              : 4;
    const float top = std::clamp(std::isfinite(maxRpm) ? maxRpm : 6000.0f, 1500.0f, 16000.0f);
    std::vector<VehicleSound> out;
    out.push_back(engine(preset, "low", std::round(top * 0.22f), cylinders));
    out.push_back(engine(preset, "high", std::round(top * 0.62f), cylinders));

    // Tyres sliding on a hard road: two close whistles that beat, over hiss.
    Json squeal = {tone_layer("triangle", 920.0, 0.5, 3000.0), tone_layer("saw", 1180.0, 0.18, 2500.0),
                   noise_layer("white", "bandpass", 1100.0, 0.5)};
    squeal[0]["tremolo"] = {{"rate", 23.0}, {"depth", 0.35}};
    out.push_back(shared("tyre_squeal", "squealSound", patch_of(0.9, std::move(squeal), -20.0), 0.2f, true));

    Json stones = noise_layer("white", "bandpass", 2200.0, 0.5);
    stones["tremolo"] = {{"rate", 31.0}, {"depth", 0.9}};
    Json gravel = {noise_layer("brown", "lowpass", 700.0, 1.0), std::move(stones)};
    out.push_back(shared("gravel", "gravelSound", patch_of(1.6, std::move(gravel), -21.0), 0.3f, true));

    Json wind = {noise_layer("pink", "lowpass", 900.0, 1.0), noise_layer("pink", "bandpass", 450.0, 0.6)};
    out.push_back(shared("wind", "windSound", patch_of(2.0, std::move(wind), -22.0), 0.4f, true));

    Json click = noise_layer("white", "bandpass", 1800.0, 0.6);
    click["amp"] = {{"attack", 0.001}, {"decay", 0.03}, {"sustain", 0.0}, {"release", 0.02}};
    Json clunk = tone_layer("square", 120.0, 0.6, 900.0);
    clunk["amp"] = {{"attack", 0.001}, {"decay", 0.07}, {"sustain", 0.0}, {"release", 0.02}};
    out.push_back(
        shared("gear", "gearSound", patch_of(0.14, {std::move(click), std::move(clunk)}, -20.0), 0.0f, false));

    Json thud = tone_layer("sine", 90.0, 1.0, 500.0);
    thud["pitch"] = {{"freq", 90.0}, {"sweep", {{"semitones", -18.0}}}};
    thud["amp"] = {{"attack", 0.002}, {"decay", 0.22}, {"sustain", 0.0}, {"release", 0.05}};
    Json crunch = noise_layer("brown", "lowpass", 1200.0, 0.8);
    crunch["amp"] = {{"attack", 0.002}, {"decay", 0.16}, {"sustain", 0.0}, {"release", 0.05}};
    out.push_back(
        shared("impact", "impactSound", patch_of(0.35, {std::move(thud), std::move(crunch)}, -16.0), 0.0f, false));
    return out;
}

std::vector<std::uint8_t> render_vehicle_sound(const VehicleSound& sound) {
    Json json = sound.patch;
    const double length = json.value("length", 1.0);
    json["length"] = length + double(sound.overlap);
    auto patch = parse_sfx(json, sound.path);
    if (!patch) throw CommandError("failed", patch.error().message, patch.error().hint);
    auto audio = render_sfx(*patch);
    if (!audio) throw CommandError("failed", audio.error().message, audio.error().hint);
    std::vector<float>& s = audio->samples;
    const std::size_t kept = std::min(s.size(), std::size_t(std::lround(length * audio->sampleRate)));
    const std::size_t over = std::min(s.size() - kept, kept);
    // The head fades in while what came after the end fades out, so the last sample runs on into the first.
    for (std::size_t i = 0; i < over; ++i) {
        float in = float(i) / float(over), outward = 1.0f - in;
        if (sound.noise) in = std::sqrt(in), outward = std::sqrt(outward);
        s[i] = std::clamp(s[i] * in + s[kept + i] * outward, -1.0f, 1.0f);
    }
    s.resize(kept);
    return sfx_wav_bytes(*audio);
}

}  // namespace fa::authoring
