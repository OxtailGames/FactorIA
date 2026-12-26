// The drop-down and the search box (fa/toolui/widgets/menus.h): a field or a box with a list of rows under it.
#include <algorithm>
#include <cmath>
#include <numeric>

#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/menus.h"
#include "widgets/overlay.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr int kVisibleRows = 12;
constexpr std::size_t kMaxRecent = 20;

// One row of a list: an option (or entry) or the name of a group.
struct Row {
    int item = -1;  // -1: a heading
    std::string heading;
};

// A row of the last build: what a click or the pointer can have been on.
struct Seen {
    std::string id;  // of its node
    std::string key;
    int item = -1;
};

// The list that was last shown: what the keyboard and the pointer move over.
struct ListState {
    bool open = false;
    bool refocus = false;  // the keyboard goes back to the box
    std::string query;
    std::string active;        // the key of the row that Enter chooses
    bool moved = false;        // the user chose it, by the arrows or the pointer, since the query changed
    std::uint64_t reset = 0;   // SearchBoxProps::reset
    std::uint64_t listed = 0;  // the SearchBoxProps::revision whose list was last shown
    Vec2 pointer{-1.0f, -1.0f};
    std::uint64_t atOpen = 0;  // Ui::pointer_stirred() when it opened
    std::vector<Seen> seen;    // the first `shown` are those of the last build
    std::size_t shown = 0;
    widget::TypeAhead typed;
};

// What was worked out from the options or the entries, kept until they, the texts or the query change. So a build of a
// list that nothing happened to costs the rows in sight, however many there are.
struct ListCache {
    std::uint64_t revision = 0;  // 0: nothing is kept
    std::uint64_t texts = 0;     // Strings::generation()
    std::size_t count = 0;

    bool sought = false;  // `at` and `value` hold
    std::string value;
    int at = -1;  // the option of `value`

    bool looked = false, icons = false;  // some of them has an icon

    bool hasRows = false, allowNone = false;
    std::string query;
    std::vector<std::string> recent;
    std::vector<Row> rows;
    int activeRow = -1;
};

ListCache& cache_of(Ui& ui, const std::string& id, std::uint64_t revision, std::size_t count) {
    ListCache& cache = ui.state_while_declared<ListCache>(id);
    const std::uint64_t texts = ui.strings().generation();
    if (revision == 0 || cache.revision != revision || cache.count != count || cache.texts != texts) {
        cache = ListCache{};
        cache.revision = revision;
        cache.count = count;
        cache.texts = texts;
    }
    return cache;
}

// The row whose key is `wanted`, -1: none. `key_of` gives the key of the item of a row.
template <class KeyOf>
int find_row(Ui& ui, ListCache& cache, std::string_view wanted, const KeyOf& key_of) {
    const std::vector<Row>& rows = cache.rows;
    const auto is = [&](int i) {
        return rows[std::size_t(i)].item >= 0 && key_of(rows[std::size_t(i)].item) == wanted;
    };
    if (cache.activeRow >= 0 && cache.activeRow < int(rows.size()) && is(cache.activeRow)) return cache.activeRow;
    cache.activeRow = -1;
    for (int i = 0; i < int(rows.size()) && cache.activeRow < 0; ++i) {
        ui.note_work(1);
        if (is(i)) cache.activeRow = i;
    }
    return cache.activeRow;
}

// Keeps the id of a row just declared, for the next build.
void see(Ui& ui, ListState& state, NodeIndex node, int item, std::string_view key) {
    if (node == kNoNode) return;  // two rows of one key, or a full tree: the error says it
    if (state.shown == state.seen.size()) state.seen.emplace_back();
    Seen& seen = state.seen[state.shown++];
    seen.id = ui.node(node).id;
    seen.key = key;
    seen.item = item;
    ui.note_work(1);
}

float row_height(const Ui& ui) { return ui.theme().size(Size::Control); }

// The height of the list as it was, logical.
float view_height(const Ui& ui, const std::string& area, std::size_t rows) {
    const Rect last = ui.last_rect(area);
    if (last.h > 0.0f) return last.h / ui.scale();
    return row_height(ui) * float(std::min<std::size_t>(rows, kVisibleRows));
}

void reveal_row(Ui& ui, const std::string& area, std::size_t row, std::size_t rows) {
    const float height = row_height(ui), view = view_height(ui, area, rows);
    const float top = height * float(row);
    float offset = ui.scroll_offset(area).y;
    if (top < offset)
        offset = top;
    else if (top + height > offset + view)
        offset = top + height - view;
    else
        return;
    ui.set_scroll(area, {0.0f, std::max(0.0f, offset)});
}

// A scroll area with the rows that can be seen, and room for the others: 5,000 rows cost what 12 do. `all` declares
// every row, for a short list whose rows take the keyboard.
template <class Declare>
void declare_rows(Ui& ui, const std::string& popup, std::size_t rows, bool all, const Declare& declare,
                  std::size_t most_shown = kVisibleRows) {
    const float height = row_height(ui);
    NodeDesc list;
    list.kind = "rows";
    list.layout.scroll = ScrollAxis::Y;
    list.layout.minHeight = 0.0f;
    list.layout.maxHeight = height * float(most_shown);
    list.input.group = all ? FocusGroup::Vertical : FocusGroup::None;
    ui.open("rows", list);
    std::size_t first = 0, end = rows;
    if (!all) {
        const std::string area = popup + "/rows";
        const float view = view_height(ui, area, rows);
        const float most = std::max(0.0f, height * float(rows) - view);
        const float offset = std::clamp(ui.scroll_offset(area).y, 0.0f, most);
        const std::size_t top = std::size_t(offset / height);
        first = top > 2 ? std::min(rows, top - 2) : 0;
        end = std::min(rows, first + std::size_t(std::max(0.0f, view) / height) + 6);
    }
    const auto room = [&](std::string_view key, std::size_t count) {
        if (count == 0) return;
        NodeDesc gap;
        gap.kind = "space";
        gap.layout.height = height * float(count);
        gap.layout.shrink = 0.0f;
        ui.leaf(key, gap);
    };
    room("above", first);
    for (std::size_t i = first; i < end && !ui.full(); ++i) declare(i);
    room("below", rows - end);
    ui.close();
}

void heading_row(Ui& ui, std::size_t index, const std::string& text) {
    NodeDesc desc;
    desc.kind = "group";
    desc.layout.direction = Direction::Row;
    desc.layout.align = Align::Center;
    desc.layout.paddingX = Space::X8;
    desc.layout.height = row_height(ui);
    desc.layout.shrink = 0.0f;
    ui.open("group:" + std::to_string(index), desc);
    NodeDesc name;
    name.kind = "text";
    name.role = Role::Text;
    name.text = literal_text(text);
    name.look.font = FontStep::Small;
    name.decor.ink = ColorRole::TextDim;
    ui.leaf("name", name);
    ui.close();
}

NodeDesc option_row(const Ui& ui, const Text& name, bool enabled, const Text& reason, bool lit) {
    NodeDesc desc;
    desc.kind = "option";
    desc.role = Role::ListItem;
    desc.name = name;
    desc.enabled = enabled;
    if (!enabled) desc.reason = reason;
    desc.input.click = desc.input.hover = desc.input.motion = true;
    desc.layout.direction = Direction::Row;
    desc.layout.align = Align::Center;
    desc.layout.gap = Space::X8;
    desc.layout.paddingX = Space::X8;
    desc.layout.height = row_height(ui);
    desc.layout.shrink = 0.0f;
    desc.decor.skin = Skin::Choice;
    desc.decor.lit = lit;
    return desc;
}

// The mark of a row whose thing is open: the word, and with a close icon the button that closes it.
void mark_cell(Ui& ui, bool closable) {
    NodeDesc mark;
    mark.kind = closable ? "button" : "openMark";
    mark.role = closable ? Role::Button : Role::Text;
    mark.name = closable ? Text("toolui.close"_k) : Text("toolui.isOpen"_k);
    if (closable) {
        mark.tooltip = "toolui.close"_k;
        mark.input.click = mark.input.hover = true;  // no stop of the keyboard: it stays in the search field
        mark.decor.skin = Skin::Quiet;
    }
    mark.layout.direction = Direction::Row;
    mark.layout.align = Align::Center;
    mark.layout.gap = Space::X4;
    mark.layout.paddingX = Space::X4;
    mark.layout.shrink = 0.0f;
    ui.open("mark", mark);
    widget::text_cell(ui, "state", "toolui.isOpen"_k, ColorRole::TextDim);
    if (closable) widget::icon_cell(ui, "x", Icon::Close);
    ui.close();
}

std::string row_key(std::string_view key) { return widget::node_key("o:", key); }

// Up, Down, Page Up and Page Down of a search field, over the rows that can be chosen. Returns the new row.
template <class Selectable>
int step_rows(const Response& field, int from, std::size_t rows, int page, const Selectable& selectable) {
    int at = from;
    const auto move = [&](int step, int times) {
        for (int n = 0; n < times; ++n) {
            int next = at + step;
            while (next >= 0 && next < int(rows) && !selectable(std::size_t(next))) next += step;
            if (next < 0 || next >= int(rows)) return;
            at = next;
        }
    };
    for (const FieldInput& input : field.input) {
        if (input.kind != FieldInput::Kind::Key || input.modifiers != 0) continue;
        if (input.key == UiKey::Down) move(1, 1);
        if (input.key == UiKey::Up) move(-1, 1);
        if (input.key == UiKey::PageDown) move(1, page);
        if (input.key == UiKey::PageUp) move(-1, page);
    }
    return at;
}

// Whether the pointer has moved since the last build, over an open list and with no key after it: only then does the
// row under it take the lead, so that a mouse that rests there takes nothing from the keyboard.
bool pointer_leads(const Ui& ui, const std::string& popup, ListState& state) {
    const Response over = ui.response(popup);
    const Rect rect = ui.last_rect(popup);
    const Vec2 at{rect.x + over.pointer.x * ui.scale(), rect.y + over.pointer.y * ui.scale()};
    const bool moved = std::abs(at.x - state.pointer.x) + std::abs(at.y - state.pointer.y) > 0.5f;
    state.pointer = at;
    return moved && ui.pointer_stirred() != 0 && ui.pointer_stirred() != state.atOpen;
}

// ---- The drop-down ----------------------------------------------------------------------------------------------------

int option_of(Ui& ui, std::span<const DropOption> options, std::string_view value) {
    for (std::size_t i = 0; i < options.size(); ++i)
        if (options[i].key == value) {
            ui.note_work(i + 1);
            return int(i);
        }
    ui.note_work(options.size());
    return -1;
}

// The rows of the list: "None", the options by group, or what answers the query, the best first.
std::vector<Row> option_rows(Ui& ui, const DropDownProps& props, const std::string& query) {
    const Strings& strings = ui.strings();
    const std::span<const DropOption> options = props.options;
    ui.note_work(options.size());
    std::vector<Row> rows;
    rows.reserve(options.size() + 1);
    if (query.empty()) {
        if (props.allowNone) rows.push_back({int(options.size()), {}});
        std::string group, now;
        for (std::size_t i = 0; i < options.size(); ++i) {
            strings.resolve_into(options[i].group, now);
            if (now != group && !now.empty()) rows.push_back({-1, now});
            group = now;
            rows.push_back({int(i), {}});
        }
        return rows;
    }
    std::vector<std::pair<int, int>> found;  // rank, option
    std::string name;
    for (std::size_t i = 0; i < options.size(); ++i) {
        strings.resolve_into(options[i].name, name);
        const int rank = search_rank(name, {}, query);
        if (rank >= 0) found.emplace_back(rank, int(i));
    }
    std::sort(found.begin(), found.end());
    for (const auto& hit : found) rows.push_back({hit.second, {}});
    return rows;
}

// The options of a drop-down from data, made again only when what is written changes.
struct DataOptions {
    DataSeen seen;
    std::vector<DropOption> options;
    std::uint64_t revision = 0;
};

std::vector<DropOption> options_from(const Json& list) {
    std::vector<DropOption> options;
    const auto text = [](const Json& v) {
        return v.is_string() ? literal_text(v.get<std::string>()) : Text::localized(v);
    };
    for (const Json& from : list) {
        DropOption option;
        option.key = from.is_string() ? from.get<std::string>() : from.value("id", std::string());
        option.name = literal_text(option.key);
        if (from.is_object()) {
            if (from.contains("name")) option.name = text(from["name"]);
            if (from.contains("group")) option.group = text(from["group"]);
            if (from.contains("reason")) option.reason = text(from["reason"]);
            if (from.contains("tooltip")) option.tooltip = text(from["tooltip"]);
            if (from.contains("icon")) option.icon = icon_from_name(from["icon"].get<std::string>());
            option.enabled = from.value("enabled", true);
        }
        options.push_back(std::move(option));
    }
    return options;
}

void declare_drop_down(DataNode& node) {
    DataOptions& held = node.ui.state_while_declared<DataOptions>(node.ui.child_id(node.key));
    if (node.changed(held.seen, "choices")) {
        static const Json kNone = Json::array();
        const auto list = node.props.find("choices");
        held.options = options_from(list != node.props.end() ? *list : kNone);
        ++held.revision;
        node.ui.note_work(held.options.size());
    }
    DropDownProps props;
    widget::common_from_data(props, node);
    props.name = node.name;
    props.options = held.options;
    props.revision = held.revision;
    props.mixed = widget::bool_prop(node.props, "mixed", false);
    props.allowNone = widget::bool_prop(node.props, "allowNone", false);
    std::string& value =
        widget::data_value(node.ui, node.ui.child_id(node.key), widget::text_prop(node.props, "value"));
    props.value = value;
    const DropDownResult result = drop_down(node.ui, node.key, props);
    if (result.changed) value = result.value;
}

}  // namespace

SearchQuery::SearchQuery(std::string_view query) : wanted_(fold_for_search(query)) {
    for (std::size_t from = 0; from < wanted_.size();) {
        const std::size_t space = std::min(wanted_.find(' ', from), wanted_.size());
        if (space > from) words_.emplace_back(from, space - from);
        from = space + 1;
    }
}

int SearchQuery::rank(std::string_view in, std::string_view more) const {
    if (words_.empty()) return 0;
    if (in == wanted_) return 0;
    if (in.starts_with(wanted_)) return 1;
    const auto every = [&](const auto& test) {
        for (const auto& [from, size] : words_)
            if (!test(std::string_view(wanted_).substr(from, size))) return false;
        return true;
    };
    const auto starts_word = [&](std::string_view word) {
        for (std::size_t at = in.find(word); at != std::string_view::npos; at = in.find(word, at + 1))
            if (at == 0 || std::string_view(" _-./:").find(in[at - 1]) != std::string_view::npos) return true;
        return false;
    };
    if (every(starts_word)) return 2;
    const auto inName = [&](std::string_view word) { return in.find(word) != std::string_view::npos; };
    if (every(inName)) return 3;
    std::size_t at = 0;
    const auto inOrder = [&](std::string_view word) {
        for (const char c : word) {
            at = in.find(c, at);
            if (at == std::string_view::npos) return false;
            ++at;
        }
        return true;
    };
    if (every(inOrder)) return 4;
    if (more.empty()) return -1;
    const auto anywhere = [&](std::string_view word) {
        return inName(word) || more.find(word) != std::string_view::npos;
    };
    return every(anywhere) ? 5 : -1;
}

int search_rank(std::string_view name, std::string_view detail, std::string_view query) {
    const SearchQuery wanted(query);
    const std::string in = fold_for_search(name);
    const int rank = wanted.rank(in);
    if (rank >= 0 || detail.empty()) return rank;
    return wanted.rank(in, fold_for_search(detail));
}

std::vector<std::size_t> search_order(const Strings& strings, std::span<const SearchEntry> entries,
                                      std::string_view query, std::span<const std::string> recent) {
    struct Hit {
        int rank = 0;
        std::size_t used = 0, index = 0;
    };
    const bool everything = query.find_first_not_of(' ') == std::string_view::npos;
    std::vector<Hit> hits;
    hits.reserve(entries.size());
    std::string name, detail;
    for (std::size_t i = 0; i < entries.size(); ++i) {
        Hit hit{0, recent.size(), i};
        if (!everything) {
            strings.resolve_into(entries[i].name, name);
            strings.resolve_into(entries[i].detail, detail);
            hit.rank = search_rank(name, detail, query);
            if (hit.rank < 0) continue;
        }
        const auto used = std::find(recent.begin(), recent.end(), entries[i].key);
        hit.used = std::size_t(used - recent.begin());
        hits.push_back(hit);
    }
    std::sort(hits.begin(), hits.end(), [](const Hit& a, const Hit& b) {
        if (a.rank != b.rank) return a.rank < b.rank;
        if (a.used != b.used) return a.used < b.used;
        return a.index < b.index;
    });
    // Those of one section together, where the first of them is; with no query the recent ones stay on top.
    std::vector<std::size_t> out;
    out.reserve(hits.size());
    std::vector<std::pair<std::string, std::vector<std::size_t>>> sections;
    for (const Hit& hit : hits) {
        if (everything && hit.used < recent.size()) {
            out.push_back(hit.index);
            continue;
        }
        const std::string section = strings.resolve(entries[hit.index].section);
        auto at = std::find_if(sections.begin(), sections.end(), [&](const auto& s) { return s.first == section; });
        if (at == sections.end()) at = sections.insert(sections.end(), {section, {}});
        at->second.push_back(hit.index);
    }
    for (const auto& section : sections) out.insert(out.end(), section.second.begin(), section.second.end());
    return out;
}

std::vector<SearchEntry> menu_search_entries(std::span<const menus::Item> items, bool mac) {
    std::vector<SearchEntry> out;
    for (const menus::ActionRef& action : menus::actions(items)) {
        const menus::Item& item = *action.item;
        SearchEntry entry;
        entry.key = action.key;
        entry.name = literal_text(item.label);
        entry.section = literal_text(action.path);
        entry.detail = literal_text(item.tooltip_text());
        const std::string& written = item.shortcut_for(mac);
        const Shortcut keys = menus::menu_shortcut(written);
        entry.shortcut = keys.empty() ? written : shortcut_label(keys, mac);
        entry.icon = item.icon;
        entry.enabled = action.enabled;
        entry.reason = literal_text(action.reason);
        out.push_back(std::move(entry));
    }
    return out;
}

DropDownResult drop_down(Ui& ui, std::string_view key, const DropDownProps& props) {
    DropDownResult out;
    const std::string id = ui.child_id(key);
    const std::string popup = ui.child_id(std::string(key) + ".list");
    const std::string field = popup + "/search", area = popup + "/rows";
    ListState& state = ui.state_while_declared<ListState>(id);
    if (ui.edit_retarget(id)) state = {};  // the list open on another object's value closes
    const Response response = ui.response(id);
    const std::span<const DropOption> options = props.options;
    ListCache& cache = cache_of(ui, id, props.revision, options.size());
    const bool searching = options.size() >= kSearchOptions;
    const int none = int(options.size());  // the row "None"
    const bool usable = props.enabled && props.shown;

    std::string value = props.value;
    const auto choose = [&](const std::string& to) {
        if (to == value && !props.mixed) return;
        ui.edit_set(id, props.mixed ? Json() : Json(value), to);
        value = to;
        out.changed = out.committed = true;
    };
    const auto key_of = [&](int item) { return item < none ? options[std::size_t(item)].key : std::string(); };
    const auto selectable = [&](const Row& row) {
        return row.item == none || (row.item >= 0 && options[std::size_t(row.item)].enabled);
    };
    // The option of a value, looked up once for as long as neither changes.
    const auto at_of = [&](const std::string& wanted) {
        if (!cache.sought || cache.value != wanted) {
            cache.sought = true;
            cache.value = wanted;
            cache.at = option_of(ui, options, wanted);
        }
        return cache.at;
    };
    const auto rows_for = [&](const std::string& query) -> const std::vector<Row>& {
        if (!cache.hasRows || cache.query != query || cache.allowNone != props.allowNone) {
            cache.hasRows = true;
            cache.query = query;
            cache.allowNone = props.allowNone;
            cache.rows = option_rows(ui, props, query);
            cache.activeRow = -1;
        }
        return cache.rows;
    };

    bool opening = false;
    if (state.refocus) {
        state.refocus = false;
        ui.set_focus(id);
    }
    if (!state.open && response.clicked()) opening = true;
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || state.open) continue;
        if (input.key != UiKey::Down && input.key != UiKey::Up) continue;
        if (input.modifiers == mods::kAlt) {
            opening = true;
        } else if (input.modifiers == 0) {  // the next value, without opening
            const int step = input.key == UiKey::Down ? 1 : -1;
            const int first = props.allowNone ? -1 : 0;
            int at = value.empty() && props.allowNone ? -1 : at_of(value);
            if (!value.empty() && at_of(value) < 0) at = -2;
            if (props.mixed) at = -2;
            int next = at == -2 ? (step > 0 ? first : int(options.size()) - 1) : at + step;
            while (next >= 0 && next < int(options.size()) && !options[std::size_t(next)].enabled) next += step;
            if (next >= first && next < int(options.size()))
                choose(next < 0 ? std::string() : options[std::size_t(next)].key);
        }
    }
    if (response.setValue && response.setValue->is_string()) {
        const std::string to = response.setValue->get<std::string>();
        const int at = option_of(ui, options, to);
        if (to.empty() ? props.allowNone : at >= 0 && options[std::size_t(at)].enabled) choose(to);
    }
    if (opening && usable) {
        state = ListState{};
        state.open = true;
        state.active = value;
        state.atOpen = ui.pointer_stirred();
    }
    if (!usable) state.open = false;

    if (state.open && !opening) {
        if (ui.response(popup).dismissed) {
            state.open = false;
            ui.set_focus(id);
        } else {
            // What was on the screen: a press or the pointer on one of its rows.
            const bool leads = pointer_leads(ui, popup, state);
            std::string typed;
            for (std::size_t i = 0; i < state.shown; ++i) {
                const Seen& row = state.seen[i];
                ui.note_work(1);
                // The options may have changed since: the row "None" is the one without a key.
                if (row.item > none || (row.item == none && !row.key.empty()) ||
                    (row.item < none && options[std::size_t(row.item)].key != row.key))
                    continue;
                const bool can = row.item == none || options[std::size_t(row.item)].enabled;
                const Response over = ui.response(row.id);
                if (over.clicked() && can) {
                    choose(row.key);
                    state.open = false;
                    ui.set_focus(id);
                    break;
                }
                if (over.hovered && leads && can) {
                    state.active = row.key;
                    if (!searching) ui.set_focus(row.id);
                }
                if (!searching)
                    for (const FieldInput& input : over.input)
                        if (input.kind != FieldInput::Kind::Key) typed += input.text;
                if (!searching && over.focused) state.active = row.key;
            }
            if (!typed.empty() && state.open) {
                const std::vector<Row>& rows = rows_for(state.query);
                bool again = false;
                const std::string_view wanted = state.typed.add(typed, ui.now(), again);
                const int from = std::max(0, find_row(ui, cache, state.active, key_of)) + (again ? 1 : 0);
                for (std::size_t n = 0; n < rows.size(); ++n) {
                    const Row& row = rows[(std::size_t(from) + n) % rows.size()];
                    ui.note_work(1);
                    if (!selectable(row) || row.item >= none) continue;
                    if (!fold_for_search(ui.strings().resolve(options[std::size_t(row.item)].name)).starts_with(wanted))
                        continue;
                    state.active = options[std::size_t(row.item)].key;
                    ui.set_focus(area + "/" + menus::escaped_key(row_key(state.active)));
                    break;
                }
            }
        }
    }

    // ---- The closed box -----------------------------------------------------------------------------------------------
    const int at = at_of(value);
    Text shown;
    ColorRole ink = ColorRole::Text;
    if (props.mixed && !out.changed) {
        shown = "toolui.mixed"_k;
        ink = ColorRole::TextDim;
    } else if (at >= 0) {
        shown = options[std::size_t(at)].name;
    } else if (value.empty()) {
        shown = "toolui.none"_k;
        ink = ColorRole::TextDim;
    } else {
        shown = Text("toolui.missing"_k, Json{{"value", value}});
        ink = ColorRole::Danger;
    }
    NodeDesc box;
    box.kind = "dropDown";
    box.role = Role::ComboBox;
    box.name = props.name;
    box.input.click = box.input.focus = box.input.arrows = box.input.hover = box.input.set = true;
    box.layout.direction = Direction::Row;
    box.layout.align = Align::Center;
    box.layout.gap = Space::X6;
    box.layout.paddingX = Space::X8;
    box.layout.height = ui.theme().size(Size::Control);
    box.layout.width = ui.theme().size(Size::Field);
    box.decor.skin = Skin::Button;
    box.decor.ring = true;
    widget::apply_common(box, props);
    if (!props.mixed || out.changed) box.value = value;
    out.node = ui.open(key, box);
    if (at >= 0 && options[std::size_t(at)].icon && !(props.mixed && !out.changed))
        widget::icon_cell(ui, "icon", options[std::size_t(at)].icon);
    NodeDesc text;
    text.kind = "text";
    text.text = shown;
    text.layout.grow = 1.0f;
    text.layout.minWidth = 0.0f;
    text.decor.ink = ink;
    ui.leaf("text", text);
    widget::icon_cell(ui, "chevron", Icon::ChevronDown, ColorRole::TextDim);
    ui.close();
    widget::note_response(out, response);
    out.value = value;

    // ---- The list -----------------------------------------------------------------------------------------------------
    if (!state.open) return out;
    Overlay where;
    where.anchor = id;
    where.offset = Space::X2;
    where.matchWidth = true;
    NodeDesc panel = widget::popup_desc("dropDownList", Role::List, props.name, where);
    panel.input.dismiss = Dismiss::Swallow;
    panel.input.motion = panel.input.hover = true;
    panel.layout.minWidth = ui.theme().size(Size::Field);
    ui.open(std::string(key) + ".list", panel);

    bool submitted = false;
    bool changedQuery = false;
    const Response typedIn = searching ? ui.response(field) : Response{};
    if (searching) {
        TextFieldProps search;
        search.name = "toolui.search"_k;
        search.placeholder = "toolui.search"_k;
        search.value = state.query;
        search.search = true;
        search.reportsEdits = false;  // what is searched for changes nothing
        const TextFieldResult typed = text_field(ui, "search", search);
        changedQuery = typed.value != state.query;
        state.query = typed.value;
        submitted = typed.submitted;
        if (opening) ui.set_focus(field);
    }
    const std::vector<Row>& rows = rows_for(state.query);
    int active = find_row(ui, cache, state.active, key_of);
    const auto can = [&](std::size_t i) { return selectable(rows[i]); };
    if (active < 0 || changedQuery) {
        active = -1;
        for (std::size_t i = 0; i < rows.size() && active < 0; ++i)
            if (can(i)) active = int(i);
        if (changedQuery) ui.set_scroll(area, {0.0f, 0.0f});
    }
    if (searching) {
        const int page = std::max(1, int(view_height(ui, area, rows.size()) / row_height(ui)) - 1);
        const int to = step_rows(typedIn, active, rows.size(), page, can);
        if (to != active || opening) {
            active = to;
            if (active >= 0) reveal_row(ui, area, std::size_t(active), rows.size());
        }
    }
    if (active >= 0) state.active = key_of(rows[std::size_t(active)].item);
    cache.activeRow = active;

    if (!cache.looked) {
        cache.looked = true;
        ui.note_work(options.size());
        for (const DropOption& option : options) cache.icons = cache.icons || option.icon.has_value();
    }
    const bool icons = cache.icons;
    state.shown = 0;
    // The list opens on what is chosen; a searched one was brought to it above.
    if (opening && !searching && active >= 0) {
        ui.set_scroll(area, {});
        reveal_row(ui, area, std::size_t(active), rows.size());
    }
    declare_rows(ui, popup, rows.size(), !searching, [&](std::size_t i) {
        const Row& row = rows[i];
        if (row.item < 0) {
            heading_row(ui, i, row.heading);
            return;
        }
        const DropOption* option = row.item < none ? &options[std::size_t(row.item)] : nullptr;
        const std::string rowKey = key_of(row.item);
        const bool chosen = !props.mixed && rowKey == value;
        NodeDesc desc = option_row(ui, option ? option->name : Text("toolui.none"_k), !option || option->enabled,
                                   option ? option->reason : Text(), searching && int(i) == active);
        if (option) desc.tooltip = option->tooltip;
        if (chosen) desc.value = true;
        desc.input.focus = !searching;
        see(ui, state, ui.open(row_key(rowKey), desc), row.item, rowKey);
        widget::icon_cell(ui, "mark", chosen ? std::optional<Icon>(Icon::Check) : std::nullopt);
        if (icons) widget::icon_cell(ui, "icon", option ? option->icon : std::nullopt);
        widget::text_cell(ui, "name", desc.name, option ? ColorRole::Text : ColorRole::TextDim, 1.0f);
        ui.close();
    });
    if (rows.empty()) widget::text_cell(ui, "empty", "toolui.noResults"_k, ColorRole::TextDim);
    ui.close();
    if (opening && !searching && active >= 0) ui.set_focus(area + "/" + menus::escaped_key(row_key(state.active)));

    if (submitted && active >= 0) {
        choose(key_of(rows[std::size_t(active)].item));
        out.value = value;
        state.open = false;
        state.refocus = true;
        ui.invalidate();
    }
    out.open = state.open;
    return out;
}

SearchBoxResult search_box(Ui& ui, std::string_view key, const SearchBoxProps& props) {
    SearchBoxResult out;
    const std::string id = ui.child_id(key);
    const std::string popup = ui.child_id(std::string(key) + ".results");
    const std::string area = popup + "/rows";
    ListState& state = ui.state_while_declared<ListState>(id);
    const Response typedIn = ui.response(id);
    const bool inl = props.inlineResults;
    const bool reset = state.reset != props.reset;
    if (reset) {
        state.reset = props.reset;
        state.query.clear();
        state.active.clear();
        state.open = false;
    }
    const bool dismissed = !inl && state.open && ui.response(popup).dismissed;
    const std::span<const SearchEntry> entries = props.entries;
    const std::span<const std::string> recent =
        props.recent ? std::span<const std::string>(*props.recent) : std::span<const std::string>();
    const bool usable = props.enabled && props.shown;

    ListCache& cache = cache_of(ui, id, props.revision, entries.size());
    const auto rows_of = [&](const std::string& query) {
        ui.note_work(entries.size());
        std::vector<std::size_t> order;
        if (props.ranked) {
            order.resize(entries.size());
            std::iota(order.begin(), order.end(), std::size_t(0));
        } else {
            order = search_order(ui.strings(), entries, query, recent);
        }
        std::vector<Row> rows;
        rows.reserve(order.size() + 8);
        std::string group, now;
        for (const std::size_t i : order) {
            if (query.empty() && std::find(recent.begin(), recent.end(), entries[i].key) != recent.end())
                now = ui.strings().resolve("toolui.recent"_k);
            else
                ui.strings().resolve_into(entries[i].section, now);
            if (now != group && !now.empty()) rows.push_back({-1, now});
            group = now;
            rows.push_back({int(i), {}});
        }
        return rows;
    };
    // The answer is worked out when the query, the entries or what was used last change.
    const auto rows_for = [&](const std::string& query) -> const std::vector<Row>& {
        if (!cache.hasRows || cache.query != query || !std::ranges::equal(cache.recent, recent)) {
            cache.hasRows = true;
            cache.query = query;
            cache.recent.assign(recent.begin(), recent.end());
            cache.rows = rows_of(query);
            cache.activeRow = -1;
        }
        return cache.rows;
    };
    const auto key_of = [&](int entry) -> const std::string& { return entries[std::size_t(entry)].key; };
    const auto usableEntry = [&](int entry) { return props.choosesDisabled || entries[std::size_t(entry)].enabled; };
    const auto choose = [&](std::size_t entry) {
        out.chosen = entries[entry].key;
        state.open = false;
        state.query.clear();
        state.active.clear();
    };

    // A press or the pointer on a row of what was on the screen.
    if (state.open && !dismissed) {
        const bool leads = pointer_leads(ui, popup, state);
        for (std::size_t i = 0; i < state.shown; ++i) {
            const Seen& row = state.seen[i];
            ui.note_work(1);
            if (std::size_t(row.item) >= entries.size() || key_of(row.item) != row.key) continue;
            if (entries[std::size_t(row.item)].closable && ui.response(row.id + "/mark").clicked()) {
                out.closed = row.key;
                ui.set_focus(id);
                continue;
            }
            if (!usableEntry(row.item)) continue;
            const Response over = ui.response(row.id);
            if (over.clicked()) {
                choose(std::size_t(row.item));
                ui.set_focus(id);
                break;
            }
            if (over.hovered && leads) {
                state.active = key_of(int(row.item));
                state.moved = true;
            }
        }
    }

    TextFieldProps field;
    field.name = props.name;
    field.placeholder = props.placeholder.empty() ? Text("toolui.search"_k) : props.placeholder;
    field.value = state.query;
    field.search = true;
    field.reportsEdits = false;
    field.tooltip = props.tooltip;
    field.enabled = props.enabled;
    field.reason = props.reason;
    field.shown = props.shown;
    field.layout = props.layout;
    const TextFieldResult typed = text_field(ui, key, field);
    static_cast<WidgetResult&>(out) = typed;
    // A field just emptied still says what it held until it takes the new value.
    const bool changedQuery = !reset && out.chosen.empty() && typed.value != state.query;
    if (!reset && out.chosen.empty()) state.query = typed.value;

    bool asked = typedIn.clicked();
    for (const FieldInput& input : typedIn.input)
        asked = asked || (input.kind == FieldInput::Kind::Key && input.modifiers == 0 && input.key == UiKey::Down);
    const bool wasOpen = state.open;
    if (dismissed) state.open = false;
    if (inl) {
        state.open = usable;
    } else if (out.chosen.empty() && (asked || (changedQuery && !state.query.empty())))
        state.open = true;
    if (props.ranked && state.query.empty()) state.open = false;
    if (changedQuery) state.moved = false;
    if (state.open && !wasOpen) state.atOpen = ui.pointer_stirred();
    if (!inl) {
        if (changedQuery && state.query.empty() && !asked) state.open = false;
        // The keyboard left, and not for a press on the results.
        const Response over = state.open ? ui.response(popup) : Response{};
        if (!usable || (!typedIn.focused && !typedIn.pressed && !ui.pointer_down() && !over.hovered))
            state.open = false;
        // A press on a heading or on the room of the results took the keyboard to nothing: it goes back to the field.
        if (state.open && !typedIn.focused && over.hovered && ui.focus().empty()) ui.set_focus(id);
    }

    static const std::vector<Row> kNoRows;
    const std::vector<Row>& rows = state.open ? rows_for(state.query) : kNoRows;
    int active = -1;
    if (state.open) {
        const auto can = [&](std::size_t i) { return rows[i].item >= 0 && usableEntry(rows[i].item); };
        active = find_row(ui, cache, state.active, key_of);
        const bool another = !wasOpen || changedQuery || props.revision != state.listed;  // another list
        state.listed = props.revision;
        if (active < 0 || changedQuery || (props.ranked && !state.moved)) {
            active = -1;
            for (std::size_t i = 0; i < rows.size() && active < 0; ++i)
                if (can(i)) active = int(i);
            // To the top with another list only: the same one stays where the wheel left it.
            if (another) ui.set_scroll(area, {0.0f, 0.0f});
        }
        if (wasOpen) {
            for (const FieldInput& input : typedIn.input) {
                if (input.kind != FieldInput::Kind::Key || input.key != UiKey::W || active < 0 ||
                    !(input.modifiers & (mods::kCtrl | mods::kSuper)))
                    continue;
                const SearchEntry& entry = entries[std::size_t(rows[std::size_t(active)].item)];
                if (entry.marked && entry.closable) out.closed = entry.key;
            }
            const int page = std::max(1, int(view_height(ui, area, rows.size()) / row_height(ui)) - 1);
            const int to = step_rows(typedIn, active, rows.size(), page, can);
            if (to != active) {
                active = to;
                state.moved = true;
                reveal_row(ui, area, std::size_t(active), rows.size());
            }
        }
        state.active = active >= 0 ? key_of(rows[std::size_t(active)].item) : std::string();
        cache.activeRow = active;
    }
    if (typed.submitted && state.open && active >= 0) choose(std::size_t(rows[std::size_t(active)].item));
    if (!out.chosen.empty()) {
        state.open = false;
        if (props.recent) {
            std::erase(*props.recent, out.chosen);
            props.recent->insert(props.recent->begin(), out.chosen);
            if (props.recent->size() > kMaxRecent) props.recent->resize(kMaxRecent);
        }
        ui.invalidate();
    }
    out.query = state.query;
    out.open = state.open;
    if (!out.closed.empty()) ui.invalidate();
    if (!state.open) return out;

    NodeDesc panel;
    if (inl) {
        panel.kind = "searchResults";
        panel.role = Role::List;
        panel.name = props.name;
        panel.layout.minHeight = 0.0f;
        panel.input.motion = panel.input.hover = true;
    } else {
        Overlay where;
        where.anchor = id;
        where.offset = Space::X2;
        where.matchWidth = true;
        panel = widget::popup_desc("searchResults", Role::List, props.name, where);
        panel.input.modal = false;  // the keyboard stays in the field
        panel.input.dismiss = Dismiss::Outside;
        panel.input.motion = panel.input.hover = true;
        panel.layout.minWidth = ui.theme().size(Size::Field) * 2.0f;
    }
    ui.open(std::string(key) + ".results", panel);
    if (!cache.looked) {
        cache.looked = true;
        ui.note_work(entries.size());
        for (const SearchEntry& entry : entries) cache.icons = cache.icons || entry.icon.has_value();
    }
    const bool icons = cache.icons;
    state.shown = 0;
    declare_rows(
        ui, popup, rows.size(), false,
        [&](std::size_t i) {
            const Row& row = rows[i];
            if (row.item < 0) {
                heading_row(ui, i, row.heading);
                return;
            }
            const SearchEntry& entry = entries[std::size_t(row.item)];
            const bool off = !entry.enabled;
            NodeDesc desc = option_row(ui, entry.name, !off || props.choosesDisabled, entry.reason, int(i) == active);
            desc.tooltip = off && props.choosesDisabled ? entry.reason : entry.detail;
            see(ui, state, ui.open(row_key(entry.key), desc), row.item, entry.key);
            if (icons) widget::icon_cell(ui, "icon", entry.icon);
            widget::text_cell(ui, "name", entry.name, off ? ColorRole::TextDim : ColorRole::Text, 1.0f);
            if (off && props.choosesDisabled) widget::text_cell(ui, "why", entry.reason, ColorRole::TextDim);
            if (!entry.shortcut.empty())
                widget::text_cell(ui, "keys", literal_text(entry.shortcut), ColorRole::TextDim);
            if (entry.marked) mark_cell(ui, entry.closable);
            ui.close();
        },
        props.visibleRows > 0 ? std::size_t(props.visibleRows) : kVisibleRows);
    if (rows.empty()) widget::text_cell(ui, "empty", "toolui.noResults"_k, ColorRole::TextDim);
    ui.close();
    return out;
}

namespace widget {

void register_drop_down_kind(KindTable& table) {
    table.add(widget_kind(
        "dropDown", Role::ComboBox, false,
        {{"choices", PropType::Options, 0, 0, "", "",
          "The options, 5,000 at most: an id, or an id with a name, a group, an icon, a tooltip or a reason it is "
          "off."},
         {"value", PropType::String, 0, 0, "", "\"\"", "The id of the chosen one."},
         {"mixed", PropType::Bool, 0, 0, "", "false", "The things edited have different values."},
         {"allowNone", PropType::Bool, 0, 0, "", "false", "\"None\" is one of the choices."}},
        "A box with the chosen option that opens the list of them; from 10 options on the list is searched in.",
        declare_drop_down));
}

}  // namespace widget

}  // namespace fa::toolui
