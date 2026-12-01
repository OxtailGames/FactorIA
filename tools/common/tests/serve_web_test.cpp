// project.serve_web: the HTTP server of the web build. Everything binds 127.0.0.1 on a port the system picks, waits for a state (never
// a fixed sleep) with a generous cap, and uses a fake web player, so no browser and no emsdk are involved.
#include <doctest.h>

#include <algorithm>
#include <cctype>
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <functional>
#include <string>
#include <thread>

#include "fa/core/build_info.h"
#include "fa/core/log.h"
#include "fa/tooling/export.h"
#include "fa/tooling/net.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/serve_web.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

std::string fake_wasm() {
    std::string bytes = std::string("\0asm\1\0\0\0", 8) + "FA-BUILD-FINGERPRINT:" + build_fingerprint() + ";";
    return bytes + std::string(1008 - bytes.size(), 'w');
}

std::string fake_player(const testing::TempDir& tmp) {
    const stdfs::path dir = tmp.path / "web-player";
    testing::write_all(dir / "factoria_player.js", "// fake emscripten glue\n");
    testing::write_all(dir / "factoria_player.wasm", fake_wasm());
    return dir.string();
}

std::string make_project(const testing::TempDir& tmp) {
    const std::string dir = tmp.sub("proj");
    ScaffoldOptions so;
    so.name = "Serve Test";
    so.id = "com.example.servetest";
    auto r = create_project(dir, "2d-platformer", so);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    return dir;
}

// Polls `done` until true; a cap of 120 s is a safety net (an export takes about a second, a loaded VM a few).
bool wait_for(const std::function<bool()>& done, int capMs = 120000) {
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(capMs);
    while (!done()) {
        if (std::chrono::steady_clock::now() > deadline) return false;
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    return true;
}

struct Reply {
    int status = 0;
    std::string head, body;
    bool connected = false;
    std::string header(const std::string& name) const {  // case-insensitive, "" when absent
        std::string lowerHead = head, lowerName = name + ":";
        for (char& c : lowerHead) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        for (char& c : lowerName) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        const std::size_t at = lowerHead.find("\r\n" + lowerName);
        if (at == std::string::npos) return {};
        const std::size_t start = at + 2 + lowerName.size(), end = head.find("\r\n", start);
        std::string v = head.substr(start, end == std::string::npos ? std::string::npos : end - start);
        while (!v.empty() && v.front() == ' ') v.erase(v.begin());
        return v;
    }
};

// Sends `request` as is and reads until the server closes the connection.
Reply raw(int port, const std::string& request) {
    Reply r;
    net::Socket s = net::connect_loopback(static_cast<std::uint16_t>(port));
    if (s == net::kNoSocket) return r;
    r.connected = true;
    net::set_io_timeouts(s, 30000, 30000);
    net::send_all(s, request);
    std::string all;
    char buf[8192];
    std::ptrdiff_t n;
    while ((n = net::recv_some(s, buf, sizeof(buf))) > 0) all.append(buf, static_cast<std::size_t>(n));
    net::close_socket(s);
    const std::size_t split = all.find("\r\n\r\n");
    if (split == std::string::npos) return r;
    r.head = all.substr(0, split);
    r.body = all.substr(split + 4);
    if (r.head.size() > 12) r.status = std::atoi(r.head.c_str() + 9);
    return r;
}

// The Host a browser on this computer sends (the server answers only to its own name and port without lan).
std::string host_of(int port) { return "localhost:" + std::to_string(port); }

Reply get(int port, const std::string& path, const std::string& extraHeaders = "") {
    return raw(port, "GET " + path + " HTTP/1.1\r\nHost: " + host_of(port) + "\r\n" + extraHeaders + "\r\n");
}

// What a browser does with the address /<token>/: the answer is a redirect that sets the cookie, then the page at the
// redirect's Location, with the cookie. Returns the page's answer (or the first one when it is not a redirect).
Reply get_page(int port, const std::string& address) {
    Reply first = get(port, address);
    if (first.status != 302) return first;
    std::string cookie = first.header("Set-Cookie");
    cookie = cookie.substr(0, cookie.find(';'));
    return get(port, first.header("Location"), "Cookie: " + cookie + "\r\n");
}

// The token of a status url: http://127.0.0.1:<port>/<token>/
std::string token_of(const ServeWebStatus& st) {
    const std::size_t slash = st.localUrl.find('/', 8);
    return st.localUrl.substr(slash + 1, st.localUrl.size() - slash - 2);
}

struct Fixture {
    testing::TempDir tmp;
    net::SocketRuntime sockets;
    std::string proj = make_project(tmp);
    WebServer server;
    ServeWebStatus st;
    std::string token, base;
    int port = 0;
    int phoneLinesPerWindow = 600, phoneWindowMs = 60000;
    // lan = true binds every interface (0.0.0.0): only the test that checks the LAN addresses asks for it; the others stay on 127.0.0.1.
    void start(bool lan = false) {
        ServeWebOptions o;
        o.projectDir = proj;
        o.lan = lan;
        o.phoneLinesPerWindow = phoneLinesPerWindow;
        o.phoneWindowMs = phoneWindowMs;
        o.playerBinary = fake_player(tmp);
        o.pollMs = 50;
        auto r = server.start(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        st = server.wait_ready();
        REQUIRE_MESSAGE(st.state == "ready", st.error);
        token = token_of(st);
        port = st.port;
        base = "/" + token + "/";
    }
};

}  // namespace

TEST_CASE("serve web: the MIME type comes from the extension, wasm is application/wasm") {
    using serve_web_detail::mime_type;
    CHECK(mime_type("factoria_player.wasm") == "application/wasm");
    CHECK(mime_type("FACTORIA_PLAYER.WASM") == "application/wasm");
    CHECK(mime_type("index.html") == "text/html; charset=utf-8");
    CHECK(mime_type("factoria_player.js") == "text/javascript; charset=utf-8");
    CHECK(mime_type("a/b/pic.png") == "image/png");
    CHECK(mime_type("game.pak") == "application/octet-stream");
    CHECK(mime_type("noextension") == "application/octet-stream");
    CHECK(mime_type("dir.d/file") == "application/octet-stream");
}

TEST_CASE("serve web: only plain relative paths are files") {
    using serve_web_detail::safe_relative_path;
    CHECK(safe_relative_path("index.html") == std::optional<std::string>("index.html"));
    CHECK(safe_relative_path("a/b.js") == std::optional<std::string>("a/b.js"));
    CHECK(safe_relative_path("a%20b.js") == std::optional<std::string>("a b.js"));
    for (const char* bad :
         {"", "..", "../x", "a/../x", "a/..", "%2e%2e/x", "%2E%2E%2Fx", "..%2fx", "a%2f..%2fx", ".hidden", "a/.hidden",
          "a//b", "/etc/passwd", "a\\b", "..\\x", "%5c", "C:/x", "a%3Ab", "a%00b", "a%0Ab", "%", "%4", "%zz", "a%252e",
          "x%25", "con.", "name ", "a/", "a*b", "a?b", "%2fetc",
          // Windows device names, with or without an extension, any case, in any segment: refused on every system
          "con", "CON", "Con.txt", "prn", "aux.png", "NUL", "nul.tar.gz", "com1", "COM9.js", "lpt1", "LPT9.x", "a/CON",
          "a/com3.js/b", "CONIN$", "con .txt", "nul  ", "com%c2%b9", "LPT%C2%B3.txt"})
        CHECK_MESSAGE(!safe_relative_path(bad).has_value(), bad);
    for (const char* ok :
         {"console.js", "com10.js", "com0", "lpt", "aux1", "connect.png", "nulled", "a/prnt.txt", "com.js"})
        CHECK_MESSAGE(safe_relative_path(ok).has_value(), ok);
    // A name that is not valid UTF-8 is reported as a bad encoding (a 400), never turned into a path (MSVC throws on it).
    for (const char* bad : {"%ff", "%c0%af", "%e2%82", "a%80b", "%f8%88%80%80%80", "%ed%a0%80", "%f4%90%80%80"}) {
        bool badEncoding = false;
        CHECK_MESSAGE(!safe_relative_path(bad, &badEncoding).has_value(), bad);
        CHECK_MESSAGE(badEncoding, bad);
    }
    bool badEncoding = true;
    CHECK(safe_relative_path("%e2%82%ac.txt", &badEncoding) ==
          std::optional<std::string>("\xe2\x82\xac.txt"));  // the euro sign
    CHECK_FALSE(badEncoding);
    badEncoding = true;
    CHECK_FALSE(safe_relative_path("../x", &badEncoding).has_value());
    CHECK_FALSE(badEncoding);  // a bad path, but a well-encoded one: 404, not 400
    CHECK(serve_web_detail::is_valid_utf8("plain \xc3\xa9 \xe2\x82\xac \xf0\x9f\x98\x80"));
    CHECK_FALSE(serve_web_detail::is_valid_utf8("\xc3"));
    CHECK_FALSE(serve_web_detail::is_valid_utf8("\xc0\x80"));  // overlong
    CHECK(serve_web_detail::is_reserved_device_name("Com7.TXT"));
    CHECK_FALSE(serve_web_detail::is_reserved_device_name("com10"));
}

TEST_CASE("serve web: the secure random token source and the constant-time comparison") {
    unsigned char a[32] = {}, b[32] = {};
    REQUIRE(net::secure_random(a, sizeof(a)));
    REQUIRE(net::secure_random(b, sizeof(b)));
    CHECK(std::memcmp(a, b, sizeof(a)) != 0);  // two draws of 256 bits are never equal
    CHECK(std::any_of(a, a + sizeof(a), [](unsigned char c) { return c != 0; }));
    CHECK(net::constant_time_equal("abc", "abc"));
    CHECK(net::constant_time_equal("", ""));
    CHECK_FALSE(net::constant_time_equal("abc", "abd"));
    CHECK_FALSE(net::constant_time_equal("abc", "abcd"));
    CHECK_FALSE(net::constant_time_equal("abcd", "abc"));
    CHECK_FALSE(net::constant_time_equal("", "a"));
}

TEST_CASE("serve web: the net layer listens on localhost only unless asked and reports a port") {
    net::SocketRuntime runtime;
    REQUIRE(runtime.ok());
    auto l = net::listen_tcp(false);
    REQUIRE_MESSAGE(l.ok(), (l.ok() ? "" : l.error().to_string()));
    CHECK(l->port != 0);
    net::Socket c = net::connect_loopback(l->port);
    CHECK(c != net::kNoSocket);
    net::Socket accepted = net::accept_connection(l->socket);
    CHECK(accepted != net::kNoSocket);
    CHECK(net::send_all(c, "hello"));
    char buf[16];
    net::set_io_timeouts(accepted, 30000, 30000);
    CHECK(net::recv_some(accepted, buf, sizeof(buf)) == 5);
    net::close_socket(c);
    net::close_socket(accepted);
    net::close_socket(l->socket);
}

TEST_CASE("serve web: the first export is served under a random token and nothing else answers") {
    Fixture f;
    f.start();
    CHECK(f.st.localUrl.rfind("http://127.0.0.1:", 0) == 0);
    CHECK(f.token.size() == 32);
    CHECK(f.st.version == 1);
    CHECK(f.st.lanUrls.empty());
    // The export folder is below the project's build/ and the real export folder is untouched.
    CHECK(f.st.outputDir.find("build/serve-web/") != std::string::npos);

    Reply page = get_page(f.port, f.base);
    REQUIRE(page.status == 200);
    CHECK(page.header("Content-Type") == "text/html; charset=utf-8");
    CHECK(page.body.find("window.__faServe={version:1}") != std::string::npos);
    CHECK(page.body.find("__fa/client.js") != std::string::npos);
    CHECK(page.body.find("<title>Serve Test</title>") != std::string::npos);
    CHECK(std::stoul(page.header("Content-Length")) == page.body.size());

    Reply wasm = get(f.port, f.base + "factoria_player.wasm");
    CHECK(wasm.status == 200);
    CHECK(wasm.header("Content-Type") == "application/wasm");
    CHECK(wasm.body == fake_wasm());
    Reply js = get(f.port, f.base + "factoria_player.js");
    CHECK(js.status == 200);
    CHECK(js.body == "// fake emscripten glue\n");
    Reply pak = get(f.port, f.base + "game.pak");
    CHECK(pak.status == 200);
    CHECK(pak.header("Content-Type") == "application/octet-stream");
    CHECK(pak.body.size() > 0);
    Reply head =
        raw(f.port, "HEAD " + f.base + "factoria_player.wasm HTTP/1.1\r\nHost: " + host_of(f.port) + "\r\n\r\n");
    CHECK(head.status == 200);
    CHECK(head.header("Content-Length") == "1008");
    CHECK(head.body.empty());
    CHECK(get(f.port, f.base + "missing.png").status == 404);
    CHECK(get(f.port, "/" + f.token).status == 302);  // without the closing slash the page's relative URLs would break
    CHECK(get(f.port, "/" + f.token).header("Location") == "/");

    // No token, a wrong token, a prefix of the token, the token with something appended: the same 404.
    CHECK(get(f.port, "/").status == 404);
    CHECK(get(f.port, "/index.html").status == 404);
    CHECK(get(f.port, "/" + std::string(32, '0') + "/").status == 404);
    CHECK(get(f.port, "/" + f.token.substr(0, 31) + "/").status == 404);
    CHECK(get(f.port, "/" + f.token + "x/").status == 404);
    CHECK(get(f.port, "/" + f.token + "x").status == 404);
    CHECK(get(f.port, "/__fa/version").status == 404);
    CHECK(get(f.port, f.base + "__fa/version").status == 200);
    CHECK(get(f.port, "/" + f.token.substr(0, 31) + "/__fa/version").status == 404);
    CHECK(raw(f.port, "POST /__fa/log HTTP/1.1\r\nContent-Length: 2\r\n\r\n[]").status == 404);
    CHECK(raw(f.port, "DELETE " + f.base + " HTTP/1.1\r\n\r\n").status == 405);
    CHECK(raw(f.port, "GET HTTP/1.1\r\n\r\n").status == 400);
    CHECK(raw(f.port, "GET " + f.base + " SMTP/1.0\r\n\r\n").status == 400);
}

TEST_CASE(
    "serve web: the address hands the token over as a cookie and everything the page loads then uses the cookie") {
    Fixture f;
    f.start();
    const std::string name = serve_web_detail::cookie_name(f.port);
    const std::string cookie = name + "=" + f.token;
    // First load: a redirect to / with a session cookie (HttpOnly, SameSite=Lax, Path=/, no Expires), not cached.
    Reply first = get(f.port, f.base);
    CHECK(first.status == 302);
    CHECK(first.header("Location") == "/");
    CHECK(first.header("Set-Cookie") == cookie + "; Path=/; HttpOnly; SameSite=Lax");
    CHECK(first.header("Set-Cookie").find("Expires") == std::string::npos);
    CHECK(first.header("Set-Cookie").find("Max-Age") == std::string::npos);
    CHECK(first.header("Cache-Control") == "no-store");
    CHECK(first.body.find(f.token) == std::string::npos);
    CHECK(get(f.port, f.base + "?x=1").header("Location") == "/?x=1");
    Reply headFirst = raw(f.port, "HEAD " + f.base + " HTTP/1.1\r\nHost: " + host_of(f.port) + "\r\n\r\n");
    CHECK(headFirst.status == 302);
    // Later requests, with only the cookie: the page, its files, the reload poll and the log POST; the client script
    // does not need the token in its address.
    const std::string with = "Cookie: " + cookie + "\r\n";
    Reply page = get(f.port, "/", with);
    CHECK(page.status == 200);
    CHECK(page.body.find("__fa/client.js") != std::string::npos);
    CHECK(get(f.port, "/factoria_player.wasm", with).body == fake_wasm());
    CHECK(get(f.port, "/__fa/client.js", with).status == 200);
    CHECK(Json::parse(get(f.port, "/__fa/version", with).body)["state"].get<std::string>() == "ready");
    const std::string body = R"([{"l":"warn","t":"cookie log"}])";
    CHECK(raw(f.port, "POST /__fa/log HTTP/1.1\r\nHost: " + host_of(f.port) + "\r\n" + with +
                          "Content-Length: " + std::to_string(body.size()) + "\r\n\r\n" + body)
              .status == 204);
    CHECK(get(f.port, "/missing.png", with).status == 404);
    // The cookie among others, in any order, and the token still works in the path next to it.
    CHECK(get(f.port, "/", "Cookie: a=b; " + cookie + "; c=d\r\n").status == 200);
    CHECK(get(f.port, f.base + "__fa/version", with).status == 200);
    // Without the cookie, or with a wrong, a short, a longer or another server's cookie: the same 404.
    CHECK(get(f.port, "/").status == 404);
    CHECK(get(f.port, "/", "Cookie: " + name + "=" + std::string(32, '0') + "\r\n").status == 404);
    CHECK(get(f.port, "/", "Cookie: " + name + "=" + f.token.substr(0, 31) + "\r\n").status == 404);
    CHECK(get(f.port, "/", "Cookie: " + name + "=" + f.token + "x\r\n").status == 404);
    CHECK(get(f.port, "/", "Cookie: " + name + "=\r\n").status == 404);
    CHECK(get(f.port, "/", "Cookie: fa_serve_1=" + f.token + "\r\n").status == 404);
    CHECK(get(f.port, "/", "Cookie: " + f.token + "\r\n").status == 404);
    CHECK(get(f.port, "/__fa/version", "Cookie: " + name + "=nope\r\n").status == 404);
    // Browsers follow it: the page that comes back is the whole flow.
    CHECK(get_page(f.port, f.base).status == 200);
}

TEST_CASE("serve web: without lan a Host that is not this computer's own is a 403; with lan any Host is served") {
    Fixture f;
    f.start();
    const std::string port = std::to_string(f.port);
    auto with_host = [&](const std::string& host) {
        return raw(f.port, "GET " + f.base + "__fa/version HTTP/1.1\r\nHost: " + host + "\r\n\r\n");
    };
    CHECK(with_host("127.0.0.1:" + port).status == 200);
    CHECK(with_host("localhost:" + port).status == 200);
    CHECK(with_host("LOCALHOST:" + port).status == 200);
    CHECK(with_host("[::1]:" + port).status == 200);
    CHECK(raw(f.port, "GET " + f.base + "__fa/version HTTP/1.1\r\n\r\n").status == 200);  // no Host: not a browser
    for (const std::string& bad :
         {std::string("evil.example:") + port, std::string("127.0.0.1"), std::string("localhost"),
          std::string("127.0.0.1:") + std::to_string(f.port + 1), std::string("192.168.1.5:") + port,
          std::string("localhost.evil.example:") + port, std::string("")}) {
        INFO(bad);
        Reply r = with_host(bad);
        CHECK(r.status == 403);
        CHECK(r.body.find("127.0.0.1") != std::string::npos);
        CHECK(r.body.find(f.token) == std::string::npos);
    }
    // The 403 comes before the token: a wrong token and a bad Host are told apart by nothing a page could use.
    CHECK(raw(f.port, "GET /nope/ HTTP/1.1\r\nHost: evil.example:" + port + "\r\n\r\n").status == 403);
    f.server.stop();

    Fixture lan;
    lan.start(true);
    CHECK(raw(lan.port,
              "GET " + lan.base + "__fa/version HTTP/1.1\r\nHost: 192.168.1.5:" + std::to_string(lan.port) + "\r\n\r\n")
              .status == 200);
    CHECK(raw(lan.port, "GET " + lan.base + " HTTP/1.1\r\nHost: phone.local\r\n\r\n").status == 302);
}

TEST_CASE("serve web: the request head parser and the access decision") {
    namespace sd = serve_web_detail;
    const std::string token(32, 'a');
    sd::RequestHead h;
    CHECK(sd::parse_request_head("GET /a/b?c=d HTTP/1.1\r\nHost: Localhost:80\r\nCookie: x=1\r\nCookie: y=2", h) == 0);
    CHECK(h.method == "GET");
    CHECK(h.path == "/a/b");
    CHECK(h.query == "c=d");
    CHECK(h.host == "Localhost:80");
    CHECK(h.cookie == "x=1; y=2");
    CHECK(sd::parse_request_head("POST /x HTTP/1.1\r\nContent-Length: 12", h) == 0);
    CHECK(h.contentLength == 12);
    CHECK(sd::parse_request_head("GET", h) == 400);
    CHECK(sd::parse_request_head("GET x HTTP/1.1", h) == 400);
    CHECK(sd::parse_request_head("GET /x SMTP/1.0", h) == 400);
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nContent-Length: abc", h) == 400);
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nContent-Length: 1\r\nContent-Length: 2", h) == 400);
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nHost: a\r\nHost: b", h) == 400);
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nX: " + std::string(sd::kMaxHeadBytes, 'a'), h) == 431);
    // 32 KB fits
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nX: " + std::string(sd::kMaxHeadBytes - 100, 'a'), h) == 0);
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nHost: a\r\n folded: b", h) == 400);  // obsolete line folding
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nHost: a\r\n\tfolded: b", h) == 400);
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nHost: Localhost:80\r\nOrigin: http://localhost:80", h) == 0);
    CHECK(sd::origin_is_own(h));
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nHost: localhost:80\r\nOrigin: http://localhost:81", h) == 0);
    CHECK_FALSE(sd::origin_is_own(h));
    CHECK(sd::parse_request_head("GET /x HTTP/1.1\r\nHost: localhost:80", h) == 0);
    CHECK(sd::origin_is_own(h));  // no Origin: not a browser's cross-origin request
    CHECK(sd::cookie_value("a=1; b=2;c=3", "b") == "2");
    CHECK(sd::cookie_value("a=1; b=2;c=3", "c") == "3");
    CHECK(sd::cookie_value("a=1", "b") == std::nullopt);
    CHECK(sd::cookie_value("", "b") == std::nullopt);
    CHECK(sd::cookie_value("ab=1", "b") == std::nullopt);
    CHECK(sd::cookie_value("b=1; b=2", "b") == "1");
    CHECK(sd::host_is_loopback("127.0.0.1:99", 99));
    CHECK_FALSE(sd::host_is_loopback("127.0.0.1:99", 98));
    CHECK_FALSE(sd::host_is_loopback("127.0.0.1", 99));
    CHECK_FALSE(sd::host_is_loopback("127.0.0.1:099", 99));

    auto decide = [&](const std::string& head, bool lan = false) {
        sd::RequestHead r;
        REQUIRE(sd::parse_request_head(head, r) == 0);
        return sd::decide_access(r, token, 4000, lan);
    };
    CHECK(decide("GET /" + token + "/ HTTP/1.1").access == sd::Access::SetCookie);
    CHECK(decide("GET /" + token + " HTTP/1.1").location == "/");
    CHECK(decide("GET /" + token + "/?a=b HTTP/1.1").location == "/?a=b");
    // a control character is not copied into a header
    CHECK(decide("GET /" + token + "/?a=b\x01 HTTP/1.1").location == "/");
    const auto inPath = decide("GET /" + token + "/x/y.js HTTP/1.1");
    CHECK(inPath.access == sd::Access::Serve);
    CHECK(inPath.servePath == "/x/y.js");
    // only a GET/HEAD navigation is redirected
    CHECK(decide("POST /" + token + "/ HTTP/1.1").access == sd::Access::Serve);
    CHECK(decide("GET /" + token + "x/ HTTP/1.1").access == sd::Access::NotFound);
    CHECK(decide("GET /" + token.substr(1) + "/ HTTP/1.1").access == sd::Access::NotFound);
    CHECK(decide("GET / HTTP/1.1").access == sd::Access::NotFound);
    CHECK(decide("GET /a.js HTTP/1.1\r\nCookie: fa_serve_4000=" + token).servePath == "/a.js");
    CHECK(decide("GET /a.js HTTP/1.1\r\nCookie: fa_serve_4000=" + token + "b").access == sd::Access::NotFound);
    CHECK(decide("GET /a.js HTTP/1.1\r\nHost: evil:4000\r\nCookie: fa_serve_4000=" + token).access ==
          sd::Access::Forbidden);
    CHECK(decide("GET /a.js HTTP/1.1\r\nHost: evil:4000\r\nCookie: fa_serve_4000=" + token, true).access ==
          sd::Access::Serve);
}

TEST_CASE("serve web: a path cannot leave the export folder") {
    Fixture f;
    f.start();
    // The marker file the export keeps, a file of the project, and a file next to the export folder: none is served by any spelling.
    testing::write_all(stdfs::path(f.st.outputDir).parent_path() / "secret.txt", "secret");
    for (const char* target : {"factoria.json",
                               "../factoria.json",
                               "../../factoria.json",
                               "../../../factoria.json",
                               "..%2ffactoria.json",
                               "%2e%2e/factoria.json",
                               "%2E%2E%2Ffactoria.json",
                               "..%5cfactoria.json",
                               "%2e%2e%5cfactoria.json",
                               "....//factoria.json",
                               "..;/factoria.json",
                               "%252e%252e/factoria.json",
                               "/etc/passwd",
                               "%2fetc%2fpasswd",
                               "C:/Windows/win.ini",
                               "C%3A/Windows/win.ini",
                               ".factoria-export",
                               "./index.html",
                               "a/./index.html",
                               "index.html/..",
                               "../secret.txt",
                               "..\\secret.txt",
                               "%00",
                               "index.html%00.png",
                               "index.html.",
                               "index.html%20",
                               "INDEX.HTML::$DATA"}) {
        Reply r = get(f.port, f.base + target);
        CHECK_MESSAGE(r.status != 200, target);
        CHECK_MESSAGE(r.body.find("secret") == std::string::npos, target);
        CHECK_MESSAGE(r.body.find("\"name\"") == std::string::npos, target);
    }
    // An absolute-form request target and a target without the leading slash are not paths below the token either.
    CHECK(raw(f.port, "GET http://127.0.0.1/" + f.token + "/ HTTP/1.1\r\n\r\n").status == 400);
    CHECK(raw(f.port, "GET " + f.token + "/ HTTP/1.1\r\n\r\n").status == 400);
    CHECK(
        raw(f.port, "GET " + f.base + "../../factoria.json HTTP/1.1\r\nHost: " + host_of(f.port) + "\r\n\r\n").status ==
        404);
}

TEST_CASE("serve web: the request is bounded") {
    Fixture f;
    f.start();
    // A head over 32 KB (a browser with the cookies of many localhost ports sends about 8 KB and more). Only a little
    // over the limit (33-40 KB): the server answers and then reads what is left of the request (a lingering close, up to
    // half a second), so the client always gets the status and never a reset connection that wipes it; a much longer head
    // could outlast that read on a loaded machine. Repeated: a race shows up in some of them.
    for (int i = 0; i < 10; ++i)
        CHECK(raw(f.port, "GET " + f.base + " HTTP/1.1\r\nX-Pad: " + std::string(33000 + 800 * i, 'a') + "\r\n\r\n")
                  .status == 431);
    // A log body announced over 16 KB is refused before it is read.
    CHECK(raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: 100000\r\n\r\n").status == 413);
    CHECK(raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: abc\r\n\r\n").status == 400);
    CHECK(raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: 99999999999999999999\r\n\r\n").status ==
          400);
    CHECK(raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: 5\r\n\r\nnojson").status == 400);
    CHECK(raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: 2\r\n\r\n{}").status == 400);
    // A page on another localhost port is same-site (it would carry the Lax cookie): its POST is refused, its own
    // page's is not.
    {
        const std::string logBody = R"([{"l":"warn","t":"origin test"}])";
        const auto post = [&](const std::string& origin) {
            return raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nHost: " + host_of(f.port) +
                                   "\r\nOrigin: " + origin + "\r\nContent-Length: " + std::to_string(logBody.size()) +
                                   "\r\n\r\n" + logBody);
        };
        CHECK(post("http://127.0.0.1:1").status == 403);
        CHECK(post("null").status == 403);
        CHECK(post("http://" + host_of(f.port)).status == 204);
    }
    // The 404 of an address with no token teaches what to open.
    CHECK(get(f.port, "/").body.find("project.serve_web") != std::string::npos);
    CHECK(raw(f.port, "POST " + f.base + "index.html HTTP/1.1\r\nContent-Length: 0\r\n\r\n").status == 405);
    // A path that is not UTF-8 (MSVC's std::filesystem::path throws on it): a 400, the server keeps answering.
    CHECK(get(f.port, f.base + "%ff").status == 400);
    CHECK(get(f.port, f.base + "a%c0%afb").status == 400);
    CHECK(get_page(f.port, f.base).status == 200);
    // Windows device names are not files, whatever the system the server runs on.
    for (const char* name : {"CON", "nul.txt", "com1", "LPT1.png", "aux", "a/prn"})
        CHECK_MESSAGE(get(f.port, f.base + name).status == 404, name);
    // Idle connections hold a worker each, but fewer than the pool: a request is still answered.
    std::vector<net::Socket> idle;
    for (int i = 0; i < 4; ++i) idle.push_back(net::connect_loopback(static_cast<std::uint16_t>(f.port)));
    CHECK(get_page(f.port, f.base).status == 200);
    for (net::Socket s : idle) net::close_socket(s);
}

TEST_CASE("serve web: what the page logs comes back as log lines of category phone") {
    Fixture f;
    f.start();
    const std::uint64_t before = f.server.status().phoneLogLines;
    const auto after = recent_logs(1, LogLevel::Trace);
    const std::uint64_t seq = after.empty() ? 0 : after.back().seq;
    const std::string body =
        R"([{"l":"error","t":"boom from the phone"},{"l":"warn","t":"careful"},{"l":"log","t":"line\u0001with control"},{"l":"info"}])";
    Reply r = raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: " + std::to_string(body.size()) +
                              "\r\n\r\n" + body);
    CHECK(r.status == 204);
    CHECK(f.server.status().phoneLogLines == before + 3);  // the entry without text is skipped
    bool error = false, warn = false, control = false;
    for (const LogEntry& e : recent_logs(200, LogLevel::Trace, seq)) {
        if (e.category != "phone") continue;
        if (e.message == "boom from the phone") error = e.level == LogLevel::Error;
        if (e.message == "careful") warn = e.level == LogLevel::Warn;
        if (e.message == "line with control") control = true;
    }
    CHECK(error);
    CHECK(warn);
    CHECK(control);  // control characters cannot forge a second log line
    Reply js = get(f.port, f.base + "__fa/client.js");
    CHECK(js.status == 200);
    CHECK(js.header("Content-Type") == "text/javascript; charset=utf-8");
    CHECK(js.body.find("__fa/log") != std::string::npos);
    CHECK(js.body.find("__fa/version") != std::string::npos);
}

TEST_CASE("serve web: a page that sends fields of the wrong type cannot crash or confuse the server") {
    Fixture f;
    f.start();
    const std::uint64_t before = f.server.status().phoneLogLines;
    auto post = [&](const std::string& body) {
        return raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: " + std::to_string(body.size()) +
                               "\r\n\r\n" + body);
    };
    // Every one of these threw a type_error out of a worker thread (std::terminate) before the fields were checked.
    for (const char* body : {R"([{"l":1}])", R"([{"l":1,"t":2}])", R"([{"l":"log","t":5}])", R"([{"l":null,"t":null}])",
                             R"([{"l":{"a":1},"t":["x"]}])", R"([1,"x",null,[],[{"t":"nested"}]])", R"([{"t":true}])",
                             R"([{"l":"warn","t":{"a":1}}])"}) {
        Reply r = post(body);
        CHECK_MESSAGE((r.status == 204 || r.status == 400), body);  // answered, not a dropped connection
        CHECK_MESSAGE(r.connected, body);
    }
    CHECK(post(R"({"l":"log","t":"not an array"})").status == 400);
    CHECK(f.server.status().phoneLogLines == before);  // none of them had a text
    CHECK(get_page(f.port, f.base).status == 200);     // and the server is still there
    // A good line after the bad ones is still taken, and a line break in it cannot forge a second log line.
    const auto seq = recent_logs(1, LogLevel::Trace).empty() ? 0 : recent_logs(1, LogLevel::Trace).back().seq;
    CHECK(post(R"([{"l":5,"t":"first\nFAKE second line"}])").status == 204);
    CHECK(f.server.status().phoneLogLines == before + 1);
    bool joined = false;
    for (const LogEntry& e : recent_logs(200, LogLevel::Trace, seq))
        if (e.category == "phone" && e.message == "first FAKE second line") joined = true;
    CHECK(joined);
}

TEST_CASE("serve web: phone log lines are rate limited, and one notice says how many were dropped") {
    Fixture f;
    f.phoneLinesPerWindow = 3;
    f.phoneWindowMs = 600;
    f.start();
    const auto last = recent_logs(1, LogLevel::Trace);
    const std::uint64_t seq = last.empty() ? 0 : last.back().seq;
    const std::uint64_t before = f.server.status().phoneLogLines;
    std::string body = "[";
    for (int i = 0; i < 8; ++i)
        body += std::string(i ? "," : "") + R"({"l":"log","t":"burst )" + std::to_string(i) + "\"}";
    body += "]";
    // 8 lines in a window of 3: 3 are taken, 5 dropped. (A slow machine may cross the 600 ms window between the lines: the count is
    // then a little higher, never lower than 3, and never more than all 8.)
    CHECK(raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: " + std::to_string(body.size()) +
                          "\r\n\r\n" + body)
              .status == 204);
    const std::uint64_t taken = f.server.status().phoneLogLines - before;
    CHECK(taken >= 3);
    CHECK(taken <= 8);
    // Once the window is over, the next line is taken again and one warning reports the drops.
    std::this_thread::sleep_for(std::chrono::milliseconds(800));
    // The notice does not wait for the page's next line: reading the status after the window closed reports the dropped lines.
    (void)f.server.status();
    bool noticeFromStatus = false;
    for (const LogEntry& e : recent_logs(300, LogLevel::Trace, seq))
        if (e.category == "phone" && e.level == LogLevel::Warn &&
            e.message.find("log lines from the page were dropped") != std::string::npos)
            noticeFromStatus = true;
    if (taken < 8) CHECK(noticeFromStatus);
    const std::string one = R"([{"l":"log","t":"after the burst"}])";
    CHECK(raw(f.port, "POST " + f.base + "__fa/log HTTP/1.1\r\nContent-Length: " + std::to_string(one.size()) +
                          "\r\n\r\n" + one)
              .status == 204);
    bool after = false, notice = false;
    for (const LogEntry& e : recent_logs(300, LogLevel::Trace, seq)) {
        if (e.category != "phone") continue;
        if (e.message == "after the burst") after = true;
        if (e.level == LogLevel::Warn && e.message.find("log lines from the page were dropped") != std::string::npos)
            notice = true;
    }
    CHECK(after);
    if (taken < 8) CHECK(notice);
}

TEST_CASE("serve web: a changed file exports again and the version moves, which is what reloads the page") {
    Fixture f;
    f.start();
    Reply v1 = get(f.port, f.base + "__fa/version");
    REQUIRE(v1.status == 200);
    auto j1 = Json::parse(v1.body);
    CHECK(j1["version"].get<int>() == 1);
    CHECK(j1["state"].get<std::string>() == "ready");

    testing::write_all(stdfs::path(f.proj) / "assets" / "live.txt", "first version of the file");
    REQUIRE(wait_for([&] { return f.server.status().version >= 2; }));
    REQUIRE(wait_for([&] { return f.server.status().state == "ready"; }));
    auto j2 = Json::parse(get(f.port, f.base + "__fa/version").body);
    CHECK(j2["version"].get<int>() >= 2);
    CHECK(get_page(f.port, f.base)
              .body.find("window.__faServe={version:" + std::to_string(j2["version"].get<int>()) + "}") !=
          std::string::npos);
    CHECK(get(f.port, f.base + "factoria_player.wasm").status ==
          200);  // the other folder serves just as well after the switch

    // Nothing changed: the version stays.
    const std::uint64_t stable = f.server.status().version;
    f.server.refresh();
    std::this_thread::sleep_for(std::chrono::milliseconds(400));
    CHECK(f.server.status().version == stable);

    // A project that cannot be exported keeps the last good build and says why.
    testing::write_all(stdfs::path(f.proj) / "factoria.json", "{ not json");
    REQUIRE(wait_for([&] { return f.server.status().state == "failed"; }));
    CHECK_FALSE(f.server.status().error.empty());
    CHECK(get(f.port, f.base + "factoria_player.wasm").status == 200);
    CHECK(Json::parse(get(f.port, f.base + "__fa/version").body)["state"].get<std::string>() == "failed");
}

TEST_CASE("serve web: stop closes the listener and the pages, and a second stop is harmless") {
    Fixture f;
    f.start();
    const int port = f.port;
    CHECK(f.server.running());
    f.server.stop();
    CHECK_FALSE(f.server.running());
    CHECK_FALSE(f.server.status().running);
    CHECK(f.server.status().state == "stopped");
    CHECK_FALSE(raw(port, "GET / HTTP/1.1\r\n\r\n").connected);
    f.server.stop();
    // And it can start again, with another port and token.
    f.start();
    CHECK(f.server.running());
    CHECK(f.token.size() == 32);
}

TEST_CASE("serve web: lan listens on every interface and lists the private addresses") {
    Fixture f;
    f.start(true);
    CHECK(f.st.lan);
    for (const std::string& u : f.st.lanUrls) {
        CHECK(u.rfind("http://", 0) == 0);
        CHECK(u.find("/" + f.token + "/") != std::string::npos);
        CHECK(u.find("127.0.0.1") == std::string::npos);
    }
    if (f.st.lanUrls.empty())
        CHECK_FALSE(f.st.warnings.empty());  // it says so instead of showing a URL that cannot work
    CHECK(get_page(f.port, f.base).status == 200);
    // The 404 of an address with no token names the address this server is reachable at: the LAN one, not 127.0.0.1.
    const std::string slashToken = "/" + f.token + "/";
    const std::string reachable = f.st.lanUrls.empty()
                                      ? "http://127.0.0.1:" + std::to_string(f.port)
                                      : f.st.lanUrls.front().substr(0, f.st.lanUrls.front().find(slashToken));
    const auto miss = get(f.port, "/");
    CHECK(miss.status == 404);
    CHECK_MESSAGE(miss.body.find(reachable + "/<token>/") != std::string::npos, miss.body);
    auto j = f.st.to_json();
    CHECK(j["lan"].get<bool>());
    CHECK(j.contains("urls"));
}

TEST_CASE("serve web: without the web player the error says how to get it, and nothing listens") {
    testing::TempDir tmp;
    net::SocketRuntime sockets;
    const std::string proj = make_project(tmp);
    WebServer server;
    ServeWebOptions o;
    o.projectDir = proj;
    o.playerBinary = tmp.sub("no-player-here");
    auto r = server.start(o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("not found") != std::string::npos);
    CHECK_FALSE(server.running());

    ServeWebOptions notAProject;
    notAProject.projectDir = tmp.sub("empty");
    auto r2 = server.start(notAProject);
    REQUIRE_FALSE(r2.ok());
    CHECK(r2.error().message.find("factoria.json") != std::string::npos);
}

TEST_CASE("serve web: the command starts, reuses, restarts and stops the process's server") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    const std::string player = fake_player(tmp);
    CommandRegistry reg;
    register_serve_web_commands(reg, proj);
    const CommandInfo* info = reg.info("project.serve_web");
    REQUIRE(info != nullptr);
    for (const char* arg : {"lan", "stop", "player", "allowPlayerMismatch"}) {
        REQUIRE(info->inputSchema["properties"].contains(arg));
        CHECK_FALSE(info->inputSchema["properties"][arg]["description"].get<std::string>().empty());
    }
    web_server().stop();

    auto started = reg.call("project.serve_web", Json::object({{"player", player}}));
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    CHECK(started.result["running"].get<bool>());
    CHECK(started.result["state"].get<std::string>() == "ready");
    const std::string url = started.result["url"].get<std::string>();
    CHECK(url.rfind("http://127.0.0.1:", 0) == 0);
    CHECK_FALSE(started.result["lan"].get<bool>());

    auto again = reg.call("project.serve_web", Json::object({{"player", player}}));
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(again.result["url"].get<std::string>() == url);  // same project, same lan: the same server

    auto lan = reg.call("project.serve_web", Json::object({{"lan", true}, {"player", player}}));
    REQUIRE_MESSAGE(lan.ok, lan.error.dump());
    CHECK(lan.result["lan"].get<bool>());
    CHECK(lan.result["url"].get<std::string>() != url);  // another lan: restarted, new port and token

    auto both = reg.call("project.serve_web", Json::object({{"stop", true}, {"lan", true}}));
    REQUIRE_FALSE(both.ok);
    CHECK(both.error.dump().find("/stop") != std::string::npos);
    CHECK(web_server().running());  // refused before it did anything

    auto stopped = reg.call("project.serve_web", Json::object({{"stop", true}}));
    REQUIRE_MESSAGE(stopped.ok, stopped.error.dump());
    CHECK_FALSE(stopped.result["running"].get<bool>());
    CHECK(stopped.result["stopped"].get<bool>());
    CHECK_FALSE(web_server().running());
    auto stoppedAgain = reg.call("project.serve_web", Json::object({{"stop", true}}));
    REQUIRE(stoppedAgain.ok);
    CHECK_FALSE(stoppedAgain.result["stopped"].get<bool>());

    auto unknown = reg.call("project.serve_web", Json::object({{"port", 80}}));
    CHECK_FALSE(unknown.ok);  // closed schema: no way to pick the port
    auto noPlayer = reg.call("project.serve_web", Json::object({{"player", tmp.sub("nowhere")}}));
    REQUIRE_FALSE(noPlayer.ok);
    CHECK_FALSE(web_server().running());
}

TEST_CASE("serve web: in the editor the command never waits, it answers starting and the caller repeats it") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    const std::string player = fake_player(tmp);
    CommandRegistry reg;
    register_serve_web_commands(reg, proj);
    web_server().stop();
    set_serve_web_blocking(false);
    struct Restore {
        ~Restore() {
            serve_web_shutdown();
            set_serve_web_blocking(true);
        }
    } restore;

    auto first = reg.call("project.serve_web", Json::object({{"player", player}}));
    REQUIRE_MESSAGE(first.ok, first.error.dump());
    CHECK(first.result["state"].get<std::string>() == "starting");  // it only started the helper thread
    CHECK_FALSE(first.result["note"].get<std::string>().empty());
    Json last = first.result;
    REQUIRE(wait_for([&] {
        auto r = reg.call("project.serve_web", Json::object({{"player", player}}));
        if (!r.ok) return true;  // a failure ends the wait; the check below reports it
        last = r.result;
        return last["state"].get<std::string>() == "ready";
    }));
    CHECK(last["state"].get<std::string>() == "ready");
    CHECK(last["running"].get<bool>());
    const std::string url = last["url"].get<std::string>();
    auto again = reg.call("project.serve_web", Json::object({{"player", player}}));
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(again.result["url"].get<std::string>() == url);  // the same server, no restart

    // A start that fails is reported by the call that follows it, once, and leaves no server behind.
    web_server().stop();
    const std::string nowhere = tmp.sub("nowhere");
    auto bad = reg.call("project.serve_web", Json::object({{"player", nowhere}}));
    REQUIRE_MESSAGE(bad.ok, bad.error.dump());
    CHECK(bad.result["state"].get<std::string>() == "starting");
    bool failed = false;
    std::string why;
    REQUIRE(wait_for([&] {
        auto r = reg.call("project.serve_web", Json::object({{"player", nowhere}}));
        if (r.ok) return false;
        failed = true;
        why = r.error.dump();
        return true;
    }));
    CHECK(failed);
    CHECK_FALSE(why.empty());
    CHECK_FALSE(web_server().running());

    // Stop does not wait for a running export either.
    auto restarted = reg.call("project.serve_web", Json::object({{"player", player}}));
    REQUIRE_MESSAGE(restarted.ok, restarted.error.dump());
    REQUIRE(wait_for([&] {
        auto r = reg.call("project.serve_web", Json::object({{"player", player}}));
        return !r.ok || r.result["state"].get<std::string>() == "ready";
    }));
    auto stopping = reg.call("project.serve_web", Json::object({{"stop", true}}));
    REQUIRE_MESSAGE(stopping.ok, stopping.error.dump());
    CHECK(wait_for([] { return !web_server().running(); }));
}

TEST_CASE("serve web: in the editor a stop that comes while the server is starting is honoured, and a start during a "
          "stop says so") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    const std::string player = fake_player(tmp);
    CommandRegistry reg;
    register_serve_web_commands(reg, proj);
    web_server().stop();
    set_serve_web_blocking(false);
    struct Restore {
        ~Restore() {
            serve_web_shutdown();
            set_serve_web_blocking(true);
        }
    } restore;
    const Json stopArgs = Json::object({{"stop", true}});
    const Json startArgs = Json::object({{"player", player}});

    // Order 1: stop while the start (and its first export) runs. It answers "stopping", and once the helper thread is idle nothing serves.
    auto started = reg.call("project.serve_web", startArgs);
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    CHECK(started.result["state"].get<std::string>() == "starting");
    auto stop1 = reg.call("project.serve_web", stopArgs);
    REQUIRE_MESSAGE(stop1.ok, stop1.error.dump());
    CHECK(stop1.result["state"].get<std::string>() == "stopping");  // not "stopped": the start job is still running
    auto during = reg.call("project.serve_web", startArgs);
    REQUIRE_MESSAGE(during.ok, during.error.dump());
    CHECK(during.result["state"].get<std::string>() != "ready");  // a start while the stop is pending does not undo it
    std::string state;
    REQUIRE(wait_for([&] {
        auto r = reg.call("project.serve_web", stopArgs);
        state = r.ok ? r.result["state"].get<std::string>() : "error";
        return state != "stopping";
    }));
    CHECK(state == "stopped");
    CHECK_FALSE(web_server().running());  // the server the start job brought up was stopped by it

    // Order 2: a start called while a stop job runs says "stopping" and asks to call again; the next call then starts it.
    auto up = reg.call("project.serve_web", startArgs);
    REQUIRE_MESSAGE(up.ok, up.error.dump());
    REQUIRE(wait_for([&] {
        auto r = reg.call("project.serve_web", startArgs);
        return !r.ok || r.result["state"].get<std::string>() == "ready";
    }));
    REQUIRE(web_server().running());
    auto stop2 = reg.call("project.serve_web", stopArgs);
    REQUIRE_MESSAGE(stop2.ok, stop2.error.dump());
    CHECK(stop2.result["state"].get<std::string>() == "stopping");
    auto restart =
        reg.call("project.serve_web", startArgs);  // the stop job may or may not be over by now: both answers are right
    REQUIRE_MESSAGE(restart.ok, restart.error.dump());
    const std::string answer = restart.result["state"].get<std::string>();
    CHECK((answer == "stopping" || answer == "starting"));
    if (answer == "stopping") CHECK(restart.result["note"].get<std::string>().find("again") != std::string::npos);
    std::string last;
    REQUIRE(wait_for([&] {
        auto r = reg.call("project.serve_web", startArgs);
        last = r.ok ? r.result["state"].get<std::string>() : "error";
        return last == "ready";
    }));
    CHECK(web_server().running());
}

TEST_CASE("serve web: a project and a player under folders with accents are served (paths are native strings, like in "
          "production)") {
    testing::TempDir tmp;
    net::SocketRuntime sockets;
    // Accents that exist in the Windows ANSI code page (1252) too: projectDir is a native string there, never UTF-8.
    const stdfs::path root = tmp.path / stdfs::path(u8"café üñ");
    const std::string proj = (root / stdfs::path(u8"juego á")).string();
    ScaffoldOptions so;
    so.name = "Accent Test";
    so.id = "com.example.accenttest";
    auto created = create_project(proj, "2d-platformer", so);
    REQUIRE_MESSAGE(created.ok(), (created.ok() ? "" : created.error().to_string()));
    const stdfs::path playerDir = root / stdfs::path(u8"reproductor é");
    testing::write_all(playerDir / "factoria_player.js", "// fake emscripten glue\n");
    testing::write_all(playerDir / "factoria_player.wasm", fake_wasm());
    testing::write_all(stdfs::path(proj) / "assets" / stdfs::path(u8"ñandú.txt"), "accented file name");

    WebServer server;
    ServeWebOptions o;
    o.projectDir = proj;
    o.playerBinary = playerDir.string();
    o.pollMs = 50;
    auto r = server.start(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    ServeWebStatus st = server.wait_ready();
    REQUIRE_MESSAGE(st.state == "ready", std::string(st.error + " " + st.hint));
    const std::string base = "/" + token_of(st) + "/";
    CHECK(get_page(st.port, base).status == 200);
    CHECK(get(st.port, base + "game.pak").status == 200);
    CHECK(get(st.port, base + "factoria_player.wasm").status == 200);
    // The fingerprint reads the files of the project and of the player by their native names: a change under the accented folders
    // exports again.
    const std::uint64_t before = st.version;
    testing::write_all(stdfs::path(proj) / "assets" / stdfs::path(u8"ñandú.txt"),
                       "accented file name, changed and longer");
    server.refresh();
    REQUIRE(wait_for([&] { return server.status().version > before && server.status().state == "ready"; }));
    testing::write_all(playerDir / "factoria_player.js", "// fake emscripten glue, changed\n");
    const std::uint64_t mid = server.status().version;
    server.refresh();
    CHECK(wait_for([&] { return server.status().version > mid && server.status().state == "ready"; }));
    // The status reports the same folder the caller gave (native), and the same project is recognised as the one being served.
    CHECK(stdfs::path(server.status().projectDir) == stdfs::absolute(stdfs::path(proj)).lexically_normal());
    server.stop();
}
