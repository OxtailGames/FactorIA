// Dialogs (fa/toolui/widgets/menus.h): the panel that waits for an answer, and the order they come in.
#include <algorithm>
#include <utility>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "widgets/overlay.h"

namespace fa::toolui {

namespace {

// The main button, the way out and the rest, in the order the platform reads them.
std::vector<const DialogButton*> ordered(const std::vector<DialogButton>& buttons, bool mac) {
    std::vector<const DialogButton*> out;
    const auto rank = [&](const DialogButton& b) {
        if (b.primary) return mac ? 2 : 0;
        if (b.cancel) return mac ? 1 : 2;
        return mac ? 0 : 1;
    };
    for (int r = 0; r < 3; ++r)
        for (const DialogButton& b : buttons)
            if (rank(b) == r) out.push_back(&b);
    return out;
}

const DialogButton* primary_of(const DialogProps& props) {
    for (const DialogButton& b : props.buttons)
        if (b.primary) return &b;
    return nullptr;
}

const DialogButton* cancel_of(const DialogProps& props) {
    for (const DialogButton& b : props.buttons)
        if (b.cancel) return &b;
    return nullptr;
}

// It can be pressed and destroys nothing.
bool safe(const DialogButton& b) { return !b.danger && b.enabled; }

}  // namespace

DialogResult dialog_begin(Ui& ui, std::string_view key, const DialogProps& props) {
    DialogResult out;
    const std::string id = ui.child_id(key);
    const Response before = ui.response(id);
    if (const DialogButton* cancel = cancel_of(props); cancel && before.dismissed && cancel->enabled)
        out.chosen = cancel->key;

    Overlay where;
    where.anchor = ui.window();
    where.side = Side::Center;
    NodeDesc panel = widget::popup_desc("dialog", Role::Dialog, props.title, where);
    panel.input.dismiss = cancel_of(props) ? Dismiss::Escape : Dismiss::None;
    panel.layout = props.layout;
    if (panel.layout.width < 0.0f) panel.layout.width = ui.theme().size(Size::Field) * 2.0f;
    panel.layout.direction = Direction::Column;
    panel.layout.paddingX = Space::X8;  // each part adds its own X8: the scroll area has it for its bar
    panel.layout.paddingY = Space::X16;
    panel.layout.gap = Space::X12;
    panel.decor.skin = Skin::Dialog;
    // Every button destroys something: the keyboard can start on the panel instead.
    panel.input.focus = !props.buttons.empty() && std::none_of(props.buttons.begin(), props.buttons.end(), safe);
    out.node = ui.open(key, panel);

    Layout inset;
    inset.paddingX = Space::X8;
    inset.shrink = 0.0f;
    if (!props.title.empty()) {
        TextLook look;
        look.font = FontStep::Title;
        look.wrap = true;
        ui.column("head", inset);
        ui.text("title", props.title, look);
        ui.close();
    }
    // The keyboard can only scroll what it can be on, so the body takes it when it did not all fit.
    const std::string body = id + "/body";
    ScrollAreaProps area;
    area.focusable = ui.last_rect(body + "/content").h > ui.last_rect(body).h + 0.5f;
    scroll_area_begin(ui, "body", area);
    Layout content;
    content.gap = Space::X8;
    ui.column("content", content);
    if (!props.message.empty()) {
        TextLook look;
        look.wrap = true;
        ui.text("message", props.message, look);
    }
    return out;
}

void dialog_end(Ui& ui, const DialogProps& props, DialogResult& result) {
    ui.close();  // content
    ui.close();  // body
    const bool mac = ui.input_settings().mac;
    const DialogButton* primary = primary_of(props);
    const bool enter = primary && !primary->danger && primary->enabled;
    if (result.submit && enter) result.chosen = primary->key;

    // Where the keyboard starts: the first field of what the dialog holds; without one, the main button, or the way
    // out of one that destroys something. Never a button that destroys while there is another place.
    NodeIndex field = kNoNode;
    bool before = false;  // a button or a link is declared before the field
    const std::span<const Node> nodes = ui.nodes();
    const std::size_t from = result.node == kNoNode ? nodes.size() : std::size_t(result.node) + 1;  // a full tree
    for (std::size_t i = from; i < nodes.size() && field == kNoNode; ++i) {
        const Node& n = nodes[i];
        if (n.kind == "scrollArea" || !n.shown || !n.enabled || !(n.input.focus || n.input.text)) continue;
        if (n.role == Role::Button || n.role == Role::Link)
            before = true;
        else
            field = NodeIndex(i);
    }
    if (field != kNoNode) {
        result.start = nodes[field].id;
        if (before || std::none_of(props.buttons.begin(), props.buttons.end(), safe))
            ui.set_initial_focus(result.start);
    }

    Layout bar;
    bar.direction = Direction::Row;
    bar.gap = Space::X8;
    bar.justify = Justify::End;
    bar.paddingX = Space::X8;
    bar.shrink = 0.0f;
    bar.wrap = true;  // buttons keep their text: what does not fit beside the others goes to the next row
    ui.row("buttons", bar);
    const std::vector<const DialogButton*> order = ordered(props.buttons, mac);
    const DialogButton* start = enter ? primary : cancel_of(props);
    if (!start || !safe(*start)) {
        const auto other = std::find_if(order.begin(), order.end(), [](const DialogButton* b) { return safe(*b); });
        start = other == order.end() ? nullptr : *other;
    }
    if (field == kNoNode) {
        result.start = start ? ui.child_id(start->key)
                             : (result.node == kNoNode ? std::string() : std::string(ui.node(result.node).id));
        ui.set_initial_focus(result.start);
    }
    for (const DialogButton* b : order) {
        ButtonProps one;
        one.name = b->name;
        one.style = b->danger ? ButtonStyle::Danger : ButtonStyle::Plain;
        if (b == primary && enter) {
            one.style = ButtonStyle::Primary;  // the one Enter presses, and no other
            one.shortcut = Shortcut{UiKey::Enter};
        }
        one.enabled = b->enabled;
        one.reason = b->reason;
        one.tooltip = b->tooltip;
        if (button(ui, b->key, one).clicked) result.chosen = b->key;
    }
    ui.close();  // buttons
    ui.close();  // the panel
}

// ---- The queue ----------------------------------------------------------------------------------------------------------

bool Dialogs::has(std::string_view id) const {
    const auto same = [&](const Request& r) { return r.id == id; };
    return std::any_of(stack_.begin(), stack_.end(), [&](const auto& s) { return !s->closed && same(s->request); }) ||
           std::any_of(queue_.begin(), queue_.end(), same) || std::any_of(children_.begin(), children_.end(), same);
}

bool Dialogs::push(Request request) {
    if (has(request.id)) return false;
    if (inBody_) {
        children_.push_back(std::move(request));
    } else if (answering_ && !stack_.empty()) {
        // What the answer of a child asks goes over what the child was on, the first asked on top.
        children_.insert(children_.begin(), std::move(request));
    } else if (answering_) {
        next_ = std::min(next_, queue_.size());
        queue_.insert(queue_.begin() + std::ptrdiff_t(next_++), std::move(request));
    } else {
        queue_.push_back(std::move(request));
    }
    return true;
}

void Dialogs::message(std::string id, Text title, Text message, std::function<void()> done) {
    Request r;
    r.id = std::move(id);
    r.props.title = std::move(title);
    r.props.message = std::move(message);
    r.props.buttons = {{"ok", "toolui.ok"_k, true, true, false, true, {}}};
    r.answer = [done = std::move(done)](const std::string&, const std::string&) {
        if (done) done();
    };
    push(std::move(r));
}

void Dialogs::confirm(std::string id, Text title, Text message, Text action, std::function<void(bool yes)> answer,
                      bool danger) {
    Request r;
    r.id = std::move(id);
    r.props.title = std::move(title);
    r.props.message = std::move(message);
    r.props.buttons = {{"cancel", "toolui.cancel"_k, false, true, false, true, {}},
                       {"ok", std::move(action), true, false, danger, true, {}}};
    r.answer = [answer = std::move(answer)](const std::string& button, const std::string&) {
        if (answer) answer(button == "ok");
    };
    push(std::move(r));
}

void Dialogs::prompt(std::string id, Text title, Text name, std::string value,
                     std::function<void(std::optional<std::string> typed)> answer) {
    Request r;
    r.id = std::move(id);
    r.props.title = std::move(title);
    r.props.buttons = {{"cancel", "toolui.cancel"_k, false, true, false, true, {}},
                       {"ok", "toolui.ok"_k, true, false, false, true, {}}};
    r.typed = std::move(value);
    r.typedName = std::move(name);
    r.answer = [answer = std::move(answer)](const std::string& button, const std::string& typed) {
        if (answer) answer(button == "ok" ? std::optional<std::string>(typed) : std::nullopt);
    };
    push(std::move(r));
}

void Dialogs::close(std::string_view id) {
    bool above = false;
    for (const auto& shown : stack_) {
        above = above || shown->request.id == id;
        if (above) shown->closed = true;
    }
    std::erase_if(queue_, [&](const Request& r) { return r.id == id; });
    std::erase_if(children_, [&](const Request& r) { return r.id == id; });
}

void Dialogs::declare(Ui& ui, std::string_view key) {
    std::erase_if(stack_, [](const auto& s) { return s->closed; });
    if (stack_.empty() && !queue_.empty()) {
        stack_.push_back(std::make_shared<Shown>(Shown{std::move(queue_.front())}));
        queue_.erase(queue_.begin());
    }
    if (stack_.empty()) return;

    std::shared_ptr<Shown> answered;
    std::string chosen, again;
    ui.keyed(key);
    const std::vector<std::shared_ptr<Shown>> open = stack_;  // a body or an answer may close() one of them
    for (const auto& shown : open) {
        Request& request = shown->request;
        DialogResult result = dialog_begin(ui, request.id, request.props);
        inBody_ = true;
        if (request.typed) {
            TextFieldProps field;
            field.name = request.typedName;
            field.value = *request.typed;
            const TextFieldResult typed = text_field(ui, "value", field);
            request.typed = typed.value;
            result.submit = typed.submitted;
        }
        if (request.body) request.body(ui, result);
        inBody_ = false;
        dialog_end(ui, request.props, result);
        // Asked again by its own answer: its nodes are the ones that had the keyboard, so put it where it starts.
        if (std::exchange(shown->again, false)) ui.set_focus(result.start);
        if (!result.chosen.empty() && !shown->closed) {
            answered = shown;
            chosen = result.chosen;
        }
    }
    ui.close();

    const auto stack_up = [&] {
        for (Request& child : children_) {
            const bool asked = child.id == again;  // before the move takes the id
            stack_.push_back(std::make_shared<Shown>(Shown{std::move(child), false, asked}));
        }
        if (!children_.empty()) ui.invalidate();
        children_.clear();
    };
    stack_up();
    if (answered) {
        close(answered->request.id);
        std::erase_if(stack_, [](const auto& s) { return s->closed; });
        answering_ = true;
        next_ = 0;
        if (answered->request.answer) answered->request.answer(chosen, answered->request.typed.value_or(std::string()));
        answering_ = false;
        again = answered->request.id;
        stack_up();
        if (stack_.empty() && !queue_.empty() && queue_.front().id == again) {
            stack_.push_back(std::make_shared<Shown>(Shown{std::move(queue_.front()), false, true}));
            queue_.erase(queue_.begin());
        }
        ui.invalidate();
    }
}

}  // namespace fa::toolui
