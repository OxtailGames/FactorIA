#include "xr_passthrough.h"

#include <algorithm>

#include "fa/core/log.h"

namespace fa::xr {

using namespace openxr;

void add_passthrough_extensions(std::vector<std::string>& extensions) {
    extensions.emplace_back(XR_FB_PASSTHROUGH_EXTENSION_NAME);
}

namespace {

// The extension says that the runtime knows how, not that this headset has cameras to show: the system does.
bool has_cameras(const Runtime& rt, XrSystemId system) {
    if (std::find(rt.enabled.begin(), rt.enabled.end(), XR_FB_PASSTHROUGH_EXTENSION_NAME) == rt.enabled.end())
        return false;
    XrSystemPassthroughPropertiesFB cameras{XR_TYPE_SYSTEM_PASSTHROUGH_PROPERTIES_FB, nullptr, 0};
    XrSystemProperties properties{};
    properties.type = XR_TYPE_SYSTEM_PROPERTIES;
    properties.next = &cameras;
    const XrResult r = rt.api.xrGetSystemProperties(rt.instance, system, &properties);
    if (!succeeded(r)) FA_WARN("xr", "{}", rt.failure("xrGetSystemProperties", r).message);
    return succeeded(r) && cameras.supportsPassthrough != 0;
}

}  // namespace

void SessionPassthrough::create(const Runtime& rt, XrSystemId system, Info& info) {
    const auto mode = [&](const char* name) {
        return std::find(info.blendModes.begin(), info.blendModes.end(), name) != info.blendModes.end();
    };
    method_ = Method::None;
    info.passthrough.clear();
    if (mode("alphaBlend")) {
        method_ = Method::AlphaBlend;
        info.passthrough = "alphaBlend";
    } else if (has_cameras(rt, system)) {
        method_ = Method::Layer;
        info.passthrough = "layer";
    } else if (mode("additive") && !mode("opaque")) {
        // Clear glasses. A runtime that also has an opaque mode draws on a display the room does not come through.
        method_ = Method::Additive;
        info.passthrough = "additive";
    }
}

XrEnvironmentBlendMode SessionPassthrough::blend(XrEnvironmentBlendMode opaque, bool on) const {
    if (on && method_ == Method::AlphaBlend) return XR_ENVIRONMENT_BLEND_MODE_ALPHA_BLEND;
    if (on && method_ == Method::Additive) return XR_ENVIRONMENT_BLEND_MODE_ADDITIVE;
    return opaque;
}

bool SessionPassthrough::start(Runtime& rt, XrSession session, Info& info) {
    const auto create = reinterpret_cast<PFN_xrCreatePassthroughFB>(rt.lookup("xrCreatePassthroughFB"));
    const auto createLayer = reinterpret_cast<PFN_xrCreatePassthroughLayerFB>(rt.lookup("xrCreatePassthroughLayerFB"));
    const auto run = reinterpret_cast<PFN_xrPassthroughStartFB>(rt.lookup("xrPassthroughStartFB"));
    const auto resume = reinterpret_cast<PFN_xrPassthroughLayerResumeFB>(rt.lookup("xrPassthroughLayerResumeFB"));
    XrResult r = XR_ERROR_FUNCTION_UNSUPPORTED;
    if (create && createLayer && run && resume) {
        r = XR_SUCCESS;
        if (passthrough_ == XrPassthroughFB{}) {
            XrPassthroughCreateInfoFB what{};
            what.type = XR_TYPE_PASSTHROUGH_CREATE_INFO_FB;
            r = create(session, &what, &passthrough_);
            if (!succeeded(r)) passthrough_ = XrPassthroughFB{};
        }
        if (succeeded(r) && layer_ == XrPassthroughLayerFB{}) {
            XrPassthroughLayerCreateInfoFB what{};
            what.type = XR_TYPE_PASSTHROUGH_LAYER_CREATE_INFO_FB;
            what.passthrough = passthrough_;
            what.purpose = XR_PASSTHROUGH_LAYER_PURPOSE_RECONSTRUCTION_FB;
            r = createLayer(session, &what, &layer_);
            if (!succeeded(r)) layer_ = XrPassthroughLayerFB{};
        }
        if (succeeded(r)) r = run(passthrough_);
        if (succeeded(r)) r = resume(layer_);
    }
    if (succeeded(r)) return true;
    const Error why = rt.failure("XR_FB_passthrough", r);
    FA_WARN("xr", "the headset does not show the real world: {}", why.message);
    method_ = Method::None;
    info.passthrough.clear();
    return false;
}

const XrCompositionLayerBaseHeader* SessionPassthrough::layer(Runtime& rt, XrSession session, bool on, Info& info) {
    if (method_ != Method::Layer) return nullptr;
    if (!on) {
        if (running_) {
            if (const auto pause = reinterpret_cast<PFN_xrPassthroughPauseFB>(rt.lookup("xrPassthroughPauseFB")))
                (void)pause(passthrough_);  // the cameras rest; a failure costs battery only
            running_ = false;
        }
        return nullptr;
    }
    if (!running_) running_ = start(rt, session, info);
    if (!running_) return nullptr;
    composition_ = {};
    composition_.type = XR_TYPE_COMPOSITION_LAYER_PASSTHROUGH_FB;
    composition_.flags = XR_COMPOSITION_LAYER_BLEND_TEXTURE_SOURCE_ALPHA_BIT;
    composition_.layerHandle = layer_;
    return reinterpret_cast<const XrCompositionLayerBaseHeader*>(&composition_);
}

void SessionPassthrough::destroy(Runtime& rt) {
    if (layer_ != XrPassthroughLayerFB{}) {
        if (const auto f = reinterpret_cast<PFN_xrDestroyPassthroughLayerFB>(rt.lookup("xrDestroyPassthroughLayerFB")))
            (void)f(layer_);
    }
    if (passthrough_ != XrPassthroughFB{}) {
        if (const auto f = reinterpret_cast<PFN_xrDestroyPassthroughFB>(rt.lookup("xrDestroyPassthroughFB")))
            (void)f(passthrough_);
    }
    layer_ = XrPassthroughLayerFB{};
    passthrough_ = XrPassthroughFB{};
    running_ = false;
    method_ = Method::None;
}

}  // namespace fa::xr
