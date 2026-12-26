// The live link's server: see fa/tooling/live_host.h. One thread accepts, reads, scans and sends; the only state others
// read is the status it publishes under `publishedMutex`.
#include "fa/tooling/live_host.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <deque>
#include <exception>
#include <filesystem>
#include <map>
#include <optional>
#include <set>
#include <thread>
#include <utility>
#include <vector>

#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/private_file.h"
#include "fa/core/strings.h"
#include "fa/live/files.h"
#include "fa/live/pairing.h"
#include "fa/live/protocol.h"
#include "fa/platform/app.h"
#include "fa/platform/websocket_codec.h"
#include "fa/script/module_path.h"
#include "fa/tooling/live_diff.h"
#include "fa/tooling/net.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/shaders.h"
#include "util.h"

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
constexpr auto kSilentFor = std::chrono::seconds(60);           // a device that says nothing for this long is gone
constexpr auto kSilentWithCommands = std::chrono::minutes(10);  // ... unless it is running a command
constexpr std::uint64_t kInFlightBytes = 16u << 20;             // file bytes sent and not yet acknowledged
constexpr std::size_t kLineBytes = 2000;
constexpr std::size_t kKeptErrors = 20;
constexpr std::size_t kKeptProblems = 20;
constexpr std::uint64_t kBatchAssetBytes = 32u << 20;  // small assets read into memory for one batch
constexpr std::size_t kMaxBotFiles = 256;              // scripts/autoplay.js and what it imports
constexpr int kChunkWindow = 2;                        // pieces of a large asset sent and not yet acknowledged
constexpr std::uint64_t kMaxHeldReplyBytes = 2 * live::kMaxReplyFileBytes;  // answers' files under way, all devices
constexpr std::size_t kListedNotSent = 100;
const char* const kOldDevice = "the app on the device is older than this link: run on the device again";
const char* const kTooLarge = "larger than the link carries (128 MB): run on the device again";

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

// What a script of the bot imports, read again when the file changes: every look of the watcher needs it.
struct BotImports {
    std::uint64_t size = ~std::uint64_t{0};
    stdfs::file_time_type mtime{};
    std::vector<std::string> specifiers;
};

// One project file as the watcher knows it.
struct FileEntry {
    std::uint64_t size = 0;
    stdfs::file_time_type mtime{};
    live::FileKind kind = live::FileKind::Ignored;
    std::string hash;       // of the published version ("" = not published yet)
    std::string candidate;  // a new version seen once; published when the next look finds the same
    Content content;        // the published bytes of a file that travels (null when too large to carry, and for assets)
    std::string snippet;    // a material's shader file
    int missing = 0;
};

struct Item {
    std::string path;
    Content content;  // null = a deletion
    std::string hash;
    bool asset = false;
    std::string version;  // an asset: not sent again in this version when the device keeps the one it had
    std::map<std::string, std::string> sources;  // a compiled twin: the files it was made from, which never travel
};

Item file_item(std::string path, Content content, std::string hash) {
    Item item;
    item.path = std::move(path);
    item.content = std::move(content);
    item.hash = std::move(hash);
    return item;
}

Item asset_item(std::string path, Content content, std::string hash, std::string version) {
    Item item = file_item(std::move(path), std::move(content), std::move(hash));
    item.asset = true;
    item.version = std::move(version);
    return item;
}

// A large asset on its way to one device.
struct Big {
    std::string path, hash;
    std::uint64_t total = 0, sent = 0;
    int unacked = 0;
};

// The compiled twin of one material for one dialect.
struct Twin {
    std::string version;  // of the material and its snippet
    bool pending = false;
    std::string text, error;  // one of them when done; both "" = nothing to send for this dialect
};
struct ShaderJob {
    std::string material, dialect, version;
};

// The shader a material names, as the game reads it ("" = none).
std::string snippet_of(const std::string& material) {
    const Result<Json> json = parse_json(material, "material");
    if (!json || !json->is_object()) return {};
    const std::string shader = live::string_field(*json, "shader");
    return shader.empty() ? std::string() : fs::normalize(shader);
}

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

    bool takesAssets = false, assetsKnown = false;
    std::string dialect;                         // of its shaders
    std::map<std::string, std::string> assets;   // path -> hash of the source of what the device has
    std::map<std::string, std::string> refused;  // path -> the version it kept its old one for
    std::map<std::string, std::string> skipped;  // path -> why it is not sent
    std::optional<Big> big;
    bool compiling = false;  // waits for a shader

    bool background = false;                                     // its app is off the screen
    std::map<std::uint64_t, std::shared_ptr<DeviceCall>> calls;  // sent, not answered
};

void finish(DeviceCall& call, bool ok, Json result, Json error, std::vector<std::uint8_t> file = {}) {
    {
        const std::lock_guard<std::mutex> lock(call.mutex);
        if (call.done) return;
        call.done = true;
        call.ok = ok;
        call.result = std::move(result);
        call.error = std::move(error);
        if (!file.empty()) call.file = std::move(file);
    }
    call.wake.notify_all();
    app_wake("device");  // a window that waits for the answer (the editor) draws the frame that takes it
}

void fail(DeviceCall& call, const std::string& code, const std::string& message, const std::string& hint) {
    finish(call, false, {}, Json::object({{"code", code}, {"message", message}, {"hint", hint}}));
}

void link_lost(DeviceCall& call, const std::string& name) {
    fail(call, "unavailable", "The link to " + name + " was lost before it answered.",
         "devices.list says whether it is linked again; a command it had already started has happened.");
}

void in_background(DeviceCall& call, const std::string& name) {
    fail(call, "unavailable", "The app on " + name + " is in the background, so it runs no frames.",
         "Bring it to the front of the device's screen and try again.");
}

// A command on its way to the server's thread.
struct Request {
    int device = 0;
    std::uint64_t id = 0;
    std::string name;
    Json args;
    std::shared_ptr<DeviceCall> call;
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
    std::map<std::string, BotImports> botImports;  // by script
    std::set<std::string> deleted;                 // seen to disappear since the start
    std::uint64_t generation = 1, keptBytes = 0;
    std::set<std::string> changedAssets;  // since the start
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
    std::vector<LinkedDevice> linkedNow;  // under publishedMutex

    std::mutex requestMutex;
    std::vector<Request> requests;  // under requestMutex
    std::uint64_t nextCall = 1;     // under requestMutex
    bool closed = false;            // under requestMutex: the thread takes no more

    // Shaders are compiled on a thread of their own, so that scripts and scenes do not wait for them.
    std::thread compiler;
    std::mutex shaderMutex;
    std::condition_variable shaderWake;
    std::deque<ShaderJob> shaderJobs;                           // under shaderMutex
    std::map<std::pair<std::string, std::string>, Twin> twins;  // {material, dialect}; under shaderMutex
    bool shadersDone = false;                                   // under shaderMutex: one finished

    void stop_threads() {
        stopping = true;
        if (thread.joinable()) thread.join();  // first: only it queues shader jobs
        {
            const std::lock_guard<std::mutex> lock(shaderMutex);
            shaderJobs.clear();
        }
        shaderWake.notify_all();
        if (compiler.joinable()) compiler.join();
    }

    ~Impl() {
        stop_threads();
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
        e.snippet.clear();
        if (e.kind == live::FileKind::Asset && ends_with(path, ".material.json")) e.snippet = snippet_of(bytes);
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
            changedAssets.insert(path);
        } else if (e.kind == live::FileKind::Config) {
            restartNeeded = true;
            FA_WARN("live", "factoria.json changed: the player reads it at start, so start it again (not sent)");
        }
    }

    // scripts/autoplay.js and what it imports. The export leaves the bot out, and may leave out what it uses, and a
    // play.auto on a device needs all of it.
    std::vector<std::string> bot_files() {
        const auto exists = [this](const std::string& p) {
            std::error_code ec;
            return live::valid_path(p) && stdfs::is_regular_file(fs::os_path(dir / fs::path_from_utf8(p)), ec);
        };
        std::vector<std::string> out;
        const auto add = [&out](const std::string& p) {
            if (out.size() < kMaxBotFiles && std::find(out.begin(), out.end(), p) == out.end()) out.push_back(p);
        };
        if (exists("scripts/autoplay.js")) add("scripts/autoplay.js");
        for (std::size_t i = 0; i < out.size(); ++i) {
            const std::string from = out[i];  // a copy: add() moves the strings
            if (!ends_with(from, ".js") && !ends_with(from, ".mjs")) continue;
            const stdfs::path file = dir / fs::path_from_utf8(from);
            std::error_code ec, timeError;
            const std::uint64_t size = stdfs::file_size(fs::os_path(file), ec);
            const auto mtime = stdfs::last_write_time(fs::os_path(file), timeError);
            if (ec || timeError || size > live::kMaxFileBytes) continue;
            BotImports& imports = botImports[from];
            if (imports.size != size || imports.mtime != mtime) {
                const std::optional<std::string> source = tooling_detail::read_file(file);
                if (!source) continue;
                imports = {size, mtime, scan_imports(*source).specifiers};
            }
            for (const std::string& spec : imports.specifiers) {
                const Result<std::string> named = resolve_module_path(from, spec, exists);
                if (!named) continue;
                const std::string target = module_file_of(*named);
                if (target.find('*') == std::string::npos) {
                    if (exists(target)) add(target);
                    continue;
                }
                const std::size_t slash = target.rfind('/');
                const std::string folder = slash == std::string::npos ? "" : target.substr(0, slash + 1);
                std::vector<std::string> matches;
                stdfs::directory_iterator it(fs::os_path(dir / fs::path_from_utf8(folder)), ec), end;
                for (; !ec && it != end; it.increment(ec)) {
                    const std::string match = folder + fs::path_to_utf8(it->path().filename());
                    if (glob_match(target, match) && exists(match)) matches.push_back(match);
                }
                std::sort(matches.begin(), matches.end());
                for (const std::string& match : matches) add(match);
            }
        }
        return out;
    }

    void scan(bool first) {
        std::string feedback = "ENGINE_FEEDBACK.json";
        std::set<std::string> present;
        std::error_code ec;
        std::size_t carried = 0, assetCount = 0;
        const auto now = stdfs::file_time_type::clock::now();
        std::vector<std::string> listed;  // UTF-8
        for (const std::string& native : export_detail::list_game_files(dir, feedback))
            listed.push_back(fs::path_to_utf8(stdfs::path(native)));
        const std::vector<std::string> bot = bot_files();
        const std::set<std::string> known(listed.begin(), listed.end());
        for (const std::string& path : bot)
            if (!known.count(path)) listed.push_back(path);
        for (const std::string& path : listed) {
            if (stopping) return;
            const stdfs::path relative = fs::path_from_utf8(path);
            const bool ofBot = std::find(bot.begin(), bot.end(), path) != bot.end();
            const live::FileKind kind = ofBot ? live::carried_kind(path) : live::file_kind(path);
            if (kind == live::FileKind::Ignored) continue;
            if (live::is_sent(kind) && ++carried > live::kMaxFiles) {
                problem("more than 10000 scripts and data files: the rest are not sent");
                present.insert(path);  // one that was carried before is not gone
                continue;
            }
            if (kind == live::FileKind::Asset && ++assetCount > live::kMaxAssets) {
                problem("more than 10000 assets: the rest are not sent");
                present.insert(path);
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
            const bool keep =
                live::is_sent(kind) || (kind == live::FileKind::Asset && ends_with(path, ".material.json"));
            const std::optional<std::string> hash = hash_file(dir / relative, keep ? &bytes : nullptr);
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
            if (live::is_sent(it->second.kind) || it->second.kind == live::FileKind::Asset) deleted.insert(it->first);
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
            if (item.content) {
                Json head = Json::object({{"type", "file"}, {"path", item.path}});
                if (!item.sources.empty()) head["sources"] = item.sources;
                send(c, head, *item.content);
            } else {
                send(c, Json::object({{"type", "delete"}, {"path", item.path}}));
            }
            c.queue.pop_front();
        }
        if (c.queue.empty() && c.phase == Phase::Sending) {
            c.phase = Phase::Waiting;
            send(c, Json::object({{"type", "apply"}, {"seq", ++c.seq}, {"scenes", c.applyScenes}}));
        }
    }

    // One scene at a time: each answer may be as large as a file, and a device's answers are not acknowledged.
    void want_next(Connection& c) { send(c, Json::object({{"type", "want"}, {"path", *c.wanted.begin()}})); }

    // ---- assets -------------------------------------------------------------------------------------------------------

    // The file's bytes when they are still the version the watcher published.
    Content read_asset(const std::string& path, const std::string& hash) {
        std::string bytes;
        const std::optional<std::string> now = hash_file(dir / fs::path_from_utf8(path), &bytes);
        if (!now || *now != hash) return nullptr;  // being written: the next look finds it
        return std::make_shared<const std::string>(std::move(bytes));
    }

    void compile_loop() {
        for (;;) {
            ShaderJob job;
            {
                std::unique_lock<std::mutex> lock(shaderMutex);
                shaderWake.wait(lock, [this] { return stopping || !shaderJobs.empty(); });
                if (stopping) return;
                job = std::move(shaderJobs.front());
                shaderJobs.pop_front();
            }
            Twin twin;
            twin.version = job.version;
            try {
                ShaderCompileOptions compile;
                compile.dialects = {job.dialect};
                const Result<ShaderCompileResult> r = compile_material(options.projectDir, job.material, compile);
                if (!r) {
                    twin.error = r.error().to_string();
                } else if (!r->errors.empty()) {
                    twin.error = r->errors.front().to_string();
                } else if (const auto made = r->twins.find(job.dialect); made != r->twins.end()) {
                    twin.text = made->second.dump();
                }
            } catch (const std::exception& e) {
                twin.error = e.what();
            }
            const std::lock_guard<std::mutex> lock(shaderMutex);
            twins[{job.material, job.dialect}] = std::move(twin);
            shadersDone = true;
        }
    }

    // The compiled twin of this version, or nothing while it is being made.
    std::optional<Twin> twin_of(const std::string& material, const std::string& dialect, const std::string& version) {
        {
            const std::lock_guard<std::mutex> lock(shaderMutex);
            Twin& twin = twins[{material, dialect}];
            if (twin.version == version) return twin.pending ? std::nullopt : std::optional<Twin>(twin);
            twin = Twin{};
            twin.version = version;
            twin.pending = true;
            shaderJobs.push_back({material, dialect, version});
        }
        if (!compiler.joinable()) compiler = std::thread([this] { compile_loop(); });
        shaderWake.notify_all();
        return std::nullopt;
    }

    // A material travels with the compiled form of its shader: the device cannot compile one.
    void material_changes(Connection& c, const std::string& path, const FileEntry& e, std::vector<Item>& out) {
        std::string snippetHash;
        if (!e.snippet.empty()) {
            const auto it = files.find(e.snippet);
            if (it != files.end()) snippetHash = it->second.hash;
        }
        const auto has = c.assets.find(path);
        bool stale = has == c.assets.end() || has->second != e.hash;
        if (!snippetHash.empty()) {
            const auto snippet = c.assets.find(e.snippet);
            stale = stale || snippet == c.assets.end() || snippet->second != snippetHash;
        }
        if (!stale) return solved(path);
        const std::string version = e.hash + snippetHash;
        if (const auto no = c.refused.find(path); no != c.refused.end() && no->second == version) return;
        Twin twin;
        if (!e.snippet.empty()) {
            const std::vector<std::string>& dialects = shader_dialects_all();
            if (std::find(dialects.begin(), dialects.end(), c.dialect) == dialects.end()) {
                c.skipped[path] = "the device did not say which shaders it draws with";
                return;
            }
            std::optional<Twin> made = twin_of(path, c.dialect, version);
            if (!made) {
                c.compiling = true;
                return;
            }
            if (!made->error.empty())
                return problem("not sent, its shader does not compile: " + clean(made->error), path);
            twin = std::move(*made);
        }
        const Content content = read_asset(path, e.hash);
        if (!content) return;
        solved(path);
        out.push_back(asset_item(path, content, e.hash, version));
        if (!twin.text.empty()) {
            Item item = asset_item(path + "." + c.dialect + ".shader",
                                   std::make_shared<const std::string>(std::move(twin.text)), "", version);
            if (!snippetHash.empty()) item.sources[e.snippet] = snippetHash;
            out.push_back(std::move(item));
        } else if (!snippetHash.empty()) {
            out.back().sources[e.snippet] = snippetHash;
        }
    }

    void pump_big(Connection& c) {
        while (!c.dead && c.big && c.big->sent < c.big->total && c.big->unacked < kChunkWindow) {
            Big& big = *c.big;
            // Open only while a piece is read: on Windows an open file makes a save by rename fail. A file that changes
            // between two pieces no longer matches its hash at the device.
            std::string piece(
                static_cast<std::size_t>(std::min<std::uint64_t>(live::kChunkBytes, big.total - big.sent)), '\0');
            if (!read_piece(big, piece)) {
                c.big.reset();  // gone or shorter than it was: the watcher finds the new version
                return;
            }
            const Json head = Json::object({{"type", "chunk"},
                                            {"path", big.path},
                                            {"offset", big.sent},
                                            {"total", big.total},
                                            {"hash", big.hash}});
            big.sent += piece.size();
            ++big.unacked;
            send(c, head, piece);
        }
    }

    bool read_piece(const Big& big, std::string& piece) const {
        fs::ReadStream in(fs::os_path(dir / fs::path_from_utf8(big.path)), std::ios_base::binary);
        if (!in || !in.seekg(static_cast<std::streamoff>(big.sent))) return false;
        in.read(piece.data(), static_cast<std::streamsize>(piece.size()));
        return static_cast<std::size_t>(in.gcount()) == piece.size();
    }

    // The large assets travel on their own, one at a time, so that scripts and scenes do not wait behind them.
    void start_big(Connection& c, const std::string& path, const FileEntry& e) {
        Big big;
        big.path = path;
        big.hash = e.hash;
        big.total = e.size;
        c.big = std::move(big);
        pump_big(c);
    }

    // The assets the device lacks: the small ones join the batch, the next large one starts.
    void asset_changes(Connection& c, std::vector<Item>& out) {
        if (c.big) {
            const auto it = files.find(c.big->path);
            if (it == files.end() || it->second.hash != c.big->hash) c.big.reset();
        }
        std::uint64_t batch = 0;
        for (const auto& [path, e] : files) {
            // A shader source travels as the compiled twin of its materials.
            if (e.kind != live::FileKind::Asset || e.hash.empty() || ends_with(path, ".glsl")) continue;
            if (ends_with(path, ".material.json")) {
                material_changes(c, path, e, out);
                continue;
            }
            if (const auto has = c.assets.find(path); has != c.assets.end() && has->second == e.hash) {
                solved(path);
                continue;
            }
            if (const auto no = c.refused.find(path); no != c.refused.end() && no->second == e.hash) continue;
            if (e.size > live::kMaxAssetBytes) {
                c.skipped[path] = kTooLarge;
            } else if (e.size > live::kChunkBytes) {
                if (!c.big) start_big(c, path, e);
            } else if (batch + e.size <= kBatchAssetBytes) {  // the rest goes with the next batch
                if (const Content content = read_asset(path, e.hash)) {
                    batch += content->size();
                    out.push_back(asset_item(path, content, e.hash, e.hash));
                }
            }
        }
        for (const std::string& path : deleted)
            if (live::file_kind(path) == live::FileKind::Asset && !ends_with(path, ".glsl") && c.assets.count(path))
                out.push_back(asset_item(path, nullptr, "", ""));
    }

    // What the device lacks, sent as one batch that it applies at once.
    void sync(Connection& c) {
        if (!c.listed || c.phase != Phase::Idle) return;
        c.stale = false;
        c.seenGeneration = generation;
        c.compiling = false;
        c.skipped.clear();
        if (!c.takesAssets)
            for (const std::string& path : changedAssets) c.skipped[path] = kOldDevice;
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
            changed.push_back(file_item(path, e.content, e.hash));
        }
        if (!c.wanted.empty()) {
            c.phase = Phase::Wanting;
            want_next(c);
            return;
        }
        for (const std::string& path : deleted)
            if (c.manifest.count(path)) changed.push_back(file_item(path, nullptr, ""));
        if (c.takesAssets && c.assetsKnown) asset_changes(c, changed);

        c.applyScenes = Json::array();
        c.batch.clear();
        std::size_t patchBytes = 0;
        for (Item& item : changed) {
            if (item.content && !item.asset && files.at(item.path).kind == live::FileKind::Scene) {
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
        const auto takes = m.find("assets");
        c.takesAssets = takes != m.end() && takes->is_boolean() && takes->get<bool>();
        c.assetsKnown = false;
        c.dialect = clean(live::string_field(m, "shaderDialect"), 32);
        c.assets.clear();
        c.refused.clear();
        c.skipped.clear();
        c.big.reset();
        c.phase = Phase::Idle;
        c.listed = true;
        c.stale = true;
        FA_INFO("live", "{} ({}) is linked", c.name, c.platform);
        return true;
    }

    bool on_have_assets(Connection& c, const Json& m) {
        const auto list = m.find("files");
        if (!c.takesAssets || list == m.end() || !list->is_object() || list->size() > live::kMaxAssets) return false;
        for (const auto& [path, hash] : list->items()) {
            if (!live::valid_path(path) || !hash.is_string() || !is_hash(hash.get_ref<const std::string&>()))
                return false;
            c.assets[path] = hash.get<std::string>();
        }
        c.assetsKnown = true;
        c.stale = true;
        return true;
    }

    // The device keeps the file it had: say why, once, and do not send this version again.
    void refused_by(Connection& c, const std::string& path, const std::string& version, const std::string& why) {
        c.refused[path] = version;
        problem(c.name + ": " + path + " was not taken: " + clean(why), path);
    }

    void on_message(Connection& c, const live::Message& m) {
        const std::string type = live::string_field(m.json, "type");
        if (type == "have") {
            if (!on_have(c, m.json)) c.dead = true;
        } else if (type == "haveAssets") {
            if (!c.listed || !on_have_assets(c, m.json)) c.dead = true;
        } else if (type == "commandStarted" || type == "commandData" || type == "commandResult") {
            on_call(c, type, m);
        } else if (type == "state") {
            const auto background = m.json.find("background");
            if (background == m.json.end() || !background->is_boolean()) return;
            c.background = background->get<bool>();
            if (!c.background) return;
            // Nothing runs there now, and what waits must not run when the app comes back.
            for (auto& [id, call] : c.calls) {
                send(c, Json::object({{"type", "cancel"}, {"id", id}}));
                in_background(*call, c.name);
            }
            c.calls.clear();
        } else if (type == "chunkAck") {
            // The hash says which version is meant: an answer about the one before may still be on its way.
            if (!c.big || c.big->path != live::string_field(m.json, "path") ||
                c.big->hash != live::string_field(m.json, "hash"))
                return;
            c.big->unacked = std::max(0, c.big->unacked - 1);
            pump_big(c);
        } else if (type == "assetResult") {
            const std::string path = live::string_field(m.json, "path");
            if (!c.big || c.big->path != path || c.big->hash != live::string_field(m.json, "hash")) return;
            const auto ok = m.json.find("ok");
            if (ok != m.json.end() && ok->is_boolean() && ok->get<bool>()) {
                c.assets[path] = c.big->hash;
                solved(path);
                FA_INFO("live", "{}: {} applied", c.name, path);
            } else {
                refused_by(c, path, c.big->hash, live::string_field(m.json, "message"));
            }
            c.big.reset();
            c.stale = true;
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
            std::map<std::string, std::string> kept;  // what the device did not take: path -> why
            if (auto list = m.json.find("errors"); list != m.json.end() && list->is_array())
                for (const Json& e : *list)
                    if (e.is_object()) kept[live::string_field(e, "path")] = live::string_field(e, "message");
            for (const Item& item : c.batch) {
                // What was said about the version this one replaces; the new one's errors come after this result.
                for (auto e = c.errors.begin(); e != c.errors.end();)
                    if ((*e)["file"] == item.path)
                        e = c.errors.erase(e);
                    else
                        ++e;
                if (const auto no = kept.find(item.path); no != kept.end()) {
                    if (item.asset) {
                        refused_by(c, item.path, item.version, no->second);
                    } else {
                        c.rejected[item.path] = {item.hash, generation};
                        problem(c.name + ": " + item.path + " was not taken: " + clean(no->second), item.path);
                    }
                    continue;
                }
                if (item.asset) {
                    if (!item.content)
                        c.assets.erase(item.path);
                    else if (!item.hash.empty())
                        c.assets[item.path] = item.hash;
                    for (const auto& [source, hash] : item.sources) c.assets[source] = hash;
                } else if (item.content) {
                    c.manifest[item.path] = item.hash;
                    if (files.count(item.path) && files.at(item.path).kind == live::FileKind::Scene)
                        c.shadows[item.path] = item.content;
                } else {
                    c.manifest.erase(item.path);
                    c.shadows.erase(item.path);
                }
            }
            // A twin the device did not take: its material must go again with it.
            for (const Item& item : c.batch)
                if (item.asset && kept.count(item.path) && ends_with(item.path, ".shader"))
                    for (const Item& other : c.batch)
                        if (other.asset && other.version == item.version) {
                            c.assets.erase(other.path);
                            c.refused[other.path] = other.version;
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

    // ---- commands ----------------------------------------------------------------------------------------------------

    void on_call(Connection& c, const std::string& type, const live::Message& m) {
        const auto idField = m.json.find("id");
        if (idField == m.json.end() || !idField->is_number_unsigned()) return;
        const auto it = c.calls.find(idField->get<std::uint64_t>());
        if (it == c.calls.end()) return;  // cancelled, or given up on
        DeviceCall& call = *it->second;
        if (type == "commandStarted") {
            {
                const std::lock_guard<std::mutex> lock(call.mutex);
                call.started = true;
            }
            call.wake.notify_all();
            return;
        }
        if (type == "commandData") {
            const auto offset = m.json.find("offset"), total = m.json.find("total");
            {
                const std::lock_guard<std::mutex> lock(call.mutex);
                if (offset == m.json.end() || total == m.json.end() || !offset->is_number_unsigned() ||
                    !total->is_number_unsigned() || offset->get<std::uint64_t>() != call.file.size() ||
                    total->get<std::uint64_t>() > live::kMaxReplyFileBytes ||
                    call.file.size() + m.body.size() > total->get<std::uint64_t>() ||
                    // What expect_file() counted is what the first piece announced: a later one may not raise it.
                    (!call.file.empty() && total->get<std::uint64_t>() != call.announced)) {
                    c.dead = true;  // not a picture any more: the link is not to be trusted with the next piece
                    return;
                }
            }
            if (call.file.empty() && !expect_file(call, total->get<std::uint64_t>())) {
                fail(call, "busy", "The devices are already sending as many pictures as this computer holds at once.",
                     "Ask for fewer pictures at a time: run the command again when the others have answered.");
                send(c, Json::object({{"type", "cancel"}, {"id", it->first}}));
                c.calls.erase(it);
                return;
            }
            {
                const std::lock_guard<std::mutex> lock(call.mutex);
                call.file.insert(call.file.end(), m.body.begin(), m.body.end());
            }
            send(c, Json::object({{"type", "commandAck"}, {"id", it->first}}));
            return;
        }
        const auto ok = m.json.find("ok");
        const bool succeeded = ok != m.json.end() && ok->is_boolean() && ok->get<bool>();
        const auto value = m.json.find(succeeded ? "result" : "error");
        Json body = value != m.json.end() ? *value : Json();
        if (live::json_text(body).size() > live::kMaxReplyBytes)
            fail(call, "too_large", "The device's answer is larger than the link carries.", "Ask for less.");
        else if (succeeded)
            finish(call, true, std::move(body), {});
        else
            finish(call, false, {}, std::move(body));
        c.calls.erase(it);
    }

    // Whether `bytes` more of answers' files fit beside the ones announced and not finished: a device may have kMaxCalls
    // answers of kMaxReplyFileBytes under way, and several devices may be linked.
    bool expect_file(DeviceCall& call, std::uint64_t bytes) {
        std::uint64_t held = 0;
        for (const auto& c : connections)
            for (const auto& [id, other] : c->calls)
                if (other.get() != &call) held += other->announced;
        if (held + bytes > kMaxHeldReplyBytes) return false;
        call.announced = bytes;
        return true;
    }

    Connection* linked_to(int id) {
        for (auto& c : connections)
            if (c->id == id && c->listed && !c->dead) return c.get();
        return nullptr;
    }

    void send_calls() {
        std::vector<Request> taken;
        {
            const std::lock_guard<std::mutex> lock(requestMutex);
            taken.swap(requests);
        }
        for (Request& r : taken) {
            Connection* c = linked_to(r.device);
            if (!c) {
                fail(*r.call, "unavailable", "That device is not linked any more.",
                     "devices.list names the ones that are.");
            } else if (c->background) {
                in_background(*r.call, c->name);
            } else if (c->calls.size() >= live::kMaxCalls) {
                fail(*r.call, "busy",
                     c->name + " has not answered " + std::to_string(live::kMaxCalls) + " commands yet.",
                     "Wait for their results before asking for more.");
            } else {
                Json message =
                    Json::object({{"type", "command"}, {"id", r.id}, {"name", r.name}, {"args", std::move(r.args)}});
                if (live::json_text(message).size() > live::kMaxReplyBytes) {
                    fail(*r.call, "too_large", "The arguments are larger than the link carries.",
                         "Send less at once, e.g. several smaller calls.");
                    continue;
                }
                c->calls[r.id] = r.call;
                send(*c, message);
            }
        }
        for (auto& c : connections)
            for (auto it = c->calls.begin(); it != c->calls.end();) {
                if (!it->second->cancelled.load()) {
                    ++it;
                    continue;
                }
                send(*c, Json::object({{"type", "cancel"}, {"id", it->first}}));
                it = c->calls.erase(it);
            }
    }

    // After the thread ended: whoever waits is told.
    void abandon_calls() {
        const std::lock_guard<std::mutex> lock(requestMutex);
        closed = true;
        for (Request& r : requests) fail(*r.call, "unavailable", "project.live was stopped.", "Start it again.");
        requests.clear();
        for (auto& c : connections) {
            for (auto& [id, call] : c->calls)
                fail(*call, "unavailable", "project.live was stopped.", "Start it again.");
            c->calls.clear();
        }
    }

    void publish_status() {
        Json devices = Json::array();
        std::vector<LinkedDevice> listed;
        std::map<std::string, std::string> skipped;
        for (const auto& c : connections) {
            if (!c->listed || c->dead) continue;
            skipped.insert(c->skipped.begin(), c->skipped.end());
            const bool synced = c->phase == Phase::Idle && !c->stale && c->seenGeneration == generation && !c->big &&
                                !c->compiling && (!c->takesAssets || c->assetsKnown);
            Json device = Json::object({{"id", c->id},
                                        {"name", c->name},
                                        {"platform", c->platform},
                                        {"scene", c->scene},
                                        {"state", synced ? "upToDate" : "sending"},
                                        {"lastResult", c->lastResult},
                                        {"scriptErrors", c->errors}});
            if (!c->ref.empty()) device["ref"] = c->ref;
            devices.push_back(std::move(device));
            listed.push_back({c->id, c->ref, c->name, c->platform, c->background});
        }
        Json lines = Json::array();
        for (const auto& p : problems) lines.push_back(p.second);
        Json notSent = Json::array();
        for (const auto& [path, reason] : skipped) {
            if (notSent.size() >= kListedNotSent) break;
            notSent.push_back(Json::object({{"path", path}, {"reason", reason}}));
        }
        std::lock_guard<std::mutex> lock(publishedMutex);
        published["devices"] = std::move(devices);
        linkedNow = std::move(listed);
        published["notSent"] = std::move(notSent);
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
                // A device in the middle of a command answers nothing: it gets longer before it counts as gone.
                if (c->proven && now - c->heard > (c->calls.empty() ? kSilentFor : kSilentWithCommands)) c->dead = true;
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
            {
                const std::lock_guard<std::mutex> lock(shaderMutex);
                if (std::exchange(shadersDone, false)) ++generation;
            }
            for (auto& c : connections)
                if (!c->dead && (c->stale || c->seenGeneration != generation)) sync(*c);
            send_calls();
            for (auto it = connections.begin(); it != connections.end();) {
                if (!(*it)->dead) {
                    ++it;
                    continue;
                }
                if ((*it)->listed) FA_INFO("live", "{} is no longer linked", (*it)->name);
                for (auto& [id, call] : (*it)->calls) link_lost(*call, (*it)->name);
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
        old->stop_threads();
        old->abandon_calls();
    }
}

std::vector<LinkedDevice> LiveHost::linked() const {
    const std::shared_ptr<Impl> impl = current();
    if (!impl) return {};
    const std::lock_guard<std::mutex> lock(impl->publishedMutex);
    return impl->linkedNow;
}

std::shared_ptr<DeviceCall> LiveHost::call(int device, const std::string& name, Json args) {
    auto call = std::make_shared<DeviceCall>();
    const std::shared_ptr<Impl> impl = current();
    bool taken = false;
    if (impl) {
        const std::lock_guard<std::mutex> lock(impl->requestMutex);
        if (!impl->closed) {
            impl->requests.push_back({device, impl->nextCall++, name, std::move(args), call});
            taken = true;
        }
    }
    if (!taken)
        fail(*call, "unavailable", "project.live is not running in this process.",
             "Call project.live first, in a process that stays alive (factoria session, factoria mcp or the editor).");
    return call;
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
