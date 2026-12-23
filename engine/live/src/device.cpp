#include "fa/live/device.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <deque>
#include <map>
#include <mutex>
#include <optional>
#include <set>
#include <thread>
#include <vector>

#include "asset_check.h"
#include "play_bot.h"
#include "prefab_reapply.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/fs_overlay.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/live/files.h"
#include "fa/live/protocol.h"
#include "fa/live/scene_patch.h"
#include "fa/platform/websocket.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/screenshot_sink.h"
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

bool is_hash(const std::string& s) {
    return s.size() == 64 && s.find_first_not_of("0123456789abcdef") == std::string::npos;
}

std::uint64_t unsigned_field(const Json& object, const char* key) {
    const auto it = object.find(key);
    return it != object.end() && it->is_number_unsigned() ? it->get<std::uint64_t>() : 0;
}

// The hashes of a project folder's assets, read on a thread of their own so that the game starts without waiting.
struct Hashing {
    struct File {
        std::string path;
        std::int64_t size = 0, modified = 0;  // at start: a file written since is not what the game may have loaded
    };
    std::vector<File> files;
    std::map<std::string, std::string> hashes;  // the thread's until `done`
    std::atomic<bool> done{false}, stop{false};

    void run() {
        for (const File& f : files) {
            if (stop) break;
            const auto bytes = fs::read_bytes(f.path);
            if (bytes && fs::file_size(f.path) == f.size && fs::modified_time(f.path) == f.modified)
                hashes[f.path] = sha256_hex(bytes->data(), bytes->size());
        }
        done = true;
    }
};

// A large asset on its way, piece by piece.
struct Incoming {
    std::string path, hash;
    std::uint64_t total = 0;
    std::vector<std::uint8_t> bytes;
};

using Staged = std::map<std::string, std::optional<std::vector<std::uint8_t>>>;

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
    Staged staged;
    std::uint64_t stagedBytes = 0, stagedAssetBytes = 0;
    std::uint64_t stagedOld = 0, stagedOldAssets = 0;  // what the overlay holds of the paths the batch replaces
    // The sources a staged compiled twin was made from ({path: hash}), which never travel themselves.
    std::map<std::string, std::map<std::string, std::string>> stagedSources;
    Json refused = Json::array();  // assets of the batch kept as they were: {path, message}
    std::optional<Incoming> incoming;
    std::string refusedIncoming;  // whose further pieces are ignored

    // The assets, across connections.
    bool prepared = false;
    std::optional<Json> shippedManifest;  // assets.json as the app holds it, before anything of the computer's
    std::optional<Json> sourceManifest;   // assets.json as the computer sent it
    std::string manifestHash;             // of the project's assets.json the device has ("" = the file as it reads)
    bool exported = false;                // the app has an index of its assets
    std::set<std::string> indexed;        // the files of that index
    std::map<std::string, std::string> assetHashes;     // what the device has
    std::map<std::string, std::uint64_t> assetSizes;    // bytes the overlay holds of the computer's assets
    std::uint64_t assetBytes = 0;                       // their sum
    std::map<std::string, std::uint64_t> overlaySizes;  // of every file the link put in the overlay
    std::set<std::string> replaced;                     // assets the computer replaced or deleted
    std::unique_ptr<Hashing> hashing;
    std::thread hasher;
    bool assetsSaid = false;  // "haveAssets" went on this connection

    // The computer's commands: run between two frames in the order they came. An answer with a picture goes out in
    // pieces, so that it never fills the socket.
    struct Call {
        std::uint64_t id = 0;
        std::string name;
        Json args;
    };
    struct Reply {
        std::uint64_t id = 0;
        std::vector<std::uint8_t> file;
        std::size_t sent = 0;
        int unacked = 0;
        Json message;  // "commandResult", sent after the file
    };
    std::deque<Call> calls;
    std::deque<Reply> replies;
    std::unique_ptr<DeviceBot> bot;  // a play.auto under way, one at a time
    std::uint64_t botCall = 0;
    bool botAbandoned = false;  // nobody waits for it: it stops at the next pump, which has the engine
    bool background = false;    // the app is not on screen: no frames run, so no command does

    ~Impl() {
        if (hashing) hashing->stop = true;
        if (hasher.joinable()) hasher.join();
    }

    // What the app holds before the computer changes anything.
    void prepare() {
        if (prepared) return;
        prepared = true;
        if (const auto text = fs::read_text(assets::kManifestFile))
            if (auto json = parse_json(*text, assets::kManifestFile); json && json->is_object())
                shippedManifest = std::move(json.value());
        if (const auto text = fs::read_text(kAssetIndexFile)) {
            const auto json = parse_json(*text, std::string(kAssetIndexFile));
            if (json && json->is_object() && string_field(*json, "format") == kAssetIndexFormat) {
                if (const auto list = json->find("files"); list != json->end() && list->is_object()) {
                    exported = true;
                    for (const auto& [path, hash] : list->items()) {
                        if (!valid_path(path) || !hash.is_string() || !is_hash(hash.get_ref<const std::string&>()))
                            continue;
                        if (path == assets::kManifestFile) {
                            manifestHash = hash.get<std::string>();
                        } else if (indexed.size() < kMaxAssets) {
                            indexed.insert(path);
                            assetHashes[path] = hash.get<std::string>();
                        }
                    }
                }
            }
        }
        if (exported) return;
        hashing = std::make_unique<Hashing>();
        for (const std::string& path : fs::list("", true)) {
            if (file_kind(path) != FileKind::Asset || hashing->files.size() >= kMaxAssets) continue;
            const std::int64_t size = fs::file_size(path);
            if (size < 0 || std::uint64_t(size) > kMaxAssetBytes) continue;  // the link never carries it
            hashing->files.push_back({path, size, fs::modified_time(path)});
        }
        hasher = std::thread([h = hashing.get()] { h->run(); });
    }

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
        prepare();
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
            overlay_holds(path, n);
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
        clear_staged();
        incoming.reset();
        refusedIncoming.clear();
        assetsSaid = false;
        calls.clear();
        replies.clear();
        botAbandoned = true;
        state = State::Idle;
        retryAt = Clock::now() + std::chrono::duration_cast<Clock::duration>(std::chrono::duration<double>(retry));
        retry = std::min(retry * 2, kLongestRetry);
        ++url;
    }

    void clear_staged() {
        staged.clear();
        stagedSources.clear();
        stagedBytes = stagedAssetBytes = stagedOld = stagedOldAssets = 0;
        refused = Json::array();
    }

    static std::uint64_t size_in(const std::map<std::string, std::uint64_t>& sizes, const std::string& path) {
        const auto it = sizes.find(path);
        return it == sizes.end() ? 0 : it->second;
    }
    // Every file the link puts in the overlay, or takes out of it (0), is noted here.
    void overlay_holds(const std::string& path, std::uint64_t size) {
        std::uint64_t& holds = overlaySizes[path];
        if (staged.count(path)) stagedOld = stagedOld - holds + size;
        holds = size;
    }
    void asset_holds(const std::string& path, std::uint64_t size) {
        std::uint64_t& holds = assetSizes[path];
        if (staged.count(path)) stagedOldAssets = stagedOldAssets - holds + size;
        assetBytes = assetBytes - holds + size;
        holds = size;
    }
    void stage(const std::string& path, std::optional<std::vector<std::uint8_t>> bytes) {
        const std::uint64_t size = bytes ? bytes->size() : 0;
        stagedBytes += size;
        stagedOld += size_in(overlaySizes, path);
        if (file_kind(path) == FileKind::Asset) {
            stagedAssetBytes += size;
            stagedOldAssets += size_in(assetSizes, path);
        }
        staged[path] = std::move(bytes);
    }
    void unstage(const std::string& path) {
        const auto it = staged.find(path);
        if (it == staged.end()) return;
        const std::uint64_t size = it->second ? it->second->size() : 0;
        stagedBytes -= size;
        stagedOld -= size_in(overlaySizes, path);
        if (file_kind(path) == FileKind::Asset) {
            stagedAssetBytes -= size;
            stagedOldAssets -= size_in(assetSizes, path);
        }
        staged.erase(it);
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
        if (!manifestHash.empty()) files[assets::kManifestFile] = manifestHash;
        const Renderer* renderer = engine.runtime_impl().renderer.get();
        Json have = Json::object({{"type", "have"},
                                  {"files", std::move(files)},
                                  {"assets", true},  // then "haveAssets", when their hashes are known
                                  {"shaderDialect", renderer ? renderer->shader_dialect() : std::string()},
                                  {"scene", engine.runtime_impl().currentScene},
                                  {"platform", options.platform},
                                  {"name", options.name}});
        if (!ref.empty()) have["ref"] = ref;
        if (!send(have)) return;
        if (background) send(Json::object({{"type", "state"}, {"background", true}}));
        send_assets(engine);
    }

    void send_assets(Engine& engine) {
        if (state != State::Linked || assetsSaid || (hashing && !hashing->done)) return;
        if (hashing) {
            if (hasher.joinable()) hasher.join();
            for (auto& [path, hash] : hashing->hashes)
                if (!replaced.count(path)) assetHashes[path] = std::move(hash);
            hashing.reset();
        }
        const Renderer* renderer = engine.runtime_impl().renderer.get();
        const std::string dialect = renderer ? renderer->shader_dialect() : std::string();
        Json files = Json::object();
        for (const auto& [path, hash] : assetHashes) {
            if (files.size() >= kMaxAssets) break;
            // A project folder holds no compiled shaders and the player compiles none: a material without its twin here is
            // left out, so that the computer sends both.
            if (!exported && !dialect.empty() && ends_with(path, ".material.json") &&
                !fs::exists(path + "." + dialect + ".shader"))
                continue;
            files[path] = hash;
        }
        assetsSaid = true;
        send(Json::object({{"type", "haveAssets"}, {"files", std::move(files)}}));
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
            prepare();
            return send_have(engine);
        }
        if (type == "want") return on_want(m.json);
        if (type == "file" || type == "delete") return on_file(m, type == "delete");
        if (type == "chunk") return on_chunk(engine, m);
        if (type == "apply") return apply(engine, m.json);
        if (type == "command") return on_command(m.json);
        if (type == "cancel") return cancel(unsigned_field(m.json, "id"));
        if (type == "commandAck") {
            if (!replies.empty() && replies.front().id == unsigned_field(m.json, "id") && replies.front().unacked > 0)
                --replies.front().unacked;
            return;
        }
        // "ping" (and any type a newer computer adds) is nothing to do: that it arrived is what counts.
    }

    static Json failed(std::uint64_t id, const std::string& code, const std::string& message, const std::string& hint) {
        return Json::object({{"type", "commandResult"},
                             {"id", id},
                             {"ok", false},
                             {"error", Json::object({{"code", code}, {"message", message}, {"hint", hint}})}});
    }

    void on_command(const Json& m) {
        const std::uint64_t id = unsigned_field(m, "id");
        const std::string name = string_field(m, "name");
        const auto args = m.find("args");
        auto refuse = [&](const std::string& code, const std::string& why, const std::string& hint) {
            if (replies.size() > 4 * kMaxCalls) return drop("too many commands from the computer");
            replies.push_back({id, {}, 0, 0, failed(id, code, why, hint)});
        };
        // This device's own list, whatever the computer checked.
        if (!is_device_command(name) || args == m.end() || !args->is_object())
            return refuse("not_allowed", "'" + clipped(name) + "' is not a command a computer may run on a device.",
                          "docs/LIVE_EDITS.md, \"Commands on a device\", lists them.");
        if (name == "game.screenshot" && (args->contains("path") || args->contains("keep")))
            return refuse("not_allowed", "A device writes no picture of its own.",
                          "Leave `path` and `keep` out: the computer writes the file.");
        if (calls.size() + replies.size() + (bot && !botAbandoned ? 1 : 0) >= kMaxCalls)
            return refuse("busy", "The device still has " + std::to_string(kMaxCalls) + " commands to answer.",
                          "Wait for their results before asking for more.");
        calls.push_back({id, name, *args});
    }

    void cancel(std::uint64_t id) {
        std::erase_if(calls, [id](const Call& c) { return c.id == id; });
        std::erase_if(replies, [id](const Reply& r) { return r.id == id; });
        if (bot && botCall == id) botAbandoned = true;
    }

    // What a command made, or the error that too much of it is.
    void answer(std::uint64_t id, const CommandResult& r, std::vector<std::uint8_t> file) {
        Json message = Json::object({{"type", "commandResult"}, {"id", id}, {"ok", r.ok}});
        message[r.ok ? "result" : "error"] = r.ok ? r.result : r.error;
        const std::size_t size = json_text(message).size();
        if (size > kMaxReplyBytes || file.size() > kMaxReplyFileBytes) {
            message = failed(id, "too_large",
                             "The answer is " + std::to_string((std::max(size, file.size()) >> 20) + 1) +
                                 " MB, more than the link carries.",
                             "Ask for less: a filter (`name`, `component`, `limit`), fewer components, or a smaller "
                             "`region` or `zoom` of a picture.");
            file.clear();
        }
        replies.push_back({id, std::move(file), 0, 0, std::move(message)});
    }

    void run_calls(Engine& engine) {
        while (state == State::Linked && !calls.empty()) {
            const Call call = std::move(calls.front());
            calls.pop_front();
            // Tells the computer the game runs frames, so that a long command is not taken for a stopped app.
            if (!send(Json::object({{"type", "commandStarted"}, {"id", call.id}}))) return;
            if (call.name == "play.auto") {
                start_bot(engine, call);
                continue;
            }
            std::vector<std::uint8_t> png;
            CommandResult r;
            {
                const CommandCapabilityScope scope(capability_sets::changes_state());
                const ScreenshotSink pngSink(png);
                r = engine.commands().call(call.name, call.args);
            }
            answer(call.id, r, std::move(png));
        }
    }

    void start_bot(Engine& engine, const Call& call) {
        if (bot && !botAbandoned) {
            replies.push_back({call.id,
                               {},
                               0,
                               0,
                               failed(call.id, "busy", "A play.auto runs on this device already.",
                                      "Wait for its result, or cancel it.")});
            return;
        }
        stop_bot(engine);
        auto started = DeviceBot::start(engine, call.args);
        if (!started.ok()) {
            replies.push_back({call.id,
                               {},
                               0,
                               0,
                               failed(call.id, "invalid_argument", started.error().message, started.error().hint)});
            return;
        }
        bot = std::move(started).value();
        botCall = call.id;
        botAbandoned = false;
    }

    void stop_bot(Engine& engine) {
        if (!bot) return;
        bot->stop(engine);
        bot.reset();
    }

    // The bot looks at the frame that just ran and decides for the next one.
    void pump_bot(Engine& engine) {
        if (bot && botAbandoned) stop_bot(engine);
        if (!bot || !bot->pump(engine)) return;
        CommandResult r;
        r.ok = true;
        r.result = std::move(bot->result);
        answer(botCall, r, std::move(bot->files));
        bot.reset();
    }

    void send_replies() {
        while (state == State::Linked && !replies.empty()) {
            Reply& r = replies.front();
            while (r.sent < r.file.size() && r.unacked < 2) {
                const std::size_t n = std::min(kChunkBytes, r.file.size() - r.sent);
                const Json head =
                    Json::object({{"type", "commandData"}, {"id", r.id}, {"offset", r.sent}, {"total", r.file.size()}});
                if (!send(head, {r.file.data() + r.sent, n})) return;  // drop() took `r` away
                r.sent += n;
                ++r.unacked;
            }
            if (r.sent < r.file.size() || !send(r.message)) return;
            replies.pop_front();
        }
    }

    void set_background(bool now) {
        if (background == now) return;
        background = now;
        if (now) botAbandoned = true;  // no frames run: the computer has stopped waiting
        if (state == State::Linked) send(Json::object({{"type", "state"}, {"background", background}}));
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

    // Whether `bytes` at `path` (which the batch does not hold) still fit beside what the overlay and the batch hold.
    // A file that is replaced counts once, and assets leave codeBytes to the scripts and the data.
    bool fits(const std::string& path, std::uint64_t bytes) const {
        const bool fresh = !staged.count(path);
        const std::uint64_t all =
            fs::overlay_bytes() - stagedOld - (fresh ? size_in(overlaySizes, path) : 0) + stagedBytes + bytes;
        if (all > options.keptBytes + heldBytes) return false;
        if (file_kind(path) != FileKind::Asset) return true;
        const std::uint64_t assets =
            assetBytes - stagedOldAssets - (fresh ? size_in(assetSizes, path) : 0) + stagedAssetBytes + bytes;
        return assets <= options.keptBytes - std::min(options.codeBytes, options.keptBytes);
    }

    std::string no_room(bool asset) const {
        const std::string all = std::to_string(options.keptBytes >> 20) + " MB the link keeps on the device";
        if (!asset) return "it does not fit in the " + all;
        const std::uint64_t most = options.keptBytes - std::min(options.codeBytes, options.keptBytes);
        return "it does not fit: assets may take " + std::to_string(most >> 20) + " MB of the " + all;
    }

    static Json refusal(const std::string& path, const std::string& why) {
        return Json::object({{"path", path}, {"message", clipped(why)}});
    }

    void on_file(const Message& m, bool deletion) {
        const std::string path = string_field(m.json, "path");
        const FileKind kind = carried_kind(path);
        const bool asset = kind == FileKind::Asset;
        if (!asset && !is_sent(kind)) return drop("the computer sent '" + path + "', which never travels");
        unstage(path);
        if (deletion) {
            stage(path, std::nullopt);
        } else {
            if (m.body.size() > kMaxFileBytes) return drop("'" + path + "' is too large");
            if (!fits(path, m.body.size())) {
                // One file too many does not end the link (the overlay outlives it, so it would end again and again):
                // the device keeps the one it had.
                refused.push_back(refusal(path, no_room(asset)));
            } else {
                stage(path, m.body);
                if (const auto also = m.json.find("sources"); asset && also != m.json.end() && also->is_object())
                    for (const auto& [source, hash] : also->items())
                        if (valid_path(source) && hash.is_string() && stagedSources[path].size() < 16)
                            stagedSources[path][source] = hash.get<std::string>();
            }
        }
        if (staged.size() > kMaxFiles + kMaxAssets || (!asset && staged.size() > kMaxFiles))
            return drop("the computer sent more files than the device keeps");
        send(Json::object({{"type", "ack"}, {"path", path}}));
    }

    void on_chunk(Engine& engine, const Message& m) {
        const std::string path = string_field(m.json, "path");
        const std::string hash = string_field(m.json, "hash");
        const std::uint64_t offset = unsigned_field(m.json, "offset"), total = unsigned_field(m.json, "total");
        if (file_kind(path) != FileKind::Asset || m.body.empty() || m.body.size() > kChunkBytes || !is_hash(hash))
            return drop("a piece of '" + path + "' that cannot be one");
        if (offset == 0) {
            incoming.reset();
            refusedIncoming.clear();
            std::string why;
            if (total > kMaxAssetBytes)
                why = "it is larger than the link carries (128 MB)";
            else if (!fits(path, total))
                why = no_room(true);
            if (!why.empty()) {
                refusedIncoming = path;
                send(Json::object(
                    {{"type", "assetResult"}, {"path", path}, {"hash", hash}, {"ok", false}, {"message", why}}));
                return;
            }
            incoming.emplace(Incoming{path, hash, total, {}});
            incoming->bytes.reserve(static_cast<std::size_t>(total));
        } else if (path == refusedIncoming) {
            return;  // sent before our answer arrived
        }
        if (!incoming || incoming->path != path || incoming->hash != hash || incoming->total != total ||
            offset != incoming->bytes.size() || incoming->bytes.size() + m.body.size() > total)
            return drop("the pieces of '" + path + "' do not fit together");
        incoming->bytes.insert(incoming->bytes.end(), m.body.begin(), m.body.end());
        if (incoming->bytes.size() < total) {
            send(Json::object({{"type", "chunkAck"}, {"path", path}, {"hash", hash}}));
            return;
        }
        std::string message;
        if (sha256_hex(incoming->bytes.data(), incoming->bytes.size()) != hash) {
            message = "it changed while it was sent";
        } else {
            Staged one;
            one[path] = std::move(incoming->bytes);
            Json errors = Json::array();
            std::vector<std::string> changed = put_assets(engine, one, errors);
            if (!errors.empty()) message = string_field(errors.front(), "message");
            if (!changed.empty()) {
                assetHashes[path] = hash;
                merge_manifest();
                engine.runtime_impl().reload_asset_file(path);
                FA_INFO("live", "{} from the computer applied", path);
            }
        }
        incoming.reset();
        send(Json::object(
            {{"type", "assetResult"}, {"path", path}, {"hash", hash}, {"ok", message.empty()}, {"message", message}}));
    }

    // Puts the assets in place (no value = a deletion): each is read as the player would before it takes the place of
    // the old one, its converted twins are hidden and what the device has is written down. Returns the paths that
    // changed; `errors` gets the ones kept as they were. merge_manifest() and the reload come after.
    std::vector<std::string> put_assets(Engine& engine, Staged& files, Json& errors) {
        const ImportLimits limits = engine.runtime_impl().project.importLimits;
        std::vector<std::string> order, changed;
        for (const auto& [path, bytes] : files) order.push_back(path);
        // A .gltf reads its .bin and pictures from the files next to it: after them.
        std::stable_partition(order.begin(), order.end(),
                              [](const std::string& p) { return !ends_with(to_lower(p), ".gltf"); });
        for (const std::string& path : order) {
            std::optional<std::vector<std::uint8_t>>& bytes = files[path];
            std::uint64_t size = 0;
            std::string hash;
            if (bytes) {
                if (const Result<void> ok = check_asset(path, *bytes, limits); !ok) {
                    errors.push_back(refusal(path, ok.error().to_string()));
                    continue;
                }
                size = bytes->size();
                hash = sha256_hex(bytes->data(), bytes->size());
            }
            const Result<void> r = bytes ? fs::overlay_put(path, std::move(*bytes)) : fs::overlay_remove(path);
            if (!r) {
                errors.push_back(refusal(path, r.error().to_string()));
                continue;
            }
            overlay_holds(path, size);
            asset_holds(path, size);
            if (hash.empty())
                assetHashes.erase(path);
            else
                assetHashes[path] = hash;
            replaced.insert(path);
            changed.push_back(path);
            // What an export made of the file would be read instead of it (a compressed texture) or beside it.
            if (exported) {
                for (const char* suffix : {".ktx2", ".qoa"}) {
                    const std::string twin = path + suffix;
                    if (!indexed.count(twin) && fs::exists(twin) && fs::overlay_remove(twin)) overlay_holds(twin, 0);
                }
            }
        }
        return changed;
    }

    // assets.json as the game must read it now: the project's import settings, with what only the export knows (where a
    // texture sits in an atlas, the analysis of a clip) kept for the files the computer has not replaced.
    void merge_manifest() {
        if (!sourceManifest && replaced.empty()) return;
        if (!sourceManifest && !shippedManifest) return;
        Json merged = sourceManifest ? *sourceManifest : *shippedManifest;
        if (const auto list = merged.find("assets"); list == merged.end() || !list->is_object())
            merged["assets"] = Json::object();
        Json& entries = merged["assets"];
        if (shippedManifest) {
            if (const auto list = shippedManifest->find("assets");
                list != shippedManifest->end() && list->is_object()) {
                for (const auto& [path, entry] : list->items()) {
                    if (replaced.count(path) || !entry.is_object()) continue;
                    for (const char* key : {"packed", "analysis"}) {
                        const auto value = entry.find(key);
                        if (value == entry.end()) continue;
                        Json& mine = entries[path];
                        if (mine.is_null() || mine.is_object()) mine[key] = *value;
                    }
                }
            }
        }
        for (const std::string& path : replaced) {
            const auto entry = entries.find(path);
            if (entry == entries.end() || !entry->is_object()) continue;
            entry->erase("packed");
            if (!sourceManifest) entry->erase("analysis");
        }
        const std::string text = dump_json(merged);
        if (const Result<void> r = fs::overlay_put(assets::kManifestFile, {text.begin(), text.end()}); !r)
            FA_WARN("live", "{}", r.error().to_string());
        else
            overlay_holds(assets::kManifestFile, text.size());
    }

    // The project's assets.json is merged, not put in place as it is.
    bool take_manifest(Staged& files, Json& errors) {
        const auto it = files.find(assets::kManifestFile);
        if (it == files.end()) return false;
        const std::optional<std::vector<std::uint8_t>> bytes = std::move(it->second);
        files.erase(it);
        if (!bytes) {
            sourceManifest = Json::object({{"format", assets::kManifestFormat}});
            manifestHash.clear();
            return true;
        }
        auto json = parse_json(std::string_view(reinterpret_cast<const char*>(bytes->data()), bytes->size()),
                               assets::kManifestFile);
        if (!json || !json->is_object()) {
            errors.push_back(
                refusal(assets::kManifestFile, json ? "it must be a JSON object" : json.error().to_string()));
            return false;
        }
        sourceManifest = std::move(json.value());
        manifestHash = sha256_hex(bytes->data(), bytes->size());
        return true;
    }

    void apply(Engine& engine, const Json& m) {
        Engine::Impl& I = engine.runtime_impl();
        std::vector<std::string> scripts, tables, reread;
        bool locales = false;
        Json notes = Json::array();
        Json errors = std::move(refused);
        int files = 0;
        // 1. The files, all of them before anything reads them.
        const bool manifest = take_manifest(staged, errors);
        if (manifest) ++files;
        // What the instances of a changed prefab are compared with, loaded before anything of the batch is in place.
        std::map<std::string, std::unique_ptr<PrefabShot>> prefabs;
        for (const auto& [path, bytes] : staged)
            if (file_kind(path) == FileKind::Prefab && bytes)
                if (auto shot = shoot_prefab(engine.world(), path)) prefabs.emplace(path, std::move(shot));
        Staged assetFiles;
        for (auto& [path, bytes] : staged) {
            if (file_kind(path) == FileKind::Asset) {
                assetFiles[path] = std::move(bytes);
                continue;
            }
            const std::uint64_t size = bytes ? bytes->size() : 0;
            const Result<void> r = bytes ? fs::overlay_put(path, std::move(*bytes)) : fs::overlay_remove(path);
            if (!r) {
                notes.push_back(r.error().to_string());
                continue;
            }
            overlay_holds(path, size);
            ++files;
            const FileKind kind = carried_kind(path);
            if (kind == FileKind::Data) reread.push_back(path);
            if (kind == FileKind::Script || kind == FileKind::Data) scripts.push_back(path);
            if (kind == FileKind::Table) tables.push_back(path);
            if (kind == FileKind::Locale) locales = true;
        }
        std::vector<std::string> changed = put_assets(engine, assetFiles, errors);
        files += static_cast<int>(changed.size());
        for (const std::string& path : changed) {
            const auto from = stagedSources.find(path);
            if (from != stagedSources.end())
                for (const auto& [source, hash] : from->second) assetHashes[source] = hash;
            if (fs::exists(path)) reread.push_back(path);  // a deleted asset stays as loaded, as on the computer
        }
        if (manifest || !changed.empty()) merge_manifest();
        clear_staged();
        // 2. What runs, as `factoria run` reloads it.
        for (const std::string& path : reread) I.reload_asset_file(path);
        for (const std::string& path : scripts) I.scripts.reload_module(path);
        if (!tables.empty() && I.dataFilesChanged) I.dataFilesChanged(tables);
        if (locales && I.i18n.enabled()) I.reload_localization();
        PatchOutcome instances;
        for (const auto& [path, before] : prefabs)
            if (const auto after = shoot_prefab(engine.world(), path))
                reapply_prefab(engine.world(), path, *before, *after, instances);
        for (const std::string& n : instances.notes) notes.push_back(n);
        if (instances.changed)
            notes.push_back(std::to_string(instances.changed) + " entities of prefab instances took the change");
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
        const std::uint64_t seq = unsigned_field(m, "seq");
        FA_INFO("live", "{} file(s) from the computer applied", files);
        send(Json::object({{"type", "result"},
                           {"seq", seq},
                           {"files", files},
                           {"scene", scene},
                           {"entities", std::move(counts)},
                           {"notes", std::move(notes)},
                           {"errors", std::move(errors)}}));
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
        pump_bot(engine);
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
        if (state == State::Linked) send_assets(engine);
        if (state == State::Linked) run_calls(engine);
        if (state == State::Linked) send_reports(engine);
        if (state == State::Linked) send_replies();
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

void DeviceLink::set_background(bool background) { impl_->set_background(background); }

bool DeviceLink::linked() const { return impl_->state == Impl::State::Linked; }

}  // namespace fa::live
