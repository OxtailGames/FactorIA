// Where a web export may run (export.web of factoria.json, docs/exporting/EXPORTING_WEB.md, "Where the game may run"): the
// host allowlist, the origins that may frame the page and the decision the player takes from them. Pure functions, so the
// player (which links the engine, not the tools) and the tests share one rule.
#pragma once

#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"

namespace fa {

// True when `host` (what the browser calls location.host: a name, or an address, with the port when it is not the scheme's
// default, e.g. "games.example.com", "localhost:8080", "[::1]:3000") is allowed by `allowed`.
//
// Each entry is an exact host ("example.com") or "*.example.com", which matches any subdomain at any depth ("a.example.com",
// "a.b.example.com") but not "example.com" itself, and never an IP address ("*.2.3.4" matches nothing). Rules:
//  - Case-insensitive (ASCII letters only; an internationalized name is compared as given, so write it the way the browser
//    reports it, in its punycode "xn--" form).
//  - A trailing dot ("example.com.") is ignored on the host and on the entry.
//  - An entry without a port allows that host on any port. An entry with a port ("games.example.com:8080") allows only
//    that port, compared as a number (a port with a leading zero or over 65535 matches nothing); location.host leaves out
//    a scheme's default port (80, 443), so write such an entry without it.
//  - IPv6 addresses are written in brackets, as browsers report them ("[::1]"); both sides are compared in their canonical
//    form, so "[0:0:0:0:0:0:0:1]" is "[::1]".
//  - An empty `allowed` allows every host (no list, no restriction). With a list, a `host` that is empty or holds any of
//    '@', '/', '\\', '?', '#', a space, a control byte or a byte over 0x7e is not a host and is allowed by nothing, so a
//    string such as "evil.com/@a.example.com" never passes for "a.example.com".
bool web_host_allowed(std::string_view host, std::span<const std::string> allowed);

// The canonical text of an IPv6 address given WITHOUT its brackets ("0:0:0:0:0:0:0:1" -> "::1", "::FFFF:1.2.3.4" ->
// "::ffff:102:304": lower case, no leading zeros, the longest run of zero groups, the first when tied, as "::"; the form a
// browser reports), or nullopt when `address` is not an IPv6 address (zone ids, more than one "::", groups over four digits).
std::optional<std::string> canonical_ipv6(std::string_view address);

// True when `origin` ("https://itch.io", "https://a.itch.zone:8443", as location.ancestorOrigins or a referrer's origin give
// it) is allowed by `allowed`, the origins of export.web.frameAncestors ("https://itch.io", "https://*.itch.zone"). The
// scheme must be equal; the host follows web_host_allowed's rules for one host entry; a port-less entry allows only the
// scheme's default port (what the frame-ancestors header does). "null" (a sandboxed frame) and anything that is not
// "<scheme>://<host>[:port]" is allowed by nothing.
bool web_origin_allowed(std::string_view origin, std::span<const std::string> allowed);

// True for "localhost", "*.localhost", "127.0.0.1" and "[::1]", with or without a port: the addresses of the developer's own
// computer.
bool web_host_is_loopback(std::string_view host);

// What the page can tell about where it runs, as the player reads it from the browser.
struct WebHostInputs {
    std::string host;     // location.host ("" for a page opened from a file)
    std::string origin;   // location.origin ("null" for a file)
    bool framed = false;  // window.top is not window.self
    // The origins of the frames above the page, the nearest first: location.ancestorOrigins where the browser has it
    // (Chromium, Safari), else the origin of document.referrer (Firefox: only the nearest frame). Empty = the browser
    // told nothing.
    std::vector<std::string> ancestors;
};

enum class WebHostRefusal {
    None,           // the game may start
    Host,           // not on an allowed host
    Framed,         // shown inside a page that frameAncestors does not list
    FramedUnknown,  // framed, and the browser did not say by whom
};

struct WebHostVerdict {
    WebHostRefusal refusal = WebHostRefusal::None;
    // For the log only (it names what was found, never what is allowed): "the host 'x.com' is not allowed".
    std::string reason;
    bool allow() const { return refusal == WebHostRefusal::None; }
};

// The decision: `allowedHosts` and `frameAncestors` are export.web's lists.
//  - Both empty: the check is off (the page runs anywhere, framed or not, as before).
//  - allowedHosts set: the host must be allowed (web_host_allowed), except a loopback host (web_host_is_loopback), so the
//    export can be tried on the developer's own computer without listing it.
//  - Framed (either list set): every ancestor must be the page's own origin or allowed by frameAncestors (web_origin_allowed);
//    with no frameAncestors only the own origin passes (the 'self' of the headers the export writes). When the browser
//    names no ancestor the page cannot tell who frames it, and it is refused (FramedUnknown): a frame with
//    referrerpolicy="no-referrer" in a browser without ancestorOrigins would otherwise bypass the list.
WebHostVerdict web_host_verdict(const WebHostInputs& in, std::span<const std::string> allowedHosts,
                                std::span<const std::string> frameAncestors);

// export.web as the player reads it from the factoria.json inside the pack (the file is not validated there: anything that is
// not a string is skipped).
struct WebAccessRules {
    std::vector<std::string> allowedHosts;
    std::vector<std::string> frameAncestors;
    std::string fallbackUrl;
    bool active() const { return !allowedHosts.empty() || !frameAncestors.empty(); }
};
WebAccessRules web_access_rules(const Json& projectRaw);

// export.web.xr of factoria.json: how the web player asks the browser for a headset (docs/XR.md, "In the browser").
struct WebXrRules {
    bool augmented = false;   // "mode": "ar", an immersive-ar session
    std::string buttonText;   // of the page's button; empty: "Enter VR" or "Enter AR"
    std::string buttonKey;    // the locale key that translates it
    std::string buttonColor = "#ffffff";
    std::string buttonBackground = "#000000c0";
    bool buttonCentre = false;      // "position": "center"
    float framebufferScale = 1.0f;  // 0.25 to 2
    float foveation = -1.0f;        // 0 to 1; negative: the browser's own
};
// Never fails: what is absent or of the wrong type keeps its default, numbers are clamped. `factoria validate` and the
// export say what is wrong with it.
WebXrRules web_xr_rules(const Json& projectRaw);

// True when the player may send the page to `url` (location.replace) or link it: "https://..." or, for the developer's own
// computer, "http://" + a loopback host; no space, control byte, byte over 0x7e, backslash, quote or angle bracket. Anything
// else is ignored, so a pack that was edited cannot make the page run a "javascript:" address.
bool web_fallback_url_usable(std::string_view url);

}  // namespace fa
