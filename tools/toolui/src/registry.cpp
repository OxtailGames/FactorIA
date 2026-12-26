#include "fa/toolui/registry.h"

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "clip.h"
#include "fa/core/strings.h"

namespace fa::toolui {

namespace {

// Numbers with at most four decimals, so the last digits do not depend on the machine.
Json rounded(const Json& value) {
    if (value.is_number_float()) {
        const double v = std::round(value.get<double>() * 1e4) / 1e4;
        return Json(v == 0.0 ? 0.0 : v);
    }
    if (!value.is_structured()) return value;
    Json out = value;
    for (Json& item : out) item = rounded(item);
    return out;
}

Error cannot(const Ui& ui, std::string_view id, const std::string& why, std::string hint) {
    return Error{"window '" + ui.window() + "', widget '" + clipped(std::string(id), 256) + "': " + why,
                 std::move(hint)};
}

Result<const Node*> usable(const Ui& ui, std::string_view id) {
    if (ui.building()) return cannot(ui, id, "the window is being built", "Act on it between two builds.");
    const Node* node = ui.find(id);
    if (!node) {
        std::vector<std::string> ids;
        for (const Node& n : ui.nodes())
            if (n.role != Role::None) ids.emplace_back(n.id);
        return cannot(ui, id, "there is no such widget",
                      did_you_mean(clipped(std::string(id), 256), ids) + " The registry lists what is there.");
    }
    if (!node->shown) return cannot(ui, id, "it is hidden", "Open the panel or section that holds it first.");
    return node;
}

// Nothing behind an open dialog or menu is used, or even scrolled.
Result<void> in_front(const Ui& ui, const Node& node) {
    const NodeIndex over = ui.blocking_modal(NodeIndex(&node - ui.nodes().data()));
    if (over == kNoNode) return {};
    const Role role = ui.node(over).role;
    const std::string what = role == Role::Dialog ? "the dialog " : role == Role::Menu ? "the menu " : "";
    return cannot(ui, node.id, what + "'" + std::string(ui.node(over).id) + "' is open",
                  role == Role::Dialog ? "Answer it or close it first: only what is in it can be used."
                                       : "Choose from it or close it first (Escape, or a press outside it).");
}

// A point of the node where the pointer would act on it and on nothing else.
Result<Vec2> reach(const Ui& ui, const Node& node, bool throughParts = false) {
    const NodeIndex index = NodeIndex(&node - ui.nodes().data());
    if (const Result<void> front = in_front(ui, node); !front) return front.error();
    if (!node.enabled)
        return cannot(ui, node.id, "it is off" + (node.reason.empty() ? std::string() : ": " + node.reason),
                      "Do first what turns it on.");
    if (!node.visible()) return cannot(ui, node.id, "it cannot be seen", "Scroll to it first.");
    const Rect& r = node.rect;
    const Rect& c = node.clip;
    const float x0 = std::max(r.x, c.x), y0 = std::max(r.y, c.y);
    const float w = std::min(r.x + r.w, c.x + c.w) - x0, h = std::min(r.y + r.h, c.y + c.h) - y0;
    // The middle first, then towards the corners and the sides: a tab is pressed beside its close button.
    static constexpr float kAt[][2] = {{0.5f, 0.5f}, {0.1f, 0.5f}, {0.9f, 0.5f}, {0.5f, 0.1f}, {0.5f, 0.9f},
                                       {0.1f, 0.1f}, {0.9f, 0.1f}, {0.1f, 0.9f}, {0.9f, 0.9f}};
    for (const auto& at : kAt) {
        const Vec2 p{std::floor(x0 + w * at[0]), std::floor(y0 + h * at[1])};
        NodeIndex target = ui.target_at(p.x, p.y);
        if (throughParts)  // a value given on a part that takes none goes to the widget it is in
            while (target != kNoNode && target != index && !ui.node(target).input.set && !ui.node(target).overlay)
                target = ui.node(target).parent;
        if (target != index) continue;
        for (const NodeIndex open : ui.closed_by_press(ui.node_at(p.x, p.y)))
            if (ui.node(open).input.dismiss == Dismiss::Swallow)
                return cannot(ui, node.id,
                              "a press there only closes '" + std::string(ui.node(open).id) + "', which is open",
                              "Close it first (Escape, or a press outside it).");
        return p;
    }
    const NodeIndex above = ui.node_at(std::floor(x0 + w * 0.5f), std::floor(y0 + h * 0.5f));
    return cannot(ui, node.id,
                  above == kNoNode ? std::string("nothing of it takes the pointer")
                                   : "it is covered by '" + std::string(ui.node(above).id) + "'",
                  "Close what is over it (a dialog, a menu) or scroll it into view.");
}

}  // namespace

Result<InputResult> registry_press(Ui& ui, std::string_view id, PointerButton button, int times) {
    const Result<const Node*> found = usable(ui, id);
    if (!found) return found.error();
    const Node& node = *found.value();
    const bool menu = button == PointerButton::Secondary;
    if (node.enabled && !(menu ? node.input.context : node.input.click || node.input.focus || node.input.text))
        return cannot(ui, id, menu ? "it has no context menu" : "pressing it does nothing",
                      "The \"actions\" of the registry say what can be done to it.");
    const Result<Vec2> at = reach(ui, node);
    if (!at) return at.error();
    if (ui.pointer_down())
        return cannot(ui, id, "a button of the pointer is held down", "Let it go first (a drag is in progress).");
    const Vec2 p = at.value();
    ui.end_gesture();
    ui.feed(InputEvent::move(p.x, p.y, ui.now()));
    InputResult out;
    for (int i = 0; i < std::clamp(times, 1, 3); ++i) {
        ui.feed(InputEvent::down(p.x, p.y, ui.now(), button));
        out = ui.feed(InputEvent::up(p.x, p.y, ui.now(), button));
    }
    return out;
}

Result<InputResult> registry_type(Ui& ui, std::string_view id, std::string_view text) {
    const Result<const Node*> found = usable(ui, id);
    if (!found) return found.error();
    const Node& node = *found.value();
    if (node.enabled && !node.input.text) return cannot(ui, id, "it takes no text", "Type into a text field.");
    if (text.size() > kMaxTextBytes) return cannot(ui, id, "the text is too long", "Type it a part at a time.");
    const std::string wanted(node.id);
    if (!node.enabled || ui.focus() != wanted) {
        const Result<InputResult> pressed = registry_press(ui, wanted);
        if (!pressed) return pressed.error();
        if (ui.focus() != wanted)
            return cannot(ui, wanted, "it did not take the keyboard", "A dialog or a drag may be holding it.");
    } else if (const Result<Vec2> at = reach(ui, node); !at) {
        return at.error();
    }
    const InputResult out = ui.feed(InputEvent::typed(std::string(text), ui.now()));
    if (!out.used && !text.empty())
        return cannot(ui, wanted, "the text did not reach it", "Build the window again and repeat.");
    return out;
}

Result<InputResult> registry_set(Ui& ui, std::string_view id, const Json& value) {
    const Result<const Node*> found = usable(ui, id);
    if (!found) return found.error();
    const Node& node = *found.value();
    if (node.enabled && !node.input.set)
        return cannot(ui, id, "it takes no value",
                      "The \"actions\" of the registry say what can be done to it: \"set\" is one of them.");
    const Result<Vec2> at = reach(ui, node, true);
    if (!at) return at.error();
    InputEvent event = InputEvent::move(at.value().x, at.value().y, ui.now());
    event.type = EventType::SetValue;
    event.value = value;
    return ui.feed(event);
}

Result<void> registry_scroll_to(Ui& ui, std::string_view id) {
    // A row of a list is not declared until the list shows it: the list is asked to.
    std::string key;
    if (const std::string view = ui.virtual_view(id, &key); !view.empty() && !ui.building() && !ui.find(id)) {
        if (const Node* list = ui.find(view))
            if (const Result<void> front = in_front(ui, *list); !front) return front.error();
        if (const std::optional<NoRow> none = ui.check_row(id))
            return cannot(ui, id, none->why,
                          none->suggestion + (none->suggestion.empty() ? "" : " ") +
                              "The keys are the model's of the view '" + view + "'.");
        ui.reveal(view, std::move(key));
        return {};
    }
    const Result<const Node*> found = usable(ui, id);
    if (!found) return found.error();
    const Node& node = *found.value();
    if (const Result<void> front = in_front(ui, node); !front) return front.error();
    NodeIndex clips = kNoNode;
    ui.scroll_into_view(node.id, &clips);
    if (clips == kNoNode) return {};
    if (&ui.node(clips) == &node)
        return cannot(ui, id, "it has no size", "Make the window bigger, or the containers around it.");
    const std::string by(ui.node(clips).id);
    return cannot(ui, id, "no scrolling shows it: '" + by + "' cuts it off",
                  "Make the window bigger, or that container scroll.");
}

Json registry_node(const Node& node) {
    Json out = Json::object();
    out["id"] = std::string(node.id);
    out["role"] = std::string(node_role_name(node.role));
    out["name"] = node.name;
    if (node.secret)
        out["secret"] = true;
    else if (!node.value.is_null())
        out["value"] = rounded(node.value);
    out["rect"] = {int(node.rect.x), int(node.rect.y), int(node.rect.w), int(node.rect.h)};
    out["enabled"] = node.enabled;
    if (!node.tooltip.empty()) out["tooltip"] = node.tooltip;
    if (!node.enabled) out["reason"] = node.reason;
    out["shown"] = node.visible();
    out["focused"] = node.focused;
    if (node.enabled && node.shown) {
        Json actions = Json::array();
        if (node.input.click) actions.push_back("press");
        if (node.input.context) actions.push_back("menu");
        if (node.input.text) actions.push_back("type");
        if (node.input.set) actions.push_back("set");
        if (!actions.empty()) out["actions"] = std::move(actions);
    }
    return out;
}

Json registry_json(const Ui& ui) {
    Json out = Json::array();
    for (const Node& node : ui.nodes())
        if (node.role != Role::None) out.push_back(registry_node(node));
    return out;
}

Json registry_dialog(const Ui& ui) {
    const Node* top = nullptr;
    for (const Node& node : ui.nodes())
        if (node.role == Role::Dialog && node.input.modal && node.shown && node.order != kNotPainted &&
            (!top || node.order > top->order))
            top = &node;
    if (!top) return Json(nullptr);
    Json buttons = Json::array();
    const std::string bar = std::string(top->id) + "/buttons/";
    for (const Node& node : ui.nodes())
        if (node.role == Role::Button && node.id.starts_with(bar)) {
            Json button = Json::object();
            button["id"] = std::string(node.id);
            button["name"] = node.name;
            button["enabled"] = node.enabled;
            buttons.push_back(std::move(button));
        }
    Json out = Json::object();
    out["id"] = std::string(top->id);
    out["name"] = top->name;
    out["buttons"] = std::move(buttons);
    return out;
}

Json registry_find(const Ui& ui, std::string_view id) {
    const Node* node = ui.find(id);
    return node ? registry_node(*node) : Json(nullptr);
}

Json registry_find(const Ui& ui, std::string_view role, std::string_view name) {
    Json out = Json::array();
    if (const std::optional<Role> wanted = node_role_from_name(role))
        for (const Node* node : ui.find(*wanted, name)) out.push_back(registry_node(*node));
    return out;
}

}  // namespace fa::toolui
