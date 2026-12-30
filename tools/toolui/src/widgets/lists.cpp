// The views of many rows and what they share (fa/toolui/widgets/lists.h): only the lines that are seen are declared, so
// a model of 100,000 rows costs what a screen of them costs.
#include <algorithm>
#include <charconv>
#include <cmath>
#include <utility>

#include "clip.h"
#include "fa/core/strings.h"
#include "fa/toolui/widgets/fields.h"
#include "widgets/lists_core.h"
#include "widgets/widget.h"

namespace fa::toolui {

std::optional<std::size_t> VectorModel::index_of(std::string_view key) const {
    if (!indexed_) {
        index_.clear();
        index_.reserve(items.size());
        for (std::size_t i = 0; i < items.size(); ++i) index_.emplace(items[i].key, i);
        indexed_ = true;
    }
    const auto it = index_.find(std::string(key));
    if (it == index_.end() || it->second >= items.size()) return std::nullopt;
    return it->second;
}

bool KeySet::Rows::holds(std::string_view key) const {
    if (keys.empty()) return false;
    const std::hash<std::string_view> hash;
    if (index.empty()) {
        std::size_t slots = 16;
        while (slots < keys.size() * 2) slots *= 2;
        index.assign(slots, 0);
        for (std::size_t i = 0; i < keys.size(); ++i) {
            std::size_t at = hash(keys[i]) & (slots - 1);
            while (index[at] != 0) at = (at + 1) & (slots - 1);
            index[at] = static_cast<std::uint32_t>(i + 1);
        }
    }
    for (std::size_t at = hash(key) & (index.size() - 1); index[at] != 0; at = (at + 1) & (index.size() - 1)) {
        if (keys[index[at] - 1] == key) return true;
    }
    return false;
}

bool KeySet::insert(const std::string& key) {
    if (contains(key)) return false;
    if (rows_) {
        const auto it = removed_.find(key);
        if (it != removed_.end()) {
            removed_.erase(it);
            return true;
        }
    }
    set_.insert(key);
    return true;
}

std::size_t KeySet::erase(std::string_view key) {
    const auto it = set_.find(key);
    if (it != set_.end()) {
        set_.erase(it);
        return 1;
    }
    if (!rows_ || !rows_->holds(key)) return 0;
    return removed_.emplace(key).second ? 1 : 0;
}

bool KeySet::operator==(const KeySet& other) const {
    if (size() != other.size()) return false;
    if (rows_ == other.rows_ && set_ == other.set_ && removed_ == other.removed_) return true;
    if (whole() && other.whole() && rows_->keys == other.rows_->keys) return true;
    return std::all_of(begin(), end(), [&](const std::string& key) { return other.contains(key); });
}

namespace lists {

namespace {

// FNV-1a, for the node key of a row whose own key is too long to be one.
std::uint64_t hash_of(std::string_view text) {
    std::uint64_t h = 14695981039346656037ull;
    for (const char c : text) h = (h ^ static_cast<unsigned char>(c)) * 1099511628211ull;
    return h;
}

char lower(char c) { return c >= 'A' && c <= 'Z' ? char(c - 'A' + 'a') : c; }

bool starts_with(std::string_view text, std::string_view what) {
    if (what.size() > text.size()) return false;
    for (std::size_t i = 0; i < what.size(); ++i)
        if (lower(text[i]) != lower(what[i])) return false;
    return true;
}

// The bytes of the first code point of `text`.
std::size_t first_code_point(std::string_view text) {
    std::size_t n = 1;
    while (n < text.size() && (static_cast<unsigned char>(text[n]) & 0xC0) == 0x80) ++n;
    return std::min(n, text.size());
}

}  // namespace

std::string row_node_key(std::string_view key) {
    std::size_t written = 0;  // as the Ui writes it: "/" and "%" take three bytes
    for (const char c : key) written += c == '/' || c == '%' ? 3 : 1;
    // A key that is not UTF-8 (a file name in another encoding) is hashed too: the Ui would rewrite it in the id.
    if (!key.empty() && written <= kMaxRowKey && is_valid_utf8(key)) return std::string(key);
    std::size_t keep = std::min<std::size_t>(key.size(), 64);
    while (keep > 0 && keep < key.size() && (static_cast<unsigned char>(key[keep]) & 0xC0) == 0x80) --keep;
    std::string out;
    for (const char c : valid_utf8(std::string(key.substr(0, keep))))
        if (c != '/' && c != '%') out += c;
    constexpr char kHex[] = "0123456789abcdef";
    const std::uint64_t h = hash_of(key);
    out += '~';
    for (int shift = 60; shift >= 0; shift -= 4) out += kHex[(h >> shift) & 15u];
    return out;
}

std::string row_id(std::string_view prefix, std::string_view key) {
    std::string out(prefix);
    out += '/';
    for (const char c : row_node_key(key)) {
        if (c == '/')
            out += "%2F";
        else if (c == '%')
            out += "%25";
        else
            out += c;
    }
    return out;
}

View::View(Ui& ui, std::string_view key, ViewSpec spec, const ListModel* model, ListResult& out)
    : ui_(ui), key_(key), spec_(std::move(spec)), model_(model), out_(out), id_(ui.child_id(key)),
      viewId_(id_ + "/view"), bodyId_(viewId_ + "/rows"), barId_(viewId_ + "/bar"), mem_(ui.state<ViewState>(id_)),
      selection_(spec_.selection ? spec_.selection : &mem_.own) {
    // A rename of a row of another object is given up.
    if (ui_.edit_retarget(id_) && !mem_.renaming.empty()) cancel_rename();
}

float View::line_height() const { return ui_.theme().size(Size::Control); }
float View::body_width() const { return ui_.theme().size(Size::Field); }

// ---- Where the lines are ----------------------------------------------------------------------------------------------

double View::line_top(std::size_t line) const {
    if (mixed_) return mem_.tops[std::min(line, lines_)];
    return double(line) * double(lineHeight_ + lineGap_);
}

double View::line_size(std::size_t line) const {
    return mixed_ ? line_top(line + 1) - line_top(line) - double(lineGap_) : double(lineHeight_);
}

double View::total() const { return lines_ ? line_top(lines_) - double(lineGap_) : 0.0; }

std::size_t View::line_at(double y) const {
    if (lines_ == 0 || y <= 0.0) return 0;
    if (mixed_) {
        const auto it = std::upper_bound(mem_.tops.begin(), mem_.tops.end(), y);
        return std::min(std::size_t(it - mem_.tops.begin()) - 1, lines_ - 1);
    }
    const double line = std::floor(y / double(lineHeight_ + lineGap_));
    return line >= double(lines_ - 1) ? lines_ - 1 : std::size_t(line);
}

void View::measure() {
    body_ = ui_.last_rect(bodyId_);
    scale_ = ui_.scale() > 0.0f ? ui_.scale() : 1.0f;
    measured_ = body_.w > 0.5f && body_.h > 0.5f;
    // The layout gives every row whole pixels: the offsets are sums of those, not of the logical sizes.
    const auto snapped = [this](float logical) { return std::round(logical * scale_) / scale_; };
    lineHeight_ = snapped(std::max(1.0f, line_height()));
    lineGap_ = snapped(line_gap());
    stamp_ = source_stamp();
    count_ = model_ ? model_->count() : 0;
    cols_ = std::max<std::size_t>(1, columns(measured_ ? body_.w : 0.0f));
    lines_ = (count_ + cols_ - 1) / cols_;
    mixed_ = cols_ == 1 && !even_lines() && model_ && model_->mixed_heights();
    if (mixed_) {
        const std::uint64_t revision = model_->revision();
        if (mem_.topsModel != model_ || mem_.topsRevision != revision || mem_.topsCount != count_ ||
            mem_.topsScale != scale_ || mem_.tops.size() != count_ + 1) {
            mem_.tops.resize(count_ + 1);
            double at = 0.0;
            for (std::size_t i = 0; i < count_; ++i) {
                mem_.tops[i] = at;
                const float h = model_->height(i);
                const float used =
                    h > 0.0f && std::isfinite(h) ? snapped(std::clamp(h, 1.0f, kMaxRowHeight)) : lineHeight_;
                at += double(used + lineGap_);
            }
            mem_.tops[count_] = at;
            mem_.topsModel = model_;
            mem_.topsRevision = revision;
            mem_.topsCount = count_;
            mem_.topsScale = scale_;
        }
    } else if (!mem_.tops.empty()) {
        mem_.tops = {};
        mem_.topsModel = nullptr;
    }
    // Before the first layout the height is a guess; the next build has it (Ui::expect_size).
    view_ = measured_ ? double(body_.h / scale_) : 12.0 * double(lineHeight_ + lineGap_);
}

// The rows seen stay where they are when the model changes, and a scroll that came from elsewhere (a finger, the
// registry) is taken.
void View::follow() {
    if (mem_.offset > 0.0 && lines_ > 0 && !mem_.anchorKey.empty()) {
        const std::size_t at = line_at(mem_.offset) * cols_;
        if (at >= count_ || model_->key(at) != mem_.anchorKey)
            if (const auto i = model_->index_of(mem_.anchorKey)) mem_.offset = line_top(*i / cols_) + mem_.anchorDelta;
    }
    if (mem_.placed) {
        const float now = ui_.scroll_offset(bodyId_).y;
        if (std::abs(now - mem_.given) > 2.0f) {
            mem_.offset += double(now - mem_.given);
            scrolled_ = true;
        }
    }
}

void View::clamp() {
    const double most = std::max(0.0, total() - view_);
    if (!(mem_.offset > 0.0)) mem_.offset = 0.0;
    if (measured_ && mem_.offset > most) mem_.offset = most;
}

void View::show(std::size_t row) {
    if (row >= count_) return;
    if (!measured_) {
        mem_.reveal = model_->key(row);
        return;
    }
    const std::size_t line = row / cols_;
    const double top = line_top(line), bottom = top + line_size(line);
    if (top < mem_.offset)
        mem_.offset = top;
    else if (bottom > mem_.offset + view_)
        mem_.offset = bottom - view_;
}

// ---- The selection ----------------------------------------------------------------------------------------------------

std::optional<std::size_t> View::cursor_index() const { return position_of(selection_->cursor, mem_.cursorRow); }

std::optional<std::size_t> View::position_of(std::string_view key, std::size_t last) const {
    if (!model_ || key.empty()) return std::nullopt;
    if (last < model_->count() && model_->key(last) == key) return last;  // count(): a callback may have cut rows
    return model_->index_of(key);
}

std::optional<std::size_t> View::find_row(std::string_view key) const {
    if (!model_) return std::nullopt;
    if (const auto i = model_->index_of(key)) return i;
    if (key.find('~') != std::string_view::npos)
        for (std::size_t i = 0; i < count_; ++i)
            if (row_node_key(model_->key(i)) == key) return i;
    return std::nullopt;
}

const KeySet::Rows* View::range_shown() const {
    const KeySet& keys = selection_->keys;
    const KeySet::Rows* rows = keys.whole() ? keys.rows() : nullptr;
    return rows && rows->model == model_ && !rows->life.expired() && rows->revision == model_->revision() &&
                   rows->count == count_
               ? rows
               : nullptr;
}

std::vector<std::string> View::selected_in_order() const {
    if (const KeySet::Rows* rows = range_shown()) return rows->keys;  // already in the order shown
    std::vector<std::pair<std::size_t, const std::string*>> at;
    if (model_) {
        at.reserve(selection_->keys.size());
        for (const std::string& key : selection_->keys)
            if (const auto i = model_->index_of(key)) at.emplace_back(*i, &key);
    }
    std::sort(at.begin(), at.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    std::vector<std::string> out;
    out.reserve(at.size());
    for (const auto& [i, key] : at) out.push_back(*key);
    return out;
}

void View::select_only(const std::string& key) {
    Selection& s = *selection_;
    if (s.keys.size() != 1 || !s.contains(key)) {
        s.keys = {key};
        out_.changed = true;
    }
    s.anchor = key;
}

void View::select_range(std::size_t from, std::size_t to, bool add) {
    Selection& s = *selection_;
    const std::size_t first = std::min(from, to), end = std::min(std::max(from, to) + 1, count_);
    if (first >= end) return;
    KeySet keys;
    if (end - first < kManyRows) {
        if (add) keys = s.keys;
        for (std::size_t i = first; i < end; ++i) keys.insert(model_->key(i));
    } else {
        auto rows = std::make_shared<KeySet::Rows>();
        rows->model = model_;
        rows->life = model_->watch();
        rows->revision = model_->revision();
        rows->count = count_;
        rows->first = first;
        rows->keys.reserve(end - first);
        for (std::size_t i = first; i < end; ++i) rows->keys.push_back(model_->key(i));
        KeySet::Set others;
        if (add)
            for (const std::string& key : s.keys) {
                const auto i = model_->index_of(key);
                if (!i || *i < first || *i >= end) others.insert(key);
            }
        keys = KeySet(std::move(rows), std::move(others));
    }
    if (!(keys == s.keys)) {
        s.keys = std::move(keys);
        out_.changed = true;
    }
}

void View::click(std::size_t row, std::uint8_t modifiers) {
    Selection& s = *selection_;
    const std::uint8_t primary = ui_.input_settings().mac ? mods::kSuper : mods::kCtrl;
    const std::string key = model_->key(row);
    const bool add = (modifiers & primary) != 0;
    if (spec_.multiple && (modifiers & mods::kShift) != 0) {
        std::optional<std::size_t> from = position_of(s.anchor, mem_.anchorRow);
        if (!from) from = cursor_index();
        if (!from) from = row;
        s.anchor = model_->key(*from);
        mem_.anchorRow = *from;
        select_range(*from, row, add);
    } else if (spec_.multiple && add) {
        if (!s.keys.erase(key)) s.keys.insert(key);
        s.anchor = key;
        mem_.anchorRow = row;
        out_.changed = true;
    } else {
        select_only(key);
        mem_.anchorRow = row;
    }
    s.cursor = key;
    mem_.cursorRow = row;
}

void View::move(std::size_t row, std::uint8_t modifiers) {
    if (row >= count_) return;
    Selection& s = *selection_;
    const std::uint8_t primary = ui_.input_settings().mac ? mods::kSuper : mods::kCtrl;
    const std::string key = model_->key(row);
    const bool add = (modifiers & primary) != 0;
    if (spec_.multiple && (modifiers & mods::kShift) != 0) {
        std::optional<std::size_t> from = position_of(s.anchor, mem_.anchorRow);
        if (!from) from = cursor_index();
        if (!from) from = row;
        s.anchor = model_->key(*from);
        mem_.anchorRow = *from;
        select_range(*from, row, add);
    } else if (!(spec_.multiple && add)) {
        select_only(key);
        mem_.anchorRow = row;
    }
    s.cursor = key;
    mem_.cursorRow = row;
    show(row);
}

bool View::keys_shown() const { return ui_.focus() == id_ && ui_.focus_visible(); }

// ---- Input ------------------------------------------------------------------------------------------------------------

void View::wheel_and_bar() {
    const Response body = ui_.response(bodyId_);
    const Response bar = ui_.response(barId_);
    const auto roll = [this](const Response& r) {
        if (r.wheel.y != 0.0f && std::isfinite(r.wheel.y))
            mem_.offset += double(r.preciseWheel ? r.wheel.y : r.wheel.y * ui_.input_settings().wheelStep);
    };
    roll(body);
    roll(bar);  // over the scroll bar it is the view's too
    const float height = ui_.last_rect(barId_).h / scale_;
    const double most = total() - view_;
    if ((bar.pressed || bar.clicked()) && most > 0.0 && height > 0.0f) {
        const float least = 3.0f * ui_.theme().size(Size::Bar);
        const float length = std::min(height, std::max(least, float(view_ * view_ / total())));
        const float top = float(mem_.offset / most) * (height - length);
        if (!mem_.barHeld) {
            const float p = bar.pointer.y;
            mem_.barGrab = p >= top && p <= top + length ? p - top : length * 0.5f;
            mem_.barHeld = true;
        }
        if (height > length)
            mem_.offset = double(std::clamp((bar.pointer.y - mem_.barGrab) / (height - length), 0.0f, 1.0f)) * most;
    }
    if (!bar.pressed) mem_.barHeld = false;
}

void View::pointer_input() {
    for (const Declared& row : mem_.rows) {
        const auto i = position_of(row.key, row.at);
        if (!i) continue;
        row_input(*i, row);
        const Response r = ui_.response(row.id);
        out_.hovered = out_.hovered || r.hovered;
        if (r.clicked()) {
            out_.clicked = true;
            click(*i, r.modifiers);
        }
        if (r.doubleClicked) out_.activated = row.key;
        if (r.context) {
            if (!selection_->contains(row.key)) select_only(row.key);
            selection_->cursor = row.key;
            mem_.cursorRow = *i;
            out_.context = row.key;
        }
    }
    const Response body = ui_.response(bodyId_);
    // With Shift or Cmd/Ctrl held the click is a miss while selecting more: it takes nothing away.
    const std::uint8_t adding = mods::kShift | (ui_.input_settings().mac ? mods::kSuper : mods::kCtrl);
    if (body.clicked() && (body.modifiers & adding) == 0 && !selection_->keys.empty()) {
        selection_->keys.clear();
        out_.changed = true;
    }
    if (body.context) out_.context = std::string();
}

std::optional<std::size_t> View::item_at(double /*x*/, double y) const {
    if (y < 0.0 || y >= total()) return std::nullopt;
    const std::size_t line = line_at(y);
    if (y > line_top(line) + line_size(line)) return std::nullopt;
    return line < count_ ? std::optional<std::size_t>(line) : std::nullopt;
}

// The view takes the drag of one of its rows: the row may scroll out while it lasts.
void View::start_drag() {
    const Response own = ui_.response(id_);
    if (!own.dragStarted || !draggable() || !model_) return;
    const Rect root = ui_.last_rect(id_);
    const double x = double(root.x + (own.pointer.x - own.dragTotal.x) * scale_ - body_.x) / scale_;
    const double y = double(root.y + (own.pointer.y - own.dragTotal.y) * scale_ - body_.y) / scale_ + mem_.offset;
    const auto i = item_at(x, y);
    if (!i) return;
    const std::string key = model_->key(*i);
    std::string name = clipped(model_->text(*i), 128);  // before drag(), which may change the rows
    if (!selection_->contains(key)) select_only(key);
    selection_->cursor = key;
    const std::vector<std::string> keys = selected_in_order();
    std::optional<DragData> data = (*spec_.drag)(keys);
    if (!data) return;
    if (data->label.empty()) {
        data->label = std::move(name);
        if (keys.size() > 1) data->label += " +" + std::to_string(keys.size() - 1);
    }
    ui_.start_drag(id_, std::move(*data));
}

void View::type_to_find(const std::string& text) {
    if (!model_ || count_ == 0) return;
    const double now = ui_.now();
    if (now - mem_.findAt > kFindSeconds) mem_.find.clear();
    if (mem_.find.empty() && (text.empty() || text.front() == ' ')) return;
    if (mem_.find.size() + text.size() > kMaxFind) return;
    mem_.find += text;
    mem_.findAt = now;
    // One letter typed again and again goes through the rows that start with it.
    const std::size_t one = first_code_point(mem_.find);
    bool same = mem_.find.size() % one == 0;
    for (std::size_t i = one; same && i < mem_.find.size(); i += one)
        same = mem_.find.compare(i, one, mem_.find, 0, one) == 0;
    std::string needle = same ? mem_.find.substr(0, one) : mem_.find;
    const auto cursor = cursor_index();
    const std::size_t start = cursor ? *cursor + (same ? 1 : 0) : 0;
    // A longer name of the same search goes on where it was: what does not start with the shorter does not with it.
    const bool on = !mem_.seek.empty() && start == mem_.seekFrom && starts_with(needle, mem_.seek);
    if (!on) mem_.sought = 0;
    mem_.seek = std::move(needle);
    mem_.seekFrom = start;
    mem_.seekCursor = selection_->cursor;
    mem_.seekStamp = {count_, model_->revision()};
    seek_more();
}

void View::seek_more() {
    if (mem_.seek.empty() || soughtNow_ >= kFindRows) return;
    if (!model_ || count_ == 0 || selection_->cursor != mem_.seekCursor) {  // the user went elsewhere
        mem_.seek.clear();
        return;
    }
    if (const Stamp now{count_, model_->revision()}; !(now == mem_.seekStamp)) {
        mem_.seekStamp = now;
        mem_.sought = 0;
    }
    for (; soughtNow_ < kFindRows && mem_.sought < count_; ++soughtNow_, ++mem_.sought) {
        const std::size_t i = (mem_.seekFrom + mem_.sought) % count_;
        if (starts_with(model_->text(i), mem_.seek)) {
            mem_.seek.clear();
            move(i, 0);
            return;
        }
    }
    if (mem_.sought >= count_) mem_.seek.clear();
}

void View::begin_rename(std::size_t row, std::optional<std::string> typed) {
    if (!spec_.renamable || row >= count_ || !can_rename(row)) return;
    mem_.renaming = model_->key(row);
    mem_.renameColumn = rename_column();
    mem_.renameValue = mem_.renameText = rename_value(row, mem_.renameColumn);
    mem_.renameStart = std::move(typed);
    if (mem_.renameStart) mem_.renameText = *mem_.renameStart;
    mem_.renameSelect = mem_.renameColumn.empty() ? model_->edit_select(row) : 0;
    mem_.renameNew = true;
    mem_.renameStamp = source_stamp();
    show(row);
    widget::forget_text_field(ui_, rename_id());  // of a rename of this row before: its text is not this one's
    ui_.set_focus(rename_id());
}

std::string View::rename_id() const { return field_id(row_id(bodyId_, mem_.renaming), mem_.renameColumn); }

void View::cancel_rename() {
    const std::string field = rename_id();
    ui_.edit_cancel(field);  // else the Ui commits the edit of a field that is gone
    if (ui_.focus() == field) ui_.set_focus(id_);
    end_rename();
}

void View::end_rename() {
    mem_.renaming.clear();
    mem_.renameColumn.clear();
    mem_.renameText.clear();
    mem_.renameStart.reset();
    mem_.renameNew = false;
    ui_.invalidate();
}

bool View::leave_upwards() {
    if (!spec_.above || !*spec_.above) return false;
    (*spec_.above)();
    return true;
}

void View::key(const FieldInput& input) {
    if (!model_ || count_ == 0) return;
    const InputSettings& settings = ui_.input_settings();
    const std::uint8_t primary = settings.mac ? mods::kSuper : mods::kCtrl;
    const bool command = (input.modifiers & primary) != 0;
    const auto cursor = cursor_index();
    const bool none = selection_->cursor.empty();
    const std::size_t last = count_ - 1;
    const std::size_t was = std::min(mem_.cursorRow, last);  // of a cursor whose row went away
    const std::size_t pitchLines = std::max<std::size_t>(1, std::size_t(view_ / double(lineHeight_ + lineGap_)));
    const std::size_t page = (pitchLines > 1 ? pitchLines - 1 : 1) * cols_;
    const auto back = [&](std::size_t step) -> std::size_t {
        if (!cursor) return none ? 0 : was ? was - 1 : 0;
        if (step == cols_ && *cursor < cols_) return *cursor;
        return *cursor >= step ? *cursor - step : 0;
    };
    const auto on = [&](std::size_t step) -> std::size_t {
        if (!cursor) return none ? 0 : was;
        if (step == cols_ && cols_ > 1 && *cursor / cols_ == lines_ - 1) return *cursor;
        return std::min(*cursor + step, last);
    };
    switch (input.key) {
        case UiKey::Up:
            if (input.modifiers == 0 && cursor && *cursor < cols_ && leave_upwards()) break;
            move(back(cols_), input.modifiers);
            break;
        case UiKey::Down: move(on(cols_), input.modifiers); break;
        case UiKey::Left:
            if (cols_ > 1) move(back(1), input.modifiers);
            break;
        case UiKey::Right:
            if (cols_ > 1) move(on(1), input.modifiers);
            break;
        case UiKey::PageUp: move(back(page), input.modifiers); break;
        case UiKey::PageDown: move(on(page), input.modifiers); break;
        case UiKey::Home:
            if (input.modifiers == 0 && leave_upwards()) break;
            move(0, input.modifiers);
            break;
        case UiKey::End: move(last, input.modifiers); break;
        case UiKey::Space: {
            const bool typing = ui_.now() - mem_.findAt <= kFindSeconds && !mem_.find.empty();
            if (!cursor || (typing && !command)) break;
            if (spec_.multiple)
                click(*cursor, primary);
            else
                select_only(selection_->cursor);
            break;
        }
        case UiKey::A:
            if (command && spec_.multiple) select_range(0, last, true);
            break;
        case UiKey::Enter:
            if (cursor && !input.repeat) out_.activated = selection_->cursor;  // held since it ended a rename
            break;
        case UiKey::F2:
            if (cursor && input.modifiers == 0) begin_rename(*cursor);
            break;
        case UiKey::Delete:
        case UiKey::Backspace:
            if (input.key == UiKey::Backspace && !settings.mac) break;
            if (!input.repeat) out_.remove = selected_in_order();
            break;
        default: break;
    }
}

// A value from the registry: the key of a row, or a list of them.
void View::set_from(const Json& value) {
    if (!model_) return;
    std::vector<std::string> keys;
    if (value.is_string()) {
        keys.push_back(value.get<std::string>());
    } else if (value.is_array()) {
        for (const Json& item : value)
            if (item.is_string() && keys.size() < count_) keys.push_back(item.get<std::string>());
    } else {
        return;
    }
    KeySet::Set present;
    std::string first;
    for (const std::string& key : keys) {
        if (!model_->index_of(key)) continue;
        if (first.empty()) first = key;
        present.insert(key);
        if (!spec_.multiple) break;
    }
    if (const KeySet given(present); !(given == selection_->keys)) {
        selection_->keys = std::move(present);
        out_.changed = true;
    }
    if (first.empty()) return;
    selection_->cursor = selection_->anchor = first;
    mem_.reveal = first;
}

void View::keyboard(const Response& own) {
    if (own.setValue) set_from(*own.setValue);
    if (own.context) {  // Shift+F10 or the menu key
        if (cursor_index()) {
            if (!selection_->contains(selection_->cursor)) select_only(selection_->cursor);
            out_.context = selection_->cursor;
        } else {
            out_.context = std::string();
        }
    }
    for (const FieldInput& input : own.input) {
        if (!mem_.renaming.empty()) {  // the rest of this input was for the field
            if (!pending_input(input)) break;
            continue;
        }
        if (input.kind != FieldInput::Kind::Key) {
            if (!text_input(input.text) && spec_.typeToFind) type_to_find(input.text);
            continue;
        }
        if (!key_input(input)) key(input);
    }
}

// ---- Drag and drop ----------------------------------------------------------------------------------------------------

DropPlace View::place_at(double x, double y) const {
    DropPlace out;
    if (count_ == 0) return out;
    if (y >= total()) {
        if (spec_.dropBetween) out = {model_->key(count_ - 1), DropSide::After};
        return out;
    }
    const std::optional<std::size_t> i = item_at(x, std::max(0.0, y));
    if (!i) return out;
    const std::size_t line = *i / cols_;
    const double part = (y - line_top(line)) / std::max(1.0, line_size(line));
    const bool middle = part >= 0.25 && part <= 0.75;
    const bool into = spec_.dropInto && (!spec_.dropsInto || !*spec_.dropsInto || (*spec_.dropsInto)(model_->key(*i)));
    if (into && (!spec_.dropBetween || middle))
        out = {model_->key(*i), DropSide::Into};
    else if (spec_.dropBetween)
        out = {model_->key(*i), part < 0.5 ? DropSide::Before : DropSide::After};
    return out;
}

Rect View::mark_of(const DropPlace& place) const {
    const float width = body_.w / scale_;
    const std::optional<std::size_t> i = place.key.empty() ? std::nullopt : model_->index_of(place.key);
    if (!i) return {0.0f, float(mem_.offset), width, float(view_)};
    const std::size_t line = *i / cols_;
    const double top = line_top(line), height = line_size(line);
    if (place.side == DropSide::Into) return {0.0f, float(top), width, float(height)};
    const double y = place.side == DropSide::Before ? top : top + height;
    return {0.0f, float(y - 1.0), width, 2.0f};
}

void View::drop_target() {
    mark_.reset();
    if (!spec_.accept || !*spec_.accept || !spec_.enabled) return;
    const DropHover hover = ui_.drop_target(bodyId_);
    if (!hover.data || !measured_) {
        mem_.scrollAt = -1.0;
        mem_.hover.clear();
        return;
    }
    const double x = double(hover.pointer.x - body_.x) / scale_;
    const double inView = double(hover.pointer.y - body_.y) / scale_;
    const DropPlace place = place_at(x, inView + mem_.offset);
    const DropVerdict verdict = (*spec_.accept)(*hover.data, place);
    ui_.drop_verdict(verdict);
    if (hover.dropped) {
        if (verdict.accept) out_.dropped = Drop{*hover.data, place};
        return;
    }
    if (verdict.accept) mark_ = place;
    held_over(place);

    const double edge = std::min(double(lineHeight_), view_ * 0.25);
    const double way = inView < edge ? -1.0 : inView > view_ - edge ? 1.0 : 0.0;
    const bool can = way < 0.0 ? mem_.offset > 0.0 : way > 0.0 && mem_.offset < total() - view_;
    if (!can) {
        mem_.scrollAt = -1.0;
        return;
    }
    const double now = ui_.now();
    if (mem_.scrollAt >= 0.0) mem_.offset += way * double(kEdgeSpeed) * std::clamp(now - mem_.scrollAt, 0.0, 0.1);
    scrolled_ = true;
    mem_.scrollAt = now;
    ui_.wake_in(1.0 / 60.0);
}

// ---- Declaring --------------------------------------------------------------------------------------------------------

RowInfo View::row_desc(std::size_t row, NodeDesc& desc) const {
    RowInfo info;
    info.row = row;
    info.key = model_->key(row);
    info.text = model_->text(row);
    // With a range of these rows held, its place says it: looking a key up would make the index of all of them.
    const KeySet::Rows* range = range_shown();
    info.selected =
        range ? row >= range->first && row - range->first < range->keys.size() : selection_->keys.contains(info.key);
    info.cursor = info.key == selection_->cursor && cursor_index() == row;  // one of those with the key
    desc.kind = "row";
    desc.role = spec_.rowRole;
    desc.name = literal_text(clipped(info.text, kMaxRowName));
    if (const std::string tip = model_->tip(row); !tip.empty()) {
        desc.tooltip = literal_text(clipped(tip, kMaxRowName));
        desc.input.hover = true;
    }
    desc.selected = info.selected;
    desc.decor.skin = Skin::Row;
    desc.decor.cursor = info.cursor && keys_shown();
    desc.input.click = true;
    desc.input.context = true;
    desc.input.dragUp = draggable();
    desc.layout.shrink = 0.0f;
    return info;
}

Text View::rename_problem(const std::string& key, const std::string& column, const std::string& value,
                          const std::string& typed) const {
    if (!spec_.renameCheck || !*spec_.renameCheck || typed == value) return {};
    return (*spec_.renameCheck)(Rename{key, typed, column});
}

bool View::rename_field(const std::string& key, const std::string& column, const std::string& value) {
    if (mem_.renaming != key || mem_.renameColumn != column) return false;
    TextFieldProps props;
    props.name = "toolui.lists.rename"_k;
    props.value = value;
    props.selectBytes = mem_.renameSelect;
    if (mem_.renameStart) props.value = *mem_.renameStart, props.caretAtEnd = true;
    props.error = rename_problem(key, column, value, mem_.renameText);
    props.errorFloats = true;
    props.layout.grow = 1.0f;
    props.layout.minWidth = 0.0f;
    field_props(props);
    const std::string field = ui_.child_id("rename");
    const TextFieldResult r = text_field(ui_, "rename", props);
    fieldSeen_ = true;
    mem_.renameValue = value;
    if (spec_.renameCheck && r.value != mem_.renameText) ui_.invalidate();  // why not shows at the next build
    mem_.renameText = r.value;
    const bool left = !mem_.renameNew && ui_.focus() != field;
    mem_.renameNew = false;
    bool commit = true;
    const bool done = field_done(field, left, commit);
    if (r.submitted || r.cancelled || left || done) {
        const bool cancelled = r.cancelled || !commit;
        const bool wrong = !cancelled && !rename_problem(key, column, value, r.value).empty();
        if (wrong && !left) return true;  // Enter on a name that is not one: the field stays, with the reason
        if (!cancelled && !wrong && r.value != value) out_.renamed = Rename{key, r.value, column};
        if (r.submitted || r.cancelled || (done && !left)) ui_.set_focus(id_);
        end_rename();
    }
    return true;
}

void View::row_content(std::size_t row, const RowInfo& info) {
    // The field starts with what is edited of the row, which need not be all that is shown.
    if (mem_.renaming == info.key && rename_field(info.key, "", rename_value(row, mem_.renameColumn))) return;
    if (spec_.content && *spec_.content) {
        (*spec_.content)(ui_, info);
        return;
    }
    if (const std::optional<Icon> icon = model_->icon(row)) {
        NodeDesc d;
        d.kind = "icon";
        d.layout.width = d.layout.height = ui_.theme().iconSize;
        d.layout.shrink = 0.0f;
        d.decor.icon = *icon;
        ui_.leaf("icon", d);
    }
    NodeDesc label;
    label.kind = "text";
    label.role = Role::Text;
    label.text = literal_text(clipped(info.text, kMaxRowName));
    label.layout.grow = 1.0f;
    label.layout.minWidth = 0.0f;
    ui_.leaf("label", label);
}

void View::row_tail(const RowInfo& info) {
    if (spec_.tail && *spec_.tail) (*spec_.tail)(ui_, info);
}

void View::declare_row(std::size_t row, const std::string& nodeKey) {
    NodeDesc desc;
    const RowInfo info = row_desc(row, desc);
    desc.layout.direction = Direction::Row;
    desc.layout.align = Align::Center;
    desc.layout.height = desc.layout.minHeight = float(line_size(row));
    desc.layout.paddingX = Space::X6;
    desc.layout.gap = Space::X6;
    ui_.open(nodeKey, desc);
    row_content(row, info);
    if (!changed()) row_tail(info);
    ui_.close();
}

void View::declare_renamed() {
    NodeDesc desc;
    desc.layout.direction = Direction::Row;
    desc.layout.align = Align::Center;
    desc.layout.height = desc.layout.minHeight = lineHeight_;
    desc.layout.paddingX = desc.layout.gap = Space::X6;
    desc.layout.shrink = 0.0f;
    ui_.open(row_node_key(mem_.renaming), desc);
    // Copies: a field that ends its rename clears what mem_ holds.
    rename_field(std::string(mem_.renaming), std::string(mem_.renameColumn), std::string(mem_.renameValue));
    ui_.close();
}

void View::declare_bar() {
    const float barWidth = ui_.theme().size(Size::Bar);
    const double most = total() - view_;
    if (!measured_ || most <= 0.5) {
        if (bar_room()) {
            NodeDesc room;
            room.layout.width = room.layout.minWidth = barWidth;
            room.layout.shrink = 0.0f;
            ui_.leaf("room", room);
        }
        return;
    }
    const float height = float(view_);
    const float least = std::min(height, 3.0f * barWidth);
    const float length = std::min(height, std::max(least, float(view_ * view_ / total())));
    const float top = float(std::clamp(mem_.offset / most, 0.0, 1.0)) * (height - length);
    NodeDesc bar;
    bar.kind = "scrollBar";
    bar.input.click = true;
    bar.input.drag = true;
    bar.input.wheel = true;
    bar.input.wheelAxes = ScrollAxis::Y;
    bar.input.wheelAtStart = mem_.offset <= 0.5;
    bar.input.wheelAtEnd = mem_.offset >= most - 0.5;
    bar.layout.width = barWidth;
    bar.layout.shrink = 0.0f;
    bar.layout.scroll = ScrollAxis::Y;
    bar.layout.ownScroll = true;
    ui_.open("bar", bar);
    // The room is shared by how much each is to get, so the thumb is where it goes at any height of the bar.
    NodeDesc above;
    above.layout.height = 0.0f;
    above.layout.minHeight = 0.0f;
    above.layout.grow = top;
    ui_.leaf("above", above);
    NodeDesc thumb;
    thumb.kind = "thumb";
    thumb.decor.skin = Skin::Thumb;
    thumb.layout.height = thumb.layout.minHeight = least;
    thumb.layout.grow = length - least;
    ui_.leaf("thumb", thumb);
    NodeDesc below = above;
    below.layout.grow = std::max(0.0f, height - length - top);
    ui_.leaf("below", below);
    ui_.close();
}

void View::declare() {
    Selection& s = *selection_;
    NodeDesc root;
    root.kind = spec_.kind;
    root.role = spec_.role;
    root.name = spec_.name;
    if (!s.cursor.empty()) root.value = clipped(s.cursor, kMaxRowName);
    root.input.focus = true;
    root.input.arrows = true;
    root.input.context = true;
    root.input.set = true;
    root.input.drag = draggable();
    root.input.panelKeys = spec_.panelKeys;
    widget::apply_common(root, spec_);
    if (root.layout.minWidth == kAuto) root.layout.minWidth = 0.0f;
    if (root.layout.minHeight == kAuto) root.layout.minHeight = 0.0f;
    out_.node = ui_.open(key_, root);
    before_rows();

    NodeDesc view;
    view.layout.direction = Direction::Row;
    view.layout.grow = 1.0f;
    view.layout.minHeight = 0.0f;
    view.layout.minWidth = 0.0f;
    // What it would like: its rows, eight at most. The rows take whatever height the view ends up with.
    const double pitch = double(lineHeight_ + lineGap_);
    view.layout.height = float(count_ ? std::min(total(), double(wanted_lines()) * pitch) : 2.0 * pitch);
    ui_.open("view", view);
    NodeDesc body;
    body.kind = "rows";
    body.layout.scroll = ScrollAxis::Y;
    body.layout.ownScroll = true;
    body.layout.width = body_width();
    body.layout.minWidth = body.layout.minHeight = 0.0f;
    body.layout.grow = 1.0f;
    body.input.click = true;
    body.input.context = true;
    // Of the wheel only what moves the rows: the rest goes on to what holds the view.
    const bool down = measured_ && total() - view_ > 0.5, across = wheel_wanted();
    body.input.wheel = down || across;
    body.input.wheelAxes = down && across ? ScrollAxis::Both : across ? ScrollAxis::X : ScrollAxis::Y;
    body.input.wheelAtStart = down && mem_.offset <= 0.5;
    body.input.wheelAtEnd = down && mem_.offset >= total() - view_ - 0.5;
    body_desc(body);
    ui_.open("rows", body);

    mem_.rows.clear();
    std::size_t first = 0, end = 0;
    if (count_ == 0) {
        if (!spec_.placeholder.empty() && settled()) {
            NodeDesc hint;
            hint.kind = "text";
            hint.role = Role::Text;
            hint.text = spec_.placeholder;
            hint.decor.ink = ColorRole::TextDim;
            hint.look.wrap = true;
            hint.look.align = render::UiTextAlign::Center;
            hint.layout.paddingX = hint.layout.paddingY = Space::X6;
            ui_.leaf("placeholder", hint);
        }
    } else {
        first = line_at(mem_.offset);
        first = first > kOverscan ? first - kOverscan : 0;
        end = std::min(lines_, line_at(mem_.offset + view_) + 1 + kOverscan);
        const std::size_t from = first * cols_, to = std::min(count_, end * cols_);
        mem_.rows.reserve(to - from);
        bool doubled = false;  // said once, however many there are
        // Until a callback changes the model (or a drop's check did): the places of its rows are not these any more.
        for (std::size_t i = from; i < to && !ui_.full() && !changed(); ++i) {
            if ((capped_ || stale()) && row_lost(i)) continue;
            const std::string key = model_->key(i);
            std::string nodeKey = row_node_key(key);
            if (const auto found = model_->index_of(key); found && *found != i) {
                // Another row has the key. This one gets a node of its own, so that a press on it is a press on it.
                if (!std::exchange(doubled, true))
                    ui_.error("~keys",
                              "more than one row of '" + id_ + "' has the key '" + clipped(key, 128) +
                                  "': what is done to one is done to all of them",
                              "Give every row its own key.");
                nodeKey = row_node_key(key + "~~" + std::to_string(i));
            }
            mem_.rows.push_back({key, row_id(bodyId_, nodeKey), i});
            declare_row(i, nodeKey);
        }
        out_.first = from;
        out_.declared = mem_.rows.size();
        partial_ = mem_.rows.size() < to - from;
        // A field that is not declared commits or closes: the one of a row that is still there stays.
        if (changed() && !mem_.renaming.empty() && !fieldSeen_ &&
            std::none_of(mem_.rows.begin(), mem_.rows.end(),
                         [&](const Declared& d) { return d.key == mem_.renaming; }) &&
            model_->index_of(mem_.renaming))
            declare_renamed();
    }

    // Where a drop would go: drawn over the rows, above all of them.
    if (mark_ && measured_ && !changed()) {
        const Rect at = mark_of(*mark_);
        const float y = at.y - float(mem_.offset);
        if (y + at.h >= 0.0f && y <= float(view_)) {
            Overlay where;
            where.rect =
                Rect{body_.x + at.x * scale_, body_.y + std::max(0.0f, y) * scale_, at.w * scale_, at.h * scale_};
            where.side = Side::Center;
            NodeDesc mark;
            mark.kind = "dropMark";
            mark.overlay = where;
            mark.decor.skin = mark_->side == DropSide::Into ? Skin::DropFrame : Skin::DropMark;
            mark.input.passThrough = true;
            mark.layout.width = at.w;
            mark.layout.height = at.h;
            ui_.leaf("~mark", mark);
        }
    }
    ui_.close();  // rows

    const double shift = count_ ? mem_.offset - line_top(first) : 0.0;
    mem_.given = float(std::max(0.0, shift));
    ui_.set_scroll(bodyId_, {0.0f, mem_.given});
    mem_.placed = true;
    declare_bar();
    ui_.close();  // view
    after_rows();
    if (capped_ && !(source_stamp() == stamp_))
        ui_.error("~model", "the model of '" + id_ + "' changes in every build",
                  "revision() and count() change only when the rows do, and a callback of the view must not change "
                  "them at every build");
    ui_.close();  // the view's root
    ui_.expect_size(bodyId_, {body_.w, body_.h});
}

Stamp View::source_stamp() const { return model_ ? Stamp{model_->count(), model_->revision()} : Stamp{}; }

RowCheck View::row_check() {
    const ListModel* rows = checked_rows();
    if (!rows) return {};
    mem_.checkedLife = rows->watch();
    mem_.checked = rows;
    const auto check = [at = &mem_](std::string_view key) -> std::optional<NoRow> {
        if (at->checkedLife.expired()) return std::nullopt;  // nothing to ask
        const ListModel* model = at->checked;
        if (model->index_of(key)) return std::nullopt;
        const std::size_t count = model->count();
        if (key.find('~') != std::string_view::npos)
            for (std::size_t i = 0; i < count; ++i)
                if (row_node_key(model->key(i)) == key) return std::nullopt;
        NoRow none{"there is no row with the key '" + clipped(std::string(key), 256) + "'", {}};
        if (count <= kMaxSuggested) {
            std::vector<std::string> keys;
            keys.reserve(count);
            for (std::size_t i = 0; i < count; ++i) keys.push_back(model->key(i));
            none.suggestion = did_you_mean(clipped(std::string(key), 256), keys);
        }
        return none;
    };
    // One pointer: std::function holds it without an allocation, at every build.
    static_assert(sizeof(check) <= sizeof(void*) && std::is_trivially_copyable_v<decltype(check)>);
    return check;
}

void View::run() {
    const Response own = ui_.response(id_);
    widget::note_response(out_, own);
    capped_ = mem_.cuts >= kMostCuts;
    measure();
    read_input();
    if (refresh()) measure();
    ui_.set_virtual_rows(bodyId_, id_, row_check());
    follow();
    // Rows came in under a view that was at its end: it goes on with them, before what this build's input scrolls.
    if (spec_.followEnd && mem_.atEnd && measured_ && !scrolled_) mem_.offset = std::max(0.0, total() - view_);
    const double before = mem_.offset;
    wheel_and_bar();
    scrolled_ = scrolled_ || mem_.offset != before;
    pointer_input();
    // The field of a rename closes on Escape also before anything was typed in it.
    if (!mem_.renaming.empty()) {
        const Response field = ui_.response(rename_id());
        for (const FieldInput& input : field.input)
            if (input.kind == FieldInput::Kind::Key && input.key == UiKey::Escape) {
                ui_.set_focus(id_);
                cancel_rename();
                break;
            }
    }
    keyboard(own);
    seek_more();
    if (refresh()) measure();
    if (spec_.rename)
        if (const auto i = find_row(*spec_.rename)) begin_rename(*i);
    if (!mem_.renaming.empty() && (!model_ || !model_->index_of(mem_.renaming))) cancel_rename();  // its row went away
    if (std::optional<std::string> asked = ui_.take_reveal(id_)) {
        mem_.reveal = std::move(asked);
        mem_.revealed = false;
    }
    if (mem_.reveal && measured_) {
        const std::optional<std::size_t> i = find_row(*mem_.reveal);
        // Rows whose order is still being made move when it is done: the row is shown again then, unless the user
        // scrolled meanwhile.
        const bool left = mem_.revealed && scrolled_;
        if (i && !left) {
            show(*i);
            scrolled_ = true;  // asked for: a rename does not hold the view
        }
        mem_.revealed = i.has_value();
        if (left || settled()) mem_.reveal.reset(), mem_.revealed = false;
    }
    clamp();
    start_drag();
    drop_target();
    clamp();
    // A change of the model, or of the size of the view, does not take the row being renamed away: it is kept in sight.
    if (!mem_.renaming.empty() && measured_ && !scrolled_ && !changed()) {
        if (const auto i = model_->index_of(mem_.renaming)) {
            const std::size_t line = *i / cols_;
            const std::size_t first = line_at(mem_.offset), last = line_at(mem_.offset + view_);
            if (!(mem_.renameStamp == stamp_) || line + kOverscan < first || line > last + kOverscan) {
                show(*i);
                clamp();
            }
        }
    }
    if (const auto i = cursor_index()) mem_.cursorRow = *i;
    // Read before the rows are declared: a callback may change the model, and this row is the one that stays in place.
    if (lines_ > 0 && !changed()) {
        const std::size_t line = line_at(mem_.offset);
        mem_.anchorKey = mem_.offset > 0.0 && line * cols_ < count_ ? model_->key(line * cols_) : std::string();
        mem_.anchorDelta = mem_.offset - line_top(line);
    } else {
        mem_.anchorKey.clear();
    }
    if (measured_) mem_.atEnd = mem_.offset >= total() - view_ - 1.0;
    out_.atEnd = mem_.atEnd;
    declare();
    mem_.renameStamp = stamp_;
    // A callback changed the model: the rows are read again, and another build shows them. Not for ever: one that
    // changes it at every build would never let the window rest.
    const bool cut = !(source_stamp() == stamp_);
    mem_.cuts = cut ? std::min(mem_.cuts + 1, kMostCuts) : 0;
    if (cut) {
        refresh();
        measure();
        if (!capped_) ui_.invalidate();
        if (!mem_.renaming.empty() && !model_->index_of(mem_.renaming)) cancel_rename();
    }
    // Scrolled out of sight while its name was typed: what was typed is given. (The same when its row was one of those a
    // change of the model left undeclared: the Ui commits the edit of a field that is not there.)
    if (!mem_.renaming.empty() && !fieldSeen_) {
        if (const auto i = model_->index_of(mem_.renaming))
            if (mem_.renameText != rename_value(*i, mem_.renameColumn) &&
                rename_problem(mem_.renaming, mem_.renameColumn, rename_value(*i, mem_.renameColumn), mem_.renameText)
                    .empty())
                out_.renamed = Rename{mem_.renaming, mem_.renameText, mem_.renameColumn};
        if (ui_.focus() == rename_id()) ui_.set_focus(id_);
        end_rename();
    }
    out_.focused = out_.focused || (!mem_.renaming.empty());
    if (!mem_.renaming.empty()) out_.renameField = rename_id();
    out_.settled = settled() && mem_.seek.empty();
    if (!out_.settled) ui_.invalidate();
}

}  // namespace lists

std::string view_row_id(std::string_view viewId, std::string_view key) {
    return lists::row_id(std::string(viewId) + "/view/rows", key);
}

ListResult list(Ui& ui, std::string_view key, const ListProps& props) {
    ListResult out;
    lists::ViewSpec spec;
    spec.kind = "list";
    spec.selection = props.selection;
    spec.multiple = props.multiple;
    spec.renamable = props.renamable;
    spec.renameCheck = &props.renameCheck;
    spec.typeToFind = props.typeToFind;
    spec.followEnd = props.followEnd;
    spec.panelKeys = props.panelKeys;
    if (props.rename) spec.rename = &*props.rename;
    spec.dropBetween = props.dropBetween;
    spec.dropInto = props.dropInto;
    spec.name = props.name;
    spec.placeholder = props.placeholder;
    spec.drag = &props.drag;
    spec.accept = &props.accept;
    spec.content = &props.content;
    spec.tail = &props.tail;
    spec.above = &props.above;
    spec.tooltip = props.tooltip;
    spec.reason = props.reason;
    spec.enabled = props.enabled;
    spec.shown = props.shown;
    spec.layout = props.layout;
    lists::View(ui, key, std::move(spec), props.model, out).run();
    return out;
}

// ---- From data --------------------------------------------------------------------------------------------------------

namespace {

constexpr std::size_t kMaxDataCount = 10'000'000;  // of a list that holds only some of its rows
constexpr std::size_t kRangeMargin = 100, kRangeMost = 1000;

// The rows of a list that was given its "count": row `i` is called by its number; only those of `items` have a text.
class RangeModel final : public ListModel {
public:
    const VectorModel* held = nullptr;
    std::size_t total = 0, first = 0;

    std::size_t count() const override { return total; }
    std::string key(std::size_t row) const override { return std::to_string(row); }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        std::size_t row = 0;
        const auto [end, error] = std::from_chars(key.data(), key.data() + key.size(), row);
        if (error != std::errc() || end != key.data() + key.size() || row >= total) return std::nullopt;
        return row;
    }
    std::string text(std::size_t row) const override { return has(row) ? held->text(row - first) : std::string(); }
    std::optional<Icon> icon(std::size_t row) const override {
        return has(row) ? held->icon(row - first) : std::nullopt;
    }
    bool can_rename(std::size_t) const override { return false; }
    std::uint64_t revision() const override { return revision_; }
    void changed() { ++revision_; }

private:
    bool has(std::size_t row) const { return row >= first && row - first < held->count(); }
    std::uint64_t revision_ = 0;
};

void declare_list(DataNode& node) {
    struct Held {
        DataSeen seen;
        VectorModel model;
        RangeModel range;
        Selection selection;
        std::string value;
        bool filled = false;
        std::size_t askedFirst = 0, askedCount = 0;  // the last rows asked for
    };
    const std::string id = node.ui.child_id(node.key);
    Held& held = node.ui.state<Held>(id);
    bool refilled = false;
    if (node.changed(held.seen, "items")) {
        std::vector<VectorModel::Item> items;
        const auto given = node.props.find("items");
        if (given != node.props.end() && given->is_array()) {
            node.ui.note_work(given->size());
            items.reserve(given->size());
            for (const Json& item : *given) {
                VectorModel::Item one;
                if (item.is_string()) {
                    one.key = one.text = item.get<std::string>();
                } else {
                    one.key = widget::text_prop(item, "id");
                    const Text name = item.contains("name") ? widget::text_value(item, "name") : literal_text(one.key);
                    one.text = node.ui.strings().resolve(name);
                    one.icon = icon_from_name(widget::text_prop(item, "icon"));
                }
                items.push_back(std::move(one));
            }
        }
        held.model.items = std::move(items);
        held.model.changed();
        refilled = true;
    }
    const auto number = [&](const char* name) -> std::optional<std::size_t> {
        const auto it = node.props.find(name);
        if (it == node.props.end() || !it->is_number()) return std::nullopt;
        return std::size_t(std::clamp(it->get<double>(), 0.0, double(kMaxDataCount)));
    };
    const std::optional<std::size_t> total = number("count");
    if (total) {
        const std::size_t first = std::min(number("first").value_or(0), *total);
        if (refilled || held.range.total != *total || held.range.first != first || !held.range.held) {
            // Rows from where the last request began, of the same list, are its answer: one with fewer rows than were
            // asked is all there is, and asking again would bring the same for ever. Any other rows start anew.
            const bool answer = held.range.held && held.range.total == *total && first == held.askedFirst;
            held.range.held = &held.model;
            held.range.total = *total;
            held.range.first = first;
            held.range.changed();
            if (!answer) held.askedCount = 0;
        }
    }
    const std::string value = widget::text_prop(node.props, "value");
    if (!held.filled || value != held.value) {
        held.filled = true;
        held.value = value;
        held.selection.clear();
        if (!value.empty()) held.selection.select(value);
    }

    ListProps props;
    props.name = node.name;
    props.model = total ? static_cast<const ListModel*>(&held.range) : &held.model;
    props.selection = &held.selection;
    props.multiple = !total && widget::bool_prop(node.props, "multiple", false);
    props.typeToFind = !total;  // most of the rows are not here to be searched
    props.placeholder = widget::text_value(node.props, "placeholder");
    props.panelKeys = true;  // where a press takes no keyboard, a press on a row of a tree from data still gives it one
    widget::common_from_data(props, node);
    const auto chosen = [&] {
        if (!props.multiple) return held.selection.keys.empty() ? Json("") : Json(*held.selection.keys.begin());
        std::vector<std::string> keys(held.selection.keys.begin(), held.selection.keys.end());
        std::sort(keys.begin(), keys.end());  // the same whatever the set holds them as
        Json out = Json::array();
        for (const std::string& key : keys) out.push_back(key);
        return out;
    };
    const Json before = chosen();
    const ListResult result = list(node.ui, node.key, props);
    if (result.changed) node.ui.edit_set(id, before, chosen());
    if (!total || result.declared == 0) return;
    const std::size_t from = result.first, to = std::min(from + result.declared, *total);
    if (from >= held.range.first && to <= held.range.first + held.model.count()) return;
    const std::size_t first = from - std::min(from, kRangeMargin);
    const std::size_t count = std::min({to - first + kRangeMargin, kRangeMost, *total - first});
    if (held.askedCount != 0 && from >= held.askedFirst && to <= held.askedFirst + held.askedCount) return;
    held.askedFirst = first;
    held.askedCount = count;
    node.ui.note_range(id, first, count);
}

}  // namespace

void register_lists_kinds(KindTable& table) {
    table.add(widget::widget_kind(
        "list", Role::List, false,
        {{"items", PropType::Rows, 0, 0, "", "", "The rows, 5,000 at most: ids, or {\"id\", \"name\", \"icon\"}."},
         {"value", PropType::String, 0, 0, "", "", "The id of the selected row."},
         {"count", PropType::Integer, 0, 10'000'000, "", "",
          "How many rows there are when \"items\" holds only some: a row's id is then its number, from 0, and the "
          "event \"range\" asks for the rows that are needed."},
         {"first", PropType::Integer, 0, 10'000'000, "", "0", "With \"count\": the number of the first row of items."},
         {"multiple", PropType::Bool, 0, 0, "", "false", "Shift and Cmd/Ctrl select more than one."},
         {"placeholder", PropType::Text, 0, 0, "", "", "Shown while there are no rows."}},
        "A list of rows of text, called by its \"name\".", declare_list));
}

}  // namespace fa::toolui
