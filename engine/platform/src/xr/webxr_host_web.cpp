// The web player's page (fa/platform/webxr.h): platforms/web/webxr.js, which player/CMakeLists.txt puts into the module's
// script, reached from C++. A player without the headset feature (the playable profile) has none of this.
#include "fa/platform/webxr.h"

#include <emscripten/em_js.h>
#include <emscripten/emscripten.h>

#include <cstdlib>

#include "fa/core/features.h"

#if defined(FA_WEB_XR)

static_assert(static_cast<int>(fa::Feature::XR) == 17, "FA_WEB_XR (webxr.h) names the bit of Feature::XR");

// clang-format off
EM_JS_DEPS(fa_webxr_deps, "$GL,$stringToNewUTF8,$UTF8ToString");

// The one glue object of the page, made the first time it is asked for; false without webxr.js.
EM_JS(int, fa_webxr_make, (), {
    if (Module['faXr']) return 1;
    if (typeof faWebXr !== 'function') return 0;
    Module['faXr'] = faWebXr({
        'nav': navigator,
        'win': window,
        'doc': document,
        'canvas': () => Module['canvas'],
        'gl': () => (GL.currentContext ? GL.currentContext.GLctx : null),
        'addFramebuffer': (framebuffer) => {
            const id = GL.getNewId(GL.framebuffers);
            framebuffer.name = id;
            GL.framebuffers[id] = framebuffer;
            return id;
        },
        'removeFramebuffer': (id) => { GL.framebuffers[id] = null; },
        'frame': (release) => { Module['_fa_web_xr_frame'](release); }
    });
    return 1;
});
EM_JS(void, fa_webxr_prepare, (int xrContext), {
    if (Module['faXr']) Module['faXr']['prepare'](xrContext !== 0);
});
EM_JS(void, fa_webxr_request, (const char* json), { Module['faXr']['request'](UTF8ToString(json)); });
EM_JS(void, fa_webxr_end, (), { Module['faXr']['end'](); });
EM_JS(char*, fa_webxr_status, (), { return stringToNewUTF8(Module['faXr']['status']()); });
EM_JS(int, fa_webxr_frame, (double* out, int capacity), {
    return Module['faXr']['frame'](HEAPF64.subarray(out >> 3, (out >> 3) + capacity));
});
EM_JS(char*, fa_webxr_room, (), { return stringToNewUTF8(Module['faXr']['room']()); });
EM_JS(char*, fa_webxr_anchors, (const char* asks), {
    return stringToNewUTF8(Module['faXr']['anchors'](UTF8ToString(asks)));
});
EM_JS(int, fa_webxr_depth, (float* out, int capacity), {
    return Module['faXr']['depth'](HEAPF32.subarray(out >> 2, (out >> 2) + capacity));
});
EM_JS(int, fa_webxr_light, (double* out, int capacity), {
    return Module['faXr']['light'](HEAPF64.subarray(out >> 3, (out >> 3) + capacity));
});
EM_JS(void, fa_webxr_haptic, (int hand, double amplitude, double ms), {
    Module['faXr']['haptic'](hand, amplitude, ms);
});
EM_JS(void, fa_webxr_relabel, (const char* text), { Module['faXr']['relabel'](UTF8ToString(text)); });
// clang-format on

namespace fa::xr::web {

namespace {
class BrowserPage final : public Page {
public:
    void request(const std::string& json) override { fa_webxr_request(json.c_str()); }
    void end() override { fa_webxr_end(); }
    std::string status() override {
        char* text = fa_webxr_status();
        std::string out = text ? text : "";
        std::free(text);
        return out;
    }
    std::string room() override {
        char* text = fa_webxr_room();
        std::string out = text ? text : "";
        std::free(text);
        return out;
    }
    std::string anchors(const std::string& asks) override {
        char* text = fa_webxr_anchors(asks.c_str());
        std::string out = text ? text : "";
        std::free(text);
        return out;
    }
    std::size_t frame(double* out, std::size_t capacity) override {
        const int written = fa_webxr_frame(out, static_cast<int>(capacity));
        return written > 0 ? static_cast<std::size_t>(written) : 0;
    }
    std::size_t depth(float* out, std::size_t capacity) override {
        const int written = fa_webxr_depth(out, static_cast<int>(capacity));
        return written > 0 ? static_cast<std::size_t>(written) : 0;
    }
    std::size_t light(double* out, std::size_t capacity) override {
        const int written = fa_webxr_light(out, static_cast<int>(capacity));
        return written > 0 ? static_cast<std::size_t>(written) : 0;
    }
    void haptic(int hand, double amplitude, double milliseconds) override {
        fa_webxr_haptic(hand, amplitude, milliseconds);
    }
    void relabel(const std::string& buttonText) override { fa_webxr_relabel(buttonText.c_str()); }
};
}  // namespace

std::shared_ptr<Page> browser_page() {
    static const std::shared_ptr<Page> only = fa_webxr_make() ? std::make_shared<BrowserPage>() : nullptr;
    return only;
}

void prepare_browser(bool xrContext) {
    if (browser_page()) fa_webxr_prepare(xrContext ? 1 : 0);
}

}  // namespace fa::xr::web

#else

namespace fa::xr::web {
std::shared_ptr<Page> browser_page() { return nullptr; }
void prepare_browser(bool) {}
}  // namespace fa::xr::web

#endif
