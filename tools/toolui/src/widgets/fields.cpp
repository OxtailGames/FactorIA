// The one-line text field (fa/toolui/widgets/fields.h). The text is edited by fa::text_edit, the same model as the
// game's fields; its positions are code points and the text layout's are bytes.
#include "fa/toolui/widgets/fields.h"

#include <algorithm>

#include "fa/core/text_edit.h"
#include "fa/platform/clipboard.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

struct FieldState {
    text_edit::State edit;
    std::string seen;    // the caller's value at the last build
    std::string before;  // what it held when the typing began
    bool active = false;         // the keyboard was in it
    bool editing = false;        // typed in and neither committed nor cancelled
    bool keepSelection = false;  // the press that gave it the keyboard selects all: its click moves nothing
};

constexpr std::string_view kDot = "\xE2\x80\xA2";  // U+2022, what a password shows for each character

bool starts_character(char c) { return (static_cast<unsigned char>(c) & 0xC0) != 0x80; }

std::size_t byte_of(const std::string& text, std::int32_t index) {
    std::int32_t at = 0;
    for (std::size_t i = 0; i < text.size(); ++i)
        if (starts_character(text[i]) && at++ == index) return i;
    return text.size();
}

std::int32_t index_of(const std::string& text, std::size_t byte) {
    std::int32_t at = 0;
    for (std::size_t i = 0; i < text.size() && i < byte; ++i)
        if (starts_character(text[i])) ++at;
    return at;
}

std::string dots(std::int32_t count) {
    std::string out;
    out.reserve(std::size_t(count) * kDot.size());
    for (std::int32_t i = 0; i < count; ++i) out += kDot;
    return out;
}

// The character under `point` (logical units from the field's top left), as the text was placed in the last build.
std::int32_t index_under(const Ui& ui, const std::string& id, const std::string& textId, const FieldState& state,
                         bool password, Vec2 point) {
    const PlacedText placed = ui.last_text(textId);
    if (!placed.layout) return 0;
    const Rect rect = ui.last_rect(id);
    const std::size_t byte = placed.layout
                                 ->byte_at(rect.x + point.x * ui.scale() - placed.origin.x,
                                           rect.y + point.y * ui.scale() - placed.origin.y)
                                 .byte;
    if (password) return std::int32_t(std::min<std::size_t>(byte / kDot.size(), std::size_t(text_edit::length(state.edit))));
    return text_edit::snap_to_boundary(state.edit.text, index_of(state.edit.text, byte));
}

void pointer_input(const Ui& ui, const std::string& id, const std::string& textId, const Response& response,
                   bool password, FieldState& state) {
    text_edit::State& edit = state.edit;
    const auto under = [&](Vec2 point) { return index_under(ui, id, textId, state, password, point); };
    if (response.dragStarted || response.dragging || response.dragEnded) {
        const Vec2 from{response.pointer.x - response.dragTotal.x, response.pointer.y - response.dragTotal.y};
        const std::int32_t anchor = under(from);
        edit.caret = under(response.pointer);
        edit.anchor = anchor;
        state.keepSelection = false;
    } else if (response.doubleClicked) {
        text_edit::select_word_at(edit, under(response.pointer));
        state.keepSelection = false;
    } else if (response.clicked()) {
        if (!state.keepSelection) text_edit::set_caret(edit, under(response.pointer), false);
        state.keepSelection = false;
    }
}

}  // namespace

TextFieldResult text_field(Ui& ui, std::string_view key, const TextFieldProps& props) {
    TextFieldResult out;
    const std::string id = ui.child_id(key);
    const std::string textId = id + "/box/text";
    const Response response = ui.response(id);
    const Response clear = props.search ? ui.response(id + "/box/clear") : Response{};
    widget::note_response(out, response);
    out.hovered = out.hovered || clear.hovered;
    out.focused = out.focused || clear.focused;

    text_edit::Options options;
    options.maxLength = std::int32_t(std::min(props.maxLength ? props.maxLength : kMaxFieldText, kMaxTextBytes / 8));
    FieldState& state = ui.state<FieldState>(id);
    text_edit::State& edit = state.edit;
    edit.oneWord = props.password;
    if (!state.active || (!state.editing && props.value != state.seen)) {
        edit.text = text_edit::sanitize(props.value, true);
        text_edit::normalize(edit);
    }
    state.seen = props.value;
    const std::string atStart = edit.text;

    if ((response.focused || response.focusGained) && !state.active) {
        state.active = true;
        state.before = edit.text;
        text_edit::select_all(edit);
        state.keepSelection = response.pressed || response.clicked();
    }

    // One step of typing: what it held before is what an Escape or an Undo brings back.
    const auto note_change = [&](const std::string& was) {
        if (edit.text == was) return;
        out.changed = true;
        if (!state.editing) {
            state.editing = true;
            state.before = was;
            ui.edit_begin(id, was);
        }
        ui.edit_change(id, edit.text);
    };
    const auto commit = [&] {
        if (!state.editing) return;
        state.editing = false;
        ui.edit_commit(id, edit.text);
        if (edit.text != state.before) out.committed = true;
        state.before = edit.text;
    };

    if (state.active) pointer_input(ui, id, textId, response, props.password, state);

    const bool mac = ui.input_settings().mac;
    const std::uint8_t primary = mac ? mods::kSuper : mods::kCtrl;
    const std::uint8_t byWord = mac ? mods::kAlt : mods::kCtrl;
    for (const FieldInput& input : response.input) {
        state.keepSelection = false;
        const std::string was = edit.text;
        if (input.kind != FieldInput::Kind::Key) {
            text_edit::insert(edit, input.text, options);
            note_change(was);
            continue;
        }
        const bool shift = (input.modifiers & mods::kShift) != 0;
        const bool word = (input.modifiers & byWord) != 0;
        const bool command = (input.modifiers & primary) != 0;
        switch (input.key) {
            case UiKey::Backspace: text_edit::backspace(edit, word); break;
            case UiKey::Delete: text_edit::del(edit, word); break;
            case UiKey::Left:
                if (mac && command)
                    text_edit::move_home(edit, shift);
                else
                    text_edit::move_left(edit, word, shift);
                break;
            case UiKey::Right:
                if (mac && command)
                    text_edit::move_end(edit, shift);
                else
                    text_edit::move_right(edit, word, shift);
                break;
            case UiKey::Up:
            case UiKey::Home: text_edit::move_home(edit, shift); break;
            case UiKey::Down:
            case UiKey::End: text_edit::move_end(edit, shift); break;
            case UiKey::A:
                if (command) text_edit::select_all(edit);
                break;
            case UiKey::C:
                if (command && !props.password && text_edit::has_selection(edit))
                    ui.clipboard().set(text_edit::selected_text(edit));
                break;
            case UiKey::X:
                if (command && !props.password && text_edit::has_selection(edit))
                    ui.clipboard().set(text_edit::cut(edit));
                break;
            case UiKey::V:
                if (command) text_edit::insert(edit, ui.clipboard().get(), options);
                break;
            case UiKey::Enter: commit(); break;
            case UiKey::Escape:
                if (state.editing) {
                    state.editing = false;
                    edit.text = state.before;
                    text_edit::select_all(edit);
                    ui.edit_cancel(id);
                    out.changed = out.cancelled = true;
                }
                continue;
            default: break;
        }
        note_change(was);
    }

    if (response.setValue && response.setValue->is_string()) {
        const std::string was = edit.text;
        edit.text = text_edit::sanitize(response.setValue->get_ref<const std::string&>(), true);
        if (text_edit::length(edit) > options.maxLength) edit.text.resize(byte_of(edit.text, options.maxLength));
        edit.caret = edit.anchor = text_edit::length(edit);
        text_edit::normalize(edit);
        note_change(was);
        commit();
    }

    if (state.active && !response.focused) {
        commit();
        state.active = false;
    }

    if (clear.clicked() && !edit.text.empty()) {
        commit();
        ui.edit_set(id, edit.text, "");
        edit.text.clear();
        edit.caret = edit.anchor = 0;
        state.before.clear();
        out.changed = out.committed = true;
        ui.set_focus(id);
    }
    out.value = edit.text;
    if (edit.text != atStart) ui.invalidate();

    // ---- What is shown ------------------------------------------------------------------------------------------------
    const bool focused = state.active;
    Composition composition = focused ? ui.composition() : Composition{};
    const std::int32_t length = text_edit::length(edit);
    std::string shown = props.password ? dots(length) : edit.text;
    Decor decor;
    decor.located = true;
    const auto shownByte = [&](std::int32_t index) {
        return props.password ? std::size_t(index) * kDot.size() : byte_of(shown, index);
    };
    if (focused && !composition.text.empty()) {
        const std::size_t from = shownByte(text_edit::selection_min(edit));
        const std::size_t to = shownByte(text_edit::selection_max(edit));
        const std::string composed =
            props.password ? dots(index_of(composition.text, composition.text.size())) : composition.text;
        const std::size_t caret = props.password ? std::size_t(std::max(0, composition.caret)) * kDot.size()
                                                 : byte_of(composed, composition.caret);
        shown = shown.substr(0, from) + composed + shown.substr(to);
        decor.composeFrom = std::int32_t(from);
        decor.composeTo = std::int32_t(from + composed.size());
        decor.caret = std::int32_t(from + std::min(caret, composed.size()));
    } else if (focused) {
        decor.caret = std::int32_t(shownByte(edit.caret));
        decor.selectFrom = std::int32_t(shownByte(text_edit::selection_min(edit)));
        decor.selectTo = std::int32_t(shownByte(text_edit::selection_max(edit)));
    }
    const bool placeholder = shown.empty();
    decor.ink = placeholder ? ColorRole::TextDim : ColorRole::Text;

    const Theme& theme = ui.theme();
    NodeDesc root;
    root.kind = "textField";
    root.role = Role::TextField;
    root.name = props.name;
    if (!props.password) root.value = edit.text;
    root.input.text = root.input.focus = root.input.click = root.input.drag = root.input.set = true;
    root.input.hover = true;
    root.layout.gap = Space::X2;
    widget::apply_common(root, props);
    out.node = ui.open(key, root);

    NodeDesc box;
    box.kind = "box";
    box.layout.direction = Direction::Row;
    box.layout.height = theme.size(Size::Control);
    box.layout.paddingX = Space::X6;
    box.layout.gap = Space::X6;
    box.layout.align = Align::Center;
    box.layout.shrink = 0.0f;
    box.decor.skin = Skin::Field;
    box.decor.ring = true;
    box.decor.error = !props.error.empty();
    ui.open("box", box);
    float chrome = 2.0f * theme.space(Space::X6);
    if (props.search) {
        NodeDesc icon;
        icon.kind = "icon";
        icon.layout.width = icon.layout.height = theme.iconSize;
        icon.layout.shrink = 0.0f;
        icon.decor.icon = Icon::Search;
        icon.decor.ink = ColorRole::TextDim;
        ui.leaf("icon", icon);
        chrome += theme.iconSize + theme.space(Space::X6);
    }
    const bool clearable = props.search && !edit.text.empty();
    if (clearable) chrome += theme.iconSize + theme.space(Space::X6);

    NodeDesc text;
    text.kind = "text";
    text.text = placeholder ? props.placeholder : literal_text(shown);
    // In a field being typed in the caret is followed; else a long text ends in an ellipsis and the tooltip has it all.
    text.look.elide = focused ? render::UiTextElide::None : render::UiTextElide::End;
    text.layout.width = std::max(0.0f, theme.size(Size::Field) - chrome);
    text.layout.minWidth = 0.0f;
    text.layout.grow = 1.0f;
    text.layout.alignSelf = Align::Stretch;
    text.decor = decor;
    ui.leaf("text", text);

    if (clearable) {
        NodeDesc button;
        button.kind = "button";
        button.role = Role::Button;
        button.name = "toolui.clear"_k;
        button.tooltip = "toolui.clear"_k;
        button.layout.width = button.layout.height = theme.iconSize;
        button.layout.shrink = 0.0f;
        button.input.click = button.input.focus = button.input.hover = true;
        button.decor.skin = Skin::Quiet;
        button.decor.icon = Icon::Close;
        button.decor.ink = ColorRole::TextDim;
        button.decor.ring = true;
        ui.leaf("clear", button);
    }
    ui.close();
    if (!props.error.empty()) {
        NodeDesc error;
        error.kind = "text";
        error.role = Role::Alert;
        error.text = props.error;
        error.look.font = FontStep::Small;
        error.look.wrap = true;
        error.decor.ink = ColorRole::Danger;
        ui.leaf("error", error);
    }
    ui.close();
    return out;
}

// ---- From data ------------------------------------------------------------------------------------------------------

namespace {

void declare_text_field(DataNode& node) {
    TextFieldProps props;
    props.name = node.name;
    props.placeholder = widget::text_value(node.props, "placeholder");
    props.error = widget::text_value(node.props, "error");
    props.search = widget::bool_prop(node.props, "search", false);
    props.password = widget::bool_prop(node.props, "password", false);
    props.maxLength = std::size_t(std::clamp(widget::number_prop(node.props, "maxLength", 0.0), 0.0, 100000.0));
    widget::common_from_data(props, node);
    std::string& value =
        widget::data_value(node.ui, node.ui.child_id(node.key), widget::text_prop(node.props, "value"));
    props.value = value;
    value = text_field(node.ui, node.key, props).value;
}

}  // namespace

void register_fields_kinds(KindTable& table) {
    table.add(widget::widget_kind(
        "textField", Role::TextField, false,
        {{"value", PropType::String, 0, 0, "", "", "What it holds."},
         {"placeholder", PropType::Text, 0, 0, "", "", "Shown while it is empty."},
         {"error", PropType::Text, 0, 0, "", "", "Why the value is refused: shown under the field."},
         {"search", PropType::Bool, 0, 0, "", "false", "A magnifier and a button that clears it."},
         {"password", PropType::Bool, 0, 0, "", "false", "Dots; neither copied nor listed."},
         {"maxLength", PropType::Integer, 0, 100000, "", "0", "The most characters; 0 is 4096."}},
        "A field of one line, called by its \"name\".", declare_text_field));
}

}  // namespace fa::toolui
