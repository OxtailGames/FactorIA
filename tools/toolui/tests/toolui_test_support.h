// What the tests of the tree, the layout and the data share: a window that is built and laid out with no GPU.
#pragma once

#include <doctest.h>

#include <functional>
#include <string>

#include "fa/toolui/data.h"
#include "fa/toolui/registry.h"
#include "fa/toolui/tree.h"

namespace toolui_test {

struct Window {
    fa::toolui::Strings strings;
    fa::toolui::Ui ui{"test", strings};
    fa::toolui::Theme theme = fa::toolui::Theme::graphite();
    int width = 800, height = 600;
    float scale = 1.0f;

    void build(const std::function<void(fa::toolui::Ui&)>& declare) {
        ui.begin({width, height, scale}, theme);
        declare(ui);
        ui.end();
    }

    // The node of "test/<id>"; the test fails when there is none.
    const fa::toolui::Node& at(const std::string& id) {
        const fa::toolui::Node* node = ui.find("test/" + id);
        REQUIRE_MESSAGE(node != nullptr, "no node " << id);
        return *node;
    }

    std::string first_error() const { return ui.errors().empty() ? std::string() : ui.errors()[0].to_string(); }
};

inline fa::toolui::Layout sized(float width, float height) {
    fa::toolui::Layout layout;
    layout.width = width;
    layout.height = height;
    return layout;
}

// A leaf of a fixed size.
inline fa::toolui::NodeDesc box(float width = fa::toolui::kAuto, float height = fa::toolui::kAuto) {
    fa::toolui::NodeDesc desc;
    desc.layout = sized(width, height);
    return desc;
}

inline bool same_rect(const fa::Rect& a, float x, float y, float w, float h) {
    return a.x == x && a.y == y && a.w == w && a.h == h;
}

inline std::string describe(const fa::Rect& r) {
    return std::to_string(int(r.x)) + "," + std::to_string(int(r.y)) + " " + std::to_string(int(r.w)) + "x" +
           std::to_string(int(r.h));
}

}  // namespace toolui_test

#define CHECK_RECT(rect, x, y, w, h)                                                                                   \
    CHECK_MESSAGE(toolui_test::same_rect((rect), (x), (y), (w), (h)), "got " << toolui_test::describe(rect))
