// The HTTP side of the validator and the command `platform.serve_validator` (fa/tooling/validator.h). The shape is the one of
// project.serve_web: one thread accepts, a fixed pool answers, one request per connection.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <deque>
#include <filesystem>
#include <map>
#include <mutex>
#include <set>
#include <thread>

#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/net.h"
#include "fa/tooling/serve_web.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_scores.h"
#include "util.h"

namespace fa {

namespace {

constexpr int kWorkers = kValidatorServerWorkers;  // connections answered at the same time (a replay holds one)
constexpr std::size_t kMaxWaiting = 32;            // accepted connections waiting for a worker; more are closed
// Connections of one address (served and waiting) at a time: a client that opens many and sends a byte now and then
// (slowloris) cannot take every worker alone. Not applied to a trusted proxy's address, where every player comes from:
// a proxy that buffers whole requests (nginx, Caddy, a cloud balancer do) is what protects the workers then (docs,
// "Limits").
constexpr int kMaxConnectionsPerAddress = 4;
constexpr int kRecvTimeoutMs = 5000;  // a connection that sends nothing for this long is closed
constexpr int kSendTimeoutMs = 30000;
constexpr int kReadDeadlineMs = 10000;       // the whole head, and then the whole body, must arrive within this
constexpr int kLargeBodyDeadlineMs = 60000;  // ... for a route with a larger body cap (a score's recording: up to 4 MB)
constexpr int kLargeBodyGraceMs = 2000;      // a large body may start slowly for this long, then it must average
constexpr std::size_t kLargeBodyMinBytesPerSec =
    8192;  // this rate (a trickle is not worth a worker; the deadline bounds the rest)
constexpr std::size_t kDefaultBodyBytes = 64 * 1024;
constexpr int kAcceptPollMs = 200;  // how often the accept thread looks at the stop flag

using Clock = std::chrono::steady_clock;

std::int64_t steady_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now().time_since_epoch()).count();
}

bool is_loopback_host(const std::string& host) {
    return host.empty() || host == "localhost" || host.rfind("127.", 0) == 0;
}

}  // namespace

// ---- the server ----

struct ValidatorServer::Impl {
    ValidatorOptions opts;
    std::unique_ptr<ValidatorApp> app;
    net::SocketRuntime runtime;
    net::Listener listener;
    std::vector<std::string> warnings;

    std::mutex m;
    std::condition_variable workCv;
    bool stopping = false;
    struct Waiting {
        net::Socket socket = net::kNoSocket;
        std::string address;  // "" when the connection is not counted (a trusted proxy, or an address that is unknown)
    };
    std::deque<Waiting> queue;
    std::set<net::Socket> live;
    std::map<std::string, int> perAddress;  // connections (waiting and served) of each counted address
    std::thread acceptor;
    std::vector<std::thread> workers;

    void accept_main() {
        net::set_nonblocking(listener.socket, true);
        while (true) {
            {
                std::lock_guard<std::mutex> lock(m);
                if (stopping) return;
            }
            const int ready = net::wait_readable(listener.socket, kAcceptPollMs);
            if (ready < 0) {
                std::lock_guard<std::mutex> lock(m);
                if (stopping) return;
                std::this_thread::sleep_for(std::chrono::milliseconds(10));  // a broken listener must not spin
                continue;
            }
            if (ready == 0) continue;
            net::Socket s = net::kNoSocket;
            const net::Accepted got = net::accept_pending(listener.socket, s);
            if (got == net::Accepted::Nothing) continue;
            if (got == net::Accepted::Failed) {
                std::this_thread::sleep_for(std::chrono::milliseconds(10));
                continue;
            }
            net::set_io_timeouts(s, kRecvTimeoutMs, kSendTimeoutMs);
            std::string address = net::peer_address(s);
            if (address.empty() || app->is_trusted_proxy(address)) address.clear();
            std::unique_lock<std::mutex> lock(m);
            if (stopping || queue.size() >= kMaxWaiting ||
                (!address.empty() && perAddress[address] >= kMaxConnectionsPerAddress)) {
                if (!address.empty() && perAddress[address] == 0) perAddress.erase(address);
                lock.unlock();
                net::close_socket(s);
                continue;
            }
            if (!address.empty()) ++perAddress[address];
            queue.push_back({s, address});
            lock.unlock();
            workCv.notify_one();
        }
    }

    void worker_main() {
        while (true) {
            net::Socket s;
            std::string address;
            {
                std::unique_lock<std::mutex> lock(m);
                workCv.wait(lock, [&] { return stopping || !queue.empty(); });
                if (stopping) return;
                s = queue.front().socket;
                address = std::move(queue.front().address);
                queue.pop_front();
                live.insert(s);
            }
            bool linger = false;
            try {
                linger = handle(s);
            } catch (...) {
                linger = true;  // nothing may escape a worker thread
            }
            if (linger) net::linger_close(s);
            {
                std::lock_guard<std::mutex> lock(m);
                live.erase(s);
            }
            net::close_socket(s);
            if (!address.empty()) {
                std::lock_guard<std::mutex> lock(m);
                if (--perAddress[address] <= 0) perAddress.erase(address);
            }
        }
    }

    static void send_response(net::Socket s, const ValidatorResponse& r, bool headOnly = false) {
        std::string out = "HTTP/1.1 " + std::to_string(r.status) + " " + validator_status_text(r.status) + "\r\n";
        out += "Content-Type: " + r.contentType + "\r\nContent-Length: " + std::to_string(r.body.size()) + "\r\n";
        out += "Cache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\nConnection: close\r\n";
        for (const auto& [name, value] : r.headers) out += name + ": " + value + "\r\n";
        out += "\r\n";
        if (!headOnly) out += r.body;
        net::send_all(s, out);
    }

    static void send_plain(net::Socket s, int status, const std::string& code, const std::string& message) {
        ValidatorResponse r;
        r.status = status;
        r.body = Json::object({{"error", Json::object({{"code", code}, {"message", message}})}}).dump();
        send_response(s, r);
    }

    // Returns true when the connection ends after an answer to a request that may not have been read to its end.
    bool handle(net::Socket s) {
        std::string buf;
        const auto deadline = Clock::now() + std::chrono::milliseconds(kReadDeadlineMs);
        std::size_t headEnd = std::string::npos;
        char chunk[4096];
        while ((headEnd = buf.find("\r\n\r\n")) == std::string::npos || headEnd > serve_web_detail::kMaxHeadBytes) {
            // The head ends within 32 KB (a chunk that carried its end past that limit counts too), or it is refused.
            if (buf.size() > serve_web_detail::kMaxHeadBytes) {
                send_plain(s, 431, "head_too_large", "The request head is larger than 32 KB.");
                return true;
            }
            if (Clock::now() > deadline) return false;
            const std::ptrdiff_t n = net::recv_some(s, chunk, sizeof chunk);
            if (n <= 0) return false;
            buf.append(chunk, static_cast<std::size_t>(n));
        }
        serve_web_detail::RequestHead head;
        if (const int bad = serve_web_detail::parse_request_head(std::string_view(buf).substr(0, headEnd), head)) {
            send_plain(s, bad, "bad_request", "The request head is not valid HTTP/1.1.");
            return true;
        }
        std::string body = buf.substr(headEnd + 4);
        if (head.method == "POST") {
            if (head.hasTransferEncoding || !head.hasContentLength) {
                // A chunked body, or one with no length, is not read: the sender is told what to do (not an empty-body 400).
                send_plain(s, 411, "length_required",
                           "The request has no Content-Length (chunked bodies are not supported): send Content-Length "
                           "with the size of the JSON body.");
                return true;
            }
            const std::size_t bodyLimit = app->body_limit(head.method, head.path);
            if (head.contentLength > bodyLimit) {
                send_plain(s, 413, "body_too_large",
                           "The body is larger than " + std::to_string(bodyLimit) + " bytes.");
                return true;
            }
            if (body.size() > head.contentLength) body.resize(head.contentLength);
            const auto bodyDeadline =
                Clock::now() +
                std::chrono::milliseconds(bodyLimit > kDefaultBodyBytes ? kLargeBodyDeadlineMs : kReadDeadlineMs);
            const auto bodyStart = Clock::now();
            const std::size_t bodyAtStart = body.size();
            while (body.size() < head.contentLength) {
                const std::ptrdiff_t n =
                    net::recv_some(s, chunk, std::min(sizeof chunk, head.contentLength - body.size()));
                if (n <= 0) return false;
                body.append(chunk, static_cast<std::size_t>(n));
                if (body.size() >= head.contentLength) break;
                // Checked after the read, on what has arrived: a client that sends a byte every few seconds would
                // otherwise hold a worker for the whole deadline.
                const auto now = Clock::now();
                if (now > bodyDeadline) return false;
                if (bodyLimit > kDefaultBodyBytes) {
                    const auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(now - bodyStart).count();
                    if (ms > kLargeBodyGraceMs && static_cast<unsigned long long>(body.size() - bodyAtStart) * 1000ull <
                                                      static_cast<unsigned long long>(kLargeBodyMinBytesPerSec) *
                                                          static_cast<unsigned long long>(ms))
                        return false;
                }
            }
        } else if (head.method != "GET" && head.method != "HEAD") {
            ValidatorResponse r;
            r.status = 405;
            r.headers.emplace_back("Allow", "GET, POST");
            r.body = Json::object({{"error", Json::object({{"code", "method_not_allowed"},
                                                           {"message", head.method + " is not supported."}})}})
                         .dump();
            send_response(s, r);
            return true;
        }
        const bool headOnly = head.method == "HEAD";
        const ValidatorResponse r = app->handle(headOnly ? "GET" : head.method, head.path, body, net::peer_address(s),
                                                steady_ms(), head.forwardedFor, head.realIp);
        send_response(s, r, headOnly);
        // A GET or HEAD that came with a body (or one more than the head's own read) is not read: let the client finish
        // sending before the close, or its connection is reset and it may lose the answer.
        const bool unreadBody =
            head.method != "POST" && (head.hasTransferEncoding || head.contentLength > 0 || !body.empty());
        return r.status == 400 || r.status == 413 || unreadBody;
    }
};

ValidatorServer::ValidatorServer() = default;
ValidatorServer::~ValidatorServer() { stop(); }

Result<void> ValidatorServer::start(const ValidatorOptions& options) {
    std::lock_guard<std::mutex> lifecycle(lifecycleMutex_);
    {
        std::shared_ptr<Impl> old;
        {
            std::lock_guard<std::mutex> lock(ptrMutex_);
            old = std::move(impl_);
        }
        if (old) {
            {
                std::lock_guard<std::mutex> lock(old->m);
                old->stopping = true;
                for (net::Socket s : old->live) net::shutdown_socket(s);
                for (const Impl::Waiting& w : old->queue) net::close_socket(w.socket);
                old->queue.clear();
            }
            old->workCv.notify_all();
            if (old->acceptor.joinable()) old->acceptor.join();
            net::close_socket(old->listener.socket);
            for (std::thread& t : old->workers)
                if (t.joinable()) t.join();
        }
    }
    auto impl = std::make_shared<Impl>();
    if (!impl->runtime.ok())
        return make_error("The network could not be started on this computer.", "Check the system's network setup.");
    impl->opts = options;
    auto app = ValidatorApp::create(options, &impl->warnings);
    if (!app.ok()) return app.error();
    impl->app = std::move(*app);
    auto listener = net::listen_tcp_on(options.host, options.port);
    if (!listener.ok()) return listener.error();
    impl->listener = *listener;
    Impl* raw = impl.get();
    for (int i = 0; i < kWorkers; ++i) raw->workers.emplace_back([raw] { raw->worker_main(); });
    raw->acceptor = std::thread([raw] { raw->accept_main(); });
    {
        std::lock_guard<std::mutex> lock(ptrMutex_);
        impl_ = std::move(impl);
    }
    FA_INFO("validator", "validating purchases of \"{}\" on {}:{}", raw->app->signer().game_id(), options.host,
            raw->listener.port);
    for (const std::string& w : raw->warnings) FA_WARN("validator", "{}", w);
    return {};
}

void ValidatorServer::stop() {
    std::lock_guard<std::mutex> lifecycle(lifecycleMutex_);
    std::shared_ptr<Impl> impl;
    {
        std::lock_guard<std::mutex> lock(ptrMutex_);
        impl = std::move(impl_);
    }
    if (!impl) return;
    {
        std::lock_guard<std::mutex> lock(impl->m);
        impl->stopping = true;
        for (net::Socket s : impl->live) net::shutdown_socket(s);
        for (const Impl::Waiting& w : impl->queue) net::close_socket(w.socket);
        impl->queue.clear();
    }
    if (impl->app) impl->app->cancel_work();  // the children of a replay end now: the workers below are joined next
    impl->workCv.notify_all();
    if (impl->acceptor.joinable()) impl->acceptor.join();  // it looks at the flag every kAcceptPollMs
    net::close_socket(impl->listener.socket);
    for (std::thread& t : impl->workers)
        if (t.joinable()) t.join();
}

bool ValidatorServer::running() const {
    std::lock_guard<std::mutex> lock(ptrMutex_);
    return impl_ != nullptr;
}

ValidatorStatus ValidatorServer::status() const {
    ValidatorStatus st;
    std::shared_ptr<Impl> impl;
    {
        std::lock_guard<std::mutex> lock(ptrMutex_);
        impl = impl_;
    }
    if (!impl) return st;
    st.running = true;
    st.host = impl->opts.host;
    st.port = impl->listener.port;
    st.url = "http://" + (impl->opts.host == "0.0.0.0" ? std::string("127.0.0.1") : impl->opts.host) + ":" +
             std::to_string(st.port);
    st.gameId = impl->app->signer().game_id();
    st.keyId = impl->app->signer().key_id_hex();
    st.publicKey = impl->app->signer().public_key_hex();
    st.dataDir = impl->opts.dataDir;
    st.journal = impl->app->journal().path();
    for (const std::string& name : impl->app->checkers().installed()) st.stores.push_back(name);
    st.journalEntries = impl->app->journal().size();
    st.requests = impl->app->requests();
    st.rateLimited = impl->app->rate_limited();
    st.warnings = impl->warnings;
    return st;
}

Json ValidatorStatus::to_json() const {
    Json j = Json::object();
    j["running"] = running;
    if (!running) return j;
    j["url"] = url;
    j["host"] = host;
    j["port"] = port;
    j["gameId"] = gameId;
    j["keyId"] = keyId;
    j["publicKey"] = publicKey;
    j["dataDir"] = dataDir;
    j["journal"] = journal;
    j["journalEntries"] = journalEntries;
    j["stores"] = stores;
    j["requests"] = requests;
    j["rateLimited"] = rateLimited;
    j["warnings"] = warnings;
    return j;
}

ValidatorServer& validator_server() {
    static ValidatorServer* server =
        new ValidatorServer();  // never destroyed: threads must not outlive static destruction
    return *server;
}

void validator_shutdown() { validator_server().stop(); }

// ---- the command ----

void register_validator_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "platform.serve_validator";
    info.category = "platform";
    info.readOnly = false;
    info.summary =
        "Run the purchase validator: checks store purchases and answers entitlements signed with the project's key.";
    info.description =
        "Starts the validator server of docs/platform/PLATFORM_VALIDATOR.md in this process: plain HTTP/1.1 (put a TLS "
        "terminator in front of it for real players), POST /v1/purchase checks a store purchase against its store "
        "(validator.json says which stores and with what credentials), remembers what it granted in "
        "<dataDir>/grants.jsonl (a transaction granted twice answers the same entitlement) and answers {v, payload, "
        "keyId, sig}, signed with the project's Ed25519 signing key (project.keys): the game, with "
        "platform.purchases.validate on, grants only on an answer it can verify. POST /v1/time answers the server's "
        "clock, signed; GET /v1/health says who answers. Returns {running, url, port, gameId, keyId, stores, journal, "
        "warnings}. {stop:true} stops it. Limits, proxies and the rest: docs/platform/PLATFORM_VALIDATOR.md, "
        "\"Limits\". " FA_COMMAND_DETAILS
        "The key comes from the project's key store, or from the environment variable FACTORIA_PACK_SIGNING_SEED (a "
        "server with only the game's id). The server lives in the process that runs it: `factoria validator` runs it "
        "in the foreground until Ctrl+C; a one-shot `factoria call` ends it when the call returns. Limits: 8 "
        "connections at a time (32 waiting, 4 from one address unless it is a trusted proxy), head 32 KB, body 64 KB, "
        "and 120 POST requests per client address per minute plus 6000 for all addresses together (429); behind a TLS "
        "terminator on this machine the client address is the one it forwards in X-Forwarded-For "
        "(validator.json server.trustedProxies), and the terminator must buffer whole requests. "
        "A host other than 127.0.0.1 (every interface with 0.0.0.0) needs the publish capability.";
    info.inputSchema = Json::parse(R"({
      "type":"object",
      "additionalProperties":false,
      "properties":{
        "port":{"type":"integer","minimum":0,"maximum":65535,"description":"TCP port to listen on. 0 (the default) picks a free one: the result says which.","default":0},
        "host":{"type":"string","description":"IPv4 address to listen on. 127.0.0.1 (the default) accepts only this computer, which is what a TLS terminator on the same machine needs; 0.0.0.0 listens on every interface (the publish capability). The traffic is plain HTTP.","default":"127.0.0.1"},
        "dataDir":{"type":"string","description":"Folder where the server keeps its journal of grants (grants.jsonl); created when missing. Required. A relative path is relative to the current folder of the process, not to the project."},
        "config":{"type":"string","description":"Path of the server's validator.json: top-level keys are store names (fake, ...), each with that store's settings and credentials. Without it no store is configured and every purchase is refused. Keep this file out of the game project."},
        "projectDir":{"type":"string","description":"A folder with factoria.json: its `id` is the game the validator serves and its signing key (from the key store or FACTORIA_PACK_SIGNING_SEED) signs the answers. Defaults to the project of this session when neither projectDir nor gameId is given."},
        "gameId":{"type":"string","description":"Instead of projectDir: the game's id (factoria.json `id`); the signing key must then be in the environment variable FACTORIA_PACK_SIGNING_SEED. For a server that never sees the project."},
        "stop":{"type":"boolean","description":"Stop the server (instead of starting it). Cannot be combined with the other arguments.","default":false}
      }})");
    registry.add(info, [projectDir](const Json& args) {
        ValidatorServer& server = validator_server();
        if (tooling_detail::arg_bool(args, "stop", false)) {
            for (const char* key : {"dataDir", "config", "projectDir", "gameId", "host"}) {
                const std::string given = tooling_detail::arg_string(args, key, false);
                if (!given.empty() && !(std::string(key) == "host" && given == "127.0.0.1"))
                    throw CommandError("invalid_argument",
                                       std::string("/stop cannot be combined with /") + key +
                                           ": stopping takes no other argument.",
                                       "call platform.serve_validator {\"stop\":true} alone");
            }
            const bool was = server.running();
            server.stop();
            return Json::object({{"running", false}, {"stopped", was}});
        }
        ValidatorOptions o;
        o.host = tooling_detail::arg_string(args, "host", false, "127.0.0.1");
        if (o.host.empty()) o.host = "127.0.0.1";
        o.port = static_cast<int>(std::clamp<long>(tooling_detail::arg_int(args, "port", 0), 0, 65535));
        o.dataDir = tooling_detail::arg_string(args, "dataDir", false);
        o.configPath = tooling_detail::arg_string(args, "config", false);
        o.projectDir = tooling_detail::arg_string(args, "projectDir", false);
        o.gameId = tooling_detail::arg_string(args, "gameId", false);
        if (!is_loopback_host(o.host))
            require_capability(Capability::Publish, "platform.serve_validator",
                               "`host` \"" + o.host + "\" (serving the validator to the network)");
        if (o.dataDir.empty())
            throw CommandError("invalid_argument",
                               "/dataDir is required: the validator needs a folder for its journal of grants.",
                               "pass dataDir, for example \"/var/lib/factoria-validator\"");
        if (!o.projectDir.empty() && !o.gameId.empty())
            throw CommandError("invalid_argument", "/projectDir and /gameId both given: the validator serves one game.",
                               "pass projectDir (the id and the key come from the project) or gameId (the key from " +
                                   std::string("FACTORIA_PACK_SIGNING_SEED") + "), not both");
        if (o.projectDir.empty() && o.gameId.empty() && !projectDir.empty() &&
            std::filesystem::exists(fs::path_from_utf8(projectDir) / "factoria.json"))
            o.projectDir = projectDir;
        if (auto r = server.start(o); !r.ok()) throw CommandError("failed", r.error().message, r.error().hint);
        return server.status().to_json();
    });
    declare_command_capabilities(registry,
                                 {{"platform.serve_validator",
                                   CapabilitySet{Capability::Read, Capability::WriteAnywhere, Capability::Network}}});
}

}  // namespace fa
