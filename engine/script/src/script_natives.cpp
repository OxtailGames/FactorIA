// Native functions exposed to the JavaScript prelude as the object `N`. Everything the engine offers to scripts
// goes through here; ergonomics (views, classes, timers, matchers) live in src/js/factoria.js.
#include <algorithm>
#include <charconv>
#include <chrono>
#include <cfloat>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <format>
#include <fstream>
#include <iterator>
#include <limits>
#include <map>
#include <span>
#include <sstream>

#include "fa/audio/audio.h"
#include "fa/audio/sfx.h"
#include "fa/core/crypto.h"
#include "fa/core/deprecation.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/js_capability_scan.h"
#include "fa/core/log.h"
#include "fa/core/number_format.h"
#include "fa/core/notices.h"
#include "fa/core/strings.h"
#include "fa/platform/accessibility.h"
#include "fa/platform/clipboard.h"
#include "fa/platform/input.h"
#include "fa/platform/integrity.h"
#include "fa/platform/system_language.h"
#include "fa/platform/websocket.h"
#include "fa/platform/websocket_codec.h"
#include "fa/platform/xr_hands.h"
#include "fa/platform/xr_types.h"
#include "fa/physics/physics.h"
#include "fa/render/renderer.h"
#include "fa/render/text_measure.h"
#include "fa/render/text_reveal.h"
#include "fa/scene/world_canvas.h"
#include "fa/scene/camera_geometry.h"
#include "fa/scene/floating_origin.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/feel.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/bounds.h"
#include "fa/scene/localize.h"
#include "fa/scene/networked.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/text_fit.h"
#include "fa/scene/timeline.h"
#include "fa/scene/ui_rect.h"
#include "fa/scene/xr_interaction.h"
#include "fa/scene/real_world.h"
#include "fa/scene/xr_origin.h"
#include "fa/scene/serialize.h"
#include "fa/scene/autotile.h"
#include "fa/scene/tilemap.h"
#include "fa/ui/ui.h"
#include "fa/script/native_features.h"
#include "debugger_internal.h"
#include "script_internal.h"

namespace fa {

using Impl = ScriptSystem::Impl;

namespace {

Impl* impl_of(JSContext* ctx) { return static_cast<Impl*>(JS_GetContextOpaque(ctx)); }

// ---- small conversion helpers -------------------------------------------------------------------------------------
struct CStr {
    JSContext* ctx;
    size_t len = 0;
    const char* p;
    CStr(JSContext* c, JSValueConst v) : ctx(c), p(JS_ToCStringLen(c, &len, v)) {}
    ~CStr() {
        if (p) JS_FreeCString(ctx, p);
    }
    CStr(const CStr&) = delete;
    CStr& operator=(const CStr&) = delete;
    std::string str() const { return p ? std::string(p, len) : std::string(); }
    std::string_view view() const { return p ? std::string_view(p, len) : std::string_view(); }
};

JSValue throw_err(JSContext* ctx, const std::string& msg) { return JS_ThrowPlainError(ctx, "%s", msg.c_str()); }

// A thrown Error with a message of any length (JS_ThrowPlainError cuts at 255 bytes).
JSValue throw_long(JSContext* ctx, const std::string& msg) {
    JSValue exc = JS_NewError(ctx);
    JS_SetPropertyStr(ctx, exc, "message", JS_NewStringLen(ctx, msg.data(), msg.size()));
    return JS_Throw(ctx, exc);
}

// What the watchdog throws: JS cannot catch it, so the script stops at once (check_interrupt() has set timedOut).
JSValue throw_interrupted(JSContext* ctx) {
    JSValue exc = JS_NewInternalError(ctx, "interrupted");
    JS_SetUncatchableError(ctx, exc);
    return JS_Throw(ctx, exc);
}

double arg_num(JSContext* ctx, int argc, JSValueConst* argv, int i, double fallback = 0.0) {
    if (i >= argc || JS_IsUndefined(argv[i]) || JS_IsNull(argv[i])) return fallback;
    double d = fallback;
    JS_ToFloat64(ctx, &d, argv[i]);
    return d;
}

std::string arg_str(JSContext* ctx, int argc, JSValueConst* argv, int i) {
    if (i >= argc || JS_IsUndefined(argv[i]) || JS_IsNull(argv[i])) return {};
    CStr s(ctx, argv[i]);
    return s.str();
}

bool arg_bool(JSContext* ctx, int argc, JSValueConst* argv, int i, bool fallback = false) {
    if (i >= argc || JS_IsUndefined(argv[i])) return fallback;
    return JS_ToBool(ctx, argv[i]) > 0;
}

JSValue float_to_js(JSContext* ctx, float f) {
    if (!std::isfinite(f)) return JS_NewFloat64(ctx, f);
    if (f == std::floor(f) && std::fabs(f) < 1e9f) return JS_NewInt32(ctx, static_cast<int32_t>(f));
    char buf[64];
    auto r = std::to_chars(buf, buf + sizeof(buf), f);
    *r.ptr = 0;
    return JS_NewFloat64(ctx, std::strtod(buf, nullptr));
}

JSValue ent_val(JSContext* ctx, Entity e) {
    if (e.is_null()) return JS_NULL;
    return JS_NewFloat64(ctx, static_cast<double>(e.bits()));
}

Entity ent_from(JSContext* ctx, JSValueConst v) {
    if (JS_IsNull(v) || JS_IsUndefined(v)) return kNullEntity;
    double d = 0;
    JS_ToFloat64(ctx, &d, v);
    if (d < 0) return kNullEntity;
    return Entity::from_bits(static_cast<u64>(d));
}

JSValue array_of(JSContext* ctx, std::initializer_list<double> vals) {
    JSValue a = JS_NewArray(ctx);
    uint32_t i = 0;
    for (double v : vals) JS_SetPropertyUint32(ctx, a, i++, JS_NewFloat64(ctx, v));
    return a;
}

JSValue entities_array(JSContext* ctx, const std::vector<Entity>& list) {
    JSValue a = JS_NewArray(ctx);
    uint32_t i = 0;
    for (Entity e : list) JS_SetPropertyUint32(ctx, a, i++, ent_val(ctx, e));
    return a;
}

// Validates that the entity is alive; on failure throws the friendly "destroyed" error.
bool need_entity(Impl* I, JSContext* ctx, JSValueConst v, Entity& out, JSValue& exc) {
    out = ent_from(ctx, v);
    if (out.is_null()) {
        exc = throw_err(ctx, "expected an entity but got null/undefined");
        return false;
    }
    if (!I->host->world().alive(out)) {
        std::string id = I->destroyed_id(out);
        exc = throw_err(ctx, id.empty() ? std::string("entity was destroyed; check entity.alive before using it")
                                        : "entity '" + id + "' was destroyed; check entity.alive before using it");
        return false;
    }
    return true;
}

// In a session the server alone changes the scene and makes what is replicated; "" when this machine may.
std::string_view client_refusal(Impl& I) {
    return I.host->net_role() == ScriptNetRole::Client
               ? "In a multiplayer session this is the server's to do. Call it: this.call(\"name\", args) runs the "
                 "server's handler (docs/MULTIPLAYER.md), or leave the session first: net.leave()."
               : "";
}

// The entity of the behaviour whose code runs (factoria.js `running.of`); none outside one, and after an `await`.
Entity running_entity(Impl& I) {
    if (!I.running.valid()) return kNullEntity;
    JSContext* ctx = I.ctx;
    Entity e = kNullEntity;
    const JSValue of = JS_GetPropertyStr(ctx, I.running.get(), "of");
    if (JS_IsObject(of)) {
        const JSValue entity = JS_GetPropertyStr(ctx, of, "entity");
        if (JS_IsObject(entity)) {
            const JSValue h = JS_GetPropertyStr(ctx, entity, "$h");
            if (JS_IsNumber(h)) e = ent_from(ctx, h);
            JS_FreeValue(ctx, h);
        }
        JS_FreeValue(ctx, entity);
    }
    JS_FreeValue(ctx, of);
    return e;
}

// The devices the running code reads: in a network session, those of the player that owns its entity
// (docs/MULTIPLAYER.md, "Your own character without delay").
Input& read_input(Impl& I) {
    if (!I.host->routes_input()) return I.host->input();
    const Entity e = running_entity(I);
    if (!e.is_null()) return I.host->input_for(e);
    if (I.promiseJob > 0)
        if (Input* other = I.host->input_after_await()) return *other;
    return I.host->input();
}

// Around a physics query of a behaviour: in a network session a server judges it where the player of the behaviour's
// entity saw the others (Networked.rewindHits).
struct PastQuery {
    explicit PastQuery(Impl& I) : host(I.host->routes_input() ? I.host : nullptr) {
        if (host) host->query_begin(running_entity(I));
    }
    ~PastQuery() {
        if (host) host->query_end();
    }
    PastQuery(const PastQuery&) = delete;
    PastQuery& operator=(const PastQuery&) = delete;
    ScriptHost* host;
};

// Whether this machine may not make a Networked entity now: a client, outside a behaviour it predicts.
std::string_view spawn_refusal(Impl& I, Entity by) {
    const std::string_view why = client_refusal(I);
    return why.empty() || (!by.is_null() && I.host->net_predicts(by)) ? std::string_view() : why;
}

// On a client, a replicated field is the server's: a script that writes it is told once per field, with the way to do it.
void note_server_field(Impl& I, Entity e, std::string_view component, std::string_view field) {
    if (e.is_null() || !I.host->net_replaces(e, component, field)) return;
    const std::string name = std::string(component) + "." + std::string(field);
    if (!I.netWriteWarned.insert(name).second) return;
    FA_WARN("script",
            "this client changed '{}' of '{}', which is replicated: the server's value replaces it. Change it on the "
            "server (this.call(\"name\", args) runs a method there, or static runsOn = \"server\"), or leave it out "
            "of Networked.fields.",
            name, I.host->world().id_of(e));
}

#define NATIVE(name) JSValue n_##name(JSContext* ctx, JSValueConst thisv, int argc, JSValueConst* argv)
#define SETUP                                                                                                          \
    Impl* I = impl_of(ctx);                                                                                            \
    World& W = I->host->world();                                                                                       \
    (void)I;                                                                                                           \
    (void)W;                                                                                                           \
    (void)thisv;                                                                                                       \
    (void)argc;                                                                                                        \
    (void)argv
#define ENTITY(var, idx)                                                                                               \
    Entity var;                                                                                                        \
    {                                                                                                                  \
        JSValue exc_ = JS_UNDEFINED;                                                                                   \
        if (!need_entity(I, ctx, (idx) < argc ? argv[idx] : JS_UNDEFINED, var, exc_)) return exc_;                     \
    }

const TypeInfo* find_type(JSContext* ctx, const std::string& name, JSValue* exc) {
    const TypeRegistry& reg = TypeRegistry::global();
    const TypeInfo* t = reg.find(name);
    if (!t) {
        auto& fixed = impl_of(ctx)->caseFixed;
        if (const auto hit = fixed.find(name); hit != fixed.end())
            return hit->second;  // a wrong case seen before: no search, no warning
        t = reg.find_ci(name);
        // Names are case-sensitive everywhere else (scene files, commands, the typings): it works here, once, with a warning.
        if (t && fixed.size() < 1024) fixed.emplace(name, t);
        if (t && impl_of(ctx)->caseWarned.insert(name).second)
            log(LogLevel::Warn, "script",
                "the component is called '" + t->name + "', not '" + name + "': use entity.get(\"" + t->name +
                    "\") (names are case-sensitive in scene files, commands and the typings; this call works, this "
                    "warning shows once)");
    }
    if (!t) {
        // A component the player's profile left out (a RigidBody3D in the small player) exists in the full player: say that it is
        // not in this one, with the same words as the scene loader, and do not suggest a similar name.
        if (const auto gone = reg.find_unavailable(name)) {
            *exc = throw_err(ctx, feature_unavailable_error(gone->name, gone->feature,
                                                            "the script call that names the component '" + name + "'")
                                      .to_string());
            return nullptr;
        }
        const std::string sug = reg.suggest(name);
        // The closest names by edit distance (case-insensitive), nearest first, so a wrong guess still shows where to look.
        std::vector<std::pair<std::size_t, std::string>> ranked;
        for (const TypeInfo* c : reg.all())
            if (c->name != "EntityInfo") ranked.emplace_back(edit_distance(name, c->name), c->name);
        std::stable_sort(ranked.begin(), ranked.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
        std::string closeNames;
        for (std::size_t i = 0; i < ranked.size() && i < 4; ++i) closeNames += (i ? ", " : "") + ranked[i].second;
        *exc = throw_err(ctx, "unknown component '" + name + "'" +
                                  (sug.empty() ? std::string(".") : "; did you mean '" + sug + "'?") +
                                  " The closest of the " + std::to_string(ranked.size()) +
                                  " components: " + closeNames + "; all of them: `factoria api components`");
    }
    return t;
}

// Resolves (entity handle | -1 for scene settings, type index) to engine memory. `write` false: the caller only reads
// through `obj` (the const lookup: a read of a Transform or an EntityInfo must not drop the hierarchy cache, World::world_matrix).
bool resolve_obj(Impl* I, JSContext* ctx, JSValueConst h, JSValueConst ti, void*& obj, const TypeInfo*& type,
                 Entity& ent, JSValue& exc, bool write) {
    World& W = I->host->world();
    double tid = 0;
    JS_ToFloat64(ctx, &tid, ti);
    type = TypeRegistry::global().get(static_cast<TypeId>(tid));
    if (!type) {
        exc = throw_err(ctx, "internal error: unknown component type index");
        return false;
    }
    double hd = 0;
    JS_ToFloat64(ctx, &hd, h);
    if (hd < 0) {
        obj = &W.settings();
        ent = kNullEntity;
        return true;
    }
    if (!need_entity(I, ctx, h, ent, exc)) return false;
    obj = write ? W.get(ent, *type) : const_cast<void*>(std::as_const(W).get(ent, *type));
    if (!obj) {
        exc = throw_err(ctx, "entity '" + W.id_of(ent) + "' has no " + type->name +
                                 " component (it was removed, or never added: entity.add(\"" + type->name + "\"))");
        return false;
    }
    return true;
}

// ---- ArrayI32 / ArrayF32 / ArrayU8 fields ------------------------------------------------------------------------------
// A read gives a typed array holding a COPY of the field (Int32Array, Float32Array, Uint8Array); a write takes a typed
// array or a plain array of numbers, validates every element and replaces the field only when all are good.
template <class T>
JSTypedArrayEnum js_array_type() {
    if constexpr (std::is_same_v<T, std::int32_t>)
        return JS_TYPED_ARRAY_INT32;
    else if constexpr (std::is_same_v<T, float>)
        return JS_TYPED_ARRAY_FLOAT32;
    else
        return JS_TYPED_ARRAY_UINT8;
}

template <class T>
JSValue array_to_js(JSContext* ctx, const TypedArray<T>& a) {
    static const std::uint8_t kNone = 0;  // JS_NewArrayBufferCopy of an empty array still needs a pointer
    JSValue buf = JS_NewArrayBufferCopy(ctx, a.empty() ? &kNone : reinterpret_cast<const std::uint8_t*>(a.cdata()),
                                        a.size() * sizeof(T));
    if (JS_IsException(buf)) return buf;
    JSValue arr = JS_NewTypedArray(ctx, 1, &buf, js_array_type<T>());
    JS_FreeValue(ctx, buf);
    return arr;
}

template <class T>
JSValue array_from_js(JSContext* ctx, const FieldInfo& f, const std::string& what, TypedArray<T>& dst, JSValueConst v) {
    constexpr bool integral = std::is_integral_v<T>;
    const int jsType = JS_GetTypedArrayType(v);
    const bool typed = jsType >= 0;
    const std::string expected =
        integral ? (std::is_same_v<T, std::uint8_t> ? "a Uint8Array or an array of integers from 0 to 255"
                                                    : "an Int32Array or an array of integers")
                 : "a Float32Array or an array of numbers";
    if (!typed && !JS_IsArray(v)) {
        CStr s(ctx, v);
        return throw_err(ctx, std::format("{} expects {}, got {}", what, expected,
                                          JS_IsUndefined(v) ? "undefined" : "'" + s.str() + "'"));
    }
    int64_t length = 0;
    {
        JSValue l = JS_GetPropertyStr(ctx, v, "length");
        JS_ToInt64(ctx, &length, l);
        JS_FreeValue(ctx, l);
    }
    if (length < 0) length = 0;
    if (static_cast<std::uint64_t>(length) > kMaxTypedArrayElements)  // before anything is allocated
        return throw_err(
            ctx, std::format("{} holds at most {} elements, the array has {}", what, kMaxTypedArrayElements, length));
    const std::size_t n = static_cast<std::size_t>(length);
    double lo = integral ? double(std::numeric_limits<T>::lowest()) : -double(FLT_MAX);
    double hi = integral ? double(std::numeric_limits<T>::max()) : double(FLT_MAX);
    const bool ranged = f.minValue != f.maxValue;
    if (ranged) {
        lo = std::max(lo, double(f.minValue));
        hi = std::min(hi, double(f.maxValue));
    }
    // What an element must be, for the error text.
    // A bound as the field's author wrote it (0.3, not the 0.30000001192092896 of the float widened to a double).
    auto bound = [](double v) {
        if constexpr (integral) {
            return std::format("{}", std::int64_t(v));
        } else {
            // The shortest text that reads back as the same float (to_json rounds to 4 decimals: 0.00001 would show 0).
            const float fv = float(v);
            if (fv == std::floor(fv) && std::fabs(fv) < 1e15f) return std::format("{}", std::int64_t(fv));
            char buf[64];
            // Fixed notation (0.00001, not 1e-05) unless the number is huge.
            const auto r = std::fabs(fv) < 1e15f ? std::to_chars(buf, buf + sizeof(buf), fv, std::chars_format::fixed)
                                                 : std::to_chars(buf, buf + sizeof(buf), fv);
            return std::string(buf, r.ptr);
        }
    };
    auto must_be = [&] {
        if constexpr (integral)
            return std::format("an integer from {} to {}", bound(lo), bound(hi));
        else
            return ranged ? std::format("a number from {} to {}", bound(lo), bound(hi))
                          : std::string("a finite number");
    };
    auto bad = [&](double d) { return !std::isfinite(d) || d < lo || d > hi || (integral && d != std::floor(d)); };
    // `out` is sized only where the JS side already holds that memory (a typed array); an Array is read element by element and
    // may be sparse (`new Array(1 << 24)` holds nothing and fails at [0]), so it grows as the elements are accepted.
    std::vector<T> out;
    // Fast path: a typed array of the field's own element type is copied as bytes, then checked in place.
    const bool sameType = typed && (jsType == int(js_array_type<T>()) ||
                                    (std::is_same_v<T, std::uint8_t> && jsType == JS_TYPED_ARRAY_UINT8C));
    bool copied = false;
    if (sameType && n > 0) {
        std::size_t off = 0, len = 0, per = 0;
        JSValue buf = JS_GetTypedArrayBuffer(ctx, v, &off, &len, &per);
        if (JS_IsException(buf)) {
            JS_FreeValue(ctx, JS_GetException(ctx));
        } else {
            std::size_t size = 0;
            const std::uint8_t* data = JS_GetArrayBuffer(ctx, &size, buf);
            if (!data) JS_FreeValue(ctx, JS_GetException(ctx));  // a detached buffer: the element loop below reports it
            if (data && per == sizeof(T) && len == n * sizeof(T) && off + len <= size) {
                out.resize(n);
                std::memcpy(out.data(), data + off, len);
                copied = true;
            }
            JS_FreeValue(ctx, buf);
        }
        if (copied) {
            for (std::size_t i = 0; i < n; ++i)
                if (bad(double(out[i])))
                    return throw_err(ctx, std::format("{}[{}] must be {}, got {}", what, i, must_be(), out[i]));
        }
    }
    if (!copied) {
        out.reserve(std::min<std::size_t>(n, 65536));
        for (std::size_t i = 0; i < n; ++i) {
            JSValue x = JS_GetPropertyUint32(ctx, v, static_cast<uint32_t>(i));
            double d = 0;
            const bool number = JS_IsNumber(x);
            if (number) JS_ToFloat64(ctx, &d, x);
            if (!number || bad(d)) {
                CStr s(ctx, x);
                std::string got = JS_IsUndefined(x) ? "undefined" : number ? s.str() : "'" + s.str() + "'";
                JS_FreeValue(ctx, x);
                return throw_err(ctx, std::format("{}[{}] must be {}, got {}", what, i, must_be(), got));
            }
            JS_FreeValue(ctx, x);
            out.push_back(static_cast<T>(d));
        }
    }
    dst.assign(out.data(), out.size());
    return JS_UNDEFINED;
}

int float_count(FieldKind k) {
    switch (k) {
        case FieldKind::Vec2: return 2;
        case FieldKind::Vec3: return 3;
        case FieldKind::Vec4:
        case FieldKind::Color:
        case FieldKind::Rect: return 4;
        default: return 0;
    }
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// destroyed-id memory
// ---------------------------------------------------------------------------------------------------------------------
void Impl::remember_destroyed(Entity e, const std::string& id) {
    destroyedIds[e.bits()] = id;
    destroyedOrder.push_back(e.bits());
    if (destroyedOrder.size() > 8192) {
        for (size_t i = 0; i < 4096; ++i) destroyedIds.erase(destroyedOrder[i]);
        destroyedOrder.erase(destroyedOrder.begin(), destroyedOrder.begin() + 4096);
    }
}

std::string Impl::destroyed_id(Entity e) const {
    auto it = destroyedIds.find(e.bits());
    return it == destroyedIds.end() ? std::string() : it->second;
}

// ---------------------------------------------------------------------------------------------------------------------
// storage
// ---------------------------------------------------------------------------------------------------------------------
namespace {
// The path a damaged storage.json is kept at: storage.corrupt.json, or storage.corrupt.2.json, .3... when an earlier
// damaged start already left one (the first one is never replaced: it is usually the most informative).
std::filesystem::path corrupt_keep_path() {
    const std::filesystem::path dir = fs::user_dir();
    std::error_code ec;
    std::filesystem::path p = dir / "storage.corrupt.json";
    for (int n = 2; std::filesystem::exists(p, ec) && n < 1000; ++n)
        p = dir / ("storage.corrupt." + std::to_string(n) + ".json");
    return p;
}
}  // namespace

namespace {
std::string read_whole_file(const std::filesystem::path& file, bool& ok) {
    fa::fs::ReadStream f(file, std::ios::binary);
    ok = bool(f);
    std::stringstream ss;
    if (f) ss << f.rdbuf();
    return ss.str();
}

// Keeps a damaged file under a name nothing else uses, and says so. Returns false when it could not be kept.
// `move` false: the file stays where it is and only a copy is kept (storage.restoreFromCloud, which replaces the file itself afterwards:
// a write that fails then leaves the old file in place).
bool keep_damaged(const std::filesystem::path& file, const std::string& text, const std::string& what,
                  const std::string& why = "does not parse (damaged by a crash or a bad edit?)", bool move = true) {
    const std::filesystem::path keep = corrupt_keep_path();
    std::error_code ec;
    if (move)
        fs::replace_file(file, keep, ec);
    else
        ec = std::make_error_code(std::errc::operation_not_supported);
    if (ec) {  // e.g. another volume (or a copy was asked for): copy the bytes instead
        auto w = fs::write_bytes(keep.generic_string(), text.data(), text.size());
        if (!w) {
            log(LogLevel::Warn, "script",
                what + " " + why + " and could not be kept as " + keep.string() + ": " + w.error().message +
                    ". The next save will replace it; copy it by hand now if it matters.");
            return false;
        }
    }
    fs::user_dir_changed();
    log(LogLevel::Warn, "script",
        what + " " + why + "; it was kept as " + keep.filename().string() + " in " + fs::user_dir().string() +
            (move ? " and the game starts without it. A script can check storage.corrupt at start to tell the player."
                  : "."));
    return true;
}
}  // namespace

storage_files::KeyMaterial Impl::storage_material() const {
    storage_files::KeyMaterial m;
    if (host) {
        host->storage_key_material(m.secret, m.gameId);
        m.appId = host->storage_secret_store_app();
        // The platform account: the last known player (platform.player), "" when nobody is signed in. The backend is part of it:
        // a Steam id and a Game Center id are not one namespace.
        if (PlatformServices* services = host->platform_services()) {
            const Json player = services->player();
            const std::string id = player.value("id", std::string());
            if (player.value("signedIn", false) && !id.empty())
                m.accountId = services->info().value("backend", std::string("none")) + ":" + id;
        }
    }
    m.cache = &storeCache;
    m.acceptV1 = &storageAcceptV1;
    return m;
}

namespace {
// Whether the file of `key` on disk is a v2 file (sealed with the store's key): "keyVersion": 2 in its text. A file that cannot be
// read is not.
bool file_is_v2(const std::filesystem::path& file) {
    bool ok = false;
    const std::string text = read_whole_file(file, ok);
    return ok && text.find("\"keyVersion\": 2") != std::string::npos;
}
}  // namespace

bool Impl::storage_v2_locked(const std::string& key) const {
    for (const StorageProblem& p : storageProblems)
        if (p.key == key && p.blocking) return true;
    if (const auto m = storageMeta.find(key);
        m != storageMeta.end() && m->second.encrypted && m->second.keyVersion == 2)
        return true;
    return storageMode == StorageMode::Persistent && file_is_v2(storage_files::dir() / storage_files::file_name(key));
}

bool Impl::storage_plan_seal(const std::string& key, bool rollback, storage_files::SealPlan& plan,
                             storage_files::Reason& reason, std::string& error, bool account) {
    if (rollback) {  // a counter is about to be made: the next load must not take a cached "no counters" for the truth
        storeCache.rollbackCounters.reset();
    }
    if (!account) {
        const auto m = storageMeta.find(key);
        if (m != storageMeta.end() && m->second.encrypted && m->second.keyVersion == 3) {
            error = "'" + key +
                    "' was written with cloud: true (bound to the platform account, mirrored to the cloud), and a save "
                    "without it "
                    "would leave the cloud copy behind and open on another account's behalf. Pass { encrypt: true, "
                    "cloud: true } "
                    "again, or drop the key first with storage.remove('" +
                    key + "')";
            return false;
        }
    }
    // A key that was written with rollback protection stays protected: a file without its number would be refused at the next
    // start as an older copy, and the player's save with it.
    if (!rollback) {
        const auto m = storageMeta.find(key);
        if (m != storageMeta.end() && m->second.rollback) {
            error =
                "'" + key +
                "' was written with rollback protection, and a save without a number would be refused as an older "
                "copy at the next start. Pass { encrypt: true, rollback: true } again, or drop the protection first "
                "with storage.resetProtection('" +
                key + "')";
            return false;
        }
    }
    const auto planned = storageCounters.find(key);
    auto r = storage_files::plan_seal(storage_material(), key, rollback,
                                      planned == storageCounters.end() ? 0 : planned->second, reason, account);
    if (!r && reason == storage_files::Reason::NotSignedIn) {
        error = "nobody is signed in to the platform, and cloud: true binds the save to the player's account. Sign in "
                "first "
                "(await platform.signIn(), or wait for platform.on(\"player\")) and save again, or save without cloud: "
                "true "
                "(this device only)";
        return false;
    }
    if (!r && !account && reason == storage_files::Reason::Unavailable && !rollback) {
        // The store does not answer. A key with no v2 save yet is sealed with the project's secret alone (said in the log, and
        // sealed again with the store's key at the first load that finds the store), but a key that has a v2 save is never
        // made over: that would replace the player's save by one the next start cannot tell from a downgrade.
        if (storage_v2_locked(key)) {
            error = r.error().message + ". The v2 save of '" + key +
                    "' is not overwritten with a weaker key while the store does not answer: try again when it does "
                    "(storage.resetProtection('" +
                    key + "') opens it again), or drop that save with storage.remove('" + key + "')";
            return false;
        }
        if (storage_files::migrated_hint_exists() || (storeCache.migrated && *storeCache.migrated)) {
            // A device that moved to the store's keys refuses a file sealed with the project's secret alone at the next start
            // (the migration marker), so writing one now would lose the save: the game saves again when the store answers.
            error = r.error().message + ". This device already moved its saves to the secret store's key, so '" + key +
                    "' is not sealed with the project's secret alone (the next start would refuse that file): save "
                    "again when "
                    "the store answers";
            return false;
        }
        r = storage_files::plan_seal_v1(storage_material(), key, r.error().message);
        reason = storage_files::Reason::None;
    }
    if (!r) {
        error = r.error().message + (r.error().hint.empty() ? "" : ". " + r.error().hint);
#if defined(__EMSCRIPTEN__)
        if (rollback && reason == storage_files::Reason::Unavailable && host &&
            !host->storage_secret_store_app().empty()) {
            // The browser's store answers later: ask it for this key's counter now, the next try finds it ready.
            secret_store_prepare(host->storage_secret_store_app(), {storage_files::counter_name(key)});
            error += " (the browser's store was asked for this save's counter: try again in a moment)";
        }
#endif
        return false;
    }
    plan = std::move(r.value());
    if (!plan.fallbackNote.empty() && !storageFallbackLogged) {  // once per run: a save does not log on every write
        storageFallbackLogged = true;
        log(LogLevel::Warn, "script",
            "saves are sealed with the project's secret alone (the v1 key): " + plan.fallbackNote);
    }
    if (plan.counter) storageCounters[key] = plan.counter;
    return true;
}

void Impl::storage_write(const std::string& key, bool compress, storage_files::SealPlan* seal, std::string* encodeError,
                         storage_files::Reason* reason) {
    const std::string valueText = storage[key].dump(-1, ' ', false, Json::error_handler_t::replace);
    storage_files::Seal sealing;
    if (seal && seal->key) {
        sealing.key = seal->key.get();
        sealing.version = seal->version;
        sealing.counter = seal->counter;
    }
    // The key stays until the end (a number another copy took meanwhile is written again, finish_sealed_write), then it is zeroed.
    const auto done = [&] {
        if (seal) seal->key.reset();
    };
    auto encoded = storage_files::encode_sealed(key, valueText, compress, sealing);
    if (!encoded) {
        done();
        const std::string what = "cannot encode storage key '" + key + "'";
        const Error& e = encoded.error();
        if (encodeError)
            *encodeError = what + ": " + e.message + (e.hint.empty() ? "" : ". " + e.hint);
        else
            log(LogLevel::Warn, "script", what + ": " + e.message);
        return;
    }
    std::string text = std::move(encoded.value());
    const std::filesystem::path file = storage_files::dir() / storage_files::file_name(key);
    auto r = fs::write_bytes(file.generic_string(), text.data(), text.size());  // temporary file, then rename: atomic
    if (!r) {
        done();
        log(LogLevel::Warn, "script",
            "cannot write " + file.string() + " for storage key '" + key + "': " + r.error().message);
        return;
    }
    const bool sealed = seal && sealing.key;
    std::string message;
    storage_files::Reason why = storage_files::Reason::None;
    if (sealing.counter) {  // the store's counter follows the file (see Writer::run)
        message = storage_files::finish_sealed_write(file, key, valueText, compress, sealing, seal->appId,
                                                     seal->counterName, text, why);
        storageCounters[key] = sealing.counter;
    }
    done();
    storageMeta[key] = {compress, static_cast<std::int64_t>(text.size()), sealed,
                        false,    sealed ? sealing.version : 1,           sealing.counter != 0};
    fs::user_dir_changed();  // the web build copies the save folder to the browser's storage
    if (!message.empty()) {
        if (reason) *reason = why;
        if (encodeError)
            *encodeError = message;
        else
            log(LogLevel::Warn, "script", "storage key '" + key + "': " + message);
    }
}

void Impl::prepare_secret_store() {
#if defined(__EMSCRIPTEN__)
    if (!host || storageMode != StorageMode::Persistent) return;
    const std::string app = host->storage_secret_store_app();
    if (app.empty()) return;  // no store for this project
    {
        std::string secret, gameId;
        host->storage_key_material(secret, gameId);
        if (secret.empty()) return;  // the game seals nothing: no key to make in the browser, no warnings
    }
    // The counters of the sealed saves (a rollback counter is checked for every sealed file, with a number or without), and the
    // migration marker. The key names come from the files' "key" (a file is read once, here).
    std::vector<std::string> counters{storage_files::kMigratedCounter, storage_files::kRollbackCounter};
    std::error_code ec;
    for (std::filesystem::directory_iterator it(storage_files::dir(), ec), end; !ec && it != end; it.increment(ec)) {
        if (!it->is_regular_file(ec) || it->path().extension() != ".json") continue;
        bool ok = false;
        const std::string text = read_whole_file(it->path(), ok);
        if (!ok || text.find("\"enc\"") == std::string::npos) continue;
        Json j = parse_json_lenient(text);
        if (j.is_object() && j.contains("key") && j["key"].is_string())
            counters.push_back(storage_files::counter_name(j["key"].get<std::string>()));
    }
    std::weak_ptr<bool> alive = storeAlive;
    secret_store_prepare_derive(app, {secret_derivation(storage_files::kStoreKeyName, storage_files::kStoreKeyInfo)},
                                [this, alive, app, counters](Result<void> derived) {
                                    if (alive.expired()) return;
                                    if (!derived)
                                        log(LogLevel::Warn, "script",
                                            "the browser's secret store is not ready for the saves, so sealed saves "
                                            "with a store key stay closed: " +
                                                derived.error().message);
                                    auto reopen = [this, alive] {
                                        if (alive.expired()) return;
                                        // What the first load refused for want of the prepared store opens now; nothing else is
                                        // touched. A key the game wrote since stays as the game wrote it. What the first load
                                        // cached from an unprepared store (the marker, the counters' flag) is read again.
                                        storeCache.migrated.reset();
                                        storeCache.rollbackCounters.reset();
                                        std::vector<std::filesystem::path> again;
                                        std::erase_if(storageProblems, [&](const StorageProblem& p) {
                                            if (p.reason != "unavailable") return false;
                                            if (!storage.contains(p.key)) again.push_back(p.file);
                                            return true;
                                        });
                                        for (const std::filesystem::path& f : again) load_storage_file(f);
                                        migrate_storage();  // the v1 files the first load could not seal again
                                        if (storageProblems.empty() && !storageDamage) storageCorrupt = false;
                                    };
                                    secret_store_prepare(app, counters, [reopen, alive](Result<void>) {
                                        if (!alive.expired()) reopen();
                                    });
                                });
#endif
}

void Impl::storage_remove_file(const std::string& key) {
    if (storageMode == StorageMode::Memory) return;
    std::error_code ec;
    fs::remove_file(storage_files::dir() / storage_files::file_name(key), ec);
    fs::user_dir_changed();
}

void Impl::storage_forget_counters(const std::set<std::string>& keys) {
    if (keys.empty() || storageMode != StorageMode::Persistent || !host) return;
    for (const std::string& key : keys) storageCounters.erase(key);
    const std::string appId = host->storage_secret_store_app();
    if (appId.empty()) return;
    for (const std::string& key : keys) {
        // Removing what is not there is not an error. A counter that stays would refuse the next file of this key that carries
        // no number (an encrypt-only set), so a failure is said.
        auto erased = secret_store_erase(appId, storage_files::counter_name(key));
        if (!erased)
            log(LogLevel::Warn, "script",
                "storage.remove('" + key + "') could not forget the secret store's counter of that key (" +
                    erased.error().message + "): a later save of '" + key +
                    "' without rollback: true would be refused at the next start until " + "storage.resetProtection('" +
                    key + "') forgets it");
    }
}

void Impl::storage_probe_cloud() {
    if (!host || storageProblems.empty()) return;
    PlatformServices* services = host->platform_services();
    if (!services || !services->has_service("cloudSave")) return;
    for (const StorageProblem& p : storageProblems) {
        if (p.cloud) continue;
        const bool pending =
            std::any_of(storageProbes.begin(), storageProbes.end(), [&](const auto& pr) { return pr.second == p.key; });
        if (pending) continue;
        auto started = services->start("cloud.stat", Json::object({{"key", storage_files::cloud_name(p.key)}}));
        if (!started) continue;  // the platform refused the request itself: no offer
        storageProbes[started.value().id] = p.key;
        if (started.value().answer)
            storage_probe_answer(*started.value().answer);  // answered at once: it is not queued
    }
}

bool Impl::storage_probe_answer(const PlatformAnswer& answer) {
    const auto it = storageProbes.find(answer.id);
    if (it == storageProbes.end()) return false;
    const std::string key =
        it->second;  // "": asked for the account before the last sign-in change, the answer is dropped
    storageProbes.erase(it);
    if (!key.empty() && answer.ok && answer.result.is_object() && answer.result.value("exists", false))
        for (StorageProblem& p : storageProblems)
            if (p.key == key) p.cloud = true;
    return true;
}

void Impl::storage_account_changed() {
    if (!storageLoaded || storageMode != StorageMode::Persistent || storageTextHook) return;
    // The same account again (a sign-in answer or a player event that names nobody new): what was opened or refused stays so.
    const std::string account = storage_material().accountId;
    if (account == storageAccount) return;
    storageAccount = account;
    storage_drain();
    // A value that was opened with the account before (keyVersion 3) is dropped from memory and read again with the new one: it
    // becomes a notSignedIn or otherAccount problem for an account that is not its owner, instead of being written back, sealed with
    // that account's key and uploaded to its cloud, by the next cloud set. A value that is only in memory (its file could not be
    // written) has nothing to read again and stays.
    struct Again {
        std::string key;
        std::filesystem::path file;
    };
    std::vector<Again> again;
    for (const auto& [key, meta] : std::map<std::string, StorageMeta>(storageMeta.begin(), storageMeta.end())) {
        if (!meta.encrypted || meta.keyVersion != 3) continue;
        const std::filesystem::path file = storage_files::dir() / storage_files::file_name(key);
        std::error_code ec;
        if (!std::filesystem::exists(file, ec)) continue;
        storage.erase(key);
        storageMeta.erase(key);
        storageCounters.erase(key);
        again.push_back({key, file});
    }
    // What a missing or another account refused is read again too (the file is intact: it opens for the account that saved it).
    std::erase_if(storageProblems, [&](const StorageProblem& p) {
        if (p.reason != "notSignedIn" && p.reason != "otherAccount" && p.reason != "unavailable") return false;
        if (!storage.contains(p.key)) again.push_back({p.key, p.file});
        return true;
    });
    for (const Again& a : again) {
        load_storage_file(a.file);
        // A file that could not be read now (a share that is gone, a file held by another program) is neither a value nor a
        // problem after the load: the script would see an empty key and write over the intact file. It is a problem instead.
        const bool known =
            storage.contains(a.key) || std::any_of(storageProblems.begin(), storageProblems.end(),
                                                   [&](const StorageProblem& p) { return p.key == a.key; });
        if (!known)
            storageProblems.push_back(
                {a.key, "unavailable",
                 "the file could not be read again after the signed-in account changed: it stays where it is "
                 "and the next start, a later sign-in or account change, or storage.resetProtection(key) reads it",
                 a.file});
    }
    if (!again.empty() && storageProblems.empty() && !storageDamage) storageCorrupt = false;
    storageProbes
        .clear();  // an answer in flight is for the account before (the script ignores an answer nobody asked for)
    for (StorageProblem& p : storageProblems) p.cloud = false;
    storage_probe_cloud();
}

void Impl::storage_drain() { storageWriter.drain(); }

void Impl::load_storage_file(const std::filesystem::path& file) {
    bool ok = false;
    const std::string text = read_whole_file(file, ok);
    if (!ok) return;
    const storage_files::KeyMaterial material = storage_material();
    storage_files::Decoded d;
    std::string problem;
    if (!storage_files::decode(text, d, problem, &material)) {
        storageCorrupt = true;
        if (d.reason != storage_files::Reason::None) {
            // The file is intact: the secret store is why it does not open now. It stays where it is (a keyring that is
            // unlocked later opens it) and storage.problems says why; nothing is kept aside or replaced here.
            storageProblems.push_back({d.key, storage_files::reason_name(d.reason), problem, file});
            log(LogLevel::Warn, "script",
                "the storage file " + file.filename().string() + " (" + problem +
                    ") was left where it is and its value is missing: storage.problems says why");
            return;
        }
        storageDamage = true;
        const bool sealed = !d.key.empty() && text.find("\"enc\"") != std::string::npos;
        keep_damaged(file, text, "the storage file " + file.filename().string() + " (" + problem + ")");
        // A sealed save that did not authenticate: the game can offer the player's cloud copy of it (storage.problems, reason
        // "damaged"). The file is kept aside already, so the key may be written again.
        if (sealed) {
            StorageProblem damaged{d.key, "damaged", problem, file};
            damaged.blocking = false;
            storageProblems.push_back(std::move(damaged));
        }
        return;
    }
    storageMeta[d.key] = {
        d.compressed, static_cast<std::int64_t>(text.size()), d.encrypted, true, d.keyVersion, d.counter != 0, file};
    if (d.counter) storageCounters[d.key] = d.counter;
    if (d.raiseTo) {  // the store's counter is behind the file (see Writer::run): catch it up, one store write
        storage_files::Reason why = storage_files::Reason::None;
        const std::string message =
            storage_files::raise_counter(material.appId, storage_files::counter_name(d.key), d.raiseTo, d.key, why);
        if (!message.empty()) log(LogLevel::Warn, "script", "storage key '" + d.key + "': " + message);
    }
    storage[d.key] = std::move(d.value);
}

void Impl::load_storage() {
    if (storageLoaded) return;
    storageLoaded = true;
    storage_drain();
    storage = Json::object();
    storageMeta.clear();
    storageCorrupt = false;
    storageDamage = false;
    storeCache.clear();               // a load asks the secret store again: its key may have changed since the last one
    storeCache.cacheFailures = true;  // ... but a store that fails is asked once for the whole load
    struct EndOfLoad {
        Impl& impl;
        ~EndOfLoad() {
            storage_files::StoreCache& cache = impl.storeCache;
            cache.cacheFailures = false;
            cache.failure.reset();
            cache.counterDown = false;
            cache.migrated.reset();  // read once per load, never trusted past it
            cache.rollbackCounters.reset();
            impl.storage_probe_cloud();  // a problem key the platform's cloud has a copy of says so (storage.problems[].cloud)
        }
    } endOfLoad{*this};
    storageProblems.clear();
    storageCounters.clear();
    storageAcceptV1.clear();
    storageAccount = storage_material().accountId;  // the account every value of this load is opened with
    const bool hooked = storageTextHook.has_value();
    if (storageMode == StorageMode::Memory && !hooked) return;
    if (hooked) {  // a test: the text stands for an old storage.json; nothing is on disk to read or keep
        Json j = parse_json_lenient(*storageTextHook);
        if (j.is_object()) {
            storage = std::move(j);
            return;
        }
        storageCorrupt = true;
        log(LogLevel::Warn, "script",
            "the text game.setStorageText gave does not parse: storage.corrupt is true and storage starts empty (a "
            "test never "
            "writes the real save)");
        return;
    }
    // One file per key.
    std::error_code ec;
    std::vector<std::filesystem::path> files;
    for (std::filesystem::directory_iterator it(storage_files::dir(), ec), end; !ec && it != end; it.increment(ec))
        if (it->is_regular_file(ec) && it->path().extension() == ".json") files.push_back(it->path());
    std::sort(files.begin(), files.end());
    for (const std::filesystem::path& file : files) load_storage_file(file);
    migrate_storage();
    // This device moved to the store's keys (the marker was read as set): the folder remembers it, so a start whose store does not
    // answer does not make a new key with the project's secret alone (that file would be refused at the next start).
    if (storeCache.migrated && *storeCache.migrated) storage_files::write_migrated_hint();
    // An older storage.json (every key in one file) is split into key files, then set aside: keys that already have a
    // file keep it. The old file is renamed only after every key file is written, so an interruption loses nothing.
    const std::filesystem::path legacy = fs::user_dir() / "storage.json";
    if (!std::filesystem::exists(legacy, ec)) return;
    bool ok = false;
    const std::string text = read_whole_file(legacy, ok);
    if (!ok) return;
    Json j = parse_json_lenient(text);
    if (!j.is_object()) {
        storageCorrupt = true;
        storageDamage = true;
        keep_damaged(legacy, text, "storage.json");
        return;
    }
    bool allWritten = true;
    for (auto it = j.begin(); it != j.end(); ++it) {
        if (it.key().empty() || storage.contains(it.key())) continue;
        storage[it.key()] = it.value();
        storage_write(it.key(), false);
        if (!storageMeta.count(it.key())) allWritten = false;
    }
    if (!allWritten) return;  // keep storage.json where it is; the next start tries again
    fs::replace_file(legacy, fs::user_dir() / "storage.migrated.json", ec);
    if (ec)
        log(LogLevel::Warn, "script",
            "storage.json was split into " + storage_files::dir().string() +
                " but could not be set aside: " + ec.message());
    else
        log(LogLevel::Info, "script",
            "storage.json was split into one file per key in " + storage_files::dir().string() +
                "; the old file is now storage.migrated.json");
    fs::user_dir_changed();
}

void Impl::migrate_storage() {
    if (storageMode != StorageMode::Persistent || storageTextHook || !host) return;
    const storage_files::KeyMaterial material = storage_material();
    if (material.appId.empty() || material.secret.empty()) return;  // no store here: v1 files open as before
    std::vector<std::string> v1Keys;
    for (const auto& [key, m] : storageMeta)
        if (m.encrypted && m.keyVersion == 1 && storage.contains(key)) v1Keys.push_back(key);
    std::size_t pending = 0;
    std::string why;
    for (const std::string& key : v1Keys) {
        const Impl::StorageMeta before = storageMeta[key];
        storage_files::Reason reason = storage_files::Reason::None;
        auto plan = storage_files::plan_seal(material, key, false, 0, reason);
        std::string error;
        if (plan) {
            storage_files::SealPlan sealPlan = std::move(plan.value());
            storage_write(key, before.compressed, &sealPlan, &error, &reason);
            const auto after = storageMeta.find(key);
            if (error.empty() && after != storageMeta.end() && after->second.keyVersion == 2) {
                // A file under another name than its key's is replaced by the new one, so the old v1 file does not stay.
                std::error_code ec;
                const std::filesystem::path now = storage_files::dir() / storage_files::file_name(key);
                if (!before.file.empty() && before.file != now) fs::remove_file(before.file, ec);
                continue;
            }
            if (error.empty()) error = "the file could not be written";
        } else {
            error = plan.error().message;
        }
        ++pending;
        if (why.empty()) why = "storage key '" + key + "': " + error;
    }
    if (pending > 0) {
        log(LogLevel::Warn, "script",
            std::to_string(pending) +
                " save(s) are still sealed with the project's secret alone (the v1 key) and open as before; "
                "the next start seals them again with the secret store's key (" +
                why + ")");
        return;
    }
    // Every sealed save is a v2 save (or none is): this device has moved, and v1 files stop opening. Only when the store
    // answered in this load (a project that seals nothing never asks it).
    if (!storeCache.secret) return;
    const std::string marker = storage_files::ensure_migration_marker(material);
    if (!marker.empty())
        log(LogLevel::Warn, "script",
            "the secret store could not note that the saves moved to its key (a v1 file is accepted until it does): " +
                marker);
}

Json Impl::storage_report() {
    storage_drain();
    load_storage();
    struct Row {
        bool inMemory = false, onDisk = false, compressed = false, encrypted = false, rollback = false;
        int keyVersion = 1;
        std::int64_t bytes = -1;
    };
    std::map<std::string, Row> rows;
    for (auto it = storage.begin(); it != storage.end(); ++it) {
        Row& r = rows[it.key()];
        r.inMemory = true;
        auto m = storageMeta.find(it.key());
        if (m != storageMeta.end()) {
            r.compressed = m->second.compressed;
            r.encrypted = m->second.encrypted;
            r.keyVersion = m->second.keyVersion;
            r.rollback = m->second.rollback;
            r.bytes = m->second.bytes;
        }
    }
    Json damaged = Json::array();
    if (!inTestRun) {  // a test run never looks at the real save folder
        std::error_code ec;
        std::vector<std::filesystem::path> files;
        for (std::filesystem::directory_iterator it(storage_files::dir(), ec), end; !ec && it != end; it.increment(ec))
            if (it->is_regular_file(ec) && it->path().extension() == ".json") files.push_back(it->path());
        std::sort(files.begin(), files.end());
        const storage_files::KeyMaterial material = storage_material();
        for (const std::filesystem::path& file : files) {
            bool ok = false;
            const std::string text = read_whole_file(file, ok);
            storage_files::Decoded d;
            std::string problem;
            if (!ok || !storage_files::decode(text, d, problem, &material)) {
                Json row =
                    Json::object({{"file", file.generic_string()}, {"problem", ok ? problem : "cannot be read"}});
                if (ok && d.reason != storage_files::Reason::None) row["reason"] = storage_files::reason_name(d.reason);
                damaged.push_back(std::move(row));
                continue;
            }
            Row& r = rows[d.key];
            r.onDisk = true;
            r.compressed = d.compressed;
            r.encrypted = d.encrypted;
            r.keyVersion = d.keyVersion;
            r.rollback = d.counter != 0;
            r.bytes = static_cast<std::int64_t>(text.size());
        }
    }
    Json keys = Json::array();
    for (const auto& [key, r] : rows) {
        Json row = Json::object({{"key", key},
                                 {"inMemory", r.inMemory},
                                 {"onDisk", r.onDisk},
                                 {"compressed", r.compressed},
                                 {"encrypted", r.encrypted}});
        if (r.encrypted) row["keyVersion"] = r.keyVersion;
        if (r.rollback) row["rollback"] = true;
        if (r.bytes >= 0) row["bytes"] = r.bytes;
        keys.push_back(std::move(row));
    }
    return Json::object({{"mode", storageMode == StorageMode::Persistent ? "persistent" : "memory"},
                         {"dir", storage_files::dir().generic_string()},
                         {"keys", keys},
                         {"damaged", damaged}});
}

Json Impl::storage_clear_keys(const std::string& key, bool all) {
    storage_drain();
    load_storage();
    std::set<std::string> removed;
    std::error_code ec;
    const std::filesystem::path root = storage_files::dir();
    std::set<std::string> counterKeys;  // the rollback counters of what goes (a removed key leaves none)
    for (const auto& [k, m] : storageMeta)
        if ((all || k == key) && m.rollback) counterKeys.insert(k);
    for (const auto& [k, n] : storageCounters)
        if (all || k == key) counterKeys.insert(k);
    for (const StorageProblem& p : storageProblems)
        if ((all || p.key == key) && (p.reason == "rolledBack" || p.reason == "counterLost")) counterKeys.insert(p.key);
    if (!inTestRun) storage_forget_counters(counterKeys);
    if (all) {
        for (auto it = storage.begin(); it != storage.end(); ++it) removed.insert(it.key());
        storage = Json::object();
        storageMeta.clear();
        storageProblems.clear();
        storageCounters.clear();
    } else {
        if (storage.erase(key) > 0) {
            storageMeta.erase(key);
            removed.insert(key);
        }
        std::erase_if(storageProblems, [&](const StorageProblem& p) { return p.key == key; });
    }
    if (!inTestRun) {
        if (all) {
            std::vector<std::filesystem::path> files;
            for (std::filesystem::directory_iterator it(root, ec), end; !ec && it != end; it.increment(ec))
                if (it->is_regular_file(ec) && it->path().extension() == ".json") files.push_back(it->path());
            for (const auto& f : files) {
                bool ok = false;
                storage_files::Decoded d;
                std::string problem;
                if (storage_files::decode(read_whole_file(f, ok), d, problem) && ok) removed.insert(d.key);
                fs::remove_file(f, ec);
            }
        } else {
            const std::filesystem::path f = root / storage_files::file_name(key);
            if (fs::remove_file(f, ec)) removed.insert(key);
        }
        fs::user_dir_changed();
    }
    Json list = Json::array();
    for (const std::string& k : removed) list.push_back(k);
    return Json::object({{"removed", list}});
}

// ---------------------------------------------------------------------------------------------------------------------
// natives
// ---------------------------------------------------------------------------------------------------------------------
namespace {

// ---- logging / errors / guard -------------------------------------------------------------------------------------
NATIVE(log) {
    SETUP;
    int lvl = static_cast<int>(arg_num(ctx, argc, argv, 0, 2));
    std::string msg = arg_str(ctx, argc, argv, 1);
    fa::log(static_cast<LogLevel>(std::clamp(lvl, 0, 4)), "script", msg);
    if (I->debugger) I->debugger->impl().on_console(lvl, msg);  // the debug console shows it with its file and line
    return JS_UNDEFINED;
}

NATIVE(reportError) {
    SETUP;
    std::string owner = arg_str(ctx, argc, argv, 1);
    std::string where = arg_str(ctx, argc, argv, 2);
    ScriptError e = I->error_from_exception(argc > 0 ? argv[0] : JS_UNDEFINED, owner, where);
    I->record_error(std::move(e), where);
    return JS_UNDEFINED;
}

NATIVE(guardBegin) {
    SETUP;
    I->push_guard(arg_str(ctx, argc, argv, 0), arg_num(ctx, argc, argv, 1, 2.0));
    return JS_UNDEFINED;
}

NATIVE(guardEnd) {
    SETUP;
    if (!I->guards.empty()) I->pop_guard(I->guards.size() - 1);
    return JS_UNDEFINED;
}

// Cuts of the watchdog so far, and the text of those after the first `since`, at most 5 of them and then "and N more" (a test
// that survived a cut inside a callback of its game.step fails: its result depends on the machine's speed).
NATIVE(watchdogCuts) {
    SETUP;
    const double since = arg_num(ctx, argc, argv, 0, -1);
    if (since < 0) return JS_NewFloat64(ctx, static_cast<double>(I->cutCount));
    std::string text;
    // `since` counts cuts from the start (what cutCount said then); the list has dropped the oldest ones.
    const double local = since - static_cast<double>(I->droppedCuts);
    const size_t first = local <= 0.0                                   ? 0
                         : local >= static_cast<double>(I->cuts.size()) ? I->cuts.size()
                                                                        : static_cast<size_t>(local);
    // A test that fails with it prints the text: the first few cuts say what is slow, the rest is a count.
    constexpr size_t kMaxCutsInText = 5;
    const size_t shown = std::min(I->cuts.size() - first, kMaxCutsInText);
    for (size_t i = first; i < first + shown; ++i) text += (text.empty() ? "" : "; ") + I->cuts[i].to_string();
    if (const size_t more = I->cuts.size() - first - shown; more > 0) text += std::format(" ... and {} more", more);
    return JS_NewString(ctx, text.c_str());
}

// deprecated(key): the warning for a deprecated script export or member (the "script" part of the deprecated section of
// api_since.json); the prelude calls it on the first use of each one, the table gives it once per key per process.
NATIVE(deprecated) {
    (void)thisv;
    CStr key(ctx, argc > 0 ? argv[0] : JS_UNDEFINED);
    fa::warn_deprecated(fa::kDeprecatedScript, key.view());
    return JS_UNDEFINED;
}

NATIVE(logSeq) {
    (void)thisv;
    (void)argc;
    (void)argv;
    return JS_NewFloat64(ctx, static_cast<double>(fa::log_last_seq()));
}

// The ERROR log records after `since` (a seq from logSeq), oldest first, as [{ category, message }]. A test that ran while the game
// logged an error fails (testRun in factoria.js). During a test run the records come from run_tests' own ERROR-only sink, which a
// chatty test cannot push out; otherwise from the log ring (the last 4096 records of every level).
NATIVE(logErrors) {
    SETUP;
    const std::uint64_t since = static_cast<std::uint64_t>(std::max(0.0, arg_num(ctx, argc, argv, 0, 0)));
    JSValue arr = JS_NewArray(ctx);
    uint32_t i = 0;
    auto add = [&](const LogEntry& e) {
        JSValue o = JS_NewObject(ctx);
        JS_SetPropertyStr(ctx, o, "category", JS_NewString(ctx, e.category.c_str()));
        JS_SetPropertyStr(ctx, o, "message", JS_NewString(ctx, e.message.c_str()));
        JS_SetPropertyUint32(ctx, arr, i++, o);
    };
    if (I->testErrors) {
        std::lock_guard<std::mutex> lk(I->testErrors->mu);
        for (const LogEntry& e : I->testErrors->list)
            if (e.seq > since) add(e);
        // The list is capped: say so, never let a flood look like a short list. Only a test that started before the last drop
        // is told (the ones after the flood have all their errors).
        if (I->testErrors->dropped > 0 && I->testErrors->lastDroppedSeq > since) {
            LogEntry note;
            note.category = "script";
            note.message = std::to_string(I->testErrors->dropped) +
                           " more ERROR records of this test run were dropped (the runner keeps the first " +
                           std::to_string(I->kMaxTestErrors) + ").";
            add(note);
        }
    } else {
        for (const LogEntry& e : recent_logs(4096, LogLevel::Error, since)) add(e);
    }
    return arr;
}

// A script error is logged once per file:line:message (a repeat is dropped). Each test forgets them at its start, so a test whose
// game throws the same error as the test before still sees it and fails. The same goes for the engine's own once-per-run errors
// the audio system keeps. run_tests restores `loggedKeys` at its end, but NOT the audio system's list: on a live Play the
// "missing file" errors the game already logged can log once more after a test run (log noise only, never a failure).
NATIVE(forgetLoggedErrors) {
    SETUP;
    I->loggedKeys.clear();
    I->host->audio().forget_logged_warnings();  // the audio system's "missing file" errors are logged once per path too
    return JS_UNDEFINED;
}

NATIVE(sourceCaret) {
    (void)thisv;
    return JS_NewString(ctx, source_caret(arg_str(ctx, argc, argv, 0), static_cast<int>(arg_num(ctx, argc, argv, 1, 0)),
                                          static_cast<int>(arg_num(ctx, argc, argv, 2, 0)))
                                 .c_str());
}

NATIVE(nowMs) {
    auto t = std::chrono::steady_clock::now().time_since_epoch();
    return JS_NewFloat64(ctx, std::chrono::duration<double, std::milli>(t).count());
    (void)thisv;
    (void)argc;
    (void)argv;
}

// ---- reflection tables --------------------------------------------------------------------------------------------
NATIVE(types) {
    SETUP;
    JSValue arr = JS_NewArray(ctx);
    uint32_t i = 0;
    for (const TypeInfo* t : TypeRegistry::global().all()) {
        JSValue o = JS_NewObject(ctx);
        JS_SetPropertyStr(ctx, o, "id", JS_NewInt32(ctx, static_cast<int32_t>(t->id)));
        JS_SetPropertyStr(ctx, o, "name", JS_NewString(ctx, t->name.c_str()));
        JS_SetPropertyStr(ctx, o, "doc", JS_NewString(ctx, t->doc.c_str()));
        JS_SetPropertyStr(ctx, o, "category", JS_NewString(ctx, t->category.c_str()));
        JSValue fields = JS_NewArray(ctx);
        uint32_t fi = 0;
        for (const FieldInfo& f : t->fields) {
            JSValue fo = JS_NewObject(ctx);
            JS_SetPropertyStr(ctx, fo, "name", JS_NewString(ctx, f.name.c_str()));
            JS_SetPropertyStr(ctx, fo, "kind", JS_NewString(ctx, field_kind_name(f.kind)));
            JS_SetPropertyStr(ctx, fo, "doc", JS_NewString(ctx, f.doc.c_str()));
            JS_SetPropertyStr(ctx, fo, "readOnly", JS_NewBool(ctx, f.readOnly));
            JS_SetPropertyStr(ctx, fo, "asset", JS_NewString(ctx, f.assetType.c_str()));
            JSValue en = JS_NewArray(ctx);
            uint32_t ei = 0;
            for (const auto& n : f.enumNames) JS_SetPropertyUint32(ctx, en, ei++, JS_NewString(ctx, n.c_str()));
            JS_SetPropertyStr(ctx, fo, "enum", en);
            JS_SetPropertyUint32(ctx, fields, fi++, fo);
        }
        JS_SetPropertyStr(ctx, o, "fields", fields);
        JS_SetPropertyUint32(ctx, arr, i++, o);
    }
    return arr;
}

// ---- time ---------------------------------------------------------------------------------------------------------
NATIVE(timeInfo) {
    SETUP;
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(
        ctx, a, 0,
        JS_NewFloat64(ctx, I->xrHold ? 0.0 : I->lastDt * I->timeScale * W.feel().hit_stop_factor()));  // time.dt
    JS_SetPropertyUint32(ctx, a, 1, JS_NewFloat64(ctx, I->host->fixed_dt()));
    JS_SetPropertyUint32(ctx, a, 2, JS_NewFloat64(ctx, W.time()));
    JS_SetPropertyUint32(ctx, a, 3, JS_NewFloat64(ctx, static_cast<double>(W.frame())));
    JS_SetPropertyUint32(ctx, a, 4, JS_NewFloat64(ctx, I->timeScale));
    JS_SetPropertyUint32(ctx, a, 5, JS_NewFloat64(ctx, I->lastDt));
    JS_SetPropertyUint32(ctx, a, 6, JS_NewFloat64(ctx, W.feel().hit_stop_remaining()));
    return a;
}

// ---- integrity (game.integrity(), fa/platform/integrity.h) ----------------------------------------------------------
NATIVE(integrity) {  // (): the report of this copy's pack and executable, stamped with the engine's frame and time
    SETUP;
    Json out = integrity_to_json(integrity_report(), static_cast<std::uint64_t>(W.frame()), W.time());
    Json speed = Json::object();
    speed["suspected"] = I->speedSuspected;
    speed["ratio"] = I->speedRatio;
    speed["at"] = I->speedAt;
    Json tamper = Json::object();
    tamper["secure"] = I->tamperSecure;
    tamper["speed"] = std::move(speed);
    out["tamper"] = std::move(tamper);
    return I->from_json(out);
}

NATIVE(
    secureSeed) {  // (): four random int32 for a game.secure value's masks, from the system's CSPRNG (never the world's rng)
    SETUP;
    std::uint8_t bytes[16] = {};
    if (!crypto::random_bytes(bytes)
             .ok()) {  // the system refused: fall back to the clock, still unpredictable enough for a mask
        std::uint64_t t = static_cast<std::uint64_t>(std::chrono::steady_clock::now().time_since_epoch().count());
        for (std::uint8_t& b : bytes) {
            t = t * 6364136223846793005ULL + 1442695040888963407ULL;
            b = static_cast<std::uint8_t>(t >> 56);
        }
    }
    JSValue a = JS_NewArray(ctx);
    for (std::uint32_t i = 0; i < 4; ++i) {
        std::int32_t v = 0;
        std::memcpy(&v, bytes + 4 * i, 4);
        JS_SetPropertyUint32(ctx, a, i, JS_NewInt32(ctx, v));
    }
    return a;
}

NATIVE(tamper) {  // (kind, detail): a game.secure value failed its check; raises "tampered" and counts it
    SETUP;
    I->owner->report_tamper(arg_str(ctx, argc, argv, 0), arg_str(ctx, argc, argv, 1));
    return JS_UNDEFINED;
}

NATIVE(testSpeedVerdict) {  // (suspected, ratio, voter): test hook, what the windowed player's speed check would say
    SETUP;
    I->owner->set_speed_verdict(arg_bool(ctx, argc, argv, 0, false), arg_num(ctx, argc, argv, 1, 1.0),
                                arg_str(ctx, argc, argv, 2));
    return JS_UNDEFINED;
}

// ---- game feel (feel.h) ---------------------------------------------------------------------------------------------
NATIVE(feelDo) {  // (entity handle or null, action object): runs one {"action": "shake" | "hitStop" | "flash" | ...}
    SETUP;
    const Entity e = argc > 0 ? ent_from(ctx, argv[0]) : kNullEntity;
    if (argc > 0 && !JS_IsNull(argv[0]) && !JS_IsUndefined(argv[0]) && !W.alive(e)) {
        const std::string id = I->destroyed_id(e);
        return throw_err(ctx, id.empty() ? std::string("entity was destroyed; check entity.alive before using it")
                                         : "entity '" + id + "' was destroyed; check entity.alive before using it");
    }
    W.feel().systemReduceMotion =
        I->owner->system_reduce_motion();  // fresh: a game.setAccessibility of this very frame counts
    auto r = feel_apply_action(W, e, argc > 1 ? I->to_json(argv[1]) : Json());
    if (!r.ok()) return throw_err(ctx, r.error().to_string());
    return JS_UNDEFINED;
}

NATIVE(feelCancel) {  // (entity handle or null = everything, hit-stops included)
    SETUP;
    feel_cancel(W, argc > 0 ? ent_from(ctx, argv[0]) : kNullEntity);
    return JS_UNDEFINED;
}

NATIVE(feelSet) {  // ("reduceMotion" | "reducedEffects", true | false | null = follow the system)
    SETUP;
    const std::string which = arg_str(ctx, argc, argv, 0);
    std::optional<bool> value;
    if (argc > 1 && !JS_IsNull(argv[1]) && !JS_IsUndefined(argv[1])) value = arg_bool(ctx, argc, argv, 1, false);
    if (which == "reduceMotion")
        W.feel().reduceMotionSetting = value;
    else if (which == "reducedEffects")
        W.feel().reducedEffectsSetting = value;
    else
        return throw_err(ctx, "feel: unknown setting '" + which + "' (reduceMotion or reducedEffects)");
    return JS_UNDEFINED;
}

// (entity handle or null) -> [knockbackRemaining of the entity, hitStopRemaining, reduceMotion, reducedEffects, the game's
// reduceMotion choice (null = system), the game's reducedEffects choice]
NATIVE(feelInfo) {
    SETUP;
    W.feel().systemReduceMotion = I->owner->system_reduce_motion();
    const FeelState& fs = W.feel();
    const Entity e = argc > 0 ? ent_from(ctx, argv[0]) : kNullEntity;
    auto opt = [&](const std::optional<bool>& v) { return v ? JS_NewBool(ctx, *v) : JS_NULL; };
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, JS_NewFloat64(ctx, e.is_null() ? 0.0 : fs.knockback_remaining(e)));
    JS_SetPropertyUint32(ctx, a, 1, JS_NewFloat64(ctx, fs.hit_stop_remaining()));
    JS_SetPropertyUint32(ctx, a, 2, JS_NewBool(ctx, fs.reduce_motion()));
    JS_SetPropertyUint32(ctx, a, 3, JS_NewBool(ctx, fs.reduced_effects()));
    JS_SetPropertyUint32(ctx, a, 4, opt(fs.reduceMotionSetting));
    JS_SetPropertyUint32(ctx, a, 5, opt(fs.reducedEffectsSetting));
    return a;
}

NATIVE(setTimeScale) {
    SETUP;
    double v = arg_num(ctx, argc, argv, 0, 1.0);
    if (!(v >= 0) || !std::isfinite(v))
        return throw_err(ctx, "time.scale must be a finite number >= 0 (0 pauses gameplay)");
    I->timeScale = v;
    return JS_UNDEFINED;
}

// ---- entities -----------------------------------------------------------------------------------------------------
NATIVE(alive) {
    SETUP;
    return JS_NewBool(ctx, W.alive(ent_from(ctx, argc > 0 ? argv[0] : JS_NULL)));
}

NATIVE(pendingDestroy) {
    SETUP;
    return JS_NewBool(ctx, W.pending_destroy(ent_from(ctx, argc > 0 ? argv[0] : JS_NULL)));
}

NATIVE(idOf) {
    SETUP;
    Entity e = ent_from(ctx, argc > 0 ? argv[0] : JS_NULL);
    if (W.alive(e)) return JS_NewString(ctx, W.id_of(e).c_str());
    return JS_NewString(ctx, I->destroyed_id(e).c_str());
}

NATIVE(destroyedId) {
    SETUP;
    return JS_NewString(ctx, I->destroyed_id(ent_from(ctx, argc > 0 ? argv[0] : JS_NULL)).c_str());
}

NATIVE(xrGrabber) {  // (0 left, 1 right): the hand's XRGrabber
    SETUP;
    return ent_val(ctx, xr_grabber_of(W, arg_num(ctx, argc, argv, 0, 0) == 0 ? 0 : 1));
}

NATIVE(xrMover) {
    SETUP;
    return ent_val(ctx, xr_mover(W));
}

NATIVE(find) {
    SETUP;
    std::string key = arg_str(ctx, argc, argv, 0);
    Entity e = W.find(key);
    return ent_val(ctx, e);
}

NATIVE(findAll) {
    SETUP;
    return entities_array(ctx, W.find_all_by_name(arg_str(ctx, argc, argv, 0)));
}

NATIVE(findByTag) {
    SETUP;
    return entities_array(ctx, W.find_by_tag(arg_str(ctx, argc, argv, 0)));
}

NATIVE(entities) {
    SETUP;
    std::vector<Entity> all = W.entities();
    all.erase(std::remove_if(all.begin(), all.end(), [&](Entity e) { return W.pending_destroy(e); }), all.end());
    return entities_array(ctx, all);
}

// The EntityInfo of `e` for writing its name, tags or scriptSpawned flag: those do not change any matrix or "active in
// hierarchy" answer, so this does not drop the hierarchy cache the way World::info() on a non-const World does (the entry
// lives in the pool, which is not const: the const access only skips the invalidation). Never write `active` through it.
EntityInfo& label_info(World& W, Entity e) { return const_cast<EntityInfo&>(std::as_const(W).info(e)); }

NATIVE(tags) {
    SETUP;
    ENTITY(e, 0);
    JSValue a = JS_NewArray(ctx);
    uint32_t i = 0;
    for (const auto& t : std::as_const(W).info(e).tags) JS_SetPropertyUint32(ctx, a, i++, JS_NewString(ctx, t.c_str()));
    return a;
}

NATIVE(setTags) {
    SETUP;
    ENTITY(e, 0);
    std::vector<std::string> tags;
    if (argc > 1 && JS_IsArray(argv[1])) {
        int64_t n = 0;
        JS_GetLength(ctx, argv[1], &n);
        for (int64_t i = 0; i < n; ++i) {
            JSValue v = JS_GetPropertyUint32(ctx, argv[1], static_cast<uint32_t>(i));
            CStr s(ctx, v);
            JS_FreeValue(ctx, v);
            if (s.len) tags.push_back(s.str());
        }
    }
    label_info(W, e).tags = std::move(tags);
    W.bump_revision(e);
    return JS_UNDEFINED;
}

NATIVE(hasTag) {
    SETUP;
    ENTITY(e, 0);
    return JS_NewBool(ctx, W.has_tag(e, arg_str(ctx, argc, argv, 1)));
}

NATIVE(addTag) {
    SETUP;
    ENTITY(e, 0);
    std::string t = arg_str(ctx, argc, argv, 1);
    auto& tags = label_info(W, e).tags;
    if (!t.empty() && std::find(tags.begin(), tags.end(), t) == tags.end()) {
        tags.push_back(t);
        W.bump_revision(e);
    }
    return JS_UNDEFINED;
}

NATIVE(removeTag) {
    SETUP;
    ENTITY(e, 0);
    std::string t = arg_str(ctx, argc, argv, 1);
    auto& tags = label_info(W, e).tags;
    const std::size_t before = tags.size();
    tags.erase(std::remove(tags.begin(), tags.end(), t), tags.end());
    if (tags.size() != before) W.bump_revision(e);
    return JS_UNDEFINED;
}

NATIVE(setId) {
    SETUP;
    ENTITY(e, 0);
    std::string id = arg_str(ctx, argc, argv, 1);
    if (id.empty()) return throw_err(ctx, "entity id cannot be empty");
    auto r = W.set_id(e, id);
    if (!r) return throw_err(ctx, r.error().to_string());
    return JS_UNDEFINED;
}

NATIVE(getName) {
    SETUP;
    ENTITY(e, 0);
    return JS_NewString(ctx, std::as_const(W).info(e).name.c_str());
}

NATIVE(setName) {
    SETUP;
    ENTITY(e, 0);
    label_info(W, e).name = arg_str(ctx, argc, argv, 1);
    W.bump_revision(e);
    return JS_UNDEFINED;
}

NATIVE(getActive) {
    SETUP;
    ENTITY(e, 0);
    return JS_NewBool(ctx, std::as_const(W).info(e).active);
}

NATIVE(setActive) {
    SETUP;
    ENTITY(e, 0);
    W.set_active(e, arg_bool(ctx, argc, argv, 1, true));
    return JS_UNDEFINED;
}

NATIVE(activeInHierarchy) {
    SETUP;
    ENTITY(e, 0);
    return JS_NewBool(ctx, W.active_in_hierarchy(e));
}

NATIVE(destroy) {
    SETUP;
    ENTITY(e, 0);
    W.destroy(e);
    return JS_UNDEFINED;
}

NATIVE(parent) {
    SETUP;
    ENTITY(e, 0);
    return ent_val(ctx, W.parent(e));
}

NATIVE(children) {
    SETUP;
    ENTITY(e, 0);
    return entities_array(ctx, W.children(e));
}

NATIVE(setParent) {
    SETUP;
    ENTITY(e, 0);
    Entity p = ent_from(ctx, argc > 1 ? argv[1] : JS_NULL);
    if (!p.is_null() && !W.alive(p)) return throw_err(ctx, "setParent: the new parent entity was destroyed");
    if (p == e || (!p.is_null() && W.is_ancestor(e, p)))
        return throw_err(ctx, "setParent: an entity cannot be parented under itself or its own descendant");
    if (auto ok = W.check_set_parent(e, p); !ok) return throw_err(ctx, "setParent: " + ok.error().to_string());
    int index = -1;
    if (argc > 3 && !JS_IsUndefined(argv[3]) && !JS_IsNull(argv[3])) {
        std::string bad = W.check_child_index(p, e, arg_num(ctx, argc, argv, 3, -1.0));
        if (!bad.empty()) return throw_err(ctx, "setParent: " + bad);
        index = static_cast<int>(arg_num(ctx, argc, argv, 3, -1.0));
    }
    W.set_parent(e, p, arg_bool(ctx, argc, argv, 2, false), index);
    return JS_UNDEFINED;
}

NATIVE(worldPos) {
    SETUP;
    ENTITY(e, 0);
    Vec3 p = W.world_position(e);
    return array_of(ctx, {p.x, p.y, p.z});
}

// entity.absolutePosition: the position that does not change when the world's origin shifts (origin + world position), in doubles.
NATIVE(absolutePos) {
    SETUP;
    ENTITY(e, 0);
    const DVec3 p = W.absolute_position(e);
    return array_of(ctx, {p.x, p.y, p.z});
}

// game.origin: the world's origin (zero until a floating-origin rebase), in doubles.
NATIVE(worldOrigin) {
    SETUP;
    const DVec3 o = W.origin();
    return array_of(ctx, {o.x, o.y, o.z});
}

// Whether a rebase writes this entity's Transform.position (a root that is not screen-space): a tween of its position follows
// the shift only then.
NATIVE(followsOrigin) {
    SETUP;
    ENTITY(e, 0);
    return JS_NewBool(ctx, W.parent(e).is_null() && follows_floating_origin(W, e));
}

NATIVE(setWorldPos) {
    SETUP;
    ENTITY(e, 0);
    Vec3 p = W.world_position(e);
    if (argc > 1 && JS_IsObject(argv[1])) {
        float v[3] = {p.x, p.y, p.z};
        for (uint32_t i = 0; i < 3; ++i) {
            JSValue x = JS_GetPropertyUint32(ctx, argv[1], i);
            if (JS_IsNumber(x)) {
                double d = 0;
                JS_ToFloat64(ctx, &d, x);
                v[i] = static_cast<float>(d);
            }
            JS_FreeValue(ctx, x);
        }
        note_server_field(*I, e, "Transform", "position");
        W.set_world_position(e, {v[0], v[1], v[2]});
        W.bump_revision(e);  // set_world_position is also the physics' write: it does not count as an edit itself
    }
    return JS_UNDEFINED;
}

NATIVE(entityJson) {
    SETUP;
    ENTITY(e, 0);
    EntityJsonOptions o;
    o.includeChildren = arg_bool(ctx, argc, argv, 1, true);
    o.includeDefaults = arg_bool(ctx, argc, argv, 2, false);
    return I->from_json(entity_to_json(W, e, o));
}

// Entities a script just created: their `key`s are translated now, not at the end of the frame (docs/LOCALIZATION.md).
void localize_created(Impl* I, const std::vector<Entity>& created) {
    if (const I18n* L = I->host->i18n())
        for (Entity e : created) localize_entity(I->host->world(), e, *L);
}

// The warnings of a load that succeeded: a deprecation (taken from the once-per-process table, so it must not be lost) goes to the
// "deprecated" category, any other to "script".
void log_load_warnings(const LoadReport& report) {
    for (const auto& m : report.messages) {
        if (m.severity != LoadMessage::Severity::Warning) continue;
        if (m.message.rfind("Deprecated: ", 0) == 0)
            fa::log(LogLevel::Warn, "deprecated", m.to_string());
        else
            fa::log(LogLevel::Warn, "script", m.to_string());
    }
}

NATIVE(spawn) {
    SETUP;
    Json j = I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED);
    if (!j.is_object())
        return throw_err(ctx, "world.spawn expects an entity object like { name, tags, components: {...} }");
    Entity parent = ent_from(ctx, argc > 1 ? argv[1] : JS_NULL);
    int index = -1;
    if (argc > 2 && !JS_IsUndefined(argv[2]) && !JS_IsNull(argv[2])) {
        std::string bad = W.check_child_index(parent, kNullEntity, arg_num(ctx, argc, argv, 2, -1.0));
        if (!bad.empty()) return throw_err(ctx, "world.spawn: " + bad);
        index = static_cast<int>(arg_num(ctx, argc, argv, 2, -1.0));
    }
    LoadReport report;
    Entity e = entity_from_json(W, j, parent, report, "world.spawn", "", index, true);
    if (!report.ok() || e.is_null()) {
        return throw_err(ctx, "world.spawn failed:\n" + report.summary());
    }
    const Entity by = I->host->routes_input() ? running_entity(*I) : kNullEntity;
    if (const std::string_view why = spawn_refusal(*I, by); !why.empty()) {
        if (std::ranges::any_of(report.created, [&](Entity c) { return W.has<Networked>(c); })) {
            W.destroy(e);
            return throw_err(ctx, "world.spawn: a client cannot spawn a Networked entity. " + std::string(why));
        }
    }
    log_load_warnings(report);
    for (Entity c : report.created) label_info(W, c).scriptSpawned = true;  // scene.save leaves these out
    for (const DeferredRef& d : report.deferred) I->waitingRefs.push_back({d, 0});
    I->resolve_waiting_refs(false);  // this spawn may be the knob an earlier slider is waiting for
    if (!by.is_null()) I->host->script_spawned(e, by);
    I->construct_for(report.created);  // entity.behaviour exists right away; onStart runs before the first update
    localize_created(I, report.created);
    return ent_val(ctx, e);
}

NATIVE(spawnPrefab) {
    SETUP;
    std::string path = arg_str(ctx, argc, argv, 0);
    Entity parent = ent_from(ctx, argc > 1 ? argv[1] : JS_NULL);
    Json overrides = argc > 2 ? I->to_json(argv[2]) : Json::object();
    if (overrides.is_null()) overrides = Json::object();
    int index = -1;
    if (argc > 3 && !JS_IsUndefined(argv[3]) && !JS_IsNull(argv[3])) {
        std::string bad = W.check_child_index(parent, kNullEntity, arg_num(ctx, argc, argv, 3, -1.0));
        if (!bad.empty()) return throw_err(ctx, "world.spawnPrefab: " + bad);
        index = static_cast<int>(arg_num(ctx, argc, argv, 3, -1.0));
    }
    LoadReport report;
    Entity e = instantiate_prefab(W, path, parent, report, overrides, index);
    if (!report.ok() || e.is_null())
        return throw_err(ctx, "world.spawnPrefab('" + path + "') failed:\n" + report.summary());
    const Entity by = I->host->routes_input() ? running_entity(*I) : kNullEntity;
    if (const std::string_view why = spawn_refusal(*I, by); !why.empty()) {
        if (std::ranges::any_of(report.created, [&](Entity c) { return W.has<Networked>(c); })) {
            W.destroy(e);
            return throw_err(ctx, "world.spawnPrefab('" + path + "'): a client cannot spawn a Networked entity. " +
                                      std::string(why));
        }
    }
    log_load_warnings(report);  // a deprecated component or field of the prefab says so (once per process)
    for (Entity c : report.created) label_info(W, c).scriptSpawned = true;  // scene.save leaves these out
    if (!by.is_null()) I->host->script_spawned(e, by);
    I->construct_for(report.created);
    localize_created(I, report.created);
    return ent_val(ctx, e);
}

NATIVE(behaviour) {
    SETUP;
    Entity e = ent_from(ctx, argc > 0 ? argv[0] : JS_NULL);
    Behaviour* b = I->find_behaviour(e);
    if (!b || JS_IsUndefined(b->instance.get())) return JS_NULL;
    return JS_DupValue(ctx, b->instance.get());
}

NATIVE(
    interpTeleport) {  // (entity): the pose it has now is a jump, not a move: render interpolation does not blend to it
    SETUP;
    ENTITY(e, 0);
    W.interp_teleport(e);
    return JS_UNDEFINED;
}

NATIVE(isGrounded) {
    SETUP;
    ENTITY(e, 0);
    return JS_NewBool(ctx, I->host->physics().is_grounded(W, e, static_cast<float>(arg_num(ctx, argc, argv, 1, -1.0))));
}

NATIVE(isTouching) {  // (entity, x, y, z, tolerance)
    SETUP;
    ENTITY(e, 0);
    Vec3 d{static_cast<float>(arg_num(ctx, argc, argv, 1)), static_cast<float>(arg_num(ctx, argc, argv, 2)),
           static_cast<float>(arg_num(ctx, argc, argv, 3))};
    Physics& ph = I->host->physics();
    if (feature_on(player_features(), Feature::Physics3D) && (W.get<RigidBody3D>(e) || W.get<Collider3D>(e)))
        return JS_NewBool(ctx, ph.is_touching3d(W, e, d, static_cast<float>(arg_num(ctx, argc, argv, 4, 0.05))));
    return JS_NewBool(ctx, ph.is_touching2d(W, e, {d.x, d.y}, static_cast<float>(arg_num(ctx, argc, argv, 4, 2.0))));
}

// The point and the options of animator.aim into `aim`; what is wrong with them otherwise.
std::string read_aim(const Json& point, const Json& options, Vec3& to, AnimAim& aim) {
    const auto number = [](const Json& j, float& out) {
        if (!j.is_number()) return false;
        out = static_cast<float>(std::clamp(j.get<double>(), -1e9, 1e9));
        return true;
    };
    const bool named = point.is_object() && point.contains("x") && point.contains("y") && point.contains("z");
    const bool listed = point.is_array() && point.size() == 3;
    if (!(named && number(point["x"], to.x) && number(point["y"], to.y) && number(point["z"], to.z)) &&
        !(listed && number(point[0], to.x) && number(point[1], to.y) && number(point[2], to.z)))
        return "the point must be a world position {x, y, z}, got " + describe_json_value(point);
    if (options.is_null()) return {};
    if (!options.is_object()) return "the options must be an object, got " + describe_json_value(options);
    const std::vector<std::string> keys{"yaw", "pitch", "speed", "params", "from"};
    for (auto it = options.begin(); it != options.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end()) {
            const std::string meant = did_you_mean(it.key(), keys);
            return "unknown option '" + it.key() + "'. " +
                   (meant.empty() ? std::string("The options are yaw, pitch, speed, params and from.") : meant);
        }
    const auto range = [&](const char* key, float& lo, float& hi) -> std::string {
        const auto it = options.find(key);
        if (it == options.end()) return {};
        float a = 0.0f, b = 0.0f;
        if (number(*it, a) && a >= 0.0f) {
            lo = -a;
            hi = a;
            return {};
        }
        if (it->is_array() && it->size() == 2 && number((*it)[0], a) && number((*it)[1], b) && a <= b) {
            lo = a;
            hi = b;
            return {};
        }
        return std::string(key) + " must be the degrees it stays within, a number or [min, max], got " +
               describe_json_value(*it);
    };
    if (std::string bad = range("yaw", aim.yawMin, aim.yawMax); !bad.empty()) return bad;
    if (std::string bad = range("pitch", aim.pitchMin, aim.pitchMax); !bad.empty()) return bad;
    if (const auto it = options.find("speed"); it != options.end())
        if (!number(*it, aim.speed) || aim.speed < 0.0f)
            return "speed must be degrees per second, 0 or more (0: at once), got " + describe_json_value(*it);
    if (const auto it = options.find("params"); it != options.end()) {
        if (!it->is_array() || it->size() != 2 || !(*it)[0].is_string() || !(*it)[1].is_string() ||
            (*it)[0] == (*it)[1])
            return "params must be two different parameter names, [yaw, pitch], got " + describe_json_value(*it);
        aim.yawParam = (*it)[0].get<std::string>();
        aim.pitchParam = (*it)[1].get<std::string>();
    }
    if (const auto it = options.find("from"); it != options.end()) {
        if (!it->is_string()) return "from must be the name of a bone or a role, got " + describe_json_value(*it);
        aim.from = it->get<std::string>();
    }
    return {};
}

// Animator calls of entity.animator: (entity, method, a, b). Methods: play(clip, fade), stop, set(name, value),
// trigger(name), sample(clip, time), layerWeight(layer, weight), layerPlay(layer, clip, fade), aim(point, options),
// boneTransform(name), clips. "aim" returns [yaw, pitch].
// Otherwise returns the clips for "clips" and [position, rotation, scale] as nine numbers for "boneTransform"; failures
// throw a teaching Error.
NATIVE(animCall) {
    SETUP;
    ENTITY(e, 0);
    const std::string m = arg_str(ctx, argc, argv, 1);
    Result<void> r;
    if (m == "play") {
        r = animator_play(W, e, arg_str(ctx, argc, argv, 2), static_cast<float>(arg_num(ctx, argc, argv, 3, 0.2)));
    } else if (m == "stop") {
        r = animator_stop(W, e);
    } else if (m == "set") {
        r = animator_set(W, e, arg_str(ctx, argc, argv, 2), I->to_json(argc > 3 ? argv[3] : JS_UNDEFINED));
    } else if (m == "trigger") {
        r = animator_trigger(W, e, arg_str(ctx, argc, argv, 2));
    } else if (m == "sample") {
        r = animator_sample(W, e, arg_str(ctx, argc, argv, 2), static_cast<float>(arg_num(ctx, argc, argv, 3, 0.0)));
    } else if (m == "layerWeight") {
        const Json o = argc > 4 && JS_IsObject(argv[4]) ? I->to_json(argv[4]) : Json::object();
        double fade = 0.0;
        if (auto it = o.find("fade"); it != o.end() && it->is_number()) fade = it->get<double>();
        r = animator_set_layer_weight(W, e, arg_str(ctx, argc, argv, 2),
                                      static_cast<float>(arg_num(ctx, argc, argv, 3, 1.0)), static_cast<float>(fade));
    } else if (m == "layerPlay") {
        // The fourth argument: the seconds of the fade, or {fade, fadeOut, once}.
        const Json o = argc > 4 && JS_IsObject(argv[4]) ? I->to_json(argv[4]) : Json::object();
        AnimLayerPlay options;
        double fade = o.empty() ? arg_num(ctx, argc, argv, 4, 0.2) : 0.2;
        if (auto it = o.find("fade"); it != o.end() && it->is_number()) fade = it->get<double>();
        if (auto it = o.find("fadeOut"); it != o.end() && it->is_number())
            options.fadeOut = static_cast<float>(std::max(0.0, it->get<double>()));
        if (auto it = o.find("once"); it != o.end() && it->is_boolean()) options.once = it->get<bool>();
        r = animator_play_layer(W, e, arg_str(ctx, argc, argv, 2), arg_str(ctx, argc, argv, 3),
                                static_cast<float>(fade), options);
    } else if (m == "aim") {
        Vec3 point;
        AnimAim aim;
        const std::string bad =
            read_aim(argc > 2 ? I->to_json(argv[2]) : Json(),
                     argc > 3 && !JS_IsUndefined(argv[3]) ? I->to_json(argv[3]) : Json(), point, aim);
        if (!bad.empty()) return throw_err(ctx, "animator.aim: " + bad);
        const auto to = animator_aim(W, e, point, aim, static_cast<float>(I->host->fixed_dt()));
        if (!to) return throw_err(ctx, to.error().to_string());
        return array_of(ctx, {to->x, to->y});
    } else if (m == "boneTransform") {
        auto at = bone_world_matrix(W, e, arg_str(ctx, argc, argv, 2));
        if (!at) return throw_err(ctx, at.error().to_string());
        Vec3 position, rotation, scale;
        decompose_trs(*at, position, rotation, scale);
        return array_of(
            ctx, {position.x, position.y, position.z, rotation.x, rotation.y, rotation.z, scale.x, scale.y, scale.z});
    } else if (m == "clips") {
        auto c = animator_clips(W, e);
        if (!c) return throw_err(ctx, c.error().to_string());
        return I->from_json(*c);
    } else {
        return throw_err(ctx, "internal error: unknown animator call '" + m + "'");
    }
    if (!r) return throw_err(ctx, r.error().to_string());
    return JS_UNDEFINED;
}

// MusicPlayer calls of entity.music: (entity, method, options). `options` is a plain object the JS side has checked (known keys,
// numbers, strings). Methods: play, stop, setIntensity, goToSection, playStinger, crossfadeTo, status. "status" returns the
// MusicStatus; setIntensity, goToSection and crossfadeTo return {frame, time, quantize} of the change; the rest throw a teaching Error when the call cannot be made (unknown section, missing clip).
NATIVE(musicCall) {
    SETUP;
    ENTITY(e, 0);
    const std::string m = arg_str(ctx, argc, argv, 1);
    const Json o = argc > 2 && JS_IsObject(argv[2]) ? I->to_json(argv[2]) : Json::object();
    Audio& audio = I->host->audio();
    auto str = [&](const char* k) {
        return o.contains(k) && o[k].is_string() ? o[k].get<std::string>() : std::string();
    };
    auto num = [&](const char* k, float fallback) {
        return o.contains(k) && o[k].is_number() ? o[k].get<float>() : fallback;
    };
    std::optional<MusicQuantize> q;
    if (o.contains("quantize") && o["quantize"].is_string()) {
        q = music_quantize_from_name(o["quantize"].get<std::string>());
        if (!q)
            return throw_err(
                ctx, "unknown quantize '" + o["quantize"].get<std::string>() +
                         "'; use \"none\" (now), \"beat\", \"bar\" or \"section\" (when the section pass ends)");
    }
    Result<void> r;
    if (m == "play") {
        r = audio.music_play(W, e, str("song"), str("section"), num("intensity", -1.0f));
    } else if (m == "stop") {
        audio.music_stop(W, e, q.value_or(MusicQuantize::None), num("fade", -1.0f));
    } else if (m == "setIntensity") {
        return I->from_json(audio.music_set_intensity(W, e, num("intensity", 0.0f), q).to_json());
    } else if (m == "goToSection") {
        auto c = audio.music_go_to_section(W, e, str("section"), q, num("fade", -1.0f), I->inMatchStep);
        if (!c) return throw_err(ctx, c.error().to_string());
        return I->from_json(c->to_json());
    } else if (m == "playStinger") {
        MusicStingerSpec s;
        s.clip = str("clip");
        s.section = str("section");
        s.quantize = q;
        s.volume = num("volume", 1.0f);
        s.tail = num("tail", 1.5f);
        s.bus = str("bus");
        s.duck = num("duck", 0.0f);
        s.duckAttack = num("duckAttack", 0.05f);
        s.duckHold = num("duckHold", -1.0f);
        s.duckRelease = num("duckRelease", 0.5f);
        s.quietIfSilent = I->inMatchStep;
        r = audio.music_play_stinger(W, e, s);
    } else if (m == "crossfadeTo") {
        auto c = audio.music_crossfade_to(W, e, str("song"), str("section"), q, num("bars", -1.0f));
        if (!c) return throw_err(ctx, c.error().to_string());
        return I->from_json(c->to_json());
    } else if (m == "status") {
        return I->from_json(audio.music_status(W, e).to_json());
    } else {
        return throw_err(ctx, "internal error: unknown music call '" + m + "'");
    }
    if (!r) return throw_err(ctx, r.error().to_string());
    return JS_UNDEFINED;
}

// SpriteAnimator calls of entity.spriteAnimator: (entity, method, a, b). Methods: play(name, restart), clips. Failures throw a
// teaching Error (the clip names, "did you mean").
NATIVE(spriteAnimCall) {
    SETUP;
    ENTITY(e, 0);
    const std::string m = arg_str(ctx, argc, argv, 1);
    if (m == "play") {
        auto r = sprite_animator_play(W, e, arg_str(ctx, argc, argv, 2), argc > 3 && JS_ToBool(ctx, argv[3]) == 1);
        if (!r) return throw_err(ctx, r.error().to_string());
        return JS_UNDEFINED;
    }
    if (m == "clips") {
        auto c = sprite_animator_clips(W, e);
        if (!c) return throw_err(ctx, c.error().to_string());
        return I->from_json(*c);
    }
    return throw_err(ctx, "internal error: unknown spriteAnimator call '" + m + "'");
}

// Text reveal calls of entity.textReveal: (entity, method). Methods: skip, restart, info (the state as an object).
NATIVE(textRevealCall) {
    SETUP;
    ENTITY(e, 0);
    const std::string m = arg_str(ctx, argc, argv, 1);
    if (m == "skip") return JS_NewBool(ctx, text_reveal_skip(W, e));
    if (m == "restart") return JS_NewBool(ctx, text_reveal_restart(W, e));
    if (m == "info") {
        const TextRevealInfo i = text_reveal_info(W, e);
        return I->from_json(Json::object({{"enabled", i.enabled},
                                          {"revealing", i.revealing},
                                          {"elapsed", i.elapsed},
                                          {"duration", i.duration},
                                          {"revealed", i.revealed},
                                          {"total", i.total}}));
    }
    return throw_err(ctx, "internal error: unknown textReveal call '" + m + "'");
}

NATIVE(particlesBurst) {
    SETUP;
    ENTITY(e, 0);
    const double requested = arg_num(ctx, argc, argv, 1, 10);
    const int count = std::isfinite(requested) ? static_cast<int>(std::clamp(requested, 0.0, 1.0e6)) : 0;
    // The particles belong to the world, not to the renderer: a run with no graphics queues the burst like any other.
    W.particles().queue_burst(W, e, count);
    return JS_UNDEFINED;
}

// How scripts measure text: the renderer's own layout when there is one, otherwise (no graphics) the CPU measurer, which shapes
// with the same fonts and code (fa/render/text_measure.h), so both give the same numbers. Only a host with neither (a test host)
// gets an approximation of 0.6 em per character and 1.2 em per line, with a one-time warning (`what` names the caller in it).
// The Text-level size includes the player's text size, the maxTextScale cap and autoShrink (text_fit.h), like the renderer.
VisualMeasure script_measure(Impl* I, const char* what) {
    VisualMeasure m;
    m.textScale = I->host->text_scale();
    m.textSize = [I, what](const Text& t) {
        Renderer* r = I->inMatchStep ? nullptr : I->host->renderer();  // a match: the engine's own measurer
        if (r && r->initialized()) return r->measure_text(t);
        if (const TextMeasurer* measurer = I->host->text_measurer()) return measurer->measure_text(t);
        static bool warned = false;
        if (!warned) {
            warned = true;
            fa::log(LogLevel::Warn, "script",
                    std::string(what) + ": this host has no renderer and no text measurer; using an approximation of "
                                        "0.6 * fontSize per character");
        }
        return approx_text_size(t, I->host->text_scale());
    };
    return m;
}

NATIVE(
    measureText) {  // (text, fontSize, font, maxWidth, screenSpace, maxTextScale, autoShrink, minFontSize, maxHeight, markup, bold) -> [w, h, size]
    SETUP;
    Text t;
    t.text = arg_str(ctx, argc, argv, 0);
    t.fontSize = static_cast<float>(arg_num(ctx, argc, argv, 1, 16));
    t.font = arg_str(ctx, argc, argv, 2);
    t.maxWidth = static_cast<float>(arg_num(ctx, argc, argv, 3, 0));
    t.space = arg_bool(ctx, argc, argv, 4, true) ? RenderSpace::Screen : RenderSpace::World;
    t.maxTextScale = static_cast<float>(arg_num(ctx, argc, argv, 5, 0));
    t.autoShrink = arg_bool(ctx, argc, argv, 6, false);
    t.minFontSize = static_cast<float>(arg_num(ctx, argc, argv, 7, 10));
    t.maxHeight = static_cast<float>(arg_num(ctx, argc, argv, 8, 0));
    t.markup = arg_bool(ctx, argc, argv, 9, false);
    t.bold = arg_bool(ctx, argc, argv, 10, false);
    const VisualMeasure measure = script_measure(I, "ui.measureText");
    const TextFit fit = fit_text(text_fit_spec(t), t.text, t.font, measure.textScale, text_extent_of(measure));
    return array_of(ctx, {fit.size.x, fit.size.y, fit.px});
}

NATIVE(
    markupProblems) {  // (text) -> string[]: what is wrong with the markup of `text` (tags, unknown colours and icons)
    SETUP;
    const std::vector<std::string> problems = markup_problems(arg_str(ctx, argc, argv, 0), I->host->rich_text_style());
    JSValue a = JS_NewArray(ctx);
    uint32_t i = 0;
    for (const std::string& p : problems) JS_SetPropertyUint32(ctx, a, i++, JS_NewStringLen(ctx, p.data(), p.size()));
    return a;
}

NATIVE(textScale) {  // () -> the player's text size option
    SETUP;
    return float_to_js(ctx, I->host->text_scale());
}

NATIVE(setTextScale) {  // (scale): 0.5 .. 3, throws saying what is accepted
    SETUP;
    double v = 0;
    const bool number = argc > 0 && JS_IsNumber(argv[0]) && JS_ToFloat64(ctx, &v, argv[0]) == 0 && std::isfinite(v);
    if (!number || v < double(kMinTextScale) || v > double(kMaxTextScale))
        return throw_err(
            ctx, std::format("ui.textScale = {}: expected a number from {} to {} (1 is normal size, 1.5 is 50% "
                             "bigger). A saved option "
                             "from an older version or a hand-edited file may be out of range: clamp it first, e.g. "
                             "ui.textScale = math.clamp(saved, {}, {}).",
                             arg_str(ctx, argc, argv, 0), kMinTextScale, kMaxTextScale, kMinTextScale, kMaxTextScale));
    I->host->set_text_scale(float(v));
    return JS_UNDEFINED;
}

NATIVE(uiScale) {  // () -> the interface scale
    SETUP;
    return float_to_js(ctx, I->host->ui_scale());
}

NATIVE(setUiScale) {  // (scale): 0.5 .. 3, throws saying what is accepted
    SETUP;
    double v = 0;
    const bool number = argc > 0 && JS_IsNumber(argv[0]) && JS_ToFloat64(ctx, &v, argv[0]) == 0 && std::isfinite(v);
    if (!number || v < double(kMinUiScale) || v > double(kMaxUiScale))
        return throw_err(
            ctx,
            std::format("ui.scale = {}: expected a number from {} to {} (1 is the size the UI was authored at, 1.5 is "
                        "50% bigger). A saved "
                        "option from an older version or a hand-edited file may be out of range: clamp it first, e.g. "
                        "ui.scale = math.clamp(saved, {}, {}).",
                        arg_str(ctx, argc, argv, 0), kMinUiScale, kMaxUiScale, kMinUiScale, kMaxUiScale));
    I->host->set_ui_scale(float(v));
    return JS_UNDEFINED;
}

NATIVE(uiMirrorRtl) {  // () -> whether a right-to-left language mirrors the UI
    SETUP;
    return JS_NewBool(ctx, W.ui_mirror_rtl());
}

NATIVE(setUiMirrorRtl) {  // (on: boolean)
    SETUP;
    if (argc < 1 || !JS_IsBool(argv[0]))
        return throw_err(ctx, std::format("ui.mirrorRtl = {}: expected true or false (true mirrors the screen-space UI "
                                          "in a right-to-left language, "
                                          "docs/LOCALIZATION.md, \"Right-to-left text\").",
                                          arg_str(ctx, argc, argv, 0)));
    W.set_ui_mirror_rtl(JS_ToBool(ctx, argv[0]) != 0);
    return JS_UNDEFINED;
}

// ---- speech (fa/platform/speech.h; ui.speak, game.spoken) ---------------------------------------------------------------------
NATIVE(speak) {  // (text, interrupt) -> true when the system was asked to say it (false: the system has no speech)
    SETUP;
    const I18n* L = I->host->i18n();
    const std::string language = L && L->enabled() ? L->language() : std::string();
    // The code of an untrusted project's tool, or a test of one, does not make the system speak: the line is recorded (game.spoken())
    // and the call answers as a headless run does. It does not throw, so a game that speaks from a test it is stepped in still runs.
    const bool say = !I->untrusted_refusal("ui.speak()", I->host->speech().has_system_backend());
    return JS_NewBool(
        ctx, I->host->speech().speak(arg_str(ctx, argc, argv, 0), language, arg_bool(ctx, argc, argv, 1, true), say));
}

NATIVE(stopSpeaking) {
    SETUP;
    I->host->speech().stop();
    return JS_UNDEFINED;
}

NATIVE(speechAvailable) {
    SETUP;
    return JS_NewBool(ctx, I->host->speech().available());
}

NATIVE(spokenLog) {  // (clear) -> [{text, language, interrupt}], oldest first
    SETUP;
    Json list = Json::array();
    for (const SpokenLine& line : I->host->speech().spoken())
        list.push_back(Json::object({{"text", line.text}, {"language", line.language}, {"interrupt", line.interrupt}}));
    if (arg_bool(ctx, argc, argv, 0, false)) I->host->speech().clear_spoken();
    return I->from_json(list);
}

// ---- ui ---------------------------------------------------------------------------------------------------------------------
NATIVE(uiState) {  // () -> [focused, hovered]: entity handles, null for none (or when the host has no UI)
    SETUP;
    UiSystem* U = I->host->ui();
    auto live = [&](Entity e) { return W.alive(e) ? ent_val(ctx, e) : JS_NULL; };
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, live(U ? U->focused() : kNullEntity));
    JS_SetPropertyUint32(ctx, a, 1, live(U ? U->hovered() : kNullEntity));
    return a;
}

NATIVE(
    uiWidgetAt) {  // (x, y) -> entity | null: the topmost visible widget or Interactable at a screen point (UiSystem::widget_at)
    SETUP;
    const Vec2 p{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))};
    UiSystem* U = I->host->ui();
    const Entity e = U ? U->widget_at(W, I->host->design_size(), p, script_measure(I, "ui.widgetAt()"))
                       : ui_widget_at(W, I->host->design_size(), p);
    return e ? ent_val(ctx, e) : JS_NULL;
}

NATIVE(uiSetPointer) {  // (x, y, down) | (): the virtual pointer; no arguments gives the pointer back to the mouse
    SETUP;
    UiSystem* U = I->host->ui();
    if (!U) return throw_err(ctx, "ui.setPointer: this run has no UI system");
    if (argc < 2)
        U->clear_pointer();
    else
        U->set_pointer(
            {static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))},
            arg_bool(ctx, argc, argv, 2, false));
    return JS_UNDEFINED;
}

NATIVE(uiPointerState) {  // () -> [pointerOverUi, wheelConsumed, virtualPointerOn]
    SETUP;
    const UiSystem* U = I->host->ui();
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, JS_NewBool(ctx, U && U->pointer_over_ui()));
    JS_SetPropertyUint32(ctx, a, 1, JS_NewBool(ctx, U && U->wheel_consumed()));
    JS_SetPropertyUint32(ctx, a, 2, JS_NewBool(ctx, U && U->has_pointer()));
    return a;
}

// ---- tooltips (ui_tooltip.h, docs/MENUS.md "Tooltips") -----------------------------------------------------------------------
NATIVE(uiTooltipShow) {  // (content, x, y): throws when the content is not a tooltip
    SETUP;
    UiSystem* U = I->host->ui();
    if (!U) return throw_err(ctx, "ui.showTooltip: this run has no UI system");
    const Json content = argc > 0 ? I->to_json(argv[0]) : Json(nullptr);
    const Vec2 at{static_cast<float>(arg_num(ctx, argc, argv, 1)), static_cast<float>(arg_num(ctx, argc, argv, 2))};
    const VisualMeasure measure = script_measure(I, "ui.showTooltip");
    Result<void> r = U->show_tooltip(W, content, at, I->host->design_size(), measure);
    if (!r.ok()) return throw_err(ctx, r.error().to_string());
    return JS_UNDEFINED;
}

NATIVE(uiTooltipHide) {
    SETUP;
    if (UiSystem* U = I->host->ui()) U->hide_tooltip(W);
    return JS_UNDEFINED;
}

NATIVE(uiTooltipView) {  // () -> null | {title, lines, rect, source, widget}
    SETUP;
    return I->from_json(ui_tooltip_json(W.ui_tooltip(), ui_scale_clamped(W.ui_scale())));
}

NATIVE(uiTooltipDelay) {  // () -> seconds
    SETUP;
    return float_to_js(ctx, W.ui_tooltip_settings().delay);
}

NATIVE(uiSetTooltipDelay) {  // (seconds): 0 .. 60
    SETUP;
    double v = 0;
    const bool number = argc > 0 && JS_IsNumber(argv[0]) && JS_ToFloat64(ctx, &v, argv[0]) == 0 && std::isfinite(v);
    if (!number || v < 0.0 || v > 60.0)
        return throw_err(ctx, std::format("ui.tooltipDelay = {}: expected a number of seconds from 0 to 60 (0 shows a "
                                          "tooltip at once, the default is 0.5).",
                                          arg_str(ctx, argc, argv, 0)));
    UiTooltipSettings s = W.ui_tooltip_settings();
    s.delay = float(v);
    W.set_ui_tooltip_settings(s);
    return JS_UNDEFINED;
}

NATIVE(uiSetTooltipFn) {  // (entity, on): the entity has a script function for its tooltip
    SETUP;
    ENTITY(e, 0);
    if (UiSystem* U = I->host->ui()) U->set_script_tooltip(e, arg_bool(ctx, argc, argv, 1, true));
    return JS_UNDEFINED;
}

NATIVE(uiSetWorldTooltipFn) {  // (on)
    SETUP;
    if (UiSystem* U = I->host->ui()) U->set_world_tooltip(arg_bool(ctx, argc, argv, 0, true));
    return JS_UNDEFINED;
}

// ---- drag and drop (docs/MENUS.md "Drag and drop") ---------------------------------------------------------------------------
NATIVE(uiDragState) {  // () -> null | {id, payload, from, x, y, target, accepts}
    SETUP;
    const UiSystem* U = I->host->ui();
    return U ? I->from_json(U->drag_json(W)) : JS_NULL;
}

NATIVE(uiSetDropTarget) {  // (entity | null for the world, mode 0 none / 1 accept / 2 reject / 3 script function)
    SETUP;
    UiSystem* U = I->host->ui();
    if (!U) return throw_err(ctx, "ui.setDropTarget: this run has no UI system");
    Entity e;
    if (argc > 0 && !JS_IsNull(argv[0]) && !JS_IsUndefined(argv[0])) {
        JSValue exc = JS_UNDEFINED;
        if (!need_entity(I, ctx, argv[0], e, exc)) return exc;
    }
    const int mode = int(arg_num(ctx, argc, argv, 1));
    U->set_drop_target(e, mode == 1   ? UiDropMode::Accept
                          : mode == 2 ? UiDropMode::Reject
                          : mode == 3 ? UiDropMode::Script
                                      : UiDropMode::None);
    return JS_UNDEFINED;
}

NATIVE(uiSetDragImage) {  // (entity | null)
    SETUP;
    UiSystem* U = I->host->ui();
    if (!U) return throw_err(ctx, "ui.setDragImage: this run has no UI system");
    Entity e;
    if (argc > 0 && !JS_IsNull(argv[0]) && !JS_IsUndefined(argv[0])) {
        JSValue exc = JS_UNDEFINED;
        if (!need_entity(I, ctx, argv[0], e, exc)) return exc;
    }
    U->set_drag_image(e);
    return JS_UNDEFINED;
}

NATIVE(uiCancelDrag) {
    SETUP;
    if (UiSystem* U = I->host->ui()) U->cancel_drag(W, "script");
    return JS_UNDEFINED;
}

NATIVE(
    uiFocus) {  // (entity | null): true when focused; false for a disabled widget; throws saying why for any other entity that cannot take focus
    SETUP;
    UiSystem* U = I->host->ui();
    if (!U) return throw_err(ctx, "ui.focus: this run has no UI system");
    Entity e;
    if (argc > 0 && !JS_IsNull(argv[0]) && !JS_IsUndefined(argv[0])) {
        JSValue exc = JS_UNDEFINED;
        if (!need_entity(I, ctx, argv[0], e, exc)) return exc;
    }
    if (U->set_focus(W, e)) return JS_TRUE;
    const UiKind kind = ui_kind(W, e);
    if (ui_is_control(kind) && W.active_in_hierarchy(e)) {
        const UiControl* ctl = ui_control(W, e);
        if (ctl && !ctl->interactable) return JS_FALSE;  // greyed out: a screen that restores focus falls back itself
    }
    std::string why;
    if (ui_is_interactable(W, e)) {
        if (W.active_in_hierarchy(e))
            return JS_FALSE;  // set_focus refused an active one: it is disabled, like a greyed-out built-in widget
        why = "it is inactive (itself or an ancestor), so set active = true first";
    } else if (!ui_is_control(kind))
        why = kind == UiKind::None
                  ? "it has no Button, Toggle, Slider, TextField or Interactable component"
                  : std::string("a ") + ui_kind_name(kind) +
                        (kind == UiKind::Panel || kind == UiKind::ScrollList ? " is a container and"
                                                                             : " is touch-only and") +
                        " cannot be focused; focus a Button, Toggle, Slider, TextField or Interactable";
    else if (!W.active_in_hierarchy(e))
        why = "it is inactive (itself or an ancestor), so set active = true first";
    else
        why = "it cannot take focus";
    return throw_err(ctx, "ui.focus(target): '" + W.id_of(e) + "' cannot take focus: " + why);
}

// ---- entity.bounds() ----------------------------------------------------------------------------------------------
// The world-space axis-aligned rectangle of an entity's 2D visuals, from the same geometry the renderer draws. The geometry
// itself (Tilemap through tilemap_size(), Sprite, Shape2D and Text from size and pivot, the box around the four corners moved
// by the world matrix, the union over all visuals) is entity_world_rect() in fa/scene/bounds.h, shared with the editor's
// picking and selection outline. What only this module knows is how to measure a texture file and a text.
// Pixel size of a texture file as the renderer sees it: 32 x 32 (the missing-texture checker) when the file is missing or
// unreadable. Cached per file and modification time, so a script may ask every frame.
Vec2 texture_pixel_size(Impl* I, const std::string& path) {
    if (auto rt = I->runtimeTextures.find(path); rt != I->runtimeTextures.end())  // a texture of render.captureTexture
        return {static_cast<float>(rt->second.width), static_cast<float>(rt->second.height)};
    std::string key = fs::normalize(path);
    if (key.empty()) key = path;
    const std::int64_t mtime = fs::modified_time(key);
    auto it = I->texSizes.find(key);
    if (it == I->texSizes.end() || it->second.mtime != mtime) {
        Impl::TexSize ts{32, 32, mtime};
        if (auto size = texture_size(key); size.ok()) {
            ts.w = size->width;
            ts.h = size->height;
        }  // also an exported twin or atlas rect
        it = I->texSizes.insert_or_assign(key, ts).first;
    }
    return {static_cast<float>(it->second.w), static_cast<float>(it->second.h)};
}

NATIVE(textureSize) {  // (path) -> [w, h]; assets.textureSize
    SETUP;
    Vec2 s = texture_pixel_size(I, arg_str(ctx, argc, argv, 0));
    return array_of(ctx, {s.x, s.y});
}

// ---- render.captureTexture / render.textureFromPNG ------------------------------------------------------------------------
constexpr int kMaxRuntimeTextures = 32;
constexpr int kMaxRuntimeTextureSide = 2048;  // render.captureTexture of the whole frame
constexpr int kMaxWorldTextureSide =
    Renderer::kMaxWorldCaptureSide;  // of the world, and what textureFromPNG takes (4096)

// Registers `img` as a run-time texture: uploaded when the run has a renderer (the id is the renderer's), kept in
// I->runtimeTextures either way. Returns the id; "" with *error set when it cannot be made.
std::string add_runtime_texture(Impl* I, Image img, std::string* error) {
    if (I->runtimeTextures.size() >= std::size_t(kMaxRuntimeTextures)) {
        *error = std::format(
            "{} textures are alive already (the limit). Call texture.destroy() on the ones you no longer show, "
            "for example the picture of a slot that was overwritten",
            kMaxRuntimeTextures);
        return {};
    }
    std::string id;
    if (Renderer* r = I->host->renderer(); r && r->initialized()) {
        id = r->create_runtime_texture(img, error);
        if (id.empty()) return {};
    } else {
        id = "runtime:" + std::to_string(I->nextPlainTexture++);
    }
    I->runtimeTextures[id] = std::move(img);
    return id;
}

JSValue runtime_texture_info(JSContext* ctx, const std::string& id, const Image& img, bool placeholder) {
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, JS_NewString(ctx, id.c_str()));
    JS_SetPropertyUint32(ctx, a, 1, JS_NewInt32(ctx, img.width));
    JS_SetPropertyUint32(ctx, a, 2, JS_NewInt32(ctx, img.height));
    JS_SetPropertyUint32(ctx, a, 3, JS_NewBool(ctx, placeholder));
    return a;
}

NATIVE(renderCapture) {  // (width, height, stretch) -> [id, width, height, placeholder]; render.captureTexture
    SETUP;
    const int w = int(arg_num(ctx, argc, argv, 0)), h = int(arg_num(ctx, argc, argv, 1));
    if (w < 1 || h < 1 || w > kMaxRuntimeTextureSide || h > kMaxRuntimeTextureSide)
        return throw_err(
            ctx,
            std::format(
                "render.captureTexture({{ width, height }}): both must be whole numbers from 1 to {}, but got {} x {}",
                kMaxRuntimeTextureSide, w, h));
    Image img;
    bool placeholder = false;
    if (Renderer* r = I->host->renderer(); r && r->initialized()) {
        std::string err;
        Image full;
        bool captured = false;
        {
            const ScriptSystem::Impl::EngineWork work(*I);  // the frame it draws is not the script's
            captured = I->host->capture_frame(full, &err);
        }
        if (!captured) return throw_err(ctx, "render.captureTexture: " + err);
        img = arg_bool(ctx, argc, argv, 2) ? resize_image(full, w, h) : cover_image(full, w, h);
    } else {  // no graphics (headless run, test without a GPU): a flat picture of the size asked, so the game's code runs on
        placeholder = true;
        img.width = w;
        img.height = h;
        img.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
        for (std::size_t i = 0; i < img.rgba.size(); i += 4) {
            img.rgba[i] = 0x2a;
            img.rgba[i + 1] = 0x2e;
            img.rgba[i + 2] = 0x3a;
            img.rgba[i + 3] = 0xff;
        }
    }
    std::string err;
    const std::string id = add_runtime_texture(I, std::move(img), &err);
    if (id.empty()) return throw_err(ctx, "render.captureTexture: " + err);
    return runtime_texture_info(ctx, id, I->runtimeTextures[id], placeholder);
}

// The union of the world-space visuals of `root` and its descendants (entity.bounds() of each), nullopt when none draws.
std::optional<Rect> subtree_world_rect(Impl* I, Entity root, const VisualMeasure& measure) {
    World& W = I->host->world();
    std::optional<Rect> out;
    std::vector<Entity> stack{root};
    while (!stack.empty()) {
        const Entity e = stack.back();
        stack.pop_back();
        if (const std::optional<Rect> b = entity_world_rect(W, e, measure)) {
            if (!out)
                out = *b;
            else {
                const float x0 = std::min(out->x, b->x), y0 = std::min(out->y, b->y);
                const float x1 = std::max(out->x + out->w, b->x + b->w), y1 = std::max(out->y + out->h, b->y + b->h);
                out = Rect{x0, y0, x1 - x0, y1 - y0};
            }
        }
        for (Entity c : W.children(e)) stack.push_back(c);
    }
    return out;
}

// (entity | null, x, y, w, h, scale) -> [id, width, height, placeholder]; render.captureTexture({ entity | rect, scale }). With an
// entity the rectangle is the union of the bounds of its subtree (x, y, w, h are ignored).
NATIVE(renderCaptureWorld) {
    SETUP;
    const char* label = "render.captureTexture({ entity | rect, space: \"world\", scale })";
    Entity subject;
    Rect rect{static_cast<float>(arg_num(ctx, argc, argv, 1)), static_cast<float>(arg_num(ctx, argc, argv, 2)),
              static_cast<float>(arg_num(ctx, argc, argv, 3)), static_cast<float>(arg_num(ctx, argc, argv, 4))};
    const float scale = static_cast<float>(arg_num(ctx, argc, argv, 5, 1.0));
    if (argc > 0 && !JS_IsNull(argv[0])) {
        ENTITY(e, 0);
        subject = e;
        VisualMeasure measure = script_measure(I, "render.captureTexture() of a Text");
        measure.textureSize = [I](const std::string& path) { return texture_pixel_size(I, path); };
        const std::optional<Rect> box = subtree_world_rect(I, subject, measure);
        if (!box)
            return throw_err(
                ctx,
                std::format(
                    "{}: entity '{}' and its children draw nothing in world space (no Sprite, Shape2D, Text or Tilemap "
                    "with space \"world\", or an empty one), so there is no area to photograph. Give the area yourself "
                    "with rect: [x, y, width, height] "
                    "in world units (that draws everything inside it, not only this entity)",
                    label, W.id_of(subject)));
        rect = *box;
    }
    if (!std::isfinite(rect.x) || !std::isfinite(rect.y) || !(rect.w > 0.0f) || !(rect.h > 0.0f) ||
        !std::isfinite(rect.w) || !std::isfinite(rect.h))
        return throw_err(
            ctx,
            std::format(
                "{}: the area [{}, {}, {}, {}] is empty. rect is [x, y, width, height] in world units, +Y up, with a "
                "positive width and height",
                label, rect.x, rect.y, rect.w, rect.h));
    if (!std::isfinite(scale) || !(scale > 0.0f))
        return throw_err(
            ctx, std::format("{}: scale must be a number above 0 (pixels per world unit, default 1), but got {}", label,
                             scale));
    const double pw = std::ceil(double(rect.w) * double(scale) - 1e-4),
                 ph = std::ceil(double(rect.h) * double(scale) - 1e-4);
    if (pw > kMaxWorldTextureSide || ph > kMaxWorldTextureSide)
        return throw_err(ctx, std::format("{}: the picture would be {} x {} pixels ({} x {} world units at scale {}), "
                                          "more than the {} a side a texture "
                                          "may have. Use a smaller scale (at most {}) or a smaller area",
                                          label, static_cast<long long>(pw), static_cast<long long>(ph), rect.w, rect.h,
                                          scale, kMaxWorldTextureSide,
                                          static_cast<double>(kMaxWorldTextureSide) / std::max(rect.w, rect.h)));
    const int w = std::max(1, static_cast<int>(pw)), h = std::max(1, static_cast<int>(ph));
    Image img;
    bool placeholder = false;
    if (Renderer* r = I->host->renderer(); r && r->initialized()) {
        std::string err;
        Renderer::WorldCapture spec;
        spec.rect = rect;
        spec.scale = scale;
        spec.subject = subject;
        if (!r->capture_world(W, spec, img, &err)) return throw_err(ctx, std::string(label) + ": " + err);
    } else {  // no graphics: a flat picture of the size the capture would have, so the game's code runs on
        placeholder = true;
        img.width = w;
        img.height = h;
        img.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
        for (std::size_t i = 0; i < img.rgba.size(); i += 4) {
            img.rgba[i] = 0x2a;
            img.rgba[i + 1] = 0x2e;
            img.rgba[i + 2] = 0x3a;
            img.rgba[i + 3] = 0xff;
        }
    }
    std::string err;
    const std::string id = add_runtime_texture(I, std::move(img), &err);
    if (id.empty()) return throw_err(ctx, std::string(label) + ": " + err);
    return runtime_texture_info(ctx, id, I->runtimeTextures[id], placeholder);
}

NATIVE(renderFromPng) {  // (base64 text) -> [id, width, height, false]; render.textureFromPNG
    SETUP;
    std::string text = arg_str(ctx, argc, argv, 0);
    if (const std::size_t comma = text.find(','); text.rfind("data:", 0) == 0 && comma != std::string::npos)
        text.erase(0, comma + 1);
    const std::vector<unsigned char> bytes = base64_decode(text);
    if (bytes.empty())
        return throw_err(
            ctx,
            "render.textureFromPNG(png): the text is not Base64 (or is empty). Pass what texture.toPNG() returned, "
            "for example render.textureFromPNG(storage.get(\"slot1.png\"))");
    auto img = decode_image(bytes.data(), bytes.size(), W.import_limits());  // the project's importLimits
    if (!img.ok())
        return throw_err(ctx, "render.textureFromPNG(png): the bytes are not an image: " + img.error().message +
                                  (img.error().hint.empty() ? "" : " " + img.error().hint));
    if (img->width > kMaxWorldTextureSide || img->height > kMaxWorldTextureSide)
        return throw_err(ctx, std::format("render.textureFromPNG(png): the picture is {} x {}, more than the {} pixels "
                                          "a side a run-time texture may have",
                                          img->width, img->height, kMaxWorldTextureSide));
    std::string err;
    const std::string id = add_runtime_texture(I, std::move(*img), &err);
    if (id.empty()) return throw_err(ctx, "render.textureFromPNG: " + err);
    return runtime_texture_info(ctx, id, I->runtimeTextures[id], false);
}

NATIVE(renderPng) {  // (id) -> Base64 text of the PNG; texture.toPNG
    SETUP;
    auto it = I->runtimeTextures.find(arg_str(ctx, argc, argv, 0));
    if (it == I->runtimeTextures.end()) return throw_err(ctx, "texture.toPNG(): the texture was destroyed");
    const std::vector<std::uint8_t> png = encode_png(it->second);
    return JS_NewString(ctx, base64_encode(png.data(), png.size()).c_str());
}

NATIVE(renderDestroy) {  // (id) -> bool; texture.destroy
    SETUP;
    const std::string id = arg_str(ctx, argc, argv, 0);
    if (I->runtimeTextures.erase(id) == 0) return JS_FALSE;
    if (Renderer* r = I->host->renderer()) r->destroy_runtime_texture(id);
    return JS_TRUE;
}

// ---- mesh.create / update / destroy / save ---------------------------------------------------------------------------------
// The JS side (factoria.js, `mesh`) turns every array into a Float32Array (Uint32Array for indices) and every material into
// a plain object, so the arrays are read here as bytes.
// Reads `v` (a typed array of 4-byte elements) into `out`; false when `v` is undefined or null (not given).
bool typed_array_words(JSContext* ctx, JSValueConst v, std::vector<std::uint32_t>& out) {
    if (JS_IsUndefined(v) || JS_IsNull(v)) return false;
    std::size_t off = 0, len = 0, per = 0;
    JSValue buf = JS_GetTypedArrayBuffer(ctx, v, &off, &len, &per);
    if (JS_IsException(buf)) {
        JS_FreeValue(ctx, JS_GetException(ctx));
        return false;
    }
    std::size_t size = 0;
    const std::uint8_t* data = JS_GetArrayBuffer(ctx, &size, buf);
    if (data && per == 4 && off + len <= size) {
        out.resize(len / 4);
        if (len) std::memcpy(out.data(), data + off, len);
    }
    JS_FreeValue(ctx, buf);
    return true;
}

// The MeshInput a script call gives: (arrays, submeshes) -> *in; "" or a message.
std::string mesh_input_of(Impl* I, JSContext* ctx, JSValueConst arrays, JSValueConst submeshes, MeshInput* in) {
    auto floats = [&](const char* key, std::vector<float>& dst) {
        JSValue v = JS_GetPropertyStr(ctx, arrays, key);
        std::vector<std::uint32_t> words;
        if (typed_array_words(ctx, v, words)) {
            dst.resize(words.size());
            if (!words.empty()) std::memcpy(dst.data(), words.data(), words.size() * 4);
        }
        JS_FreeValue(ctx, v);
    };
    floats("positions", in->positions);
    floats("normals", in->normals);
    floats("uvs", in->uvs);
    floats("tangents", in->tangents);
    floats("colors", in->colors);
    JSValue ix = JS_GetPropertyStr(ctx, arrays, "indices");
    in->hasIndices = typed_array_words(ctx, ix, in->indices);
    JS_FreeValue(ctx, ix);
    if (!JS_IsUndefined(submeshes) && !JS_IsNull(submeshes)) {
        Json args = Json::object({{"submeshes", I->to_json(submeshes)}});
        auto parsed = mesh_input_from_json(args);
        if (!parsed.ok()) return parsed.error().to_string();
        in->submeshes = std::move(parsed->submeshes);
    }
    return {};
}

NATIVE(meshCreate) {  // (arrays, submeshes) -> info; mesh.create
    SETUP;
    MeshInput in;
    if (std::string e = mesh_input_of(I, ctx, argv[0], argc > 1 ? argv[1] : JS_UNDEFINED, &in); !e.empty())
        return throw_err(ctx, "mesh.create: " + e);
    auto id = W.meshes().create(in);
    if (!id.ok()) return throw_err(ctx, "mesh.create: " + id.error().to_string());
    return I->from_json(mesh_info_json(*W.meshes().find(*id)));
}

NATIVE(meshUpdate) {  // (id, arrays, submeshes) -> info; mesh.update
    SETUP;
    const std::string id = arg_str(ctx, argc, argv, 0);
    MeshInput in;
    if (std::string e = mesh_input_of(I, ctx, argv[1], argc > 2 ? argv[2] : JS_UNDEFINED, &in); !e.empty())
        return throw_err(ctx, "mesh.update: " + e);
    auto r = W.meshes().update(id, in);
    if (!r.ok()) return throw_err(ctx, "mesh.update: " + r.error().to_string());
    return I->from_json(mesh_info_json(*W.meshes().find(id)));
}

NATIVE(meshDestroy) {  // (id) -> bool; mesh.destroy
    SETUP;
    const std::string id = arg_str(ctx, argc, argv, 0);
    auto r = W.meshes().destroy(id);
    if (!r.ok()) return throw_err(ctx, "mesh.destroy: " + r.error().to_string());
    return JS_TRUE;
}

NATIVE(meshInfo) {  // (id) -> info, or null when the mesh is not alive; mesh.info
    SETUP;
    const MeshStore::Entry* e = W.meshes().find(arg_str(ctx, argc, argv, 0));
    return e ? I->from_json(mesh_info_json(*e)) : JS_NULL;
}

NATIVE(meshList) {  // () -> [info]; mesh.list
    SETUP;
    Json out = Json::array();
    for (const std::string& id : W.meshes().ids()) out.push_back(mesh_info_json(*W.meshes().find(id)));
    return I->from_json(out);
}

NATIVE(meshSave) {  // (id, path) -> the path written; mesh.save
    SETUP;
    if (auto refused = I->untrusted_refusal("mesh.save()", true))  // it writes a .glb into the project
        return throw_long(ctx, refused->first + " (hint: " + refused->second + ")");
    auto got = W.meshes().get(arg_str(ctx, argc, argv, 0));
    if (!got.ok()) return throw_err(ctx, "mesh.save: " + got.error().to_string());
    auto path = save_mesh_glb((*got)->data, arg_str(ctx, argc, argv, 1));
    if (!path.ok()) return throw_err(ctx, path.error().to_string());
    return JS_NewString(ctx, path->c_str());
}

NATIVE(uiLayout) {  // () -> undefined: the per-frame UI layout, now
    SETUP;
    UiSystem* U = I->host->ui();
    if (!U) return throw_err(ctx, "ui.layout: this run has no UI system");
    const VisualMeasure measure = script_measure(I, "ui.layout()");
    U->layout(W, I->host->design_size(), measure,
              false);  // the script is still changing the menu: the frame's layout warns
    return JS_UNDEFINED;
}

NATIVE(
    uiUnclickable) {  // (entity) -> null | string: why a widget cannot be clicked now (game.click throws it), null when it can
    SETUP;
    ENTITY(e, 0);
    const Vec2 design = I->host->design_size();
    if (ui_is_interactable(W, e)) {
        if (!W.active_in_hierarchy(e))
            return JS_NewString(
                ctx, "it or one of its parents is inactive (active = false), so it is not drawn and takes no clicks");
        UiSystem* U = I->host->ui();
        if (U) {
            const UiClickAim aim = U->click_aim(W, e, design, script_measure(I, "ui.unclickable()"));
            if (!aim.point) return JS_NewString(ctx, aim.problem.c_str());
        }
        return JS_NULL;
    }
    if (ui_kind(W, e) == UiKind::None) return JS_NULL;
    if (!W.active_in_hierarchy(e))
        return JS_NewString(
            ctx, "it or one of its parents is inactive (active = false), so it is not drawn and takes no clicks");
    const std::optional<Rect> r = ui_rect(W, e, design);
    if (!r || !(r->w > 0) || !(r->h > 0))
        return JS_NewString(ctx, "it has no area (its size is 0), so it was never laid out: give it a size, or make it "
                                 "a child of a Panel with a layout");
    if (const std::optional<Rect> clip = ui_clip_rect(W, e, design))
        if (!(clip->w > 0) || !(clip->h > 0) || !clip->overlaps(*r))
            return JS_NewString(ctx, "it is scrolled out of its ScrollList, so it is clipped away: scroll it into view "
                                     "first (ui.focus(widget) scrolls to it)");
    if (UiSystem* U = I->host->ui(); U && canvas_of(W, e) != kNullEntity) {  // a WorldCanvas: through the camera
        const UiClickAim aim = U->click_aim(W, e, design, script_measure(I, "ui.unclickable()"));
        if (!aim.point && !aim.problem.empty()) return JS_NewString(ctx, aim.problem.c_str());
    }
    return JS_NULL;
}

NATIVE(
    uiAim) {  // (entity) -> [x, y] | null | string: where the mouse goes to click an Interactable (through a mesh that shows its page, if need be) or a widget of a WorldCanvas; the string says why the latter has no place on the screen
    SETUP;
    ENTITY(e, 0);
    UiSystem* U = I->host->ui();
    if (!U || (!ui_is_interactable(W, e) && canvas_of(W, e) == kNullEntity)) return JS_NULL;
    const UiClickAim aim = U->click_aim(W, e, I->host->design_size(), script_measure(I, "game.click()"));
    if (!aim.point) {  // a canvas widget's rectangle is in the canvas's pixels: there is nothing to fall back to
        if (canvas_of(W, e) != kNullEntity && ui_kind(W, e) != UiKind::None)
            return JS_NewString(ctx, aim.problem.c_str());
        return JS_NULL;
    }
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, float_to_js(ctx, aim.point->x));
    JS_SetPropertyUint32(ctx, a, 1, float_to_js(ctx, aim.point->y));
    return a;
}

NATIVE(screenRect) {  // (entity) -> [x, y, w, h] in design pixels, top-left origin | null
    SETUP;
    ENTITY(e, 0);
    if (!W.active_in_hierarchy(e)) return JS_NULL;  // hidden by itself or a parent: not on screen, like ui.state
    const VisualMeasure measure = script_measure(I, "ui.rectOf() of a Text");
    UiSystem* U = I->host->ui();
    const std::optional<Rect> box =
        ui_is_interactable(W, e) ? (U ? U->interactable_rect(W, e, I->host->design_size(), measure) : std::nullopt)
                                 : ui_screen_rect(W, e, I->host->design_size(), measure);
    if (!box) return JS_NULL;
    JSValue a = JS_NewArray(ctx);
    const float v[4] = {box->x, box->y, box->w, box->h};
    for (uint32_t i = 0; i < 4; ++i) JS_SetPropertyUint32(ctx, a, i, float_to_js(ctx, v[i]));
    return a;
}

NATIVE(
    overflowed) {  // (entity) -> bool: the text of a Text or a widget label does not fit its box at its effective size
    SETUP;
    ENTITY(e, 0);
    const VisualMeasure measure = script_measure(I, "ui.overflowed()");
    return JS_NewBool(ctx, ui_text_overflowed(W, e, I->host->design_size(), measure));
}

NATIVE(bounds) {  // (entity) -> [x, y, w, h] | null
    SETUP;
    ENTITY(e, 0);
    VisualMeasure measure = script_measure(I, "entity.bounds() of a Text");
    measure.textureSize = [I](const std::string& path) { return texture_pixel_size(I, path); };
    const std::optional<Rect> box = entity_world_rect(W, e, measure);
    if (!box) return JS_NULL;
    JSValue a = JS_NewArray(ctx);
    const float v[4] = {box->x, box->y, box->w, box->h};
    for (uint32_t i = 0; i < 4; ++i) JS_SetPropertyUint32(ctx, a, i, float_to_js(ctx, v[i]));
    return a;
}

// Tilemap tile access of entity.tilemap: (entity, col, row[, tile]). The array of `tiles` is neither copied to JS nor
// replaced: one element changes in place (see set_tilemap_tile).
// A cell coordinate or tile value from a script number: floored and clamped before the cast (a double outside int is
// undefined behaviour), NaN reads as 0. Far outside any map, so the cell is "outside" and the call says so.
int cell_arg(double d) {
    if (!(d == d)) return 0;
    return static_cast<int>(std::floor(std::clamp(d, -2.0e9, 2.0e9)));
}

// A tile VALUE from a script number: truncated toward zero (-0.5 is 0, not -1, which would erase the cell; only a cell
// coordinate floors) and clamped like cell_arg. NaN reads as 0.
int tile_value_arg(double d) {
    if (!(d == d)) return 0;
    return static_cast<int>(std::trunc(std::clamp(d, -2.0e9, 2.0e9)));
}

Tilemap* script_tilemap(Impl* I, JSContext* ctx, Entity e, JSValue* exc) {
    Tilemap* tm = I->host->world().get<Tilemap>(e);
    if (!tm)
        *exc = throw_err(ctx, "entity '" + I->host->world().id_of(e) +
                                  "' has no Tilemap component; add one: entity.add(\"Tilemap\", {tileset: "
                                  "\"assets/tiles.png\", tileSize: [16, 16], width: 8, height: 8, tiles: [...]})");
    return tm;
}

NATIVE(tileGet) {  // (entity, col, row) -> tile value (index + flag bits), -1 = empty or outside the map
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    const int col = cell_arg(arg_num(ctx, argc, argv, 1, 0)), row = cell_arg(arg_num(ctx, argc, argv, 2, 0));
    return JS_NewInt32(ctx, tilemap_tile_at(*tm, tilemap_size(*tm), col, row));
}

NATIVE(tileDims) {  // (entity) -> [width, height] in tiles, the size drawing and collision use (tilemap_size)
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    const TilemapSize size = tilemap_size(*tm);
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, JS_NewInt32(ctx, size.width));
    JS_SetPropertyUint32(ctx, a, 1, JS_NewInt32(ctx, size.height));
    return a;
}

NATIVE(
    tileCellAt) {  // (entity, x, y) -> [col, row, inside]: the cell under the WORLD point (x, y), even outside the map
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    const Vec3 local = W.world_matrix(e).inverse().transform_point(
        {float(arg_num(ctx, argc, argv, 1, 0)), float(arg_num(ctx, argc, argv, 2, 0)), 0.0f});
    int col = 0, row = 0;
    if (!tilemap_cell_at_local(*tm, {local.x, local.y}, col, row))
        return throw_err(ctx, "tilemap.cellAt: the Tilemap on '" + W.id_of(e) +
                                  "' has no positive tileSize, so it has no cells; set Tilemap.tileSize to [width, "
                                  "height] in world units");
    const TilemapSize size = tilemap_size(*tm);
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, JS_NewInt32(ctx, col));
    JS_SetPropertyUint32(ctx, a, 1, JS_NewInt32(ctx, row));
    JS_SetPropertyUint32(ctx, a, 2, JS_NewBool(ctx, col >= 0 && row >= 0 && col < size.width && row < size.height));
    return a;
}

NATIVE(tileCellToWorld) {  // (entity, col, row) -> [x, y]: the WORLD position of the centre of the cell
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    const Vec2 local =
        tilemap_cell_center(*tm, cell_arg(arg_num(ctx, argc, argv, 1, 0)), cell_arg(arg_num(ctx, argc, argv, 2, 0)));
    const Vec3 w = W.world_matrix(e).transform_point({local.x, local.y, 0.0f});
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, float_to_js(ctx, w.x));
    JS_SetPropertyUint32(ctx, a, 1, float_to_js(ctx, w.y));
    return a;
}

NATIVE(tileSet) {  // (entity, col, row, tile) -> void; throws when outside the map or the value is not a tile
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    const double c = arg_num(ctx, argc, argv, 1, 0), r = arg_num(ctx, argc, argv, 2, 0),
                 v = arg_num(ctx, argc, argv, 3, -1);
    if (!set_tilemap_tile(*tm, cell_arg(c), cell_arg(r), tile_value_arg(v))) {
        const TilemapSize size = tilemap_size(*tm);
        return throw_err(
            ctx, std::format("tilemap.setTile({}, {}, {}) failed: the cell must be inside the {} x {} map (0-based, "
                             "row 0 = top) and the tile -1 (empty) or a tile index (plus optional flip flags)",
                             c, r, v, size.width, size.height));
    }
    return JS_UNDEFINED;
}

NATIVE(
    tileLogicAt) {  // (entity, col, row) -> the logic value (0 when there is no logic layer or the cell is outside the map)
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    const int col = cell_arg(arg_num(ctx, argc, argv, 1, 0)), row = cell_arg(arg_num(ctx, argc, argv, 2, 0));
    return JS_NewInt32(ctx, tilemap_logic_at(*tm, tilemap_size(*tm), col, row));
}

NATIVE(tileLogicSet) {  // (entity, col, row, value) -> void; throws when outside the map or the value is not 0..65535
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    const double c = arg_num(ctx, argc, argv, 1, 0), r = arg_num(ctx, argc, argv, 2, 0),
                 v = arg_num(ctx, argc, argv, 3, 0);
    if (!(v >= 0 && v <= 65535 && v == std::floor(v)) ||
        !set_tilemap_logic(*tm, cell_arg(c), cell_arg(r), static_cast<int>(v))) {
        const TilemapSize size = tilemap_size(*tm);
        return throw_err(ctx,
                         std::format("tilemap.setLogic({}, {}, {}) failed: the cell must be inside the {} x {} map "
                                     "(0-based, row 0 = top) and the value a whole number 0..65535",
                                     c, r, v, size.width, size.height));
    }
    return JS_UNDEFINED;
}

// Autotile terrains of entity.tilemap (fa/scene/autotile.h): the cells arrive normalised as an array of [col, row].
Json terrain_result_json(const TerrainPaintResult& r) {
    constexpr std::size_t kMaxListed = 1000;
    Json changes = Json::array();
    for (std::size_t i = 0; i < r.changes.size() && i < kMaxListed; ++i)
        changes.push_back(Json::object({{"col", r.changes[i].col},
                                        {"row", r.changes[i].row},
                                        {"from", r.changes[i].from},
                                        {"to", r.changes[i].to}}));
    return Json::object(
        {{"painted", r.painted}, {"outside", r.outside}, {"changed", r.changes.size()}, {"changes", changes}});
}

NATIVE(tilePaintTerrain) {  // (entity, terrain, [[col,row],...], erase) -> {painted, outside, changed, changes}
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    const Json cellsJson = I->to_json(argc > 2 ? argv[2] : JS_UNDEFINED);
    std::vector<std::pair<int, int>> cells;
    if (cellsJson.is_array())
        for (const Json& c : cellsJson)
            if (c.is_array() && c.size() == 2 && c[0].is_number() && c[1].is_number())
                cells.push_back({cell_arg(c[0].get<double>()), cell_arg(c[1].get<double>())});
    auto r = paint_terrain(*tm, arg_str(ctx, argc, argv, 1), cells, arg_num(ctx, argc, argv, 3, 0) != 0);
    if (!r.ok()) return throw_err(ctx, "tilemap.paintTerrain: " + r.error().to_string());
    return I->from_json(terrain_result_json(*r));
}

NATIVE(tileRetile) {  // (entity) -> {painted, outside, changed, changes}
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    auto r = retile_terrains(*tm);
    if (!r.ok()) return throw_err(ctx, "tilemap.retile: " + r.error().to_string());
    return I->from_json(terrain_result_json(*r));
}

NATIVE(tileTerrainAt) {  // (entity, col, row) -> the name of the terrain the cell belongs to, or null
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    auto terrains = parse_terrains(tm->terrains);
    if (!terrains.ok())
        return throw_err(ctx, "tilemap.terrainAt: this tilemap's terrain rules are invalid: " +
                                  terrains.error().to_string());
    const int col = cell_arg(arg_num(ctx, argc, argv, 1, 0)), row = cell_arg(arg_num(ctx, argc, argv, 2, 0));
    const TerrainOfTile of = terrain_of_tile(*terrains, tilemap_tile_at(*tm, tilemap_size(*tm), col, row));
    return of.terrain.empty() ? JS_NULL : JS_NewString(ctx, of.terrain.c_str());
}

// ---- components ---------------------------------------------------------------------------------------------------
NATIVE(hasComp) {
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    const std::string name = arg_str(ctx, argc, argv, 1);
    // A component the player's profile left out (RigidBody3D in the small player): no entity has it, so the answer is false.
    // Not a mistake of the script: entity.isTouching() asks for the 3D bodies of every entity, and a game may check for them too.
    if (const TypeRegistry& reg = TypeRegistry::global(); !reg.find(name) && reg.find_unavailable(name))
        return JS_FALSE;
    const TypeInfo* t = find_type(ctx, name, &exc);
    if (!t) return exc;
    return JS_NewBool(ctx, W.get(e, *t) != nullptr);
}

NATIVE(hasCompT) {  // (entity, type index) -> bool: hasComp without the lookup of the name
    SETUP;
    ENTITY(e, 0);
    double tid = 0;
    if (argc > 1) JS_ToFloat64(ctx, &tid, argv[1]);
    const TypeInfo* t = TypeRegistry::global().get(static_cast<TypeId>(tid));
    if (!t) return throw_err(ctx, "internal error: unknown component type index");
    return JS_NewBool(ctx, W.get(e, *t) != nullptr);
}

NATIVE(compType) {  // component name -> type index (throws on unknown)
    SETUP;
    JSValue exc = JS_UNDEFINED;
    const TypeInfo* t = find_type(ctx, arg_str(ctx, argc, argv, 0), &exc);
    if (!t) return exc;
    return JS_NewInt32(ctx, static_cast<int32_t>(t->id));
}

NATIVE(addComp) {
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    const TypeInfo* t = find_type(ctx, arg_str(ctx, argc, argv, 1), &exc);
    if (!t) return exc;
    if (t->name == "EntityInfo" || t->name == "Transform") return JS_NewInt32(ctx, static_cast<int32_t>(t->id));
    Json fields = argc > 2 ? I->to_json(argv[2]) : Json::object();
    if (fields.is_null()) fields = Json::object();
    if (!fields.is_object()) return throw_err(ctx, "entity.add(name, fields): fields must be an object");
    for (const auto& item : fields.items()) note_server_field(*I, e, t->name, item.key());
    auto r = patch_component(W, e, *t, fields);
    if (!r) return throw_err(ctx, r.error().to_string());
    if (t->name == "Script") I->construct_for({e});
    return JS_NewInt32(ctx, static_cast<int32_t>(t->id));
}

NATIVE(removeComp) {
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    const TypeInfo* t = find_type(ctx, arg_str(ctx, argc, argv, 1), &exc);
    if (!t) return exc;
    if (t->name == "EntityInfo" || t->name == "Transform")
        return throw_err(ctx, "the " + t->name + " component cannot be removed");
    bool had = W.get(e, *t) != nullptr;
    W.remove(e, *t);
    return JS_NewBool(ctx, had);
}

NATIVE(compNames) {
    SETUP;
    ENTITY(e, 0);
    JSValue a = JS_NewArray(ctx);
    uint32_t i = 0;
    for (const TypeInfo* t : W.components_of(e)) {
        if (t->name == "EntityInfo") continue;
        JS_SetPropertyUint32(ctx, a, i++, JS_NewString(ctx, t->name.c_str()));
    }
    return a;
}

NATIVE(compJson) {
    SETUP;
    void* obj = nullptr;
    const TypeInfo* t = nullptr;
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!resolve_obj(I, ctx, argv[0], argv[1], obj, t, e, exc, false)) return exc;
    Json j = e.is_null() ? object_to_json(*t, obj, true, true) : component_to_json(W, e, *t, true, true);
    if (e.is_null() == false && t->name == "EntityInfo") {
        j["tags"] = std::as_const(W).info(e).tags;
    }
    return I->from_json(j);
}

NATIVE(patchComp) {
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    const TypeInfo* t = find_type(ctx, arg_str(ctx, argc, argv, 1), &exc);
    if (!t) return exc;
    Json fields = I->to_json(argc > 2 ? argv[2] : JS_UNDEFINED);
    if (!fields.is_object())
        return throw_err(ctx, "entity.set(name, fields): fields must be an object like { speed: 3 }");
    if (t->name == "EntityInfo" && fields.contains("id")) {
        auto r = W.set_id(e, fields["id"].get<std::string>());
        if (!r) return throw_err(ctx, r.error().to_string());
        fields.erase("id");
    }
    if (t->name == "EntityInfo" && fields.contains("tags")) {
        label_info(W, e).tags = fields["tags"].get<std::vector<std::string>>();
        W.bump_revision(e);
        fields.erase("tags");
    }
    auto r = patch_component(W, e, *t, fields);
    if (!r) return throw_err(ctx, r.error().to_string());
    if (t->name == "Script") I->construct_for({e});
    return JS_UNDEFINED;
}

NATIVE(fget) {
    SETUP;
    void* obj = nullptr;
    const TypeInfo* t = nullptr;
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!resolve_obj(I, ctx, argv[0], argv[1], obj, t, e, exc, false)) return exc;
    int32_t fi = 0;
    JS_ToInt32(ctx, &fi, argv[2]);
    if (fi < 0 || fi >= static_cast<int32_t>(t->fields.size()))
        return throw_err(ctx, "internal error: bad field index");
    const FieldInfo& f = t->fields[static_cast<size_t>(fi)];
    const void* p = f.ptr(obj);
    switch (f.kind) {
        case FieldKind::Bool: return JS_NewBool(ctx, *static_cast<const bool*>(p));
        case FieldKind::Int: return JS_NewInt32(ctx, *static_cast<const std::int32_t*>(p));
        case FieldKind::Float: return float_to_js(ctx, *static_cast<const float*>(p));
        case FieldKind::String:
        case FieldKind::Asset: return JS_NewString(ctx, static_cast<const std::string*>(p)->c_str());
        case FieldKind::Enum: {
            std::int32_t v = *static_cast<const std::int32_t*>(p);
            if (v >= 0 && v < static_cast<std::int32_t>(f.enumNames.size()))
                return JS_NewString(ctx, f.enumNames[static_cast<size_t>(v)].c_str());
            return JS_NewInt32(ctx, v);
        }
        case FieldKind::Entity: {
            Entity target = *static_cast<const Entity*>(p);
            if (target.is_null() || !W.alive(target)) return JS_NULL;
            return ent_val(ctx, target);
        }
        case FieldKind::Json: return I->from_json(*static_cast<const Json*>(p));
        case FieldKind::ArrayI32: return array_to_js(ctx, *static_cast<const ArrayI32*>(p));
        case FieldKind::ArrayF32: return array_to_js(ctx, *static_cast<const ArrayF32*>(p));
        case FieldKind::ArrayU8: return array_to_js(ctx, *static_cast<const ArrayU8*>(p));
        default: {
            int n = float_count(f.kind);
            const float* fp = static_cast<const float*>(p);
            JSValue a = JS_NewArray(ctx);
            for (int i = 0; i < n; ++i) JS_SetPropertyUint32(ctx, a, static_cast<uint32_t>(i), float_to_js(ctx, fp[i]));
            return a;
        }
    }
}

NATIVE(fgetn) {
    SETUP;
    void* obj = nullptr;
    const TypeInfo* t = nullptr;
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!resolve_obj(I, ctx, argv[0], argv[1], obj, t, e, exc, false)) return exc;
    int32_t fi = 0, k = 0;
    JS_ToInt32(ctx, &fi, argv[2]);
    JS_ToInt32(ctx, &k, argv[3]);
    const FieldInfo& f = t->fields[static_cast<size_t>(fi)];
    return float_to_js(ctx, static_cast<const float*>(f.ptr(obj))[k]);
}

NATIVE(fsetn) {
    SETUP;
    void* obj = nullptr;
    const TypeInfo* t = nullptr;
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!resolve_obj(I, ctx, argv[0], argv[1], obj, t, e, exc, true)) return exc;
    int32_t fi = 0, k = 0;
    JS_ToInt32(ctx, &fi, argv[2]);
    JS_ToInt32(ctx, &k, argv[3]);
    const FieldInfo& f = t->fields[static_cast<size_t>(fi)];
    if (f.readOnly) return throw_err(ctx, t->name + "." + f.name + " is read-only");
    double d = 0;
    if (!JS_IsNumber(argv[4])) {
        CStr s(ctx, argv[4]);
        return throw_err(ctx, std::format("{}.{} components must be numbers, got {}", t->name, f.name,
                                          s.str().empty() ? "an empty value" : "'" + s.str() + "'"));
    }
    JS_ToFloat64(ctx, &d, argv[4]);
    note_server_field(*I, e, t->name, f.name);
    static_cast<float*>(f.ptr(obj))[k] = static_cast<float>(d);
    return JS_UNDEFINED;
}

NATIVE(fset) {
    SETUP;
    void* obj = nullptr;
    const TypeInfo* t = nullptr;
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!resolve_obj(I, ctx, argv[0], argv[1], obj, t, e, exc, true)) return exc;
    int32_t fi = 0;
    JS_ToInt32(ctx, &fi, argv[2]);
    if (fi < 0 || fi >= static_cast<int32_t>(t->fields.size()))
        return throw_err(ctx, "internal error: bad field index");
    const FieldInfo& f = t->fields[static_cast<size_t>(fi)];
    std::string what = t->name + "." + f.name;
    if (f.readOnly) return throw_err(ctx, what + " is read-only");
    JSValueConst v = argc > 3 ? argv[3] : JS_UNDEFINED;
    auto wrong = [&](const char* expected) {
        CStr s(ctx, v);
        return throw_err(ctx, std::format("{} expects {}, got {}", what, expected,
                                          JS_IsUndefined(v) ? "undefined" : "'" + s.str() + "'"));
    };
    void* p = f.ptr(obj);
    note_server_field(*I, e, t->name, f.name);
    // EntityInfo.id must go through World::set_id (lookup tables).
    if (t->name == "EntityInfo" && !e.is_null()) {
        if (f.name == "id") {
            if (!JS_IsString(v)) return wrong("a string");
            auto r = W.set_id(e, CStr(ctx, v).view());
            if (!r) return throw_err(ctx, r.error().to_string());
            return JS_UNDEFINED;
        }
        if (f.name == "active") {
            W.set_active(e, JS_ToBool(ctx, v) > 0);
            return JS_UNDEFINED;
        }
    }
    switch (f.kind) {
        case FieldKind::Bool: *static_cast<bool*>(p) = JS_ToBool(ctx, v) > 0; break;
        case FieldKind::Int: {
            if (!JS_IsNumber(v)) return wrong("an integer");
            double d = 0;
            JS_ToFloat64(ctx, &d, v);
            if (!std::isfinite(d)) return wrong("a finite integer");
            const auto n = std::llround(d);
            if (auto r = check_range(f, double(n)); !r) return throw_err(ctx, what + ": " + r.error().to_string());
            *static_cast<std::int32_t*>(p) = static_cast<std::int32_t>(n);
            break;
        }
        case FieldKind::Float: {
            if (!JS_IsNumber(v)) return wrong("a number");
            double d = 0;
            JS_ToFloat64(ctx, &d, v);
            if (auto r = check_range(f, d); !r) return throw_err(ctx, what + ": " + r.error().to_string());
            *static_cast<float*>(p) = static_cast<float>(d);
            break;
        }
        case FieldKind::String:
        case FieldKind::Asset: {
            if (!JS_IsString(v)) return wrong("a string");
            *static_cast<std::string*>(p) = CStr(ctx, v).str();
            break;
        }
        case FieldKind::Enum: {
            if (JS_IsNumber(v)) {
                int32_t n = 0;
                JS_ToInt32(ctx, &n, v);
                if (n < 0 || n >= static_cast<int32_t>(f.enumNames.size())) return wrong("one of the enum names");
                *static_cast<std::int32_t*>(p) = n;
                break;
            }
            if (!JS_IsString(v)) return wrong("a string");
            std::string s = to_lower(CStr(ctx, v).view());
            int found = -1;
            for (size_t i = 0; i < f.enumNames.size(); ++i)
                if (to_lower(f.enumNames[i]) == s) found = static_cast<int>(i);
            if (found < 0) {
                std::string tail = did_you_mean(CStr(ctx, v).view(), f.enumNames);
                for (const auto& [hintName, hint] : f.enumHints)
                    if (to_lower(hintName) == s) tail = hint;
                return throw_err(ctx, "invalid value '" + CStr(ctx, v).str() + "' for " + what + ". " + tail);
            }
            *static_cast<std::int32_t*>(p) = found;
            break;
        }
        case FieldKind::Entity: {
            if (JS_IsNull(v) || JS_IsUndefined(v)) {
                *static_cast<Entity*>(p) = kNullEntity;
                break;
            }
            if (JS_IsString(v)) {
                std::string id = CStr(ctx, v).str();
                if (id.empty()) {
                    *static_cast<Entity*>(p) = kNullEntity;
                    break;
                }  // "" = no entity (the world, for a joint)
                Entity target = W.find_by_id(id);
                if (target.is_null()) return throw_err(ctx, what + ": no entity with id '" + id + "'");
                *static_cast<Entity*>(p) = target;
                break;
            }
            Entity target = ent_from(ctx, v);
            if (!W.alive(target)) return throw_err(ctx, what + ": that entity was destroyed");
            *static_cast<Entity*>(p) = target;
            break;
        }
        case FieldKind::Json: {
            *static_cast<Json*>(p) = I->to_json(v);
            break;
        }
        case FieldKind::ArrayI32: return array_from_js(ctx, f, what, *static_cast<ArrayI32*>(p), v);
        case FieldKind::ArrayF32: return array_from_js(ctx, f, what, *static_cast<ArrayF32*>(p), v);
        case FieldKind::ArrayU8: return array_from_js(ctx, f, what, *static_cast<ArrayU8*>(p), v);
        default: {
            int n = float_count(f.kind);
            if (!JS_IsObject(v))
                return wrong(n == 2   ? "{x, y} or [x, y]"
                             : n == 3 ? "{x, y, z} or [x, y, z]"
                                      : "an array or object of numbers");
            // Read the numbers first: a getter on `v` runs JS, which may read entity.worldPosition (filling the hierarchy cache
            // after resolve_obj dropped it) or remove the component. The field is looked up again and written afterwards.
            float values[4] = {0, 0, 0, 0};
            bool given[4] = {false, false, false, false};
            for (int i = 0; i < n && i < 4; ++i) {
                JSValue x = JS_GetPropertyUint32(ctx, v, static_cast<uint32_t>(i));
                if (JS_IsException(x)) return x;  // a getter threw: its exception is the result, nothing was written
                if (JS_IsNumber(x)) {
                    double d = 0;
                    JS_ToFloat64(ctx, &d, x);
                    values[i] = static_cast<float>(d);
                    given[i] = true;
                }
                JS_FreeValue(ctx, x);
            }
            if (!resolve_obj(I, ctx, argv[0], argv[1], obj, t, e, exc, true)) return exc;
            float* fp = static_cast<float*>(f.ptr(obj));
            for (int i = 0; i < n && i < 4; ++i)
                if (given[i]) fp[i] = values[i];
            break;
        }
    }
    return JS_UNDEFINED;
}

// ---- world / events / rng -----------------------------------------------------------------------------------------
NATIVE(emit) {
    SETUP;
    GameEvent ev;
    ev.name = arg_str(ctx, argc, argv, 0);
    if (ev.name.empty()) return throw_err(ctx, "world.emit(name, data): name must be a non-empty string");
    ev.data = argc > 1 ? I->to_json(argv[1]) : Json(nullptr);
    ev.source = argc > 2 ? ent_from(ctx, argv[2]) : kNullEntity;
    W.events().game.push_back(std::move(ev));
    return JS_UNDEFINED;
}

NATIVE(scenePath) {
    SETUP;
    return JS_NewString(ctx, W.scene_path().c_str());
}

NATIVE(sceneGeneration) {
    SETUP;
    return JS_NewFloat64(ctx, static_cast<double>(W.scene_generation()));
}

NATIVE(requestScene) {
    SETUP;
    std::string path = arg_str(ctx, argc, argv, 0);
    const bool reload = path.empty();
    if (const std::string_view why = client_refusal(*I); !why.empty())
        return throw_err(ctx, std::string(reload ? "scene.reload: " : "scene.load: ") + std::string(why));
    if (reload) path = W.scene_path();
    if (!fs::exists(path)) {
        std::vector<std::string> scenes = fs::list("scenes", true, ".json");
        return throw_err(ctx, "scene '" + path + "' does not exist. " + did_you_mean(path, scenes));
    }
    if (argc > 1 && !JS_IsUndefined(argv[1]) && !JS_IsNull(argv[1])) {
        Json props = I->to_json(argv[1]);
        if (!props.is_object())
            return throw_err(
                ctx,
                "scene.load(path, props): props must be a plain object like { level: 3, difficulty: \"hard\" }, got " +
                    describe_json_value(props));
        I->host->request_scene_change_with_props(path, props);
    } else if (reload) {
        I->host->request_scene_reload(path);  // a reload keeps the props the scene was started with
    } else {
        I->host->request_scene_change(path);  // a load without props: the next scene has none
    }
    return JS_UNDEFINED;
}

NATIVE(sceneProps) {
    SETUP;
    return I->from_json(I->host->scene_props());
}

NATIVE(rngFloat) {
    SETUP;
    return JS_NewFloat64(ctx, W.rng().next_float());
}
NATIVE(rngRange) {
    SETUP;
    return float_to_js(ctx, W.rng().range(static_cast<float>(arg_num(ctx, argc, argv, 0, 0)),
                                          static_cast<float>(arg_num(ctx, argc, argv, 1, 1))));
}
NATIVE(rngInt) {
    SETUP;
    return JS_NewInt32(ctx, W.rng().range_int(static_cast<int>(arg_num(ctx, argc, argv, 0, 0)),
                                              static_cast<int>(arg_num(ctx, argc, argv, 1, 1))));
}
NATIVE(rngChance) {
    SETUP;
    return JS_NewBool(ctx, W.rng().chance(static_cast<float>(arg_num(ctx, argc, argv, 0, 0.5))));
}
NATIVE(rngSeed) {
    SETUP;
    if (argc > 0 && !JS_IsUndefined(argv[0])) {
        W.rng().reseed(static_cast<std::uint64_t>(arg_num(ctx, argc, argv, 0, 1)));
    }
    return JS_UNDEFINED;
}

// ---- input --------------------------------------------------------------------------------------------------------
bool check_action(Impl* I, JSContext* ctx, const std::string& a, JSValue& exc) {
    Input& in = I->host->input();
    if (in.has_action(a)) return true;
    auto names = in.action_names();
    exc = throw_err(
        ctx, "unknown input action '" + a + "'. " +
                 (names.empty() ? std::string("No actions are defined; add them to factoria.json under input.actions.")
                                : did_you_mean(a, names)));
    return false;
}

NATIVE(inAction) {
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    std::string a = arg_str(ctx, argc, argv, 1);
    JSValue exc = JS_UNDEFINED;
    if (!check_action(I, ctx, a, exc)) return exc;
    Input& in = read_input(*I);
    return JS_NewBool(ctx, kind == 0 ? in.action_down(a) : kind == 1 ? in.action_pressed(a) : in.action_released(a));
}

NATIVE(inConsume) {  // (action): the press of the action is handled; later readers this frame see it as not pressed
    SETUP;
    std::string a = arg_str(ctx, argc, argv, 0);
    JSValue exc = JS_UNDEFINED;
    if (!check_action(I, ctx, a, exc)) return exc;
    read_input(*I).consume_action(a);
    return JS_UNDEFINED;
}

NATIVE(inAxis) {
    SETUP;
    std::string n = arg_str(ctx, argc, argv, 0), p = arg_str(ctx, argc, argv, 1);
    JSValue exc = JS_UNDEFINED;
    if (!check_action(I, ctx, n, exc) || !check_action(I, ctx, p, exc)) return exc;
    return float_to_js(ctx, read_input(*I).axis(n, p));
}

NATIVE(inVector) {
    SETUP;
    std::string a[4] = {arg_str(ctx, argc, argv, 0), arg_str(ctx, argc, argv, 1), arg_str(ctx, argc, argv, 2),
                        arg_str(ctx, argc, argv, 3)};
    JSValue exc = JS_UNDEFINED;
    for (auto& s : a)
        if (!check_action(I, ctx, s, exc)) return exc;
    Vec2 v = read_input(*I).vector(a[0], a[1], a[2], a[3]);
    return array_of(ctx, {v.x, v.y});
}

Key parse_key(Impl*, JSContext* ctx, const std::string& name, JSValue& exc, bool& ok) {
    Key k = key_from_name(name);
    if (k == Key::Unknown)  // "Ctrl", "Shift", "Alt", "Super": a test presses the left key
        if (std::uint8_t bit = modifier_from_name(name)) k = modifier_key(bit);
    ok = k != Key::Unknown;
    if (!ok) {
        std::vector<std::string> names;
        for (int i = 1; i < static_cast<int>(Key::Count); ++i) names.push_back(key_name(static_cast<Key>(i)));
        for (const char* m : {"Ctrl", "Shift", "Alt", "Super"}) names.emplace_back(m);
        exc = throw_err(ctx, "unknown key '" + name + "'. " + did_you_mean(name, names, 20));
    }
    return k;
}

NATIVE(inKey) {
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    JSValue exc = JS_UNDEFINED;
    bool ok = false;
    Input& in = read_input(*I);
    if (key_from_name(arg_str(ctx, argc, argv, 1)) ==
        Key::Unknown)  // "Ctrl", "Shift", "Alt", "Super": either side's key
        if (std::uint8_t bit = modifier_from_name(arg_str(ctx, argc, argv, 1)))
            return JS_NewBool(ctx, kind == 0   ? in.modifier_down(bit)
                                   : kind == 1 ? in.modifier_pressed(bit)
                                               : in.modifier_released(bit));
    Key k = parse_key(I, ctx, arg_str(ctx, argc, argv, 1), exc, ok);
    if (!ok) return exc;
    return JS_NewBool(ctx, kind == 0 ? in.key_down(k) : kind == 1 ? in.key_pressed(k) : in.key_released(k));
}

MouseButton parse_button(const std::string& s, bool& ok) {
    std::string l = to_lower(s);
    ok = true;
    if (l == "left" || l.empty()) return MouseButton::Left;
    if (l == "right") return MouseButton::Right;
    if (l == "middle") return MouseButton::Middle;
    ok = false;
    return MouseButton::Left;
}

NATIVE(inMouse) {
    SETUP;
    Input& in = read_input(*I);
    JSValue o = JS_NewObject(ctx);
    Vec2 p = in.mouse_position(), d = in.mouse_delta();
    JS_SetPropertyStr(ctx, o, "position", array_of(ctx, {p.x, p.y}));
    JS_SetPropertyStr(ctx, o, "delta", array_of(ctx, {d.x, d.y}));
    JS_SetPropertyStr(ctx, o, "wheel", float_to_js(ctx, in.mouse_wheel()));
    return o;
}

NATIVE(inMouseButton) {
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    bool ok = false;
    MouseButton b = parse_button(arg_str(ctx, argc, argv, 1), ok);
    if (!ok)
        return throw_err(ctx, "unknown mouse button '" + arg_str(ctx, argc, argv, 1) +
                                  "'; use \"left\", \"right\" or \"middle\"");
    Input& in = read_input(*I);
    return JS_NewBool(ctx, kind == 0 ? in.mouse_down(b) : kind == 1 ? in.mouse_pressed(b) : in.mouse_released(b));
}

NATIVE(inTouches) {
    SETUP;
    JSValue a = JS_NewArray(ctx);
    uint32_t i = 0;
    for (const Touch& t : read_input(*I).touches_in_view()) {
        JSValue o = JS_NewObject(ctx);
        JS_SetPropertyStr(ctx, o, "id", JS_NewFloat64(ctx, static_cast<double>(t.id)));
        JS_SetPropertyStr(ctx, o, "position", array_of(ctx, {t.position.x, t.position.y}));
        JS_SetPropertyStr(ctx, o, "pressed", JS_NewBool(ctx, read_input(*I).touch_pressed(t)));
        JS_SetPropertyUint32(ctx, a, i++, o);
    }
    return a;
}

NATIVE(inValue) {
    SETUP;
    std::string a = arg_str(ctx, argc, argv, 0);
    JSValue exc = JS_UNDEFINED;
    if (!check_action(I, ctx, a, exc)) return exc;
    return float_to_js(ctx, read_input(*I).action_value(a));
}

// A gamepad index argument (0..3). Returns false with the error thrown in `exc`.
bool pad_index(JSContext* ctx, int argc, JSValueConst* argv, int at, int& out, JSValue& exc) {
    double d = arg_num(ctx, argc, argv, at, 0);
    if (!(d >= 0 && d < kMaxGamepads) || d != std::floor(d)) {
        exc = throw_err(ctx, "gamepad index must be an integer from 0 to " + std::to_string(kMaxGamepads - 1) +
                                 ", got " + arg_str(ctx, argc, argv, at));
        return false;
    }
    out = static_cast<int>(d);
    return true;
}

bool pad_button(JSContext* ctx, const std::string& name, GamepadButton& out, JSValue& exc) {
    if (gamepad_button_from_name(name, out)) return true;
    exc = throw_err(ctx, "unknown gamepad button '" + name + "'. " + did_you_mean(name, gamepad_button_names()));
    return false;
}

bool pad_axis_name(JSContext* ctx, const std::string& name, GamepadAxis& out, JSValue& exc) {
    if (gamepad_axis_from_name(name, out)) return true;
    exc = throw_err(ctx, "unknown gamepad axis '" + name + "'. " + did_you_mean(name, gamepad_axis_names()));
    return false;
}

NATIVE(inPad) {  // (kind 0 connected|1 down|2 pressed|3 released|4 axis (deadzone applied)|5 raw axis, index, name)
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    int i = 0;
    JSValue exc = JS_UNDEFINED;
    if (!pad_index(ctx, argc, argv, 1, i, exc)) return exc;
    Input& in = read_input(*I);  // a raw pad is not sent: another player's reads as none
    if (kind == 0) return JS_NewBool(ctx, in.gamepad_connected(i));
    std::string name = arg_str(ctx, argc, argv, 2);
    if (kind >= 4) {
        GamepadAxis a{};
        if (!pad_axis_name(ctx, name, a, exc)) return exc;
        return float_to_js(ctx, kind == 4 ? in.gamepad_axis(i, a) : in.gamepad_raw_axis(i, a));
    }
    GamepadButton b{};
    if (!pad_button(ctx, name, b, exc)) return exc;
    return JS_NewBool(ctx, kind == 1   ? in.gamepad_down(i, b)
                           : kind == 2 ? in.gamepad_pressed(i, b)
                                       : in.gamepad_released(i, b));
}

NATIVE(inDeadzone) {  // (value?) sets when given; returns the current deadzone
    SETUP;
    Input& in = I->host->input();
    if (argc > 0 && !JS_IsUndefined(argv[0])) {
        double d = arg_num(ctx, argc, argv, 0);
        if (!(d >= 0 && d < 1))
            return throw_err(ctx, "input.deadzone must be a number from 0 up to (not including) 1, got " +
                                      arg_str(ctx, argc, argv, 0));
        in.set_gamepad_deadzone(static_cast<float>(d));
    }
    return float_to_js(ctx, in.gamepad_deadzone());
}

// test injection
NATIVE(inSetAction) {
    SETUP;
    std::string a = arg_str(ctx, argc, argv, 0);
    JSValue exc = JS_UNDEFINED;
    if (!check_action(I, ctx, a, exc)) return exc;
    I->host->input().set_action_override(a, arg_bool(ctx, argc, argv, 1, true));
    return JS_UNDEFINED;
}
NATIVE(inClearOverrides) {
    SETUP;
    I->host->input().clear_action_overrides();
    return JS_UNDEFINED;
}
NATIVE(inKeyEvent) {
    SETUP;
    JSValue exc = JS_UNDEFINED;
    bool ok = false;
    Key k = parse_key(I, ctx, arg_str(ctx, argc, argv, 0), exc, ok);
    if (!ok) return exc;
    I->host->input().on_key(k, arg_bool(ctx, argc, argv, 1, true));
    return JS_UNDEFINED;
}
NATIVE(inMouseMove) {
    SETUP;
    I->host->input().on_mouse_move(
        {static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))});
    return JS_UNDEFINED;
}
NATIVE(inMouseEvent) {
    SETUP;
    bool ok = false;
    MouseButton b = parse_button(arg_str(ctx, argc, argv, 0), ok);
    if (!ok)
        return throw_err(ctx, "unknown mouse button '" + arg_str(ctx, argc, argv, 0) +
                                  "'; use \"left\", \"right\" or \"middle\"");
    I->host->input().on_mouse_button(b, arg_bool(ctx, argc, argv, 1, true));
    return JS_UNDEFINED;
}
NATIVE(inWheel) {
    SETUP;
    I->host->input().on_mouse_wheel(static_cast<float>(arg_num(ctx, argc, argv, 0)));
    return JS_UNDEFINED;
}

// ---- input settings: rebinding, last input, button names, text, cursor, keyboard ------------------------------------
NATIVE(inText) {
    SETUP;
    return JS_NewString(ctx, read_input(*I).text_utf8().c_str());
}

NATIVE(inComposition) {  // (kind 0 composing: boolean | 1 composition text: string)
    SETUP;
    const Input& in = I->host->input();
    if (arg_num(ctx, argc, argv, 0) == 0) return JS_NewBool(ctx, in.composing());
    std::string utf8;
    for (char32_t c : in.composition_text()) utf8_append(utf8, c);
    return JS_NewString(ctx, utf8.c_str());
}

NATIVE(inActions) {
    SETUP;
    return I->from_json(Json(I->host->input().action_names()));
}

NATIVE(inBindings) {
    SETUP;
    std::string a = arg_str(ctx, argc, argv, 0);
    JSValue exc = JS_UNDEFINED;
    if (!check_action(I, ctx, a, exc)) return exc;
    return I->from_json(Json(I->host->input().bindings(a)));
}

NATIVE(inRebind) {  // (action, bindings[])
    SETUP;
    std::string a = arg_str(ctx, argc, argv, 0);
    JSValue exc = JS_UNDEFINED;
    if (!check_action(I, ctx, a, exc)) return exc;
    Json list = argc > 1 ? I->to_json(argv[1]) : Json(nullptr);
    std::vector<std::string> names;
    bool ok = list.is_array();
    if (ok)
        for (const Json& item : list) {
            if (item.is_string())
                names.push_back(item.get<std::string>());
            else
                ok = false;
        }
    if (!ok)
        return throw_err(ctx, "input.rebind(action, bindings) expects an array of binding names, e.g. "
                              "input.rebind(\"" +
                                  a + "\", [\"Space\", \"GamepadA\"]); got " +
                                  (list.is_null() ? "nothing" : describe_json_value(list)));
    std::vector<std::string> problems = I->host->input().rebind(a, names);
    if (!problems.empty()) return throw_err(ctx, join(problems, "\n"));
    return JS_UNDEFINED;
}

NATIVE(inResetBindings) {  // (action?)
    SETUP;
    std::string a = argc > 0 && !JS_IsUndefined(argv[0]) ? arg_str(ctx, argc, argv, 0) : "";
    JSValue exc = JS_UNDEFINED;
    if (!a.empty() && !check_action(I, ctx, a, exc)) return exc;
    I->host->input().reset_bindings(a);
    return JS_UNDEFINED;
}

// ---- players: input.player(i) (M29.15) ------------------------------------------------------------------------------
// The player number of argument `i`: an integer 0..kMaxPlayers-1, else a teaching error in `exc`.
bool check_player(JSContext* ctx, int argc, JSValueConst* argv, int i, int& player, JSValue& exc) {
    double d = arg_num(ctx, argc, argv, i);
    if (!(d >= 0 && d < kMaxPlayers) || d != std::floor(d)) {
        exc = throw_err(ctx, "input.player(index): index must be a whole number from 0 to " +
                                 std::to_string(kMaxPlayers - 1) + " (a player; the first is 0), got " +
                                 arg_str(ctx, argc, argv, i));
        return false;
    }
    player = static_cast<int>(d);
    return true;
}

bool check_player_action(Impl* I, JSContext* ctx, const std::string& a, JSValue& exc) {
    Input& in = I->host->input();
    if (in.has_player_action(a)) return true;
    auto names = in.action_names();
    exc = throw_err(
        ctx, "unknown input action '" + a + "'. " +
                 (names.empty() ? std::string("No actions are defined; add them to factoria.json under input.actions.")
                                : did_you_mean(a, names)));
    return false;
}

NATIVE(inPlayerRead) {  // (kind, player, action...) kind: 0 down, 1 pressed, 2 released, 3 value, 4 axis, 5 vector
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    int player = 0;
    JSValue exc = JS_UNDEFINED;
    if (!check_player(ctx, argc, argv, 1, player, exc)) return exc;
    std::string a[4] = {arg_str(ctx, argc, argv, 2), arg_str(ctx, argc, argv, 3), arg_str(ctx, argc, argv, 4),
                        arg_str(ctx, argc, argv, 5)};
    const int count = kind == 5 ? 4 : kind == 4 ? 2 : 1;
    for (int i = 0; i < count; ++i)
        if (!check_player_action(I, ctx, a[i], exc)) return exc;
    Input& in = read_input(*I);
    switch (kind) {
        case 0: return JS_NewBool(ctx, in.player_action_down(player, a[0]));
        case 1: return JS_NewBool(ctx, in.player_action_pressed(player, a[0]));
        case 2: return JS_NewBool(ctx, in.player_action_released(player, a[0]));
        case 3: return float_to_js(ctx, in.player_action_value(player, a[0]));
        case 4: return float_to_js(ctx, in.player_axis(player, a[0], a[1]));
        default: {
            Vec2 v = in.player_vector(player, a[0], a[1], a[2], a[3]);
            return array_of(ctx, {v.x, v.y});
        }
    }
}

NATIVE(inPlayerDevice) {  // (player, spec?) with a spec: assigns; without: { pad, padId, keys, slot }
    SETUP;
    int player = 0;
    JSValue exc = JS_UNDEFINED;
    if (!check_player(ctx, argc, argv, 0, player, exc)) return exc;
    Input& in = I->host->input();
    if (argc < 2 || JS_IsUndefined(argv[1])) {
        const PlayerDevice& d = in.player_device(player);
        Json out = {{"pad", d.pad}, {"padId", d.padId}, {"keys", d.keys}, {"slot", in.player_pad(player)}};
        return I->from_json(out);
    }
    Json spec = I->to_json(argv[1]);
    PlayerDevice device;
    std::vector<std::string> problems;
    const std::string who = "input.player(" + std::to_string(player) + ").use";
    if (spec.is_null()) {
        // no device
    } else if (!spec.is_object()) {
        problems.push_back(who +
                           "(device) expects an object like {pad: 0, keys: \"left\"} or {padId: gamepad.id}, or null "
                           "for no device; got " +
                           describe_json_value(spec));
    } else {
        const std::vector<std::string> fields = {"pad", "padId", "keys"};
        for (auto it = spec.begin(); it != spec.end(); ++it) {
            if (it.key() == "pad") {
                if (it.value().is_number_integer())
                    device.pad = it.value().get<int>();
                else if (!it.value().is_null())
                    problems.push_back(who + ": pad must be a gamepad slot (a whole number from 0 to " +
                                       std::to_string(kMaxGamepads - 1) + "), got " + describe_json_value(it.value()));
            } else if (it.key() == "padId") {
                if (it.value().is_string())
                    device.padId = it.value().get<std::string>();
                else if (!it.value().is_null())
                    problems.push_back(who + ": padId must be the id string of a pad (input.gamepad(i).id), got " +
                                       describe_json_value(it.value()));
            } else if (it.key() == "keys") {
                if (it.value().is_string())
                    device.keys = it.value().get<std::string>();
                else if (!it.value().is_null())
                    problems.push_back(who + ": keys must be the name of a key scheme (input.keySchemes()), got " +
                                       describe_json_value(it.value()));
            } else {
                problems.push_back(who + ": unknown field '" + it.key() + "'. " + did_you_mean(it.key(), fields));
            }
        }
    }
    if (problems.empty()) problems = in.use_player_device(player, device);
    if (!problems.empty()) return throw_err(ctx, join(problems, "\n"));
    return JS_UNDEFINED;
}

NATIVE(inPlayerBindings) {  // (player, action, family?)
    SETUP;
    int player = 0;
    JSValue exc = JS_UNDEFINED;
    if (!check_player(ctx, argc, argv, 0, player, exc)) return exc;
    std::string a = arg_str(ctx, argc, argv, 1);
    if (!check_player_action(I, ctx, a, exc)) return exc;
    std::string family = argc > 2 && JS_IsString(argv[2]) ? arg_str(ctx, argc, argv, 2) : "";
    if (!family.empty() && family != "keys" && family != "pad")
        return throw_err(
            ctx, "input.player(i).bindings(action, family): family must be \"keys\" or \"pad\" (or left out), got '" +
                     family + "'");
    return I->from_json(Json(I->host->input().player_bindings(player, a, family)));
}

NATIVE(inPlayerRebind) {  // (player, action, bindings[], family?)
    SETUP;
    int player = 0;
    JSValue exc = JS_UNDEFINED;
    if (!check_player(ctx, argc, argv, 0, player, exc)) return exc;
    std::string a = arg_str(ctx, argc, argv, 1);
    if (!check_player_action(I, ctx, a, exc)) return exc;
    Json list = argc > 2 ? I->to_json(argv[2]) : Json(nullptr);
    std::vector<std::string> names;
    bool ok = list.is_array();
    if (ok)
        for (const Json& item : list) {
            if (item.is_string())
                names.push_back(item.get<std::string>());
            else
                ok = false;
        }
    if (!ok)
        return throw_err(ctx, "input.player(i).rebind(action, bindings) expects an array of binding names, e.g. "
                              "input.player(1).rebind(\"" +
                                  a + "\", [\"Space\"]); got " +
                                  (list.is_null() ? "nothing" : describe_json_value(list)));
    std::string family = argc > 3 && JS_IsString(argv[3]) ? arg_str(ctx, argc, argv, 3) : "";
    std::vector<std::string> problems = I->host->input().player_rebind(player, a, names, family);
    if (!problems.empty()) return throw_err(ctx, join(problems, "\n"));
    return JS_UNDEFINED;
}

NATIVE(inPlayerReset) {  // (player, action?)
    SETUP;
    int player = 0;
    JSValue exc = JS_UNDEFINED;
    if (!check_player(ctx, argc, argv, 0, player, exc)) return exc;
    std::string a = argc > 1 && !JS_IsUndefined(argv[1]) ? arg_str(ctx, argc, argv, 1) : "";
    if (!a.empty() && !check_player_action(I, ctx, a, exc)) return exc;
    I->host->input().player_reset(player, a);
    return JS_UNDEFINED;
}

NATIVE(inPlayerLastPressed) {
    SETUP;
    int player = 0;
    JSValue exc = JS_UNDEFINED;
    if (!check_player(ctx, argc, argv, 0, player, exc)) return exc;
    std::string s = I->host->input().player_last_pressed(player);
    return s.empty() ? JS_NULL : JS_NewString(ctx, s.c_str());
}

NATIVE(
    inPlayerData) {  // (player, data?) without data: what the player rebound; with data: imports it, returns the problems
    SETUP;
    int player = 0;
    JSValue exc = JS_UNDEFINED;
    if (!check_player(ctx, argc, argv, 0, player, exc)) return exc;
    Input& in = I->host->input();
    if (argc < 2 || JS_IsUndefined(argv[1])) return I->from_json(in.player_export(player));
    return I->from_json(Json(in.player_import(player, I->to_json(argv[1]))));
}

NATIVE(inKeySchemes) {  // () -> names; (name) -> the keys of that scheme
    SETUP;
    Input& in = I->host->input();
    if (argc < 1 || JS_IsUndefined(argv[0])) return I->from_json(Json(in.key_scheme_names()));
    std::string name = arg_str(ctx, argc, argv, 0);
    auto names = in.key_scheme_names();
    if (std::find(names.begin(), names.end(), name) == names.end())
        return throw_err(ctx, "input.keySchemeKeys: unknown key scheme '" + name + "'. " + did_you_mean(name, names));
    return I->from_json(Json(in.key_scheme_keys(name)));
}

NATIVE(inLastPressed) {
    SETUP;
    std::string s = I->host->input().last_pressed();
    return s.empty() ? JS_NULL : JS_NewString(ctx, s.c_str());
}

NATIVE(inLastDevice) {
    SETUP;
    return JS_NewString(ctx, input_device_name(I->host->input().last_device()));
}

NATIVE(inPadType) {  // (index)
    SETUP;
    int i = 0;
    JSValue exc = JS_UNDEFINED;
    if (!pad_index(ctx, argc, argv, 0, i, exc)) return exc;
    return JS_NewString(ctx, gamepad_type_name(I->host->input().gamepad_type(i)));
}

NATIVE(inPadInfo) {  // (index): { id, name } of the pad in that slot (the last one it had when it is unplugged)
    SETUP;
    int i = 0;
    JSValue exc = JS_UNDEFINED;
    if (!pad_index(ctx, argc, argv, 0, i, exc)) return exc;
    const GamepadInfo& info = I->host->input().gamepad_info(i);
    return I->from_json(Json::object({{"id", info.id}, {"name", info.name}}));
}

NATIVE(inButtonName) {  // (bindingOrAction, pad)
    SETUP;
    std::string n = arg_str(ctx, argc, argv, 0);
    int pad = 0;
    JSValue exc = JS_UNDEFINED;
    if (!pad_index(ctx, argc, argv, 1, pad, exc)) return exc;
    Input& in = I->host->input();
    if (!in.has_action(n) && !Input::is_binding_name(n)) {
        std::vector<std::string> names = in.action_names();
        for (const std::string& b : Input::binding_names()) names.push_back(b);
        return throw_err(ctx, "input.buttonName: unknown action or binding '" + n + "'. " + did_you_mean(n, names));
    }
    return JS_NewString(ctx, in.button_name(n, pad).c_str());
}

NATIVE(inVibrate) {  // (seconds)
    SETUP;
    I->host->input().vibrate(static_cast<float>(arg_num(ctx, argc, argv, 0)));
    return JS_UNDEFINED;
}

NATIVE(playableEnd) {  // (won)
    SETUP;
    I->host->input().request_playable_end(JS_ToBool(ctx, argv[0]) != 0);
    return JS_UNDEFINED;
}

NATIVE(playableInstall) {
    SETUP;
    I->host->input().request_playable_install();
    return JS_UNDEFINED;
}

NATIVE(inRumble) {  // (pad, low, high, seconds)
    SETUP;
    auto r = make_rumble_request("input.rumble", arg_num(ctx, argc, argv, 0, -1), arg_num(ctx, argc, argv, 1, 0),
                                 arg_num(ctx, argc, argv, 2, 0), arg_num(ctx, argc, argv, 3, 0));
    if (!r.ok()) return throw_err(ctx, r.error().message + " " + r.error().hint);
    I->host->input().rumble(*r);
    return JS_UNDEFINED;
}

NATIVE(inStopRumble) {  // (pad | undefined = every pad); a pad outside 0..3, -1 included, throws
    SETUP;
    if (argc < 1 || JS_IsUndefined(argv[0])) {
        I->host->input().stop_rumble(-1);
    } else {
        int i = 0;
        JSValue exc = JS_UNDEFINED;
        if (!pad_index(ctx, argc, argv, 0, i, exc)) return exc;
        I->host->input().stop_rumble(i);
    }
    return JS_UNDEFINED;
}

NATIVE(inHaptic) {  // (hand 0|1, amplitude, seconds, frequency)
    SETUP;
    auto r = make_haptic_request("input.rumble", arg_num(ctx, argc, argv, 0, -1), arg_num(ctx, argc, argv, 1, 0),
                                 arg_num(ctx, argc, argv, 2, 0), arg_num(ctx, argc, argv, 3, 0));
    if (!r.ok()) return throw_err(ctx, r.error().message + " " + r.error().hint);
    I->host->input().haptic(*r);
    return JS_UNDEFINED;
}

NATIVE(inStopHaptics) {  // (hand 0|1, -1 both)
    SETUP;
    const double hand = arg_num(ctx, argc, argv, 0, -1);
    I->host->input().stop_haptics(hand == 0 ? 0 : hand == 1 ? 1 : -1);
    return JS_UNDEFINED;
}

NATIVE(testHaptics) {  // every controller vibration asked for since the test started
    SETUP;
    Json out = Json::array();
    for (const HapticRequest& r : I->host->input().haptic_requests())
        out.push_back(Json::object({{"hand", r.hand == 0 ? "left" : "right"},
                                    {"amplitude", std::round(r.amplitude * 1e4) / 1e4},
                                    {"seconds", std::round(r.seconds * 1e6) / 1e6},
                                    {"frequency", std::round(r.frequency * 1e3) / 1e3}}));
    return I->from_json(out);
}

NATIVE(inPadCanRumble) {  // (index)
    SETUP;
    int i = 0;
    JSValue exc = JS_UNDEFINED;
    if (!pad_index(ctx, argc, argv, 0, i, exc)) return exc;
    return JS_NewBool(ctx, I->host->input().gamepad_can_rumble(i));
}

// ---------------- game.xr: what the step knows of the headset (the input's, so a replay says the same), in the world

namespace {

struct XrSpaceOfWorld {
    Mat4 place = Mat4::identity();  // from the tracking space to the world
    Quat turn;
};

XrSpaceOfWorld xr_space(const World& world, const xr::Tracking& tracking) {
    XrSpaceOfWorld out;
    const Entity origin = xr_active_origin(world);
    if (origin == kNullEntity) return out;
    out.place = xr_tracking_to_world(world, origin, tracking.floorOrigin);
    for (Entity e = origin; e != kNullEntity; e = world.parent(e))
        if (const Transform* t = world.get<Transform>(e)) out.turn = Quat::from_euler_deg(t->rotation) * out.turn;
    return out;
}

Json xr_vec(const Vec3& v) {
    const auto n = [](float x) { return std::round(static_cast<double>(x) * 1e5) / 1e5; };
    return Json::object({{"x", n(v.x)}, {"y", n(v.y)}, {"z", n(v.z)}});
}

// A pose in the world, null while the headset does not know where it is.
Json xr_pose_json(const XrSpaceOfWorld& space, const xr::Pose& pose, const Vec3& velocity = {},
                  const Vec3& angular = {}) {
    if (!pose.positionValid || !pose.orientationValid) return Json();
    const Quat q = normalize(space.turn * pose.orientation);
    return Json::object({{"position", xr_vec(space.place.transform_point(pose.position))},
                         {"rotation", xr_vec(q.to_euler_deg())},
                         {"forward", xr_vec(q.rotate(Vec3{0, 0, -1}))},
                         {"tracked", pose.tracked},
                         {"velocity", xr_vec(space.place.transform_dir(velocity))},
                         {"angularVelocity", xr_vec(space.turn.rotate(angular) * (180.0f / 3.14159265358979f))}});
}

}  // namespace

NATIVE(xrState) {
    SETUP;
    const std::string_view state = xr::to_string(I->host->input().xr_tracking().state);
    return JS_NewStringLen(ctx, state.data(), state.size());
}

NATIVE(xrWantRoom) {  // the game listens for the room: the headset is asked for it
    SETUP;
    I->host->input().want_room();
    return JS_UNDEFINED;
}

NATIVE(xrRoom) {  // the pieces of the player's room as this step knows them, or null
    SETUP;
    I->host->input().want_room();
    const real_room::RoomPtr& room = I->host->input().xr_room();
    if (!room) return JS_NULL;
    const XrSpaceOfWorld space = xr_space(W, I->host->input().xr_tracking());
    std::map<std::string, std::string> entities;  // piece id -> entity id
    for (Entity e : std::as_const(W).entities_with<RealPiece>())
        if (std::as_const(W).info(e).streamedProxy && !W.pending_destroy(e))
            entities.emplace(std::as_const(W).get<RealPiece>(e)->piece, W.id_of(e));
    Json pieces = Json::array();
    for (const real_room::PiecePtr& p : room->pieces) {
        const Quat q = normalize(space.turn * p->orientation);
        const auto it = entities.find(p->id);
        pieces.push_back({{"id", p->id},
                          {"label", std::string(real_room::to_string(p->label))},
                          {"position", xr_vec(space.place.transform_point(p->position))},
                          {"rotation", xr_vec(q.to_euler_deg())},
                          {"size", xr_vec(real_room::extents(*p))},
                          {"entity", it != entities.end() ? Json(it->second) : Json()}});
    }
    return I->from_json(pieces);
}

NATIVE(xrAnchors) {  // the game's anchors as this step knows them, in the world
    SETUP;
    const anchors::SetPtr& set = I->host->input().xr_anchors();
    Json out = Json::array();
    if (!set) return I->from_json(out);
    const XrSpaceOfWorld space = xr_space(W, I->host->input().xr_tracking());
    for (const anchors::Anchor& a : set->anchors) {
        Json entity;
        for (Entity e : std::as_const(W).entities_with<RealAnchor>())
            if (!W.pending_destroy(e) && std::as_const(W).get<RealAnchor>(e)->anchor == a.name) {
                entity = W.id_of(e);
                break;
            }
        out.push_back({{"name", a.name},
                       {"state", std::string(anchors::to_string(a.state))},
                       {"position", xr_vec(space.place.transform_point(a.position))},
                       {"rotation", xr_vec(normalize(space.turn * a.orientation).to_euler_deg())},
                       {"saved", !a.saved.empty()},
                       {"error", a.error.empty() ? Json() : Json(a.error)},
                       {"entity", entity}});
    }
    return I->from_json(out);
}

// (kind 0 create, 1 load, 2 save, 3 remove; name; position x, y, z; rotation x, y, z; saved id): false with no headset.
NATIVE(xrAnchorRequest) {
    SETUP;
    const xr::Tracking& t = I->host->input().xr_tracking();
    if (t.state == xr::SessionState::Off || t.state == xr::SessionState::Lost || t.state == xr::SessionState::Error)
        return JS_FALSE;
    anchors::Request r;
    const int kind = static_cast<int>(std::clamp(arg_num(ctx, argc, argv, 0, 0), 0.0, 3.0));
    r.kind = static_cast<anchors::Request::Kind>(kind);
    r.name = arg_str(ctx, argc, argv, 1);
    if (r.kind == anchors::Request::Kind::Create) {
        const auto n = [&](int i) { return static_cast<float>(std::clamp(arg_num(ctx, argc, argv, i, 0), -1e6, 1e6)); };
        const XrSpaceOfWorld space = xr_space(W, t);
        r.position = space.place.inverse().transform_point(Vec3{n(2), n(3), n(4)});
        r.orientation = normalize(space.turn.conjugate() * Quat::from_euler_deg({n(5), n(6), n(7)}));
    }
    if (r.kind != anchors::Request::Kind::Create) r.id = arg_str(ctx, argc, argv, 8);
    I->host->input().anchor_request(std::move(r));
    return JS_TRUE;
}

NATIVE(xrPermission) {  // (xr::Need) where the player's permission stands, as this step knows it
    SETUP;
    const auto need = static_cast<std::size_t>(std::clamp(arg_num(ctx, argc, argv, 0, 0), 0.0, 1.0));
    return I->from_json(std::string(xr::to_string(I->host->input().xr_tracking().access[need])));
}

NATIVE(xrPose) {  // (0 head, 1 gaze)
    SETUP;
    const xr::Tracking& t = I->host->input().xr_tracking();
    if (t.state == xr::SessionState::Off) return JS_NULL;
    xr::Pose pose = arg_num(ctx, argc, argv, 0, 0) == 0 ? t.head : t.gaze;
    // A headset that only turns has its eyes at standing height, as its camera does.
    if (pose.orientationValid && !pose.positionValid) {
        const Entity origin = xr_active_origin(W);
        const XROrigin* o = origin != kNullEntity ? std::as_const(W).get<XROrigin>(origin) : nullptr;
        pose.position = {0, o && o->space != XrSpace::Local && t.floorOrigin ? o->heightWithoutFloor : 0.0f, 0};
        pose.positionValid = true;
    }
    return I->from_json(xr_pose_json(xr_space(W, t), pose));
}

NATIVE(xrHand) {  // (0 left, 1 right)
    SETUP;
    const xr::Tracking& t = I->host->input().xr_tracking();
    const xr::HandState& hand = t.hands[arg_num(ctx, argc, argv, 0, 0) == 0 ? 0 : 1];
    const XrSpaceOfWorld space = xr_space(W, t);
    const auto moving = [&](const xr::MovingPose& m) {
        return xr_pose_json(space, m.pose, m.velocityValid ? m.velocity : Vec3{},
                            m.angularValid ? m.angularVelocity : Vec3{});
    };
    const bool bare = hand.joints.active;
    xr::Pose palm = hand.grip.pose, poke = hand.aim.pose;
    if (bare) {
        const xr::Joint& joint = hand.joints.joints[0];
        palm = xr::Pose{joint.position, joint.orientation, true, true, true};
        poke = xr::hand_poke(hand.joints);
    }
    const auto amount = [](float v) { return std::round(static_cast<double>(v) * 1e4) / 1e4; };
    Json buttons = Json::array();
    for (int b = 0; b < static_cast<int>(xr::Button::Count); ++b)
        if (hand.controls.down(static_cast<xr::Button>(b)))
            buttons.push_back(std::string(xr::to_string(static_cast<xr::Button>(b))));
    const auto flat = [&](const Vec2& v) { return Json::object({{"x", amount(v.x)}, {"y", amount(v.y)}}); };
    return I->from_json(Json::object(
        {{"source", std::string(xr::to_string(hand.source))},
         {"grip", moving(hand.grip)},
         {"aim", moving(hand.aim)},
         {"palm", xr_pose_json(space, palm)},
         {"poke", xr_pose_json(space, poke)},
         {"trigger", amount(hand.controls.trigger)},
         {"gripValue", amount(hand.controls.grip)},
         {"stick", flat(hand.controls.stick)},
         {"pad", flat(hand.controls.pad)},
         {"buttons", buttons},
         {"pinch", Json::object({{"index", amount(bare ? xr::pinch_strength(hand.joints, 1) : hand.controls.trigger)},
                                 {"middle", amount(bare ? xr::pinch_strength(hand.joints, 2) : 0.0f)}})},
         {"grab", amount(bare ? xr::grab_strength(hand.joints) : hand.controls.grip)}}));
}

NATIVE(xrJoint) {  // (0 left, 1 right, joint)
    SETUP;
    const xr::Tracking& t = I->host->input().xr_tracking();
    const xr::HandState& hand = t.hands[arg_num(ctx, argc, argv, 0, 0) == 0 ? 0 : 1];
    const double index = arg_num(ctx, argc, argv, 1, -1);
    if (!hand.joints.active || !(index >= 0 && index < xr::kHandJoints)) return JS_NULL;
    const xr::Joint& joint = hand.joints.joints[static_cast<std::size_t>(index)];
    const XrSpaceOfWorld space = xr_space(W, t);
    const Quat q = normalize(space.turn * joint.orientation);
    return I->from_json(Json::object(
        {{"position", xr_vec(space.place.transform_point(joint.position))},
         {"rotation", xr_vec(q.to_euler_deg())},
         {"radius",
          std::round(static_cast<double>(joint.radius * length(space.place.transform_dir(Vec3{1, 0, 0}))) * 1e5) /
              1e5}}));
}

NATIVE(xrJointNames) {
    SETUP;
    Json names = Json::array();
    for (int i = 0; i < xr::kHandJoints; ++i) names.push_back(std::string(xr::hand_joint_name(i)));
    return I->from_json(names);
}

NATIVE(screenInsets) {  // [left, top, right, bottom] of the safe area, in design pixels
    SETUP;
    const EdgeInsets& e = W.safe_insets();
    return array_of(ctx, {e.left, e.top, e.right, e.bottom});
}

NATIVE(testSafeInsets) {  // (left, top, right, bottom): the device a test pretends to run on
    SETUP;
    W.set_safe_insets(
        EdgeInsets{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1)),
                   static_cast<float>(arg_num(ctx, argc, argv, 2)), static_cast<float>(arg_num(ctx, argc, argv, 3))});
    return JS_UNDEFINED;
}

Vec2 design_size(Impl* I);

NATIVE(testSafeProfile) {  // (name) -> "" or what is wrong
    SETUP;
    const std::string name = arg_str(ctx, argc, argv, 0);
    EdgeInsets e;
    if (!safe_area_profile(name, design_size(I), e))
        return JS_NewString(
            ctx, ("unknown profile '" + name + "'. " + did_you_mean(name, safe_area_profile_names())).c_str());
    W.set_safe_insets(e);
    return JS_NewString(ctx, "");
}

NATIVE(testQuit) {  // (reset?): whether a quit was requested in this test; true as argument clears it
    SETUP;
    const bool was = I->testQuitRequested;
    if (arg_bool(ctx, argc, argv, 0, false)) I->testQuitRequested = false;
    return JS_NewBool(ctx, was);
}

NATIVE(inTestRun) {  // whether `factoria test` (or a test run of the editor) is running the scripts
    SETUP;
    return JS_NewBool(ctx, I->inTestRun);
}

NATIVE(
    untrustedNow) {  // whether the code of an untrusted project's tool is running now: what a callback registered now must remember
    SETUP;
    return JS_NewBool(ctx, I->untrustedRunning > 0);
}

// (fn, thisValue, ...args): calls fn the way the tool that registered it would have: counted as untrusted code (the natives that
// reach the network, the platform's services or the clipboard refuse) and with {read, state} as the most a command can do. The
// timers, listeners, back handlers, WebSocket handlers and tween callbacks that a tool of an untrusted project registers run later
// in the game's frames; the prelude calls them through here.
NATIVE(callUntrusted) {
    SETUP;
    if (argc < 2 || !JS_IsFunction(ctx, argv[0]))
        return JS_ThrowTypeError(ctx, "callUntrusted(fn, thisValue, ...args)");
    Impl::UntrustedCodeScope untrusted(I->untrustedRunning, true);
    CommandCapabilityScope narrow(capability_sets::test_script(), untrusted_tool_hint());
    return JS_Call(ctx, argv[0], argv[1], argc - 2, argv + 2);
}

NATIVE(quitCancel) {  // event.cancel() of game.on("quit"): the window stays open
    SETUP;
    I->quitCancelled = true;
    return JS_UNDEFINED;
}

NATIVE(
    testCloseWindow) {  // the player clicks the close button: true when the window would close (and a quit is then requested)
    SETUP;
    const bool closes = I->owner->close_requested();
    if (closes) I->request_quit();
    return JS_NewBool(ctx, closes);
}

NATIVE(clipboardSupported) {
    SETUP;
    Clipboard* c = I->host->clipboard();
    return JS_NewBool(ctx, c && c->supported());
}

// What a script reaches through `I->host`: the system's, or a stand-in that touches nothing outside the process.
static bool clipboard_is_real(Impl* I) {
    Clipboard* c = I->host->clipboard();
    return c && c->supported() && dynamic_cast<MemoryClipboard*>(c) == nullptr;
}

NATIVE(clipboardGet) {
    SETUP;
    if (auto refused = I->untrusted_refusal("clipboard.read()", clipboard_is_real(I)))
        return throw_long(ctx, refused->first + " (hint: " + refused->second + ")");
    Clipboard* c = I->host->clipboard();
    const std::string text = c && c->supported() ? c->get() : std::string();
    return JS_NewStringLen(ctx, text.data(), text.size());
}

NATIVE(clipboardSet) {  // (text)
    SETUP;
    if (auto refused = I->untrusted_refusal("clipboard.write()", clipboard_is_real(I)))
        return throw_long(ctx, refused->first + " (hint: " + refused->second + ")");
    if (Clipboard* c = I->host->clipboard(); c && c->supported()) c->set(arg_str(ctx, argc, argv, 0));
    return JS_UNDEFINED;
}

NATIVE(clipboardReset) {  // the test harness's own reset between tests: not a script's write, so no trust refusal
    SETUP;
    // The user's real clipboard is cleared only for a project the user trusted: a test run of an untrusted project (the editor's) has
    // no right to it, not even to empty it. The in-memory stand-in is always cleared.
    if (Clipboard* c = I->host->clipboard(); c && c->supported() && (!clipboard_is_real(I) || I->project_trusted()))
        c->set("");
    return JS_UNDEFINED;
}

NATIVE(testSystemLanguages) {  // (list): the languages the device pretends to have; no argument clears
    SETUP;
    I->testSystemLanguages.clear();
    if (argc > 0 && JS_IsArray(argv[0])) {
        Json list = I->to_json(argv[0]);
        for (const Json& v : list)
            if (v.is_string()) I->testSystemLanguages.push_back(v.get<std::string>());
    }
    return JS_UNDEFINED;
}

NATIVE(testBack) {
    SETUP;
    I->host->input().on_back();
    return JS_UNDEFINED;
}

NATIVE(testRumbles) {  // every input.rumble / input.stopRumble request since the test started
    SETUP;
    Json out = Json::array();
    for (const RumbleRequest& r : I->host->input().rumble_requests())
        out.push_back(Json::object({{"pad", r.pad}, {"low", r.low}, {"high", r.high}, {"seconds", r.seconds}}));
    return I->from_json(out);
}

NATIVE(testRumbleState) {  // (pad): what the motors do now
    SETUP;
    int i = 0;
    JSValue exc = JS_UNDEFINED;
    if (!pad_index(ctx, argc, argv, 0, i, exc)) return exc;
    const RumbleState st = I->host->input().rumble_state(i);
    return I->from_json(Json::object({{"low", st.low}, {"high", st.high}, {"seconds", st.remaining}}));
}

NATIVE(testPlayableEvents) {
    SETUP;
    Json list = Json::array();
    for (const Input::PlayableEvent& e : I->host->input().playable_events()) {
        if (e.kind == Input::PlayableEventKind::Install)
            list.push_back(Json::object({{"kind", "install"}}));
        else
            list.push_back(Json::object({{"kind", "end"}, {"result", e.won ? "won" : "lost"}}));
    }
    return I->from_json(list);
}

NATIVE(testVibrations) {
    SETUP;
    return I->from_json(Json(I->host->input().vibrations()));
}

NATIVE(
    inCursor) {  // (kind 0 mouse visible|1 mouse locked|2 keyboard shown|3 platform keyboard (read-only)|4 text input mode (sets the script flag), value?): sets when given; returns the state
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    Input& in = I->host->input();
    if (argc > 1 && !JS_IsUndefined(argv[1])) {
        bool v = arg_bool(ctx, argc, argv, 1);
        if (kind == 0)
            in.set_mouse_visible(v);
        else if (kind == 1)
            in.set_mouse_locked(v);
        else if (kind == 2)
            in.set_keyboard_shown(v);
        else if (kind == 4)
            in.set_script_text_input(v);
    }
    return JS_NewBool(ctx, kind == 0   ? in.mouse_visible()
                           : kind == 1 ? in.mouse_locked()
                           : kind == 3 ? in.platform_keyboard()
                           : kind == 4 ? in.text_input_mode()
                                       : in.keyboard_shown());
}

// ---- window -----------------------------------------------------------------------------------------------------------
NATIVE(
    windowInfo) {  // the state window.* reads: a windowed run asks the window, any other run answers from factoria.json
    SETUP;
    WindowControl* win = I->host->window();
    Json p = I->host->project_settings();
    const Json display =
        p.is_object() && p.contains("display") && p["display"].is_object() ? p["display"] : Json::object();
    int w = display.value("width", 1280), h = display.value("height", 720);
    bool fullscreen = display.value("fullscreen", false), vsync = display.value("vsync", true);
    int dw = w, dh = h, cap = 0;
    std::string mode = fullscreen ? "fullscreen" : "windowed";
    bool modes = false, monitors = false;
    if (win) {
        mode = win->mode();
        fullscreen = mode != "windowed";
        modes = win->supports_modes();
        monitors = win->supports_monitors();
        win->size(w, h);
        win->display_size(dw, dh);
        vsync = win->vsync();
        cap = win->frame_cap();
    }
    JSValue o = JS_NewObject(ctx);
    JS_SetPropertyStr(ctx, o, "available", JS_NewBool(ctx, win != nullptr));
    JS_SetPropertyStr(ctx, o, "fullscreen", JS_NewBool(ctx, fullscreen));
    JS_SetPropertyStr(ctx, o, "mode", JS_NewString(ctx, mode.c_str()));
    JS_SetPropertyStr(ctx, o, "supportsModes", JS_NewBool(ctx, modes));
    JS_SetPropertyStr(ctx, o, "supportsMonitors", JS_NewBool(ctx, monitors));
    JS_SetPropertyStr(ctx, o, "width", JS_NewInt32(ctx, w));
    JS_SetPropertyStr(ctx, o, "height", JS_NewInt32(ctx, h));
    JS_SetPropertyStr(ctx, o, "displayWidth", JS_NewInt32(ctx, dw));
    JS_SetPropertyStr(ctx, o, "displayHeight", JS_NewInt32(ctx, dh));
    JS_SetPropertyStr(ctx, o, "vsync", JS_NewBool(ctx, vsync));
    JS_SetPropertyStr(ctx, o, "frameCap", JS_NewInt32(ctx, cap));
    return o;
}

NATIVE(
    windowMonitors) {  // [{ name, width, height, primary, current, refreshHz }]: the window's monitors, or the one display of a run without one
    SETUP;
    (void)argc;
    (void)argv;
    std::vector<WindowMonitor> list;
    if (WindowControl* win = I->host->window()) {
        list = win->monitors();
    } else {
        Json p = I->host->project_settings();
        const Json display =
            p.is_object() && p.contains("display") && p["display"].is_object() ? p["display"] : Json::object();
        list.push_back({"Display", display.value("width", 1280), display.value("height", 720), true, true, 0.0});
    }
    JSValue arr = JS_NewArray(ctx);
    for (size_t i = 0; i < list.size(); ++i) {
        JSValue m = JS_NewObject(ctx);
        JS_SetPropertyStr(ctx, m, "name", JS_NewString(ctx, list[i].name.c_str()));
        JS_SetPropertyStr(ctx, m, "width", JS_NewInt32(ctx, list[i].width));
        JS_SetPropertyStr(ctx, m, "height", JS_NewInt32(ctx, list[i].height));
        JS_SetPropertyStr(ctx, m, "primary", JS_NewBool(ctx, list[i].primary));
        JS_SetPropertyStr(ctx, m, "current", JS_NewBool(ctx, list[i].current));
        JS_SetPropertyStr(ctx, m, "refreshHz", JS_NewFloat64(ctx, std::round(list[i].refreshHz * 10.0) / 10.0));
        JS_SetPropertyUint32(ctx, arr, static_cast<uint32_t>(i), m);
    }
    return arr;
}

NATIVE(windowSet) {  // (kind 0 mode|1 size|2 vsync|3 frame cap|4 monitor, a, b) -> "" or the reason it did not happen
    SETUP;
    WindowControl* win = I->host->window();
    if (!win)
        return JS_NewString(
            ctx, "this run has no window (headless run / test). Full screen, size, vsync and the frame cap only "
                 "apply to a windowed run (factoria run, an exported game); check window.available first.");
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    std::string err;
    if (kind == 0)
        err = win->set_mode(arg_str(ctx, argc, argv, 1));
    else if (kind == 1)
        err =
            win->set_size(static_cast<int>(arg_num(ctx, argc, argv, 1)), static_cast<int>(arg_num(ctx, argc, argv, 2)));
    else if (kind == 2)
        err = win->set_vsync(arg_bool(ctx, argc, argv, 1));
    else if (kind == 4)
        err = win->set_monitor(static_cast<int>(arg_num(ctx, argc, argv, 1)));
    else
        err = win->set_frame_cap(static_cast<int>(arg_num(ctx, argc, argv, 1)));
    return JS_NewString(ctx, err.c_str());
}

// ---- audio --------------------------------------------------------------------------------------------------------
// The per-word timing a script gave ([{t, text}], checked by the script API): into `line`, and `line.text` is all the words.
static void set_caption_words(CaptionLine& line, const Json& words, double now) {
    if (!words.is_array() || words.empty()) return;
    std::string all;
    for (const Json& w : words) {
        // The script API refuses more than kTimelineMaxWords words and kTimelineMaxTextBytes of text with a message; this is
        // the same cap for a caller that skipped it.
        if (line.words.size() >= std::size_t(kTimelineMaxWords)) break;
        if (!w.is_object() || !w.contains("t") || !w["t"].is_number() || !w.contains("text") || !w["text"].is_string())
            continue;
        if (all.size() + (all.empty() ? 0 : 1) + w["text"].get<std::string>().size() >
            std::size_t(kTimelineMaxTextBytes))
            break;
        CaptionWord word;
        word.t = std::max(0.0, w["t"].get<double>());
        word.text = w["text"].get<std::string>();
        all += (all.empty() ? "" : " ") + word.text;
        line.words.push_back(std::move(word));
    }
    if (line.words.empty()) return;
    line.text = all;
    line.startsAt = now;
}
NATIVE(audioPlay) {
    SETUP;
    std::string path = arg_str(ctx, argc, argv, 0);
    PlayParams pp;
    pp.volume = static_cast<float>(arg_num(ctx, argc, argv, 1, 1));
    pp.pitch = static_cast<float>(arg_num(ctx, argc, argv, 2, 1));
    pp.pan = static_cast<float>(arg_num(ctx, argc, argv, 3, 0));
    pp.loop = arg_bool(ctx, argc, argv, 4, false);
    std::string bus = arg_str(ctx, argc, argv, 5);
    if (!bus.empty()) pp.bus = bus;
    pp.notifyEnd = arg_bool(ctx, argc, argv, 10, false);
    const double priority = arg_num(ctx, argc, argv, 11, 128);  // clamped before the narrowing (NaN: the default)
    pp.priority = std::isfinite(priority) ? static_cast<int>(std::clamp(priority, 0.0, 255.0)) : 128;
    // (hasPosition, x, y, z, range): a sound heard from a place, as an AudioSource with `spatial` is (Audio::play_at).
    const bool atPlace = arg_bool(ctx, argc, argv, 12, false);
    const auto finite = [](double v) {
        return std::isfinite(v) ? static_cast<float>(std::clamp(v, -1e30, 1e30)) : 0.0f;
    };
    bool outOfRange = false;
    VoiceId voice = 0;
    if (atPlace) {
        const auto num = [&](int i, double fallback, double lo, double hi) {
            const double v = arg_num(ctx, argc, argv, i, fallback);
            return static_cast<float>(std::isfinite(v) ? std::clamp(v, lo, hi) : fallback);
        };
        SpatialSound sound;
        sound.range = num(16, 800, 1e-3, 1e30);
        sound.rolloff = static_cast<AudioRolloff>(static_cast<int>(num(17, 0, 0, 3)));
        sound.refDistance = num(18, 0, 0, 1e30);
        sound.rolloffFactor = num(19, 1, 0, 100);
        const std::string curveText = arg_str(ctx, argc, argv, 20);
        if (!curveText.empty()) {
            Result<Curve> curve = Curve::parse(Json::parse(curveText, nullptr, false), "audio.play rolloffCurve");
            if (!curve) return throw_err(ctx, curve.error().message + " " + curve.error().hint);
            sound.rolloffCurve = std::move(*curve);
        }
        sound.direction = {num(21, 0, -1e30, 1e30), num(22, 0, -1e30, 1e30), num(23, 0, -1e30, 1e30)};
        sound.coneInnerAngle = num(24, 360, 0, 360);
        sound.coneOuterAngle = num(25, 360, 0, 360);
        sound.coneOuterGain = num(26, 0, 0, 1);
        sound.velocity = {num(27, 0, -1e30, 1e30), num(28, 0, -1e30, 1e30), num(29, 0, -1e30, 1e30)};
        sound.dopplerLevel = num(30, 0, 0, 10);
        sound.occlusion = arg_bool(ctx, argc, argv, 31, false);
        {  // in double: a float cannot hold 2147483647, and converting 2147483648.0f to int32 is undefined
            const double mask = arg_num(ctx, argc, argv, 32, -1);
            sound.occlusionMask =
                std::isfinite(mask) ? static_cast<std::int32_t>(std::clamp(mask, -2147483648.0, 2147483647.0)) : -1;
        }
        sound.occlusionGain = num(33, 0.4, 0, 1);
        sound.occlusionLowpass = num(34, 1500, 20, 20000);
        voice = I->host->audio().play_at(W, path, pp,
                                         {finite(arg_num(ctx, argc, argv, 13)), finite(arg_num(ctx, argc, argv, 14)),
                                          finite(arg_num(ctx, argc, argv, 15))},
                                         sound, &outOfRange);
    } else {
        voice = I->host->audio().play(path, pp);
    }
    // (text, key, speaker, seconds): a caption that lives with the sound (seconds > 0: for that long instead). A clip that could
    // not play (voice 0, the error is logged) still shows its caption for `seconds`, or 3 s; a sound from a place that is out of
    // range (play_at says so: nobody hears it, and it is no failure) shows it only when `seconds` is given.
    const std::string captionText = arg_str(ctx, argc, argv, 6), captionKey = arg_str(ctx, argc, argv, 7);
    const double captionSeconds = arg_num(ctx, argc, argv, 9, 0);
    if ((!captionText.empty() || !captionKey.empty()) && !(outOfRange && !(captionSeconds > 0))) {
        const double seconds = captionSeconds;
        CaptionLine line;
        line.text = captionText.empty() ? captionKey : captionText;
        line.key = captionKey;
        line.speaker = arg_str(ctx, argc, argv, 8);
        line.source = "audio:" + path;
        line.voice = voice;
        if (argc > 35) set_caption_words(line, I->to_json(argv[35]), W.time());
        if (seconds > 0)
            line.endsAt = W.time() + seconds;
        else if (voice == 0)
            line.endsAt = W.time() + 3.0;
        I->host->captions().add(std::move(line), I->host->i18n());
    }
    return JS_NewInt32(ctx, static_cast<int32_t>(voice));
}
NATIVE(audioVariantPath) {  // (path, variant 1-based, count) -> the file name of that baked variant (sfx_variant_path)
    SETUP;
    const std::string path = arg_str(ctx, argc, argv, 0);
    const std::string out = sfx_variant_path(path, static_cast<int>(arg_num(ctx, argc, argv, 1, 1)),
                                             static_cast<int>(arg_num(ctx, argc, argv, 2, 2)));
    return JS_NewStringLen(ctx, out.data(), out.size());
}
NATIVE(audioStop) {
    SETUP;
    const VoiceId voice = static_cast<VoiceId>(arg_num(ctx, argc, argv, 0));
    I->host->audio().stop(voice);
    I->host->captions().remove_voice(voice);
    return JS_UNDEFINED;
}
NATIVE(audioActiveVoices) {  // () -> [{ id, path, bus, volume, pitch, pan, loop, music, source }], oldest first
    SETUP;
    return I->from_json(I->host->audio().active_voices());
}
NATIVE(audioTakeEnded) {  // () -> ids of the voices played with onEnded that ended since the last call
    SETUP;
    Json ids = Json::array();
    for (const VoiceId id : I->host->audio().take_ended_voices()) ids.push_back(id);
    return I->from_json(ids);
}
NATIVE(audioStopAll) {
    SETUP;
    I->host->audio().stop_all();
    I->host->captions().remove_all_voices();
    return JS_UNDEFINED;
}
NATIVE(captionAdd) {  // (text, key, speaker, seconds): a caption without a sound
    SETUP;
    CaptionLine line;
    line.key = arg_str(ctx, argc, argv, 1);
    line.text = arg_str(ctx, argc, argv, 0);
    if (line.text.empty()) line.text = line.key;
    line.speaker = arg_str(ctx, argc, argv, 2);
    line.source = "ui";
    line.endsAt = W.time() + arg_num(ctx, argc, argv, 3, 3);
    if (argc > 4) set_caption_words(line, I->to_json(argv[4]), W.time());
    I->host->captions().add(std::move(line), I->host->i18n());
    return JS_UNDEFINED;
}
NATIVE(captionClear) {
    SETUP;
    I->host->captions().clear();
    return JS_UNDEFINED;
}
NATIVE(captionList) {  // () -> [{text, speaker, key, source}], oldest first
    SETUP;
    Json list = Json::array();
    for (const CaptionLine& l : I->host->captions().lines())
        list.push_back(Json::object({{"text", l.text}, {"speaker", l.speaker}, {"key", l.key}, {"source", l.source}}));
    return I->from_json(list);
}
NATIVE(audioMusic) {
    SETUP;
    I->host->audio().play_music(arg_str(ctx, argc, argv, 0), static_cast<float>(arg_num(ctx, argc, argv, 1, 0.6)),
                                static_cast<float>(arg_num(ctx, argc, argv, 2, 0.5)),
                                arg_num(ctx, argc, argv, 3, 0) != 0);
    return JS_UNDEFINED;
}
NATIVE(audioMusicLayers) {  // ([{name, path, level}], volume, fade, persist) -> true when every layer started
    SETUP;
    const Json list = I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED);
    std::vector<MusicLayer> layers;
    if (list.is_array()) {
        for (const Json& j : list) {
            MusicLayer l;
            l.name = j.value("name", std::string());
            l.path = j.value("path", std::string());
            l.level = j.value("level", 1.0f);
            layers.push_back(std::move(l));
        }
    }
    const bool ok = I->host->audio().play_music_layers(layers, static_cast<float>(arg_num(ctx, argc, argv, 1, 0.6)),
                                                       static_cast<float>(arg_num(ctx, argc, argv, 2, 0.5)),
                                                       arg_num(ctx, argc, argv, 3, 0) != 0);
    return JS_NewBool(ctx, ok);
}
NATIVE(audioSetLayer) {  // (name, level, fade) -> false for an unknown layer
    SETUP;
    return JS_NewBool(ctx, I->host->audio().set_layer(arg_str(ctx, argc, argv, 0),
                                                      static_cast<float>(arg_num(ctx, argc, argv, 1, 1)),
                                                      static_cast<float>(arg_num(ctx, argc, argv, 2, 0))));
}
NATIVE(audioLayerNames) {
    SETUP;
    Json names = Json::array();
    for (const std::string& n : I->host->audio().layer_names()) names.push_back(n);
    return I->from_json(names);
}
NATIVE(audioSetVoiceVolume) {  // (voice, volume, fade) -> true while the voice plays
    SETUP;
    Audio& a = I->host->audio();
    const VoiceId voice = static_cast<VoiceId>(arg_num(ctx, argc, argv, 0));
    if (!a.is_playing(voice)) return JS_NewBool(ctx, false);
    a.set_voice_volume(voice, static_cast<float>(arg_num(ctx, argc, argv, 1, 1)),
                       static_cast<float>(arg_num(ctx, argc, argv, 2, 0)));
    return JS_NewBool(ctx, true);
}
NATIVE(audioStopMusic) {
    SETUP;
    I->host->audio().stop_music(static_cast<float>(arg_num(ctx, argc, argv, 0, 0.5)));
    return JS_UNDEFINED;
}
// "unknown audio bus 'x'. Did you mean ...? The buses are ...": the buses of the project included.
static JSValue throw_unknown_bus(JSContext* ctx, const Audio& a, const std::string& bus) {
    const std::vector<std::string> names = a.bus_names();
    return throw_err(ctx, "unknown audio bus '" + bus + "'. " + did_you_mean(bus, names) + " The buses are " +
                              join(names, ", ") +
                              " (a project declares its own in factoria.json \"audio\".\"buses\").");
}
NATIVE(audioVolume) {
    SETUP;
    std::string bus = to_lower(arg_str(ctx, argc, argv, 0));
    float v = static_cast<float>(arg_num(ctx, argc, argv, 1, 1));
    if (I->host->audio().bus_volume(bus) < 0) return throw_unknown_bus(ctx, I->host->audio(), bus);
    I->host->audio().set_bus_volume(bus, v);
    return JS_UNDEFINED;
}

NATIVE(audioGetVolume) {
    SETUP;
    const std::string bus = to_lower(arg_str(ctx, argc, argv, 0));
    const float v = I->host->audio().bus_volume(bus);
    if (v < 0) return throw_unknown_bus(ctx, I->host->audio(), bus);
    return JS_NewFloat64(ctx, v);
}

NATIVE(audioLog) {  // (clear) -> play log entries, oldest first
    SETUP;
    Json list = Json::array();
    for (const AudioEvent& ev : I->host->audio().play_log()) list.push_back(ev.to_json());
    if (arg_bool(ctx, argc, argv, 0, false)) I->host->audio().clear_play_log();
    return I->from_json(list);
}

// Bus effects (docs/SCRIPTING.md, "Audio buses"): the audio.bus(name) handle and audio.snapshot call in factoria.js check
// their arguments; these natives throw the Audio error (what is wrong and what to use) for anything that gets past them.
JSValue throw_audio_error(JSContext* ctx, const Error& e) {
    return throw_err(ctx, e.hint.empty() ? e.message : e.message + " " + e.hint);
}
NATIVE(audioBusVolume) {  // (bus, volume, fade)
    SETUP;
    const std::string bus = arg_str(ctx, argc, argv, 0);
    Audio& a = I->host->audio();
    if (a.bus_volume(bus) < 0) return throw_unknown_bus(ctx, a, bus);
    a.set_bus_volume(bus, static_cast<float>(arg_num(ctx, argc, argv, 1, 1)),
                     static_cast<float>(arg_num(ctx, argc, argv, 2, 0)));
    return JS_UNDEFINED;
}
NATIVE(audioBusLowpass) {  // (bus, hz, fade): hz 0 = off
    SETUP;
    const auto r = I->host->audio().set_bus_lowpass(arg_str(ctx, argc, argv, 0),
                                                    static_cast<float>(arg_num(ctx, argc, argv, 1, 0)),
                                                    static_cast<float>(arg_num(ctx, argc, argv, 2, 0)));
    return r.ok() ? JS_UNDEFINED : throw_audio_error(ctx, r.error());
}
NATIVE(audioBusReverb) {  // (bus, mix, fade): mix 0 = off
    SETUP;
    const auto r =
        I->host->audio().set_bus_reverb(arg_str(ctx, argc, argv, 0), static_cast<float>(arg_num(ctx, argc, argv, 1, 0)),
                                        static_cast<float>(arg_num(ctx, argc, argv, 2, 0)));
    return r.ok() ? JS_UNDEFINED : throw_audio_error(ctx, r.error());
}
NATIVE(audioBusDuck) {  // (bus, by, amount, attack, release): by "" = off
    SETUP;
    DuckSettings d;
    d.by = arg_str(ctx, argc, argv, 1);
    d.amount = static_cast<float>(arg_num(ctx, argc, argv, 2, 0.5));
    d.attack = static_cast<float>(arg_num(ctx, argc, argv, 3, 0.05));
    d.release = static_cast<float>(arg_num(ctx, argc, argv, 4, 0.5));
    const auto r = I->host->audio().set_bus_duck(arg_str(ctx, argc, argv, 0), d);
    return r.ok() ? JS_UNDEFINED : throw_audio_error(ctx, r.error());
}
NATIVE(audioBusState) {  // (bus) -> { volume, snapshotVolume, lowpass, reverb, duck }
    SETUP;
    const std::string bus = arg_str(ctx, argc, argv, 0);
    const Json s = I->host->audio().bus_state(bus);
    if (!s.is_null()) return I->from_json(s);
    return throw_unknown_bus(ctx, I->host->audio(), bus);
}
NATIVE(audioSnapshot) {  // (name, fade): fade < 0 = the snapshot's own
    SETUP;
    const auto r = I->host->audio().apply_snapshot(arg_str(ctx, argc, argv, 0),
                                                   static_cast<float>(arg_num(ctx, argc, argv, 1, -1)));
    return r.ok() ? JS_UNDEFINED : throw_audio_error(ctx, r.error());
}
NATIVE(audioSnapshots) {  // () -> { names, current }
    SETUP;
    Json names = Json::array();
    for (const std::string& n : I->host->audio().snapshot_names()) names.push_back(n);
    return I->from_json(Json::object({{"names", names}, {"current", I->host->audio().current_snapshot()}}));
}
NATIVE(audioFxReset) {  // () the test harness: every effect off, snapshot scales back to 1
    SETUP;
    I->host->audio().reset_bus_effects();
    return JS_UNDEFINED;
}

// ---- physics ------------------------------------------------------------------------------------------------------
JSValue hit_to_js(JSContext* ctx, const std::optional<RaycastHit>& hit) {
    if (!hit) return JS_NULL;
    JSValue o = JS_NewObject(ctx);
    JS_SetPropertyStr(ctx, o, "entity", ent_val(ctx, hit->entity));
    JS_SetPropertyStr(ctx, o, "point", array_of(ctx, {hit->point.x, hit->point.y, hit->point.z}));
    JS_SetPropertyStr(ctx, o, "normal", array_of(ctx, {hit->normal.x, hit->normal.y, hit->normal.z}));
    JS_SetPropertyStr(ctx, o, "distance", float_to_js(ctx, hit->distance));
    return o;
}

NATIVE(raycast2d) {
    SETUP;
    const PastQuery past(*I);
    Vec2 a{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))};
    Vec2 b{static_cast<float>(arg_num(ctx, argc, argv, 2)), static_cast<float>(arg_num(ctx, argc, argv, 3))};
    RaycastOptions o;
    o.mask = static_cast<std::int32_t>(arg_num(ctx, argc, argv, 4, -1));
    o.ignore = ent_from(ctx, argc > 5 ? argv[5] : JS_NULL);
    o.ignoreTriggers = arg_bool(ctx, argc, argv, 6, true);
    return hit_to_js(ctx, I->host->physics().raycast2d(W, a, b, o));
}
NATIVE(raycast3d) {
    SETUP;
    const PastQuery past(*I);
    Vec3 o{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1)),
           static_cast<float>(arg_num(ctx, argc, argv, 2))};
    Vec3 d{static_cast<float>(arg_num(ctx, argc, argv, 3)), static_cast<float>(arg_num(ctx, argc, argv, 4)),
           static_cast<float>(arg_num(ctx, argc, argv, 5))};
    RaycastOptions opt;
    opt.mask = static_cast<std::int32_t>(arg_num(ctx, argc, argv, 7, -1));
    opt.ignore = ent_from(ctx, argc > 8 ? argv[8] : JS_NULL);
    opt.ignoreTriggers = arg_bool(ctx, argc, argv, 9, true);
    return hit_to_js(ctx,
                     I->host->physics().raycast3d(W, o, d, static_cast<float>(arg_num(ctx, argc, argv, 6, 1000)), opt));
}
JSValue hits_to_js(JSContext* ctx, const std::vector<RaycastHit>& hits) {
    JSValue arr = JS_NewArray(ctx);
    std::uint32_t i = 0;
    for (const RaycastHit& h : hits) JS_SetPropertyUint32(ctx, arr, i++, hit_to_js(ctx, std::optional<RaycastHit>(h)));
    return arr;
}
NATIVE(raycast2dAll) {
    SETUP;
    const PastQuery past(*I);
    Vec2 a{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))};
    Vec2 b{static_cast<float>(arg_num(ctx, argc, argv, 2)), static_cast<float>(arg_num(ctx, argc, argv, 3))};
    RaycastOptions o;
    o.mask = static_cast<std::int32_t>(arg_num(ctx, argc, argv, 4, -1));
    o.ignore = ent_from(ctx, argc > 5 ? argv[5] : JS_NULL);
    o.ignoreTriggers = arg_bool(ctx, argc, argv, 6, true);
    o.maxHits = static_cast<std::int32_t>(arg_num(ctx, argc, argv, 7, 32));
    return hits_to_js(ctx, I->host->physics().raycast2d_all(W, a, b, o));
}
NATIVE(raycast3dAll) {
    SETUP;
    const PastQuery past(*I);
    Vec3 o{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1)),
           static_cast<float>(arg_num(ctx, argc, argv, 2))};
    Vec3 d{static_cast<float>(arg_num(ctx, argc, argv, 3)), static_cast<float>(arg_num(ctx, argc, argv, 4)),
           static_cast<float>(arg_num(ctx, argc, argv, 5))};
    RaycastOptions opt;
    opt.mask = static_cast<std::int32_t>(arg_num(ctx, argc, argv, 7, -1));
    opt.ignore = ent_from(ctx, argc > 8 ? argv[8] : JS_NULL);
    opt.ignoreTriggers = arg_bool(ctx, argc, argv, 9, true);
    opt.maxHits = static_cast<std::int32_t>(arg_num(ctx, argc, argv, 10, 32));
    return hits_to_js(
        ctx, I->host->physics().raycast3d_all(W, o, d, static_cast<float>(arg_num(ctx, argc, argv, 6, 1000)), opt));
}
// Shape casts. The shape arrives as the plain object the script wrote; cast_shape_from_json teaches what is wrong with it.
bool cast_shape_arg(Impl* I, JSContext* ctx, int argc, JSValueConst* argv, bool is3d, CastShape& out, JSValue& exc) {
    auto shape = cast_shape_from_json(I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED), is3d);
    if (!shape.ok()) {
        exc = throw_err(ctx, "physics.shapeCast(shape, from, to): " + shape.error().to_string());
        return false;
    }
    out = *shape;
    return true;
}
NATIVE(shapeCast2d) {  // (shape, fromX, fromY, toX, toY, mask, ignore, ignoreTriggers)
    SETUP;
    const PastQuery past(*I);
    CastShape shape;
    JSValue exc = JS_UNDEFINED;
    if (!cast_shape_arg(I, ctx, argc, argv, false, shape, exc)) return exc;
    Vec2 a{static_cast<float>(arg_num(ctx, argc, argv, 1)), static_cast<float>(arg_num(ctx, argc, argv, 2))};
    Vec2 b{static_cast<float>(arg_num(ctx, argc, argv, 3)), static_cast<float>(arg_num(ctx, argc, argv, 4))};
    RaycastOptions o;
    o.mask = static_cast<std::int32_t>(arg_num(ctx, argc, argv, 5, -1));
    o.ignore = ent_from(ctx, argc > 6 ? argv[6] : JS_NULL);
    o.ignoreTriggers = arg_bool(ctx, argc, argv, 7, true);
    return hit_to_js(ctx, I->host->physics().shape_cast2d(W, shape, a, b, o));
}
NATIVE(shapeCast3d) {  // (shape, fromX, fromY, fromZ, toX, toY, toZ, mask, ignore, ignoreTriggers)
    SETUP;
    const PastQuery past(*I);
    CastShape shape;
    JSValue exc = JS_UNDEFINED;
    if (!cast_shape_arg(I, ctx, argc, argv, true, shape, exc)) return exc;
    Vec3 a{static_cast<float>(arg_num(ctx, argc, argv, 1)), static_cast<float>(arg_num(ctx, argc, argv, 2)),
           static_cast<float>(arg_num(ctx, argc, argv, 3))};
    Vec3 b{static_cast<float>(arg_num(ctx, argc, argv, 4)), static_cast<float>(arg_num(ctx, argc, argv, 5)),
           static_cast<float>(arg_num(ctx, argc, argv, 6))};
    RaycastOptions o;
    o.mask = static_cast<std::int32_t>(arg_num(ctx, argc, argv, 7, -1));
    o.ignore = ent_from(ctx, argc > 8 ? argv[8] : JS_NULL);
    o.ignoreTriggers = arg_bool(ctx, argc, argv, 9, true);
    return hit_to_js(ctx, I->host->physics().shape_cast3d(W, shape, a, b, o));
}
// Navigation (nav.findPath / nav.bake in factoria.js): the same Physics calls as the nav.* commands.
NATIVE(navFindPath) {  // ({ from: [x,y,z], to: [x,y,z], radius?, snap?, closest?, mesh? })
    SETUP;
    const Json a = I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED);
    auto pt = [&](const char* key) {
        const Json v = a.value(key, Json());
        return Vec3{v[0].get<float>(), v[1].get<float>(), v[2].get<float>()};
    };
    NavPathOptions o;
    o.radius = a.value("radius", -1.0f);
    o.snap = a.value("snap", -1.0f);
    o.closest = a.value("closest", false);
    o.mesh = a.value("mesh", std::string());
    auto r = I->host->physics().nav_find_path(W, pt("from"), pt("to"), o);
    if (!r.ok()) return throw_err(ctx, "nav.findPath(from, to): " + r.error().to_string());
    return I->from_json(r.value().to_json());
}
NATIVE(
    navFindPaths) {  // ({ queries: [{ from, to, radius?, snap?, closest?, mesh? }], radius?, snap?, closest?, mesh? }) -> [path]
    SETUP;
    auto queries = nav_parse_path_queries(I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED), "nav.findPaths(queries)");
    if (!queries.ok()) return throw_err(ctx, queries.error().to_string());
    auto r = I->host->physics().nav_find_paths(W, queries.value());
    if (!r.ok()) return throw_err(ctx, "nav.findPaths(queries): " + r.error().to_string());
    Json out = Json::array();
    for (const NavPath& p : r.value()) out.push_back(p.to_json());
    return I->from_json(out);
}
NATIVE(navFindTilePaths) {  // ({ tilemap | grid, queries: [{ from, to }], costs?, diagonals?, ... }) -> [result]
    SETUP;
    auto r = nav_tile_query_many(W, I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED));
    if (!r.ok()) return throw_err(ctx, r.error().to_string());
    return I->from_json(r.value());
}
NATIVE(navFindTilePath) {  // ({ tilemap | grid, from, to, costs?, diagonals?, maxNodes?, closest?, allowBlockedGoal? })
    SETUP;
    auto r = nav_tile_query(W, I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED));
    if (!r.ok()) return throw_err(ctx, r.error().to_string());
    return I->from_json(r.value());
}
// ---- reusable tile grids and flow fields (nav.createGrid / nav.flowField in factoria.js) ----------------------------
// One JS object class holds either a cost grid or a flow field (which keeps its grid alive). The finalizer frees them, so a
// script never has to release anything.
void nav_handle_finalizer(JSRuntime*, JSValue val) {
    auto* h = static_cast<NavHandle*>(JS_GetOpaque(val, g_navHandleClass));
    if (h && h->registry)
        h->registry->live.erase(h);  // a snapshot may still hold it
    else
        delete h;
}

NavHandle* nav_handle(JSContext* ctx, JSValueConst v, bool wantField, JSValue* exc) {
    auto* h = static_cast<NavHandle*>(JS_GetOpaque(v, g_navHandleClass));
    if (!h || (wantField ? !h->field : !h->grid))
        *exc = throw_err(ctx, wantField ? "expected a flow field made by nav.flowField"
                                        : "expected a grid made by nav.createGrid");
    return wantField ? (h && h->field ? h : nullptr) : (h && h->grid ? h : nullptr);
}

// A cost from a script: a finite number >= 0 is a cost, anything else (null, undefined, Infinity, negative) blocks.
float nav_cost_arg(JSContext* ctx, JSValueConst v) {
    if (!JS_IsNumber(v)) return -1.0f;
    double d = 0;
    JS_ToFloat64(ctx, &d, v);
    return (std::isfinite(d) && d >= 0.0) ? static_cast<float>(d) : -1.0f;
}

JSValue nav_new_handle(JSContext* ctx, NavHandle* h) {
    JSValue obj = JS_NewObjectClass(ctx, static_cast<int>(g_navHandleClass));
    if (JS_IsException(obj)) {
        delete h;
        return obj;
    }
    JS_SetOpaque(obj, h);
    if (NavRegistry* registry = impl_of(ctx)->navRegistry.get()) {
        h->registry = registry;
        registry->live.emplace(h, std::shared_ptr<NavHandle>(h));
    }
    return obj;
}

NATIVE(navGridNew) {  // (width, height, costs | undefined, originX, originY, cellW, cellH) -> grid handle
    SETUP;
    const int w = static_cast<int>(arg_num(ctx, argc, argv, 0)), h = static_cast<int>(arg_num(ctx, argc, argv, 1));
    if (w <= 0 || h <= 0) return throw_err(ctx, "nav.createGrid: width and height must be at least 1");
    auto g = std::make_shared<NavCostGrid>(
        w, h, Vec2{static_cast<float>(arg_num(ctx, argc, argv, 3)), static_cast<float>(arg_num(ctx, argc, argv, 4))},
        Vec2{static_cast<float>(arg_num(ctx, argc, argv, 5, 1)), static_cast<float>(arg_num(ctx, argc, argv, 6, 1))});
    if (argc > 2 && JS_IsObject(argv[2])) {
        std::vector<float> costs(static_cast<std::size_t>(w) * static_cast<std::size_t>(h));
        for (std::size_t i = 0; i < costs.size(); ++i) {
            JSValue v = JS_GetPropertyUint32(ctx, argv[2], static_cast<uint32_t>(i));
            costs[i] = nav_cost_arg(ctx, v);
            JS_FreeValue(ctx, v);
        }
        g->assign(costs);
    }
    return nav_new_handle(ctx, new NavHandle{std::move(g), nullptr, nullptr});
}
NATIVE(navGridSet) {  // (grid, col, row, cost) -> false when the cell is off the map
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, false, &exc);
    if (!h) return exc;
    return JS_NewBool(ctx, h->grid->set_cost(static_cast<int>(std::floor(arg_num(ctx, argc, argv, 1))),
                                             static_cast<int>(std::floor(arg_num(ctx, argc, argv, 2))),
                                             nav_cost_arg(ctx, argc > 3 ? argv[3] : JS_UNDEFINED)));
}
NATIVE(navGridFill) {  // (grid, costs) replaces every cost
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, false, &exc);
    if (!h) return exc;
    std::vector<float> costs(static_cast<std::size_t>(h->grid->width()) * static_cast<std::size_t>(h->grid->height()));
    for (std::size_t i = 0; i < costs.size(); ++i) {
        JSValue v = JS_GetPropertyUint32(ctx, argv[1], static_cast<uint32_t>(i));
        costs[i] = nav_cost_arg(ctx, v);
        JS_FreeValue(ctx, v);
    }
    h->grid->assign(costs);
    return JS_UNDEFINED;
}
NATIVE(navGridGet) {  // (grid, col, row) -> the cost, -1 for a blocked cell or one off the map
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, false, &exc);
    if (!h) return exc;
    return float_to_js(ctx, h->grid->cost(static_cast<int>(std::floor(arg_num(ctx, argc, argv, 1))),
                                          static_cast<int>(std::floor(arg_num(ctx, argc, argv, 2)))));
}
NATIVE(navGridVersion) {  // (grid | field) -> [version of the grid, rebuilds of the field (0 for a grid)]
    SETUP;
    auto* h = static_cast<NavHandle*>(JS_GetOpaque(argc > 0 ? argv[0] : JS_UNDEFINED, g_navHandleClass));
    if (!h) return throw_err(ctx, "expected a grid made by nav.createGrid or a field made by nav.flowField");
    const NavCostGrid& g = h->field ? h->field->cost_grid() : *h->grid;
    return array_of(ctx, {static_cast<double>(g.version()), static_cast<double>(h->field ? h->field->rebuilds() : 0)});
}
NATIVE(navGridPath) {  // (grid, from [c,r], to [c,r], opts) -> the nav.findTilePath result
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, false, &exc);
    if (!h) return exc;
    auto cell = [&](int i) {
        JSValue c = JS_GetPropertyUint32(ctx, argv[i], 0), r = JS_GetPropertyUint32(ctx, argv[i], 1);
        double dc = 0, dr = 0;
        JS_ToFloat64(ctx, &dc, c);
        JS_ToFloat64(ctx, &dr, r);
        JS_FreeValue(ctx, c);
        JS_FreeValue(ctx, r);
        return std::make_pair(static_cast<int>(std::floor(dc)), static_cast<int>(std::floor(dr)));
    };
    auto r = nav_tile_run(h->grid->grid(), nullptr, I->to_json(argc > 3 ? argv[3] : JS_UNDEFINED), cell(1), cell(2));
    if (!r.ok()) return throw_err(ctx, r.error().to_string());
    return I->from_json(r.value());
}
NATIVE(navGridPaths) {  // (grid, [from c, from r, to c, to r, ...], opts) -> [the nav.findTilePath result]
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, false, &exc);
    if (!h) return exc;
    std::vector<std::pair<std::pair<int, int>, std::pair<int, int>>> queries;
    if (argc < 2 || !JS_IsArray(argv[1]))
        return throw_err(ctx, "nav.findTilePaths: the cells must be an array [from col, from row, to col, to row, "
                              "...]; use nav.findTilePaths(map, [{from: [c, r], to: [c, r]}, ...]).");
    uint32_t n = 0;
    JSValue len = JS_GetPropertyStr(ctx, argv[1], "length");
    JS_ToUint32(ctx, &n, len);
    JS_FreeValue(ctx, len);
    if (n % 4 != 0)
        return throw_err(ctx, "nav.findTilePaths: " + std::to_string(n) +
                                  " numbers is not a whole number of queries; each query is four numbers (from col, "
                                  "from row, to col, to row).");
    if (n / 4 > kNavMaxBatch)
        return throw_err(ctx, "nav.findTilePaths: too many queries in one call (the most is " +
                                  std::to_string(kNavMaxBatch) + ")");
    bool badNumber = false;
    uint32_t badAt = 0;
    auto whole = [&](uint32_t i) {
        JSValue v = JS_GetPropertyUint32(ctx, argv[1], i);
        double d = 0;
        const bool ok = JS_ToFloat64(ctx, &d, v) == 0 && std::isfinite(d);
        JS_FreeValue(ctx, v);
        if (!ok && !badNumber) {
            badNumber = true;
            badAt = i;
            JS_FreeValue(ctx, JS_GetException(ctx));
        }
        return ok ? static_cast<int>(std::floor(std::clamp(d, -1e9, 1e9))) : 0;
    };
    for (uint32_t i = 0; i + 3 < n; i += 4) queries.push_back({{whole(i), whole(i + 1)}, {whole(i + 2), whole(i + 3)}});
    if (badNumber)
        return throw_err(ctx, "nav.findTilePaths /queries/" + std::to_string(badAt / 4) +
                                  ": every cell coordinate must be a finite number.");
    auto r = nav_tile_run_many(h->grid->grid(), nullptr, I->to_json(argc > 2 ? argv[2] : JS_UNDEFINED), queries);
    if (!r.ok()) return throw_err(ctx, r.error().to_string());
    return I->from_json(r.value());
}
NATIVE(navFlowNew) {  // (grid, goals [c0, r0, c1, r1, ...], diagonals) -> flow field handle
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, false, &exc);
    if (!h) return exc;
    std::vector<std::pair<int, int>> goals;
    uint32_t n = 0;
    JSValue len = JS_GetPropertyStr(ctx, argv[1], "length");
    JS_ToUint32(ctx, &n, len);
    JS_FreeValue(ctx, len);
    for (uint32_t i = 0; i + 1 < n; i += 2) {
        JSValue c = JS_GetPropertyUint32(ctx, argv[1], i), r = JS_GetPropertyUint32(ctx, argv[1], i + 1);
        double dc = 0, dr = 0;
        JS_ToFloat64(ctx, &dc, c);
        JS_ToFloat64(ctx, &dr, r);
        JS_FreeValue(ctx, c);
        JS_FreeValue(ctx, r);
        goals.push_back({static_cast<int>(std::floor(dc)), static_cast<int>(std::floor(dr))});
    }
    auto f = std::make_shared<NavFlowField>(h->grid, std::move(goals), arg_bool(ctx, argc, argv, 2));
    return nav_new_handle(ctx, new NavHandle{h->grid, std::move(f), nullptr});
}
NATIVE(navFlowDist) {  // (field, col, row) -> cost to the nearest goal, Infinity when none can be reached
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, true, &exc);
    if (!h) return exc;
    return float_to_js(ctx, h->field->distance(static_cast<int>(std::floor(arg_num(ctx, argc, argv, 1))),
                                               static_cast<int>(std::floor(arg_num(ctx, argc, argv, 2)))));
}
NATIVE(navFlowStep) {  // (field, col, row) -> [col, row] of the next cell, or null
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, true, &exc);
    if (!h) return exc;
    int nc = 0, nr = 0;
    if (!h->field->step_toward(static_cast<int>(std::floor(arg_num(ctx, argc, argv, 1))),
                               static_cast<int>(std::floor(arg_num(ctx, argc, argv, 2))), nc, nr))
        return JS_NULL;
    return array_of(ctx, {static_cast<double>(nc), static_cast<double>(nr)});
}
NATIVE(
    navFlowPath) {  // (field, col, row) -> [c0, r0, c1, r1, ...] from the cell to its goal, [] when none can be reached
    SETUP;
    JSValue exc = JS_UNDEFINED;
    NavHandle* h = nav_handle(ctx, argc > 0 ? argv[0] : JS_UNDEFINED, true, &exc);
    if (!h) return exc;
    const auto cells = h->field->path_from(static_cast<int>(std::floor(arg_num(ctx, argc, argv, 1))),
                                           static_cast<int>(std::floor(arg_num(ctx, argc, argv, 2))));
    JSValue a = JS_NewArray(ctx);
    uint32_t i = 0;
    for (const auto& c : cells) {
        JS_SetPropertyUint32(ctx, a, i++, JS_NewInt32(ctx, c.first));
        JS_SetPropertyUint32(ctx, a, i++, JS_NewInt32(ctx, c.second));
    }
    return a;
}
NATIVE(tileVersion) {  // (entity) -> change counter of this Tilemap's tiles (setTile and whole replacements)
    SETUP;
    ENTITY(e, 0);
    JSValue exc = JS_UNDEFINED;
    Tilemap* tm = script_tilemap(I, ctx, e, &exc);
    if (!tm) return exc;
    return JS_NewUint32(ctx, tilemap_version(*tm));
}
NATIVE(navBake) {  // (mesh)
    SETUP;
    auto r = I->host->physics().nav_bake(W, arg_str(ctx, argc, argv, 0));
    if (!r.ok()) return throw_err(ctx, "nav.bake(mesh): " + r.error().to_string());
    Json out = Json::array();
    for (const NavBakeStats& st : r.value()) out.push_back(st.to_json());
    return I->from_json(out);
}
NATIVE(overlapCircle) {
    SETUP;
    const PastQuery past(*I);
    return entities_array(
        ctx, I->host->physics().overlap_circle2d(
                 W, {static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))},
                 static_cast<float>(arg_num(ctx, argc, argv, 2)),
                 static_cast<std::int32_t>(arg_num(ctx, argc, argv, 3, -1))));
}
NATIVE(overlapBox) {
    SETUP;
    const PastQuery past(*I);
    Rect r{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1)),
           static_cast<float>(arg_num(ctx, argc, argv, 2)), static_cast<float>(arg_num(ctx, argc, argv, 3))};
    return entities_array(
        ctx, I->host->physics().overlap_box2d(W, r, static_cast<std::int32_t>(arg_num(ctx, argc, argv, 4, -1))));
}
NATIVE(overlapSphere) {
    SETUP;
    const PastQuery past(*I);
    Vec3 c{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1)),
           static_cast<float>(arg_num(ctx, argc, argv, 2))};
    return entities_array(
        ctx, I->host->physics().overlap_sphere3d(W, c, static_cast<float>(arg_num(ctx, argc, argv, 3)),
                                                 static_cast<std::int32_t>(arg_num(ctx, argc, argv, 4, -1))));
}
NATIVE(physicsApply) {  // (kind 0 impulse|1 force|2 velocity|3 torque, entity, x, y, z)
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!need_entity(I, ctx, argc > 1 ? argv[1] : JS_UNDEFINED, e, exc)) return exc;
    Vec3 v{static_cast<float>(arg_num(ctx, argc, argv, 2)), static_cast<float>(arg_num(ctx, argc, argv, 3)),
           static_cast<float>(arg_num(ctx, argc, argv, 4))};
    Physics& ph = I->host->physics();
    if (kind == 0)
        ph.apply_impulse(W, e, v);
    else if (kind == 1)
        ph.apply_force(W, e, v);
    else if (kind == 3)
        ph.apply_torque(W, e, v);
    else {
        ph.set_velocity(W, e, v);
        // keep the mirrored component field in sync so the next physics step does not overwrite it
        if (auto* rb = W.get<RigidBody2D>(e)) rb->velocity = {v.x, v.y};
        if (feature_on(player_features(), Feature::Physics3D))
            if (auto* rb3 = W.get<RigidBody3D>(e)) rb3->velocity = v;
    }
    return JS_UNDEFINED;
}

NATIVE(physicsForceAt) {  // (entity, fx, fy, fz, px, py, pz)
    SETUP;
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!need_entity(I, ctx, argc > 0 ? argv[0] : JS_UNDEFINED, e, exc)) return exc;
    Vec3 f{static_cast<float>(arg_num(ctx, argc, argv, 1)), static_cast<float>(arg_num(ctx, argc, argv, 2)),
           static_cast<float>(arg_num(ctx, argc, argv, 3))};
    Vec3 p{static_cast<float>(arg_num(ctx, argc, argv, 4)), static_cast<float>(arg_num(ctx, argc, argv, 5)),
           static_cast<float>(arg_num(ctx, argc, argv, 6))};
    I->host->physics().apply_force_at_point(W, e, f, p);
    return JS_UNDEFINED;
}

NATIVE(physicsSleeping) {  // (entity)
    SETUP;
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!need_entity(I, ctx, argc > 0 ? argv[0] : JS_UNDEFINED, e, exc)) return exc;
    return JS_NewBool(ctx, I->host->physics().sleeping(e));
}

NATIVE(
    moveCharacter) {  // (entity, dx, dy, dz) -> { position, moved, isGrounded, groundNormal, ground, hitWall, hitCeiling }
    SETUP;
    Entity e;
    JSValue exc = JS_UNDEFINED;
    if (!need_entity(I, ctx, argc > 0 ? argv[0] : JS_UNDEFINED, e, exc)) return exc;
    Vec3 delta{static_cast<float>(arg_num(ctx, argc, argv, 1)), static_cast<float>(arg_num(ctx, argc, argv, 2)),
               static_cast<float>(arg_num(ctx, argc, argv, 3))};
    if (!W.get<CharacterController3D>(e))
        return throw_err(ctx, "physics.moveCharacter(entity, delta): entity '" + W.id_of(e) +
                                  "' has no CharacterController3D. Add the component "
                                  "(radius, height, stepOffset, slopeLimit) to the entity that walks, or use "
                                  "RigidBody3D.velocity for a physics body.");
    auto r = I->host->physics().move_character(W, e, delta);
    if (!r)
        return throw_err(ctx, "physics.moveCharacter(entity, delta): the character could not move (delta must be "
                              "finite numbers; the entity must be enabled).");
    JSValue o = JS_NewObject(ctx);
    JS_SetPropertyStr(ctx, o, "position", array_of(ctx, {r->position.x, r->position.y, r->position.z}));
    JS_SetPropertyStr(ctx, o, "moved", array_of(ctx, {r->moved.x, r->moved.y, r->moved.z}));
    JS_SetPropertyStr(ctx, o, "isGrounded", JS_NewBool(ctx, r->isGrounded));
    JS_SetPropertyStr(ctx, o, "groundNormal", array_of(ctx, {r->groundNormal.x, r->groundNormal.y, r->groundNormal.z}));
    JS_SetPropertyStr(ctx, o, "ground", r->isGrounded ? ent_val(ctx, r->ground) : JS_NULL);
    JS_SetPropertyStr(ctx, o, "hitWall", JS_NewBool(ctx, r->hitWall));
    JS_SetPropertyStr(ctx, o, "hitCeiling", JS_NewBool(ctx, r->hitCeiling));
    return o;
}

// ---- camera / debug -----------------------------------------------------------------------------------------------
NATIVE(cameraMain) {
    SETUP;
    const std::vector<Entity> cams = rendering_cameras(W);
    return ent_val(ctx, cams.empty() ? kNullEntity : cams.front());
}

NATIVE(cameraAll) {
    SETUP;
    return entities_array(ctx, rendering_cameras(W));
}

// The renderer whose cameras answer the conversions. None in a step of a match: the renderer's are those of the last
// picture this machine drew, at its window's size, and every machine must get the same answer.
Renderer* view_renderer(Impl* I) { return I->inMatchStep ? nullptr : I->host->renderer(); }

Vec2 design_size(Impl* I) {
    if (Renderer* r = view_renderer(I); r && r->initialized())
        return {static_cast<float>(r->target_width()), static_cast<float>(r->target_height())};
    return I->host->design_size();
}

// Without a renderer the host's CameraSet answers with the renderer's own maths (fa/scene/camera_geometry.h). A host with none (a
// test host) gets the live orthographic maths of the camera's viewport.
using FallbackView = OrthoView;

FallbackView fallback_view(Impl* I, World& W, Entity named, const Vec2* point) {
    return ortho_view(W, design_size(I), named, point);
}

// The optional camera argument of the conversions at index `i`.
Entity arg_camera(JSContext* ctx, int argc, JSValueConst* argv, int i) {
    return i < argc ? ent_from(ctx, argv[i]) : kNullEntity;
}

NATIVE(worldToScreen) {
    SETUP;
    Vec3 p{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1)),
           static_cast<float>(arg_num(ctx, argc, argv, 2))};
    const Entity camera = arg_camera(ctx, argc, argv, 3);
    if (Renderer* r = view_renderer(I); r && r->initialized()) {
        Vec2 s = r->world_to_screen(p, camera);
        return array_of(ctx, {s.x, s.y});
    }
    // Empty before the first refresh: the live maths below answers then.
    if (const CameraSet* cs = I->host->camera_set(); cs && !cs->all().empty()) {
        const Vec2 s = cs->world_to_screen(p, camera);
        return array_of(ctx, {s.x, s.y});
    }
    const FallbackView fv = fallback_view(I, W, camera, nullptr);
    const Vec2 s = fv.to_screen(p);
    return array_of(ctx, {s.x, s.y});
}

NATIVE(screenToWorld) {
    SETUP;
    Vec2 sp{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))};
    float depth = static_cast<float>(arg_num(ctx, argc, argv, 2));
    const Entity camera = arg_camera(ctx, argc, argv, 3);
    if (Renderer* r = view_renderer(I); r && r->initialized()) {
        Vec3 w = r->screen_to_world(sp, depth, camera);
        return array_of(ctx, {w.x, w.y, w.z});
    }
    if (const CameraSet* cs = I->host->camera_set(); cs && !cs->all().empty()) {
        const Vec3 w = cs->screen_to_world(sp, depth, camera);
        return array_of(ctx, {w.x, w.y, w.z});
    }
    const FallbackView fv = fallback_view(I, W, camera, &sp);
    const Vec3 wp = fv.to_world(sp, depth);
    return array_of(ctx, {wp.x, wp.y, wp.z});
}

NATIVE(screenRay) {
    SETUP;
    Vec2 sp{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))};
    const Entity camera = arg_camera(ctx, argc, argv, 2);
    Vec3 o, d;
    if (Renderer* r = view_renderer(I); r && r->initialized()) {
        r->screen_ray(sp, o, d, camera);
    } else if (const CameraSet* cs = I->host->camera_set(); cs && !cs->all().empty()) {
        cs->screen_ray(sp, o, d, camera);
    } else {
        const FallbackView fv = fallback_view(I, W, camera, &sp);
        o = fv.to_world(sp, fv.position.z);
        d = kForward;
    }
    return array_of(ctx, {o.x, o.y, o.z, d.x, d.y, d.z});
}

NATIVE(cameraAt) {
    SETUP;
    Vec2 sp{static_cast<float>(arg_num(ctx, argc, argv, 0)), static_cast<float>(arg_num(ctx, argc, argv, 1))};
    if (Renderer* r = view_renderer(I); r && r->initialized() && !r->cameras().empty()) {
        const Entity e = r->camera_at(sp);  // null over a bar of the low-resolution picture (hud "native")
        return ent_val(ctx, !e.is_null() && W.alive(e) ? e : kNullEntity);
    } else if (const CameraSet* cs = I->host->camera_set(); cs && !cs->cameras().empty()) {
        const Entity e = cs->camera_at(sp);
        if (!e.is_null() && W.alive(e)) return ent_val(ctx, e);
    }
    return ent_val(ctx, camera_containing(W, design_size(I), sp));
}

Color arg_color(JSContext* ctx, int argc, JSValueConst* argv, int i) {
    Color c = Color::white();
    if (i < argc && JS_IsObject(argv[i])) {
        float* f = &c.r;
        for (uint32_t k = 0; k < 4; ++k) {
            JSValue x = JS_GetPropertyUint32(ctx, argv[i], k);
            if (JS_IsNumber(x)) {
                double d = 0;
                JS_ToFloat64(ctx, &d, x);
                f[k] = static_cast<float>(d);
            }
            JS_FreeValue(ctx, x);
        }
    }
    return c;
}

NATIVE(debugDraw) {  // (kind, ...)
    SETUP;
    Renderer* r = I->host->renderer();
    if (!r || !r->initialized()) return JS_UNDEFINED;
    DebugDraw& d = r->debug();
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    auto n = [&](int i) { return static_cast<float>(arg_num(ctx, argc, argv, i)); };
    switch (kind) {
        case 0: d.line({n(1), n(2), n(3)}, {n(4), n(5), n(6)}, arg_color(ctx, argc, argv, 7), 1.0f); break;
        case 1: d.rect({n(1), n(2), n(3), n(4)}, arg_color(ctx, argc, argv, 5), arg_bool(ctx, argc, argv, 6)); break;
        case 2: d.circle({n(1), n(2)}, n(3), arg_color(ctx, argc, argv, 4), arg_bool(ctx, argc, argv, 5)); break;
        case 3:
            d.text({n(1), n(2)}, arg_str(ctx, argc, argv, 3), arg_color(ctx, argc, argv, 4), argc > 5 ? n(5) : 16.0f);
            break;
        case 4: d.box({n(1), n(2), n(3)}, {n(4), n(5), n(6)}, arg_color(ctx, argc, argv, 7)); break;
        case 5: d.sphere({n(1), n(2), n(3)}, n(4), arg_color(ctx, argc, argv, 5)); break;
        case 6: {  // bones(root | null, color): the Bone2D kites of a subtree, or of the whole scene
            Entity root = kNullEntity;
            if (argc > 1 && !JS_IsNull(argv[1]) && !JS_IsUndefined(argv[1])) {
                ENTITY(e, 1);
                root = e;
            }
            debug_draw_bones(d, W, root, arg_color(ctx, argc, argv, 2));
            break;
        }
        default: break;
    }
    return JS_UNDEFINED;
}

// ---- game / storage / commands ------------------------------------------------------------------------------------
NATIVE(quit) {
    SETUP;
    I->quitByGame = true;  // the app's end on Android (ScriptSystem::app_ending) then raises no "quit"
    I->request_quit();
    return JS_UNDEFINED;
}

NATIVE(project) {
    SETUP;
    return I->from_json(I->host->project_settings());
}

NATIVE(screenSize) {
    SETUP;
    Vec2 s = design_size(I);
    return array_of(ctx, {s.x, s.y});
}

// game.notices(): the third-party parts of the runtime inside every game (what FACTORIA_NOTICES.txt holds), for credits.
NATIVE(notices) {
    SETUP;
    Json out = Json::array();
    for (const ThirdPartyComponent& c : third_party_components())
        if (c.inGames)
            out.push_back({{"name", c.name}, {"url", c.url}, {"license", c.license}, {"usedFor", c.usedFor}});
    return I->from_json(out);
}

// game.phase(name, options): a mark of the bot's report. Kept only while a play.auto run is on (ScriptSystem::autoplay_begin);
// otherwise nothing happens, so a shipped game that calls it costs nothing. The names were checked by the script side.
NATIVE(autoplayPhase) {
    SETUP;
    if (!I->autoplayOn) return JS_UNDEFINED;
    if (I->autoplayPhases.size() >= Impl::kMaxAutoplayPhases)
        return JS_UNDEFINED;  // a loop calling it every frame cannot grow the list without end
    I->autoplayPhases.push_back({arg_str(ctx, argc, argv, 0), arg_str(ctx, argc, argv, 1)});
    return JS_UNDEFINED;
}

NATIVE(platform) { return JS_NewString(ctx, FA_PLATFORM_NAME); }

// [textScale, reduceMotion, highContrast, screenReader]. Only a game with its own window reads the system; headless runs,
// tests and the editor give the defaults (or what game.setAccessibility set), so that output never depends on the machine.
NATIVE(accessibility) {
    SETUP;
    // In a step of a match the system's settings are not read: every machine must compute the same.
    const AccessibilitySettings s =
        I->host->window() && !I->inMatchStep ? system_accessibility() : I->testAccessibility;
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, JS_NewFloat64(ctx, s.textScale));
    JS_SetPropertyUint32(ctx, a, 1, JS_NewBool(ctx, s.reduceMotion));
    JS_SetPropertyUint32(ctx, a, 2, JS_NewBool(ctx, s.highContrast));
    JS_SetPropertyUint32(ctx, a, 3, JS_NewBool(ctx, s.screenReader));
    return a;
}

// The device the game runs on: the host's values (fixed ones headless) with what game.setDevice set in a test on top.
NATIVE(deviceInfo) {
    SETUP;
    // In a step of a match: the fixed values of a headless run, the same on every machine.
    Json d = I->inMatchStep ? I->host->ScriptHost::device_info() : I->host->device_info();
    for (auto it = I->testDevice.begin(); it != I->testDevice.end(); ++it) d[it.key()] = it.value();
    return I->from_json(d);
}

NATIVE(testDevice) {  // (overrides object); no argument = back to the host's values
    SETUP;
    I->testDevice = argc > 0 ? I->to_json(argv[0]) : Json::object();
    if (!I->testDevice.is_object()) I->testDevice = Json::object();
    Json d = I->host->device_info();
    for (auto it = I->testDevice.begin(); it != I->testDevice.end(); ++it) d[it.key()] = it.value();
    I->host->device_overridden(d);
    return JS_UNDEFINED;
}

NATIVE(renderStatsNow) {  // the renderer's stats of the picture now (a frame is drawn first when needed), or null
    SETUP;
    return I->from_json(I->host->render_stats_now());
}

NATIVE(renderScaleGet) {
    SETUP;
    return JS_NewFloat64(ctx, I->host->render_scale());
}

NATIVE(renderScaleSet) {  // "" or the reason it did not happen
    SETUP;
    const std::string err = I->host->set_render_scale(arg_num(ctx, argc, argv, 0, 1.0));
    return JS_NewString(ctx, err.c_str());
}

NATIVE(upscalerGet) {  // {mode, quality, sharpness, effectiveMode, scale}
    SETUP;
    const render::UpscalerSettings s = I->host->upscaler();
    Json j = render::upscaler_to_json(s);
    j["effectiveMode"] = std::string(render::upscaler_mode_name(I->host->effective_upscaler_mode()));
    j["scale"] = std::round(double(render::upscaler_quality_scale(s.quality)) * 1000.0) / 1000.0;
    const render::DynamicResolutionState dyn =
        I->host->dynamic_resolution_state();  // read-only: the dynamic resolution's factor now
    j["dynamicScale"] = std::round(double(dyn.scale) * 1000.0) / 1000.0;
    j["frameMs"] = std::round(dyn.frameMs * 10.0) / 10.0;
    return I->from_json(j);
}

NATIVE(dynamicResolutionGet) {  // {enabled, targetMs, minScale, maxScale, effectiveTargetMs, scale, frameMs, source,
                                //  refreshHz, refreshSource}
    SETUP;
    Json j = render::dynamic_resolution_to_json(I->host->dynamic_resolution());
    const render::DynamicResolutionState dyn = I->host->dynamic_resolution_state();
    j["effectiveTargetMs"] = std::round(dyn.targetMs * 10.0) / 10.0;
    j["scale"] = std::round(double(dyn.scale) * 1000.0) / 1000.0;
    j["frameMs"] = std::round(dyn.frameMs * 10.0) / 10.0;
    j["source"] = std::string(dyn.source);
    j["refreshHz"] = std::round(dyn.refreshHz * 10.0) / 10.0;
    j["refreshSource"] = std::string(dyn.refreshSource);
    return I->from_json(j);
}

NATIVE(dynamicResolutionSet) {  // "" or the reason it did not happen
    SETUP;
    const std::string err = I->host->set_dynamic_resolution(I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED));
    return JS_NewString(ctx, err.c_str());
}

NATIVE(upscalerSet) {  // "" or the reason it did not happen
    SETUP;
    const std::string err = I->host->set_upscaler(I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED));
    return JS_NewString(ctx, err.c_str());
}

NATIVE(lowResGet) {  // {enabled, width, height, scaling, filter, pixelAspect, hud}
    SETUP;
    return I->from_json(render::low_res_to_json(I->host->low_res()));
}

NATIVE(lowResSet) {  // "" or the reason it did not happen
    SETUP;
    const std::string err = I->host->set_low_res(I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED));
    return JS_NewString(ctx, err.c_str());
}

NATIVE(screenGet) {  // {mode, crt, lcd, composite, vhs}
    SETUP;
    return I->from_json(render::screen_to_json(I->host->screen()));
}

NATIVE(screenSet) {  // "" or the reason it did not happen
    SETUP;
    const std::string err = I->host->set_screen(I->to_json(argc > 0 ? argv[0] : JS_UNDEFINED));
    return JS_NewString(ctx, err.c_str());
}

NATIVE(graphicsPreset) {  // (args object): {ok: true, value} or {ok: false, error}
    SETUP;
    std::string err;
    const Json value = I->host->graphics_preset(argc > 0 ? I->to_json(argv[0]) : Json::object(), &err);
    return I->from_json(err.empty() ? Json::object({{"ok", true}, {"value", value}})
                                    : Json::object({{"ok", false}, {"error", err}}));
}

NATIVE(graphicsDetect) {  // {ok: true, value} or {ok: false, error}
    SETUP;
    std::string err;
    const Json value = I->host->graphics_detect(&err);
    return I->from_json(err.empty() ? Json::object({{"ok", true}, {"value", value}})
                                    : Json::object({{"ok", false}, {"error", err}}));
}

NATIVE(
    testAccessibility) {  // (textScale, reduceMotion, highContrast, screenReader); no arguments = back to the defaults
    SETUP;
    AccessibilitySettings s;
    if (argc >= 4) {
        s.textScale = static_cast<float>(arg_num(ctx, argc, argv, 0));
        s.reduceMotion = arg_bool(ctx, argc, argv, 1, false);
        s.highContrast = arg_bool(ctx, argc, argv, 2, false);
        s.screenReader = arg_bool(ctx, argc, argv, 3, false);
    }
    I->testAccessibility = sanitize_accessibility(s);
    return JS_UNDEFINED;
}

NATIVE(storageGet) {  // (key, requireEncrypted?)
    SETUP;
    I->load_storage();
    std::string key = arg_str(ctx, argc, argv, 0);
    if (!I->storage.contains(key)) return JS_UNDEFINED;
    if (arg_bool(ctx, argc, argv, 1, false)) {
        // {encrypted: true}: a value that is not sealed is not trusted. One read from a plain file is damaged like a file that
        // fails authentication (someone replaced the sealed file with a hand-written one, or the save predates encryption);
        // one the game itself set in plain this session is simply not what the caller asked for.
        auto m = I->storageMeta.find(key);
        const bool sealed = m != I->storageMeta.end() && m->second.encrypted;
        if (!sealed) {
            if (m != I->storageMeta.end() && m->second.fromDisk) {
                I->storageCorrupt = true;
                const std::filesystem::path file = storage_files::dir() / storage_files::file_name(key);
                bool ok = false;
                const std::string text = read_whole_file(file, ok);
                if (ok)
                    keep_damaged(
                        file, text, "the storage file " + file.filename().string(),
                        "is not encrypted, but the game asked for an encrypted value of '" + key +
                            "' (storage.get(key, fallback, {encrypted: true})): a player replaced the sealed file "
                            "with a plain one, or the save was written before encryption was turned on");
                else
                    log(LogLevel::Warn, "script",
                        "storage key '" + key +
                            "' is not encrypted, but the game asked for an encrypted value; it is ignored");
                I->storage.erase(key);
                I->storageMeta.erase(key);
            }
            return JS_UNDEFINED;
        }
    }
    return I->from_json(I->storage[key]);
}
NATIVE(storageIsEncrypted) {  // (key) -> true / false, undefined when the key is not stored
    SETUP;
    I->load_storage();
    I->storage_drain();
    const std::string key = arg_str(ctx, argc, argv, 0);
    if (!I->storage.contains(key)) return JS_UNDEFINED;
    auto m = I->storageMeta.find(key);
    return JS_NewBool(ctx, m != I->storageMeta.end() && m->second.encrypted);
}
// The typed failure of a protected save, as scripts get it: { reason, message }. The JS side turns it into an Error with a
// `reason` property (storage.set throws it, storage.setAsync rejects with it).
JSValue storage_failure(JSContext* ctx, const char* reason, const std::string& message) {
    JSValue o = JS_NewObject(ctx);
    JS_SetPropertyStr(ctx, o, "reason", JS_NewString(ctx, reason));
    JS_SetPropertyStr(ctx, o, "message", JS_NewString(ctx, message.c_str()));
    return o;
}
JSValue storage_failure(JSContext* ctx, storage_files::Reason reason, const std::string& message) {
    return storage_failure(ctx, storage_files::reason_name(reason), message);
}
// A key whose sealed save did not open at the load (storage.problems) is never written over: the game starting fresh on an
// empty value would replace the player's save. The answer for a write that touches one, or undefined when `key` has no problem.
std::optional<JSValue> storage_problem_refusal(JSContext* ctx, Impl* I, const std::string& key,
                                               const std::string& what) {
    for (const Impl::StorageProblem& p : I->storageProblems) {
        if (p.key != key || !p.blocking) continue;
        std::string how;
        if (p.reason == "keyLost")
            how = "storage.resetProtection() starts over with a new key (the old saves are kept aside)";
        else if (p.reason == "unavailable" || p.reason == "busy")
            how = "storage.resetProtection('" + key +
                  "') reads it again now (nothing is erased), or wait until the store answers and restart";
        else if (p.reason == "notSignedIn" || p.reason == "otherAccount")
            how = "sign in with the account that saved it (it opens again by itself)";
        else
            how = "storage.resetProtection('" + key +
                  "') accepts the file that is in the folder (ask the player first: it may be an older copy)";
        std::string cloud;
        if (p.cloud) cloud = ", or storage.restoreFromCloud('" + key + "') takes the player's cloud copy";
        return storage_failure(ctx, p.reason.c_str(),
                               what + ": the saved value of '" + key + "' did not open (" + p.message +
                                   "), so it is not written over. Decide first: " + how + cloud +
                                   ", or storage.remove('" + key + "') drops it.");
    }
    return std::nullopt;
}
// What a set call looks like in its error messages.
std::string storage_what(const char* fn, bool encrypt, bool rollback, bool account) {
    std::string opts;
    if (encrypt) {
        opts = ", {encrypt: true";
        if (rollback) opts += ", rollback: true";
        if (account) opts += ", cloud: true";
        opts += "}";
    }
    return std::string("storage.") + fn + "(key, value" + opts + ")";
}

NATIVE(
    storageSet) {  // (key, value, compress?, encrypt?, rollback?, cloud?) -> undefined, or {reason, message} for a secret store failure
    SETUP;
    I->load_storage();
    std::string key = arg_str(ctx, argc, argv, 0);
    if (key.empty()) return throw_err(ctx, "storage.set(key, value): key must be a non-empty string");
    const bool compress = arg_bool(ctx, argc, argv, 2, false);
    const bool encrypt = arg_bool(ctx, argc, argv, 3, false);
    const bool rollback = arg_bool(ctx, argc, argv, 4, false);
    const bool account = encrypt && arg_bool(ctx, argc, argv, 5, false);
    const std::string what = storage_what("set", encrypt, rollback, account);
    I->storage_drain();  // an earlier setAsync of this key must not land after this write
    if (auto refused = storage_problem_refusal(ctx, I, key, what)) return *refused;
    std::erase_if(I->storageProblems, [&](const Impl::StorageProblem& p) { return p.key == key && !p.blocking; });
    storage_files::SealPlan plan;
    if (encrypt) {  // nothing changes when the project cannot encrypt (also in a memory run: the same game must work on disk)
        if (I->storageMode == StorageMode::Persistent) {
            storage_files::Reason reason = storage_files::Reason::None;
            std::string error;
            if (!I->storage_plan_seal(key, rollback, plan, reason, error, account)) {
                if (reason != storage_files::Reason::None) return storage_failure(ctx, reason, what + ": " + error);
                return throw_long(ctx, what + ": " + error);
            }
        } else if (auto e = storage_files::check_secret(I->storage_material())) {
            return throw_err(ctx, what + ": " + e->message + ". " + e->hint);
        } else if (account && I->storage_material().accountId.empty()) {
            return storage_failure(ctx, storage_files::Reason::NotSignedIn,
                                   what +
                                       ": nobody is signed in to the platform, and cloud: true binds the save to the "
                                       "player's account. Sign in first (await platform.signIn()) or save without "
                                       "cloud: true (this device only)");
        }
    }
    Json value = I->to_json(argc > 1 ? argv[1] : JS_NULL);
    if (const std::string deep =
            storage_files::too_deep_problem(key, value.dump(-1, ' ', false, Json::error_handler_t::replace));
        !deep.empty())
        return throw_err(ctx, "storage.set(key, value): " + deep + " Nothing was changed.");
    I->storage[key] = std::move(value);
    I->storageMeta[key] = {compress, -1, encrypt, false, account ? 3 : plan.version, plan.counter != 0};
    if (I->storageMode == StorageMode::Persistent) {
        std::string encodeError;
        storage_files::Reason reason = storage_files::Reason::None;
        I->storage_write(key, compress, encrypt ? &plan : nullptr, &encodeError, &reason);
        if (!encodeError.empty()) {
            if (reason != storage_files::Reason::None)  // the file was written; the store's counter did not follow
                return storage_failure(ctx, reason,
                                       what + ": the value of '" + key +
                                           "' was written to its file and kept in memory, but the secret store did not "
                                           "count the save (the next start counts it): " +
                                           encodeError);
            return throw_err(ctx,
                             what + ": the value of '" + key + "' was kept in memory but not written: " + encodeError);
        }
    }
    return JS_UNDEFINED;
}
NATIVE(
    storageSetAsync) {  // (key, value, compress?, encrypt?, rollback?, cloud?) -> job id, or {reason, message}; the answer comes back through storageDeliver
    SETUP;
    I->load_storage();
    std::string key = arg_str(ctx, argc, argv, 0);
    if (key.empty()) return throw_err(ctx, "storage.setAsync(key, value): key must be a non-empty string");
    const bool compress = arg_bool(ctx, argc, argv, 2, false);
    const bool encrypt = arg_bool(ctx, argc, argv, 3, false);
    const bool rollback = arg_bool(ctx, argc, argv, 4, false);
    const bool account = encrypt && arg_bool(ctx, argc, argv, 5, false);
    const std::string what = storage_what("setAsync", encrypt, rollback, account);
    if (auto refused = storage_problem_refusal(ctx, I, key, what)) return *refused;
    std::erase_if(I->storageProblems, [&](const Impl::StorageProblem& p) { return p.key == key && !p.blocking; });
    storage_files::Job job;
    storage_files::SealPlan plan;
    const bool persist = I->storageMode == StorageMode::Persistent;
    if (encrypt) {  // the key is chosen here, on the main thread (the secret store is asked here); the worker only seals
        if (persist) {
            storage_files::Reason reason = storage_files::Reason::None;
            std::string error;
            if (!I->storage_plan_seal(key, rollback, plan, reason, error, account)) {
                if (reason != storage_files::Reason::None) return storage_failure(ctx, reason, what + ": " + error);
                return throw_long(ctx, what + ": " + error);
            }
            job.sealKey = std::move(plan.key);
            job.keyVersion = plan.version;
            job.counter = plan.counter;
            job.counterApp = plan.appId;
            job.counterName = plan.counterName;
        } else {  // a memory run only measures the size: the project's key stands in for the store's
            auto k = account ? storage_files::derive_key_v3(I->storage_material(), key)
                             : storage_files::derive_key(I->storage_material(), key);
            if (!k) {
                if (account && I->storage_material().accountId.empty())
                    return storage_failure(ctx, storage_files::Reason::NotSignedIn,
                                           what + ": " + k.error().message + ". " + k.error().hint);
                return throw_err(ctx, what + ": " + k.error().message + ". " + k.error().hint);
            }
            job.sealKey = storage_files::KeyBox(new crypto::Key(k.value()));
            job.keyVersion = account ? 3 : 1;
            crypto::secure_zero(k.value());
        }
    }
    Json value = I->to_json(argc > 1 ? argv[1] : JS_NULL);
    if (const std::string deep =
            storage_files::too_deep_problem(key, value.dump(-1, ' ', false, Json::error_handler_t::replace));
        !deep.empty())
        return throw_err(ctx, "storage.setAsync(key, value): " + deep + " Nothing was changed.");
    I->storage[key] = std::move(value);  // reads see it at once; the file follows
    I->storageMeta[key] = {compress, -1, encrypt, false, job.keyVersion, job.counter != 0};
    job.id = I->nextStorageJob++;
    job.key = key;
    job.valueText = I->storage[key].dump(-1, ' ', false, Json::error_handler_t::replace);
    job.compress = compress;
    job.encrypt = encrypt;
    job.persist = persist;
    if (job.persist) job.file = storage_files::dir() / storage_files::file_name(key);
    const int id = job.id;
    I->storageWriter.submit(std::move(job), persist);
    return JS_NewInt32(ctx, id);
}
NATIVE(storageTooDeep) {  // (key) -> why a value nested past the save limit is refused (storage.set's script side)
    std::string key = arg_str(ctx, argc, argv, 0);
    return JS_NewString(ctx,
                        storage_files::too_deep_message(key, "more than " + std::to_string(kMaxJsonDepth - 1)).c_str());
}

NATIVE(storageSize) {  // (key) -> bytes of the key's file, 0 when the key is not stored
    SETUP;
    I->load_storage();
    I->storage_drain();
    std::string key = arg_str(ctx, argc, argv, 0);
    if (!I->storage.contains(key)) return JS_NewInt32(ctx, 0);
    Impl::StorageMeta& m = I->storageMeta[key];
    if (m.bytes < 0) {
        crypto::Key sealKey{};
        if (m.encrypted) {
            auto k = m.keyVersion == 3 ? storage_files::derive_key_v3(I->storage_material(), key)
                                       : storage_files::derive_key(I->storage_material(), key);
            if (!k) return JS_NewInt32(ctx, 0);
            sealKey = k.value();
        }
        storage_files::Seal sealing;
        if (m.encrypted) {
            sealing.key = &sealKey;
            sealing.version = m.keyVersion == 3 ? 3 : 1;
        }
        auto encoded = storage_files::encode_sealed(
            key, I->storage[key].dump(-1, ' ', false, Json::error_handler_t::replace), m.compressed, sealing);
        crypto::secure_zero(sealKey);
        if (!encoded) return JS_NewInt32(ctx, 0);
        m.bytes = static_cast<std::int64_t>(encoded.value().size());
    }
    return JS_NewFloat64(ctx, static_cast<double>(m.bytes));
}
NATIVE(storageRemove) {
    SETUP;
    I->load_storage();
    I->storage_drain();
    const std::string key = arg_str(ctx, argc, argv, 0);
    // What the key leaves behind: its rollback counter in the secret store (a later save without rollback would be refused as an
    // older copy), and the cloud copy of an account-bound save (answered to the script, which removes it).
    bool counter = false, cloud = false, accountRefused = false;
    if (const auto m = I->storageMeta.find(key); m != I->storageMeta.end()) {
        counter = m->second.rollback;
        cloud = m->second.encrypted && m->second.keyVersion == 3;
    }
    if (I->storageCounters.count(key)) counter = true;
    for (const Impl::StorageProblem& p : I->storageProblems) {
        if (p.key != key) continue;
        if (p.reason == "rolledBack" || p.reason == "counterLost") counter = true;
        // A copy of another account's save, or one this player cannot open now, is not this player's cloud copy: the cloud entry
        // under this key belongs to the account that is signed in (if any), who did not ask for the file to go.
        if (p.reason == "notSignedIn" || p.reason == "otherAccount")
            accountRefused = true;
        else if (p.cloud)
            cloud = true;
    }
    if (accountRefused) cloud = false;
    if (I->storage.erase(key) > 0) {
        I->storageMeta.erase(key);
        I->storage_remove_file(key);
        std::erase_if(I->storageProblems, [&](const Impl::StorageProblem& p) { return p.key == key; });
    } else if (std::erase_if(I->storageProblems, [&](const Impl::StorageProblem& p) { return p.key == key; }) > 0) {
        I->storage_remove_file(key);  // a value the secret store would not open: the game drops it for good
    }
    if (counter && !I->inTestRun) I->storage_forget_counters({key});
    return JS_NewBool(ctx, cloud);
}
NATIVE(
    storageProblems) {  // [{key, reason, message, cloud}]: the sealed values the secret store did not let open at the load
    SETUP;
    I->load_storage();
    Json list = Json::array();
    for (const Impl::StorageProblem& p : I->storageProblems)
        list.push_back(
            Json::object({{"key", p.key}, {"reason", p.reason}, {"message", p.message}, {"cloud", p.cloud}}));
    return I->from_json(list);
}
NATIVE(storageResetProtection) {  // (key, force) -> undefined, or {reason, message}
    SETUP;
    I->load_storage();
    I->storage_drain();
    const std::string key = arg_str(ctx, argc, argv, 0);
    const bool force = arg_bool(ctx, argc, argv, 1, false);
    const std::string appId = I->host ? I->host->storage_secret_store_app() : std::string();
    if (appId.empty() || I->storageMode != StorageMode::Persistent) return JS_UNDEFINED;  // no store, nothing to reset
    if (key.empty() && !force &&
        std::none_of(I->storageProblems.begin(), I->storageProblems.end(),
                     [](const Impl::StorageProblem& p) { return p.reason == "keyLost"; }))
        return throw_long(
            ctx, "storage.resetProtection(): this deletes the save key of the secret store, and no sealed save "
                 "reported keyLost (storage.problems has no such entry), so every sealed save of this device "
                 "would stop opening for nothing. Call it when storage.problems says keyLost; storage.resetProtection("
                 "{ force: true }) does it anyway (a game's own \"delete everything\" button), and "
                 "storage.resetProtection('key') only forgets one key's counter.");
    // A value the store would not answer for (unavailable, busy) is read again, and nothing is erased: the store may be back.
    std::vector<std::filesystem::path> retry;
    if (!key.empty()) {
        std::erase_if(I->storageProblems, [&](const Impl::StorageProblem& p) {
            const bool mine = p.key == key && (p.reason == "unavailable" || p.reason == "busy" ||
                                               p.reason == "notSignedIn" || p.reason == "otherAccount");
            if (mine) retry.push_back(p.file);
            return mine;
        });
        if (!retry.empty()) {
            I->storeCache.clear();
            for (const std::filesystem::path& f : retry) I->load_storage_file(f);
            I->migrate_storage();
            return JS_UNDEFINED;
        }
    }
    const std::string name = key.empty() ? std::string(storage_files::kStoreKeyName) : storage_files::counter_name(key);
    auto erased = secret_store_erase(appId, name);
    if (!erased) {
        const storage_files::Problem p = storage_files::problem_from_store(erased.error(), "the secret store item");
        return storage_failure(ctx, p.reason,
                               "storage.resetProtection(" + (key.empty() ? std::string() : "'" + key + "'") +
                                   "): " + p.message);
    }
    I->storeCache.clear();
    if (key.empty()) {
        // A new key: the values sealed with the lost one can never open again. They stay in the folder, kept aside like a
        // damaged file (the first one is never replaced), and the game starts without them.
        std::vector<Impl::StorageProblem> keep;
        for (Impl::StorageProblem& p : I->storageProblems) {
            if (p.reason != "keyLost") {
                keep.push_back(std::move(p));
                continue;
            }
            bool ok = false;
            const std::string text = read_whole_file(p.file, ok);
            if (ok)
                keep_damaged(p.file, text, "the storage file " + fs::path_to_utf8(p.file.filename()),
                             "was sealed with a save key that is lost");
        }
        I->storageProblems = std::move(keep);
    } else {
        I->storageCounters.erase(key);
        I->storageAcceptV1.insert(key);
        if (const auto m = I->storageMeta.find(key); m != I->storageMeta.end()) m->second.rollback = false;
        // A value refused for its counter or its age is read again now: without the counter it opens (and the store counts
        // from it, or not at all when it has no number).
        std::vector<std::filesystem::path> again;
        std::erase_if(I->storageProblems, [&](const Impl::StorageProblem& p) {
            const bool mine = p.key == key && (p.reason == "rolledBack" || p.reason == "counterLost");
            if (mine) again.push_back(p.file);
            return mine;
        });
        for (const std::filesystem::path& f : again) I->load_storage_file(f);
        I->migrate_storage();  // an accepted v1 file is sealed with the store's key now
    }
    return JS_UNDEFINED;
}
NATIVE(storageCloudName) {  // (key) -> the platform cloud's key the account-bound save of `key` is mirrored under
    std::string key = arg_str(ctx, argc, argv, 0);
    return JS_NewString(ctx, storage_files::cloud_name(key).c_str());
}
NATIVE(storageFileText) {  // (key) -> the text of the key's file (what the cloud copy holds), "" when there is none
    SETUP;
    I->load_storage();
    I->storage_drain();
    std::string key = arg_str(ctx, argc, argv, 0);
    if (!I->storage.contains(key)) return JS_NewString(ctx, "");
    if (I->storageMode == StorageMode::Persistent) {
        bool ok = false;
        const std::string text = read_whole_file(storage_files::dir() / storage_files::file_name(key), ok);
        return JS_NewString(ctx, ok ? text.c_str() : "");
    }
    // A memory run has no file: the text is made from the value (the same seal the file would carry, without a save number).
    const Impl::StorageMeta& m = I->storageMeta[key];
    if (!m.encrypted || m.keyVersion != 3) return JS_NewString(ctx, "");
    auto k = storage_files::derive_key_v3(I->storage_material(), key);
    if (!k) return JS_NewString(ctx, "");
    storage_files::Seal sealing;
    sealing.key = &k.value();
    sealing.version = 3;
    auto encoded = storage_files::encode_sealed(
        key, I->storage[key].dump(-1, ' ', false, Json::error_handler_t::replace), m.compressed, sealing);
    crypto::secure_zero(k.value());
    return JS_NewString(ctx, encoded ? encoded.value().c_str() : "");
}
NATIVE(
    storageRestore) {  // (key, text, force) -> undefined, or {reason, message}: the cloud copy's text, checked like a load
    SETUP;
    I->load_storage();
    I->storage_drain();
    const std::string key = arg_str(ctx, argc, argv, 0);
    const std::string text = arg_str(ctx, argc, argv, 1);
    const bool force = arg_bool(ctx, argc, argv, 2, false);
    const std::string what = "storage.restoreFromCloud('" + key + "')";
    if (key.empty()) return throw_err(ctx, "storage.restoreFromCloud(key): key must be a non-empty string");
    bool problemKey = false;
    for (const Impl::StorageProblem& p : I->storageProblems)
        if (p.key == key) problemKey = true;
    if (I->storage.contains(key) && !problemKey && !force)
        return throw_long(
            ctx, what + ": this device has a value for '" + key +
                     "' that opened without a problem, and the cloud copy may be older than it. Restoring replaces "
                     "it: ask the player, then call storage.restoreFromCloud('" +
                     key + "', { force: true }).");
    const storage_files::KeyMaterial material = I->storage_material();
    storage_files::Decoded d;
    std::string problem;
    if (!storage_files::decode(text, d, problem, &material)) {
        return storage_failure(
            ctx, d.reason != storage_files::Reason::None ? storage_files::reason_name(d.reason) : "damaged",
            what + ": the cloud copy did not open (" + problem +
                "). Nothing was changed; the local file stays where it is.");
    }
    if (d.key != key)
        return storage_failure(ctx, "damaged",
                               what + ": the cloud copy holds the key '" + d.key + "', not '" + key +
                                   "'. Nothing was changed.");
    if (!d.encrypted || d.keyVersion != 3)
        return storage_failure(
            ctx, "damaged",
            what + ": the cloud entry is " +
                (d.encrypted ? "sealed for this device (keyVersion " + std::to_string(d.keyVersion) + ")"
                             : std::string("a plain file")) +
                ", not a save bound to the account. Only storage.set(key, value, { encrypt: true, "
                "cloud: true }) writes what storage.restoreFromCloud brings back. Nothing was changed.");
    if (I->storageMode == StorageMode::Persistent) {
        const std::filesystem::path file = storage_files::dir() / storage_files::file_name(key);
        bool ok = false;
        const std::string old = read_whole_file(file, ok);
        if (ok)  // the file that is replaced is kept aside, whether it did not open or the game forced the restore
            keep_damaged(file, old, "the storage file " + fs::path_to_utf8(file.filename()),
                         problemKey ? "did not open and is replaced by the cloud copy"
                                    : "is replaced by the cloud copy (storage.restoreFromCloud with force)",
                         false);
        auto written = fs::write_bytes(file.generic_string(), text.data(), text.size());
        if (!written)
            return throw_long(ctx, what + ": the cloud copy opened, but " + file.string() +
                                       " could not be written: " + written.error().message +
                                       ". Nothing was changed: the local file stays where it is.");
        fs::user_dir_changed();
        if (d.raiseTo) {
            storage_files::Reason why = storage_files::Reason::None;
            const std::string message = storage_files::raise_counter(material.appId, storage_files::counter_name(key),
                                                                     d.raiseTo, key, why, &I->storeCache);
            if (!message.empty()) log(LogLevel::Warn, "script", "storage key '" + key + "': " + message);
        }
    }
    I->storageMeta[key] = {
        d.compressed, static_cast<std::int64_t>(text.size()), d.encrypted, true, d.keyVersion, d.counter != 0, {}};
    if (d.counter) I->storageCounters[key] = d.counter;
    I->storage[key] = std::move(d.value);
    std::erase_if(I->storageProblems, [&](const Impl::StorageProblem& p) { return p.key == key; });
    if (I->storageProblems.empty() && !I->storageDamage) I->storageCorrupt = false;
    return JS_UNDEFINED;
}
NATIVE(
    storagePeekCloud) {  // (key, text) -> {value}, or {reason, message}: the cloud copy opened with this account, nothing changed
    SETUP;
    I->load_storage();
    const std::string key = arg_str(ctx, argc, argv, 0);
    const std::string text = arg_str(ctx, argc, argv, 1);
    const std::string what = "storage.peekCloud('" + key + "')";
    storage_files::KeyMaterial material = I->storage_material();
    material.ignoreCounter = true;
    storage_files::Decoded d;
    std::string problem;
    // No counter is asked: the question is what the cloud holds, not whether this device would accept it as its latest save.
    if (!storage_files::decode(text, d, problem, &material))
        return storage_failure(
            ctx, d.reason != storage_files::Reason::None ? storage_files::reason_name(d.reason) : "damaged",
            what + ": the cloud copy did not open (" + problem + ").");
    if (d.key != key)
        return storage_failure(ctx, "damaged",
                               what + ": the cloud copy holds the key '" + d.key + "', not '" + key + "'.");
    if (!d.encrypted || d.keyVersion != 3)
        return storage_failure(ctx, "damaged",
                               what +
                                   ": the cloud entry is not a save bound to the account (written by storage.set(key, "
                                   "value, { encrypt: true, cloud: true })).");
    return I->from_json(Json::object({{"value", std::move(d.value)}}));
}
NATIVE(storageKeys) {
    SETUP;
    I->load_storage();
    JSValue a = JS_NewArray(ctx);
    uint32_t i = 0;
    for (auto it = I->storage.begin(); it != I->storage.end(); ++it)
        JS_SetPropertyUint32(ctx, a, i++, JS_NewString(ctx, it.key().c_str()));
    return a;
}
NATIVE(storageCorrupt) {
    SETUP;
    I->load_storage();
    return JS_NewBool(ctx, I->storageCorrupt);
}
NATIVE(storageClear) {
    SETUP;
    I->load_storage();  // a damaged file is kept before the cleared data replaces it
    I->storage_drain();
    std::set<std::string> counterKeys;  // their rollback counters go with the files
    for (const auto& [k, m] : I->storageMeta)
        if (m.rollback) counterKeys.insert(k);
    for (const auto& [k, n] : I->storageCounters) counterKeys.insert(k);
    for (const Impl::StorageProblem& p : I->storageProblems)
        if (p.reason == "rolledBack" || p.reason == "counterLost") counterKeys.insert(p.key);
    I->storage = Json::object();
    I->storageMeta.clear();
    I->storageLoaded = true;
    if (!I->inTestRun) I->storage_forget_counters(counterKeys);
    if (I->storageMode == StorageMode::Persistent) {
        std::error_code ec;
        std::vector<std::filesystem::path> files;
        for (std::filesystem::directory_iterator it(storage_files::dir(), ec), end; !ec && it != end; it.increment(ec))
            if (it->path().extension() == ".json") files.push_back(it->path());
        for (const auto& f : files) fs::remove_file(f, ec);
        fs::user_dir_changed();
    }
    return JS_UNDEFINED;
}

// fa.progress: to whoever called the command this code runs inside of (command.h, CommandProgressSink).
NATIVE(reportProgress) {
    SETUP;
    report_command_progress(arg_str(ctx, argc, argv, 0));
    return JS_UNDEFINED;
}

NATIVE(callCommand) {
    SETUP;
    std::string name = arg_str(ctx, argc, argv, 0);
    Json args = argc > 1 ? I->to_json(argv[1]) : Json::object();
    if (args.is_null()) args = Json::object();
    // Runs with the set of whoever runs this code (a game script, a test, or a tool's caller): script_capabilities.cpp.
    CommandResult r = I->run_command(name, args);
    if (r.ok && name == "tilemap.generate_start" && r.result.is_object() && r.result.contains("job") &&
        r.result["job"].is_number_integer())
        I->wfcJobIds.push_back(r.result["job"].get<int>());  // this context owns the job: it is dropped with it
    if (r.ok && name == "level.assemble_start" && r.result.is_object() && r.result.contains("job") &&
        r.result["job"].is_number_integer())
        I->assembleJobIds.push_back(
            r.result["job"].get<int>());  // another id space than the wfc jobs, owned the same way
    JSValue o = JS_NewObject(ctx);
    JS_SetPropertyStr(ctx, o, "ok", JS_NewBool(ctx, r.ok));
    if (r.ok)
        JS_SetPropertyStr(ctx, o, "result", I->from_json(r.result));
    else
        JS_SetPropertyStr(ctx, o, "error", I->from_json(r.error));
    return o;
}

NATIVE(commands) {
    SETUP;
    return I->from_json(I->host->commands().describe());
}

// The `capabilities` option of a test (test(name, fn, { capabilities: ["writeProject"] })): (names, jsonPointer) -> "" when every
// name is a capability, else the teaching error (the unknown name, its pointer inside the option, "did you mean").
NATIVE(capabilitiesCheck) {
    SETUP;
    Json names = argc > 0 ? I->to_json(argv[0]) : Json::array();
    auto set = CapabilitySet::parse(names, arg_str(ctx, argc, argv, 1));
    if (set.ok()) return JS_NewString(ctx, "");
    const std::string text = set.error().message + (set.error().hint.empty() ? "" : " " + set.error().hint);
    return JS_NewString(ctx, text.c_str());
}

// The running test's set: test_script() plus the names the test asked for (already checked by capabilitiesCheck). Whoever runs the
// tests bounds it, because the thread's own set is still intersected when the command is called.
NATIVE(testCapabilities) {
    SETUP;
    Json names = argc > 0 ? I->to_json(argv[0]) : Json::array();
    auto set = CapabilitySet::parse(names);
    // A project nobody trusted gives no test more than {read, state}, whatever the runner asked (testRun skips such tests; this
    // is the second lock).
    I->testCaps = capability_sets::test_script();
    if (set.ok() && !names.empty() && I->project_trusted()) I->testCaps = I->testCaps.unite(*set);
    return JS_UNDEFINED;
}

// The names of a test's `capabilities` option that are beyond {read, state} (fa/core/js_capability_scan.h: the rule the trust scan uses).
NATIVE(testWideCapabilities) {
    SETUP;
    Json names = argc > 0 ? I->to_json(argv[0]) : Json::array();
    std::vector<std::string> list;
    if (names.is_array())
        for (const Json& n : names)
            if (n.is_string()) list.push_back(n.get<std::string>());
    return I->from_json(Json(wide_capability_names(list)));
}

NATIVE(projectTrusted) {  // whether the project's own code may run beyond {read, state} (set_project_trusted)
    SETUP;
    return JS_NewBool(ctx, I->project_trusted());
}

NATIVE(trustHow) {  // the sentence that says how to trust the project
    SETUP;
    return JS_NewString(ctx, trust_how_text());
}

// ---- native plugins (ScriptSystem::set_plugins) -------------------------------------------------------------------
NATIVE(pluginList) {  // [{name, error?, functions: [{name, doc}]}]
    SETUP;
    return I->from_json(I->plugins_json());
}

NATIVE(pluginCall) {  // (plugin, function, args array) -> {ok, result} | {ok: false, error: {message, hint}}
    SETUP;
    const std::string plugin = arg_str(ctx, argc, argv, 0), name = arg_str(ctx, argc, argv, 1);
    Json args = argc > 2 ? I->to_json(argv[2]) : Json::array();
    JSValue o = JS_NewObject(ctx);
    for (const ScriptPlugin& p : I->plugins) {
        if (p.name != plugin) continue;
        for (const ScriptPlugin::Function& f : p.functions) {
            if (f.name != name) continue;
            try {
                Json result = f.call(args);
                JS_SetPropertyStr(ctx, o, "ok", JS_NewBool(ctx, true));
                JS_SetPropertyStr(ctx, o, "result", I->from_json(result));
            } catch (const CommandError& e) {
                JS_SetPropertyStr(ctx, o, "ok", JS_NewBool(ctx, false));
                JS_SetPropertyStr(ctx, o, "error",
                                  I->from_json(Json::object({{"message", e.what()}, {"hint", e.hint}})));
            }
            return o;
        }
    }
    return o;  // unreachable: the prelude only calls the functions pluginList returned
}

// ---- platform services (fa/services/platform.h; the `platform` object of the prelude) ------------------------------
NATIVE(platformStart) {  // (method, args) -> {id, answer?} | {mistake: {message, hint}}
    SETUP;
    const std::string method = arg_str(ctx, argc, argv, 0);
    Json args = argc > 1 ? I->to_json(argv[1]) : Json::object();
    if (args.is_null()) args = Json::object();
    PlatformServices* services = I->host->platform_services();
    JSValue o = JS_NewObject(ctx);
    // What this call would reach: the engine's HTTP client or a real store plugin, not the fake backend (headless runs, tests,
    // `factoria call`, the MCP server), which answers what game.platform.respond scripted.
    bool realService = false;
    if (services) {
        const PlatformBackend* http = services->http_backend();
        const std::string backend =
            (method == "http.fetch" && http) ? http->name() : services->info().value("backend", "none");
        realService = backend != "fake" && backend != "none";
    }
    if (auto refused = I->untrusted_refusal(
            method, realService)) {  // http.fetch, the stores, ads...: nothing of an untrusted project's tools
        JS_SetPropertyStr(ctx, o, "mistake",
                          I->from_json(Json::object({{"message", refused->first}, {"hint", refused->second}})));
        return o;
    }
    if (!services) {
        JS_SetPropertyStr(ctx, o, "mistake",
                          I->from_json(Json::object({{"message", "this run has no platform services"}, {"hint", ""}})));
        return o;
    }
    if (I->outsideMuted) {  // no request has the id 0: the promise is never settled
        JS_SetPropertyStr(ctx, o, "id", JS_NewInt32(ctx, 0));
        return o;
    }
    auto started = services->start(method, args);
    if (!started.ok()) {
        JS_SetPropertyStr(
            ctx, o, "mistake",
            I->from_json(Json::object({{"message", started.error().message}, {"hint", started.error().hint}})));
        return o;
    }
    JS_SetPropertyStr(ctx, o, "id", JS_NewFloat64(ctx, static_cast<double>(started->id)));
    if (started->answer) JS_SetPropertyStr(ctx, o, "answer", I->from_json(platform_answer_json(*started->answer)));
    return o;
}

NATIVE(platformInfo) {  // {backend, services, player: {id, name, signedIn}, pending}
    SETUP;
    PlatformServices* services = I->host->platform_services();
    if (services) return I->from_json(services->info());
    return I->from_json(Json::object({{"backend", "none"},
                                      {"services", Json::array()},
                                      {"player", Json::object({{"id", ""}, {"name", ""}, {"signedIn", false}})},
                                      {"pending", 0}}));
}

// ---- multiplayer (fa/runtime/replication.h; the `net` object of the prelude) ------------------------------------------
NATIVE(netRole) {  // 0 off, 1 server, 2 client
    SETUP;
    return JS_NewInt32(ctx, static_cast<int>(I->host->net_role()));
}

NATIVE(inMatchStep) {
    SETUP;
    return JS_NewBool(ctx, I->inMatchStep);
}

NATIVE(netStatus) {
    SETUP;
    return I->from_json(I->host->net_status());
}

NATIVE(netOwns) {
    SETUP;
    return JS_NewBool(ctx, I->host->net_owns(ent_from(ctx, argc > 0 ? argv[0] : JS_NULL)));
}

NATIVE(netOwner) {  // the peer an entity belongs to, 0 for the server and for what is not Networked
    SETUP;
    const Entity e = ent_from(ctx, argc > 0 ? argv[0] : JS_NULL);
    const World& w = I->host->world();
    const Networked* n = w.alive(e) ? w.get<Networked>(e) : nullptr;
    return JS_NewInt32(ctx, n ? n->owner : 0);
}

NATIVE(netRequest) {  // (op, args, entity) -> {ok} | {mistake: {message, hint}}
    SETUP;
    const std::string op = arg_str(ctx, argc, argv, 0);
    Json args = argc > 1 ? I->to_json(argv[1]) : Json::object();
    if (args.is_null()) args = Json::object();
    const Entity e = ent_from(ctx, argc > 2 ? argv[2] : JS_NULL);
    JSValue o = JS_NewObject(ctx);
    const auto mistake = [&](const std::string& message, const std::string& hint) {
        JS_SetPropertyStr(ctx, o, "mistake", I->from_json(Json::object({{"message", message}, {"hint", hint}})));
    };
    // Opening a connection, and what reaches other machines: nothing of an untrusted project's tools. A test session
    // ("test") connects engines of this process only.
    if (op != "info" && op != "test") {
        if (auto refused = I->untrusted_refusal("net." + op, true)) {
            mistake(refused->first, refused->second);
            return o;
        }
    }
    auto done = I->host->net_request(op, args, e);
    if (done.ok())
        JS_SetPropertyStr(ctx, o, "ok", I->from_json(done.value()));
    else
        mistake(done.error().message, done.error().hint);
    return o;
}

// ---- WebSocket (fa/platform/websocket.h; the `websocket` object of the prelude) ---------------------------------------
namespace {

JSValue ws_error_object(Impl* I, std::string message, std::string hint, const char* code = "invalid") {
    return I->from_json(
        Json::object({{"error", Json::object({{"code", code}, {"message", message}, {"hint", hint}})}}));
}

// The bytes of an ArrayBuffer or a typed array, honouring byteOffset and byteLength (the prelude turns a DataView into a
// Uint8Array first). false: it is neither.
bool js_bytes(JSContext* ctx, JSValueConst v, std::string& out) {
    std::size_t off = 0, len = 0, per = 0;
    JSValue buf = JS_GetTypedArrayBuffer(ctx, v, &off, &len, &per);
    if (!JS_IsException(buf)) {
        std::size_t size = 0;
        const std::uint8_t* data = JS_GetArrayBuffer(ctx, &size, buf);
        bool ok = false;
        if (data && off + len <= size) {
            out.assign(reinterpret_cast<const char*>(data) + off, len);
            ok = true;
        } else if (!data) {
            JS_FreeValue(ctx, JS_GetException(ctx));
        }
        JS_FreeValue(ctx, buf);
        return ok;
    }
    JS_FreeValue(ctx, JS_GetException(ctx));
    std::size_t size = 0;
    const std::uint8_t* data = JS_GetArrayBuffer(ctx, &size, v);
    if (!data) {
        JS_FreeValue(ctx, JS_GetException(ctx));
        return false;
    }
    out.assign(reinterpret_cast<const char*>(data), size);
    return true;
}

JSValue js_buffer(JSContext* ctx, const std::string& bytes) {
    static const std::uint8_t kNone = 0;  // JS_NewArrayBufferCopy of nothing still needs a pointer
    return JS_NewArrayBufferCopy(ctx, bytes.empty() ? &kNone : reinterpret_cast<const std::uint8_t*>(bytes.data()),
                                 bytes.size());
}

}  // namespace

NATIVE(wsInfo) {  // () -> {supported, backend, reason}
    SETUP;
    WebSocketClient* c = I->host->websocket_client();
    return I->from_json(
        Json::object({{"supported", c && c->available()},
                      {"backend", c ? c->name() : std::string("none")},
                      {"reason", c ? c->unavailable_reason() : std::string("this run has no WebSocket client")}}));
}

NATIVE(
    wsOpen) {  // (url, {protocols, headers, timeout, maxMessageBytes}) -> {id} | {unavailable: reason} | {mistake: {message, hint}}
    SETUP;
    auto mistake = [&](std::string message, std::string hint) {
        return I->from_json(Json::object({{"mistake", Json::object({{"message", message}, {"hint", hint}})}}));
    };
    WebSocketClient* client = I->host->websocket_client();
    if (!client) return mistake("this run has no WebSocket client", "");
    if (auto refused =
            I->untrusted_refusal("websocket.connect()", dynamic_cast<MemoryWebSocketClient*>(client) == nullptr))
        return mistake(refused->first, refused->second);
    const NetworkPolicy none;
    PlatformServices* services = I->host->platform_services();
    auto checked = check_ws_url(arg_str(ctx, argc, argv, 0), services ? services->network() : none);
    if (!checked.ok()) return mistake(checked.error().message, checked.error().hint);
    if (!client->available()) return I->from_json(Json::object({{"unavailable", client->unavailable_reason()}}));
    if (I->websockets.size() >= Impl::kMaxWebSockets)
        return mistake("there are already " + std::to_string(Impl::kMaxWebSockets) + " WebSocket connections open",
                       "Close the ones you no longer use with ws.close(); a scene change closes them all.");
    const Json options = argc > 1 ? I->to_json(argv[1]) : Json::object();
    WebSocketRequest request;
    request.url = checked.value().url;
    if (options.is_object()) {
        if (auto it = options.find("protocols"); it != options.end() && it->is_array())
            for (const Json& p : *it)
                if (p.is_string()) request.subprotocols.push_back(p.get<std::string>());
        if (auto it = options.find("headers"); it != options.end() && it->is_object())
            for (auto h = it->begin(); h != it->end(); ++h)
                if (h.value().is_string()) request.headers.emplace_back(h.key(), h.value().get<std::string>());
        if (auto it = options.find("timeout"); it != options.end() && it->is_number())
            request.connectTimeoutSec = std::clamp(it->get<double>(), 0.5, 120.0);
        if (auto it = options.find("maxMessageBytes"); it != options.end() && it->is_number())
            request.maxMessageBytes = static_cast<std::size_t>(std::clamp(it->get<double>(), 1.0, 64.0 * 1024 * 1024));
    }
    // The handshake's rules for the headers and subprotocols, the same whatever the platform's client: a mistake throws here.
    if (auto url = ws::parse_url(request.url); url.ok()) {
        const std::uint8_t zeros[16] = {};
        if (auto head = ws::build_client_request(url.value(), ws::make_client_key(zeros), request.subprotocols,
                                                 request.headers);
            !head.ok())
            return mistake(head.error().message, head.error().hint);
    }
    auto connection = client->connect(std::move(request));
    if (!connection.ok()) return mistake(connection.error().message, connection.error().hint);
    const int id = I->nextWebSocketId++;
    I->websockets[id].ws = std::move(connection.value());
    return I->from_json(Json::object({{"id", id}}));
}

NATIVE(wsSend) {  // (id, binary, data, byteLength) -> true | {error: {code, message, hint}}
    SETUP;
    auto it = I->websockets.find(static_cast<int>(arg_num(ctx, argc, argv, 0, 0)));
    if (it == I->websockets.end())
        return ws_error_object(I, "the connection is closed", "Connect again to send.", "state");
    WebSocket& ws = *it->second.ws;
    if (ws.state() != WebSocketState::Open)
        return ws_error_object(I, std::string("the connection is ") + websocket_state_name(ws.state()),
                               "Send after the \"open\" event, and not after close().", "state");
    Result<void> sent;
    if (arg_bool(ctx, argc, argv, 1)) {
        std::string bytes;
        if (arg_num(ctx, argc, argv, 3, 0) > 0 && !js_bytes(ctx, argv[2], bytes))
            return ws_error_object(I, "the data is not an ArrayBuffer or a typed array", "");
        sent = ws.send_binary(bytes.data(), bytes.size());
    } else {
        sent = ws.send_text(arg_str(ctx, argc, argv, 2));
    }
    if (!sent.ok()) return ws_error_object(I, sent.error().message, sent.error().hint);
    return JS_TRUE;
}

NATIVE(wsClose) {  // (id, code, reason) -> true | {error}
    SETUP;
    auto it = I->websockets.find(static_cast<int>(arg_num(ctx, argc, argv, 0, 0)));
    if (it == I->websockets.end()) return JS_TRUE;
    const double code = arg_num(ctx, argc, argv, 1, 1000);
    const std::string reason = arg_str(ctx, argc, argv, 2);
    if (!(code >= 0 && code <= 65535) || !ws::close_code_app_may_send(static_cast<int>(code)))
        return ws_error_object(I, "the close code " + Json(code).dump() + " cannot be used",
                               "Use 1000 (normal) or a code from 3000 to 4999 that your server defines.");
    if (reason.size() > ws::kMaxCloseReasonBytes)
        return ws_error_object(I,
                               "the close reason is " + std::to_string(reason.size()) + " bytes; the most is " +
                                   std::to_string(ws::kMaxCloseReasonBytes),
                               "Shorten the reason.");
    if (auto closed = it->second.ws->close(static_cast<int>(code), reason); !closed.ok())
        return ws_error_object(I, closed.error().message, closed.error().hint);
    return JS_TRUE;
}

NATIVE(wsBuffered) {  // (id) -> bytes accepted by send and not yet handed to the network
    SETUP;
    auto it = I->websockets.find(static_cast<int>(arg_num(ctx, argc, argv, 0, 0)));
    return JS_NewFloat64(ctx, it == I->websockets.end() ? 0.0 : static_cast<double>(it->second.ws->buffered_amount()));
}

NATIVE(wsRelease) {  // (id): drops the connection at once (no event follows); 0 or no argument: every connection
    SETUP;
    const int id = static_cast<int>(arg_num(ctx, argc, argv, 0, 0));
    if (I->inbox.active())
        for (const auto& [open, entry] : I->websockets)
            if (id <= 0 || open == id) I->releasedSockets.insert(open);
    if (id <= 0) {
        I->websockets.clear();
        if (arg_bool(ctx, argc, argv, 1))  // a new test file: the scripted servers of the memory client go too
            if (auto* memory = dynamic_cast<MemoryWebSocketClient*>(I->host->websocket_client())) {
                memory->clear();
                memory->set_auto_accept(true);
                memory->refuse_next(0);
            }
    } else {
        I->websockets.erase(id);
    }
    return JS_UNDEFINED;
}

// The scripted server of the memory client (game.websocket in tests). op: "list", "accept", "refuse", "send", "close", "drop",
// "autoAccept", "refuseNext", "autoCloseReply", "reset".
NATIVE(wsTest) {  // (op, a, b, c, d) -> a result | {error: {message, hint}}
    SETUP;
    auto* memory = dynamic_cast<MemoryWebSocketClient*>(I->host->websocket_client());
    if (!memory)
        return ws_error_object(
            I, "game.websocket works with the memory WebSocket client, which tests and headless runs use",
            "This run talks to a real network client; use a test run (factoria test).");
    const std::string op = arg_str(ctx, argc, argv, 0);
    auto peer_of = [&](int arg, JSValue& failure) -> MemoryWebSocketClient::Peer* {
        const double index = arg_num(ctx, argc, argv, arg, -1);
        MemoryWebSocketClient::Peer* peer = index >= 0 && index < static_cast<double>(memory->peer_count())
                                                ? memory->peer(static_cast<std::size_t>(index))
                                                : nullptr;
        if (!peer)
            failure =
                ws_error_object(I,
                                "there is no connection number " + Json(index).dump() + " (the game made " +
                                    std::to_string(memory->peer_count()) + ")",
                                "Numbers start at 0, in the order of websocket.connect calls (reconnects count).");
        return peer;
    };
    if (op == "list") {
        JSValue list = JS_NewArray(ctx);
        for (std::size_t i = 0; i < memory->peer_count(); ++i) {
            MemoryWebSocketClient::Peer* p = memory->peer(i);
            JSValue o = JS_NewObject(ctx);
            JS_SetPropertyStr(ctx, o, "index", JS_NewFloat64(ctx, static_cast<double>(i)));
            JS_SetPropertyStr(ctx, o, "url", JS_NewStringLen(ctx, p->url.data(), p->url.size()));
            Json protocols = Json::array(), headers = Json::object();
            for (const std::string& s : p->subprotocols) protocols.push_back(s);
            for (const auto& [k, v] : p->headers) headers[k] = v;
            JS_SetPropertyStr(ctx, o, "protocols", I->from_json(protocols));
            JS_SetPropertyStr(ctx, o, "headers", I->from_json(headers));
            JS_SetPropertyStr(ctx, o, "open", JS_NewBool(ctx, p->open));
            JS_SetPropertyStr(ctx, o, "closed", JS_NewBool(ctx, p->closed));
            JS_SetPropertyStr(ctx, o, "closedByGame", JS_NewBool(ctx, p->clientClosed));
            JS_SetPropertyStr(ctx, o, "closeCode", JS_NewInt32(ctx, p->clientCloseCode));
            JS_SetPropertyStr(ctx, o, "closeReason",
                              JS_NewStringLen(ctx, p->clientCloseReason.data(), p->clientCloseReason.size()));
            JSValue received = JS_NewArray(ctx);
            std::uint32_t n = 0;
            for (const auto& r : p->received)
                JS_SetPropertyUint32(ctx, received, n++,
                                     r.binary ? js_buffer(ctx, r.data)
                                              : JS_NewStringLen(ctx, r.data.data(), r.data.size()));
            JS_SetPropertyStr(ctx, o, "received", received);
            JS_SetPropertyUint32(ctx, list, static_cast<std::uint32_t>(i), o);
        }
        return list;
    }
    if (op == "autoAccept") {
        memory->set_auto_accept(arg_bool(ctx, argc, argv, 1, true));
        return JS_TRUE;
    }
    if (op == "refuseNext") {
        memory->refuse_next(static_cast<int>(std::clamp(arg_num(ctx, argc, argv, 1, 1), 0.0, 1000.0)),
                            argc > 2 && !JS_IsUndefined(argv[2]) ? arg_str(ctx, argc, argv, 2)
                                                                 : "could not connect to the server");
        return JS_TRUE;
    }
    if (op == "reset") {
        memory->clear();
        memory->set_auto_accept(true);
        memory->refuse_next(0);
        return JS_TRUE;
    }
    JSValue failure = JS_UNDEFINED;
    MemoryWebSocketClient::Peer* peer = peer_of(1, failure);
    if (!peer) return failure;
    if (op == "accept") {
        const std::string protocol = arg_str(ctx, argc, argv, 2);
        if (!peer->accept(protocol))
            return ws_error_object(I, "the connection cannot be accepted now",
                                   "It was already accepted, closed, or the game did not offer the subprotocol \"" +
                                       protocol + "\".");
    } else if (op == "refuse") {
        peer->refuse(argc > 2 && !JS_IsUndefined(argv[2]) ? arg_str(ctx, argc, argv, 2)
                                                          : "the server refused the connection",
                     static_cast<int>(std::clamp(arg_num(ctx, argc, argv, 3, 0), 0.0, 999.0)));
    } else if (op == "send") {
        if (arg_bool(ctx, argc, argv, 2)) {
            std::string bytes;
            if (arg_num(ctx, argc, argv, 4, 0) > 0 && !js_bytes(ctx, argv[3], bytes))
                return ws_error_object(I, "the data is not an ArrayBuffer or a typed array", "");
            peer->send_binary(std::move(bytes));
        } else {
            peer->send_text(arg_str(ctx, argc, argv, 3));
        }
    } else if (op == "close") {
        peer->close(static_cast<int>(std::clamp(arg_num(ctx, argc, argv, 2, 1000), 0.0, 65535.0)),
                    arg_str(ctx, argc, argv, 3));
    } else if (op == "drop") {
        peer->drop(argc > 2 && !JS_IsUndefined(argv[2]) ? arg_str(ctx, argc, argv, 2) : "the connection was lost");
    } else if (op == "autoCloseReply") {
        peer->autoCloseReply = arg_bool(ctx, argc, argv, 2, true);
    } else {
        return ws_error_object(I, "unknown websocket test operation \"" + op + "\"", "");
    }
    return JS_TRUE;
}

// ---- i18n (fa/core/i18n.h; the `i18n` object of the prelude) -------------------------------------------------------------
NATIVE(i18nInfo) {  // {enabled, language, defaultLanguage, languages, names, systemLanguages}
    SETUP;
    const I18n* L = I->host->i18n();
    Json j = Json::object({{"enabled", L && L->enabled()},
                           {"language", ""},
                           {"defaultLanguage", ""},
                           {"languages", Json::array()},
                           {"names", Json::object()},
                           {"systemLanguages", Json::array()},
                           {"direction", "ltr"}});
    if (L && L->enabled()) {
        j["language"] = L->language();
        j["defaultLanguage"] = L->default_language();
        j["direction"] = L->rtl() ? "rtl" : "ltr";
        for (const std::string& code : L->languages()) {
            j["languages"].push_back(code);
            j["names"][code] = L->name(code);
        }
        // The player's languages only in a game with its own window: headless runs and tests must not depend on the machine.
        // None in a step of a match either: every machine must get the same answer.
        if (!I->inMatchStep && I->host->window()) {
            for (const std::string& tag : system_languages()) j["systemLanguages"].push_back(tag);
        } else if (!I->inMatchStep && I->inTestRun) {  // game.setSystemLanguages in a test
            for (const std::string& tag : I->testSystemLanguages) j["systemLanguages"].push_back(tag);
        }
    }
    return I->from_json(j);
}

NATIVE(i18nT) {  // (key, args) -> the string; the key itself when no table has it (warns once)
    SETUP;
    const std::string key = arg_str(ctx, argc, argv, 0);
    const I18n* L = I->host->i18n();
    if (!L) return JS_NewString(ctx, key.c_str());
    const Json args = argc > 1 ? I->to_json(argv[1]) : Json();
    const std::string text = L->t(key, args);
    return JS_NewStringLen(ctx, text.data(), text.size());
}

NATIVE(i18nNumber) {  // (value, decimals) -> the number in the current language; decimals < 0: as many as it has
    SETUP;
    const I18n* L = I->host->i18n();
    const double v = arg_num(ctx, argc, argv, 0);
    const int decimals = static_cast<int>(arg_num(ctx, argc, argv, 1));
    const std::string text = L ? L->number(v, decimals) : format_number(v, decimals, "");
    return JS_NewStringLen(ctx, text.data(), text.size());
}

NATIVE(i18nDuration) {  // (seconds, decimals) -> "1:23.4" in the current language
    SETUP;
    const I18n* L = I->host->i18n();
    const double v = arg_num(ctx, argc, argv, 0);
    const int decimals = static_cast<int>(arg_num(ctx, argc, argv, 1));
    const std::string text = L ? L->duration(v, decimals) : format_duration(v, decimals, "");
    return JS_NewStringLen(ctx, text.data(), text.size());
}

NATIVE(i18nHas) {
    SETUP;
    const I18n* L = I->host->i18n();
    return JS_NewBool(ctx, L && L->has(arg_str(ctx, argc, argv, 0)));
}

NATIVE(i18nGender) {  // (key) -> "f", "m", "n" or ""
    SETUP;
    const I18n* L = I->host->i18n();
    const std::string gender = L ? L->gender(arg_str(ctx, argc, argv, 0)) : std::string();
    return JS_NewStringLen(ctx, gender.data(), gender.size());
}

NATIVE(i18nSet) {  // (language) -> "" when done, else why not
    SETUP;
    return JS_NewString(ctx, I->host->set_language(arg_str(ctx, argc, argv, 0)).c_str());
}

// ---- test helpers -------------------------------------------------------------------------------------------------
NATIVE(testLoad) {
    SETUP;
    std::string path = arg_str(ctx, argc, argv, 0);
    if (path.empty()) path = W.scene_path();
    Json props;
    const bool hasProps = argc > 1 && !JS_IsUndefined(argv[1]) && !JS_IsNull(argv[1]);
    if (hasProps) {
        props = I->to_json(argv[1]);
        if (!props.is_object())
            return JS_NewString(ctx, ("game.load(path, props): props must be a plain object like { level: 3 }, got " +
                                      describe_json_value(props))
                                         .c_str());
    }
    std::string err = hasProps ? I->host->load_scene_now_with_props(path, props) : I->host->load_scene_now(path);
    if (!err.empty()) return JS_NewString(ctx, err.c_str());
    I->after_test_load();
    return JS_NewString(ctx, "");
}

NATIVE(testStorageText) {
    SETUP;
    if (argc > 0 && JS_IsString(argv[0]))
        I->storageTextHook = arg_str(ctx, argc, argv, 0);
    else
        I->storageTextHook.reset();
    I->storage = Json::object();
    I->storageLoaded = false;
    return JS_UNDEFINED;
}

NATIVE(testLoadJson) {
    SETUP;
    Json scene = argc > 0 ? I->to_json(argv[0]) : Json(nullptr);
    if (!scene.is_object())
        return JS_NewString(
            ctx, "game.loadJson(scene) expects a scene object like { format: \"factoria.scene/1\", entities: [...] }");
    Json props;
    const bool hasProps = argc > 1 && !JS_IsUndefined(argv[1]) && !JS_IsNull(argv[1]);
    if (hasProps) {
        props = I->to_json(argv[1]);
        if (!props.is_object())
            return JS_NewString(ctx,
                                ("game.loadJson(scene, props): props must be a plain object like { level: 3 }, got " +
                                 describe_json_value(props))
                                    .c_str());
    }
    std::string err = hasProps ? I->host->load_scene_json_now_with_props(scene, "game.loadJson", props)
                               : I->host->load_scene_json_now(scene, "game.loadJson");
    if (!err.empty()) return JS_NewString(ctx, err.c_str());
    I->after_test_load();
    return JS_NewString(ctx, "");
}

NATIVE(testTouch) {  // (kind 0 begin|1 move|2 end, id, x, y)
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    auto id = static_cast<std::uint64_t>(arg_num(ctx, argc, argv, 1, 1));
    Vec2 p{static_cast<float>(arg_num(ctx, argc, argv, 2)), static_cast<float>(arg_num(ctx, argc, argv, 3))};
    Input& in = I->host->input();
    if (kind == 0)
        in.on_touch_begin(id, p);
    else if (kind == 1)
        in.on_touch_move(id, p);
    else
        in.on_touch_end(id);
    return JS_UNDEFINED;
}

NATIVE(
    testPad) {  // (kind 0 press|1 release|2 axis|3 connect|4 disconnect|5 set the pad type|6 validate a pad type, index, name, value, info)
    SETUP;
    int kind = static_cast<int>(arg_num(ctx, argc, argv, 0));
    int i = 0;
    JSValue exc = JS_UNDEFINED;
    if (!pad_index(ctx, argc, argv, 1, i, exc)) return exc;
    Input& in = I->host->input();
    std::string name = arg_str(ctx, argc, argv, 2);
    if (kind == 0 || kind == 1) {
        GamepadButton b{};
        if (!pad_button(ctx, name, b, exc)) return exc;
        in.on_gamepad_button(i, b, kind == 0);
    } else if (kind == 2) {
        GamepadAxis a{};
        if (!pad_axis_name(ctx, name, a, exc)) return exc;
        if (argc < 4 || !JS_IsNumber(argv[3]))
            return throw_err(ctx, "game.gamepad(" + std::to_string(i) + ").axis('" + name +
                                      "', value): value must be a number (-1..1, triggers 0..1)");
        in.on_gamepad_axis(i, a, static_cast<float>(arg_num(ctx, argc, argv, 3)));
    } else if (kind == 6) {  // only checks that `name` is a pad family
        GamepadType t{};
        if (!gamepad_type_from_name(name, t))
            return throw_err(ctx, "game.gamepad(" + std::to_string(i) + ").connect: unknown pad type '" + name + "'. " +
                                      did_you_mean(name, gamepad_type_names()));
    } else if (kind == 5) {
        GamepadType t{};
        if (!gamepad_type_from_name(name, t))
            return throw_err(ctx, "game.gamepad(" + std::to_string(i) + ").setType: unknown pad type '" + name + "'. " +
                                      did_you_mean(name, gamepad_type_names()));
        in.set_gamepad_type(i, t);         // first: a pad that is announced by this call carries its type
        in.on_gamepad_connected(i, true);  // a type only means something for a pad that is there
    } else {
        if (kind == 3 && argc > 4 && JS_IsObject(argv[4])) {  // connect(info): who the pad is, before it is announced
            const Json j = I->to_json(argv[4]);
            GamepadInfo info = in.gamepad_info(i);
            if (j.contains("name")) info.name = j["name"].get<std::string>();
            if (j.contains("vendor")) info.vendor = std::uint16_t(j["vendor"].get<int>());
            if (j.contains("product")) info.product = std::uint16_t(j["product"].get<int>());
            if (j.contains("type")) gamepad_type_from_name(j["type"].get<std::string>(), info.type);
            info.id =
                j.contains("id") ? j["id"].get<std::string>() : std::string();  // empty: made from the ids and the name
            if (info.id.empty() && (j.contains("name") || j.contains("vendor") || j.contains("product")))
                info.id = make_gamepad_id(info.vendor, info.product, info.name.empty() ? "Gamepad" : info.name, "");
            if (info.id.empty()) info.id = in.gamepad_info(i).id;
            in.set_gamepad_info(i, std::move(info));
            if (j.contains("canRumble") && j["canRumble"].is_boolean())
                in.set_gamepad_rumble_support(i, j["canRumble"].get<bool>(),
                                              "this test pad was connected without canRumble: true");
        }
        in.on_gamepad_connected(i, kind == 3);
    }
    return JS_UNDEFINED;
}

NATIVE(testText) {  // (codePoint): one typed character, as the keyboard would send it
    SETUP;
    I->host->input().on_text(static_cast<std::uint32_t>(arg_num(ctx, argc, argv, 0)));
    return JS_UNDEFINED;
}

// ---- the date and the app's life ------------------------------------------------------------------------------------
NATIVE(
    today) {  // (source 0 device | 1 guarded | 2 validator) -> [year, month, day, weekday, utcOffsetMinutes, hour, minute, second, utcYear, utcMonth, utcDay, status]
    SETUP;
    const int code = static_cast<int>(arg_num(ctx, argc, argv, 0, 0));
    const ClockSource source = code == 1   ? ClockSource::Guarded
                               : code == 2 ? ClockSource::Validator
                                           : ClockSource::Device;
    const TodayReading reading = I->owner->today(source);
    const CalendarDate& d = reading.date;
    const CalendarDate u = d.utc();
    JSValue a = array_of(ctx, {double(d.year), double(d.month), double(d.day), double(d.weekday()),
                               double(d.utcOffsetMinutes), double(d.hour), double(d.minute), double(d.second),
                               double(u.year), double(u.month), double(u.day)});
    JS_SetPropertyUint32(ctx, a, 11, JS_NewString(ctx, reading.status.c_str()));
    return a;
}

NATIVE(testAdvanceClock) {  // (seconds): "" when done, else the teaching error
    SETUP;
    return JS_NewString(ctx, I->owner->advance_clock(arg_num(ctx, argc, argv, 0)).c_str());
}

NATIVE(testRebootClock) {
    SETUP;
    I->owner->reboot_clock();
    return JS_UNDEFINED;
}

NATIVE(testSetDate) {  // (iso, utcOffsetMinutes | undefined): "" when set, else the teaching error
    SETUP;
    std::optional<int> offset;
    if (argc > 1 && JS_IsNumber(argv[1])) offset = static_cast<int>(arg_num(ctx, argc, argv, 1));
    return JS_NewString(ctx, I->owner->set_date(arg_str(ctx, argc, argv, 0), offset).c_str());
}

NATIVE(appState) {  // [focused, suspended]
    SETUP;
    JSValue a = JS_NewArray(ctx);
    JS_SetPropertyUint32(ctx, a, 0, JS_NewBool(ctx, I->owner->app_focused()));
    JS_SetPropertyUint32(ctx, a, 1, JS_NewBool(ctx, I->owner->app_suspended()));
    return a;
}

NATIVE(testAppEvent) {  // (0 suspend, 1 resume, 2 focus, 3 blur)
    SETUP;
    const int kind = static_cast<int>(arg_num(ctx, argc, argv, 0, 0));
    static const ScriptSystem::AppLifecycle events[] = {
        ScriptSystem::AppLifecycle::Suspend, ScriptSystem::AppLifecycle::Resume, ScriptSystem::AppLifecycle::Focus,
        ScriptSystem::AppLifecycle::Blur};
    if (kind >= 0 && kind < 4) I->owner->app_event(events[kind]);
    return JS_UNDEFINED;
}

// (kind 0 scene preload | 1 assets | 2 async scene load, path | [paths], props? (1: the load's options)) -> {id} |
// {mistake: {message, hint}}
NATIVE(preloadStart) {
    SETUP;
    const double k = arg_num(ctx, argc, argv, 0, 0);
    const int kind = k == 1 ? 1 : k == 2 ? 2 : 0;
    std::vector<std::string> paths;
    if (kind == 1) {
        Json list = argc > 1 ? I->to_json(argv[1]) : Json::array();
        if (list.is_array())
            for (const Json& p : list) paths.push_back(p.is_string() ? p.get<std::string>() : std::string());
    } else {
        paths.push_back(arg_str(ctx, argc, argv, 1));
    }
    if (const std::string_view why = client_refusal(*I); kind == 2 && !why.empty())
        return throw_err(ctx, "scene.load: " + std::string(why));
    std::optional<Json> props;
    if (kind != 0 && argc > 2 && !JS_IsUndefined(argv[2]) && !JS_IsNull(argv[2])) props = I->to_json(argv[2]);
    Result<int> r = I->host->background_load_start(kind, paths, props ? &*props : nullptr);
    JSValue o = JS_NewObject(ctx);
    if (!r.ok()) {
        JS_SetPropertyStr(ctx, o, "mistake",
                          I->from_json(Json::object({{"message", r.error().message}, {"hint", r.error().hint}})));
        return o;
    }
    if (kind == 2) {
        ++I->sceneLoadsStarted;
        I->readingSceneLoads.insert(r.value());
    }
    JS_SetPropertyStr(ctx, o, "id", JS_NewInt32(ctx, r.value()));
    return o;
}

NATIVE(
    generateActive) {  // (count): how many tilemap.generate generations and level.assemble assemblies the script side advances; 0 stops the per-frame generateTick
    SETUP;
    I->generateJobs = static_cast<int>(arg_num(ctx, argc, argv, 0, 0));
    return JS_UNDEFINED;
}

NATIVE(preloadRelease) {  // (id): stops a background load, or gives a finished one's files back
    SETUP;
    const int id = static_cast<int>(arg_num(ctx, argc, argv, 0, 0));
    I->host->background_load_cancel(id);
    I->readingSceneLoads.erase(id);
    return JS_UNDEFINED;
}

NATIVE(testDiskReads) {  // () -> files read from disk so far
    SETUP;
    return JS_NewFloat64(ctx, static_cast<double>(fs::disk_reads()));
}

NATIVE(testAppReset) {
    SETUP;
    I->owner->reset_app_state();
    return JS_UNDEFINED;
}

NATIVE(testStep) {
    SETUP;
    int n = static_cast<int>(arg_num(ctx, argc, argv, 0, 1));
    if (n < 0 || n > 1000000) return throw_err(ctx, "game.step(frames): frames must be between 0 and 1000000");
    // The watchdog mostly fires inside the behaviours a frame runs, and each of those calls ends quietly when the time
    // that ran out is the test's. Check between frames so a test over its limit stops here instead of stepping on.
    for (int i = 0; i < n; ++i) {
        I->host->step_frames(1);
        if (I->check_interrupt()) return throw_interrupted(ctx);
    }
    return JS_UNDEFINED;
}

NATIVE(testScreenshot) {
    SETUP;
    std::string err;
    // It writes a PNG into the project. A test of an untrusted project may keep its pictures in the scratch folder `.factoria/` (the
    // examples' screenshot tests do) and nowhere else: a picture over an asset of the project is a write the test was not granted.
    // The path is resolved the way every write is (links of the existing part followed, the result inside the project): a
    // `.factoria` that is a link to another folder resolves to that folder and is refused, and the host gets the resolved spelling,
    // not the text the test wrote. The save folder `.factoria/save/` is not a place for pictures either.
    std::string path = arg_str(ctx, argc, argv, 0);
    if (auto refused = I->untrusted_refusal("game.screenshot()", true)) {
        std::string why = "Only a path under .factoria/ is allowed (not .factoria/save/).";
        auto resolved = fs::resolve_for_write(path, fs::WriteRoot::Project, false, fs::ManagedFolders::Allow);
        bool ok = false;
        if (resolved) {
            const std::string spelling = fs::project_spelling(*resolved);
            // Windows and macOS volumes ignore case by default: `.Factoria/SAVE/x` is the save folder there
            std::string folded = spelling;
#if defined(_WIN32) || defined(__APPLE__)
            for (char& c : folded)
                if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
#endif
            ok = folded.rfind(".factoria/", 0) == 0 && folded != ".factoria/save" &&
                 folded.rfind(".factoria/save/", 0) != 0;
            if (ok) path = spelling;
        } else {
            why += " " + resolved.error().message;
        }
        if (!ok) return JS_NewString(ctx, (refused->first + " " + why + " " + refused->second).c_str());
    } else if (auto w = fs::resolve_for_write(path, fs::WriteRoot::Project, true,
                                              fs::ManagedFolders::AllowExceptAiConfig);
               !w && w.error().message.find("(code: managed_path_denied)") !=
                         std::string::npos) {  // no code writes what decides what an AI tool may run
        return JS_NewString(ctx, ("game.screenshot(): " + w.error().message + ". " + w.error().hint).c_str());
    }
    bool shot = false;
    {
        const ScriptSystem::Impl::EngineWork work(*I);  // the frame it draws is not the script's
        shot = I->host->screenshot_simulated(path, arg_num(ctx, argc, argv, 1, 1.0), arg_str(ctx, argc, argv, 2), &err);
    }
    if (!shot) return JS_NewString(ctx, err.empty() ? "screenshot failed" : err.c_str());
    return JS_NewString(ctx, "");
}

NATIVE(testState) {
    SETUP;
    CommandResult r = I->run_command("game.state", Json::object());  // {read}: every set has it
    if (r.ok) return I->from_json(r.result);
    Json j = Json::object();
    j["scene"] = W.scene_path();
    j["frame"] = W.frame();
    j["time"] = W.time();
    Json ents = Json::array();
    for (Entity e : W.entities())
        if (W.parent(e).is_null()) ents.push_back(entity_to_json(W, e));
    j["entities"] = std::move(ents);
    return I->from_json(j);
}

NATIVE(resetInput) {
    SETUP;
    Input& in = I->host->input();
    in.clear_action_overrides();
    in.release_all();  // also unplugs the gamepads
    double dz = 0.2;   // a test that changed input.deadzone starts the next one from the project's value
    Json ps = I->host->project_settings();
    if (ps.is_object() && ps.contains("input") && ps["input"].is_object()) {
        auto it = ps["input"].find("deadzone");
        if (it != ps["input"].end() && it->is_number()) dz = it->get<double>();
    }
    in.set_gamepad_deadzone(static_cast<float>(dz));
    I->host->reset_simulated_headset();
    W.set_safe_insets({});  // a test that pretended to be a notched phone starts the next one on a plain screen
    in.reset_options();  // a test that rebound an action, hid the cursor or showed the keyboard starts the next one clean
    return JS_UNDEFINED;
}

NATIVE(pumpJobs) {
    SETUP;
    I->run_jobs();
    if (I->check_interrupt())
        return throw_interrupted(ctx);  // an async test over its limit (run_jobs stopped its body)
    return JS_UNDEFINED;
}

struct Reg {
    const char* name;
    JSCFunction* fn;
    int argc;
};

#define R(n, a) {#n, n_##n, a}
const Reg kRegs[] = {
    R(log, 2),
    R(reportError, 3),
    R(guardBegin, 2),
    R(guardEnd, 0),
    R(nowMs, 0),
    R(sourceCaret, 3),
    R(logSeq, 0),
    R(deprecated, 1),
    R(logErrors, 1),
    R(forgetLoggedErrors, 0),
    R(watchdogCuts, 1),
    R(types, 0),
    R(timeInfo, 0),
    R(integrity, 0),
    R(secureSeed, 0),
    R(tamper, 2),
    R(testSpeedVerdict, 3),
    R(setTimeScale, 1),
    R(feelDo, 2),
    R(feelCancel, 1),
    R(feelSet, 2),
    R(feelInfo, 1),
    R(alive, 1),
    R(pendingDestroy, 1),
    R(idOf, 1),
    R(destroyedId, 1),
    R(find, 1),
    R(findAll, 1),
    R(findByTag, 1),
    R(entities, 0),
    R(tags, 1),
    R(setTags, 2),
    R(hasTag, 2),
    R(addTag, 2),
    R(removeTag, 2),
    R(setId, 2),
    R(getName, 1),
    R(setName, 2),
    R(getActive, 1),
    R(setActive, 2),
    R(activeInHierarchy, 1),
    R(destroy, 1),
    R(parent, 1),
    R(children, 1),
    R(setParent, 4),
    R(worldPos, 1),
    R(absolutePos, 1),
    R(worldOrigin, 0),
    R(followsOrigin, 1),
    R(setWorldPos, 2),
    R(entityJson, 3),
    R(spawn, 3),
    R(spawnPrefab, 4),
    R(behaviour, 1),
    R(interpTeleport, 1),
    R(isGrounded, 2),
    R(hasComp, 2),
    R(hasCompT, 2),
    R(compType, 1),
    R(addComp, 3),
    R(removeComp, 2),
    R(compNames, 1),
    R(compJson, 2),
    R(patchComp, 3),
    R(fget, 3),
    R(fgetn, 4),
    R(fsetn, 5),
    R(fset, 4),
    R(emit, 3),
    R(scenePath, 0),
    R(sceneGeneration, 0),
    R(requestScene, 2),
    R(sceneProps, 0),
    R(rngFloat, 0),
    R(rngRange, 2),
    R(rngInt, 2),
    R(rngChance, 1),
    R(rngSeed, 1),
    R(inAction, 2),
    R(inConsume, 1),
    R(inAxis, 2),
    R(inVector, 4),
    R(inKey, 2),
    R(inMouse, 0),
    R(inMouseButton, 2),
    R(inTouches, 0),
    R(inSetAction, 2),
    R(inClearOverrides, 0),
    R(inValue, 1),
    R(inPad, 3),
    R(inDeadzone, 1),
    R(testPad, 5),
    R(inText, 0),
    R(inComposition, 1),
    R(inActions, 0),
    R(inBindings, 1),
    R(inRebind, 2),
    R(inResetBindings, 1),
    R(inLastPressed, 0),
    R(inPlayerRead, 6),
    R(inPlayerDevice, 2),
    R(inPlayerBindings, 3),
    R(inPlayerRebind, 4),
    R(inPlayerReset, 2),
    R(inPlayerLastPressed, 1),
    R(inPlayerData, 2),
    R(inKeySchemes, 1),
    R(inLastDevice, 0),
    R(inPadType, 1),
    R(inPadInfo, 1),
    R(inButtonName, 2),
    R(inCursor, 2),
    R(windowInfo, 0),
    R(windowMonitors, 0),
    R(windowSet, 3),
    R(testText, 1),
    R(inVibrate, 1),
    R(playableEnd, 1),
    R(playableInstall, 0),
    R(inRumble, 4),
    R(inStopRumble, 1),
    R(inHaptic, 4),
    R(inStopHaptics, 1),
    R(xrState, 0),
    R(xrRoom, 0),
    R(xrWantRoom, 0),
    R(xrAnchors, 0),
    R(xrAnchorRequest, 9),
    R(xrPermission, 1),
    R(xrPose, 1),
    R(xrHand, 1),
    R(xrGrabber, 1),
    R(xrMover, 0),
    R(xrJoint, 2),
    R(xrJointNames, 0),
    R(inPadCanRumble, 1),
    R(screenInsets, 0),
    R(testSafeInsets, 4),
    R(testSafeProfile, 1),
    R(testBack, 0),
    R(testQuit, 1),
    R(quitCancel, 0),
    R(inTestRun, 0),
    R(untrustedNow, 0),
    R(callUntrusted, 2),
    R(testCloseWindow, 0),
    R(clipboardSupported, 0),
    R(clipboardGet, 0),
    R(clipboardSet, 1),
    R(clipboardReset, 0),
    R(testSystemLanguages, 1),
    R(testVibrations, 0),
    R(testPlayableEvents, 0),
    R(testRumbles, 0),
    R(testHaptics, 0),
    R(testRumbleState, 1),
    R(inKeyEvent, 2),
    R(inMouseMove, 2),
    R(inMouseEvent, 2),
    R(inWheel, 1),
    R(audioPlay, 11),
    R(audioVariantPath, 3),
    R(audioStop, 1),
    R(audioActiveVoices, 0),
    R(audioTakeEnded, 0),
    R(audioStopAll, 0),
    R(captionAdd, 4),
    R(captionClear, 0),
    R(captionList, 0),
    R(audioMusic, 4),
    R(audioMusicLayers, 4),
    R(audioSetLayer, 3),
    R(audioLayerNames, 0),
    R(audioSetVoiceVolume, 3),
    R(audioStopMusic, 1),
    R(audioVolume, 2),
    R(audioGetVolume, 1),
    R(audioLog, 1),
    R(audioBusVolume, 3),
    R(audioBusLowpass, 3),
    R(audioBusReverb, 3),
    R(audioBusDuck, 5),
    R(audioBusState, 1),
    R(audioSnapshot, 2),
    R(audioSnapshots, 0),
    R(audioFxReset, 0),
    R(raycast2d, 7),
    R(raycast2dAll, 8),
    R(navFindTilePath, 1),
    R(navFindTilePaths, 1),
    R(navGridPaths, 3),
    R(navGridNew, 7),
    R(navGridSet, 4),
    R(navGridFill, 2),
    R(navGridGet, 3),
    R(navGridVersion, 1),
    R(navGridPath, 4),
    R(navFlowNew, 3),
    R(navFlowDist, 3),
    R(navFlowStep, 3),
    R(navFlowPath, 3),
    R(tileVersion, 1),
    R(shapeCast2d, 8),
    R(isTouching, 5),
    R(particlesBurst, 2),
    R(animCall, 4),
    R(musicCall, 3),
    R(spriteAnimCall, 4),
    R(textRevealCall, 2),
    R(tileGet, 3),
    R(tileSet, 4),
    R(tileLogicAt, 3),
    R(tileLogicSet, 4),
    R(tileDims, 1),
    R(tileCellAt, 3),
    R(tileCellToWorld, 3),
    R(tilePaintTerrain, 4),
    R(tileRetile, 1),
    R(tileTerrainAt, 3),
    R(measureText, 11),
    R(markupProblems, 1),
    R(overflowed, 1),
    R(textScale, 0),
    R(setTextScale, 1),
    R(uiScale, 0),
    R(setUiScale, 1),
    R(uiMirrorRtl, 0),
    R(setUiMirrorRtl, 1),
    R(speak, 2),
    R(stopSpeaking, 0),
    R(speechAvailable, 0),
    R(spokenLog, 1),
    R(uiState, 0),
    R(uiFocus, 1),
    R(uiDragState, 0),
    R(uiSetDropTarget, 2),
    R(uiSetDragImage, 1),
    R(uiCancelDrag, 0),
    R(uiTooltipShow, 3),
    R(uiTooltipHide, 0),
    R(uiTooltipView, 0),
    R(uiTooltipDelay, 0),
    R(uiSetTooltipDelay, 1),
    R(uiSetTooltipFn, 2),
    R(uiSetWorldTooltipFn, 1),
    R(uiWidgetAt, 2),
    R(uiSetPointer, 3),
    R(uiPointerState, 0),
    R(uiLayout, 0),
    R(textureSize, 1),
    R(renderCapture, 3),
    R(renderCaptureWorld, 6),
    R(renderFromPng, 1),
    R(renderPng, 1),
    R(renderDestroy, 1),
    R(bounds, 1),
    R(screenRect, 1),
    R(uiUnclickable, 1),
    R(uiAim, 1),
    R(overlapCircle, 4),
    R(overlapBox, 5),
    R(physicsApply, 5),
    R(physicsForceAt, 7),
    R(physicsSleeping, 1),
    R(cameraMain, 0),
    R(cameraAll, 0),
    R(cameraAt, 2),
    R(screenRay, 3),
    R(worldToScreen, 4),
    R(screenToWorld, 4),
    R(debugDraw, 8),
    R(quit, 0),
    R(project, 0),
    R(screenSize, 0),
    R(notices, 0),
    R(autoplayPhase, 2),
    R(platform, 0),
    R(accessibility, 0),
    R(testAccessibility, 4),
    R(deviceInfo, 0),
    R(testDevice, 1),
    R(renderScaleGet, 0),
    R(renderStatsNow, 0),
    R(renderScaleSet, 1),
    R(upscalerGet, 0),
    R(upscalerSet, 1),
    R(lowResGet, 0),
    R(lowResSet, 1),
    R(screenGet, 0),
    R(screenSet, 1),
    R(dynamicResolutionGet, 0),
    R(dynamicResolutionSet, 1),
    R(graphicsPreset, 1),
    R(graphicsDetect, 0),
    R(storageGet, 2),
    R(storageIsEncrypted, 1),
    R(storageSet, 6),
    R(storageSetAsync, 6),
    R(storageCloudName, 1),
    R(storageFileText, 1),
    R(storageRestore, 3),
    R(storagePeekCloud, 2),
    R(storageTooDeep, 1),
    R(storageSize, 1),
    R(storageRemove, 1),
    R(storageKeys, 0),
    R(storageClear, 0),
    R(storageCorrupt, 0),
    R(storageProblems, 0),
    R(storageResetProtection, 1),
    R(testStorageText, 1),
    R(callCommand, 2),
    R(reportProgress, 1),
    R(commands, 0),
    R(capabilitiesCheck, 2),
    R(testCapabilities, 1),
    R(testWideCapabilities, 1),
    R(projectTrusted, 0),
    R(trustHow, 0),
    R(pluginList, 0),
    R(pluginCall, 3),
    R(platformStart, 2),
    R(wsInfo, 0),
    R(wsOpen, 2),
    R(wsSend, 4),
    R(wsClose, 3),
    R(wsBuffered, 1),
    R(wsRelease, 2),
    R(wsTest, 5),
    R(platformInfo, 0),
    R(i18nInfo, 0),
    R(i18nT, 2),
    R(i18nNumber, 2),
    R(i18nDuration, 2),
    R(i18nHas, 1),
    R(i18nGender, 1),
    R(i18nSet, 1),
    R(testLoad, 2),
    R(testLoadJson, 2),
    R(testTouch, 4),
    R(testStep, 1),
    R(today, 1),
    R(testSetDate, 1),
    R(testAdvanceClock, 1),
    R(testRebootClock, 0),
    R(appState, 0),
    R(testAppEvent, 1),
    R(testAppReset, 0),
    R(netRole, 0),
    R(netStatus, 0),
    R(inMatchStep, 0),
    R(netOwns, 1),
    R(netOwner, 1),
    R(netRequest, 3),
    R(preloadStart, 3),
    R(preloadRelease, 1),
    R(generateActive, 1),
    R(testDiskReads, 0),
    R(testScreenshot, 3),
    R(testState, 0),
    R(pumpJobs, 0),
    R(resetInput, 0),
};
#undef R

// The natives of a feature a profile can leave out. One macro per feature, one row per native: X(native, argc, api, Feature).
// The real function of a row is named only by the array of its group below, and that array only by install_natives() under
// feature_on(): in a build that fixes a profile without the feature the array, the n_<native> functions and everything only they
// reach are dropped by the linker (a table of function pointers would keep them all alive), and the row still gives the stub its
// name. A new native of a feature: add its row here, never to kRegs.
#define FA_NATIVES_PHYSICS3D(X)                                                                                        \
    X(raycast3d, 10, "physics.raycast3d()", Physics3D)                                                                 \
    X(raycast3dAll, 11, "physics.raycast3dAll()", Physics3D)                                                           \
    X(shapeCast3d, 10, "physics.shapeCast() with 3D vectors", Physics3D)                                               \
    X(overlapSphere, 5, "physics.overlapSphere()", Physics3D)                                                          \
    X(moveCharacter, 4, "physics.moveCharacter()", Physics3D)                                                          \
    X(navFindPath, 1, "nav.findPath()", Physics3D)                                                                     \
    X(navFindPaths, 1, "nav.findPaths()", Physics3D)                                                                   \
    X(navBake, 1, "nav.bake()", Physics3D)
#define FA_NATIVES_MESH3D(X)                                                                                           \
    X(meshCreate, 2, "mesh.create()", Mesh3D)                                                                          \
    X(meshUpdate, 3, "mesh.update()", Mesh3D)                                                                          \
    X(meshDestroy, 1, "mesh.destroy()", Mesh3D)                                                                        \
    X(meshInfo, 1, "mesh.info()", Mesh3D)                                                                              \
    X(meshList, 0, "mesh.list()", Mesh3D)                                                                              \
    X(meshSave, 2, "mesh.save()", Mesh3D)

#define FA_NATIVE_REG(n, a, api, f) {#n, n_##n, a},
const Reg kPhysics3dRegs[] = {FA_NATIVES_PHYSICS3D(FA_NATIVE_REG)};
const Reg kMesh3dRegs[] = {FA_NATIVES_MESH3D(FA_NATIVE_REG)};
#undef FA_NATIVE_REG

#define FA_NATIVE_ROW(n, a, api, f) {#n, Feature::f, api},
const ScriptNativeFeature kFeatureNatives[] = {FA_NATIVES_PHYSICS3D(FA_NATIVE_ROW) FA_NATIVES_MESH3D(FA_NATIVE_ROW)};
#undef FA_NATIVE_ROW

// What a native a profile left out does: it throws the teaching error. `magic` is the row of kFeatureNatives.
JSValue n_feature_unavailable(JSContext* ctx, JSValueConst, int, JSValueConst*, int magic, JSValueConst*) {
    const ScriptNativeFeature& row = kFeatureNatives[static_cast<std::size_t>(magic)];
    const std::string api(row.api);
    return throw_long(ctx, feature_unavailable_error(api, row.feature, "the call to " + api).to_string());
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// Natives that reach outside the simulation, while snapshots record (script_inbox.h): a replay that makes the same call at
// the same fixed step is told what the first one was told, and nothing is sent, written or started a second time.
// ---------------------------------------------------------------------------------------------------------------------
namespace {

constexpr std::string_view kRecorded[] = {"callCommand",  // (only the commands that leave the game, leaves_game())
                                          "netRequest",
                                          "platformStart",
                                          "platformInfo",
                                          "pluginCall",
                                          "playableEnd",
                                          "playableInstall",
                                          "wsInfo",
                                          "wsOpen",
                                          "wsSend",
                                          "wsClose",
                                          "wsBuffered",
                                          "preloadStart",
                                          "storageGet",
                                          "storageIsEncrypted",
                                          "storageSize",
                                          "storageKeys",
                                          "storageCorrupt",
                                          "storageProblems",
                                          "storageFileText",
                                          "storagePeekCloud",
                                          "storageSet",
                                          "storageSetAsync",
                                          "storageRemove",
                                          "storageClear",
                                          "storageRestore",
                                          "storageResetProtection",
                                          "clipboardSupported",
                                          "clipboardGet",
                                          "clipboardSet",
                                          "today",
                                          "nowMs"};

// Performed every time, and the answer of a step played again is the first one: what a script saw of the audio, which
// does not go back in time with the game.
constexpr std::string_view kObserved[] = {"audioPlay", "audioSetVoiceVolume", "audioActiveVoices", "audioTakeEnded"};

// The commands a script may call that write files, or that answer through the platform, besides platform.* and those
// that need more than reading and changing the game.
constexpr std::string_view kWritingCommands[] = {"anim.filmstrip",
                                                 "anim3d.preview",
                                                 "assets.contact_sheet",
                                                 "assets.preview_in_scene",
                                                 "assets.preview_sheet",
                                                 "assets.spectrogram",
                                                 "audio.render",
                                                 "game.screenshot",
                                                 "game.screenshot_diff",
                                                 "model.bake_maps",
                                                 "model.compare_reference",
                                                 "model.preview",
                                                 "play.auto",
                                                 "skin3d.preview",
                                                 "vfx.filmstrip"};

// Whether a command does something outside the game, which playing a step again must not repeat. The others change the
// game itself: they are part of the step.
bool leaves_game(ScriptSystem::Impl& I, std::string_view command) {
    const CommandInfo* info = I.host->commands().info(command);
    if (!info) return false;  // refused alike both times
    // platform.* and xr.* talk to a service or a device outside the game: a step played again is told what they answered.
    return !capability_sets::changes_state().has_all(info->capabilities) || command.starts_with("platform.") ||
           command.starts_with("xr.") || std::ranges::find(kWritingCommands, command) != std::end(kWritingCommands);
}

std::string stringify(JSContext* ctx, JSValueConst value) {
    std::string out;
    JSValue text = JS_JSONStringify(ctx, value, JS_UNDEFINED, JS_UNDEFINED);
    if (JS_IsException(text)) {
        JS_FreeValue(ctx, JS_GetException(ctx));
    } else if (!JS_IsUndefined(text)) {
        size_t len = 0;
        if (const char* s = JS_ToCStringLen(ctx, &len, text)) {
            out.assign(s, len);
            JS_FreeCString(ctx, s);
        }
    }
    JS_FreeValue(ctx, text);
    return out;
}

// FNV-1a over the native's row and its arguments.
std::uint64_t call_key(ScriptSystem::Impl& I, int row, int argc, JSValueConst* argv) {
    std::uint64_t h = 14695981039346656037ull;
    auto mix = [&h](const void* data, std::size_t size) {
        const auto* p = static_cast<const std::uint8_t*>(data);
        for (std::size_t i = 0; i < size; ++i) h = (h ^ p[i]) * 1099511628211ull;
    };
    mix(&row, sizeof(row));
    std::string bytes;
    for (int i = 0; i < argc; ++i) {
        char tag = 'j';
        if (JS_IsString(argv[i])) {
            tag = 's';
            size_t len = 0;
            const char* s = JS_ToCStringLen(I.ctx, &len, argv[i]);
            bytes.assign(s ? s : "", s ? len : 0);
            if (s) JS_FreeCString(I.ctx, s);
        } else if (JS_IsObject(argv[i]) && js_bytes(I.ctx, argv[i], bytes)) {
            tag = 'b';
        } else if (JS_IsUndefined(argv[i])) {
            tag = 'u';
            bytes.clear();
        } else {
            bytes = I.to_json(argv[i]).dump(-1, ' ', false, Json::error_handler_t::replace);
        }
        const std::uint64_t size = bytes.size();
        mix(&tag, 1);
        mix(&size, sizeof(size));
        mix(bytes.data(), bytes.size());
    }
    return h;
}

// What the delivery that answers this call will carry, 0 when nothing does.
std::uint64_t request_of(JSContext* ctx, std::string_view name, JSValueConst result) {
    auto number = [ctx](JSValueConst v) -> std::uint64_t {
        double d = 0;
        if (!JS_IsNumber(v) || JS_ToFloat64(ctx, &d, v) < 0 || !(d > 0 && d < 1e15)) return 0;
        return static_cast<std::uint64_t>(d);
    };
    InboxKind kind = InboxKind::Platform;
    std::uint64_t id = 0;
    if (name == "storageSetAsync") {
        kind = InboxKind::StorageDone;
        id = number(result);
    } else if (name == "platformStart" || name == "preloadStart" || name == "wsOpen") {
        kind = name == "platformStart"  ? InboxKind::Platform
               : name == "preloadStart" ? InboxKind::Preload
                                        : InboxKind::WebSocket;
        JSValue v = JS_GetPropertyStr(ctx, result, "id");
        id = number(v);
        JS_FreeValue(ctx, v);
    }
    return id ? inbox_request(kind, id) : 0;
}

JSValue n_recorded(JSContext* ctx, JSValueConst thisv, int argc, JSValueConst* argv, int row) {
    ScriptSystem::Impl& I = *impl_of(ctx);
    const Reg& reg = kRegs[row];
    if (!I.inbox.active()) return reg.fn(ctx, thisv, argc, argv);
    if (std::string_view(reg.name) == "callCommand" && !leaves_game(I, arg_str(ctx, argc, argv, 0)))
        return reg.fn(ctx, thisv, argc, argv);
    const std::uint64_t key = call_key(I, row, argc, argv);
    if (const std::string* told = I.inbox.replayed_call(key)) {
        if (told->empty()) return JS_UNDEFINED;
        JSValue result = JS_ParseJSON(ctx, told->c_str(), told->size(), "<recorded>");
        // A connection the restore set aside is this one again.
        if (std::string_view(reg.name) == "wsOpen" && !JS_IsException(result))
            if (const std::uint64_t request = request_of(ctx, "wsOpen", result))
                if (auto node = I.futureSockets.extract(static_cast<int>(request & 0xffffffffu)); !node.empty())
                    I.websockets.insert(std::move(node));
        return result;
    }
    JSValue result = reg.fn(ctx, thisv, argc, argv);
    if (JS_IsException(result)) return result;  // a mistake in the arguments: the replay makes it again
    I.inbox.record_call(key, stringify(ctx, result), request_of(ctx, reg.name, result));
    return result;
}

// The script holds on to what it was told the first time: the audio is made to answer to it.
void follow_first_answer(ScriptSystem::Impl& I, std::string_view name, JSValueConst now, JSValueConst first) {
    Audio& audio = I.host->audio();
    const Json a = I.to_json(now), b = I.to_json(first);
    if (name == "audioPlay" && a.is_number() && b.is_number()) {
        const auto is = a.get<VoiceId>(), was = b.get<VoiceId>();
        if (was == 0 && is != 0)
            audio.stop(is);  // the first time it did not play
        else
            audio.alias_voice(was, is);
    } else if (name == "audioTakeEnded" && a.is_array() && b.is_array()) {
        for (const Json& id : a)  // ended sooner this time: told when the first time told it
            if (std::find(b.begin(), b.end(), id) == b.end()) audio.requeue_ended(id.get<VoiceId>());
    }
}

JSValue n_observed(JSContext* ctx, JSValueConst thisv, int argc, JSValueConst* argv, int row) {
    ScriptSystem::Impl& I = *impl_of(ctx);
    const Reg& reg = kRegs[row];
    if (!I.inbox.active()) return reg.fn(ctx, thisv, argc, argv);
    const std::uint64_t key = call_key(I, row, argc, argv);
    JSValue result = reg.fn(ctx, thisv, argc, argv);
    if (JS_IsException(result)) return result;
    if (!I.host->audio().replaying()) {
        I.inbox.observe(key, stringify(ctx, result));
        return result;
    }
    const std::string* told = I.inbox.observed(key);
    if (!told || told->empty()) return result;
    JSValue first = JS_ParseJSON(ctx, told->c_str(), told->size(), "<recorded>");
    if (JS_IsException(first)) {
        JS_FreeValue(ctx, JS_GetException(ctx));
        return result;
    }
    follow_first_answer(I, reg.name, result, first);
    JS_FreeValue(ctx, result);
    return first;
}

}  // namespace

std::span<const ScriptNativeFeature> script_native_features() { return kFeatureNatives; }

void Impl::install_natives(JSValue N) {
    JSRuntime* jsRuntime = JS_GetRuntime(ctx);
    if (!JS_IsRegisteredClass(jsRuntime, g_navHandleClass)) {
        JSClassDef def{};
        def.class_name = "FaNavHandle";
        def.finalizer = nav_handle_finalizer;
        JS_NewClass(jsRuntime, g_navHandleClass, &def);
    }
    for (int row = 0; row < static_cast<int>(std::size(kRegs)); ++row) {
        const Reg& r = kRegs[row];
        const bool recorded = arena && std::ranges::find(kRecorded, std::string_view(r.name)) != std::end(kRecorded);
        const bool observed = arena && std::ranges::find(kObserved, std::string_view(r.name)) != std::end(kObserved);
        JSValue fn = recorded   ? JS_NewCFunctionMagic(ctx, n_recorded, r.name, r.argc, JS_CFUNC_generic_magic, row)
                     : observed ? JS_NewCFunctionMagic(ctx, n_observed, r.name, r.argc, JS_CFUNC_generic_magic, row)
                                : JS_NewCFunction(ctx, r.fn, r.name, r.argc);
        JS_SetPropertyStr(ctx, N, r.name, fn);
    }
    // The natives of a feature: the real ones when the profile has it, else one stub per name that throws the teaching error.
    if (feature_on(player_features(), Feature::Physics3D))
        for (const Reg& r : kPhysics3dRegs)
            JS_SetPropertyStr(ctx, N, r.name, JS_NewCFunction(ctx, r.fn, r.name, r.argc));
    if (feature_on(player_features(), Feature::Mesh3D))
        for (const Reg& r : kMesh3dRegs) JS_SetPropertyStr(ctx, N, r.name, JS_NewCFunction(ctx, r.fn, r.name, r.argc));
    for (std::size_t i = 0; i < std::size(kFeatureNatives); ++i) {
        const ScriptNativeFeature& row = kFeatureNatives[i];
        if (feature_on(player_features(), row.feature)) continue;
        JSValue stub = JS_NewCFunctionData(ctx, n_feature_unavailable, 0, static_cast<int>(i), 0, nullptr);
        JS_SetPropertyStr(ctx, N, std::string(row.native).c_str(), stub);
    }
}

}  // namespace fa
