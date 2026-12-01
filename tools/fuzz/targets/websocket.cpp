// The WebSocket codec (fa/platform/websocket_codec.h): the bytes a peer sends. Session::feed in both roles, in chunks that
// the input chooses (frames arrive in pieces), and the handshake text parsers (parse_url, find_head_end,
// parse_client_request, check_server_response).
//
// Input: byte 0 = flags (bit 0: the session is a server, bit 1: a 96-byte message limit instead of the default), byte 1 =
// the chunk size seed, the rest is the stream. The rest is also read as handshake text. Property: the events do not depend
// on how the stream was cut (the header of Session::feed promises "any chunks, even a byte at a time").
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/platform/websocket_codec.h"
#include "fuzz_support.h"

namespace {

using fa::ws::Event;

std::vector<Event> run(fa::ws::Role role, std::size_t limit, std::string_view stream, unsigned chunkSeed, bool whole,
                       std::string& output) {
    fa::ws::SessionOptions options;
    options.role = role;
    options.maxMessageBytes = limit;
    std::uint32_t key = 0x01020304u;
    options.maskKey = [&key] { return key += 0x9e3779b9u; };
    fa::ws::Session session(options);
    std::vector<Event> events;
    std::size_t at = 0;
    std::uint32_t lcg = chunkSeed * 2654435761u + 1;
    while (at < stream.size()) {
        std::size_t n = stream.size() - at;
        if (!whole) {
            lcg = lcg * 1664525u + 1013904223u;
            n = std::min<std::size_t>(n, 1 + ((lcg >> 16) % 24));
        }
        session.feed(stream.data() + at, n, events);
        at += n;
    }
    // Whatever the peer provoked (pongs, a close answer), and what this side may still send.
    output = session.take_output();
    (void)session.send_text("hello");
    (void)session.send_binary("abc", 3);
    (void)session.send_ping("p");
    (void)session.close(1000, "bye");
    output += session.take_output();
    (void)session.done();
    return events;
}

bool same(const std::vector<Event>& a, const std::vector<Event>& b) {
    if (a.size() != b.size()) return false;
    for (std::size_t i = 0; i < a.size(); ++i) {
        if (a[i].type != b[i].type || a[i].data != b[i].data || a[i].code != b[i].code || a[i].reason != b[i].reason ||
            a[i].error != b[i].error)
            return false;
    }
    return true;
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const std::string_view all = fa::fuzz::as_text(data, size);

    // The handshake parsers read the whole input as text.
    (void)fa::ws::parse_url(all);
    const std::size_t headEnd = fa::ws::find_head_end(all);
    if (headEnd != std::string_view::npos && headEnd > all.size()) fa::fuzz::fail("find_head_end points past the end");
    if (auto request = fa::ws::parse_client_request(all)) {
        const std::string answer = fa::ws::build_server_response(*request, "");
        if (answer.empty()) fa::fuzz::fail("build_server_response of a parsed request is empty");
        (void)request->header("host");
    }
    (void)fa::ws::check_server_response(all, "dGhlIHNhbXBsZSBub25jZQ==", {"chat", "v2"});

    if (size < 2) return 0;
    const std::uint8_t flags = data[0];
    const unsigned chunkSeed = data[1];
    const std::string_view stream = all.substr(2);
    const fa::ws::Role role = (flags & 1) ? fa::ws::Role::Server : fa::ws::Role::Client;
    const std::size_t limit = (flags & 2) ? 96 : fa::ws::kDefaultMaxMessageBytes;

    std::string outWhole, outChunked;
    const auto whole = run(role, limit, stream, chunkSeed, true, outWhole);
    const auto chunked = run(role, limit, stream, chunkSeed, false, outChunked);
    if (!same(whole, chunked)) fa::fuzz::fail("the events of a stream depend on how it was cut into chunks");
    if (outWhole != outChunked)
        fa::fuzz::fail("the bytes a session answers depend on how the stream was cut into chunks");
    return 0;
}
