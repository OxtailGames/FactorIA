// The request head of the MCP HTTP endpoint (fa/mcp/http_head.h): the request line and headers parsed from any bytes, the
// strict Content-Length, the token compare and the guard against web pages (Origin, Host). Nothing here opens a socket.
//
// Properties: a parsed head has a method, a target that starts with '/' and lower-case header names; a request with an Origin
// header is always refused; one that passes with a Host names this endpoint's own address and port; the token compare is true
// for equal strings only; a Content-Length that parses is made of digits only.
#include <cctype>
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

#include "fa/core/strings.h"
#include "fa/mcp/http_head.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size < 2) return 0;
    // The first two bytes pick the port, so the Host check sees ports that match and ports that do not; the rest is the head.
    const std::uint16_t port = static_cast<std::uint16_t>((data[0] << 8) | data[1]);
    const std::string_view text = fa::fuzz::as_text(data + 2, size - 2);
    auto head = fa::parse_mcp_request_head(text);
    if (head) {
        if (head->method.empty() || head->target.empty() || head->target[0] != '/')
            fa::fuzz::fail("a parsed head has no method or a target that does not start with '/'");
        for (const auto& [name, value] : head->headers) {
            if (name != fa::to_lower(name)) fa::fuzz::fail("a header name is not lower-case");
            (void)value;
        }
        const auto refusal = fa::mcp_refuse_web_page(*head, port);
        if (head->has("origin") && !refusal) fa::fuzz::fail("a request with an Origin header passed");
        if (refusal && refusal->status != 403) fa::fuzz::fail("a refusal that is not 403");
        if (!refusal && head->has("host")) {
            const std::string host = fa::to_lower(head->header("host")), p = ":" + std::to_string(port);
            if (host != "127.0.0.1" + p && host != "localhost" + p && host != "[::1]" + p)
                fa::fuzz::fail("a Host that is not the endpoint's own address passed");
        }
        (void)fa::parse_mcp_content_length(head->header("content-length"));
        const std::string path = "/mcp/0123456789abcdef0123456789abcdef";
        if (fa::mcp_target_matches(head->target, path) != (head->target == path))
            fa::fuzz::fail("the token compare differs from equality");
    }
    if (const auto length = fa::parse_mcp_content_length(text)) {
        if (text.empty() || text.find_first_not_of("0123456789") != std::string_view::npos)
            fa::fuzz::fail("a Content-Length that is not digits parsed");
        (void)length;
    }
    return 0;
}
