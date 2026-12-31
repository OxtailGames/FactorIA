#include "fa/tooling/file_document.h"
#include "fa/tooling/window_runtime.h"

#include <algorithm>
#include <chrono>
#include <condition_variable>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <format>
#include <map>
#include <mutex>
#include <string_view>
#include <thread>
#include <utility>
#include <vector>

#include <quickjs.h>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/js_capability_scan.h"
#include "fa/core/log.h"
#include "fa/core/perf.h"
#include "fa/core/strings.h"
#include "fa/core/thread_stack.h"
#include "fa/script/window_support.h"
#include "fa/tooling/project_keys.h"

namespace fa {

bool window_id_ok(std::string_view id) {
    return !id.empty() && id.size() <= 64 && std::all_of(id.begin(), id.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-' ||
               c == '.';
    });
}

namespace {

// The first line of `source` from 1 that holds `token` as a quoted string, or as a key when `asKey`; of several, the one
// closest to the line `near`. 0: none.
int line_of(std::string_view source, const std::string& token, bool asKey, int closeTo) {
    if (token.empty()) return 0;
    const auto word = [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '$';
    };
    int best = 0, line = 1;
    std::size_t counted = 0;
    for (std::size_t at = source.find(token); at != std::string_view::npos; at = source.find(token, at + 1)) {
        const char before = at > 0 ? source[at - 1] : ' ';
        std::size_t end = at + token.size();
        const char after = end < source.size() ? source[end] : ' ';
        const bool quoted = (before == '"' || before == '\'' || before == '`') && after == before;
        bool key = false;
        if (asKey && !quoted && !word(before)) {
            while (end < source.size() && source[end] == ' ') ++end;
            key = end < source.size() && source[end] == ':';
        }
        if (!quoted && !key) continue;
        line += int(std::count(source.begin() + std::ptrdiff_t(counted), source.begin() + std::ptrdiff_t(at), '\n'));
        counted = at;
        if (best == 0 || std::abs(line - closeTo) < std::abs(best - closeTo)) best = line;
        if (closeTo <= 0 || line >= closeTo) break;  // what follows is further
    }
    return best;
}

}  // namespace

int window_error_line(std::string_view source, const Json& tree, std::string_view pointer) {
    std::vector<std::string> parts;
    for (std::size_t at = 0; at < pointer.size() && pointer[at] == '/';) {
        const std::size_t next = pointer.find('/', at + 1);
        std::string part(pointer.substr(at + 1, next == std::string_view::npos ? next : next - at - 1));
        for (std::size_t esc = part.find('~'); esc != std::string::npos && esc + 1 < part.size();
             esc = part.find('~', esc + 1))
            part.replace(esc, 2, part[esc + 1] == '1' ? "/" : "~");
        parts.push_back(std::move(part));
        at = next == std::string_view::npos ? pointer.size() : next;
    }
    const Json* node = &tree;
    std::size_t i = 0;
    while (i + 1 < parts.size() && parts[i] == "children" && node->is_object() && node->contains("children") &&
           (*node)["children"].is_array()) {
        const std::size_t n = std::size_t(std::strtoull(parts[i + 1].c_str(), nullptr, 10));
        if (n >= (*node)["children"].size()) break;
        node = &(*node)["children"][n];
        i += 2;
    }
    if (!node->is_object()) return 0;
    const auto text = [node](const char* key) {
        const auto it = node->find(key);
        return it != node->end() && it->is_string() ? it->get<std::string>() : std::string();
    };
    const std::string id = text("id"), kind = text("kind"), name = text("name");
    const int anchor = line_of(source, id, false, 0);
    const std::string first = i < parts.size() ? parts[i] : std::string();
    int found = 0;
    if (first == "props" && i + 1 < parts.size())
        found = line_of(source, parts[i + 1], true, anchor);
    else if (first == "kind" || first.empty())
        found = line_of(source, kind, false, anchor);
    else if (first == "id")
        found = line_of(source, id.empty() ? (name.empty() ? kind : name) : id, false, 0);
    else
        found = line_of(source, first, true, anchor);
    return found != 0 ? found : anchor;
}

std::string WindowFault::text() const {
    std::string out = where.empty() ? message : where + ": " + message;
    if (!hint.empty()) out += (out.ends_with('.') ? " " : ". ") + hint;
    return out;
}

namespace {

constexpr std::size_t kThreadStack = std::size_t(4) << 20;
constexpr std::size_t kScriptStack = std::size_t(2) << 20;
constexpr std::int64_t kMaxRowCount = 10'000'000;
constexpr std::int64_t kFirstRows = 200;  // asked before the list has said which rows are in sight
constexpr std::size_t kMaxModules = 64;
constexpr std::size_t kMaxModuleBytes = std::size_t(1) << 20;
constexpr auto kQuitWait = std::chrono::milliseconds(100);
constexpr std::size_t kMaxHandlers = 1000;  // keys of `on` looked at for mistakes
constexpr std::size_t kMaxWarnings = 8;

// call(name, args) over the native one, and console. Its value is what ctx.call is.
constexpr const char* kPrelude = R"js(
(function (native) {
  "use strict";
  const parse = JSON.parse, stringify = JSON.stringify;
  const call = (name, args) => {
    const r = parse(native.call(String(name), stringify(args === undefined ? {} : args)));
    if (!r.ok) {
      const e = new Error(r.message);
      e.name = "CommandError";
      e.hint = r.hint;
      throw e;
    }
    return r.result;
  };
  globalThis.fa = Object.freeze({ call });
  const log = (level) => (...a) =>
    native.log(level, a.map((x) => (typeof x === "string" ? x : String(stringify(x)))).join(" "));
  globalThis.console = Object.freeze({ log: log("info"), info: log("info"), debug: log("info"),
                                       warn: log("warn"), error: log("error") });
  const post = (id, value) => native.post(String(id), stringify(value === undefined ? null : value));
  return { call, post };
})
)js";

// What a control has beside a window's ctx. A write shows in ctx.values at once; the next context has the truth.
// A scene file's: ctx.set writes the field of every selected entity the file is for, or of the one `of` names (a handle's
// own). What it wrote is put in ctx too, so that the draw that follows shows it.
constexpr const char* kScenePrelude = R"js(
(function (ctx, call) {
  "use strict";
  ctx.set = (field, value, of) => {
    const args = { field: String(field), value: value === undefined ? null : value };
    if (of && of.id !== undefined) args.id = String(of.id);
    if (of && of.component !== undefined) args.component = String(of.component);
    const done = call("inspector.set", args);
    if (done && done.dropped) return;
    for (const e of ctx.entities || []) {
      if ((args.id === undefined ? e.selected : e.id === args.id) && e.values) e.values[field] = value;
    }
    if (args.id === undefined && ctx.values) ctx.values[field] = value;
  };
})
)js";

constexpr const char* kControlPrelude = R"js(
(function (ctx, call) {
  "use strict";
  const write = (field, value, preview) => {
    const done = call("inspector.set", { field: String(field), value: value === undefined ? null : value, preview });
    if (done && done.dropped) return;
    if (ctx.values) ctx.values[field] = value;
    if (ctx.mixed) ctx.mixed = ctx.mixed.filter((f) => f !== field);
  };
  ctx.set = (field, value) => write(field, value, false);
  ctx.preview = (field, value) => write(field, value, true);
})
)js";

// A JSValue that is freed with its holder.
class Val {
public:
    Val() = default;
    Val(JSContext* ctx, JSValue v) : ctx_(ctx), v_(v) {}
    Val(Val&& o) noexcept : ctx_(o.ctx_), v_(o.v_) { o.ctx_ = nullptr; }
    Val& operator=(Val&& o) noexcept {
        if (this != &o) {
            reset();
            ctx_ = o.ctx_, v_ = o.v_;
            o.ctx_ = nullptr;
        }
        return *this;
    }
    Val(const Val&) = delete;
    Val& operator=(const Val&) = delete;
    ~Val() { reset(); }
    void reset() {
        if (ctx_) JS_FreeValue(ctx_, v_);
        ctx_ = nullptr;
        v_ = JS_UNDEFINED;
    }
    JSValue get() const { return v_; }
    JSValue release() {
        ctx_ = nullptr;
        return v_;
    }

private:
    JSContext* ctx_ = nullptr;
    JSValue v_ = JS_UNDEFINED;
};

std::string string_of(JSContext* ctx, JSValueConst v) {
    std::size_t len = 0;
    const char* s = JS_ToCStringLen(ctx, &len, v);
    if (!s) {
        Val ignored(ctx, JS_GetException(ctx));
        return {};
    }
    std::string out(s, len);
    JS_FreeCString(ctx, s);
    return out;
}

Val prop(JSContext* ctx, JSValueConst obj, const char* name) {
    JSValue v = JS_GetPropertyStr(ctx, obj, name);
    if (JS_IsException(v)) {
        Val ignored(ctx, JS_GetException(ctx));
        v = JS_UNDEFINED;
    }
    return Val(ctx, v);
}

bool present(const Val& v) { return !JS_IsUndefined(v.get()) && !JS_IsNull(v.get()); }

// One key of a node's path, as the toolkit writes it into a node's id.
void append_key(std::string& out, std::string_view key) {
    for (const char c : key) {
        if (c == '/')
            out += "%2F";
        else if (c == '%')
            out += "%25";
        else
            out += c;
    }
}

std::string node_id(const Json& node, std::size_t ordinal) {
    if (node.is_object()) {
        const auto it = node.find("id");
        if (it != node.end() && it->is_string() && !it->get_ref<const std::string&>().empty())
            return it->get<std::string>();
    }
    return "#" + std::to_string(ordinal);
}

// How deep the brackets of a JSON text go, without parsing it: stops at `limit` + 1.
int json_depth(std::string_view text, int limit) {
    int depth = 0, most = 0;
    bool inString = false;
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (inString) {
            if (c == '\\')
                ++i;
            else if (c == '"')
                inString = false;
        } else if (c == '"') {
            inString = true;
        } else if (c == '{' || c == '[') {
            most = std::max(most, ++depth);
            if (most > limit) return most;
        } else if (c == '}' || c == ']') {
            --depth;
        }
    }
    return most;
}

struct TreeCheck {
    const WindowLimits& limits;
    std::size_t nodes = 0;
    std::optional<WindowFault> fault;

    void fail(const std::string& path, std::string message, std::string hint) {
        if (!fault) fault = WindowFault{path, std::move(message), std::move(hint)};
    }
    bool long_text(const Json& value) const {
        if (value.is_string()) return value.get_ref<const std::string&>().size() > limits.textBytes;
        if (!value.is_structured()) return false;
        for (const Json& item : value)
            if (long_text(item)) return true;
        return false;
    }
    void node(const Json& n, const std::string& path, int depth) {
        if (fault) return;
        if (++nodes > limits.nodes)
            return fail(path, std::format("the tree has more than {} nodes", limits.nodes),
                        "Show less at once: a list that is given its \"count\" asks only for the rows in sight.");
        if (depth > limits.depth)
            return fail(path, std::format("the tree goes more than {} nodes deep", limits.depth),
                        "Flatten it; check that view(ctx) does not nest a node in itself.");
        if (!n.is_object()) return;  // the toolkit's checker says what a node is
        for (const auto& item : n.items()) {
            if (item.key() == "children") continue;
            if (long_text(item.value()))
                return fail(path, std::format("a text of this node is longer than {} bytes", limits.textBytes),
                            "Cut it, or show it in parts.");
        }
        const auto children = n.find("children");
        if (children == n.end() || !children->is_array()) return;
        for (std::size_t i = 0; i < children->size(); ++i) {
            std::string under = path + "/";
            append_key(under, node_id((*children)[i], i));
            node((*children)[i], under, depth + 1);
        }
    }
};

enum class Kind : std::uint8_t { Load, Event };

struct Message {
    Kind kind = Kind::Event;
    WindowSource source;  // of a Load
    WindowEvent event;
    std::shared_ptr<const void> cause;
    std::size_t chain = 0;  // of an event the code posted: how many came one from another
};

bool is_post(const Message& m) { return m.kind == Kind::Event && m.event.event == "post"; }

struct Typed {
    Json value;
    std::optional<Json> baseline;  // {kind, value} the code gave when it was typed; unset: the next one it gives
    std::uint64_t order = 0;
};

}  // namespace

struct WindowRuntime::Shared {
    WindowLimits limits;
    WindowCall call;
    std::function<void()> wake;

    std::mutex mutex;
    std::condition_variable cv, idleCv;
    std::deque<Message> queue;
    bool running = false;        // a message
    bool runningCommit = false;  // ...which is a "commit"
    bool saidDropped = false;    // the log was told of events not run since the last load
    std::string filePath;        // of the file, for that line
    bool quit = false;
    bool exited = false;
    WindowState state;
    std::size_t memory = 0;

    // Read by the interrupt handler and by the host's call.
    std::atomic<bool> cancel{false};  // what runs is to end now: quit, stop or reload
    std::atomic<bool> stopRequested{false};
    std::atomic<std::uint64_t> serial{0};
    std::atomic<std::uint64_t> loadedNow{0};  // source.load, for the host

    // ---- The window's thread ----------------------------------------------------------------------------------------
    JSRuntime* rt = nullptr;
    JSContext* ctx = nullptr;
    JSValue def = JS_UNDEFINED, ctxObject = JS_UNDEFINED, valuesObject = JS_UNDEFINED;
    JSValue documentApi = JS_UNDEFINED;  // a file editor's {load, apply}
    WindowSource source;
    std::shared_ptr<const void> cause;
    double cpuStart = 0;
    bool overTime = false;
    std::size_t calls = 0, modules = 0;
    std::vector<std::pair<std::string, Json>> posted;  // ctx.post of the message that runs
    bool mayPost = false;                              // false while view(ctx) and rows run
    bool handling = false;                             // a function of `on` runs: a control writes only there
    std::uint64_t contextSeq = 0;                      // "seq" of the context a control has
    Json viewTree;                                     // what view(ctx) gave, before rows and typed values
    std::string published;
    std::map<std::string, Typed, std::less<>> typed;  // by path
    std::uint64_t typedOrder = 0;
    std::map<std::string, std::pair<std::int64_t, std::int64_t>, std::less<>> ranges;  // list path: first, count
    std::map<std::string, bool, std::less<>> rowLists;  // paths of the lists that gave a "count"

    ~Shared() { close_js(); }

    void close_js() {
        if (ctx) {
            JS_FreeValue(ctx, def);
            JS_FreeValue(ctx, ctxObject);
            JS_FreeValue(ctx, valuesObject);
            JS_FreeValue(ctx, documentApi);
            JS_FreeContext(ctx);
        }
        if (rt) JS_FreeRuntime(rt);
        def = ctxObject = valuesObject = documentApi = JS_UNDEFINED;
        ctx = nullptr;
        rt = nullptr;
    }

    static int interrupt(JSRuntime*, void* opaque) {
        auto* s = static_cast<Shared*>(opaque);
        if (s->cancel.load(std::memory_order_relaxed)) return 1;
        if (thread_cpu_seconds() - s->cpuStart > s->limits.cpuSeconds) {
            s->overTime = true;
            return 1;
        }
        return 0;
    }

    static JSValue native_log(JSContext* c, JSValueConst, int argc, JSValueConst* argv) {
        auto* s = static_cast<Shared*>(JS_GetContextOpaque(c));
        if (argc < 2) return JS_UNDEFINED;
        const std::string level = string_of(c, argv[0]);
        std::string text = string_of(c, argv[1]);
        if (text.size() > 4096) text.resize(4096);
        const LogLevel l = level == "error" ? LogLevel::Error : level == "warn" ? LogLevel::Warn : LogLevel::Info;
        fa::log(l, "window", s->source.path + ": " + text);
        return JS_UNDEFINED;
    }

    static JSValue native_call(JSContext* c, JSValueConst, int argc, JSValueConst* argv) {
        auto* s = static_cast<Shared*>(JS_GetContextOpaque(c));
        if (argc < 2) return JS_ThrowTypeError(c, "call(name, args) takes the name of a command and its arguments");
        const std::string name = string_of(c, argv[0]);
        const std::string text = string_of(c, argv[1]);
        WindowReply reply;
        const Json args = Json::parse(text, nullptr, false);
        if (++s->calls > s->limits.callsPerMessage) {
            reply.message = std::format("more than {} commands for one event", s->limits.callsPerMessage);
            reply.hint = "Use a command that takes many at once, or do a part now and the rest at the next press.";
        } else if (args.is_discarded() || !args.is_object()) {
            reply.message = "the arguments of " + name + " are not an object";
            reply.hint = "Write call(\"" + name + "\", { ... }).";
        } else if (name == "inspector.set" &&
                   ((s->source.kind != SourceKind::Control && s->source.kind != SourceKind::Scene) || !s->handling)) {
            reply.message = "only the `on` of a control or of a scene file writes a field";
            reply.hint = "Write in on: { id(event, ctx) { ctx.set(\"field\", event.value); } }; view(ctx) and "
                         "draw(ctx) only show.";
        } else if (name == "editor.edit" && (s->source.kind != SourceKind::Editor || !s->handling)) {
            reply.message = "only a file editor's `on` changes the document";
            reply.hint = "Write in on: { id(event, ctx) { ctx.edit(\"/path\", value); } }; view(ctx) only shows.";
        } else if (!s->cancel.load()) {
            if (name == "inspector.set" || name == "editor.edit") {
                // Which context the code wrote for: the host drops one for a gone selection, or sends the document anew.
                Json of = args;
                of[name == "editor.edit" ? "seq" : "context"] = s->contextSeq;
                reply = s->call(name, of, s->cause, s->source.load, s->cancel);
            } else {
                reply = s->call(name, args, s->cause, s->source.load, s->cancel);
            }
        }
        if (s->cancel.load()) {  // stopped while it waited: the code gets no chance to catch it
            JS_ThrowInternalError(c, "stopped");
            const JSValue ex = JS_GetException(c);
            JS_SetUncatchableError(c, ex);
            return JS_Throw(c, ex);
        }
        Json out{{"ok", reply.ok}};
        if (reply.ok)
            out["result"] = std::move(reply.result);
        else
            out["message"] = name + ": " + reply.message, out["hint"] = reply.hint;
        const std::string dumped = out.dump(-1, ' ', false, Json::error_handler_t::replace);
        return JS_NewStringLen(c, dumped.data(), dumped.size());
    }

    static JSValue native_post(JSContext* c, JSValueConst, int argc, JSValueConst* argv) {
        auto* s = static_cast<Shared*>(JS_GetContextOpaque(c));
        if (argc < 2 || !s->mayPost)
            return JS_ThrowTypeError(
                c, "ctx.post(id, value) is for open(ctx) and the handlers of `on`: view(ctx) and rows "
                   "run after every event, so it would never end");
        const std::string id = string_of(c, argv[0]);
        const std::string text = string_of(c, argv[1]);
        if (id.empty() || id.size() > 128 || text.size() > s->limits.textBytes)
            return JS_ThrowRangeError(c, "ctx.post takes an id of 1 to 128 bytes and a value of at most %zu",
                                      s->limits.textBytes);
        Json value = Json::parse(text, nullptr, false);
        if (value.is_discarded()) value = nullptr;
        for (auto& [had, last] : s->posted)
            if (had == id) {  // once is enough: the latest value goes
                last = std::move(value);
                return JS_UNDEFINED;
            }
        if (s->posted.size() >= s->limits.postsPerMessage)
            return JS_ThrowRangeError(c, "ctx.post: more than %zu different ids for one event",
                                      s->limits.postsPerMessage);
        s->posted.emplace_back(id, std::move(value));
        return JS_UNDEFINED;
    }

    static char* normalize(JSContext* c, const char* base, const char* name, void*) {
        const std::string_view spec(name);
        if (!spec.starts_with("./") && !spec.starts_with("../")) {
            JS_ThrowReferenceError(c, "cannot import '%s': a window imports files of its project by a relative path",
                                   name);
            return nullptr;
        }
        const std::optional<std::string> rel = window_import_path(base, spec);
        if (!rel) {
            JS_ThrowReferenceError(c, "cannot import '%s' from %s: the path leaves the project folder", name, base);
            return nullptr;
        }
        return js_strdup(c, rel->c_str());
    }

    static JSModuleDef* loader(JSContext* c, const char* name, void* opaque) {
        auto* s = static_cast<Shared*>(opaque);
        const std::filesystem::path path = s->source.root / fs::path_from_utf8(name);
        if (++s->modules > kMaxModules) {
            JS_ThrowReferenceError(c, "a window imports at most %zu files", kMaxModules);
            return nullptr;
        }
        std::error_code ec;
        const auto size = std::filesystem::file_size(path, ec);
        if (!ec && !path_is_inside(fs::path_to_utf8(path), fs::path_to_utf8(s->source.root))) {
            JS_ThrowReferenceError(c, "cannot load module '%s': it is a link that leads out of the project", name);
            return nullptr;
        }
        auto read = !ec && size <= kMaxModuleBytes ? fs::read_bytes(fs::path_to_utf8(path))
                                                   : Result<std::vector<std::uint8_t>>(Error{"unreadable", ""});
        if (!read) {
            JS_ThrowReferenceError(c, "cannot load module '%s': no such file, or it is over 1 MB", name);
            return nullptr;
        }
        const std::string text = window_module_text(std::string(read->begin(), read->end()));
        if (s->source.modules) {
            const auto let = s->source.modules->find(name);
            if (let == s->source.modules->end() || let->second != sha256_hex(text)) {
                JS_ThrowReferenceError(c,
                                       "cannot load module '%s': it is not as it was when this window was let run "
                                       "(import files by name, and save the window's file again)",
                                       name);
                return nullptr;
            }
        }
        JSValue func = JS_Eval(c, text.c_str(), text.size(), name, JS_EVAL_TYPE_MODULE | JS_EVAL_FLAG_COMPILE_ONLY);
        if (JS_IsException(func)) return nullptr;
        auto* module = static_cast<JSModuleDef*>(JS_VALUE_GET_PTR(func));
        JS_FreeValue(c, func);
        return module;
    }

    // ---- Faults -----------------------------------------------------------------------------------------------------
    // The first place of the stack that is a file of the project, else the window's file.
    std::string where_of(const std::string& stack) const {
        std::size_t at = 0;
        while (at < stack.size()) {
            std::size_t end = stack.find('\n', at);
            if (end == std::string::npos) end = stack.size();
            std::string_view line(stack.data() + at, end - at);
            at = end + 1;
            const std::size_t js = line.find(".js:");
            if (js == std::string_view::npos) continue;
            std::size_t from = line.rfind('(', js);
            if (from == std::string_view::npos)
                from = line.find("at ") == std::string_view::npos ? 0 : line.find("at ") + 2;
            std::string_view place = line.substr(from + 1);
            while (!place.empty() && (place.back() == ')' || place.back() == ' ' || place.back() == '\r'))
                place.remove_suffix(1);
            while (!place.empty() && place.front() == ' ') place.remove_prefix(1);
            return std::string(place);
        }
        return source.path;
    }

    // The exception that is pending, as a fault.
    WindowFault take_exception() {
        WindowFault f;
        Val ex(ctx, JS_GetException(ctx));
        std::string stack, hint;
        if (JS_IsError(ex.get())) {
            stack = string_of(ctx, prop(ctx, ex.get(), "stack").get());
            if (const Val h = prop(ctx, ex.get(), "hint"); present(h)) hint = string_of(ctx, h.get());
        }
        f.message = string_of(ctx, ex.get());
        if (f.message.empty()) f.message = "the code threw something with no text";
        if (f.message.size() > 2048) f.message.resize(2048);
        f.where = where_of(stack);
        f.hint = hint.substr(0, 2048);
        if (overTime) {
            f.message = std::format("ran for more than {:g} s of processor time for one event", limits.cpuSeconds);
            f.hint = "Look for a loop that never ends, or do the work in parts, one at each press.";
        } else if (f.message.find("out of memory") != std::string::npos) {
            f.message = std::format("used more than its {} MB of memory", limits.memoryBytes >> 20);
            f.hint = "Keep less in ctx.state, or ask the commands for less at once.";
        } else if (f.message.find("stack") != std::string::npos && f.message.find("exceeded") != std::string::npos) {
            f.hint = "Look for a function that calls itself with no end.";
        }
        if (f.hint.empty()) f.hint = "Fix the file and save it: the window reloads.";
        return f;
    }

    // Runs what the code left as jobs, and the promise of `v` when it is one: its value, or a fault.
    std::optional<WindowFault> settle(Val& v) {
        if (JS_IsException(v.get())) {
            v.release();
            return take_exception();
        }
        JSContext* of = nullptr;
        while (JS_IsJobPending(rt)) {
            if (cancel.load() || overTime) break;
            if (JS_ExecutePendingJob(rt, &of) < 0) return take_exception();
        }
        const auto settled = JS_PromiseState(ctx, v.get());
        if (settled == JS_PROMISE_NOT_A_PROMISE && !overTime) return std::nullopt;
        if (overTime) {
            WindowFault f;
            f.where = source.path;
            f.message = std::format("ran for more than {:g} s of processor time for one event", limits.cpuSeconds);
            f.hint = "Look for promises that never stop making more.";
            return f;
        }
        if (settled == JS_PROMISE_REJECTED) {
            JS_Throw(ctx, JS_PromiseResult(ctx, v.get()));
            return take_exception();
        }
        if (settled == JS_PROMISE_PENDING)
            return WindowFault{source.path, "a function of the window awaits something that never comes",
                               "Commands answer at once: call(name, args) returns the result."};
        v = Val(ctx, JS_PromiseResult(ctx, v.get()));
        return std::nullopt;
    }

    std::optional<WindowFault> open_js() {
        close_js();
        viewTree = Json();
        ranges.clear();
        rowLists.clear();
        modules = 0;
        const std::string path = source.path;
        // A project nobody trusted runs no window that asks for more than {read, state}: the file is not evaluated.
        const DeclaredCapabilities declared = scan_declared_capabilities(source.text, true);
        if (declared.wide && !(source.trusted && source.trusted())) {
            std::string asks;
            for (const std::string& n : declared.names) asks += (asks.empty() ? "" : ", ") + n;
            return WindowFault{path,
                               "this project is not trusted, and the window asks for the capabilities [" + asks +
                                   "] (more than {read, state}), so none of its code ran",
                               std::string(trust_how_text()) +
                                   " Or declare capabilities: [\"read\"] if the window only shows things."};
        }
        rt = JS_NewRuntime();
        if (!rt) return WindowFault{path, "no memory for the window's runtime", "Close something and try again."};
        JS_SetMemoryLimit(rt, limits.memoryBytes);
        JS_UpdateStackTop(rt);
        JS_SetMaxStackSize(rt, fit_stack_budget(kScriptStack));
        JS_SetInterruptHandler(rt, interrupt, this);
        JS_SetModuleLoaderFunc(rt, normalize, loader, this);
        ctx = JS_NewContext(rt);
        if (!ctx) return WindowFault{path, "no memory for the window's context", "Close something and try again."};
        JS_SetContextOpaque(ctx, this);
        install_quickjs_fixes(ctx);
        Val prelude(ctx, JS_Eval(ctx, kPrelude, std::strlen(kPrelude), "<window prelude>", JS_EVAL_TYPE_GLOBAL));
        if (JS_IsException(prelude.get())) return take_exception();
        Val native(ctx, JS_NewObject(ctx));
        JS_SetPropertyStr(ctx, native.get(), "call", JS_NewCFunction(ctx, native_call, "call", 2));
        JS_SetPropertyStr(ctx, native.get(), "log", JS_NewCFunction(ctx, native_log, "log", 2));
        JS_SetPropertyStr(ctx, native.get(), "post", JS_NewCFunction(ctx, native_post, "post", 2));
        JSValue argv[] = {native.get()};
        const Val api(ctx, JS_Call(ctx, prelude.get(), JS_UNDEFINED, 1, argv));
        if (JS_IsException(api.get())) return take_exception();
        Val call_ = prop(ctx, api.get(), "call");
        Val post_ = prop(ctx, api.get(), "post");

        Val func(ctx, JS_Eval(ctx, source.text.c_str(), source.text.size(), path.c_str(),
                              JS_EVAL_TYPE_MODULE | JS_EVAL_FLAG_COMPILE_ONLY));
        if (JS_IsException(func.get())) return take_exception();
        auto* module = static_cast<JSModuleDef*>(JS_VALUE_GET_PTR(func.get()));
        Val evaluated(ctx, JS_EvalFunction(ctx, func.release()));
        if (auto f = settle(evaluated)) return f;
        Val space(ctx, JS_GetModuleNamespace(ctx, module));
        Val exported = prop(ctx, space.get(), "default");
        const auto shape = [&](std::string message, std::string hint) {
            return WindowFault{path, std::move(message), std::move(hint)};
        };
        static constexpr const char* kShape =
            "A window is `export default { title: \"Name\", view(ctx) { return { kind: \"column\", id: \"root\" }; } }`"
            " (docs/PROJECT_WINDOWS.md).";
        const bool action = source.kind == SourceKind::Action;
        const bool control = source.kind == SourceKind::Control;
        const bool scene = source.kind == SourceKind::Scene;
        if (!JS_IsObject(exported.get())) return shape("the file has no default export that is an object", kShape);
        if (scene) {
            const Val brush = prop(ctx, exported.get(), "brush");
            const bool draws = JS_IsFunction(ctx, prop(ctx, exported.get(), "draw").get());
            bool strokes = false;
            if (const Val on = prop(ctx, exported.get(), "on"); present(on))
                strokes = JS_IsFunction(ctx, prop(ctx, on.get(), "stroke").get());
            if (present(brush) ? !strokes : !draws)
                return shape(present(brush) ? "the file has a brush and no on.stroke(ctx, dabs) function"
                                            : "the default export has no draw(ctx) function",
                             "A scene file is `export default { for: \"Health\", draw(ctx) { return []; } }`, a brush "
                             "`{ brush: { radius: 2 }, on: { stroke(ctx, dabs) {} } }` (docs/EXTENDING_EDITOR.md).");
        } else if (action) {
            if (!JS_IsFunction(ctx, prop(ctx, exported.get(), "run").get()))
                return shape("the default export has no run(ctx) function",
                             "An action is `export default { title: \"Name\", where: [\"hierarchy\"], run(ctx) {} }` "
                             "(docs/EXTENDING_EDITOR.md).");
        } else if (!JS_IsFunction(ctx, prop(ctx, exported.get(), "view").get()) &&
                   !(source.kind == SourceKind::Editor && JS_IsUndefined(prop(ctx, exported.get(), "view").get()))) {
            if (control)
                return shape("the default export has no view(ctx) function",
                             "A control is `export default { for: \"Health\", view(ctx) { return { kind: \"column\", "
                             "id: \"root\" }; } }` (docs/EXTENDING_EDITOR.md).");
            return shape(JS_IsFunction(ctx, prop(ctx, exported.get(), "run").get())
                             ? "the default export has run(args) and no view(ctx): this is a tool, not a window"
                             : "the default export has no view(ctx) function",
                         kShape);
        }
        def = JS_DupValue(ctx, exported.get());

        // ctx.values of a window is what was typed in it, by widget; of a control, the fields, which the context gives.
        Val values(ctx, JS_NewObject(ctx));
        if (source.kind == SourceKind::Window) {
            for (const auto& [at, t] : typed) set_value(values.get(), at, t.value);
            valuesObject = JS_DupValue(ctx, values.get());
        }
        Val object(ctx, JS_NewObject(ctx));
        Val initial = prop(ctx, def, "state");
        if (present(initial)) {  // a copy: what view(ctx) changes is this window's, not the module's
            Val copy(ctx, JS_JSONStringify(ctx, initial.get(), JS_UNDEFINED, JS_UNDEFINED));
            if (JS_IsException(copy.get())) return take_exception();
            const std::string text = JS_IsUndefined(copy.get()) ? "{}" : string_of(ctx, copy.get());
            initial = Val(ctx, JS_ParseJSON(ctx, text.c_str(), text.size(), "<state>"));
            if (JS_IsException(initial.get())) return take_exception();
        } else {
            initial = Val(ctx, JS_NewObject(ctx));
        }
        JS_SetPropertyStr(ctx, object.get(), "state", initial.release());
        JS_SetPropertyStr(ctx, object.get(), "values", values.release());
        if (control || scene) {
            const char* const helpers = control ? kControlPrelude : kScenePrelude;
            Val define(ctx, JS_Eval(ctx, helpers, std::strlen(helpers), "<control prelude>", JS_EVAL_TYPE_GLOBAL));
            if (JS_IsException(define.get())) return take_exception();
            JSValue of[] = {object.get(), call_.get()};
            Val done(ctx, JS_Call(ctx, define.get(), JS_UNDEFINED, 2, of));
            if (JS_IsException(done.get())) return take_exception();
        }
        if (source.kind == SourceKind::Editor) {
            const char* documentHelpers = document_prelude();
            Val define(ctx, JS_Eval(ctx, documentHelpers, std::strlen(documentHelpers), "<document prelude>",
                                    JS_EVAL_TYPE_GLOBAL));
            if (JS_IsException(define.get())) return take_exception();
            JSValue of[] = {object.get(), call_.get()};
            Val made(ctx, JS_Call(ctx, define.get(), JS_UNDEFINED, 2, of));
            if (JS_IsException(made.get())) return take_exception();
            documentApi = made.release();
        }
        JS_SetPropertyStr(ctx, object.get(), "call", call_.release());
        JS_SetPropertyStr(ctx, object.get(), "post", post_.release());
        ctxObject = JS_DupValue(ctx, object.get());
        read_head();
        read_keys();
        if ((control || scene) && source.context)
            if (auto f = apply_context(*source.context)) return f;
        if (source.kind == SourceKind::Editor && source.document)
            if (auto f = load_document(*source.document)) return f;
        if (auto f = run_method("open", nullptr)) return f;
        if (action) return std::nullopt;
        return render(true);
    }

    // The names of an object, as many as `most`; none: it is not one.
    std::vector<std::string> keys_of(JSValueConst object, std::size_t most) {
        std::vector<std::string> out;
        if (!JS_IsObject(object) || JS_IsFunction(ctx, object)) return out;
        JSPropertyEnum* names = nullptr;
        std::uint32_t count = 0;
        if (JS_GetOwnPropertyNames(ctx, &names, &count, object, JS_GPN_STRING_MASK | JS_GPN_ENUM_ONLY) != 0) {
            Val ignored(ctx, JS_GetException(ctx));
            return out;
        }
        for (std::uint32_t i = 0; i < count && out.size() < most; ++i)
            if (const char* name = JS_AtomToCString(ctx, names[i].atom)) {
                out.emplace_back(name);
                JS_FreeCString(ctx, name);
            }
        JS_FreePropertyEnum(ctx, names, count);
        return out;
    }

    // The handlers of `on`, and a key of the export that looks like a misspelled one.
    void read_keys() {
        const Val on = prop(ctx, def, "on");
        std::vector<std::string> handlers = keys_of(on.get(), kMaxHandlers);
        static const std::vector<std::string> kWindowKeys{"title", "minSize", "capabilities", "state",
                                                          "open",  "view",    "rows",         "on"};
        static const std::vector<std::string> kControlKeys{"for",  "fields", "capabilities", "state",
                                                           "open", "view",   "rows",         "on"};
        static const std::vector<std::string> kActionKeys{"title", "where", "when", "capabilities",
                                                          "state", "open",  "run",  "on"};
        static const std::vector<std::string> kSceneKeys{"title", "for",  "always", "brush", "capabilities",
                                                         "state", "open", "draw",   "on"};
        const std::vector<std::string>& kRead = source.kind == SourceKind::Control  ? kControlKeys
                                                : source.kind == SourceKind::Action ? kActionKeys
                                                : source.kind == SourceKind::Scene  ? kSceneKeys
                                                                                    : kWindowKeys;
        const char* what = source.kind == SourceKind::Control  ? "control"
                           : source.kind == SourceKind::Action ? "action"
                           : source.kind == SourceKind::Scene  ? "scene file"
                                                               : "window";
        for (const std::string& key : keys_of(def, kMaxHandlers)) {
            if (std::find(kRead.begin(), kRead.end(), key) != kRead.end()) continue;
            const std::string meant = closest_match(key, kRead);
            // A key of the file that is already there is not the one that was meant.
            if (!meant.empty() && !present(prop(ctx, def, meant.c_str())))
                warn(source.path + ": the key `" + key + "` of the " + what + " is not read. Did you mean `" + meant +
                     "`?");
        }
        const std::lock_guard lock(mutex);
        state.handlers = std::move(handlers);
    }

    void warn(std::string text) {
        const std::lock_guard lock(mutex);
        if (state.warnings.size() >= kMaxWarnings ||
            std::find(state.warnings.begin(), state.warnings.end(), text) != state.warnings.end())
            return;
        FA_WARN("window", "{}", text);
        state.warnings.push_back(std::move(text));
    }

    // Nothing answered what a person did: a handler whose key names no widget and is close to this one is a mistake.
    void warn_unhandled(const WindowEvent& e, const std::string& id) {
        if (e.event == "post") {
            std::vector<std::string> handlers;
            {
                const std::lock_guard lock(mutex);
                handlers = state.handlers;
            }
            return warn(source.path + ": ctx.post(\"" + id + "\") has no handler in `on`. " +
                        did_you_mean(id, handlers));
        }
        if (e.event != "press" && e.event != "submit" && e.event != "choose" && e.event != "commit") return;
        std::shared_ptr<const Json> tree;
        std::vector<std::string> unmatched;
        {
            const std::lock_guard lock(mutex);
            tree = state.tree;
            unmatched = state.handlers;
        }
        if (!tree) return;
        drop_matched(*tree, "", unmatched);
        for (const std::string& want : {id, e.path}) {
            const std::string meant = closest_match(want, unmatched);
            if (meant.empty()) continue;
            warn(source.path + ": `on[\"" + meant + "\"]` matches no widget, and the " + e.event + " of \"" + e.path +
                 "\" ran no handler. Did you mean \"" + want + "\"?");
            return;
        }
    }

    // Takes out of `keys` those that name a node of the tree, by id or by path, and "*".
    static void drop_matched(const Json& node, const std::string& under, std::vector<std::string>& keys) {
        if (keys.empty() || !node.is_object()) return;
        const std::string id = node_id(node, 0);
        std::string path = under;
        if (!path.empty()) path += "/";
        append_key(path, id);
        std::erase_if(keys, [&](const std::string& k) { return k == id || k == path || k == "*"; });
        const auto children = node.find("children");
        if (children == node.end() || !children->is_array()) return;
        for (const Json& child : *children) drop_matched(child, path, keys);
    }

    // Puts `value` (data) at ctx.<name>.
    std::optional<WindowFault> give(const char* name, const Json& value) {
        const std::string text = value.dump(-1, ' ', false, Json::error_handler_t::replace);
        const JSValue parsed = JS_ParseJSON(ctx, text.c_str(), text.size(), "<context>");
        if (JS_IsException(parsed)) return take_exception();
        JS_SetPropertyStr(ctx, ctxObject, name, parsed);
        return std::nullopt;
    }

    // A file editor's document: ctx.doc, ctx.file and ctx.errors.
    std::optional<WindowFault> load_document(const WindowDocument& document) {
        if (!document.base) return std::nullopt;
        Json ops = Json::array();
        for (const std::shared_ptr<const Json>& op : document.ops) ops.push_back(*op);
        if (auto f = document_call("load", document.base.get(), ops)) return f;
        if (auto f = give("file", document.file)) return f;
        if (auto f = give("errors", document.errors.is_null() ? Json(Json::array()) : document.errors)) return f;
        contextSeq = document.seq;
        return std::nullopt;
    }

    // documentApi.load(value, ops) or .apply(ops).
    std::optional<WindowFault> document_call(const char* method, const Json* first, const Json& ops) {
        const Val fn = prop(ctx, documentApi, method);
        std::vector<Val> held;
        held.reserve(2);
        std::vector<JSValue> argv;
        for (const Json* json : {first, &ops}) {
            if (!json) continue;
            const std::string text = json->dump(-1, ' ', false, Json::error_handler_t::replace);
            held.emplace_back(ctx, JS_ParseJSON(ctx, text.c_str(), text.size(), "<document>"));
            if (JS_IsException(held.back().get())) return take_exception();
            argv.push_back(held.back().get());
        }
        Val done(ctx, JS_Call(ctx, fn.get(), JS_UNDEFINED, int(argv.size()), argv.data()));
        if (JS_IsException(done.get())) return take_exception();
        return std::nullopt;
    }

    std::optional<WindowFault> apply_context(const Json& context) {
        if (!context.is_object()) return std::nullopt;
        for (const char* name :
             {"component", "values", "mixed", "ids", "schema", "entities", "brush", "stroke", "flat", "playing"})
            if (const auto it = context.find(name); it != context.end())
                if (auto f = give(name, *it)) return f;
        if (const auto it = context.find("seq"); it != context.end() && it->is_number_unsigned())
            contextSeq = it->get<std::uint64_t>();
        // What was typed stands while the person's gesture goes; after it, the values are the truth.
        if (const auto it = context.find("gesture"); it == context.end() || *it != true) typed.clear();
        return std::nullopt;
    }

    void read_head() {
        Json title;
        std::optional<std::array<float, 2>> size;
        if (const Val t = prop(ctx, def, "title"); present(t)) {
            Val text(ctx, JS_JSONStringify(ctx, t.get(), JS_UNDEFINED, JS_UNDEFINED));
            if (!JS_IsException(text.get()) && !JS_IsUndefined(text.get()))
                title = Json::parse(string_of(ctx, text.get()), nullptr, false);
            else if (JS_IsException(text.get()))
                Val ignored(ctx, JS_GetException(ctx));
            const bool plain = title.is_string() && title.get_ref<const std::string&>().size() <= 256;
            const bool byLanguage =
                title.is_object() && title.size() <= 32 && title.contains("en") && title["en"].is_string();
            if (!plain && !byLanguage) title = Json();
        }
        if (const Val m = prop(ctx, def, "minSize"); present(m)) {
            double w = 0, h = 0;
            Val a(ctx, JS_GetPropertyUint32(ctx, m.get(), 0)), b(ctx, JS_GetPropertyUint32(ctx, m.get(), 1));
            if (JS_IsNumber(a.get()) && JS_IsNumber(b.get()) && JS_ToFloat64(ctx, &w, a.get()) == 0 &&
                JS_ToFloat64(ctx, &h, b.get()) == 0 && w >= 0 && h >= 0)
                size = std::array<float, 2>{float(std::min(w, 4096.0)), float(std::min(h, 4096.0))};
        }
        const std::lock_guard lock(mutex);
        state.title = std::move(title);
        state.minSize = size;
    }

    // def.<name>(ctx) or def.<name>(first, ctx), when it is there.
    std::optional<WindowFault> run_method(const char* name, const Val* first) {
        const Val fn = prop(ctx, def, name);
        if (!present(fn)) return std::nullopt;
        if (!JS_IsFunction(ctx, fn.get()))
            return WindowFault{source.path, std::format("`{}` of the window is not a function", name),
                               std::format("Write `{}(ctx) {{ ... }}`, or take it out.", name)};
        JSValue argv[2];
        int argc = 0;
        if (first) argv[argc++] = first->get();
        argv[argc++] = ctxObject;
        Val result(ctx, JS_Call(ctx, fn.get(), def, argc, argv));
        return settle(result);
    }

    // The JSON of a value the code gave, within `bytes`.
    std::optional<WindowFault> to_json(JSValueConst v, const std::string& what, Json& out) {
        Val text(ctx, JS_JSONStringify(ctx, v, JS_UNDEFINED, JS_UNDEFINED));
        if (JS_IsException(text.get())) return take_exception();
        if (JS_IsUndefined(text.get()))
            return WindowFault{source.path, what + " gave nothing that can be written as data",
                               "Return plain objects, arrays, texts and numbers."};
        std::size_t len = 0;
        const char* s = JS_ToCStringLen(ctx, &len, text.get());
        if (!s) return take_exception();
        std::optional<WindowFault> fault;
        if (len > limits.treeBytes)
            fault =
                WindowFault{source.path, std::format("{} gave more than {} bytes", what, limits.treeBytes),
                            "Show less at once: a list that is given its \"count\" asks only for the rows in sight."};
        else if (const int most = 4 * limits.depth + 8;  // a node is two levels; its props a few more
                 json_depth(std::string_view(s, len), most) > most)
            fault = WindowFault{source.path, std::format("{} nests data more than {} deep", what, most),
                                "Check that it does not put a node inside itself."};
        else
            out = Json::parse(std::string_view(s, len), nullptr, false);
        JS_FreeCString(ctx, s);
        return fault;
    }

    // What a scene file draws: the list draw(ctx) gives, published as the tree. A brush without a draw has none.
    std::optional<WindowFault> render_shapes() {
        Json shapes = Json::array();
        if (const Val fn = prop(ctx, def, "draw"); present(fn) && JS_IsFunction(ctx, fn.get())) {
            JSValue argv[] = {ctxObject};
            Val result(ctx, JS_Call(ctx, fn.get(), def, 1, argv));
            if (auto f = settle(result)) return f;
            if (!JS_IsUndefined(result.get()) && !JS_IsNull(result.get()))
                if (auto f = to_json(result.get(), "draw(ctx)", shapes)) return f;
            if (!shapes.is_array())
                return WindowFault{source.path, "draw(ctx) did not give a list",
                                   "Return an array of shapes: [{ kind: \"circle\", at: [0, 0, 0], radius: 2 }]."};
        }
        std::string text = shapes.dump(-1, ' ', false, Json::error_handler_t::replace);
        const std::lock_guard lock(mutex);
        state.context = contextSeq;
        if (text != published || !state.tree) {
            published = std::move(text);
            state.tree = std::make_shared<const Json>(std::move(shapes));
            ++state.revision;
        }
        return std::nullopt;
    }

    // A handle's drag or a batch of a stroke: on.<name>(event, ctx), and on.stroke(ctx, dabs).
    std::optional<WindowFault> dispatch_scene(const WindowEvent& e) {
        const bool stroke = e.event == "stroke";
        const bool isPost = e.event == "post";  // ctx.post(id, value): on.<id>(event, ctx)
        const auto failed = [&]() -> std::optional<WindowFault> {
            if (!isPost && !e.value.is_object()) return std::nullopt;
            const Val on = prop(ctx, def, "on");
            if (!present(on)) return std::nullopt;
            std::string name = isPost ? e.path : std::string("stroke");
            if (isPost && !present(prop(ctx, on.get(), name.c_str()))) {
                warn_unhandled(e, name);
                return std::nullopt;
            }
            if (!stroke && !isPost) {
                const auto at = e.value.find("on");
                if (at == e.value.end() || !at->is_string()) return std::nullopt;
                name = at->get<std::string>();
            }
            const Val fn = prop(ctx, on.get(), name.c_str());
            if (!present(fn))
                return WindowFault{source.path, "there is no on." + name + " for what a handle names",
                                   "Write on: { " + name + "(event, ctx) { ... } }, or take `on` out of the handle."};
            if (!JS_IsFunction(ctx, fn.get()))
                return WindowFault{source.path, "`on." + name + "` is not a function",
                                   "Write on: { " + name + "(event, ctx) { ... } }."};
            const Json given = isPost   ? Json{{"id", name}, {"path", e.path}, {"event", e.event}, {"value", e.value}}
                               : stroke ? e.value.value("dabs", Json::array())
                                        : e.value;
            if (stroke)
                if (auto f = give("stroke", e.value.value("stroke", Json::object()))) return f;
            mayPost = true;
            const std::string text = given.dump(-1, ' ', false, Json::error_handler_t::replace);
            Val object(ctx, JS_ParseJSON(ctx, text.c_str(), text.size(), "<event>"));
            if (JS_IsException(object.get())) return take_exception();
            JSValue argv[] = {stroke ? ctxObject : object.get(), stroke ? object.get() : ctxObject};
            handling = true;
            Val result(ctx, JS_Call(ctx, fn.get(), def, 2, argv));
            auto f = settle(result);
            handling = false;
            return f;
        }();
        if (failed) return failed;
        return render_shapes();
    }

    std::optional<WindowFault> render(bool view) {
        mayPost = false;
        // A file editor may have no view: the editor shows the document as fields.
        if (source.kind == SourceKind::Editor && JS_IsUndefined(prop(ctx, def, "view").get())) return std::nullopt;
        if (source.kind == SourceKind::Scene) return render_shapes();
        if (view) {
            const Val fn = prop(ctx, def, "view");
            JSValue argv[] = {ctxObject};
            Val result(ctx, JS_Call(ctx, fn.get(), def, 1, argv));
            if (auto f = settle(result)) return f;
            Json tree;
            if (auto f = to_json(result.get(), "view(ctx)", tree)) return f;
            viewTree = std::move(tree);
        }
        Json tree = viewTree;
        rowLists.clear();
        std::optional<WindowFault> fault;
        std::string root;
        append_key(root, node_id(tree, 0));
        if (auto f = fill_rows(tree, root, 1)) return f;
        TreeCheck check{limits};
        check.node(tree, root, 1);
        if (check.fault) {
            check.fault->where = source.path + " " + check.fault->where;
            return check.fault;
        }
        overlay(tree, root, 1);
        std::string text = tree.dump(-1, ' ', false, Json::error_handler_t::replace);
        Json values = Json::object();
        for (const auto& [at, t] : typed) values[at] = t.value;
        const std::lock_guard lock(mutex);
        state.typed = std::make_shared<const Json>(std::move(values));
        state.context = contextSeq;
        if (text != published || !state.tree) {
            published = std::move(text);
            state.tree = std::make_shared<const Json>(std::move(tree));
            ++state.revision;
        }
        return std::nullopt;
    }

    // The rows in sight of every list that says how many it has and gets them from `rows`.
    std::optional<WindowFault> fill_rows(Json& node, const std::string& path, int depth) {
        if (!node.is_object() || depth > limits.depth) return std::nullopt;
        const auto kind = node.find("kind");
        const auto props = node.find("props");
        if (kind != node.end() && *kind == "list" && props != node.end() && props->is_object() &&
            props->contains("count") && (*props)["count"].is_number()) {
            const double given = (*props)["count"].get<double>();
            const std::int64_t count = std::int64_t(std::clamp(given, 0.0, double(kMaxRowCount)));
            rowLists[path] = true;
            if (const auto value = props->find("value"); value != props->end() && value->is_number_integer())
                *value = std::to_string(value->get<std::int64_t>());
            const std::string id = node_id(node, 0);
            const Val rows = prop(ctx, def, "rows");
            Val fn;
            if (present(rows)) {
                fn = prop(ctx, rows.get(), path.c_str());
                if (!present(fn)) fn = prop(ctx, rows.get(), id.c_str());
            }
            if (present(fn) && JS_IsFunction(ctx, fn.get())) {
                std::int64_t first = 0, n = std::min(kFirstRows, count);
                if (const auto it = ranges.find(path); it != ranges.end()) {
                    first = std::clamp<std::int64_t>(it->second.first, 0, count);
                    n = std::clamp<std::int64_t>(it->second.second, 0, count - first);
                }
                JSValue argv[] = {JS_NewInt64(ctx, first), JS_NewInt64(ctx, n), ctxObject};
                Val result(ctx, JS_Call(ctx, fn.get(), def, 3, argv));
                JS_FreeValue(ctx, argv[0]);
                JS_FreeValue(ctx, argv[1]);
                if (auto f = settle(result)) return f;
                Json items;
                if (auto f = to_json(result.get(), "rows." + id, items)) return f;
                if (!items.is_array())
                    return WindowFault{source.path + " " + path, "rows." + id + " did not give a list",
                                       "Return an array with the rows from `first`, `count` of them."};
                if (std::int64_t(items.size()) > n) items.erase(items.begin() + std::ptrdiff_t(n), items.end());
                for (std::size_t i = 0; i < items.size(); ++i) {
                    Json row = items[i].is_object() ? items[i] : Json{{"name", items[i]}};
                    if (!row.contains("name") && row.contains("id")) row["name"] = row["id"];
                    row["id"] = std::to_string(first + std::int64_t(i));
                    items[i] = std::move(row);
                }
                (*props)["items"] = std::move(items);
                (*props)["first"] = first;
            }
        }
        const auto children = node.find("children");
        if (children == node.end() || !children->is_array()) return std::nullopt;
        for (std::size_t i = 0; i < children->size(); ++i) {
            std::string under = path + "/";
            append_key(under, node_id((*children)[i], i));
            if (auto f = fill_rows((*children)[i], under, depth + 1)) return f;
        }
        return std::nullopt;
    }

    // What the person typed stays in place of the code's value until the code gives another one.
    void overlay(Json& node, const std::string& path, int depth) {
        if (typed.empty() || !node.is_object() || depth > limits.depth) return;
        if (const auto it = typed.find(path); it != typed.end()) {
            const Json code = what_code_gives(node);
            Typed& t = it->second;
            if (!t.baseline) t.baseline = code;
            // The same control, whose value the code did not move (or moved to what was typed).
            if (code == *t.baseline || (code["kind"] == (*t.baseline)["kind"] && code["value"] == t.value)) {
                Json& p = node["props"];
                if (p.is_null()) p = Json::object();
                if (p.is_object()) p["value"] = t.value;
            } else {
                typed.erase(it);  // the code chose something else
            }
        }
        const auto children = node.find("children");
        if (children == node.end() || !children->is_array()) return;
        for (std::size_t i = 0; i < children->size(); ++i) {
            std::string under = path + "/";
            append_key(under, node_id((*children)[i], i));
            overlay((*children)[i], under, depth + 1);
        }
    }

    // The kind and the "value" the code gave a node.
    static Json what_code_gives(const Json& node) {
        Json out{{"kind", nullptr}, {"value", nullptr}};
        if (!node.is_object()) return out;
        if (const auto kind = node.find("kind"); kind != node.end()) out["kind"] = *kind;
        const auto props = node.find("props");
        if (props != node.end() && props->is_object() && props->contains("value")) out["value"] = (*props)["value"];
        return out;
    }

    // what_code_gives of the node at `path` in the last view(ctx); unset: there is none.
    std::optional<Json> code_at(std::string_view path) const {
        const Json* node = &viewTree;
        std::string at;
        append_key(at, node_id(*node, 0));
        if (!path.starts_with(at)) return std::nullopt;
        while (at != path) {
            const auto children = node->is_object() ? node->find("children") : node->end();
            if (!node->is_object() || children == node->end() || !children->is_array()) return std::nullopt;
            const Json* next = nullptr;
            std::string under;
            for (std::size_t i = 0; i < children->size() && !next; ++i) {
                under = at + "/";
                append_key(under, node_id((*children)[i], i));
                if (path == under || (path.starts_with(under) && path[under.size()] == '/')) next = &(*children)[i];
            }
            if (!next) return std::nullopt;
            node = next;
            at = std::move(under);
        }
        return what_code_gives(*node);
    }

    static std::string_view last_part(std::string_view path) {
        const std::size_t slash = path.rfind('/');
        return slash == std::string_view::npos ? path : path.substr(slash + 1);
    }

    void set_value(JSValueConst values, const std::string& path, const Json& value) {
        const std::string text = value.dump(-1, ' ', false, Json::error_handler_t::replace);
        const std::string id(last_part(path));
        for (const std::string* key : {&path, &id}) {
            const JSValue v = JS_ParseJSON(ctx, text.c_str(), text.size(), "<value>");
            if (JS_IsException(v)) {
                Val ignored(ctx, JS_GetException(ctx));
                return;
            }
            JS_SetPropertyStr(ctx, values, key->c_str(), v);
        }
    }

    void remember(const WindowEvent& e) {
        const bool keeps = e.event == "set" || e.event == "change" || e.event == "commit" || e.event == "cancel" ||
                           e.event == "submit";
        if (!keeps || e.secret || e.value.is_null()) return;
        const std::size_t bytes = e.value.dump(-1, ' ', false, Json::error_handler_t::replace).size();
        if (bytes > limits.typedBytes / 4) return;
        const auto it = typed.find(e.path);
        if (it == typed.end()) {
            Typed t{e.value, code_at(e.path), ++typedOrder};
            typed.emplace(e.path, std::move(t));
        } else {
            it->second.value = e.value;
            it->second.order = ++typedOrder;
        }
        std::size_t total = 0;
        for (const auto& [at, t] : typed) total += at.size() + t.value.dump().size();
        while (typed.size() > 1 && (typed.size() > limits.typedValues || total > limits.typedBytes)) {
            auto oldest = std::min_element(typed.begin(), typed.end(), [](const auto& a, const auto& b) {
                return a.second.order < b.second.order;
            });
            total -= std::min(total, oldest->first.size() + oldest->second.value.dump().size());
            typed.erase(oldest);
        }
        if (ctx && !JS_IsUndefined(valuesObject)) set_value(valuesObject, e.path, e.value);
    }

    // The function of `on` for an event: its path, its id or "*"; `on` itself when it is a function.
    std::optional<WindowFault> dispatch(const WindowEvent& e) {
        const bool action = source.kind == SourceKind::Action;
        if (action && e.event != "post") {  // what it posted runs through `on`, as a window's
            if (e.event != "run") return std::nullopt;
            if (auto f = give("selection", e.value)) return f;
            return run_method("run", nullptr);
        }
        if ((source.kind == SourceKind::Control || source.kind == SourceKind::Scene) && e.event == "context" &&
            e.path.empty()) {
            if (auto f = apply_context(e.value)) return f;
            return render(true);
        }
        if (source.kind == SourceKind::Editor && e.event == "doc" && e.path.empty()) {
            if (e.document) {
                if (auto f = load_document(*e.document)) return f;
            } else if (e.value.is_object()) {
                if (const auto ops = e.value.find("ops"); ops != e.value.end() && !ops->empty())
                    if (auto f = document_call("apply", nullptr, *ops)) return f;
                for (const char* name : {"file", "errors"})
                    if (const auto it = e.value.find(name); it != e.value.end())
                        if (auto f = give(name, *it)) return f;
                if (const auto it = e.value.find("seq"); it != e.value.end() && it->is_number_unsigned())
                    contextSeq = it->get<std::uint64_t>();
            }
            return render(true);
        }
        if (source.kind == SourceKind::Scene) return dispatch_scene(e);
        if (e.about)
            if (auto f = apply_context(*e.about)) return f;
        const auto done = [&]() -> std::optional<WindowFault> {
            if (e.then)
                if (auto f = apply_context(*e.then)) return f;
            if (action) return std::nullopt;  // an action draws nothing
            return render(true);
        };
        if (!e.about) remember(e);
        const bool list = rowLists.contains(e.path);
        if (e.event == "range") {  // the list's own question, never an event of the code
            if (!list || !e.value.is_object()) return std::nullopt;
            const auto at = [&](const char* key) {
                const auto it = e.value.find(key);
                return it != e.value.end() && it->is_number()
                           ? std::int64_t(std::clamp(it->get<double>(), 0.0, double(kMaxRowCount)))
                           : std::int64_t(0);
            };
            ranges[e.path] = {at("first"), std::min(at("count"), std::int64_t(limits.rowsPerRange))};
            return render(false);
        }
        const Val on = prop(ctx, def, "on");
        if (!present(on)) return done();
        const std::string id(last_part(e.path));
        Val fn;
        if (JS_IsFunction(ctx, on.get())) {
            fn = Val(ctx, JS_DupValue(ctx, on.get()));
        } else {
            for (const char* key : {e.path.c_str(), id.c_str(), "*"}) {
                fn = prop(ctx, on.get(), key);
                if (present(fn)) break;
            }
        }
        if (!present(fn)) {
            warn_unhandled(e, id);
            return done();
        }
        mayPost = true;
        if (!JS_IsFunction(ctx, fn.get()))
            return WindowFault{source.path, "`on." + id + "` of the window is not a function",
                               "Write `on: { " + id + "(event, ctx) { ... } }`."};
        Json value = e.value;
        if (list && value.is_string()) {
            const std::string& s = value.get_ref<const std::string&>();
            if (!s.empty() && s.size() < 10 && s.find_first_not_of("0123456789") == std::string::npos)
                value = std::stoll(s);
        }
        const Json event{{"id", id}, {"path", e.path}, {"event", e.event}, {"value", value}};
        const std::string text = event.dump(-1, ' ', false, Json::error_handler_t::replace);
        Val object(ctx, JS_ParseJSON(ctx, text.c_str(), text.size(), "<event>"));
        if (JS_IsException(object.get())) return take_exception();
        JSValue argv[] = {object.get(), ctxObject};
        handling = true;
        Val result(ctx, JS_Call(ctx, fn.get(), def, 2, argv));
        const auto failed = settle(result);  // (an async handler writes while it settles)
        handling = false;
        if (failed) return failed;
        return done();
    }

    // What the code posted goes behind what already waits, so a press of the person comes between two of them.
    std::optional<WindowFault> queue_posted(const Message& m) {
        if (posted.empty()) return std::nullopt;
        const std::size_t chain = is_post(m) ? m.chain + 1 : 1;
        if (chain > limits.posts)
            return WindowFault{source.path, std::format("posted to itself {} times in a row", limits.posts),
                               "Stop calling ctx.post when the work is done."};
        const std::lock_guard lock(mutex);
        if (quit || cancel.load() || stopRequested.load()) return std::nullopt;
        for (auto& [id, value] : posted) {
            Message next;
            next.cause = m.cause;
            next.chain = chain;
            next.event = {id, "post", std::move(value), false, m.cause};
            push(std::move(next));
        }
        return std::nullopt;
    }

    void run(Message& m) {
        posted.clear();
        cpuStart = thread_cpu_seconds();
        overTime = false;
        calls = 0;
        handling = false;
        cause = m.cause;
        mayPost = true;
        std::optional<WindowFault> fault;
        try {
            if (m.kind == Kind::Load) {
                source = std::move(m.source);
                loadedNow.store(source.load);
                {
                    const std::lock_guard lock(mutex);
                    state.fault.reset();
                    state.warnings.clear();
                    state.handlers.clear();
                }
                fault = open_js();
            } else if (ctx && JS_IsObject(def)) {
                fault = dispatch(m.event);
            }
        } catch (const std::exception& e) {
            fault = WindowFault{source.path, std::string("the window could not go on: ") + e.what(),
                                "Show and keep less at once."};
        }
        if (!fault) fault = queue_posted(m);
        cause.reset();
        std::size_t used = 0;
        if (rt && !fault) {
            JSMemoryUsage usage;
            JS_ComputeMemoryUsage(rt, &usage);
            used = std::size_t(std::max<std::int64_t>(0, usage.memory_used_size));
        }
        // A reload or a quit interrupted it: no fault of the code.
        const bool stopped = stopRequested.load();
        if (stopped)
            fault = WindowFault{source.path, "stopped",
                                source.kind == SourceKind::Action ? "Run it again."
                                : source.kind == SourceKind::Control || source.kind == SourceKind::Editor
                                    ? "Press Start again."
                                : source.kind == SourceKind::Scene
                                    ? "It starts again when its file is saved, when it is turned off and on in View > "
                                      "Project drawings, or after half a minute with nothing it is for selected."
                                    : "Press Restart to start the window again.",
                                true};
        else if (cancel.load())
            fault.reset();
        if (fault) {
            if (!fault->stoppedByPerson) FA_ERROR("window", "{}", fault->text());
            close_js();
        }
        const std::lock_guard lock(mutex);
        memory = used;
        if (fault) state.fault = std::move(fault);
    }

    void loop() {
        std::unique_lock lock(mutex);
        while (true) {
            cv.wait(lock, [&] { return quit || !queue.empty(); });
            if (quit) break;
            Message m = std::move(queue.front());
            queue.pop_front();
            running = true;
            runningCommit = is_commit(m);
            cancel.store(false);
            stopRequested.store(false);
            state.busy = true;
            lock.unlock();
            run(m);
            lock.lock();
            running = false;
            state.busy = false;
            ++state.ran;
            state.serial = serial.load() + 1;
            serial.store(state.serial);
            idleCv.notify_all();
            lock.unlock();
            if (wake && !quit_now()) wake();
            lock.lock();
        }
        lock.unlock();
        close_js();
    }

    bool quit_now() {
        const std::lock_guard lock(mutex);
        return quit;
    }

    // Under the lock. A commit is what the person decided on: it waits, however long the queue.
    void push(Message m) {
        if (queue.size() >= limits.queued && !is_commit(m)) return say_dropped("the window has too much waiting");
        queue.push_back(std::move(m));
        cv.notify_all();
    }

    // What the person finished: the release of a drag and the dabs of a stroke. Never dropped for a full queue.
    static bool is_commit(const Message& m) {
        return m.kind == Kind::Event && (m.event.event == "commit" || m.event.event == "stroke");
    }

    // Under the lock: said once until the window is loaded again.
    void say_dropped(const char* why) {
        if (std::exchange(saidDropped, true)) return;
        FA_WARN("window", "{}: what was done in the window was not run: {}", filePath, why);
    }
};

std::string window_module_text(std::string bytes) {
    if (bytes.starts_with("\xEF\xBB\xBF")) bytes.erase(0, 3);
    return bytes;
}

WindowRuntime::WindowRuntime(WindowSource source, std::shared_ptr<const Json> typed, WindowCall call,
                             std::function<void()> wake, std::shared_ptr<const void> cause, WindowLimits limits)
    : s_(std::make_shared<Shared>()) {
    s_->limits = limits;
    s_->call = std::move(call);
    s_->wake = std::move(wake);
    if (typed && typed->is_object())
        for (const auto& item : typed->items())
            s_->typed.emplace(item.key(), Typed{item.value(), std::nullopt, ++s_->typedOrder});
    s_->state.busy = true;
    reload(std::move(source), std::move(cause));
    std::thread([s = s_] {
        const bool started = run_on_thread_with_stack(kThreadStack, [&] { s->loop(); });
        const std::lock_guard lock(s->mutex);
        if (!started) {
            s->state.fault = WindowFault{s->source.path, "the window's thread could not be started",
                                         "Close something and open the window again."};
            s->state.busy = false;
            s->queue.clear();
            s->serial.store(++s->state.serial);
        }
        s->exited = true;
        s->idleCv.notify_all();
    }).detach();
}

WindowRuntime::~WindowRuntime() {
    std::unique_lock lock(s_->mutex);
    s_->quit = true;
    s_->queue.clear();
    s_->cancel.store(true);
    s_->cv.notify_all();
    // Code that does not come back to QuickJS in time (a long native call) ends on its own: it holds what it needs.
    s_->idleCv.wait_for(lock, kQuitWait, [&] { return s_->exited; });
}

void WindowRuntime::send(WindowEvent event) {
    const std::lock_guard lock(s_->mutex);
    if (s_->quit) return;
    // A drag: only the latest value of it waits. A control's context too.
    if (!s_->queue.empty() && (event.event == "change" || event.event == "range" || event.event == "context")) {
        WindowEvent& last = s_->queue.back().event;
        if (s_->queue.back().kind == Kind::Event && last.event == event.event && last.path == event.path) {
            last = std::move(event);
            s_->queue.back().cause = last.cause;
            return;
        }
    }
    Message m;
    m.cause = event.cause;
    m.event = std::move(event);
    s_->push(std::move(m));
}

void WindowRuntime::reload(WindowSource source, std::shared_ptr<const void> cause) {
    const std::lock_guard lock(s_->mutex);
    if (s_->quit) return;
    // What waits was done to the version before: dropped, but for the commits, which the new one gets.
    std::deque<Message> commits;
    bool dropped = false;
    for (Message& waiting : s_->queue) {
        if (Shared::is_commit(waiting))
            commits.push_back(std::move(waiting));
        else if (waiting.kind == Kind::Event && !is_post(waiting))
            dropped = true;
    }
    s_->queue.clear();
    s_->filePath = source.path;
    s_->saidDropped = false;
    if (dropped) s_->say_dropped("its file or its trust changed first");
    Message m;
    m.kind = Kind::Load;
    m.source = std::move(source);
    m.cause = std::move(cause);
    // A commit that runs is let finish: the new one is loaded after it.
    if (s_->running && !s_->runningCommit) s_->cancel.store(true);
    s_->queue.push_back(std::move(m));
    for (Message& waiting : commits) s_->queue.push_back(std::move(waiting));
    s_->cv.notify_all();
}

void WindowRuntime::stop() {
    const std::lock_guard lock(s_->mutex);
    if (!s_->running) {  // between two posts of a chain: the chain ends and the window stays as it is
        if (std::erase_if(s_->queue, is_post)) s_->idleCv.notify_all();
        return;
    }
    s_->queue.clear();
    s_->stopRequested.store(true);
    s_->cancel.store(true);
}

std::uint64_t WindowRuntime::serial() const { return s_->serial.load(); }

std::uint64_t WindowRuntime::loaded() const { return s_->loadedNow.load(); }

WindowState WindowRuntime::state() const {
    const std::lock_guard lock(s_->mutex);
    WindowState out = s_->state;
    out.busy = out.busy || !s_->queue.empty();
    return out;
}

bool WindowRuntime::idle() const {
    const std::lock_guard lock(s_->mutex);
    return s_->exited || (!s_->running && s_->queue.empty());
}

bool WindowRuntime::wait_idle(double seconds) const {
    std::unique_lock lock(s_->mutex);
    return s_->idleCv.wait_for(lock, std::chrono::duration<double>(seconds),
                               [&] { return s_->exited || (!s_->running && s_->queue.empty()); });
}

std::size_t WindowRuntime::memory_bytes() const {
    const std::lock_guard lock(s_->mutex);
    return s_->memory;
}

// ---- The head of a file, without running it --------------------------------------------------------------------------

namespace {

// The literal that starts at `at` (a quote): its text, and `at` after it.
std::optional<std::string> literal_at(const std::string& code, std::size_t& at) {
    if (at >= code.size() || (code[at] != '"' && code[at] != '\'' && code[at] != '`')) return std::nullopt;
    const char quote = code[at];
    std::string out;
    for (std::size_t i = at + 1; i < code.size() && out.size() <= 256; ++i) {
        const char c = code[i];
        if (c == quote) {
            at = i + 1;
            return out;
        }
        if (c == '\n' || (quote == '`' && c == '$')) return std::nullopt;
        if (c == '\\' && i + 1 < code.size()) {
            const char e = code[++i];
            if (e == 'u' || e == 'x') return std::nullopt;  // not worth a decoder: the running window says its title
            out += e == 'n' ? '\n' : e == 't' ? '\t' : e;
        } else {
            out += c;
        }
    }
    return std::nullopt;
}

void skip_space(const std::string& s, std::size_t& at) {
    while (at < s.size() && (s[at] == ' ' || s[at] == '\t' || s[at] == '\r' || s[at] == '\n')) ++at;
}

bool word_char(char c) {
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '$';
}

}  // namespace

std::optional<std::string> window_import_path(std::string_view base, std::string_view spec) {
    if (!spec.starts_with("./") && !spec.starts_with("../")) return std::nullopt;
    const std::filesystem::path path =
        (fs::path_from_utf8(base).parent_path() / fs::path_from_utf8(spec)).lexically_normal();
    const std::string rel = fs::path_to_utf8(path);
    if (rel.empty() || rel.starts_with("..") || path.is_absolute()) return std::nullopt;
    return rel;
}

WindowHead scan_window_head(const std::string& source) {
    WindowHead head;
    const MaskedJs js = mask_js_source(source);
    const std::size_t exported = js.bare.find("export default");
    if (exported == std::string::npos) return head;
    std::size_t at = js.bare.find('{', exported);
    if (at == std::string::npos) return head;
    int depth = 0;
    for (; at < js.bare.size(); ++at) {
        const char c = js.bare[at];
        if (c == '{' || c == '[' || c == '(') {
            ++depth;
        } else if (c == '}' || c == ']' || c == ')') {
            if (--depth <= 0) break;
        } else if (depth == 1 && word_char(c) && !word_char(js.bare[at - 1])) {
            std::size_t end = at;
            while (end < js.bare.size() && word_char(js.bare[end])) ++end;
            const std::string_view word(js.bare.data() + at, end - at);
            std::size_t v = end;
            skip_space(js.code, v);
            if (v >= js.code.size() || js.code[v] != ':') {
                at = end - 1;
                continue;
            }
            ++v;
            skip_space(js.code, v);
            if (word == "title" && head.title.is_null() && v < js.code.size()) {
                if (js.code[v] != '{') {
                    if (const auto text = literal_at(js.code, v)) head.title = *text;
                } else {
                    Json by = Json::object();
                    ++v;
                    while (v < js.code.size() && by.size() < 32) {
                        skip_space(js.code, v);
                        std::size_t k = v;
                        while (k < js.code.size() && (word_char(js.code[k]) || js.code[k] == '-')) ++k;
                        std::string key = js.code.substr(v, k - v);
                        if (key.empty()) {
                            const auto quoted = literal_at(js.code, v);
                            if (!quoted) break;
                            key = *quoted;
                        } else {
                            v = k;
                        }
                        skip_space(js.code, v);
                        if (v >= js.code.size() || js.code[v] != ':') break;
                        ++v;
                        skip_space(js.code, v);
                        const auto text = literal_at(js.code, v);
                        if (!text) break;
                        by[key] = *text;
                        skip_space(js.code, v);
                        if (v < js.code.size() && js.code[v] == ',') ++v;
                    }
                    if (by.contains("en")) head.title = std::move(by);
                }
            } else if (word == "minSize" && v < js.code.size() && js.code[v] == '[') {
                std::array<float, 2> size{};
                ++v;
                int read = 0;
                for (; read < 2; ++read) {
                    skip_space(js.code, v);
                    int n = 0, digits = 0;
                    while (v < js.code.size() && js.code[v] >= '0' && js.code[v] <= '9' && digits < 6)
                        n = n * 10 + (js.code[v++] - '0'), ++digits;
                    if (!digits) break;
                    size[std::size_t(read)] = float(std::min(n, 4096));
                    skip_space(js.code, v);
                    if (v < js.code.size() && js.code[v] == ',') ++v;
                }
                if (read == 2) head.minSize = size;
            }
            at = end - 1;
        }
    }
    return head;
}

}  // namespace fa
