// Random windows and random events from a fixed seed: nothing crashes, the keyboard is on one node at most, the pointer
// never reaches past a dialog and the rectangles keep the clip rules.
#include <limits>
#include <random>
#include <string>
#include <vector>

#include "input_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

struct Dice {
    std::mt19937 rng;
    int roll(int sides) { return int(rng() % std::uint32_t(sides)); }
    bool one_in(int n) { return roll(n) == 0; }
};

struct Spec {
    std::string key;
    NodeDesc desc;
    bool present = true;
    std::vector<Spec> children;
};

Spec random_spec(Dice& dice, int depth, int& budget) {
    Spec spec;
    spec.key = "n" + std::to_string(--budget);
    NodeDesc& d = spec.desc;
    d.kind = "fuzz";
    d.role = dice.one_in(2) ? Role::Button : Role::None;
    if (dice.one_in(2)) d.layout.width = float(dice.roll(200));
    if (dice.one_in(2)) d.layout.height = float(dice.roll(60));
    d.layout.direction = dice.one_in(3) ? Direction::Row : Direction::Column;
    if (dice.one_in(8)) d.layout.scroll = dice.one_in(2) ? ScrollAxis::Y : ScrollAxis::Both;
    if (dice.one_in(12)) d.shown = false;
    d.enabled = !dice.one_in(10);
    d.selected = dice.one_in(10);
    Interaction& in = d.input;
    in.click = dice.one_in(3);
    in.drag = dice.one_in(6);
    in.focus = dice.one_in(3);
    in.text = dice.one_in(8);
    in.arrows = dice.one_in(10);
    in.tabs = dice.one_in(20);
    in.set = dice.one_in(8);
    in.context = dice.one_in(8);
    in.live = dice.one_in(30);
    in.foreign = dice.one_in(20);
    in.hover = dice.one_in(10);
    in.wheel = dice.one_in(12);
    in.motion = dice.one_in(12);
    in.passThrough = dice.one_in(20);
    in.shortcutScope = dice.one_in(10);
    in.keepsKeyboard = dice.one_in(10);
    if (dice.one_in(10)) in.group = FocusGroup(1 + dice.roll(3));
    // One draw of the dice per statement: the order in which arguments are evaluated is the compiler's.
    if (dice.one_in(10)) {
        const UiKey k = dice.one_in(2) ? UiKey::A : UiKey::Delete;
        const bool mod = dice.one_in(2);
        in.shortcut = Shortcut{k, mod, 0};
    }
    if (dice.one_in(9)) {
        d.overlay = Overlay{};
        d.overlay->side = Side(dice.roll(5));
        if (dice.one_in(3)) {
            const float x = float(dice.roll(800));
            const float y = float(dice.roll(600));
            d.overlay->rect = Rect(x, y, 0, 0);
        }
        in.modal = dice.one_in(4);
        in.dismiss = Dismiss(dice.roll(4));
    }
    if (depth < 4)
        for (int i = dice.roll(6); i > 0 && budget > 0; --i)
            spec.children.push_back(random_spec(dice, depth + 1, budget));
    return spec;
}

void declare(Ui& ui, const Spec& spec) {
    if (!spec.present) return;
    ui.open(spec.key, spec.desc);
    for (const Spec& child : spec.children) declare(ui, child);
    ui.close();
}

// Things come, go, are turned off.
void mutate(Dice& dice, Spec& spec) {
    if (dice.one_in(25)) spec.present = !spec.present;
    if (dice.one_in(40)) spec.desc.enabled = !spec.desc.enabled;
    if (dice.one_in(60)) spec.desc.shown = !spec.desc.shown;
    for (Spec& child : spec.children) mutate(dice, child);
}

std::string random_id(Dice& dice, const Ui& ui) {
    if (ui.nodes().empty() || dice.one_in(10)) return "test/nothing";
    return std::string(ui.nodes()[std::size_t(dice.roll(int(ui.nodes().size())))].id);
}

float random_coordinate(Dice& dice, int size) {
    if (dice.one_in(200)) return std::numeric_limits<float>::quiet_NaN();
    if (dice.one_in(200)) return 1.0e30f;
    return float(dice.roll(size + 40) - 20);
}

InputEvent random_event(Dice& dice, double time) {
    static constexpr UiKey kKeys[] = {UiKey::Tab,    UiKey::Escape, UiKey::Enter, UiKey::Space, UiKey::Left,
                                      UiKey::Right,  UiKey::Up,     UiKey::Down,  UiKey::Home,  UiKey::End,
                                      UiKey::Delete, UiKey::Menu,   UiKey::F10,   UiKey::A};
    static const char* const kTexts[] = {"", "a", "日本語", "\xff\xfe", "two words"};
    const float x = random_coordinate(dice, 800);
    const float y = random_coordinate(dice, 600);
    const PointerButton button = PointerButton(dice.one_in(6) ? dice.roll(3) : 0);
    const std::uint8_t held = std::uint8_t(dice.one_in(4) ? dice.roll(16) : 0);
    InputEvent e;
    switch (dice.roll(16)) {
        case 0:
        case 1:
        case 2: e = InputEvent::move(x, y, time); break;
        case 3:
        case 4: e = InputEvent::down(x, y, time, button, held); break;
        case 5:
        case 6: e = InputEvent::up(x, y, time, button, held); break;
        case 7: {
            const float dx = float(dice.roll(9) - 4);
            const float dy = float(dice.roll(9) - 4);
            const bool precise = dice.one_in(2);
            e = InputEvent::wheel(x, y, dx, dy, precise, time);
            break;
        }
        case 8:
        case 9: {
            const UiKey k = kKeys[dice.roll(int(std::size(kKeys)))];
            const bool repeat = dice.one_in(8);
            e = InputEvent::key_down(k, held, time, repeat);
            break;
        }
        case 10: e = InputEvent::key_up(kKeys[dice.roll(int(std::size(kKeys)))], held, time); break;
        case 11: e = InputEvent::typed(kTexts[dice.roll(int(std::size(kTexts)))], time); break;
        case 12: {
            const char* const text = kTexts[dice.roll(int(std::size(kTexts)))];
            const int caret = dice.roll(9) - 2;
            const int selection = dice.roll(9) - 2;
            e = InputEvent::composition(text, caret, selection, time);
            break;
        }
        case 13: e = InputEvent::commit(kTexts[dice.roll(int(std::size(kTexts)))], time); break;
        case 14: {
            const bool focus = dice.one_in(3);
            e = focus ? InputEvent::window_focus(dice.one_in(2), time) : InputEvent::leave(time);
            break;
        }
        default:
            e = InputEvent::move(x, y, time);
            e.type = dice.one_in(2) ? EventType::SetValue : EventType::PointerCancel;
            e.value = dice.roll(100);
            break;
    }
    e.touch = dice.one_in(12);
    return e;
}

bool inside(const Rect& a, const Rect& b) {
    return a.w <= 0 || a.h <= 0 || (a.x >= b.x && a.y >= b.y && a.x + a.w <= b.x + b.w && a.y + a.h <= b.y + b.h);
}

bool below(const Ui& ui, NodeIndex node, NodeIndex ancestor) {
    for (NodeIndex i = node; i != kNoNode; i = ui.node(i).parent)
        if (i == ancestor) return true;
    return false;
}

struct Seen {
    std::size_t focused = 0, targets = 0, modals = 0;
};

// What must hold after any build.
void check_window(Window& w, Dice& dice, Seen& seen) {
    const Ui& ui = w.ui;
    const std::span<const Node> all = ui.nodes();
    int focused = 0, hot = 0, pressed = 0;
    NodeIndex modal = kNoNode;
    for (std::size_t i = 0; i < all.size(); ++i) {
        const Node& n = all[i];
        focused += n.focused;
        hot += n.hot;
        pressed += n.pressed;
        if (n.input.modal && n.shown && n.order != kNotPainted && (modal == kNoNode || n.order > ui.node(modal).order))
            modal = NodeIndex(i);
        CHECK((n.rect.w >= 0 && n.rect.h >= 0 && n.clip.w >= 0 && n.clip.h >= 0));
        if (n.visible()) {
            CHECK(inside(n.clip, Rect(0, 0, float(w.width), float(w.height))));
            if (i > 0 && !n.overlay) CHECK(inside(n.clip, ui.node(n.parent).clip));
        }
    }
    CHECK(focused == (ui.focus().empty() ? 0 : 1));
    CHECK(hot <= 1);
    CHECK(pressed <= 1);
    if (!ui.focus().empty()) {
        ++seen.focused;
        const Node* n = ui.find(ui.focus());
        REQUIRE(n);
        CHECK(n->shown);
    }
    seen.modals += modal != kNoNode;
    for (int probe = 0; probe < 32; ++probe) {
        const float x = float(dice.roll(800)), y = float(dice.roll(600));
        const NodeIndex target = ui.target_at(x, y);
        if (target == kNoNode) continue;
        ++seen.targets;
        const NodeIndex hit = ui.node_at(x, y);
        REQUIRE(hit != kNoNode);
        CHECK(below(ui, hit, target));
        if (modal != kNoNode) {
            const bool above = ui.node(hit).layer > 0 && ui.node(hit).order > ui.node(modal).order;
            CHECK((below(ui, hit, modal) || above));
        }
    }
}

}  // namespace

TEST_CASE("toolui: random windows and random events keep one focus and never reach past a dialog") {
    Dice dice{std::mt19937(20261225u)};
    Seen seen;
    for (int round = 0; round < 120; ++round) {
        CAPTURE(round);
        Window w;
        InputSettings settings;
        settings.mac = dice.one_in(2);
        settings.reduceMotion = dice.one_in(4);
        w.ui.set_input_settings(settings);
        int budget = 5 + dice.roll(60);
        std::vector<Spec> specs;
        while (budget > 0) specs.push_back(random_spec(dice, 0, budget));
        const auto build = [&](Ui& ui) {
            for (const Spec& s : specs) declare(ui, s);
        };
        double time = 0.0;
        w.build(build);
        for (int step = 0; step < 150; ++step) {
            CAPTURE(step);
            time += dice.roll(40) * 0.02;
            switch (dice.roll(24)) {
                case 0: (void)registry_press(w.ui, random_id(dice, w.ui)); break;
                case 1: (void)registry_type(w.ui, random_id(dice, w.ui), "x"); break;
                case 2: (void)registry_set(w.ui, random_id(dice, w.ui), 1); break;
                case 3: (void)registry_scroll_to(w.ui, random_id(dice, w.ui)); break;
                case 4: w.ui.set_focus(random_id(dice, w.ui)); break;
                case 5: w.ui.edit_begin(random_id(dice, w.ui), 1); break;
                case 6: {
                    const std::string id = random_id(dice, w.ui);
                    w.ui.edit_change(id, dice.roll(5));
                    break;
                }
                case 7: w.ui.edit_commit(random_id(dice, w.ui), 2); break;
                default: w.ui.feed(random_event(dice, time)); break;
            }
            if (dice.one_in(4)) {
                if (dice.one_in(6))
                    for (Spec& s : specs) mutate(dice, s);
                w.build(build);
                check_window(w, dice, seen);
                (void)w.ui.next_frame(time, DrawSize{w.width, w.height});
                (void)w.ui.take_edits();
                (void)w.ui.take_events();
                (void)registry_json(w.ui).dump(-1, ' ', false, Json::error_handler_t::replace);
            }
        }
    }
    MESSAGE(seen.focused << " builds with a focus, " << seen.modals << " with a dialog, " << seen.targets
                         << " targets");
    CHECK(seen.focused > 500);
    CHECK(seen.modals > 200);
    CHECK(seen.targets > 2000);
}
