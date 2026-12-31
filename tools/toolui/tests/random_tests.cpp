// Random trees from a fixed seed, sound and broken: nothing crashes and every rectangle follows the clip rules.
#include <cmath>
#include <random>
#include <string>
#include <vector>

#include "toolui_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

// std::mt19937 gives the same numbers everywhere; the distributions of the library do not.
struct Dice {
    std::mt19937 rng;
    int roll(int sides) { return int(rng() % std::uint32_t(sides)); }
    bool one_in(int n) { return roll(n) == 0; }
    template <class T, std::size_t N>
    T pick(const T (&list)[N]) {
        return list[roll(int(N))];
    }
};

Json random_value(Dice& dice) {
    switch (dice.roll(8)) {
        case 0: return -1;
        case 1: return 1e300;
        case 2: return "nonsense";
        case 3: return nullptr;
        case 4: return Json::array({1, 2});
        case 5: return Json{{"en", 4}};
        case 6: return true;
        default: return dice.roll(400);
    }
}

Json random_node(Dice& dice, int depth, int& budget) {
    static constexpr const char* kKinds[] = {"row", "column", "scroll", "overlay", "text", "spacer"};
    --budget;
    const int kindIndex = depth > 6 ? 4 + dice.roll(2) : dice.roll(6);
    const std::string kind = kKinds[kindIndex];
    Json node = {{"kind", kind}, {"id", "n" + std::to_string(dice.one_in(20) ? 0 : budget)}};
    Json props = Json::object();
    const auto maybe = [&](int oneIn, const char* name, Json value) {
        if (dice.one_in(oneIn)) props[name] = std::move(value);
    };
    static constexpr int kSpaces[] = {0, 2, 4, 6, 8, 12, 16, 24};
    static constexpr const char* kAligns[] = {"start", "center", "end", "stretch"};
    maybe(4, "width", dice.roll(300));
    maybe(4, "height", dice.roll(120));
    maybe(8, "minWidth", dice.roll(100));
    maybe(8, "minHeight", dice.roll(60));
    maybe(8, "maxWidth", dice.roll(200));
    maybe(8, "maxHeight", dice.roll(100));
    maybe(4, "grow", dice.roll(4));
    maybe(8, "shrink", dice.roll(3));
    maybe(8, "alignSelf", dice.pick(kAligns));
    maybe(12, "shown", false);
    maybe(12, "enabled", false);
    if (kind == "text") {
        std::string text;
        for (int i = dice.roll(dice.one_in(8) ? 400 : 30); i > 0; --i)
            text += dice.one_in(9) ? "\n" : dice.one_in(3) ? "word " : "a";
        props["text"] = text;
        maybe(2, "wrap", true);
        maybe(6, "elide", dice.one_in(2) ? "none" : "middle");
        maybe(6, "maxLines", dice.roll(4));
        maybe(6, "textAlign", dice.pick(kAligns));
        if (props.value("textAlign", "") == "stretch") props.erase("textAlign");
    } else if (kind != "spacer") {
        maybe(3, "gap", dice.pick(kSpaces));
        maybe(3, "padding", dice.pick(kSpaces));
        maybe(3, "align", dice.pick(kAligns));
        maybe(5, "justify", dice.one_in(2) ? "spaceBetween" : "end");
        maybe(5, "wrap", true);
        if (kind == "scroll") maybe(2, "axis", dice.one_in(2) ? "x" : "both");
        if (kind == "scroll" || kind == "overlay") maybe(3, "direction", "row");
        if (kind == "overlay") {
            static constexpr const char* kSides[] = {"below", "above", "right", "left", "center"};
            maybe(2, "side", dice.pick(kSides));
            maybe(3, "offset", dice.pick(kSpaces));
            maybe(3, "matchWidth", true);
            maybe(6, "anchor", "n" + std::to_string(dice.roll(50)));
        }
    }
    // Now and then, something wrong.
    if (dice.one_in(15)) props[dice.one_in(3) ? "nope" : "width"] = random_value(dice);
    node["props"] = std::move(props);
    if (kind != "text" && kind != "spacer") {
        Json children = Json::array();
        for (int i = dice.roll(7); i > 0 && budget > 0; --i)
            children.push_back(dice.one_in(40) ? random_value(dice) : random_node(dice, depth + 1, budget));
        node["children"] = std::move(children);
    }
    return node;
}

bool whole(float v) { return std::isfinite(v) && v == std::floor(v); }

bool inside(const Rect& a, const Rect& b) {
    return a.w <= 0 || a.h <= 0 || (a.x >= b.x && a.y >= b.y && a.x + a.w <= b.x + b.w && a.y + a.h <= b.y + b.h);
}

// Whether a node can give up all its height: a scroll area with no size of its own, or a row or column of nothing but
// such nodes.
bool gives_way(const Ui& ui, const Node& n) {
    if (n.layout.height >= 0 || n.layout.minHeight >= 0 || n.layout.shrink <= 0 || n.layout.wrap) return false;
    if (n.layout.scroll == ScrollAxis::Y || n.layout.scroll == ScrollAxis::Both) return true;
    if (n.layout.paddingY && *n.layout.paddingY != Space{}) return false;
    if (n.layout.gap && n.layout.direction == Direction::Column) return false;
    bool any = false;
    for (NodeIndex c = n.firstChild; c != kNoNode; c = ui.node(c).nextSibling) {
        const Node& child = ui.node(c);
        if (!child.shown || child.overlay) continue;
        if (!gives_way(ui, child)) return false;
        any = true;
    }
    return any;
}

// A column or row with something past its bottom edge: what could give way in it has given all of its height.
int pushed_out(const Ui& ui, const Node& parent, std::size_t& checked) {
    if (!parent.shown || parent.layout.wrap || parent.layout.scroll == ScrollAxis::Y ||
        parent.layout.scroll == ScrollAxis::Both)
        return 0;
    bool over = false;
    int giving = 0, holding = 0;
    for (NodeIndex c = parent.firstChild; c != kNoNode; c = ui.node(c).nextSibling) {
        const Node& child = ui.node(c);
        if (!child.shown || child.overlay) continue;
        over = over || child.rect.y + child.rect.h > parent.rect.y + parent.rect.h;
        if (!gives_way(ui, child)) continue;
        ++giving;
        // Across a row, only its own height can stick out.
        const bool out = parent.layout.direction == Direction::Row ? child.rect.h > parent.rect.h : child.rect.h > 0;
        if (out) ++holding;
    }
    checked += std::size_t(giving);
    if (parent.layout.direction == Direction::Row) return holding;
    return over ? holding : 0;
}

}  // namespace

TEST_CASE("toolui: random trees never crash and every rectangle follows the clip rules") {
    Dice dice{std::mt19937(20260727u)};
    Window w;
    w.ui.set_forget_after(2);
    static constexpr float kScales[] = {0.75f, 1.0f, 1.25f, 1.5f, 2.0f, 3.0f};
    std::size_t nodes = 0, errors = 0, overlays = 0, scrolled = 0, givers = 0;
    for (int round = 0; round < 400; ++round) {
        CAPTURE(round);
        w.width = dice.one_in(20) ? dice.roll(3) : 20 + dice.roll(900);
        w.height = dice.one_in(20) ? dice.roll(3) : 20 + dice.roll(700);
        w.scale = dice.pick(kScales);
        int budget = 1 + dice.roll(120);
        const Json tree = random_node(dice, 0, budget);
        // Built twice: the second time its scroll areas have been scrolled somewhere.
        w.build([&](Ui& ui) { build_from_data(ui, tree); });
        std::vector<std::string> areas;
        for (const Node& n : w.ui.nodes())
            if (n.layout.scroll != ScrollAxis::None) areas.emplace_back(n.id);
        for (const std::string& id : areas) w.ui.set_scroll(id, {float(dice.roll(200)), float(dice.roll(200))});
        w.build([&](Ui& ui) { build_from_data(ui, tree); });
        const std::span<const Node> all = w.ui.nodes();
        nodes += all.size();
        errors += w.ui.error_count();
        const Rect window(0, 0, float(w.width), float(w.height));
        int bad = 0;
        std::string first;
        const auto check = [&](bool ok, const Node& n, const char* rule) {
            if (ok) return;
            if (bad++ == 0) first = std::string(rule) + ": " + std::string(n.id) + " " + describe(n.rect);
        };
        for (std::size_t i = 0; i < all.size(); ++i) {
            const Node& n = all[i];
            check(pushed_out(w.ui, n, givers) == 0, n, "a scroll area pushes its siblings out");
            check(w.ui.find(n.id) == &n, n, "the id finds another node");
            check(whole(n.rect.x) && whole(n.rect.y) && whole(n.rect.w) && whole(n.rect.h), n, "not whole pixels");
            check(n.rect.w >= 0 && n.rect.h >= 0, n, "negative size");
            check(n.clip.w >= 0 && n.clip.h >= 0, n, "negative clip");
            if (!n.shown) continue;
            check(inside(n.clip, window), n, "clip outside the window");
            if (i == 0) continue;
            const Node& parent = w.ui.node(n.parent);
            if (n.overlay) {
                ++overlays;
                check(inside(n.rect, window), n, "overlay outside the window");
                check(n.layer > parent.layer || n.layer == 255, n, "overlay not above its parent");
            } else {
                check(n.layer == parent.layer, n, "layer");
                // What a node can be seen through is what its parent can be seen through, cut to the parent.
                check(inside(n.clip, parent.clip), n, "clip wider than the parent's");
                check(inside(n.clip, parent.rect), n, "clip outside the parent");
            }
            if (n.scroll.x > 0 || n.scroll.y > 0) {
                ++scrolled;
                check(n.scroll.x <= n.contentSize.x - n.rect.w + 0.5f || n.scroll.x == 0, n, "scrolled past the end");
                check(n.scroll.y <= n.contentSize.y - n.rect.h + 0.5f || n.scroll.y == 0, n, "scrolled past the end");
            }
        }
        for (const NodeIndex i : w.ui.paint_order()) {
            const Node& n = w.ui.node(i);
            check(n.visible(), n, "painted but not visible");
        }
        CHECK_MESSAGE(bad == 0, first << " (" << bad << " in all)");
        CHECK_NOTHROW(registry_json(w.ui).dump());
    }
    MESSAGE(nodes << " nodes, " << errors << " errors, " << overlays << " overlays, " << scrolled << " scrolled, "
                  << givers << " that give way");
    CHECK(nodes > 2000);
    CHECK(errors > 20);
    CHECK(overlays > 50);
    CHECK(scrolled > 5);
    CHECK(givers > 50);
}
