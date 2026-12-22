#include "fa/live/device.h"

#include <algorithm>
#include <chrono>
#include <deque>
#include <map>
#include <mutex>
#include <optional>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/fs_overlay.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/live/files.h"
#include "fa/live/protocol.h"
#include "fa/live/scene_patch.h"
#include "fa/platform/websocket.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/script/script.h"

namespace fa::live {
namespace {

using Clock = std::chrono::steady_clock;

constexpr double kFirstRetry = 0.5, kLongestRetry = 10.0;  // seconds between connections
constexpr double kHandshakeSeconds = 15.0;                 // from dialling to the computer's welcome
constexpr std::size_t kLogQueue = 500;                     // lines kept while they cannot be sent
constexpr std::size_t kLogLinesPerWindow = 200;            // lines sent in kRateWindowSeconds
constexpr std::size_t kLogLineBytes = 2000;

double since(Clock::time_point t) { return std::chrono::duration<double>(Clock::now() - t).count(); }

// What the log sink collects (it runs on whatever thread logs, and may outlive the link for a call).
struct LogQueue {
    std::mutex mutex;
    std::deque<LogEntry> lines;
    std::size_t dropped = 0;
};

std::string clipped(const std::string& s) {
    if (s.size() <= kLogLineBytes) return s;
    std::size_t end = kLogLineBytes;
    while (end > 0 && (static_cast<unsigned char>(s[end]) & 0xC0) == 0x80) --end;  // not inside a UTF-8 character
    return s.substr(0, end) + "...";
}

}  // namespace

struct DeviceLink::Impl {
    enum class State { Idle, Connecting, AwaitChallenge, AwaitWelcome, Linked };

    DeviceOptions options;
    std::shared_ptr<LogQueue> logs = std::make_shared<LogQueue>();
    int sink = 0;

    State state = State::Idle;
    std::unique_ptr<WebSocket> socket;
    std::optional<Handshake> handshake;
    Channel channel;
    Clock::time_point dialled{}, retryAt{};
    double retry = kFirstRetry;
    std::size_t url = 0;
    std::string ref;          // Pairing::device of the last try
    std::string lastProblem;  // said once, not on every retry

    // What has arrived and waits for "apply". An absent value = a deletion.
    std::map<std::string, std::optional<std::vector<std::uint8_t>>> staged;
    std::uint64_t stagedBytes = 0;

    Clock::time_point windowStart{};
    std::size_t received = 0, logged = 0;
    std::uint64_t errorSent = 0;  // ScriptError::serial of the last one sent
    std::uint64_t bytesSeen = 0;  // socket->bytes_received() at the last pump
    Clock::time_point pumped{};
    double silent = 0;  // seconds of pumps without a byte from the computer

    // hold_files(): the game reads the overlay's copy, but for `unheld`.
    bool held = false;
    std::vector<std::string> unheld;
    std::uint64_t heldBytes = 0;

    void hold_files() {
        std::size_t count = 0;
        for (const std::string& path : fs::list("", true)) {
            if (!is_sent(file_kind(path))) continue;
            const std::int64_t size = fs::file_size(path);
            if (size < 0 || size > std::int64_t(kMaxFileBytes)) continue;  // the link never carries it
            if (count == kMaxFiles || heldBytes + std::uint64_t(size) > kMaxTotalBytes) {
                unheld.push_back(path);
                continue;
            }
            auto read = fs::read_bytes(path);
            if (!read) continue;
            const std::uint64_t n = read->size();
            if (!fs::overlay_put(path, std::move(read.value()))) continue;
            ++count;
            heldBytes += n;
        }
        if (!unheld.empty())
            FA_WARN("live", "{} project files are past what the link keeps and are read from the game's folder",
                    unheld.size());
        held = true;
    }

    void problem(const std::string& what) {
        if (what == lastProblem) return;
        lastProblem = what;
        FA_WARN("live", "{}", what);
    }

    void drop(const std::string& why) {
        if (state == State::Linked) {
            FA_INFO("live", "The link to the computer ended: {}", why);
            lastProblem.clear();
        } else {
            problem("No link to the computer yet: " + why);
        }
        socket.reset();
        handshake.reset();
        staged.clear();
        stagedBytes = 0;
        state = State::Idle;
        retryAt = Clock::now() + std::chrono::duration_cast<Clock::duration>(std::chrono::duration<double>(retry));
        retry = std::min(retry * 2, kLongestRetry);
        ++url;
    }

    void dial() {
        Result<Pairing> pairing = options.pairing();
        if (!pairing) return drop(pairing.error().to_string());
        Nonce nonce{};
        if (const Result<void> r = crypto::random_bytes(nonce); !r) return drop(r.error().to_string());
        WebSocketRequest request;
        request.url = pairing->urls[url % pairing->urls.size()];
        request.subprotocols = {std::string(kSubprotocol)};
        request.connectTimeoutSec = 5.0;
        request.maxMessageBytes = kMaxMessageBytes;
        if (!options.client) {
            options.client = make_system_websocket_client();
#if !defined(_WIN32) && !defined(__EMSCRIPTEN__)
            // Linux without libcurl: the plain socket speaks ws:// just as well.
            if (!options.client->available()) options.client = make_tcp_websocket_client();
#endif
        }
        handshake.emplace(Role::Device, pairing->token, nonce);
        ref = pairing->device;
        auto connection = options.client->connect(request);
        if (!connection) return drop(connection.error().to_string());
        socket = std::move(connection.value());
        bytesSeen = 0;
        state = State::Connecting;
        dialled = Clock::now();
    }

    bool send(const Json& json, std::span<const std::uint8_t> body = {}) {
        if (!socket || state != State::Linked) return false;
        const std::vector<std::uint8_t> frame = channel.seal(json, body);
        const Result<void> r = socket->send_binary(frame.data(), frame.size());
        if (!r) drop(r.error().to_string());
        return r.ok();
    }

    // Every file the link may carry, as the game reads it, with the hash of its content. After hold_files() that is what
    // the overlay holds: a file that appeared on disk since is left out, so the computer sends it.
    void send_have(Engine& engine) {
        Json files = Json::object();
        std::size_t count = 0;
        std::vector<std::string> paths;
        if (held) {
            for (const fs::OverlayFile& f : fs::overlay_files())
                if (!f.deleted) paths.push_back(f.path);
            paths.insert(paths.end(), unheld.begin(), unheld.end());
        } else {
            paths = fs::list("", true);
        }
        for (const std::string& path : paths) {
            if (!is_sent(file_kind(path))) continue;
            const std::int64_t size = fs::file_size(path);
            if (size < 0 || size > std::int64_t(kMaxFileBytes) || ++count > kMaxFiles) continue;
            auto read = fs::read_bytes(path);
            if (read) files[path] = sha256_hex(read->data(), read->size());
        }
        Json have = Json::object({{"type", "have"},
                                  {"files", std::move(files)},
                                  {"scene", engine.runtime_impl().currentScene},
                                  {"platform", options.platform},
                                  {"name", options.name}});
        if (!ref.empty()) have["ref"] = ref;
        send(have);
    }

    void on_message(Engine& engine, const Message& m) {
        const std::string type = string_field(m.json, "type");
        if (state == State::AwaitWelcome) {
            if (type != "welcome") return drop("the computer did not say welcome");
            state = State::Linked;
            silent = 0;
            retry = kFirstRetry;
            lastProblem.clear();
            // From here the computer says what changed; the engine's own watcher would reload the same files again
            // (and a scene from the start, losing what the patch keeps).
            engine.runtime_impl().cfg.hotReload = false;
            FA_INFO("live", "Linked to the computer");
            return send_have(engine);
        }
        if (type == "want") return on_want(m.json);
        if (type == "file" || type == "delete") return on_file(m, type == "delete");
        if (type == "apply") return apply(engine, m.json);
        // "ping" (and any type a newer computer adds) is nothing to do: that it arrived is what counts.
    }

    void on_want(const Json& m) {
        const std::string path = string_field(m, "path");
        if (!is_sent(file_kind(path))) return drop("the computer asked for '" + path + "', which never travels");
        const std::int64_t size = fs::file_size(path);
        if (size >= 0 && size <= std::int64_t(kMaxFileBytes)) {
            if (auto bytes = fs::read_bytes(path)) {
                send(Json::object({{"type", "content"}, {"path", path}, {"missing", false}}), *bytes);
                return;
            }
        }
        send(Json::object({{"type", "content"}, {"path", path}, {"missing", true}}));
    }

    void on_file(const Message& m, bool deletion) {
        const std::string path = string_field(m.json, "path");
        if (!is_sent(file_kind(path))) return drop("the computer sent '" + path + "', which never travels");
        if (auto old = staged.find(path); old != staged.end() && old->second) stagedBytes -= old->second->size();
        if (deletion) {
            staged[path] = std::nullopt;
        } else {
            if (m.body.size() > kMaxFileBytes) return drop("'" + path + "' is too large");
            stagedBytes += m.body.size();
            staged[path] = m.body;
        }
        // What hold_files() copied is not what the computer sent.
        if (staged.size() > kMaxFiles || fs::overlay_bytes() + stagedBytes > kMaxTotalBytes + heldBytes)
            return drop("the computer sent more than the device keeps");
        send(Json::object({{"type", "ack"}, {"path", path}}));
    }

    void apply(Engine& engine, const Json& m) {
        Engine::Impl& I = engine.runtime_impl();
        std::vector<std::string> scripts, tables;
        bool locales = false;
        Json notes = Json::array();
        int files = 0;
        // 1. The files, all of them before anything reads them.
        for (auto& [path, bytes] : staged) {
            const Result<void> r = bytes ? fs::overlay_put(path, std::move(*bytes)) : fs::overlay_remove(path);
            if (!r) {
                notes.push_back(r.error().to_string());
                continue;
            }
            ++files;
            const FileKind kind = file_kind(path);
            if (ends_with(path, ".visemes.json")) I.visemeTracks.clear();
            if (ends_with(path, ".moods.json")) {
                I.moodDocs.clear();
                I.lastMoodsEntry = nullptr;
            }
            if (kind == FileKind::Script || kind == FileKind::Data) scripts.push_back(path);
            if (kind == FileKind::Table) tables.push_back(path);
            if (kind == FileKind::Locale) locales = true;
            if (kind == FileKind::Prefab)
                notes.push_back(path + ": what is spawned from now on uses it; the instances already in the game do "
                                       "not change");
        }
        staged.clear();
        stagedBytes = 0;
        // 2. What runs, as `factoria run` reloads it.
        for (const std::string& path : scripts) I.scripts.reload_module(path);
        if (!tables.empty() && I.dataFilesChanged) I.dataFilesChanged(tables);
        if (locales && I.i18n.enabled()) I.reload_localization();
        // 3. The scene that is running.
        std::string scene;
        Json counts = Json::object();
        if (auto list = m.find("scenes"); list != m.end() && list->is_array()) {
            for (const Json& s : *list) {
                const std::string path = string_field(s, "path");
                if (path.empty() || path != I.currentScene) continue;
                const std::string mode = string_field(s, "mode");
                const auto patch = s.find("patch");
                if (mode == "patch" && patch != s.end()) {
                    const PatchOutcome o = apply_scene_patch(engine.world(), *patch);
                    scene = "patched";
                    counts = Json::object({{"spawned", o.spawned}, {"changed", o.changed}, {"destroyed", o.destroyed}});
                    for (const std::string& n : o.notes) notes.push_back(n);
                } else if (mode == "reload") {
                    std::string error;
                    if (I.load_scene_impl(path, &error, true, 0, true))
                        scene = "reloaded";
                    else
                        notes.push_back("reloading " + path + ": " + error);
                }
                if (!scene.empty())
                    FA_INFO("live", "Scene {} {}{}", path, scene,
                            string_field(s, "reason").empty() ? "" : ": " + string_field(s, "reason"));
            }
        }
        std::uint64_t seq = 0;
        if (auto v = m.find("seq"); v != m.end() && v->is_number_unsigned()) seq = v->get<std::uint64_t>();
        FA_INFO("live", "{} file(s) from the computer applied", files);
        send(Json::object({{"type", "result"},
                           {"seq", seq},
                           {"files", files},
                           {"scene", scene},
                           {"entities", std::move(counts)},
                           {"notes", std::move(notes)}}));
    }

    void read(Engine& engine) {
        std::vector<WebSocketEvent> events;
        socket->poll(events);
        for (WebSocketEvent& event : events) {
            if (!socket) return;
            switch (event.type) {
                case WebSocketEvent::Type::Open:
                    if (const Result<void> r = socket->send_text(handshake->hello()); !r)
                        return drop(r.error().to_string());
                    state = State::AwaitChallenge;
                    break;
                case WebSocketEvent::Type::Text: {
                    if (state != State::AwaitChallenge) return drop("an unexpected text message");
                    const Result<std::string> reply = handshake->receive(event.data);
                    if (!reply) return drop(reply.error().message);
                    if (const Result<void> r = socket->send_text(reply.value()); !r) return drop(r.error().to_string());
                    channel = handshake->channel();
                    state = State::AwaitWelcome;
                    break;
                }
                case WebSocketEvent::Type::Binary: {
                    // Nothing is accepted before the computer proved it holds the token.
                    if (state != State::AwaitWelcome && state != State::Linked)
                        return drop("a message before the handshake");
                    if (++received > kMaxMessagesPerWindow) return drop("too many messages");
                    const auto* data = reinterpret_cast<const std::uint8_t*>(event.data.data());
                    Result<Message> m = channel.open({data, event.data.size()});
                    if (!m) return drop(m.error().message);
                    silent = 0;
                    on_message(engine, m.value());
                    break;
                }
                case WebSocketEvent::Type::Error: return drop(event.error);
                case WebSocketEvent::Type::Close:
                    return drop("closed (" + std::to_string(event.code) + " " + event.reason + ")");
            }
        }
    }

    void send_reports(Engine& engine) {
        // By serial number, not by index: a scene load empties the list and a script reload takes some out of it.
        for (const ScriptError& e : engine.scripts().errors()) {
            if (state != State::Linked) break;
            if (e.serial <= errorSent) continue;
            errorSent = e.serial;
            send(Json::object({{"type", "scriptError"},
                               {"file", e.file},
                               {"line", e.line},
                               {"column", e.column},
                               {"message", clipped(e.message)}}));
        }
        while (state == State::Linked && logged < kLogLinesPerWindow) {
            LogEntry line;
            std::size_t dropped = 0;
            {
                std::lock_guard<std::mutex> lock(logs->mutex);
                if (logs->lines.empty()) break;
                line = std::move(logs->lines.front());
                logs->lines.pop_front();
                std::swap(dropped, logs->dropped);
            }
            ++logged;
            send(Json::object({{"type", "log"},
                               {"level", log_level_name(line.level)},
                               {"category", line.category},
                               {"message", clipped(line.message)},
                               {"dropped", dropped}}));
        }
    }

    void pump(Engine& engine) {
        const Clock::time_point now = Clock::now();
        const double step = std::min(std::chrono::duration<double>(now - pumped).count(), options.silenceStepSeconds);
        pumped = now;
        if (since(windowStart) >= kRateWindowSeconds) {
            windowStart = Clock::now();
            received = logged = 0;
        }
        if (state == State::Idle) {
            if (Clock::now() >= retryAt) dial();
            return;
        }
        read(engine);
        // Anything that arrives counts, also a piece of a message still on its way: one big file on a slow line takes
        // longer than the silence that drops the link.
        if (socket) {
            if (const std::uint64_t bytes = socket->bytes_received(); bytes != bytesSeen) {
                bytesSeen = bytes;
                silent = 0;
            }
        }
        if (state != State::Idle && state != State::Linked && since(dialled) > kHandshakeSeconds)
            drop("the computer did not answer in time");
        if (state == State::Linked && (silent += step) > options.silenceSeconds) drop("the computer stopped answering");
        if (state == State::Linked) send_reports(engine);
    }
};

DeviceLink::DeviceLink(DeviceOptions options) : impl_(std::make_unique<Impl>()) {
    impl_->options = std::move(options);
    impl_->sink = add_log_sink([logs = impl_->logs](const LogEntry& entry) {
        // Not this link's own lines: sending one would log another.
        if (entry.level < LogLevel::Info || entry.category == "live" || entry.category == "device") return;
        std::lock_guard<std::mutex> lock(logs->mutex);
        if (logs->lines.size() >= kLogQueue) {
            logs->lines.pop_front();
            ++logs->dropped;
        }
        logs->lines.push_back(entry);
    });
}

DeviceLink::~DeviceLink() { remove_log_sink(impl_->sink); }

void DeviceLink::hold_files() { impl_->hold_files(); }

void DeviceLink::pump(Engine& engine) { impl_->pump(engine); }

bool DeviceLink::linked() const { return impl_->state == Impl::State::Linked; }

}  // namespace fa::live
