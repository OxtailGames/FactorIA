// The two operations every piece of World state supports, written once and applied to all of it: snap::assign() (make one
// value equal to another, reusing what the destination already holds) and snap::describe() (feed a value to the full hash,
// with names when a difference is being looked for). A struct takes part by listing its members with FA_SNAPSHOT_STRUCT,
// which fails to compile when the struct gains a member that is not listed.
#pragma once

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <tuple>
#include <type_traits>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/typed_array.h"
#include "fa/core/types.h"

// Lists the members of `Type`, all of them in declaration order. Use it at namespace fa scope (the functions are found by
// argument-dependent lookup). The structured binding does not compile when the number of names is not the number of members.
#define FA_SNAPSHOT_STRUCT(Type, ...)                                                                                  \
    template <class S>                                                                                                 \
        requires std::is_same_v<std::remove_const_t<S>, Type>                                                          \
    auto snapshot_tie(S& s) {                                                                                          \
        auto& [__VA_ARGS__] = s;                                                                                       \
        return std::tie(__VA_ARGS__);                                                                                  \
    }                                                                                                                  \
    constexpr const char* snapshot_names(const Type*) { return #__VA_ARGS__; }

namespace fa::snap {

inline constexpr std::uint64_t kFnvOffset = 0xcbf29ce484222325ULL;

inline std::uint64_t fnv1a(const void* data, std::size_t n, std::uint64_t h) {
    const auto* p = static_cast<const unsigned char*>(data);
    for (std::size_t i = 0; i < n; ++i) {
        h ^= p[i];
        h *= 0x100000001b3ULL;
    }
    return h;
}

// Receives the state value by value. Plain mode mixes everything into one hash. Recording mode also keeps a list of
// (name of the value, its hash, its text), which is how the first difference between two states gets a name.
class StateWriter {
public:
    struct Leaf {
        std::string path;
        std::uint64_t hash = 0;
        std::string text;
    };

    explicit StateWriter(std::vector<Leaf>* leaves = nullptr) : leaves_(leaves) {}

    std::uint64_t hash() const { return hash_; }
    bool recording() const { return leaves_ != nullptr; }

    // One value: `n` bytes at `p`. `text` is only called in recording mode.
    template <class Text>
    void leaf(const void* p, std::size_t n, Text&& text) {
        hash_ = fnv1a(p, n, hash_);
        if (leaves_) leaves_->push_back({path_, fnv1a(p, n, kFnvOffset), text()});
    }
    // A number from a process-wide counter that says "written since": another run hands out other numbers, so what is
    // state is which of them are equal. Each is written as the order in which the state first showed it.
    void serial(std::uint64_t v) {
        const std::uint64_t order = v == 0 ? 0 : serials_.try_emplace(v, serials_.size() + 1).first->second;
        leaf(&order, sizeof order, [&] { return "serial #" + std::to_string(order); });
    }
    void count(std::size_t n) {
        const std::uint64_t v = n;
        leaf(&v, sizeof v, [&] { return "count " + std::to_string(v); });
    }

    // Shortens the path again when it goes out of scope. Costs nothing in plain mode.
    class Scope {
    public:
        Scope(std::string& path, std::size_t length) : path_(path), length_(length) {}
        ~Scope() { path_.resize(length_); }
        Scope(const Scope&) = delete;
        Scope& operator=(const Scope&) = delete;

    private:
        std::string& path_;
        std::size_t length_;
    };
    [[nodiscard]] Scope field(std::string_view name) {
        const std::size_t before = path_.size();
        if (leaves_) {
            if (before != 0) path_ += '.';
            path_ += name;
        }
        return Scope(path_, before);
    }
    [[nodiscard]] Scope index(std::size_t i) {
        const std::size_t before = path_.size();
        if (leaves_) {
            path_ += '[';
            path_ += std::to_string(i);
            path_ += ']';
        }
        return Scope(path_, before);
    }
    [[nodiscard]] Scope key(std::string_view text) {
        const std::size_t before = path_.size();
        if (leaves_) {
            path_ += "['";
            path_ += text;
            path_ += "']";
        }
        return Scope(path_, before);
    }

private:
    std::vector<Leaf>* leaves_;
    std::uint64_t hash_ = kFnvOffset;
    std::string path_;
    std::unordered_map<std::uint64_t, std::uint64_t> serials_;
};

template <class T>
concept Tied = requires(T& t) { snapshot_tie(t); };

// Types made of floats (or of one kind of number) with no padding between or after them: their bytes are their value.
template <class T>
inline constexpr bool kFlat =
    std::is_same_v<T, Vec2> || std::is_same_v<T, Vec3> || std::is_same_v<T, Vec4> || std::is_same_v<T, Quat> ||
    std::is_same_v<T, Mat4> || std::is_same_v<T, Color> || std::is_same_v<T, Rect> || std::is_same_v<T, DVec3>;

template <class T>
struct IsVector : std::false_type {};
template <class T, class A>
struct IsVector<std::vector<T, A>> : std::true_type {};
template <class T>
struct IsStdArray : std::false_type {};
template <class T, std::size_t N>
struct IsStdArray<std::array<T, N>> : std::true_type {};
template <class T>
struct IsOptional : std::false_type {};
template <class T>
struct IsOptional<std::optional<T>> : std::true_type {};
template <class T>
struct IsPair : std::false_type {};
template <class A, class B>
struct IsPair<std::pair<A, B>> : std::true_type {};
template <class T>
struct IsSharedPtr : std::false_type {};
template <class T>
struct IsSharedPtr<std::shared_ptr<T>> : std::true_type {};
template <class T>
struct IsUniquePtr : std::false_type {};
template <class T, class D>
struct IsUniquePtr<std::unique_ptr<T, D>> : std::true_type {};
template <class T>
struct IsTypedArray : std::false_type {};
template <class T>
struct IsTypedArray<TypedArray<T>> : std::true_type {};
template <class T>
struct IsMap : std::false_type {};
template <class K, class V, class C, class A>
struct IsMap<std::map<K, V, C, A>> : std::true_type {};
template <class T>
struct IsUnorderedMap : std::false_type {};
template <class K, class V, class H, class E, class A>
struct IsUnorderedMap<std::unordered_map<K, V, H, E, A>> : std::true_type {};
template <class T>
struct IsSet : std::false_type {};
template <class K, class C, class A>
struct IsSet<std::set<K, C, A>> : std::true_type {};

// Equal and written the same way: 1 and 1.0 differ, and so do two objects whose keys are in another order.
bool json_same(const Json& a, const Json& b);

// For the types that are not plain lists of members (boxes of runtime state, stores, registered components).
template <class T>
struct Custom;  // specialise with: static void assign(T&, const T&); static void describe(StateWriter&, const T&);

template <class T>
concept HasCustom = requires(T& d, const T& s, StateWriter& w) {
    Custom<T>::assign(d, s);
    Custom<T>::describe(w, s);
};

template <class T>
void assign(T& d, const T& s);
template <class T>
void describe(StateWriter& w, const T& v);

namespace detail {

// The n-th name of a "a, b, c" list.
inline std::string_view nth_name(std::string_view names, std::size_t n) {
    for (; n > 0; --n) {
        const std::size_t comma = names.find(',');
        if (comma == std::string_view::npos) return {};
        names.remove_prefix(comma + 1);
    }
    while (!names.empty() && names.front() == ' ') names.remove_prefix(1);
    return names.substr(0, names.find(','));
}

}  // namespace detail

template <class T>
void assign(T& d, const T& s) {
    if constexpr (HasCustom<T>) {
        Custom<T>::assign(d, s);
    } else if constexpr (std::is_array_v<T>) {
        for (std::size_t i = 0; i < std::extent_v<T>; ++i) assign(d[i], s[i]);
    } else if constexpr (Tied<T>) {
        auto to = snapshot_tie(d);
        auto from = snapshot_tie(s);
        [&]<std::size_t... I>(std::index_sequence<I...>) {
            (assign(std::get<I>(to), std::get<I>(from)), ...);
        }(std::make_index_sequence<std::tuple_size_v<decltype(to)>>{});
    } else if constexpr (std::is_same_v<T, Json>) {
        if (!json_same(d, s)) d = s;
    } else if constexpr (IsVector<T>::value) {
        using E = typename T::value_type;
        if constexpr (std::is_trivially_copyable_v<E> || !std::is_default_constructible_v<E>) {
            d = s;
        } else {
            d.resize(s.size());
            for (std::size_t i = 0; i < s.size(); ++i) assign(d[i], s[i]);
        }
    } else if constexpr (IsStdArray<T>::value) {
        for (std::size_t i = 0; i < std::tuple_size_v<T>; ++i) assign(d[i], s[i]);
    } else if constexpr (IsOptional<T>::value) {
        if (!s)
            d.reset();
        else {
            if (!d) d.emplace();
            assign(*d, *s);
        }
    } else if constexpr (IsPair<T>::value) {
        assign(d.first, s.first);
        assign(d.second, s.second);
    } else if constexpr (IsUniquePtr<T>::value) {
        if (!s)
            d.reset();
        else {
            if (!d) d = std::make_unique<typename T::element_type>();
            assign(*d, *s);
        }
    } else if constexpr (IsMap<T>::value || IsUnorderedMap<T>::value) {
        // Same keys: the nodes stay and each value is assigned. Another set of keys: copied whole.
        bool same = d.size() == s.size();
        if (same)
            for (const auto& [k, v] : s) {
                const auto it = d.find(k);
                if (it == d.end()) {
                    same = false;
                    break;
                }
                assign(it->second, v);
            }
        if (!same) {
            d.clear();
            for (const auto& [k, v] : s) assign(d[k], v);
        }
    } else if constexpr (IsSet<T>::value) {
        if (!(d == s)) d = s;
    } else {
        d = s;  // numbers, enums, strings, vectors of math, handles, shared assets, TypedArray (which compares)
    }
}

template <class T>
void describe(StateWriter& w, const T& v) {
    if constexpr (HasCustom<T>) {
        Custom<T>::describe(w, v);
    } else if constexpr (Tied<const T>) {
        const std::string_view names = snapshot_names(static_cast<const T*>(nullptr));
        const auto members = snapshot_tie(v);
        // (Named out here: GCC 13 takes decltype of a captured variable for a reference inside the nested lambdas.)
        using Members = std::remove_cvref_t<decltype(members)>;
        [&]<std::size_t... I>(std::index_sequence<I...>) {
            (([&] {
                 const auto scope = w.field(detail::nth_name(names, I));
                 // snapshot_serial(v, member), where a struct has one, says which members are StateWriter::serial's.
                 if constexpr (std::is_same_v<std::remove_cvref_t<std::tuple_element_t<I, Members>>, std::uint64_t> &&
                               requires { snapshot_serial(v, static_cast<const void*>(nullptr)); }) {
                     if (snapshot_serial(v, &std::get<I>(members))) {
                         w.serial(std::get<I>(members));
                         return;
                     }
                 }
                 describe(w, std::get<I>(members));
             }()),
             ...);
        }(std::make_index_sequence<std::tuple_size_v<Members>>{});
    } else if constexpr (std::is_same_v<T, bool>) {
        const std::uint8_t b = v ? 1 : 0;
        w.leaf(&b, 1, [&] { return std::string(v ? "true" : "false"); });
    } else if constexpr (std::is_enum_v<T>) {
        const std::int64_t n = static_cast<std::int64_t>(v);
        w.leaf(&n, sizeof n, [&] { return std::to_string(n); });
    } else if constexpr (std::is_integral_v<T>) {
        const std::uint64_t n = static_cast<std::uint64_t>(v);
        w.leaf(&n, sizeof n, [&] { return std::to_string(v); });
    } else if constexpr (std::is_floating_point_v<T>) {
        w.leaf(&v, sizeof v, [&] { return std::to_string(v); });
    } else if constexpr (std::is_same_v<T, std::string>) {
        w.count(v.size());
        w.leaf(v.data(), v.size(), [&] { return "'" + v.substr(0, 80) + "'"; });
    } else if constexpr (std::is_same_v<T, Json>) {
        const std::string text = v.dump(-1, ' ', false, Json::error_handler_t::replace);
        w.leaf(text.data(), text.size(), [&] { return text.substr(0, 80); });
    } else if constexpr (std::is_same_v<T, Entity>) {
        const std::uint64_t bits = v.bits();
        w.leaf(&bits, sizeof bits, [&] { return "entity #" + std::to_string(v.index); });
    } else if constexpr (kFlat<T>) {
        w.leaf(&v, sizeof v, [&] {
            float f[2] = {};
            std::memcpy(f, &v, std::min(sizeof f, sizeof v));
            return std::to_string(f[0]) + ", " + std::to_string(f[1]) + (sizeof v > sizeof f ? ", ..." : "");
        });
    } else if constexpr (std::is_pointer_v<T>) {
        // A pointer into something the state also holds (an asset), or a scratch value: not part of the state.
    } else if constexpr (IsSharedPtr<T>::value) {
        // A shared asset is immutable and comes from a file: only whether there is one is state.
        describe(w, v != nullptr);
    } else if constexpr (IsUniquePtr<T>::value || IsOptional<T>::value) {
        describe(w, static_cast<bool>(v));
        if (v) describe(w, *v);
    } else if constexpr (IsPair<T>::value) {
        {
            const auto scope = w.field("first");
            describe(w, v.first);
        }
        const auto scope = w.field("second");
        describe(w, v.second);
    } else if constexpr (IsTypedArray<T>::value) {
        w.count(v.size());
        w.leaf(v.data(), v.size() * sizeof(typename T::value_type), [] { return std::string("array"); });
    } else if constexpr (IsVector<T>::value || IsStdArray<T>::value || std::is_array_v<T>) {
        const std::size_t n = std::size(v);
        w.count(n);
        using E = std::remove_cvref_t<decltype(*std::begin(v))>;
        if constexpr (std::is_same_v<T, std::vector<bool>>) {
            for (std::size_t i = 0; i < n; ++i) describe(w, bool(v[i]));
        } else if constexpr ((std::is_arithmetic_v<E> && !std::is_same_v<E, bool>) || kFlat<E>) {
            w.leaf(std::data(v), n * sizeof(E), [] { return std::string("values"); });
        } else {
            for (std::size_t i = 0; i < n; ++i) {
                const auto scope = w.index(i);
                describe(w, v[i]);
            }
        }
    } else if constexpr (IsMap<T>::value) {
        w.count(v.size());
        for (const auto& [k, value] : v) {
            {
                const auto scope = w.field("key");
                describe(w, k);
            }
            if constexpr (std::is_same_v<typename T::key_type, std::string>) {
                const auto scope = w.key(k);
                describe(w, value);
            } else {
                const auto scope = w.key(std::to_string(k));
                describe(w, value);
            }
        }
    } else if constexpr (IsUnorderedMap<T>::value) {
        // Sorted by key: the order of an unordered map is not state.
        std::vector<const typename T::value_type*> sorted;
        sorted.reserve(v.size());
        for (const auto& entry : v) sorted.push_back(&entry);
        std::sort(sorted.begin(), sorted.end(), [](const auto* a, const auto* b) { return a->first < b->first; });
        w.count(v.size());
        for (const auto* entry : sorted) {
            {
                const auto scope = w.field("key");
                describe(w, entry->first);
            }
            if constexpr (std::is_same_v<typename T::key_type, std::string>) {
                const auto scope = w.key(entry->first);
                describe(w, entry->second);
            } else {
                const auto scope = w.key(std::to_string(entry->first));
                describe(w, entry->second);
            }
        }
    } else if constexpr (IsSet<T>::value) {
        w.count(v.size());
        for (const auto& value : v) describe(w, value);
    } else {
        static_assert(sizeof(T) == 0,
                      "no way to hash this type: list it with FA_SNAPSHOT_STRUCT or specialise snap::Custom");
    }
}

}  // namespace fa::snap
