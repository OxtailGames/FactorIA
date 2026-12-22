// The live link's server: see fa/tooling/live_host.h. One thread accepts, reads, scans and sends; the only state others
// read is the status it publishes under `publishedMutex`.
#include "fa/tooling/live_host.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <deque>
#include <exception>
#include <filesystem>
#include <map>
#include <optional>
#include <set>
#include <thread>
#include <vector>

#include "export_internal.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/private_file.h"
#include "fa/core/strings.h"
#include "fa/live/files.h"
#include "fa/live/pairing.h"
#include "fa/live/protocol.h"
#include "fa/platform/websocket_codec.h"
#include "fa/tooling/live_diff.h"
#include "fa/tooling/net.h"

namespace fa {
namespace {

namespace stdfs = std::filesystem;
using Clock = std::chrono::steady_clock;
using Content = std::shared_ptr<const std::string>;

constexpr std::size_t kMaxConnections = 8;
constexpr std::size_t kMaxUnproven = 4;
constexpr std::size_t kMaxHeadBytes = 8u << 10;
constexpr std::size_t kMaxUnprovenBytes = 16u << 10;  // head and handshake messages
constexpr std::size_t kMaxFailedProofs = 20;          // in kFailedWindow, then connections are refused for that long
constexpr auto kFailedWindow = std::chrono::seconds(60);
constexpr auto kPingEvery = std::chrono::seconds(15);
constexpr auto kSilentFor = std::chrono::seconds(60);  // a device that says nothing for this long is gone
constexpr std::uint64_t kInFlightBytes = 16u << 20;    // file bytes sent and not yet acknowledged
constexpr std::size_t kLineBytes = 2000;
constexpr std::size_t kKeptErrors = 20;
constexpr std::size_t kKeptProblems = 20;

// A peer's text as one printable line of bounded length.
std::string clean(const std::string& text, std::size_t max = kLineBytes) {
    std::size_t end = std::min(text.size(), max);
    while (end < text.size() && end > 0 && (static_cast<unsigned char>(text[end]) & 0xC0) == 0x80) --end;
    std::string out = text.substr(0, end);
    for (char& c : out)
        if ((static_cast<unsigned char>(c) < 0x20 && c != '\t') || c == 0x7F) c = ' ';
    return out;
}

bool is_hash(const std::string& s) {
    return s.size() == 64 && s.find_first_not_of("0123456789abcdef") == std::string::npos;
}

std::int64_t number_of(const Json& object, const char* key) {
    auto it = object.find(key);
    if (it == object.end() || !it->is_number()) return 0;
    const double v = it->get<double>();
    return v > -1e15 && v < 1e15 ? static_cast<std::int64_t>(v) : 0;
}

// The file's SHA-256, and its bytes when `keep` is not null and it is no longer than the link carries.
std::optional<std::string> hash_file(const stdfs::path& file, std::string* keep) {
    fs::ReadStream in(fs::os_path(file), std::ios_base::binary);
    if (!in) return std::nullopt;
    Sha256 sha;
    std::vector<char> chunk(64u << 10);
    if (keep) keep->clear();
    while (in) {
        in.read(chunk.data(), static_cast<std::streamsize>(chunk.size()));
        const std::size_t n = static_cast<std::size_t>(in.gcount());
        sha.update(chunk.data(), n);
        if (keep && keep->size() <= live::kMaxFileBytes) keep->append(chunk.data(), n);
    }
    if (!in.eof()) return std::nullopt;
    return sha.finish_hex();
}

// One project file as the watcher knows it.
struct FileEntry {
    std::uint64_t size = 0;
    stdfs::file_time_type mtime{};
    live::FileKind kind = live::FileKind::Ignored;
    std::string hash;       // of the published version ("" = not published yet)
    std::string candidate;  // a new version seen once; published when the next look finds the same
    Content content;        // the published bytes of a file that travels (null when too large to carry)
    int missing = 0;
};

struct Item {
    std::string path;
    Content content;  // null = a deletion
    std::string hash;
};

enum class Phase { Idle, Wanting, Sending, Waiting };

struct Connection {
    net::Socket socket = net::kNoSocket;
    std::string head;  // the HTTP request, until upgraded
    std::unique_ptr<ws::Session> session;
    std::optional<live::Handshake> handshake;
    live::Channel channel;
    bool proven = false, dead = false, listed = false;
    Clock::time_point opened = Clock::now(), heard = Clock::now(), pinged = Clock::now(), windowStart = Clock::now();
    Clock::time_point beat = Clock::now();  // the last "ping" message
    std::size_t unprovenBytes = 0, windowMessages = 0;

    int id = 0;
    std::string name, platform, scene, ref;       // ref: the pairing file's "device"
    std::map<std::string, std::string> manifest;  // path -> hash of what the device has
    std::map<std::string, Content> shadows;       // scene path -> what the device has
    // path -> the version that does not load, and the generation it was found in: any other change may cure it (a prefab
    // written after the scene that uses it), so it is looked at again then.
    std::map<std::string, std::pair<std::string, std::uint64_t>> rejected;
    std::uint64_t seenGeneration = 0;
    bool stale = false;  // look for something to send even when the files did not change

    Phase phase = Phase::Idle;
    std::set<std::string> wanted;
    std::deque<Item> queue;
    std::vector<Item> batch;
    std::map<std::string, std::uint64_t> inFlight;
    std::uint64_t unacked = 0, seq = 0, applied = 0;  // applied: the last "apply" the device answered
    Json applyScenes;
    Json lastResult;
    Json errors = Json::array();
};

}  // namespace

struct LiveHost::Impl {
    LiveOptions options;
    stdfs::path dir;
    std::string pairingFile;  // UTF-8, forward slashes
    live::Pairing pairing;
    net::SocketRuntime runtime;
    net::Listener listener;

    std::thread thread;
    std::atomic<bool> stopping{false};

    // The watcher.
    std::map<std::string, FileEntry> files;
    std::set<std::string> deleted;  // seen to disappear since the start
    std::uint64_t generation = 1, keptBytes = 0;
    std::set<std::string> notSent;
    bool restartNeeded = false;
    std::vector<std::pair<std::string, std::string>> problems;  // {the file it goes away with, or "", the line}

    std::vector<std::unique_ptr<Connection>> connections;
    std::deque<Clock::time_point> failedProofs;
    int nextId = 1;
    Clock::time_point logWindowStart = Clock::now();
    int logLines = 0;
    std::uint64_t logDropped = 0;

    std::mutex publishedMutex;
    Json published;

    ~Impl() {
        stopping = true;
        if (thread.joinable()) thread.join();
        for (auto& c : connections) net::close_socket(c->socket);
        if (listener.socket != net::kNoSocket) net::close_socket(listener.socket);
    }

    // ---- the watcher -------------------------------------------------------------------------------------------------

    void problem(const std::string& line, const std::string& path = {}) {
        for (const auto& p : problems)
            if (p.second == line) return;
        if (!path.empty()) solved(path);  // one line per file: what is wrong with it now
        if (problems.size() >= kKeptProblems) problems.erase(problems.begin());
        problems.emplace_back(path, line);
        FA_WARN("live", "{}", line);
    }

    void solved(const std::string& path) {
        std::erase_if(problems, [&](const auto& p) { return p.first == path; });
    }

    void publish_file(const std::string& path, FileEntry& e, std::string hash, std::string bytes, bool first) {
        e.hash = std::move(hash);
        e.candidate.clear();
        if (e.content) keptBytes -= e.content->size();
        e.content.reset();
        if (live::is_sent(e.kind)) {
            if (bytes.size() > live::kMaxFileBytes)
                problem(path + " is larger than the link carries (16 MB): devices do not get it");
            else if (keptBytes + bytes.size() > live::kMaxTotalBytes)
                problem(path + " does not fit in the 256 MB the link keeps: devices do not get it");
            else {
                keptBytes += bytes.size();
                e.content = std::make_shared<const std::string>(std::move(bytes));
            }
        }
        deleted.erase(path);
        if (first) return;
        solved(path);  // what was wrong was the version before; the next device says if this one is wrong too
        ++generation;
        if (e.kind == live::FileKind::Asset) {
            if (notSent.insert(path).second)
                FA_WARN("live", "{}: textures, models, sounds and shaders are not sent yet; export and install again",
                        path);
        } else if (e.kind == live::FileKind::Config) {
            restartNeeded = true;
            FA_WARN("live", "factoria.json changed: the player reads it at start, so start it again (not sent)");
        }
    }

    void scan(bool first) {
        std::string feedback = "ENGINE_FEEDBACK.json";
        std::set<std::string> present;
        std::error_code ec;
        std::size_t carried = 0;
        const auto now = stdfs::file_time_type::clock::now();
        for (const std::string& listed : export_detail::list_game_files(dir, feedback)) {
            if (stopping) return;
            const stdfs::path relative(listed);
            const std::string path = fs::path_to_utf8(relative);
            const live::FileKind kind = live::file_kind(path);
            if (kind == live::FileKind::Ignored) continue;
            if (live::is_sent(kind) && ++carried > live::kMaxFiles) {
                problem("more than 10000 scripts and data files: the rest are not sent");
                present.insert(path);  // one that was carried before is not gone
                continue;
            }
            const stdfs::path full = fs::os_path(dir / relative);
            const std::uint64_t size = stdfs::file_size(full, ec);
            if (ec) continue;
            const auto mtime = stdfs::last_write_time(full, ec);
            if (ec) continue;
            present.insert(path);
            FileEntry& e = files[path];
            const bool isNew = e.hash.empty();
            e.kind = kind;
            e.missing = 0;
            // A file written twice within one tick of its clock keeps size and time: look again while it is recent.
            const bool look = isNew || size != e.size || mtime != e.mtime || !e.candidate.empty() ||
                              (now - mtime < std::chrono::seconds(2));
            if (!look) continue;
            std::string bytes;
            const std::optional<std::string> hash = hash_file(dir / relative, live::is_sent(kind) ? &bytes : nullptr);
            if (!hash) continue;  // being written: the next look finds it
            e.size = size;
            e.mtime = mtime;
            if (first) {
                publish_file(path, e, *hash, std::move(bytes), true);
            } else if (*hash == e.hash) {
                e.candidate.clear();
            } else if (*hash == e.candidate) {
                publish_file(path, e, *hash, std::move(bytes), false);
            } else {
                e.candidate = *hash;
            }
        }
        for (auto it = files.begin(); it != files.end();) {
            if (present.count(it->first) || ++it->second.missing < 2) {
                ++it;
                continue;
            }
            if (it->second.content) keptBytes -= it->second.content->size();
            if (live::is_sent(it->second.kind)) deleted.insert(it->first);
            solved(it->first);
            ++generation;
            it = files.erase(it);
        }
    }

    // The watcher's thread must not end the process: listing throws on a name the system's code page cannot write.
    void scan_guarded(bool first) {
        try {
            scan(first);
        } catch (const std::exception&) {
            problem(
                "the project's files could not be listed: look for a file name the system cannot write and rename it");
        }
    }

    // ---- sending ------------------------------------------------------------------------------------------------------

    void flush(Connection& c) {
        if (c.dead || !c.session) return;
        const std::string out = c.session->take_output();
        if (out.empty()) return;
        const auto began = Clock::now();
        if (!net::send_all(c.socket, out)) {
            c.dead = true;
            return;
        }
        // A send that had to wait went through because the device was taking it: during one big file on a slow line that
        // is all there is to hear from it.
        if (const auto now = Clock::now(); now - began >= std::chrono::seconds(1)) c.heard = now;
    }

    void send(Connection& c, const Json& message, std::string_view body = {}) {
        if (c.dead) return;
        const std::vector<std::uint8_t> frame =
            c.channel.seal(message, {reinterpret_cast<const std::uint8_t*>(body.data()), body.size()});
        if (!c.session->send_binary(frame.data(), frame.size())) c.dead = true;
        flush(c);
    }

    void pump_queue(Connection& c) {
        while (!c.dead && !c.queue.empty()) {
            const Item& item = c.queue.front();
            const std::uint64_t size = item.content ? item.content->size() : 0;
            if (c.unacked > 0 && c.unacked + size > kInFlightBytes) return;  // wait for an acknowledgement
            c.inFlight[item.path] = size;
            c.unacked += size;
            if (item.content)
                send(c, Json::object({{"type", "file"}, {"path", item.path}}), *item.content);
            else
                send(c, Json::object({{"type", "delete"}, {"path", item.path}}));
            c.queue.pop_front();
        }
        if (c.queue.empty() && c.phase == Phase::Sending) {
            c.phase = Phase::Waiting;
            send(c, Json::object({{"type", "apply"}, {"seq", ++c.seq}, {"scenes", c.applyScenes}}));
        }
    }

    // One scene at a time: each answer may be as large as a file, and a device's answers are not acknowledged.
    void want_next(Connection& c) { send(c, Json::object({{"type", "want"}, {"path", *c.wanted.begin()}})); }

    // What the device lacks, sent as one batch that it applies at once.
    void sync(Connection& c) {
        if (!c.listed || c.phase != Phase::Idle) return;
        c.stale = false;
        c.seenGeneration = generation;
        std::vector<Item> changed;
        c.wanted.clear();
        for (const auto& [path, e] : files) {
            if (!e.content) continue;
            const auto has = c.manifest.find(path);
            if (has != c.manifest.end() && has->second == e.hash) {
                solved(path);  // back to what the device has
                continue;
            }
            if (const auto no = c.rejected.find(path);
                no != c.rejected.end() && no->second == std::pair{e.hash, generation})
                continue;
            if (e.kind == live::FileKind::Scene && has != c.manifest.end() && !c.shadows.count(path))
                c.wanted.insert(path);
            changed.push_back({path, e.content, e.hash});
        }
        if (!c.wanted.empty()) {
            c.phase = Phase::Wanting;
            want_next(c);
            return;
        }
        for (const std::string& path : deleted)
            if (c.manifest.count(path)) changed.push_back({path, nullptr, ""});

        c.applyScenes = Json::array();
        c.batch.clear();
        std::size_t patchBytes = 0;
        for (Item& item : changed) {
            if (item.content && files.at(item.path).kind == live::FileKind::Scene) {
                Json entry = Json::object({{"path", item.path}, {"mode", "none"}, {"reason", ""}});
                if (const auto shadow = c.shadows.find(item.path); shadow != c.shadows.end()) {
                    const Result<Json> after = parse_json(*item.content, item.path);
                    if (!after) {
                        c.rejected[item.path] = {item.hash, generation};
                        problem("not sent: " + clean(after.error().to_string()), item.path);
                        continue;
                    }
                    const Result<Json> before = parse_json(*shadow->second, item.path);
                    SceneDiff diff;
                    if (before) {
                        diff = diff_scenes(before.value(), after.value(), item.path);
                    } else {
                        diff.reload = true;
                        diff.reason = "what the device had does not parse";
                    }
                    if (!diff.errors.empty()) {
                        c.rejected[item.path] = {item.hash, generation};
                        problem("not sent, it does not load: " + clean(diff.errors.front()), item.path);
                        continue;
                    }
                    c.rejected.erase(item.path);
                    solved(item.path);
                    if (!diff.patch.is_null()) {
                        const std::size_t size = live::json_text(diff.patch).size();
                        if (patchBytes + size > live::kMaxJsonBytes - (64u << 10)) {
                            diff.reload = true;
                            diff.reason = "the changes are larger than one message may be";
                        } else {
                            patchBytes += size;
                            entry["mode"] = "patch";
                            entry["patch"] = std::move(diff.patch);
                        }
                    }
                    if (diff.reload) {
                        entry["mode"] = "reload";
                        entry["reason"] = diff.reason;
                    }
                }
                c.applyScenes.push_back(std::move(entry));
            }
            c.batch.push_back(std::move(item));
        }
        if (c.batch.empty()) return;
        c.queue.assign(c.batch.begin(), c.batch.end());
        c.inFlight.clear();
        c.unacked = 0;
        c.phase = Phase::Sending;
        pump_queue(c);
    }

    // ---- what a device says ---------------------------------------------------------------------------------------------

    void device_log(LogLevel level, const Connection& c, const std::string& text, std::uint64_t dropped) {
        const auto now = Clock::now();
        if (now - logWindowStart >= std::chrono::milliseconds(options.logWindowMs)) {
            if (logDropped > 0)
                FA_WARN("device", "{} log lines from devices were dropped (more than {} in {} s)", logDropped,
                        options.logLinesPerWindow, options.logWindowMs / 1000.0);
            logWindowStart = now;
            logLines = 0;
            logDropped = 0;
        }
        logDropped += dropped;
        if (logLines >= options.logLinesPerWindow) {
            ++logDropped;
            return;
        }
        ++logLines;
        log(level, "device", "[" + c.name + "] " + text);
    }

    bool on_have(Connection& c, const Json& m) {
        const auto list = m.find("files");
        if (list == m.end() || !list->is_object() || list->size() > live::kMaxFiles) return false;
        c.manifest.clear();
        c.shadows.clear();
        for (const auto& [path, hash] : list->items()) {
            if (!live::valid_path(path) || !hash.is_string() || !is_hash(hash.get_ref<const std::string&>()))
                return false;
            c.manifest[path] = hash.get<std::string>();
            const auto mine = files.find(path);
            if (mine != files.end() && mine->second.kind == live::FileKind::Scene &&
                mine->second.hash == c.manifest[path] && mine->second.content)
                c.shadows[path] = mine->second.content;
        }
        c.name = clean(live::string_field(m, "name"), 64);
        if (c.name.empty()) c.name = "device " + std::to_string(c.id);
        c.platform = clean(live::string_field(m, "platform"), 32);
        c.ref = clean(live::string_field(m, "ref"), 128);
        c.scene = clean(live::string_field(m, "scene"), 512);
        c.phase = Phase::Idle;
        c.listed = true;
        c.stale = true;
        FA_INFO("live", "{} ({}) is linked", c.name, c.platform);
        return true;
    }

    void on_message(Connection& c, const live::Message& m) {
        const std::string type = live::string_field(m.json, "type");
        if (type == "have") {
            if (!on_have(c, m.json)) c.dead = true;
        } else if (type == "content") {
            const std::string path = live::string_field(m.json, "path");
            if (c.wanted.erase(path) == 0 || m.body.size() > live::kMaxFileBytes) {
                c.dead = true;
                return;
            }
            const auto missing = m.json.find("missing");
            if (missing != m.json.end() && missing->is_boolean() && missing->get<bool>())
                c.manifest.erase(path);
            else
                c.shadows[path] = std::make_shared<const std::string>(m.body.begin(), m.body.end());
            if (c.phase != Phase::Wanting) return;
            if (!c.wanted.empty()) return want_next(c);
            c.phase = Phase::Idle;
            sync(c);
        } else if (type == "ack") {
            const auto it = c.inFlight.find(live::string_field(m.json, "path"));
            if (it == c.inFlight.end()) return;
            c.unacked -= std::min(c.unacked, it->second);
            c.inFlight.erase(it);
            pump_queue(c);
        } else if (type == "result") {
            if (c.phase != Phase::Waiting || number_of(m.json, "seq") != static_cast<std::int64_t>(c.seq)) return;
            c.applied = c.seq;
            for (const Item& item : c.batch) {
                // What was said about the version this one replaces; the new one's errors come after this result.
                for (auto e = c.errors.begin(); e != c.errors.end();)
                    if ((*e)["file"] == item.path)
                        e = c.errors.erase(e);
                    else
                        ++e;
                if (item.content) {
                    c.manifest[item.path] = item.hash;
                    if (files.count(item.path) && files.at(item.path).kind == live::FileKind::Scene)
                        c.shadows[item.path] = item.content;
                } else {
                    c.manifest.erase(item.path);
                    c.shadows.erase(item.path);
                }
            }
            c.batch.clear();
            Json notes = Json::array();
            if (auto list = m.json.find("notes"); list != m.json.end() && list->is_array())
                for (const Json& n : *list)
                    if (n.is_string() && notes.size() < 64) notes.push_back(clean(n.get<std::string>()));
            Json entities = Json::object();
            if (auto e = m.json.find("entities"); e != m.json.end() && e->is_object())
                for (const char* key : {"spawned", "changed", "destroyed"})
                    if (e->contains(key)) entities[key] = number_of(*e, key);
            std::string scene = clean(live::string_field(m.json, "scene"), 16);
            std::string reason;
            for (const Json& s : c.applyScenes)
                if (scene == "reloaded" && s["mode"] == "reload") reason = s["reason"].get<std::string>();
            c.lastResult = Json::object({{"seq", c.seq},
                                         {"files", number_of(m.json, "files")},
                                         {"scene", scene},
                                         {"reason", reason},
                                         {"entities", std::move(entities)},
                                         {"notes", notes}});
            FA_INFO("live", "{}: {} file(s) applied{}{}", c.name, number_of(m.json, "files"),
                    scene.empty() ? "" : ", scene " + scene, reason.empty() ? "" : " (" + reason + ")");
            for (const Json& n : notes) FA_WARN("live", "{}: {}", c.name, n.get<std::string>());
            c.phase = Phase::Idle;
            c.stale = true;
        } else if (type == "scriptError") {
            const std::string file = clean(live::string_field(m.json, "file"), 512);
            const std::string message = clean(live::string_field(m.json, "message"));
            const std::int64_t line = number_of(m.json, "line"), column = number_of(m.json, "column");
            if (c.errors.size() >= kKeptErrors) c.errors.erase(c.errors.begin());
            // `applied`: the batch the game had applied when it happened.
            c.errors.push_back(Json::object(
                {{"file", file}, {"line", line}, {"column", column}, {"message", message}, {"seq", c.applied}}));
            device_log(LogLevel::Error, c, file + ":" + std::to_string(line) + ": " + message, 0);
        } else if (type == "log") {
            const std::string level = live::string_field(m.json, "level");
            const LogLevel lv = level == "error" ? LogLevel::Error : level == "warn" ? LogLevel::Warn : LogLevel::Info;
            device_log(lv, c,
                       clean(live::string_field(m.json, "category"), 64) + ": " +
                           clean(live::string_field(m.json, "message")),
                       static_cast<std::uint64_t>(std::clamp<std::int64_t>(number_of(m.json, "dropped"), 0, 1000000)));
        } else {
            c.dead = true;
        }
    }

    // ---- the connection ----------------------------------------------------------------------------------------------

    bool host_allowed(const std::string& host) const {
        const std::string port = ":" + std::to_string(listener.port);
        if (host == "127.0.0.1" + port || host == "localhost" + port || host == "[::1]" + port) return true;
        if (!options.lan) return false;
        for (const std::string& address : net::lan_addresses())
            if (host == address + port) return true;
        return false;
    }

    void refuse(Connection& c, int status, std::string_view reason) {
        net::send_all(c.socket, ws::build_reject_response(status, reason));
        c.dead = true;
    }

    // The HTTP upgrade; bytes after it go to the session.
    void on_head(Connection& c, std::vector<ws::Event>& events) {
        const std::size_t end = ws::find_head_end(c.head);
        if (end == std::string::npos) {
            if (c.head.size() > kMaxHeadBytes) refuse(c, 431, "Request Header Fields Too Large");
            return;
        }
        const Result<ws::ClientRequest> request = ws::parse_client_request(std::string_view(c.head).substr(0, end));
        if (!request) return refuse(c, 400, "Bad Request");
        if (request->path != live::kUrlPath) return refuse(c, 404, "Not Found");
        for (const auto& header : request->headers)
            if (header.first == "origin") return refuse(c, 403, "Forbidden");  // a web page is never a device
        if (!host_allowed(to_lower(request->header("host")))) return refuse(c, 403, "Forbidden");
        if (std::find(request->subprotocols.begin(), request->subprotocols.end(), live::kSubprotocol) ==
            request->subprotocols.end())
            return refuse(c, 400, "Bad Request");
        if (!net::send_all(c.socket, ws::build_server_response(request.value(), live::kSubprotocol))) {
            c.dead = true;
            return;
        }
        live::Nonce nonce{};
        if (!crypto::random_bytes(nonce)) {
            c.dead = true;
            return;
        }
        c.handshake.emplace(live::Role::Host, pairing.token, nonce);
        ws::SessionOptions so;
        so.role = ws::Role::Server;
        so.maxMessageBytes = live::kMaxMessageBytes;
        c.session = std::make_unique<ws::Session>(so);
        const std::string rest = c.head.substr(end);
        c.head.clear();
        c.session->feed(rest.data(), rest.size(), events);
    }

    void on_event(Connection& c, const ws::Event& event) {
        switch (event.type) {
            case ws::Event::Type::Text: {
                if (c.proven || !c.handshake) {
                    c.dead = true;
                    return;
                }
                const Result<std::string> reply = c.handshake->receive(event.data);
                if (!reply) {
                    failedProofs.push_back(Clock::now());
                    FA_WARN("live", "A connection was refused: {}", clean(reply.error().message));
                    c.dead = true;
                    return;
                }
                if (!reply->empty() && !c.session->send_text(reply.value())) c.dead = true;
                flush(c);
                if (c.handshake->done()) {
                    c.channel = c.handshake->channel();
                    c.proven = true;
                    send(c, Json::object({{"type", "welcome"}}));
                }
                return;
            }
            case ws::Event::Type::Binary: {
                if (!c.proven || ++c.windowMessages > live::kMaxMessagesPerWindow) {
                    c.dead = true;
                    return;
                }
                const auto* data = reinterpret_cast<const std::uint8_t*>(event.data.data());
                const Result<live::Message> m = c.channel.open({data, event.data.size()});
                if (!m) {
                    FA_WARN("live", "{}: the link was closed: {}", c.name, m.error().message);
                    c.dead = true;
                    return;
                }
                on_message(c, m.value());
                return;
            }
            case ws::Event::Type::Close:
            case ws::Event::Type::Failure: c.dead = true; return;
            case ws::Event::Type::Ping: flush(c); return;
            case ws::Event::Type::Pong: return;
        }
    }

    void read(Connection& c, std::vector<char>& buffer) {
        const auto n = net::recv_some(c.socket, buffer.data(), buffer.size());
        if (n <= 0) {
            c.dead = true;
            return;
        }
        const std::size_t size = static_cast<std::size_t>(n);
        c.heard = Clock::now();
        if (!c.proven && (c.unprovenBytes += size) > kMaxUnprovenBytes) {
            c.dead = true;
            return;
        }
        std::vector<ws::Event> events;
        if (!c.session) {
            c.head.append(buffer.data(), size);
            on_head(c, events);
        } else {
            c.session->feed(buffer.data(), size, events);
        }
        for (const ws::Event& event : events) {
            if (c.dead) break;
            on_event(c, event);
        }
        flush(c);
    }

    void accept() {
        net::Socket s = net::kNoSocket;
        while (net::accept_pending(listener.socket, s) == net::Accepted::Connection) {
            const auto now = Clock::now();
            while (!failedProofs.empty() && now - failedProofs.front() > kFailedWindow) failedProofs.pop_front();
            const auto unproven =
                std::count_if(connections.begin(), connections.end(), [](const auto& c) { return !c->proven; });
            if (connections.size() >= kMaxConnections || static_cast<std::size_t>(unproven) >= kMaxUnproven ||
                failedProofs.size() >= kMaxFailedProofs) {
                net::close_socket(s);
                continue;
            }
            net::disable_sigpipe(s);
            net::set_io_timeouts(s, 100, 5000);
            auto c = std::make_unique<Connection>();
            c->socket = s;
            c->id = nextId++;
            connections.push_back(std::move(c));
        }
    }

    void publish_status() {
        Json devices = Json::array();
        for (const auto& c : connections) {
            if (!c->listed || c->dead) continue;
            const bool synced = c->phase == Phase::Idle && !c->stale && c->seenGeneration == generation;
            Json device = Json::object({{"id", c->id},
                                        {"name", c->name},
                                        {"platform", c->platform},
                                        {"scene", c->scene},
                                        {"state", synced ? "upToDate" : "sending"},
                                        {"lastResult", c->lastResult},
                                        {"scriptErrors", c->errors}});
            if (!c->ref.empty()) device["ref"] = c->ref;
            devices.push_back(std::move(device));
        }
        Json lines = Json::array();
        for (const auto& p : problems) lines.push_back(p.second);
        Json assets = Json::array();
        for (const std::string& path : notSent) {
            if (assets.size() >= 100) break;
            assets.push_back(path);
        }
        std::lock_guard<std::mutex> lock(publishedMutex);
        published["devices"] = std::move(devices);
        published["notSent"] = std::move(assets);
        published["restartNeeded"] = restartNeeded;
        published["problems"] = std::move(lines);
    }

    void run() {
        std::vector<char> buffer(64u << 10);
        scan_guarded(true);
        auto scanned = Clock::now();
        while (!stopping) {
            bool busy = false;
            accept();
            const auto now = Clock::now();
            for (auto& c : connections) {
                // A few reads in a row, so a large file does not take a tick for every piece.
                for (int i = 0; i < 64 && !c->dead && net::wait_readable(c->socket, 0) == 1; ++i) {
                    read(*c, buffer);
                    busy = true;
                }
                if (now - c->windowStart >= std::chrono::seconds(static_cast<int>(live::kRateWindowSeconds))) {
                    c->windowStart = now;
                    c->windowMessages = 0;
                }
                if (!c->proven && now - c->opened > std::chrono::milliseconds(options.authTimeoutMs)) c->dead = true;
                if (c->proven && now - c->heard > kSilentFor) c->dead = true;
                if (c->proven && !c->dead && now - c->beat >= std::chrono::milliseconds(options.heartbeatMs)) {
                    c->beat = now;
                    send(*c, Json::object({{"type", "ping"}}));
                }
                if (c->proven && !c->dead && now - c->pinged > kPingEvery) {
                    c->pinged = now;
                    if (c->session->send_ping()) flush(*c);
                }
            }
            if (now - scanned >= std::chrono::milliseconds(options.scanMs)) {
                scan_guarded(false);
                scanned = Clock::now();
            }
            for (auto& c : connections)
                if (!c->dead && (c->stale || c->seenGeneration != generation)) sync(*c);
            for (auto it = connections.begin(); it != connections.end();) {
                if (!(*it)->dead) {
                    ++it;
                    continue;
                }
                if ((*it)->listed) FA_INFO("live", "{} is no longer linked", (*it)->name);
                net::close_socket((*it)->socket);
                it = connections.erase(it);
            }
            publish_status();
            if (!busy) net::wait_readable(listener.socket, 20);
        }
    }

    // ---- start -------------------------------------------------------------------------------------------------------

    // The pairing file's token (made once per project) and the port it last named.
    Result<int> load_pairing() {
        const stdfs::path file = dir / stdfs::path(".factoria") / stdfs::path("live-pairing.json");
        pairingFile = fs::path_to_utf8(file);
        std::error_code ec;
        if (stdfs::exists(fs::os_path(file), ec)) {
            if (const Result<live::Pairing> old = live::read_pairing_file(file)) {
                pairing.token = old->token;
                const std::string& url = old->urls.front();
                const std::size_t colon = url.rfind(':');
                int port = 0;
                for (std::size_t i = colon + 1; i < url.size() && url[i] >= '0' && url[i] <= '9' && port < 65536; ++i)
                    port = port * 10 + (url[i] - '0');
                return port < 65536 ? port : 0;
            }
            FA_WARN("live", "{} did not read: a new token is made, so pair the devices again", pairingFile);
        }
        if (const Result<void> r = crypto::random_bytes(pairing.token); !r) return r.error();
        return 0;
    }
};

LiveHost::LiveHost() = default;
LiveHost::~LiveHost() { stop(); }

std::shared_ptr<LiveHost::Impl> LiveHost::current() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return impl_;
}

Result<void> LiveHost::start(const LiveOptions& options) {
    const std::lock_guard<std::mutex> one(control_);
    stop_running();
    auto impl = std::make_shared<Impl>();
    impl->options = options;
    impl->dir = stdfs::path(options.projectDir);
    std::error_code ec;
    if (!stdfs::is_regular_file(fs::os_path(impl->dir / "factoria.json"), ec))
        return make_error("there is no factoria.json in the project folder",
                          "Run it in a game project (--project <dir>).");
    if (!impl->runtime.ok()) return make_error("the network could not be started", "Check the system's sockets.");
    const Result<int> stored = impl->load_pairing();
    if (!stored) return stored.error();

    const char* address = options.lan ? "0.0.0.0" : "127.0.0.1";
    const int wanted = options.port != 0 ? options.port : stored.value();
    Result<net::Listener> listener = net::listen_tcp_on(address, wanted, 16);
    if (!listener && options.port == 0 && wanted != 0) {
        FA_WARN("live", "Port {} of the pairing file is taken (another factoria serving this project?): using another",
                wanted);
        listener = net::listen_tcp_on(address, 0, 16);
    }
    if (!listener) return listener.error();
    impl->listener = listener.value();
    net::set_nonblocking(impl->listener.socket, true);

    const std::string port = std::to_string(impl->listener.port);
    std::vector<std::string>& urls = impl->pairing.urls;
    urls.clear();
    if (options.lan)
        for (const std::string& a : net::lan_addresses())
            if (urls.size() < 15) urls.push_back("ws://" + a + ":" + port + std::string(live::kUrlPath));
    urls.push_back("ws://127.0.0.1:" + port + std::string(live::kUrlPath));
    impl->pairing.project =
        fs::path_to_utf8(impl->dir.filename().empty() ? impl->dir.parent_path().filename() : impl->dir.filename());
    stdfs::create_directories(fs::os_path(impl->dir / ".factoria"), ec);
    if (const Result<void> r =
            fs::write_private(impl->pairingFile, live::json_text(live::pairing_json(impl->pairing)) + "\n");
        !r)
        return r.error();

    Json urlList = urls;
    impl->published = Json::object({{"running", true},
                                    {"lan", options.lan},
                                    {"port", impl->listener.port},
                                    {"urls", std::move(urlList)},
                                    {"pairingFile", impl->pairingFile},
                                    {"devices", Json::array()},
                                    {"notSent", Json::array()},
                                    {"restartNeeded", false},
                                    {"problems", Json::array()}});
    impl->thread = std::thread([p = impl.get()] { p->run(); });
    std::lock_guard<std::mutex> lock(mutex_);
    impl_ = std::move(impl);
    return {};
}

void LiveHost::stop() {
    const std::lock_guard<std::mutex> one(control_);
    stop_running();
}

void LiveHost::stop_running() {
    std::shared_ptr<Impl> old;
    {
        std::lock_guard<std::mutex> lock(mutex_);
        old = std::move(impl_);
        impl_.reset();
    }
    // Joined here, not in whatever thread drops the last reference.
    if (old) {
        old->stopping = true;
        if (old->thread.joinable()) old->thread.join();
    }
}

bool LiveHost::running() const { return current() != nullptr; }

bool LiveHost::serves(const LiveOptions& options) const {
    const std::shared_ptr<Impl> impl = current();
    return impl && impl->options.projectDir == options.projectDir && impl->options.lan == options.lan &&
           (options.port == 0 || options.port == impl->listener.port);
}

std::optional<LiveOptions> LiveHost::serving() const {
    const std::shared_ptr<Impl> impl = current();
    if (!impl) return std::nullopt;
    LiveOptions options = impl->options;
    options.port = impl->listener.port;
    return options;
}

Json LiveHost::status() const {
    const std::shared_ptr<Impl> impl = current();
    if (!impl) return Json::object({{"running", false}, {"devices", Json::array()}});
    std::lock_guard<std::mutex> lock(impl->publishedMutex);
    return impl->published;
}

LiveHost& live_host() {
    static LiveHost host;
    return host;
}

}  // namespace fa
