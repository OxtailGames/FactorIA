// Drag and drop inside a window and what the views of many rows ask of the Ui (fa/toolui/tree.h).
#include <algorithm>
#include <cmath>
#include <utility>

#include "clip.h"
#include "fa/toolui/tree.h"
#include "input_state.h"

namespace fa::toolui {

namespace {

constexpr float kPictureOffset = 12.0f;  // logical: from the pointer to the picture of what is dragged
constexpr std::size_t kMaxTargets = 4096;
constexpr std::size_t kMaxDroppedFiles = 4096;

struct PayloadKind {
    std::string_view kind, type;
};
constexpr PayloadKind kPayloads[] = {
    {"entity", "FA_ENTITY"},
    {"asset", "FA_ASSET"},
    {"imageLayer", "FA_IMAGE_LAYER"},
    {"vectorItem", "FA_VECTOR_ITEM"},
};

bool within(std::string_view id, std::string_view of) {
    return id.size() >= of.size() && id.substr(0, of.size()) == of && (id.size() == of.size() || id[of.size()] == '/');
}

std::string unescaped(std::string_view key) {
    std::string out;
    out.reserve(key.size());
    for (std::size_t i = 0; i < key.size(); ++i) {
        if (key[i] == '%' && key.substr(i, 3) == "%2F") {
            out += '/';
            i += 2;
        } else if (key[i] == '%' && key.substr(i, 3) == "%25") {
            out += '%';
            i += 2;
        } else {
            out += key[i];
        }
    }
    return out;
}

}  // namespace

std::optional<PanelPayload> panel_payload(const DragData& data) {
    const Json* value = &data.data;
    if (value->is_array() && !value->empty()) value = &(*value)[0];
    if (!value->is_string()) return std::nullopt;
    const std::string& text = value->get_ref<const std::string&>();
    if (text.empty() || text.size() >= kMaxPayloadBytes || text.find('\0') != std::string::npos) return std::nullopt;
    for (const PayloadKind& known : kPayloads) {
        if (data.kind != known.kind) continue;
        PanelPayload out{std::string(known.type), text};
        out.bytes.push_back('\0');
        return out;
    }
    return std::nullopt;
}

std::optional<DragData> drag_from_payload(std::string_view type, std::string_view bytes) {
    if (bytes.size() > kMaxPayloadBytes) return std::nullopt;
    const std::string_view text = bytes.substr(0, bytes.find('\0'));
    if (text.empty()) return std::nullopt;
    for (const PayloadKind& known : kPayloads) {
        if (type != known.type) continue;
        DragData out;
        out.kind = known.kind;
        out.data = std::string(text);
        out.label = text;
        return out;
    }
    return std::nullopt;
}

// ---- The life of a drag -----------------------------------------------------------------------------------------------
// A build resolves which target of the last one is under the pointer; the one after the button let go delivers.

void Ui::drag_begin() {
    DragState& drag = io_->drag;
    drag.winner.clear();
    drag.refused = false;
    drag.reason = {};
    drag.delivering = drag.active && drag.dropped;
    if (drag.active && io_->pointerKnown && !building_) {
        const NodeIndex under = node_at(io_->pointer.x, io_->pointer.y);
        const NodeIndex modal = top_modal();
        if (under != kNoNode && allowed(under, modal)) {
            const std::string_view id = nodes_[under].id;
            for (const std::string& target : drag.targets)
                if (target.size() > drag.winner.size() && within(id, target)) drag.winner = target;
        }
    }
    drag.targets.clear();
    io_->virtualRows.clear();
    io_->items.clear();
    io_->expectedSizes.clear();
}

void Ui::drag_picture() {
    const DragState& drag = io_->drag;
    if (!drag.active || drag.dropped || !io_->pointerKnown) return;
    const float away = kPictureOffset * scale_;
    Overlay where;
    where.rect = Rect{io_->pointer.x + away, io_->pointer.y + away, 1.0f, 1.0f};
    NodeDesc box;
    box.kind = "dragPicture";
    box.overlay = where;
    box.decor.skin = Skin::Picture;
    box.input.passThrough = true;
    box.layout.direction = Direction::Row;
    box.layout.align = Align::Center;
    box.layout.gap = Space::X6;
    box.layout.padding(Space::X6);
    box.layout.maxWidth = 3.0f * theme_.size(Size::Field);
    open("~drag", box);
    if (drag.data.icon) {
        NodeDesc icon;
        icon.kind = "icon";
        icon.layout.width = icon.layout.height = theme_.iconSize;
        icon.layout.shrink = 0.0f;
        icon.decor.icon = *drag.data.icon;
        leaf("icon", icon);
    }
    NodeDesc label;
    label.kind = "text";
    label.role = Role::Text;
    label.text = literal_text(clipped(drag.data.label, 256));
    label.layout.minWidth = 0.0f;
    leaf("label", label);
    // The answer of the last build: this one is not asked yet.
    if (!drag.reason.empty()) {
        NodeDesc why;
        why.kind = "text";
        why.role = Role::Alert;
        why.text = drag.reason;
        why.decor.ink = ColorRole::Danger;
        leaf("reason", why);
    }
    close();
}

void Ui::drag_end() {
    DragState& drag = io_->drag;
    if (drag.active) {
        const bool lost = !drag.external && !drag.dropped && !(io_->captured && io_->capture == drag.source);
        if (drag.delivering || lost) {
            const bool delivered = drag.delivering;
            if (drag.external) forget_pointer();
            std::vector<std::string> targets = std::move(drag.targets);
            drag = {};
            drag.targets = std::move(targets);
            if (delivered) io_->again = true;
        }
    }
    for (const auto& [id, size] : io_->expectedSizes) {
        const Node* n = find(id);
        if (n && (std::abs(n->rect.w - size.x) > 0.5f || std::abs(n->rect.h - size.y) > 0.5f)) io_->again = true;
    }
}

void Ui::drag_released(bool cancelled) {
    DragState& drag = io_->drag;
    if (!drag.active || drag.external || drag.source != io_->capture) return;
    if (cancelled)
        drag.active = false;
    else
        drag.dropped = true;
    io_->again = true;
}

void Ui::start_drag(std::string_view source, DragData data) {
    DragState& drag = io_->drag;
    const bool held = io_->captured && io_->dragging && io_->capture == source;
    const bool over = !held && response(source).dragEnded;  // let go before the build saw it start
    if (!held && !over) return;
    drag.active = true;
    drag.external = false;
    drag.dropped = over;
    drag.data = std::move(data);
    drag.source = source;
    io_->again = true;
}

const DragData* Ui::drag_data() const { return io_->drag.active ? &io_->drag.data : nullptr; }

DropHover Ui::drop_target(std::string_view id) {
    DragState& drag = io_->drag;
    if (drag.targets.size() < kMaxTargets) drag.targets.emplace_back(id);
    DropHover out;
    if (!drag.active || drag.winner != id) return out;
    out.data = &drag.data;
    out.pointer = io_->pointer;
    out.dropped = drag.delivering;
    return out;
}

void Ui::drop_verdict(const DropVerdict& verdict) {
    DragState& drag = io_->drag;
    if (!drag.active) return;
    drag.refused = !verdict.accept;
    drag.reason = verdict.accept ? Text{} : verdict.reason;
    // The picture is declared at end(), after every target has answered.
}

void Ui::drag_external(DragData data, float x, float y) {
    if (!std::isfinite(x) || !std::isfinite(y)) return;
    DragState& drag = io_->drag;
    drag.active = drag.external = true;
    drag.dropped = false;
    drag.data = std::move(data);
    drag.source.clear();
    io_->pointer = {x, y};
    io_->pointerKnown = true;
    io_->again = true;
}

// A drag of another window never gave this one the pointer: what was under it is no longer hovered.
void Ui::forget_pointer() {
    io_->pointerKnown = false;
    move_hot({});
}

void Ui::drop_external() {
    DragState& drag = io_->drag;
    if (!drag.active || !drag.external) return;
    drag.dropped = true;
    io_->again = true;
}

void Ui::cancel_drag() {
    if (!io_->drag.active) return;
    if (io_->drag.external) forget_pointer();
    io_->drag.active = false;
    io_->again = true;
}

void Ui::drop_files(const std::vector<std::string>& paths, float x, float y) {
    if (paths.empty()) return;
    DragData data;
    data.kind = kFilesKind;
    data.data = Json::array();
    for (std::size_t i = 0; i < paths.size() && i < kMaxDroppedFiles; ++i) data.data.push_back(paths[i]);
    data.label = paths.front();
    data.icon = Icon::File;
    drag_external(std::move(data), x, y);
    drop_external();
}

// ---- Views of many rows -----------------------------------------------------------------------------------------------

void Ui::reveal(std::string_view view, std::string key) {
    io_->reveals.insert_or_assign(std::string(view), std::move(key));
    invalidate();
}

std::optional<std::string> Ui::take_reveal(std::string_view view) {
    const auto it = io_->reveals.find(view);
    if (it == io_->reveals.end()) return std::nullopt;
    std::string key = std::move(it->second);
    io_->reveals.erase(it);
    return key;
}

void Ui::set_virtual_rows(std::string_view prefix, std::string_view view, RowCheck check) {
    io_->virtualRows.push_back({std::string(prefix), std::string(view), std::move(check)});
}

std::optional<NoRow> Ui::check_row(std::string_view id) const {
    std::string key;
    const std::string view = virtual_view(id, &key);
    if (view.empty()) return std::nullopt;
    for (const VirtualRows& rows : io_->virtualRows)
        if (rows.view == view && rows.check && within(id, rows.prefix)) return rows.check(key);
    return std::nullopt;
}

std::string Ui::virtual_view(std::string_view id, std::string* key) const {
    const VirtualRows* found = nullptr;
    for (const VirtualRows& rows : io_->virtualRows)
        if (id.size() > rows.prefix.size() + 1 && within(id, rows.prefix) &&
            (!found || rows.prefix.size() > found->prefix.size()))
            found = &rows;
    if (!found) return {};
    if (key) {
        std::string_view rest = id.substr(found->prefix.size() + 1);
        *key = unescaped(rest.substr(0, rest.find('/')));
    }
    return found->view;
}

void Ui::expect_size(std::string_view id, Vec2 pixels) { io_->expectedSizes.emplace_back(std::string(id), pixels); }

float Ui::text_width(std::string_view text, const TextLook& look) {
    render::UiTextStyle style;
    style.font = font_;
    style.size = theme_.font(look.font) * scale_;
    style.bold = look.bold;
    style.tabularFigures = look.tabular;
    render::UiTextBox box;
    box.width = 1.0e6f;
    box.wrap = false;
    box.elide = render::UiTextElide::None;
    const auto layout = cache_.layout(clipped(std::string(text), 4096), style, box);
    return layout ? std::ceil(layout->width()) / scale_ : 0.0f;
}

std::optional<Vec2> Ui::pointer() const {
    if (!io_->pointerKnown) return std::nullopt;
    return io_->pointer;
}

}  // namespace fa::toolui
