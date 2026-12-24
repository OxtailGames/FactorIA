// xr.info: the OpenXR runtime of this machine and the headset behind it (fa::xr::probe, fa/platform/xr.h;
// docs/XR.md). It takes no manifest path: that would let a caller load any library.
#include <cmath>

#include "engine_impl.h"
#include "fa/platform/xr.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double rounded(float value) { return std::round(static_cast<double>(value) * 1000.0) / 1000.0; }

Json info_json(const xr::Info& info) {
    Json out = Json::object({{"installed", info.installed},
                             {"headset", info.headset},
                             {"state", std::string(xr::to_string(info.state))},
                             {"tested", "only with the simulated runtime"}});
    if (!info.source.empty()) out["source"] = info.source;
    if (!info.manifest.empty()) out["manifest"] = info.manifest;
    if (!info.library.empty()) out["library"] = info.library;
    if (!info.runtimeName.empty()) out["runtime"] = Json::object({{"name", info.runtimeName}});
    if (!info.runtimeVersion.empty()) {
        out["runtime"]["version"] = info.runtimeVersion;
        out["apiVersion"] = info.apiVersion;
        out["extensions"] = info.extensions;
    }
    if (info.headset)
        out["system"] = Json::object({{"name", info.system},
                                      {"vendorId", info.vendorId},
                                      {"orientationTracking", info.orientationTracking},
                                      {"positionTracking", info.positionTracking}});
    if (info.eyeCount > 0) {
        out["views"] = Json::object({{"count", info.eyeCount},
                                     {"width", info.eyeWidth},
                                     {"height", info.eyeHeight},
                                     {"maxWidth", info.maxEyeWidth},
                                     {"maxHeight", info.maxEyeHeight}});
        out["blendMode"] = info.blendMode;
        out["blendModes"] = info.blendModes;
    }
    if (info.spacesKnown) out["spaces"] = info.referenceSpaces;
    if (!info.originSpace.empty()) {
        out["originSpace"] = info.originSpace;
        out["floorOrigin"] = info.floorOrigin;
    }
    if (info.stageBounds)
        out["bounds"] =
            Json::object({{"width", rounded(info.stageBounds->width)}, {"depth", rounded(info.stageBounds->depth)}});
    if (info.problem) out["problem"] = Json::object({{"message", info.problem->message}, {"hint", info.problem->hint}});
    return out;
}

}  // namespace

void register_xr_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"xr.info",
         "Whether a headset runtime (OpenXR) is installed on this machine, and what it and the headset offer.",
         "Returns {installed, headset, state, tested, source, manifest, library, runtime: {name, version}, "
         "apiVersion, extensions, system: {name, vendorId, orientationTracking, positionTracking}, views: {count, "
         "width, height, maxWidth, maxHeight}, blendMode, blendModes, spaces, originSpace, floorOrigin, bounds: "
         "{width, depth}, problem: {message, hint}}; a member is absent when it is not known. `installed` false: no "
         "runtime, nothing else to read. `problem` says why a runtime that is installed cannot be used. `spaces` and "
         "`bounds` (the play area, metres) need a session, which is only made here when the runtime has headless "
         "sessions. Example: xr.info {}" FA_COMMAND_DETAILS
         "It opens the runtime, asks and closes it again (some runtimes start their own software when opened); while a "
         "session is running it answers from that session. Discovery reads XR_RUNTIME_JSON, else the Windows registry, "
         "the Linux XDG folders or Android's system folders; macOS has none. The engine draws nothing to a headset "
         "yet, and has been tried only with the simulated runtime of its tests. See docs/XR.md.",
         parse_schema(R"({"type":"object","properties":{}})"), true, "xr"},
        [](const Json& a) {
            if (a.is_object() && !a.empty())
                throw CommandError("invalid_argument", "xr.info: takes no arguments, got '" + a.begin().key() + "'.",
                                   "Call xr.info {}.");
            return info_json(xr::probe());
        });
}

}  // namespace fa
