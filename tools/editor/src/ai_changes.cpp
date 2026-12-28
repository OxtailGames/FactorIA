#include "ai_changes.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <map>
#include <set>
#include <unordered_map>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/serialize.h"

namespace fa::editor {

namespace {

constexpr std::size_t kValueText = 200;  // of a value as read, in bytes
constexpr int kContext = 2;              // lines kept around a change
constexpr int kMaxEdits = 1500;          // a diff with more edits than this is "all out, all in"

bool stopped(const std::atomic<bool>* cancel) { return cancel && cancel->load(std::memory_order_relaxed); }

std::string cut_utf8(std::string s, std::size_t bytes) {
    if (s.size() <= bytes) return s;
    std::size_t n = bytes;
    while (n > 0 && (static_cast<unsigned char>(s[n]) & 0xC0) == 0x80) --n;
    s.resize(n);
    s += "...";
    return s;
}

// The bytes a value takes, roughly; stops counting past `limit`.
std::size_t weight(const Json& v, std::size_t limit) {
    std::size_t n = 8;
    if (v.is_string()) return n + v.get_ref<const std::string&>().size();
    if (v.is_object()) {
        for (auto it = v.begin(); it != v.end() && n <= limit; ++it) n += it.key().size() + weight(it.value(), limit);
    } else if (v.is_array()) {
        for (auto it = v.begin(); it != v.end() && n <= limit; ++it) n += weight(*it, limit);
    }
    return n;
}

// An entity field that names nobody is null or "" depending on who wrote it.
bool same_value(const Json& a, const Json& b) {
    if (a == b) return true;
    const auto nobody = [](const Json& v) {
        return v.is_null() || (v.is_string() && v.get_ref<const std::string&>().empty());
    };
    return nobody(a) && nobody(b);
}

const Json& member(const Json& j, const char* key) {
    static const Json none;
    if (!j.is_object()) return none;
    const auto it = j.find(key);
    return it == j.end() ? none : *it;
}

std::string string_member(const Json& j, const char* key) {
    const Json& v = member(j, key);
    return v.is_string() ? v.get<std::string>() : std::string();
}

// ---- the scene ----------------------------------------------------------------------------------------------------

struct Node {
    const Json* json = nullptr;
    std::string parent;
    int index = 0;
};

struct Flat {
    std::unordered_map<std::string, Node> byId;
    std::vector<const std::string*> order;  // depth first, as the Hierarchy lists them
};

void flatten(const Json& list, const std::string& parent, Flat& out, const std::atomic<bool>* cancel, int depth) {
    if (!list.is_array() || depth > 256) return;
    int index = 0;
    for (const Json& e : list) {
        if (stopped(cancel)) return;
        const std::string id = string_member(e, "id");
        if (!id.empty()) {
            const auto [it, fresh] = out.byId.try_emplace(id, Node{&e, parent, index});
            if (fresh) out.order.push_back(&it->first);
            flatten(member(e, "children"), id, out, cancel, depth + 1);
        }
        ++index;
    }
}

int components_in(const Json& entity, int& children) {
    int n = static_cast<int>(member(entity, "components").size());
    const Json& kids = member(entity, "children");
    if (kids.is_array())
        for (const Json& k : kids) {
            ++children;
            n += components_in(k, children);
        }
    return n;
}

std::string entity_label(const Flat& before, const Flat& after, const std::string& id) {
    for (const Flat* f : {&after, &before}) {
        const auto it = f->byId.find(id);
        if (it == f->byId.end()) continue;
        const std::string name = string_member(*it->second.json, "name");
        return name.empty() || name == id ? id : name + " (" + id + ")";
    }
    return id;
}

class Defaults {
public:
    const Json& of(const TypeInfo& t) {
        auto it = cache_.find(t.name);
        if (it == cache_.end()) {
            DefaultObject d(t);
            it = cache_.emplace(t.name, object_to_json(t, d.get(), true)).first;
        }
        return it->second;
    }

private:
    std::map<std::string, Json> cache_;
};

std::string number_text(const Json& v) {
    if (v.is_number_integer()) return v.dump();
    char buf[32];
    std::snprintf(buf, sizeof buf, "%.6g", v.get<double>());
    return buf;
}

std::string value_text(const FieldInfo* f, const Json& v, const Flat& names) {
    if (v.is_null()) return "";
    if (v.is_string()) {
        const std::string& s = v.get_ref<const std::string&>();
        if (f && f->kind == FieldKind::Entity && !s.empty()) return entity_label(names, names, s);
        return cut_utf8(s, kValueText);
    }
    // The unit the Inspector shows.
    const char* const unit = f && f->doc.find("degrees") != std::string::npos ? "\xC2\xB0" : "";
    if (v.is_number()) return number_text(v) + unit;
    if (f && f->kind == FieldKind::Color) {
        float ch[4] = {0, 0, 0, 1};
        bool plain = v.is_array() && (v.size() == 3 || v.size() == 4);
        for (std::size_t i = 0; plain && i < v.size(); ++i) {
            plain = v[i].is_number();
            if (plain) ch[i] = static_cast<float>(v[i].get<double>());
            plain = plain && ch[i] >= 0.0f && ch[i] <= 1.0f;
        }
        if (plain) {
            char buf[16];
            const auto byte = [](float x) { return static_cast<unsigned>(std::lround(x * 255.0f)) & 0xFFu; };
            std::snprintf(buf, sizeof buf, "#%02x%02x%02x", byte(ch[0]), byte(ch[1]), byte(ch[2]));
            std::string out = buf;
            if (byte(ch[3]) != 255u) {
                std::snprintf(buf, sizeof buf, "%02x", byte(ch[3]));
                out += buf;
            }
            return out;
        }
    }
    if (v.is_array() && v.size() <= 4 && std::all_of(v.begin(), v.end(), [](const Json& x) { return x.is_number(); })) {
        std::string out;
        for (const Json& x : v) out += (out.empty() ? "" : ", ") + number_text(x) + unit;
        return out;
    }
    if (weight(v, kValueText * 4) > kValueText * 4)
        return v.is_array() ? "[" + std::to_string(v.size()) + "]" : "{" + std::to_string(v.size()) + "}";
    return cut_utf8(v.dump(), kValueText);
}

struct Builder {
    const ChangeLimits& limits;
    const std::atomic<bool>* cancel;
    ChangeModel& out;
    Flat before, after;
    Defaults defaults;
    std::size_t valueBytes = 0, diffBytes = 0;

    bool full() const { return out.changes.size() >= limits.entries; }

    // Takes `c` into the group being filled (the last one), within the limits.
    void add(Change c) {
        if (full()) {
            ++out.omitted;
            return;
        }
        const std::size_t left = limits.valueBytes > valueBytes ? limits.valueBytes - valueBytes : 0;
        std::size_t size = weight(c.before, left);
        if (size <= left) size += weight(c.after, left - size);
        if (size > left) {
            c.before = Json();
            c.after = Json();
            c.tooLarge = true;
        } else {
            valueBytes += size;
        }
        c.group = static_cast<std::uint32_t>(out.groups.size() - 1);
        out.changes.push_back(std::move(c));
        ++out.groups.back().count;
    }

    void open(ChangeGroup g) {
        g.first = static_cast<std::uint32_t>(out.changes.size());
        g.count = 0;
        out.groups.push_back(std::move(g));
    }
    void close() {
        if (!out.groups.empty() && out.groups.back().count == 0) out.groups.pop_back();
    }

    void field(const std::string& component, const std::string& name, const FieldInfo* info, const Json& was,
               const Json& is) {
        if (same_value(was, is)) return;
        Change c;
        c.component = component;
        c.field = name;
        c.before = was;
        c.after = is;
        c.beforeText = value_text(info, was, before);
        c.afterText = value_text(info, is, after);
        c.colour = info && info->kind == FieldKind::Color;
        add(std::move(c));
    }

    // The fields of one component that is there before and after.
    void fields(const std::string& component, const Json& was, const Json& is) {
        if (was == is) return;
        const TypeInfo* t = TypeRegistry::global().find(component);
        std::set<std::string> names;
        for (const Json* j : {&was, &is})
            if (j->is_object())
                for (auto it = j->begin(); it != j->end(); ++it) names.insert(it.key());
        const auto value = [&](const Json& j, const std::string& name) -> const Json& {
            const Json& v = member(j, name.c_str());
            if (!v.is_null() || (j.is_object() && j.contains(name)) || !t) return v;
            return member(defaults.of(*t), name.c_str());
        };
        // In the order the Inspector shows them; a key the type does not have after them.
        if (t)
            for (const FieldInfo& f : t->fields)
                if (names.erase(f.name)) field(component, f.name, &f, value(was, f.name), value(is, f.name));
        for (const std::string& name : names) field(component, name, nullptr, value(was, name), value(is, name));
    }

    void component(const std::string& name, const Json* was, const Json* is) {
        static const Json none = Json::object();
        const bool always = name == "Transform";  // every entity has one: the default is just not written
        if (always || (was && is)) {
            fields(name, was ? *was : none, is ? *is : none);
            return;
        }
        Change c;
        c.component = name;
        c.kind = is ? ChangeKind::ComponentAdded : ChangeKind::ComponentRemoved;
        const Json& has = is ? *is : *was;
        const TypeInfo* t = TypeRegistry::global().find(name);
        Json whole = t ? defaults.of(*t) : Json::object();
        if (has.is_object()) whole.update(has);
        c.count = static_cast<int>(has.size());
        (is ? c.after : c.before) = std::move(whole);
        add(std::move(c));
    }

    void entity(const std::string& id, const Node& was, const Node& is) {
        if (was.parent != is.parent) {
            Change c;
            c.kind = ChangeKind::EntityMoved;
            c.before = Json::object({{"parent", was.parent}, {"index", was.index}});
            c.after = Json::object({{"parent", is.parent}, {"index", is.index}});
            c.beforeText = was.parent.empty() ? "" : entity_label(before, before, was.parent);
            c.afterText = is.parent.empty() ? "" : entity_label(after, after, is.parent);
            add(std::move(c));
        }
        const auto plain = [](const Json& e, const char* key, Json otherwise) {
            const Json& v = member(e, key);
            return v.is_null() ? otherwise : v;
        };
        const TypeInfo* info = TypeRegistry::global().find("EntityInfo");
        const auto infoField = [&](const char* name) { return info ? info->field(name) : nullptr; };
        field("EntityInfo", "name", infoField("name"), plain(*was.json, "name", ""), plain(*is.json, "name", ""));
        field("EntityInfo", "tags", nullptr, plain(*was.json, "tags", Json::array()),
              plain(*is.json, "tags", Json::array()));
        field("EntityInfo", "active", infoField("active"), plain(*was.json, "active", true),
              plain(*is.json, "active", true));
        const Json& a = member(*was.json, "components");
        const Json& b = member(*is.json, "components");
        if (a == b) return;
        std::set<std::string> names;
        for (const Json* j : {&a, &b})
            if (j->is_object())
                for (auto it = j->begin(); it != j->end(); ++it) names.insert(it.key());
        const auto find = [](const Json& j, const std::string& name) -> const Json* {
            if (!j.is_object()) return nullptr;
            const auto it = j.find(name);
            return it == j.end() ? nullptr : &*it;
        };
        for (const std::string& name : names) component(name, find(a, name), find(b, name));
    }

    // The entities below `json` that `other` has too: the topmost ones.
    static void shared_below(const Json& json, const Flat& other, std::vector<std::string>& out, int depth) {
        const Json& kids = member(json, "children");
        if (!kids.is_array() || depth > 256) return;
        for (const Json& k : kids) {
            const std::string id = string_member(k, "id");
            if (!id.empty() && other.byId.count(id))
                out.push_back(id);
            else
                shared_below(k, other, out, depth + 1);
        }
    }

    void whole_entity(const std::string& id, const Node& node, bool added) {
        const Json& json = *node.json;
        open({false, false, id, "", entity_label(before, after, id)});
        Change c;
        c.kind = added ? ChangeKind::EntityAdded : ChangeKind::EntityRemoved;
        c.count = components_in(json, c.children);
        c.parent = node.parent;
        c.index = node.index;
        shared_below(json, added ? before : after, c.others, 0);
        (added ? c.after : c.before) = json;
        add(std::move(c));
        close();
    }

    void scene(const Json& a, const Json& b) {
        flatten(member(a, "entities"), "", before, cancel, 0);
        flatten(member(b, "entities"), "", after, cancel, 0);
        const Json& was = member(a, "settings");
        const Json& is = member(b, "settings");
        open({false, true, "", "", ""});
        static const Json none = Json::object();
        fields("SceneSettings", was.is_object() ? was : none, is.is_object() ? is : none);
        close();
        for (const std::string* id : after.order) {
            if (stopped(cancel)) return;
            const Node& is_ = after.byId.at(*id);
            const auto it = before.byId.find(*id);
            if (it == before.byId.end()) {
                // Inside another new entity it is part of that one.
                if (is_.parent.empty() || before.byId.count(is_.parent)) whole_entity(*id, is_, true);
                continue;
            }
            open({false, false, *id, "", entity_label(before, after, *id)});
            entity(*id, it->second, is_);
            close();
        }
        for (const std::string* id : before.order) {
            if (stopped(cancel)) return;
            const Node& was_ = before.byId.at(*id);
            if (after.byId.count(*id)) continue;
            if (was_.parent.empty() || after.byId.count(was_.parent)) whole_entity(*id, was_, false);
        }
    }

    // ---- files ------------------------------------------------------------------------------------------------

    bool read(const std::filesystem::path& p, std::uint64_t& size, std::string& text, std::string& hash) {
        if (p.empty()) return false;
        fs::ReadStream in(fs::os_path(p), std::ios::binary);
        if (!in) return false;
        std::string chunk(1u << 16, '\0');
        Sha256 sha;
        size = 0;
        while (in && !stopped(cancel)) {
            in.read(chunk.data(), static_cast<std::streamsize>(chunk.size()));
            const std::size_t n = static_cast<std::size_t>(in.gcount());
            if (!n) break;
            sha.update(chunk.data(), n);
            if (text.size() <= limits.textBytes) text.append(chunk, 0, std::min(n, limits.textBytes + 1 - text.size()));
            size += n;
        }
        hash = sha.finish_hex();
        return true;
    }

    void file(const ChangeFile& f) {
        if (full()) {
            ++out.omitted;
            return;
        }
        open({true, false, "", f.path, f.path});
        Change c;
        c.kind = ChangeKind::File;
        c.file = f.state;
        std::string a, b, hashBefore;
        const bool hadBefore = read(f.before, c.sizeBefore, a, hashBefore);
        const bool hasAfter = read(f.after, c.sizeAfter, b, c.hashAfter);
        // What Undo compares with is what the run left, not what is there by the time this runs.
        if (hasAfter && !f.hash.empty()) c.hashAfter = f.hash;
        const bool whole = a.size() <= limits.textBytes && b.size() <= limits.textBytes;
        const bool textual = (hadBefore || f.state == ChangeFileState::Added) &&
                             (hasAfter || f.state == ChangeFileState::Deleted) && whole &&
                             a.find('\0') == std::string::npos && b.find('\0') == std::string::npos &&
                             is_valid_utf8(a) && is_valid_utf8(b);
        if (textual) {
            c.text = true;
            const std::size_t room = limits.diffBytes > diffBytes ? limits.diffBytes - diffBytes : 0;
            const std::size_t maxLines = std::min(limits.diffLines, room / std::max<std::size_t>(limits.lineBytes, 1));
            c.linesCut =
                !diff_text_lines(a, b, maxLines, limits.lineBytes, c.linesAdded, c.linesRemoved, c.lines, cancel);
            for (const ChangeLine& l : c.lines) diffBytes += l.text.size() + 1;
        }
        add(std::move(c));
        close();
    }
};

std::vector<std::string_view> split_lines(const std::string& s) {
    std::vector<std::string_view> out;
    std::size_t from = 0;
    while (from < s.size()) {
        std::size_t to = s.find('\n', from);
        if (to == std::string::npos) to = s.size();
        std::size_t end = to;
        if (end > from && s[end - 1] == '\r') --end;
        out.emplace_back(s.data() + from, end - from);
        from = to + 1;
    }
    return out;
}

// Myers: the lines of the middle that are not common, as a list of ' ', '-', '+' in order. False when there are more
// edits than it follows.
bool shortest_edit(std::span<const std::string_view> a, std::span<const std::string_view> b, std::string& ops,
                   const std::atomic<bool>* cancel) {
    const int n = static_cast<int>(a.size()), m = static_cast<int>(b.size());
    const int max = std::min(n + m, kMaxEdits);
    std::vector<int> v(static_cast<std::size_t>(2 * max + 3), 0);
    const auto at = [&](int k) -> int& { return v[static_cast<std::size_t>(k + max + 1)]; };
    std::vector<std::vector<int>> trace;  // after each d: at(-d) .. at(d)
    int found = -1;
    for (int d = 0; d <= max && found < 0; ++d) {
        if (stopped(cancel)) return false;
        for (int k = -d; k <= d; k += 2) {
            int x = (k == -d || (k != d && at(k - 1) < at(k + 1))) ? at(k + 1) : at(k - 1) + 1;
            int y = x - k;
            while (x < n && y < m && a[static_cast<std::size_t>(x)] == b[static_cast<std::size_t>(y)]) ++x, ++y;
            at(k) = x;
            if (x >= n && y >= m) {
                found = d;
                break;
            }
        }
        trace.emplace_back(v.begin() + (max + 1 - d), v.begin() + (max + 2 + d));
    }
    if (found < 0) return false;
    std::string back;
    int x = n, y = m;
    for (int d = found; d > 0; --d) {
        const std::vector<int>& prev = trace[static_cast<std::size_t>(d - 1)];
        const auto was = [&](int k) { return prev[static_cast<std::size_t>(k + d - 1)]; };
        const int k = x - y;
        const bool down = k == -d || (k != d && was(k - 1) < was(k + 1));
        const int pk = down ? k + 1 : k - 1;
        const int px = was(pk), py = px - pk;
        while (x > px + (down ? 0 : 1) && y > py + (down ? 1 : 0)) back += ' ', --x, --y;
        back += down ? '+' : '-';
        x = px;
        y = py;
    }
    while (x > 0 && y > 0) back += ' ', --x, --y;
    ops.assign(back.rbegin(), back.rend());
    return true;
}

}  // namespace

bool diff_text_lines(const std::string& before, const std::string& after, std::size_t maxLines, std::size_t lineBytes,
                     int& added, int& removed, std::vector<ChangeLine>& lines, const std::atomic<bool>* cancel) {
    added = removed = 0;
    lines.clear();
    const std::vector<std::string_view> a = split_lines(before), b = split_lines(after);
    std::size_t head = 0, tail = 0;
    while (head < a.size() && head < b.size() && a[head] == b[head]) ++head;
    while (tail < a.size() - head && tail < b.size() - head && a[a.size() - 1 - tail] == b[b.size() - 1 - tail]) ++tail;
    const std::span<const std::string_view> ma = std::span(a).subspan(head, a.size() - head - tail);
    const std::span<const std::string_view> mb = std::span(b).subspan(head, b.size() - head - tail);
    std::string middle;
    if (!shortest_edit(ma, mb, middle, cancel)) middle = std::string(ma.size(), '-') + std::string(mb.size(), '+');
    added = static_cast<int>(std::count(middle.begin(), middle.end(), '+'));
    removed = static_cast<int>(std::count(middle.begin(), middle.end(), '-'));
    if (!added && !removed) return true;

    const std::string ops = std::string(std::min<std::size_t>(head, kContext), ' ') + middle +
                            std::string(std::min<std::size_t>(tail, kContext), ' ');
    std::vector<char> keep(ops.size(), 0);
    for (std::size_t i = 0; i < ops.size(); ++i) {
        if (ops[i] == ' ') continue;
        const std::size_t from = i > kContext ? i - kContext : 0;
        const std::size_t to = std::min(ops.size(), i + kContext + 1);
        for (std::size_t k = from; k < to; ++k) keep[k] = 1;
    }
    std::size_t ia = head - std::min<std::size_t>(head, kContext), ib = ia;
    bool gap = false;
    for (std::size_t i = 0; i < ops.size(); ++i) {
        const char op = ops[i];
        const std::string_view text = op == '+' ? b[ib] : a[ia];
        if (op != '+') ++ia;
        if (op != '-') ++ib;
        if (!keep[i]) {
            gap = true;
            continue;
        }
        if (lines.size() >= maxLines) return false;
        if (gap && !lines.empty()) lines.push_back({'@', ""});
        gap = false;
        lines.push_back({op, cut_utf8(std::string(text), lineBytes)});
    }
    return true;
}

ChangeModel build_change_model(const ChangeSource& source, const ChangeLimits& limits,
                               const std::atomic<bool>* cancel) {
    ChangeModel out;
    out.checkpoint = source.checkpoint;
    out.scenePath = source.scenePath;
    out.noCheckpoint = source.noCheckpoint;
    out.noScene = !source.before || !source.after;
    Builder b{limits, cancel, out, {}, {}, {}};
    try {
        if (!out.noScene) b.scene(*source.before, *source.after);
        const bool told = !out.changes.empty();  // by the scene's own entries
        for (const ChangeFile& f : source.files) {
            if (stopped(cancel)) break;
            if (told && f.path == source.scenePath && f.state == ChangeFileState::Modified) continue;
            b.file(f);
        }
    } catch (const std::exception&) {
        // A scene nobody can read this way lists what was reached.
        out.noScene = true;
    }
    return out;
}

// ---- kept on disk -------------------------------------------------------------------------------------------------

namespace {
constexpr const char* kKinds[] = {
    "field", "componentAdded", "componentRemoved", "entityAdded", "entityRemoved", "entityMoved", "file"};
constexpr const char* kStates[] = {"modified", "added", "deleted"};
constexpr char kMarks[] = {'.', 'k', 'u'};  // by ChangeMark

int index_of(std::span<const char* const> names, const std::string& s) {
    for (std::size_t i = 0; i < names.size(); ++i)
        if (s == names[i]) return static_cast<int>(i);
    return -1;
}

int int_member(const Json& j, const char* key) {
    const Json& v = member(j, key);
    if (!v.is_number()) return 0;
    return static_cast<int>(std::clamp(v.get<double>(), 0.0, 1e9));
}
std::uint64_t u64_member(const Json& j, const char* key) {
    const Json& v = member(j, key);
    return v.is_number_unsigned() ? v.get<std::uint64_t>() : 0;
}
bool bool_member(const Json& j, const char* key) {
    const Json& v = member(j, key);
    return v.is_boolean() && v.get<bool>();
}
}  // namespace

Json change_model_json(const ChangeModel& m) {
    Json groups = Json::array();
    for (const ChangeGroup& g : m.groups) {
        Json changes = Json::array();
        for (std::uint32_t i = g.first; i < g.first + g.count && i < m.changes.size(); ++i) {
            const Change& c = m.changes[i];
            Json j = Json::object({{"kind", kKinds[static_cast<int>(c.kind)]}});
            if (!c.component.empty()) j["component"] = c.component;
            if (!c.field.empty()) j["field"] = c.field;
            if (!c.before.is_null()) j["before"] = c.before;
            if (!c.after.is_null()) j["after"] = c.after;
            if (!c.beforeText.empty()) j["beforeText"] = c.beforeText;
            if (!c.afterText.empty()) j["afterText"] = c.afterText;
            if (c.tooLarge) j["tooLarge"] = true;
            if (c.colour) j["colour"] = true;
            if (c.count) j["count"] = c.count;
            if (c.children) j["children"] = c.children;
            if (!c.parent.empty()) j["parent"] = c.parent;
            if (c.index) j["index"] = c.index;
            if (!c.others.empty()) j["others"] = c.others;
            if (c.kind == ChangeKind::File) {
                j["state"] = kStates[static_cast<int>(c.file)];
                j["text"] = c.text;
                j["linesAdded"] = c.linesAdded;
                j["linesRemoved"] = c.linesRemoved;
                j["sizeBefore"] = c.sizeBefore;
                j["sizeAfter"] = c.sizeAfter;
                j["hashAfter"] = c.hashAfter;
                if (c.linesCut) j["linesCut"] = true;
                Json lines = Json::array();
                for (const ChangeLine& l : c.lines) lines.push_back(std::string(1, l.op) + l.text);
                j["lines"] = std::move(lines);
            }
            changes.push_back(std::move(j));
        }
        Json j = Json::object({{"title", g.title}, {"changes", std::move(changes)}});
        if (g.isFile) j["path"] = g.path;
        if (g.settings) j["settings"] = true;
        if (!g.entity.empty()) j["entity"] = g.entity;
        groups.push_back(std::move(j));
    }
    Json out = Json::object({{"checkpoint", m.checkpoint}, {"scene", m.scenePath}, {"groups", std::move(groups)}});
    if (m.omitted) out["omitted"] = m.omitted;
    if (m.noScene) out["noScene"] = true;
    if (m.noCheckpoint) out["noCheckpoint"] = true;
    return out;
}

ChangeModel change_model_from_json(const Json& j) {
    ChangeModel m;
    m.checkpoint = string_member(j, "checkpoint");
    m.scenePath = string_member(j, "scene");
    m.omitted = static_cast<std::size_t>(int_member(j, "omitted"));
    m.noScene = bool_member(j, "noScene");
    m.noCheckpoint = bool_member(j, "noCheckpoint");
    const Json& groups = member(j, "groups");
    if (!groups.is_array()) return m;
    for (const Json& gj : groups) {
        ChangeGroup g;
        g.title = string_member(gj, "title");
        g.path = string_member(gj, "path");
        g.isFile = !g.path.empty();
        g.settings = bool_member(gj, "settings");
        g.entity = string_member(gj, "entity");
        g.first = static_cast<std::uint32_t>(m.changes.size());
        const Json& changes = member(gj, "changes");
        if (!changes.is_array()) continue;
        for (const Json& cj : changes) {
            const int kind = index_of(kKinds, string_member(cj, "kind"));
            if (kind < 0) continue;
            Change c;
            c.kind = static_cast<ChangeKind>(kind);
            c.group = static_cast<std::uint32_t>(m.groups.size());
            c.component = string_member(cj, "component");
            c.field = string_member(cj, "field");
            c.before = member(cj, "before");
            c.after = member(cj, "after");
            c.beforeText = string_member(cj, "beforeText");
            c.afterText = string_member(cj, "afterText");
            c.tooLarge = bool_member(cj, "tooLarge");
            c.colour = bool_member(cj, "colour");
            c.count = int_member(cj, "count");
            c.children = int_member(cj, "children");
            c.parent = string_member(cj, "parent");
            c.index = int_member(cj, "index");
            if (const Json& others = member(cj, "others"); others.is_array())
                for (const Json& o : others)
                    if (o.is_string()) c.others.push_back(o.get<std::string>());
            c.file = static_cast<ChangeFileState>(std::max(0, index_of(kStates, string_member(cj, "state"))));
            c.text = bool_member(cj, "text");
            c.linesAdded = int_member(cj, "linesAdded");
            c.linesRemoved = int_member(cj, "linesRemoved");
            c.sizeBefore = u64_member(cj, "sizeBefore");
            c.sizeAfter = u64_member(cj, "sizeAfter");
            c.hashAfter = string_member(cj, "hashAfter");
            c.linesCut = bool_member(cj, "linesCut");
            const Json& lines = member(cj, "lines");
            if (lines.is_array())
                for (const Json& l : lines) {
                    if (!l.is_string() || l.get_ref<const std::string&>().empty()) continue;
                    const std::string& s = l.get_ref<const std::string&>();
                    c.lines.push_back({s[0], s.substr(1)});
                }
            m.changes.push_back(std::move(c));
        }
        g.count = static_cast<std::uint32_t>(m.changes.size()) - g.first;
        if (g.count) m.groups.push_back(std::move(g));
    }
    return m;
}

Json change_marks_json(const ChangeMarks& marks) {
    std::string text;
    text.reserve(marks.marks.size());
    for (const ChangeMark m : marks.marks) text += kMarks[static_cast<int>(m)];
    Json safety = Json::object();
    for (const auto& [entry, id] : marks.safety) safety[std::to_string(entry)] = id;
    return Json::object({{"marks", std::move(text)}, {"safety", std::move(safety)}});
}

ChangeMarks change_marks_from_json(const Json& j, std::size_t entries) {
    ChangeMarks out;
    const std::string text = string_member(j, "marks");
    for (std::size_t i = 0; i < text.size() && i < entries; ++i)
        if (text[i] == kMarks[1] || text[i] == kMarks[2])
            out.set(i, text[i] == kMarks[1] ? ChangeMark::Kept : ChangeMark::Undone);
    const Json& safety = member(j, "safety");
    if (safety.is_object())
        for (const auto& [key, id] : safety.items()) {
            if (key.empty() || key.size() > 9 || key.find_first_not_of("0123456789") != std::string::npos) continue;
            const std::size_t entry = static_cast<std::size_t>(std::stoul(key));
            if (entry < entries && id.is_string()) out.safety[entry] = id.get<std::string>();
        }
    return out;
}

// ---- undoing and putting back -------------------------------------------------------------------------------------

std::string change_name(const ChangeModel& m, std::size_t entry) {
    if (entry >= m.changes.size()) return "";
    const Change& c = m.changes[entry];
    if (c.group >= m.groups.size()) return "";
    const ChangeGroup& g = m.groups[c.group];
    if (g.isFile) return g.path;
    std::string out = g.settings ? std::string("SceneSettings") : g.entity;
    if (c.component.empty()) return out;
    if (!g.settings) out += " / " + c.component;
    if (!c.field.empty()) out += "." + c.field;
    return out;
}

namespace {

// Children that are in the scene now are not made again with their old parent.
Json without_existing(const Json& entity, const World& world) {
    Json out = entity;
    const Json& kids = member(entity, "children");
    if (kids.is_array()) {
        Json keep = Json::array();
        for (const Json& k : kids) {
            const std::string id = string_member(k, "id");
            if (!id.empty() && world.alive(world.find_by_id(id))) continue;
            keep.push_back(without_existing(k, world));
        }
        out["children"] = std::move(keep);
    }
    return out;
}

// `entity` without the named entities below it.
Json without(const Json& entity, const std::vector<std::string>& ids, int depth = 0) {
    Json out = entity;
    const Json& kids = member(entity, "children");
    if (!kids.is_array() || depth > 256) return out;
    Json keep = Json::array();
    for (const Json& k : kids)
        if (std::find(ids.begin(), ids.end(), string_member(k, "id")) == ids.end())
            keep.push_back(without(k, ids, depth + 1));
    if (keep.empty())
        out.erase("children");
    else
        out["children"] = std::move(keep);
    return out;
}

void ids_of(const Json& entity, std::set<std::string>& out, int depth = 0) {
    if (const std::string id = string_member(entity, "id"); !id.empty()) out.insert(id);
    const Json& kids = member(entity, "children");
    if (kids.is_array() && depth <= 256)
        for (const Json& k : kids) ids_of(k, out, depth + 1);
}

bool is_below(const World& world, Entity e, Entity ancestor) {
    for (Entity p = world.parent(e); world.alive(p); p = world.parent(p))
        if (p == ancestor) return true;
    return false;
}

// Before an entity is destroyed: what is inside it and was not made by the run goes back where it was before the run
// (or, when that place is gone, beside it). Without this, undoing a group the run made would take what it grouped.
void move_out(const ChangeModel& m, bool redo, const World& world, const std::vector<std::size_t>& doomed,
              const std::set<std::string>& spawned, std::vector<ChangeStep>& moves, ChangePlan& plan) {
    std::set<std::string> moved;
    for (const ChangeStep& s : moves) moved.insert(string_member(s.args, "id"));
    for (const std::size_t i : doomed) {
        const Change& c = m.changes[i];
        const Entity root = world.find_by_id(m.groups[c.group].entity);
        for (const std::string& id : c.others) {
            const Entity e = world.find_by_id(id);
            if (!world.alive(e) || moved.count(id) || !is_below(world, e, root)) continue;
            std::size_t entry = m.changes.size();  // the row of its move
            for (std::size_t k = 0; k < m.changes.size(); ++k)
                if (m.changes[k].kind == ChangeKind::EntityMoved && m.changes[k].group < m.groups.size() &&
                    m.groups[m.changes[k].group].entity == id) {
                    entry = k;
                    break;
                }
            Json args = Json::object({{"id", id}});
            const Json* target =
                entry < m.changes.size() ? &(redo ? m.changes[entry].after : m.changes[entry].before) : nullptr;
            const std::string to = target ? string_member(*target, "parent") : std::string();
            const Entity np = to.empty() ? kNullEntity : world.find_by_id(to);
            if (target && (to.empty() || spawned.count(to) || (world.alive(np) && np != e && !is_below(world, np, e) &&
                                                               np != root && !is_below(world, np, root)))) {
                args["parent"] = to;
                args["keepWorldTransform"] = false;
                const int index = int_member(*target, "index");
                if (world.alive(np) && static_cast<std::size_t>(index) <= world.children(np).size())
                    args["index"] = index;
                plan.scene.push_back(entry);
            } else {
                const Entity beside = world.parent(root);
                args["parent"] = world.alive(beside) ? world.id_of(beside) : std::string();
                args["keepWorldTransform"] = true;
            }
            moved.insert(id);
            moves.push_back({"scene.set_parent", std::move(args)});
        }
    }
}

Json entity_now(const World& world, Entity e) {
    EntityJsonOptions o;
    o.prefabs = PrefabSave::Marks;
    return entity_to_json(world, e, o);
}

}  // namespace

ChangePlan plan_change(const ChangeModel& m, std::span<const std::size_t> entries, bool redo, const World& world) {
    ChangePlan plan;
    std::vector<ChangeStep> spawns, moves, sets, removals, destroys;
    // Fields of one component go in one call: (entity, component) -> its step.
    std::map<std::pair<std::string, std::string>, std::size_t> setOf;
    std::set<std::string> spawned;
    std::map<std::string, std::size_t> added;  // parent -> children the steps before give it
    std::vector<std::size_t> doomed;           // entries whose entity is destroyed
    const auto set = [&](const std::string& id, const std::string& component, const Json& fields) {
        const auto [it, fresh] = setOf.try_emplace({id, component}, sets.size());
        if (fresh) {
            Json args = Json::object({{"component", component}, {"fields", Json::object()}});
            if (!id.empty()) args["id"] = id;
            sets.push_back({"scene.set_component", std::move(args)});
        }
        sets[it->second].args["fields"].update(fields);
    };
    // Removed entities first, so that what goes back into one finds it.
    std::vector<std::size_t> order(entries.begin(), entries.end());
    const auto makes = [&](const Change& c) {
        return c.kind == (redo ? ChangeKind::EntityAdded : ChangeKind::EntityRemoved);
    };
    std::erase_if(order, [&](std::size_t i) { return i >= m.changes.size(); });
    std::stable_partition(order.begin(), order.end(), [&](std::size_t i) { return makes(m.changes[i]); });

    for (const std::size_t i : order) {
        const Change& c = m.changes[i];
        if (c.group >= m.groups.size()) continue;
        if (c.kind == ChangeKind::File) {
            plan.files.push_back(i);
            continue;
        }
        if (c.tooLarge) {
            plan.impossible.push_back(i);
            continue;
        }
        const ChangeGroup& g = m.groups[c.group];
        const Json& target = redo ? c.after : c.before;
        const Json& left = redo ? c.before : c.after;
        const Entity e = g.settings ? kNullEntity : world.find_by_id(g.entity);
        const bool there = g.settings || world.alive(e);
        const bool gone = !there && !spawned.count(g.entity);

        if (c.kind == ChangeKind::EntityAdded || c.kind == ChangeKind::EntityRemoved) {
            if (makes(c)) {
                if (there) {
                    if (without(entity_now(world, e), c.others) == without(target, c.others)) {
                        plan.scene.push_back(i);
                    } else {
                        plan.impossible.push_back(i);  // an entity with this id is in the scene now
                    }
                    continue;
                }
                const Entity p = c.parent.empty() ? kNullEntity : world.find_by_id(c.parent);
                if (!c.parent.empty() && !world.alive(p) && !spawned.count(c.parent)) {
                    plan.impossible.push_back(i);  // what it hung from is gone
                    continue;
                }
                Json args = Json::object({{"entity", without_existing(target, world)}});
                if (!c.parent.empty()) {
                    // Back in its place among its siblings, when the parent has that many by then.
                    args["parent"] = c.parent;
                    const std::size_t has = (world.alive(p) ? world.children(p).size() : 0) + added[c.parent]++;
                    if (static_cast<std::size_t>(c.index) <= has) args["index"] = c.index;
                }
                ids_of(args["entity"], spawned);
                spawns.push_back({"scene.spawn", std::move(args)});
            } else {
                if (!there) {
                    plan.scene.push_back(i);
                    continue;
                }
                if (without(entity_now(world, e), c.others) != without(left, c.others)) plan.changed.push_back(i);
                destroys.push_back({"scene.destroy", Json::object({{"id", g.entity}})});
                doomed.push_back(i);
            }
            plan.scene.push_back(i);
            continue;
        }
        if (gone) {
            plan.impossible.push_back(i);
            continue;
        }
        if (c.kind == ChangeKind::EntityMoved) {
            const Entity p = world.parent(e);
            const std::string now = world.alive(p) ? world.id_of(p) : std::string();
            const std::string to = string_member(target, "parent");
            plan.scene.push_back(i);
            if (now == to) continue;
            if (!to.empty() && !world.alive(world.find_by_id(to)) && !spawned.count(to)) {
                plan.scene.pop_back();
                plan.impossible.push_back(i);
                continue;
            }
            if (now != string_member(left, "parent")) plan.changed.push_back(i);
            Json args = Json::object({{"id", g.entity}, {"parent", to}, {"keepWorldTransform", false}});
            // Its old place among the parent's children, when the parent still has that many.
            const Entity np = to.empty() ? kNullEntity : world.find_by_id(to);
            const int index = int_member(target, "index");
            if (world.alive(np) && static_cast<std::size_t>(index) <= world.children(np).size()) args["index"] = index;
            moves.push_back({"scene.set_parent", std::move(args)});
            continue;
        }

        const TypeInfo* t = TypeRegistry::global().find(c.component);
        if (!t) {
            plan.impossible.push_back(i);
            continue;
        }
        if (c.kind == ChangeKind::Field) {
            const FieldInfo* f = t->field(c.field);
            Json now;
            if (g.settings) {
                if (f) now = member(object_to_json(*t, &world.settings(), true), c.field.c_str());
            } else if (t->name == "EntityInfo") {
                const EntityInfo& info = world.info(e);
                if (c.field == "name") now = info.name;
                if (c.field == "active") now = info.active;
                if (c.field == "tags") now = Json(std::vector<std::string>(info.tags.begin(), info.tags.end()));
            } else if (world.get(e, *t)) {
                now = member(component_to_json(world, e, *t, true, false), c.field.c_str());
            }
            plan.scene.push_back(i);
            if (same_value(now, target)) continue;
            if (!same_value(now, left)) plan.changed.push_back(i);
            set(g.entity, c.component, Json::object({{c.field, target}}));
            continue;
        }
        // A component added or removed by the run: put it as `target` says (null = not there).
        const bool has = world.get(e, *t) != nullptr;
        Json now = has ? component_to_json(world, e, *t, true, false) : Json();
        plan.scene.push_back(i);
        if (target.is_null() ? !has : (has && now == target)) continue;
        if (left.is_null() ? has : (!has || now != left)) plan.changed.push_back(i);
        if (target.is_null()) {
            removals.push_back(
                {"scene.remove_component", Json::object({{"id", g.entity}, {"component", c.component}})});
        } else {
            set(g.entity, c.component, target);
        }
    }
    move_out(m, redo, world, doomed, spawned, moves, plan);
    std::ranges::sort(plan.scene);
    plan.scene.erase(std::unique(plan.scene.begin(), plan.scene.end()), plan.scene.end());
    for (std::vector<ChangeStep>* list : {&spawns, &moves, &sets, &removals, &destroys})
        for (ChangeStep& s : *list) plan.steps.push_back(std::move(s));
    return plan;
}

}  // namespace fa::editor
