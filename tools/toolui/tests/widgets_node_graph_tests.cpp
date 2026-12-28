// The node graph: what a drag from a socket does, what is refused and why, the keyboard, the groups, the widgets of the
// nodes, a graph that changes in the middle of a drag, and the automatic layout.
#include <cmath>
#include <map>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/node_graph.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using toolui_test::Stage;

namespace {

GraphNode node(const std::string& key, double x, double y, std::vector<GraphSocket> in, std::vector<GraphSocket> out) {
    GraphNode n;
    n.key = key;
    n.title = key;
    n.at = {x, y};
    n.width = 120;
    n.inputs = std::move(in);
    n.outputs = std::move(out);
    return n;
}

// a.value (number) -> b.x, and a text node c.
VectorGraphModel three() {
    VectorGraphModel g;
    g.nodes.push_back(node("a", 20, 20, {}, {{"value", "Value", "number"}}));
    g.nodes.push_back(node("b", 220, 20, {{"x", "X", "number"}, {"y", "Y", "number"}}, {{"sum", "Sum", "number"}}));
    g.nodes.push_back(node("c", 20, 160, {}, {{"text", "Text", "text"}}));
    g.links.push_back({"a", "value", "b", "x"});
    return g;
}

// A graph of 600 by 400, with what it reported.
struct Board {
    VectorGraphModel model;
    CanvasView view;
    Selection selection;
    GraphViewProps props;
    GraphViewResult last;
    std::vector<GraphLink> linked, unlinked;
    std::vector<GraphCreate> created;
    std::vector<GraphMove> moves;
    std::vector<std::string> refused, removed, activated, picked;
    std::unique_ptr<Stage> stage;

    explicit Board(VectorGraphModel m) : model(std::move(m)) {
        props.name = literal_text("Graph");
        props.model = &model;
        props.view = &view;
        props.selection = &selection;
        props.minimap = false;
        props.layout.width = 600;
        props.layout.height = 400;
    }
    Stage& start() {
        stage = std::make_unique<Stage>([this](Ui& ui) {
            last = node_graph(ui, "graph", props);
            if (last.linked) linked.push_back(*last.linked);
            unlinked.insert(unlinked.end(), last.unlinked.begin(), last.unlinked.end());
            if (last.create) created.push_back(*last.create);
            if (last.move) moves.push_back(*last.move);
            if (!last.refused.empty()) refused.push_back(last.refused);
            if (!last.removeNodes.empty()) removed = last.removeNodes;
            if (last.activated) activated.push_back(*last.activated);
            if (last.picked) picked.push_back(*last.picked);
        });
        stage->frame();
        stage->frame();
        return *stage;
    }
    Vec2 px(CanvasPoint p) {
        const Rect r = stage->at("graph").rect;
        const Vec2 at = canvas_transform(view, {r.w, r.h}, stage->scale).to_px(p);
        return {r.x + at.x, r.y + at.y};
    }
    const GraphNode& of(const std::string& key) {
        for (const GraphNode& n : model.nodes)
            if (n.key == key) return n;
        FAIL("no node " << key);
        return model.nodes.front();
    }
    Vec2 socket(const std::string& key, bool output, std::size_t index) {
        return px(graph_socket_at(of(key), output, index));
    }
    Vec2 title(const std::string& key) { return px({of(key).at.x + 40, of(key).at.y + 8}); }
    void feed(const InputEvent& event) { stage->ui.feed(event); }
    // Press, move in two steps, two builds with nothing moving: the drag is left going.
    void hold(Vec2 from, Vec2 to) {
        feed(InputEvent::move(from.x, from.y));
        feed(InputEvent::down(from.x, from.y));
        stage->frame();
        feed(InputEvent::move((from.x + to.x) * 0.5f, (from.y + to.y) * 0.5f));
        stage->frame();
        feed(InputEvent::move(to.x, to.y));
        stage->frame();
        stage->frame();
        stage->frame();
    }
    void release(Vec2 at) {
        feed(InputEvent::up(at.x, at.y));
        stage->frame();
    }
    void pull(Vec2 from, Vec2 to) {
        hold(from, to);
        release(to);
    }
    void click(Vec2 at) {
        feed(InputEvent::move(at.x, at.y));
        feed(InputEvent::down(at.x, at.y));
        stage->frame();
        release(at);
    }
};

bool still(Stage& s) {
    double now = s.ui.now();
    for (int i = 0; i < 100; ++i) {
        const FrameNeed need = s.ui.next_frame(now, {s.width, s.height, s.scale});
        if (need.build) {
            s.frame();
            now += 1.0 / 60.0;
        } else if (need.wakeIn >= 0.0) {
            now += need.wakeIn + 1e-6;
        } else {
            const FrameNeed later = s.ui.next_frame(now + 3600.0, {s.width, s.height, s.scale});
            return !later.build && !later.draw && later.wakeIn < 0.0;
        }
    }
    return false;
}

}  // namespace

TEST_CASE("node graph: a drag from a socket to another one makes a link") {
    Board board(three());
    board.start();
    board.pull(board.socket("a", true, 0), board.socket("b", false, 1));
    REQUIRE(board.linked.size() == 1);
    CHECK(board.linked[0] == GraphLink{"a", "value", "b", "y"});
    CHECK(board.unlinked.empty());
    CHECK(board.moves.empty());  // the node did not move
    // From the input towards the output says the same.
    board.pull(board.socket("b", false, 1), board.socket("a", true, 0));
    REQUIRE(board.linked.size() == 2);
    CHECK(board.linked[1] == board.linked[0]);
}

TEST_CASE("node graph: with two nodes side by side a drag goes to the socket that can take it") {
    VectorGraphModel g;
    g.nodes.push_back(node("a", 20, 20, {}, {{"value", "Value", "number"}, {"other", "Other", "number"}}));
    g.nodes.push_back(node("b", 144, 20, {{"x", "X", "number"}, {"y", "Y", "number"}}, {}));
    Board board(std::move(g));
    board.start();
    const Vec2 other = board.socket("a", true, 1), y = board.socket("b", false, 1);
    REQUIRE(y.x - other.x < 6.0f);
    board.pull(board.socket("a", true, 0), y);
    REQUIRE(board.linked.size() == 1);
    CHECK(board.linked[0] == GraphLink{"a", "value", "b", "y"});
    board.pull(board.socket("a", true, 0), other);  // on the other output of the same node: the input is in reach
    REQUIRE(board.linked.size() == 2);
    CHECK(board.linked[1] == board.linked[0]);
    // The node on top does not take a press nearer to a socket of the one beside it.
    board.pull(other, board.socket("b", false, 0));
    REQUIRE(board.linked.size() == 3);
    CHECK(board.linked[2] == GraphLink{"a", "other", "b", "x"});
    CHECK(board.refused.empty());
}

TEST_CASE("node graph: a link that cannot be is refused with its reason, shown while it is held") {
    Board board(three());
    Stage& s = board.start();
    board.hold(board.socket("c", true, 0), board.socket("b", false, 1));
    CHECK(board.refused.empty());
    CHECK(board.linked.empty());
    const Color danger = s.ui.theme().color(ColorRole::Danger);
    int red = 0;
    for (const CanvasText& run : s.at("graph").canvas->runs) red += run.color == danger ? 1 : 0;
    CHECK(red == 1);  // the reason, by the pointer
    board.release(board.socket("b", false, 1));
    REQUIRE(board.refused.size() == 1);
    CHECK(board.refused[0] == "text cannot feed number");
    CHECK(board.linked.empty());
    board.pull(board.socket("a", true, 0), board.socket("b", false, 0));  // linked already
    REQUIRE(board.refused.size() == 2);
    CHECK(board.refused[1] == "These two are linked already");
    board.pull(board.socket("b", true, 0), board.socket("b", false, 1));
    CHECK(board.refused.back() == "A node cannot be linked to itself");
    board.pull(board.socket("b", true, 0), board.socket("a", true, 0));
    CHECK(board.refused.back() == "An output feeds an input, not another output");
}

TEST_CASE("node graph: the host may refuse too") {
    struct Picky : VectorGraphModel {
        std::optional<Text> refuses(const GraphPort&, const GraphPort& to) const override {
            if (to.socket == "y") return literal_text("Y takes nothing");
            return std::nullopt;
        }
    };
    Picky model;
    static_cast<VectorGraphModel&>(model) = three();
    GraphViewProps props;
    props.model = &model;
    props.minimap = false;
    props.layout.width = 600;
    props.layout.height = 400;
    std::string refused;
    Stage s([&](Ui& ui) {
        const GraphViewResult r = node_graph(ui, "graph", props);
        if (!r.refused.empty()) refused = r.refused;
    });
    s.frame();
    const Rect r = s.at("graph").rect;
    const CanvasPoint from = graph_socket_at(model.nodes[0], true, 0), to = graph_socket_at(model.nodes[1], false, 1);
    s.drag({r.x + float(from.x), r.y + float(from.y)}, {r.x + float(to.x), r.y + float(to.y)});
    CHECK(refused == "Y takes nothing");
}

TEST_CASE("node graph: a linked input gives its link up, onto another input or onto nothing") {
    Board board(three());
    board.start();
    board.pull(board.socket("b", false, 0), board.socket("b", false, 1));
    REQUIRE(board.linked.size() == 1);
    CHECK(board.linked[0] == GraphLink{"a", "value", "b", "y"});
    REQUIRE(board.unlinked.size() == 1);
    CHECK(board.unlinked[0] == board.model.links[0]);
    board.linked.clear();
    board.unlinked.clear();
    board.pull(board.socket("b", false, 0), board.px({380, 300}));
    CHECK(board.linked.empty());
    CHECK(board.unlinked.size() == 1);
    CHECK(board.created.empty());
    // Put back where it was, and a click: nothing happens.
    board.unlinked.clear();
    board.pull(board.socket("b", false, 0), board.socket("b", false, 0));
    board.click(board.socket("b", false, 0));
    CHECK(board.linked.empty());
    CHECK(board.unlinked.empty());
}

TEST_CASE("node graph: a drag from a free socket onto the empty canvas asks for a node") {
    Board board(three());
    board.start();
    board.pull(board.socket("b", false, 1), board.px({150, 300}));
    REQUIRE(board.created.size() == 1);
    CHECK(board.created[0].from == GraphPort{"b", "y", false});
    CHECK(board.created[0].at.x == doctest::Approx(150).epsilon(0.02));
    CHECK(board.created[0].at.y == doctest::Approx(300).epsilon(0.02));
    CHECK(board.linked.empty());
}

TEST_CASE("node graph: a link is selected by a press, and Delete removes it") {
    Board board(three());
    Stage& s = board.start();
    // The middle of the link from a to b: between the two sockets.
    const CanvasPoint from = graph_socket_at(board.of("a"), true, 0), to = graph_socket_at(board.of("b"), false, 0);
    board.selection.select("c");
    board.click(board.px({(from.x + to.x) * 0.5, (from.y + to.y) * 0.5}));
    REQUIRE(board.last.selectedLink.has_value());
    CHECK(*board.last.selectedLink == board.model.links[0]);
    CHECK(board.selection.keys.empty());
    s.press(UiKey::Delete);
    REQUIRE(board.unlinked.size() == 1);
    CHECK(board.unlinked[0] == board.model.links[0]);
    CHECK(board.removed.empty());
    CHECK_FALSE(board.last.selectedLink.has_value());
    // A node takes the selection from a link.
    board.click(board.px({(from.x + to.x) * 0.5, (from.y + to.y) * 0.5}));
    REQUIRE(board.last.selectedLink.has_value());
    board.click(board.title("c"));
    CHECK_FALSE(board.last.selectedLink.has_value());
    s.press(UiKey::Delete);
    CHECK(board.removed == std::vector<std::string>{"c"});
}

TEST_CASE("node graph: the keyboard alone links two sockets, and Delete empties one") {
    Board board(three());
    Stage& s = board.start();
    board.click(board.title("a"));
    s.press(UiKey::C);  // from a.value, its only socket
    s.press(UiKey::Enter);
    CHECK(board.linked.empty());
    s.press(UiKey::Enter);  // the nearest it can go to: b.y (b.x is linked already)
    REQUIRE(board.linked.size() == 1);
    CHECK(board.linked[0] == GraphLink{"a", "value", "b", "y"});
    CHECK(board.activated.empty());  // Enter was the link's, not the node's
    s.press(UiKey::C);
    s.press(UiKey::Delete);
    REQUIRE(board.unlinked.size() == 1);
    CHECK(board.unlinked[0] == board.model.links[0]);
    CHECK(board.removed.empty());
    s.press(UiKey::Escape);
    s.press(UiKey::Enter);  // out of the mode: Enter opens the node
    CHECK(board.activated == std::vector<std::string>{"a"});
}

TEST_CASE("node graph: a graph that changes in the middle of a drag") {
    Board board(three());
    board.start();
    // The node the link starts at goes away: nothing is made.
    board.hold(board.socket("a", true, 0), board.socket("b", false, 1));
    const Vec2 over = board.socket("b", false, 1);
    board.model.nodes.erase(board.model.nodes.begin());
    board.model.links.clear();  // its links go with it: one that names nobody is said
    board.model.changed();
    board.stage->frame();
    board.release(over);
    CHECK(board.linked.empty());
    CHECK(board.created.empty());
    CHECK(board.stage->ui.errors().empty());
    // The target goes away under the pointer: it is the empty canvas now.
    board.hold(board.socket("c", true, 0), board.socket("b", false, 1));
    board.model.nodes.erase(board.model.nodes.begin());
    board.model.changed();
    board.stage->frame();
    board.release(over);
    CHECK(board.linked.empty());
    CHECK(board.created.size() == 1);
    // A node moved while it goes: its place is reported no more.
    Board moving(three());
    moving.start();
    moving.hold(moving.title("c"), moving.px({200, 250}));
    REQUIRE(!moving.moves.empty());
    moving.model.nodes.pop_back();
    moving.model.changed();
    moving.stage->frame();
    moving.release(moving.px({200, 250}));
    CHECK(moving.moves.back().cancelled);
    CHECK(moving.moves.back().nodes.empty());
}

TEST_CASE("node graph: moving nodes reports their places, and a group takes what it holds") {
    VectorGraphModel model = three();
    model.groups.push_back({"g", "Inputs", {0, -30, 180, 320}});
    Board board(model);
    board.view.y = -60;
    board.start();
    board.hold(board.px({100, -20}), board.px({140, 10}));
    REQUIRE(!board.moves.empty());
    const GraphMove move = board.moves.back();
    REQUIRE(move.groups.size() == 1);
    CHECK(move.groups[0].first == "g");
    CHECK(move.groups[0].second.x == doctest::Approx(40).epsilon(0.05));
    REQUIRE(move.nodes.size() == 2);  // a and c are inside, b is not
    CHECK(move.nodes[0].first == "a");
    CHECK(move.nodes[1].first == "c");
    CHECK(move.nodes[0].second.x - 20 == doctest::Approx(move.groups[0].second.x));
    CHECK(move.nodes[0].second.y - 20 == doctest::Approx(move.groups[0].second.y + 30));
    board.release(board.px({140, 10}));
    CHECK(board.moves.back().ended);
    // Inside the frame but under its title, the press is the canvas's: a box, not a move.
    board.moves.clear();
    board.pull(board.px({5, 250}), board.px({6, 251}));
    CHECK(board.moves.empty());
}

TEST_CASE("node graph: widgets inside the visible nodes, at a zoom that can be read") {
    VectorGraphModel model = three();
    model.nodes[0].body = 30;
    model.nodes[1].body = 30;
    model.nodes.push_back(node("far", 5000, 5000, {}, {}));
    model.nodes.back().body = 30;
    Board board(model);
    int presses = 0;
    board.props.body = [&](Ui& ui, std::string_view key) {
        ButtonProps button_;
        button_.name = literal_text(std::string(key));
        if (button(ui, "go", button_).clicked) ++presses;
    };
    Stage& s = board.start();
    CHECK(board.last.bodies == 2);
    CHECK(s.has("graph/body-a/go"));
    CHECK_FALSE(s.has("graph/body-far/go"));
    s.click_on("graph/body-a/go");
    CHECK(presses == 1);
    CHECK(board.selection.keys.empty());
    CHECK(board.moves.empty());
    // Zoomed, the widget is zoomed with its node.
    const float wide = s.at("graph/body-a").rect.w;
    board.view.zoomX = board.view.zoomY = 2.0;
    s.frame();
    s.frame();
    CHECK(s.at("graph/body-a").rect.w == doctest::Approx(wide * 2.0f));
    board.view.zoomX = board.view.zoomY = 0.5;
    s.frame();
    CHECK(board.last.bodies == 0);
}

TEST_CASE("node graph: a socket can hold a widget of the host in its row, in rows as tall as the node says") {
    VectorGraphModel model = three();
    model.nodes[1].inputs[1].field = 40;
    model.nodes[1].row = 24;
    model.nodes.push_back(node("far", 5000, 5000, {{"x", "X", "number"}}, {}));
    model.nodes.back().inputs[0].field = 40;
    Board board(model);
    int presses = 0;
    board.props.field = [&](Ui& ui, std::string_view key, std::string_view socket) {
        ButtonProps button_;
        button_.name = literal_text(std::string(key) + " " + std::string(socket));
        button_.layout.width = 40;
        if (button(ui, "go", button_).clicked) ++presses;
    };
    Stage& s = board.start();
    CHECK(board.last.fields == 1);                    // one socket in sight asks for one
    const std::string go = "graph/field-b%252Fy/go";  // the node key and the socket, escaped twice
    REQUIRE(s.has(go));
    s.click_on(go);
    CHECK(presses == 1);
    CHECK(board.moves.empty());
    CHECK(board.linked.empty());
    // It sits in the row of its socket, and the socket under it is where the taller rows put it.
    const Rect field = s.at(go).rect;
    const Vec2 second = board.socket("b", false, 1);
    CHECK(field.x > second.x);
    CHECK(std::fabs(field.y + field.h * 0.5f - second.y) < 4.0f);
    CHECK(board.socket("b", false, 1).y - board.socket("b", false, 0).y == doctest::Approx(24.0));
    CHECK(graph_node_height(board.of("b")) ==
          doctest::Approx(graph_node_height(board.of("a")) + 24.0 + 4.0).epsilon(0.2));
    // Too small to read, none is declared.
    board.view.zoomX = board.view.zoomY = 0.5;
    s.frame();
    CHECK(board.last.fields == 0);
}

TEST_CASE("node graph: the registry names nodes and sockets, and a still graph asks for no frame") {
    Board board(three());
    board.props.minimap = true;
    Stage& s = board.start();
    const auto socket = registry_find(s.ui, "test/graph/b/in.x");
    REQUIRE(socket.is_object());
    CHECK(socket.value("name", "") == "X");
    CHECK(still(s));
}

TEST_CASE("node graph: a badge, an edge colour and words on a link change nothing of how it is used") {
    VectorGraphModel model = three();
    model.nodes[0].badge = "start";
    model.nodes[0].outline = ColorRole::Danger;
    model.looks.push_back({"Trade", ColorRole::Ok});
    Board board(std::move(model));
    Stage& s = board.start();
    CHECK(still(s));
    CHECK(s.first_error().empty());
    // Another word on the link is read with the graph, and the link is still pressed where it was.
    board.model.looks[0].label = "Leave";
    board.model.changed();
    s.frame();
    CHECK(still(s));
    board.pull(board.socket("c", true, 0), board.socket("b", false, 1));
    REQUIRE(board.refused.size() == 1);
    CHECK(board.model.link_look(0).label == "Leave");
    CHECK(board.model.link_look(7).label.empty());
}

TEST_CASE("node graph: what is off screen costs nothing") {
    const auto chain = [](int count) {
        VectorGraphModel g;
        for (int i = 0; i < count; ++i) {
            const std::string key = "n" + std::to_string(i);
            g.nodes.push_back(node(key, i * 200.0, 20, {{"in", "In", ""}}, {{"out", "Out", ""}}));
            if (i) g.links.push_back({"n" + std::to_string(i - 1), "out", key, "in"});
        }
        return g;
    };
    Board few(chain(20)), many(chain(2000));
    Stage& a = few.start();
    Stage& b = many.start();
    CHECK(few.last.visible == many.last.visible);
    const auto build_costs = [](Board& board, Stage& s) {
        board.view.x += 10;
        const std::uint64_t before = s.ui.work();
        s.frame();
        return s.ui.work() - before;
    };
    CHECK(build_costs(few, a) == build_costs(many, b));
    CHECK(still(b));
}

TEST_CASE("node graph: the minimap moves the view") {
    VectorGraphModel model = three();
    model.nodes.push_back(node("far", 3000, 2000, {}, {}));
    Board board(model);
    board.props.minimap = true;
    Stage& s = board.start();
    const Rect r = s.at("graph").rect;
    board.click({r.x + r.w - 12, r.y + r.h - 12});  // its far corner
    CHECK(board.view.x > 1000);
    CHECK(board.view.y > 500);
    CHECK(board.selection.keys.empty());
}

TEST_CASE("graph layout: columns from left to right, the same every time, cycles left out") {
    const std::vector<GraphLayoutNode> nodes(6, GraphLayoutNode{100, 50});
    const std::vector<std::pair<std::size_t, std::size_t>> edges = {{0, 1}, {0, 2}, {1, 3}, {2, 3},
                                                                    {3, 0}, {4, 3}, {9, 1}, {5, 5}};
    const auto first = graph_layout(nodes, edges), second = graph_layout(nodes, edges);
    REQUIRE(first.size() == 6);
    for (std::size_t i = 0; i < 6; ++i) {
        CHECK(first[i].x == second[i].x);
        CHECK(first[i].y == second[i].y);
    }
    CHECK(first[0].x == 0);
    CHECK(first[1].x == 180);
    CHECK(first[2].x == 180);
    CHECK(first[3].x == 360);
    CHECK(first[4].x == 0);
    CHECK(first[5].x == 0);
    // No two of a column overlap.
    for (std::size_t i = 0; i < 6; ++i)
        for (std::size_t j = i + 1; j < 6; ++j)
            if (first[i].x == first[j].x) CHECK(std::abs(first[i].y - first[j].y) >= 50 + 24);
    CHECK(graph_layout({}, {}).empty());
    const auto placed = graph_auto_layout(three());
    REQUIRE(placed.size() == 3);
    CHECK(placed[0].first == "a");
    CHECK(placed[1].second.x > placed[0].second.x);
}

TEST_CASE("node graph: the host says what the pointer is over, and colours and badges are drawn without harm") {
    VectorGraphModel g = three();
    g.nodes[1].badge = "!";
    g.nodes[1].outline = ColorRole::Danger;
    g.nodes[2].badge = "!";
    g.nodes[0].outputs[0].color = Color{0.4f, 0.8f, 0.5f, 1.0f};
    Board b(g);
    std::vector<GraphHover> asked;
    b.props.hoverTooltip = [&](const GraphHover& hover) {
        asked.push_back(hover);
        return literal_text(hover.socket ? "socket " + hover.socket->socket
                            : hover.link ? std::string("link")
                                         : "node " + hover.node);
    };
    b.start();
    const auto point = [&](Vec2 at) {
        asked.clear();
        b.feed(InputEvent::move(at.x, at.y));
        b.stage->frame();
        b.stage->frame();
        REQUIRE_FALSE(asked.empty());
        return asked.back();
    };
    const GraphHover socket = point(b.socket("b", false, 1));
    REQUIRE(socket.socket);
    CHECK(socket.node == "b");
    CHECK(socket.socket->socket == "y");
    CHECK_FALSE(socket.socket->output);
    const GraphHover title = point(b.title("c"));
    CHECK(title.node == "c");
    CHECK_FALSE(title.socket);
    const Vec2 from = b.socket("a", true, 0), to = b.socket("b", false, 0);
    const GraphHover link = point({(from.x + to.x) * 0.5f, (from.y + to.y) * 0.5f});
    REQUIRE(link.link);
    CHECK(link.link->toSocket == "x");
    // Over the empty canvas nothing is asked, and a wire held from the coloured output draws.
    asked.clear();
    b.feed(InputEvent::move(b.px({500, 300}).x, b.px({500, 300}).y));
    b.stage->frame();
    b.stage->frame();
    CHECK(asked.empty());
    b.hold(from, b.px({400, 300}));
    b.release(b.px({400, 300}));
    CHECK(b.stage->ui.errors().empty());
}

TEST_CASE("node graph: a hostile graph is drawn without harm") {
    VectorGraphModel g;
    g.nodes.push_back(node("a", std::nan(""), 1e300, {}, {{"o", "", ""}}));
    g.nodes.back().width = -5;
    g.nodes.back().body = 1e300;
    g.nodes.push_back(node("a", 0, 0, {}, {}));  // twice the same key
    g.nodes.push_back(node("", 0, 0, std::vector<GraphSocket>(500, {"s", "s", ""}), {}));
    g.links.push_back({"a", "o", "nobody", "in"});
    g.links.push_back({"a", "nothing", "a", "o"});
    g.groups.push_back({"g", "", {0, 0, std::nan(""), -3}});
    Board board(g);
    board.props.minimap = true;
    Stage& s = board.start();
    board.view.request = CanvasRequest::Fit;
    s.frame();
    s.frame();
    board.pull({100, 100}, {200, 200});
    CHECK(still(s));
    // The repeated key and the node with none are left out, of the layout too.
    CHECK(graph_auto_layout(g).size() == 1);
}

TEST_CASE("node graph: what is left out is said, with where and what to do") {
    VectorGraphModel g = three();
    Board board(g);
    Stage& s = board.start();
    CHECK(s.ui.errors().empty());
    const auto said = [&](std::size_t count, const char* about) {
        s.frame();
        std::size_t found = 0;
        for (const UiError& e : s.ui.errors()) {
            CHECK(e.path.rfind("test/graph-", 0) == 0);
            CHECK_FALSE(e.hint.empty());
            found += e.message.find(about) != std::string::npos ? 1 : 0;
        }
        return found == count && s.ui.errors().size() == count;
    };
    // The same model again, one change further: a new one would count its revisions from the start.
    const auto reset = [&] {
        const VectorGraphModel plain = three();
        board.model.nodes = plain.nodes;
        board.model.links = plain.links;
        board.model.groups = plain.groups;
    };
    board.model.links.push_back({"a", "nothing", "b", "x"});
    board.model.changed();
    CHECK(said(1, "not there"));
    CHECK(said(1, "not there"));  // at every build, for as long as it is so
    reset();
    board.model.nodes.push_back(node("a", 0, 0, {}, {}));
    board.model.changed();
    CHECK(said(1, "key"));
    reset();
    board.model.nodes[2].inputs = {{"s", "S", ""}, {"s", "S", ""}};
    board.model.links.pop_back();
    board.model.changed();
    CHECK(said(1, "key"));
    reset();
    board.model.nodes[2].inputs.assign(kMaxGraphSockets + 1, {"", "", ""});
    for (std::size_t i = 0; i < board.model.nodes[2].inputs.size(); ++i)
        board.model.nodes[2].inputs[i].key = "s" + std::to_string(i);
    board.model.links.pop_back();
    board.model.changed();
    CHECK(said(1, "inputs or outputs"));
    reset();
    board.model.groups.assign(kMaxGraphNodes + 1, {"", "", {0, 0, 10, 10}});
    for (std::size_t i = 0; i < board.model.groups.size(); ++i) board.model.groups[i].key = "g" + std::to_string(i);
    board.model.changed();
    CHECK(said(1, "groups"));
    reset();
    const GraphLink one = board.model.links[0];  // assign() may not be given one of its own elements
    board.model.links.assign(kMaxGraphLinks + 1, one);
    board.model.changed();
    CHECK(said(1, "links"));
    reset();
    for (std::size_t i = board.model.nodes.size(); i <= kMaxGraphNodes; ++i)
        board.model.nodes.push_back(
            node("m" + std::to_string(i), double(i % 100) * 200, double(i / 100) * 100, {}, {}));
    board.model.changed();
    CHECK(said(1, "nodes"));
    // A link to a node past the ones shown is not said to name one that is not there.
    board.model.links.push_back({"a", "out", "m" + std::to_string(kMaxGraphNodes), "x"});
    board.model.changed();
    s.frame();
    REQUIRE(s.ui.errors().size() == 2);
    CHECK(s.ui.errors()[1].message.find("not among those shown") != std::string::npos);
    reset();
    board.model.changed();
    CHECK(said(0, ""));
}

TEST_CASE("node graph: a field half typed in a body that goes away is committed, under its own node") {
    VectorGraphModel model = three();
    model.nodes[0].body = 40;
    model.nodes[1].body = 40;
    Board board(model);
    std::map<std::string, std::string> values;
    board.props.body = [&](Ui& ui, std::string_view key) {
        TextFieldProps field;
        field.name = literal_text("Label");
        field.value = values[std::string(key)];
        text_field(ui, "label", field);
    };
    Stage& s = board.start();
    for (const bool zoomed : {false, true}) {
        CAPTURE(zoomed);
        const std::string typed = zoomed ? "two" : "one";
        s.click_on("graph/body-a/label");
        s.type(typed);
        s.ui.take_edits();  // begun and changed
        if (zoomed) {
            board.view.zoomX = board.view.zoomY = 0.5;
        } else {
            const Vec2 at = board.px({400, 300});
            s.ui.feed(InputEvent::wheel(at.x, at.y, 5000, 0, true));
        }
        s.frame();
        s.frame();
        CHECK_FALSE(s.has("graph/body-a/label"));
        const std::vector<Edit> edits = s.ui.take_edits();
        REQUIRE(edits.size() == 1);
        CHECK(edits[0].id == "test/graph/body-a/label");
        CHECK(edits[0].phase == EditPhase::Commit);
        CHECK(edits[0].value == typed);
        values["a"] = typed;  // what a host does with it
        // What is typed now is nobody's: not the next node's.
        s.type("x");
        CHECK(s.ui.take_edits().empty());
        board.view = {};
        s.frame();
        s.frame();
        CHECK(registry_find(s.ui, "test/graph/body-a/label").value("value", "") == typed);
        CHECK(registry_find(s.ui, "test/graph/body-b/label").value("value", "?") == "");
        CHECK(values["b"].empty());
    }
}

TEST_CASE("node graph: another graph put in the place of one is read whole, whatever its revision") {
    Board board(three());
    Stage& s = board.start();
    board.model.nodes[2].at = {500, 200};
    board.model.moved_node(2);
    s.frame();
    // Fewer nodes, and the same revision and moves as a model that was just made.
    VectorGraphModel other;
    other.nodes.push_back(board.model.nodes[1]);
    other.nodes[0].key = "alone";
    board.model = other;
    s.frame();
    CHECK(board.last.visible == 1);
    board.click(board.px({board.model.nodes[0].at.x + 10, board.model.nodes[0].at.y + 10}));
    CHECK(board.selection.contains("alone"));
}

TEST_CASE("node graph: far away a link is pressed where its straight line is drawn") {
    Board board(three());
    board.model.nodes[1].at = {board.model.nodes[0].at.x + 1000, board.model.nodes[0].at.y + 1200};
    board.model.links.resize(1);
    board.view.zoomX = board.view.zoomY = 0.2;
    board.start();
    const CanvasPoint from = graph_socket_at(board.of("a"), true, 0), to = graph_socket_at(board.of("b"), false, 0);
    board.click(board.px({from.x + (to.x - from.x) * 0.2, from.y + (to.y - from.y) * 0.2}));
    CHECK(board.last.selectedLink.has_value());
}

TEST_CASE("node graph: a click picks a node, selected before or not, and a drag picks none") {
    Board board(three());
    Stage& s = board.start();
    const auto at = [&] { return board.px({board.model.nodes[0].at.x + 10, board.model.nodes[0].at.y + 10}); };
    board.click(at());
    s.frame();
    CHECK(board.picked == std::vector<std::string>{"a"});
    // Later, or it is the second press of a double click, which activates.
    board.feed(InputEvent::down(at().x, at().y, 10.0));
    s.frame();
    board.release(at());
    s.frame();
    CHECK(board.picked == std::vector<std::string>{"a", "a"});
    board.pull(at(), at() + Vec2{60.0f, 40.0f});
    CHECK(board.picked.size() == 2);
    CHECK_FALSE(board.moves.empty());
}
