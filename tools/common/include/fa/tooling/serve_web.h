// `project.serve_web`: the web build of the game on a small HTTP server inside this process (the editor, `factoria mcp`, a
// `factoria session`), so a browser on this computer or a phone on the same Wi-Fi can play the current state of the project.
//
//   - The game is exported as a web build into <project>/build/serve-web/{a,b} (two folders: the page is served from one while
//     the next export is written into the other, then the server switches). The project's own export folder is not touched.
//   - Localhost (127.0.0.1) unless `lan`; always a random port and a random token in the URL path
//     (http://host:port/<token>/): a request with neither the token in its path nor the cookie below is a 404. The
//     server is stopped with the process or by stop().
//   - The address itself (GET /<token>/) answers a redirect to / with the token in a session cookie (HttpOnly,
//     SameSite=Lax, Path=/, no Expires; its name carries the port, since cookies ignore ports), so the token is not in
//     the browser's address bar, history or bookmarks; everything the page loads afterwards (relative URLs, the reload
//     poll, the log POST) carries the cookie. A request with the token in its path is still served as before (curl,
//     scripts), the redirect is only for the address people open. Without `lan` a request whose Host is not 127.0.0.1,
//     localhost or [::1] with this port is a 403 (a web page that rebound its own name to 127.0.0.1 sends its own
//     name). With `lan` the traffic is plain HTTP: anyone on the same network can read the build and the token.
//   - A thread watches the project: when a script, scene, asset or factoria.json changes, the game is exported again (after the
//     files stopped changing) and the page reloads itself. The page polls <token>/__fa/version once a second.
//   - The page sends what the game logs (console.log/warn/error, uncaught errors) back with POST <token>/__fa/log; the lines
//     land in the log (category "phone") and so in the editor console.
//   - Bounded: head 32 KB, log body 16 KB, 600 phone log lines a minute, 8 connections served at a time and 32 waiting,
//     then new ones are closed; a connection that sends nothing is closed after 5 s. Only files below the export folder
//     are served, by a strict path check.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct ServeWebOptions {
    std::string projectDir;  // folder with factoria.json
    bool lan = false;        // listen on every interface (the LAN can connect) instead of 127.0.0.1 only
    std::string
        playerBinary;  // like ExportOptions::playerBinary: a folder with factoria_player.js/.wasm ("" = find it)
    bool allowPlayerMismatch = false;  // like ExportOptions::allowPlayerMismatch
    std::string buildSourceRoot;       // like ExportOptions::buildSourceRoot (tests)
    int pollMs = 1000;                 // how often the project is checked for changes (tests make it shorter)
    int phoneLinesPerWindow =
        600;  // log lines taken from pages per window; the rest are dropped and counted (tests make it smaller)
    int phoneWindowMs = 60000;  // the length of that window
};

struct ServeWebStatus {
    bool running = false;
    std::string state =
        "stopped";  // "stopped", "exporting" (the first export or a re-export is running), "ready" or "failed" (the last export failed)
    std::string projectDir;
    std::string outputDir;  // the folder being served (empty before the first export)
    bool lan = false;
    int port = 0;
    std::string localUrl;  // http://127.0.0.1:<port>/<token>/
    std::vector<std::string>
        lanUrls;              // http://<address>:<port>/<token>/ for each private address of this computer (lan only)
    std::string error, hint;  // state "failed": why the last export failed
    std::vector<std::string> warnings;  // of the last export, and "no LAN address" when lan found none
    std::uint64_t version = 0;          // successful exports since the start: a page reloads when it changes
    std::uint64_t requests = 0;         // answered requests
    std::uint64_t phoneLogLines = 0;    // log lines received from pages
    Json to_json() const;
};

// The server. One object serves one project; start() after a start() restarts it. All methods are thread-safe (a start() or stop()
// waits for another one). Nothing here
// waits for an export except wait_ready() and stop() (which waits for a running export to finish: seconds): call them from
// a thread that may block, never from the editor's UI thread.
class WebServer {
public:
    WebServer();
    ~WebServer();  // stop()
    WebServer(const WebServer&) = delete;
    WebServer& operator=(const WebServer&) = delete;

    // Binds the listener (the error says which call failed) and starts the threads; the first export runs in the background.
    // Returns at once; the status says "exporting" until it is done. Restarts a running server.
    Result<void> start(const ServeWebOptions& options);
    // Stops the threads and closes every connection. A no-op when not running.
    void stop();
    bool running() const;
    ServeWebStatus status() const;
    // Waits until the first export has finished (state "ready" or "failed") or the server stopped; returns the status.
    // `timeoutMs` is a safety net far above an export's time.
    ServeWebStatus wait_ready(int timeoutMs = 10 * 60 * 1000);
    // Checks the project for changes now instead of at the next poll (a test, or the editor after saving).
    void refresh();

private:
    struct Impl;
    std::shared_ptr<Impl>
    current() const;  // the running server (or null); a status() in flight keeps it alive while stop() joins
    void stop_locked();
    std::shared_ptr<Impl> impl_;
    mutable std::mutex
        ptrMutex_;  // guards impl_ only, held for a pointer copy: status() never waits for a start or a stop
    std::mutex
        lifecycleMutex_;  // one start()/stop() at a time (the editor's window and the command can both call them)
};

// The server of this process: the one project.serve_web and the editor's "Play on phone" (in the Devices panel) share.
WebServer& web_server();

// Registers command "project.serve_web" for the project at `projectDir`. It starts web_server() (or reuses it when it already
// serves this project with the same `lan`), waits for the first export and returns the status; {stop:true} stops it.
// With set_serve_web_blocking(false) the command never waits (see there).
void register_serve_web_commands(CommandRegistry& registry, const std::string& projectDir);

// Whether the command waits for the start and the first export (true, the default: a CLI call, `factoria mcp`, a session) or
// returns at once (false: the editor, which runs commands on its UI thread). Not waiting: the start, the first export and a stop
// run on a helper thread; the command answers {running:false, state:"starting"} (or "stopping") and the caller calls it again
// with the same arguments to see the state ("exporting", "ready", "failed") or the error that stopped the start.
void set_serve_web_blocking(bool blocking);
// Joins the helper thread of the non-waiting command and stops web_server(). The editor calls it when it closes, so no thread
// of the server outlives it (nothing relies on the order static objects are destroyed in).
void serve_web_shutdown();

// Pieces the tests (and the editor) use.
namespace serve_web_detail {
// The Content-Type of a file by its extension (case-insensitive): application/wasm for .wasm, text/javascript for .js...
std::string mime_type(std::string_view fileName);
// The file a URL path below the token names, relative to the export folder with '/' separators, or nullopt when it is not safe:
// percent-decoded once, then no empty, "." or ".." segment, no segment starting with '.', no backslash, colon, control
// character or other character Windows file names forbid, and no encoded slash or percent sign left over.
// `badEncoding` (optional) is set when the refusal is because the decoded path is not valid UTF-8 (the server answers 400, not 404).
std::optional<std::string> safe_relative_path(std::string_view urlPath, bool* badEncoding = nullptr);
bool is_valid_utf8(std::string_view s);
bool is_reserved_device_name(std::string_view segment);

// ---- the request head and who may read what, as pure functions (the fuzz target `serve_web_http` and the tests) ----

// The request line and the headers (a browser sends the cookies of every localhost port).
constexpr std::size_t kMaxHeadBytes = 32 * 1024;

struct RequestHead {
    std::string method, target, path, query;  // target = path ['?' query]
    std::string host;                         // the Host header, "" when absent
    bool hasHost = false;
    std::string origin;  // the Origin header, "" when absent
    bool hasOrigin = false;
    std::string cookie;             // the Cookie headers, joined with "; "
    std::size_t contentLength = 0;  // 0 when absent
    bool hasContentLength = false;
    bool hasTransferEncoding = false;  // a Transfer-Encoding header (chunked bodies are not read by these servers)
    std::string forwardedFor;          // the X-Forwarded-For headers, joined with ","
    std::string realIp;                // X-Real-IP, "" when absent
};
// Parses what comes before the empty line (without it): "METHOD SP /target SP HTTP/1.x" and the header lines. 0 when it
// is a request, else the status to answer: 431 (over kMaxHeadBytes), 400 (not a request line, a target that does not
// start with '/', a Content-Length that is not up to 9 digits, a Host or Content-Length repeated with another value, a
// header line that starts with a space or a tab).
int parse_request_head(std::string_view head, RequestHead& out);
// The value of cookie `name` in a Cookie header ("a=1; b=2"), the first one, or nullopt.
std::optional<std::string> cookie_value(std::string_view cookieHeader, std::string_view name);
// A Host header that names this computer on this server's port: "127.0.0.1:<port>", "localhost:<port>" or
// "[::1]:<port>" (case-insensitive).
bool host_is_loopback(std::string_view host, int port);
// An Origin header that is absent, or is this server's own page ("http://" + the Host header, case-insensitive). A page
// on another localhost port is same-site, so its POST would carry the cookie: the log endpoint refuses it. An https
// page (a tunnel or a reverse proxy in front of this server) is refused too, by design: the server speaks plain http on
// loopback or the LAN, so the Origin of a page it serves is never https.
bool origin_is_own(const RequestHead& head);
// The name of the cookie that carries the token of the server on `port`.
std::string cookie_name(int port);

enum class Access {
    NotFound,   // neither the token nor its cookie: the same 404 for everything
    Forbidden,  // without `lan`, a Host that is not this computer's own address (403)
    Serve,      // answer `servePath` (starts with '/', below the token or at the root for the cookie)
    SetCookie   // GET/HEAD of the address itself (/<token> or /<token>/): Set-Cookie + redirect to `location`
};
struct AccessDecision {
    Access access = Access::NotFound;
    std::string servePath;  // Serve
    std::string location;   // SetCookie: "/" plus the request's query when it is plain ASCII
};
// Who may read what. The token (in the path or in the cookie cookie_name(port)) is compared in constant time.
AccessDecision decide_access(const RequestHead& head, std::string_view token, int port, bool lan);
}  // namespace serve_web_detail

}  // namespace fa
