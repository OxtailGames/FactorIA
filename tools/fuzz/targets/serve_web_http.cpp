// `project.serve_web`'s request head (fa/tooling/serve_web.h, serve_web_detail): the request line and headers parsed from any
// bytes, the cookie lookup, the Host check, and the access decision that says who may read what. Nothing here opens a socket.
//
// Properties: nothing that does not contain the token (in its path or its cookie) is ever served or redirected; a Serve
// decision names a path that starts with '/' and, below the token, the path is the rest after it; a redirect's Location starts
// with '/' and has no control character or space; without lan a Host that is not this computer's own is Forbidden; a head over
// kMaxHeadBytes is 431. What is served goes through safe_relative_path too (it must not crash on it).
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

#include "fa/tooling/serve_web.h"
#include "fuzz_support.h"

using namespace fa::serve_web_detail;

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size < 3) return 0;
    static const std::string token = "0123456789abcdef0123456789abcdef";
    // The first byte says whether the server is on the LAN, the next two are the port; the rest is the head.
    const bool lan = (data[0] & 1) != 0;
    const int port = static_cast<int>((data[1] << 8) | data[2]);
    const std::string_view text = fa::fuzz::as_text(data + 3, size - 3);
    RequestHead head;
    const int status = parse_request_head(text, head);
    if (text.size() > kMaxHeadBytes && status != 431) fa::fuzz::fail("a head over the limit is not 431");
    if (status == 0) {
        if (head.target.empty() || head.target[0] != '/' || head.path.empty() || head.path[0] != '/')
            fa::fuzz::fail("a parsed request has no target or path that starts with '/'");
        const AccessDecision d = decide_access(head, token, port, lan);
        const bool hasToken = text.find(token) != std::string_view::npos;
        if ((d.access == Access::Serve || d.access == Access::SetCookie) && !hasToken)
            fa::fuzz::fail("a request without the token was let in");
        if (!lan && head.hasHost && !host_is_loopback(head.host, port) && d.access != Access::Forbidden)
            fa::fuzz::fail("a Host that is not this computer's own was not refused without lan");
        if (d.access == Access::Serve) {
            if (d.servePath.empty() || d.servePath[0] != '/') fa::fuzz::fail("a path to serve does not start with '/'");
            (void)safe_relative_path(d.servePath.substr(1));
        }
        if (d.access == Access::SetCookie) {
            if (d.location.empty() || d.location[0] != '/') fa::fuzz::fail("a redirect that does not start with '/'");
            for (char c : d.location)
                if (static_cast<unsigned char>(c) <= 0x20 || static_cast<unsigned char>(c) >= 0x7f)
                    fa::fuzz::fail("a redirect with a space or a control character");
        }
    }
    (void)cookie_value(text, "fa_serve_4000");
    return 0;
}
