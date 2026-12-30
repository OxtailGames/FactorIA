// The one-line text field (fa/toolui/widgets/fields.h). The text is edited by fa::text_edit, the same model as the
// game's fields; its positions are code points and the text layout's are bytes.
#include "fa/toolui/widgets/fields.h"

#include <algorithm>

#include "fa/core/text_edit.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/text_history.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

struct FieldState {
    text_edit::State edit;
    std::string seen;            // the caller's value at the last build
    std::string before;          // what it held when the typing began
    bool active = false;         // the keyboard was in it
    bool editing = false;        // typed in and neither committed nor cancelled
    bool keepSelection = false;  // the press that gave it the keyboard selects all: its click moves nothing
    std::uint64_t reset = 0;     // TextFieldProps::reset as it was last seen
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
    const std::size_t byte =
        placed.layout
            ->byte_at(rect.x + point.x * ui.scale() - placed.origin.x, rect.y + point.y * ui.scale() - placed.origin.y)
            .byte;
    if (password)
        return std::int32_t(std::min<std::size_t>(byte / kDot.size(), std::size_t(text_edit::length(state.edit))));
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

namespace widget {

void forget_text_field(Ui& ui, std::string_view id) {
    ui.state<FieldState>(id) = FieldState{};
    ui.state_while_declared<TextHistory>(id).clear();
}

}  // namespace widget

TextFieldResult text_field(Ui& ui, std::string_view key, const TextFieldProps& props) {
    TextFieldResult out;
    const std::string id = ui.child_id(key);
    const std::string textId = id + "/box/text";
    if (ui.edit_retarget(id)) widget::forget_text_field(ui, id);  // nothing typed for another object goes to this one
    const Response response = ui.response(id);
    const Response clear = props.search ? ui.response(id + "/box/clear") : Response{};
    widget::note_response(out, response);
    out.hovered = out.hovered || clear.hovered;
    out.focused = out.focused || clear.focused;

    text_edit::Options options;
    options.maxLength = std::int32_t(std::min(props.maxLength ? props.maxLength : kMaxFieldText, kMaxTextBytes / 8));
    ui.set_secret(id, props.password);
    FieldState& state = ui.state<FieldState>(id);
    TextHistory& history = ui.state_while_declared<TextHistory>(id);  // the undo steps go when the field does
    text_edit::State& edit = state.edit;
    edit.oneWord = props.password;
    // The Ui ended the edit while the field was away: what it held then is the caller's to say now.
    if (state.editing && props.reportsEdits && !ui.editing(id)) state.editing = state.active = false;
    const bool again = props.reset != state.reset;
    if (again && state.editing) {
        state.editing = false;
        if (props.reportsEdits) ui.edit_cancel(id);
    }
    if (!state.active || again || (!state.editing && props.value != state.seen)) {
        std::string fresh = text_edit::sanitize(props.value, true);
        if (fresh != edit.text) history.clear();
        edit.text = std::move(fresh);
        text_edit::normalize(edit);
    }
    if (again) edit.caret = edit.anchor = text_edit::length(edit);
    state.reset = props.reset;
    state.seen = props.value;
    const std::string atStart = edit.text;

    if ((response.focused || response.focusGained) && !state.active) {
        state.active = true;
        state.before = edit.text;
        if (!response.focusResumed && props.caretAtEnd) {
            edit.caret = edit.anchor = text_edit::length(edit);
        } else if (!response.focusResumed) {
            text_edit::select_all(edit);
            if (props.selectBytes && props.selectBytes < edit.text.size())
                edit.caret = std::int32_t(std::count_if(
                    edit.text.begin(), edit.text.begin() + std::ptrdiff_t(props.selectBytes), starts_character));
        }
        state.keepSelection = response.pressed || response.clicked();
    }

    // One step of typing: what it held before is what an Escape or an Undo brings back.
    const auto note_change = [&](const std::string& was) {
        if (edit.text == was) return;
        out.changed = true;
        if (!state.editing) {
            state.editing = true;
            state.before = was;
            if (props.reportsEdits) ui.edit_begin(id, was);
        }
        if (props.reportsEdits) ui.edit_change(id, edit.text);
    };
    const auto commit = [&] {
        if (!state.editing) return;
        state.editing = false;
        if (props.reportsEdits) ui.edit_commit(id, edit.text);
        if (edit.text != state.before) out.committed = true;
        state.before = edit.text;
    };

    if (state.active) {
        const std::int32_t caret = edit.caret, anchor = edit.anchor;
        pointer_input(ui, id, textId, response, props.password, state);
        if (edit.caret != caret || edit.anchor != anchor) history.end_run();
    }

    const bool mac = ui.input_settings().mac;
    const std::uint8_t primary = mac ? mods::kSuper : mods::kCtrl;
    const std::uint8_t byWord = mac ? mods::kAlt : mods::kCtrl;
    for (const FieldInput& input : response.input) {
        state.keepSelection = false;
        const text_edit::State was = edit;
        if (input.kind != FieldInput::Kind::Key) {
            text_edit::insert(edit, input.text, options);
            history.record(was, edit, TextHistory::Kind::Typing);
            note_change(was.text);
            continue;
        }
        // A chord of the field has exactly its modifiers, with Shift or without: AltGr is Ctrl+Alt and types characters.
        const bool shift = (input.modifiers & mods::kShift) != 0;
        const std::uint8_t held = std::uint8_t(input.modifiers & ~mods::kShift);
        const bool word = held == byWord;
        const bool command = held == primary;
        const bool insertKey = !mac && input.key == UiKey::Insert;  // Ctrl+Insert, Shift+Insert, Shift+Delete
        const auto copy = [&] {
            if (!props.password && text_edit::has_selection(edit)) ui.clipboard().set(text_edit::selected_text(edit));
        };
        const auto cut = [&] {
            if (!props.password && text_edit::has_selection(edit)) ui.clipboard().set(text_edit::cut(edit));
        };
        const auto paste = [&] { text_edit::insert(edit, ui.clipboard().get(), options); };
        TextHistory::Kind kind = TextHistory::Kind::Replace;
        switch (input.key) {
            case UiKey::Backspace:
                if (mac && command) {  // to the start of the line
                    if (!text_edit::has_selection(edit)) edit.anchor = 0;
                    text_edit::backspace(edit, false);
                } else {
                    text_edit::backspace(edit, word);
                    kind = TextHistory::Kind::Deleting;
                }
                break;
            case UiKey::Delete:
                if (!mac && input.modifiers == mods::kShift && text_edit::has_selection(edit)) {
                    cut();
                } else {
                    text_edit::del(edit, word);
                    kind = TextHistory::Kind::Deleting;
                }
                break;
            case UiKey::Insert:
                if (insertKey && command && !shift) copy();
                if (insertKey && input.modifiers == mods::kShift) paste();
                break;
            case UiKey::Left:
                if (mac && command)
                    text_edit::move_home(edit, shift);
                else
                    text_edit::move_left(edit, word, shift);
                history.end_run();
                break;
            case UiKey::Right:
                if (mac && command)
                    text_edit::move_end(edit, shift);
                else
                    text_edit::move_right(edit, word, shift);
                history.end_run();
                break;
            case UiKey::Up:
            case UiKey::Home:
                text_edit::move_home(edit, shift);
                history.end_run();
                break;
            case UiKey::Down:
            case UiKey::End:
                text_edit::move_end(edit, shift);
                history.end_run();
                break;
            case UiKey::A:
                if (command) {
                    text_edit::select_all(edit);
                    history.end_run();
                }
                break;
            case UiKey::C:
                if (command) copy();
                break;
            case UiKey::X:
                if (command) cut();
                break;
            case UiKey::V:
                if (command) paste();
                break;
            case UiKey::Z:
            case UiKey::Y: {
                if (!command || (input.key == UiKey::Y && (mac || shift))) break;
                const bool redo = input.key == UiKey::Y || shift;
                if (redo ? !history.redo(edit) : !history.undo(edit)) break;
                note_change(was.text);
                // Back to where the typing began: there is no step for the host.
                if (state.editing && edit.text == state.before) {
                    state.editing = false;
                    if (props.reportsEdits) ui.edit_cancel(id);
                    out.cancelled = true;
                }
                continue;
            }
            case UiKey::Enter:
                commit();
                history.end_run();
                if ((input.modifiers & ~mods::kShift) == 0 && !input.repeat) {
                    out.submitted = true;
                    ui.note_submit(id, edit.text);
                }
                break;
            case UiKey::Escape:
                if (state.editing) {
                    state.editing = false;
                    edit.text = state.before;
                    text_edit::select_all(edit);
                    history.record(was, edit, TextHistory::Kind::Replace);
                    history.end_run();
                    if (props.reportsEdits) ui.edit_cancel(id);
                    out.changed = out.cancelled = true;
                }
                continue;
            default: break;
        }
        history.record(was, edit, kind);
        note_change(was.text);
    }

    if (response.setValue && response.setValue->is_string()) {
        const text_edit::State was = edit;
        edit.text = text_edit::sanitize(response.setValue->get_ref<const std::string&>(), true);
        if (text_edit::length(edit) > options.maxLength)  // never inside an emoji sequence
            edit.text.resize(byte_of(edit.text, text_edit::snap_to_boundary(edit.text, options.maxLength)));
        edit.caret = edit.anchor = text_edit::length(edit);
        text_edit::normalize(edit);
        history.record(was, edit, TextHistory::Kind::Replace);
        history.end_run();
        note_change(was.text);
        commit();
    }

    if (state.active && !response.focused) {
        commit();
        state.active = false;
    }

    if (clear.clicked() && !edit.text.empty()) {
        commit();
        if (props.reportsEdits) ui.edit_set(id, edit.text, "");
        const text_edit::State was = edit;
        edit.text.clear();
        edit.caret = edit.anchor = 0;
        history.record(was, edit, TextHistory::Kind::Replace);
        history.end_run();
        state.before.clear();
        out.changed = out.committed = true;
        ui.set_focus(id);
    }
    if (props.password && !response.focused) history.clear();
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
    root.secret = props.password;
    if (!props.password) root.value = edit.text;
    // Not in the middle of an edit, not even one whose first steps are forgotten: the host has not been told of it yet.
    root.input.passUndo = !history.can_undo() && !state.editing;
    root.input.passRedo = !history.can_redo();
    root.input.text = root.input.focus = root.input.click = root.input.drag = root.input.set = true;
    root.input.hover = true;
    root.input.tabs = props.takesTab;
    root.input.tabsOnly = props.takesTab && !props.takesBackTab;
    root.input.escape = props.holdsEscape || (state.editing && edit.text != state.before);  // Escape first puts it back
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
        if (props.errorFloats) {
            Overlay where;
            where.anchor = id + "/box";
            error.overlay = where;
            error.decor.skin = Skin::Popup;
            error.layout.paddingX = error.layout.paddingY = Space::X4;
            error.layout.maxWidth = 320.0f;
        }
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
         {"password", PropType::Bool, 0, 0, "", "false", "Dots; neither copied nor listed or written out."},
         {"maxLength", PropType::Integer, 0, 100000, "", "0", "The most characters; 0 is 4096."}},
        "A field of one line, called by its \"name\".", declare_text_field));
    widget::add_number_kinds(table);
}

}  // namespace fa::toolui
