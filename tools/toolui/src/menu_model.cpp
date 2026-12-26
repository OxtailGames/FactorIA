#include "fa/toolui/menu_model.h"

#include <algorithm>
#include <cctype>
#include <unordered_set>

#include "fa/toolui/tree.h"

namespace fa::toolui::menus {

namespace {

// Menus of menus deeper than this are not walked: a tree that holds itself must end.
constexpr int kMaxWalkDepth = 16;

void collect_at_names(const std::vector<Item>& items, std::vector<std::string>& out, int depth) {
    for (const Item& i : items) {
        if (!i.atName.empty()) out.push_back(i.atName);
        if (depth < kMaxWalkDepth) collect_at_names(i.children, out, depth + 1);
    }
}

void collect_actions(std::span<const Item> items, const std::string& key, const std::string& path,
                     const Item* off, std::vector<ActionRef>& out, int depth) {
    const std::vector<std::string> keys = sibling_keys(items, items.size());
    for (std::size_t n = 0; n < items.size(); ++n) {
        const Item& i = items[n];
        if (i.is_separator()) continue;
        const std::string id = key + escaped_key(keys[n]);
        const Item* by = off ? off : i.is_enabled() ? nullptr : &i;
        if (!i.is_menu()) {
            out.push_back({&i, id, path, by == nullptr, by ? by->reason : i.reason});
        } else if (depth < kMaxWalkDepth) {
            collect_actions(i.children, id + "/", path.empty() ? i.label : path + " > " + i.label, by, out, depth + 1);
        }
    }
}

}  // namespace

Item Item::without_children() const {
    Item c;
    c.kind = kind;
    c.label = label;
    c.key = key;
    c.shortcut = shortcut;
    c.macShortcut = macShortcut;
    c.icon = icon;
    c.enabled = enabled;
    c.enabledFn = enabledFn;
    c.reason = reason;
    c.checked = checked;
    c.yieldsToText = yieldsToText;
    c.tooltip = tooltip;
    c.tooltipFn = tooltipFn;
    c.atName = atName;
    c.action = action;
    c.lazyChildren = lazyChildren;
    return c;
}

Item action(std::string label, std::function<void()> fn, bool enabled) {
    Item i;
    i.label = std::move(label);
    i.action = std::move(fn);
    i.enabled = enabled;
    return i;
}

Item separator() {
    Item i;
    i.kind = Item::Kind::Separator;
    return i;
}

Item submenu(std::string label, std::vector<Item> children, bool enabled) {
    Item i;
    i.kind = Item::Kind::Menu;
    i.label = std::move(label);
    i.children = std::move(children);
    i.enabled = enabled;
    return i;
}

Item lazy_submenu(std::string label, std::function<std::vector<Item>()> make, bool enabled) {
    Item i;
    i.kind = Item::Kind::Menu;
    i.label = std::move(label);
    i.lazyChildren = std::move(make);
    i.enabled = enabled;
    return i;
}

Shortcut menu_shortcut(std::string_view text) {
    if (text.empty()) return {};
    std::string read(text);
    // "Ctrl+" as a modifier only: the parts before the key.
    for (std::size_t at = 0; at + 5 <= read.size(); ++at) {
        if (at != 0 && read[at - 1] != '+') continue;
        std::string part = read.substr(at, 5);
        for (char& c : part) c = char(std::tolower(static_cast<unsigned char>(c)));
        if (part == "ctrl+") read.replace(at, 5, "Mod+");
    }
    const Result<Shortcut> parsed = parse_shortcut(read);
    return parsed ? parsed.value() : Shortcut{};
}

const Item* find_by_at_name(const std::vector<Item>& items, const std::string& atName) {
    for (const Item& i : items) {
        if (i.atName == atName) return &i;
        if (const Item* c = find_by_at_name(i.children, atName)) return c;
    }
    return nullptr;
}

std::vector<std::string> at_names(const std::vector<Item>& items) {
    std::vector<std::string> out;
    collect_at_names(items, out, 0);
    return out;
}

std::vector<std::string> sibling_keys(std::span<const Item> items, std::size_t most) {
    std::vector<std::string> keys;
    const std::size_t count = std::min(items.size(), most);
    keys.reserve(count);
    std::unordered_set<std::string> taken;
    for (std::size_t i = 0; i < count; ++i) {
        std::string key(items[i].is_separator() ? std::string_view("-") : std::string_view(items[i].stable_key()));
        if (key.empty()) key = "item";
        if (key.size() > kMaxKeyBytes - 8) key.resize(kMaxKeyBytes - 8);
        const std::string base = key;
        for (int n = 2; !taken.insert(key).second; ++n) key = base + "#" + std::to_string(n);
        keys.push_back(std::move(key));
    }
    return keys;
}

std::vector<ActionRef> actions(std::span<const Item> items) {
    std::vector<ActionRef> out;
    collect_actions(items, {}, {}, nullptr, out, 0);
    return out;
}

std::string escaped_key(std::string_view key) {
    std::string out;
    out.reserve(key.size());
    for (const char c : key) {
        if (c == '/')
            out += "%2F";
        else if (c == '%')
            out += "%25";
        else
            out += c;
    }
    return out;
}

}  // namespace fa::toolui::menus
