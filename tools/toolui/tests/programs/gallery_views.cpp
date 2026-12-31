// The views of many rows as they look at work: selected, under the pointer, renaming, sorted, with something dragged
// over them, empty and off.
#include "gallery_views.h"

#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/lists.h"

namespace toolui_gallery {

using namespace fa::toolui;

namespace {

VectorModel named(std::initializer_list<const char*> names, Icon icon) {
    VectorModel model;
    for (const char* name : names) model.items.push_back({name, name, icon});
    return model;
}

struct Scenes : TreeModel {
    std::size_t child_count(std::string_view key) const override {
        return key.empty() ? 3 : key == "Level" ? 3 : key == "Enemies" ? 2 : 0;
    }
    std::string child(std::string_view key, std::size_t i) const override {
        static const char* const roots[] = {"Level", "Interface", "Sounds"};
        static const char* const level[] = {"Player", "Enemies", "Camera"};
        static const char* const enemies[] = {"Bat", "Slime"};
        return key.empty() ? roots[i] : key == "Level" ? level[i] : enemies[i];
    }
    std::optional<std::string> parent(std::string_view key) const override {
        if (key == "Player" || key == "Enemies" || key == "Camera") return std::string("Level");
        if (key == "Bat" || key == "Slime") return std::string("Enemies");
        return std::string();
    }
    std::string text(std::string_view key) const override { return std::string(key); }
    std::optional<Icon> icon(std::string_view key) const override {
        return child_count(key) ? Icon::Folder : Icon::File;
    }
};

struct Assets : TableModel {
    static constexpr const char* kRows[][3] = {{"hero.png", "48", "Image"},
                                               {"jump.wav", "12", "Sound"},
                                               {"level.json", "230", "Scene"},
                                               {"tiles.png", "96", "Image"},
                                               {"title.ogg", "1840", "Music"}};
    std::size_t count() const override { return std::size(kRows); }
    std::string key(std::size_t row) const override { return kRows[row][0]; }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        for (std::size_t i = 0; i < count(); ++i)
            if (key == kRows[i][0]) return i;
        return std::nullopt;
    }
    std::string text(std::size_t row) const override { return kRows[row][0]; }
    std::string cell(std::size_t row, std::string_view column) const override {
        return kRows[row][column == "name" ? 0 : column == "size" ? 1 : 2];
    }
};

// Every other tile has a picture.
struct Every : ThumbnailSource {
    std::uint32_t view = 0;
    std::optional<Thumbnail> thumbnail(const std::string& key) override {
        if (key.size() % 2 == 0) return std::nullopt;
        return Thumbnail{view, {16, 16}, {0, 0}, {1, 1}, true};
    }
};

Layout sized(float width, float height) {
    Layout layout;
    layout.width = width;
    layout.height = height;
    return layout;
}

NodeDesc group(Direction direction, Space gap) {
    NodeDesc desc;
    desc.layout.direction = direction;
    desc.layout.gap = gap;
    desc.layout.shrink = 0.0f;
    return desc;
}

void titled(Ui& ui, const char* key, const char* title) {
    ui.open(key, group(Direction::Column, Space::X4));
    label(ui, "title", {.text = literal_text(title), .dim = true, .font = FontStep::Small});
}

}  // namespace

void views_page(Ui& ui, std::uint32_t picture) {
    static const VectorModel layers =
        named({"Sky", "Mountains", "Trees", "Ground", "Player", "Rain", "Fog"}, Icon::File);
    static const VectorModel targets = named({"Characters", "Levels", "Effects", "Trash"}, Icon::Folder);
    static const VectorModel files = named({"hero.png", "jump.wav", "bat.png", "level.json", "slime.png",
                                            "a name too long for its tile.png", "tiles.png", "title.ogg"},
                                           Icon::File);
    static const VectorModel none;
    static const Scenes scenes;
    static const Assets assets;
    static Every thumbnails;
    thumbnails.view = picture;

    static Selection layersChosen{{"Mountains", "Trees"}, "Trees", "Mountains", {}, {}};
    static Selection sceneChosen{{"Slime"}, "Slime", "Slime", {}, {}};
    static Selection cellsChosen{{"jump.wav", "level.json"}, "level.json", "jump.wav", "kind", "size"};
    static Selection filesChosen{{"bat.png", "level.json"}, "level.json", "bat.png", {}, {}};
    static Selection renamed{{"Ground"}, "Ground", "Ground", {}, {}};
    static OpenKeys open;
    static TableState sorted{.sort = "size", .descending = true};

    const auto eye = [](Ui& inner, const RowInfo& row) {
        if (row.row % 3 == 0) button(inner, "find", {.name = literal_text("Find"), .icon = Icon::Search});
    };
    const auto takes = [](const DragData&, const DropPlace& place) {
        return place.key == "Trash" ? drop_refuse(literal_text("The trash takes files only")) : drop_accept();
    };

    NodeDesc page = group(Direction::Column, Space::X12);
    page.layout.paddingX = page.layout.paddingY = Space::X12;
    ui.open("page", page);
    ui.open("top", group(Direction::Row, Space::X16));

    titled(ui, "a", "List: two selected, one under the pointer, buttons at the end");
    ui.set_preview("views/page/top/a/list/view/rows/Ground", preview::kHot);
    list(ui, "list",
         {.name = literal_text("Layers"),
          .model = &layers,
          .selection = &layersChosen,
          .tail = eye,
          .layout = sized(220, 200)});
    ui.close();

    titled(ui, "b", "Tree");
    tree(ui, "tree",
         {.name = literal_text("Scene"),
          .model = &scenes,
          .selection = &sceneChosen,
          .open = &open,
          .startOpen = true,
          .layout = sized(220, 200)});
    ui.close();

    titled(ui, "c", "Spreadsheet: sorted, first column frozen, a cell being edited");
    table(ui, "table",
          {.name = literal_text("Assets"),
           .model = &assets,
           .columns = {{"name", literal_text("Name"), 120},
                       {"size", literal_text("Size"), 80},
                       {"kind", literal_text("Kind"), 100}},
           .state = &sorted,
           .selection = &cellsChosen,
           .frozen = 1,
           .cells = true,
           .renamable = true,
           .edit = true,
           .rename = "level.json",
           .layout = sized(300, 200)});
    ui.close();
    ui.close();

    ui.open("bottom", group(Direction::Row, Space::X16));
    titled(ui, "d", "Grid of pictures");
    ui.set_preview("views/page/bottom/d/grid/view/rows/jump.wav", preview::kHot);
    grid(ui, "grid",
         {.name = literal_text("Files"),
          .model = &files,
          .selection = &filesChosen,
          .tile = 80,
          .thumbnails = &thumbnails,
          .layout = sized(420, 340)});
    ui.close();

    titled(ui, "e", "Renaming");
    list(ui, "rename",
         {.name = literal_text("Names"),
          .model = &layers,
          .selection = &renamed,
          .renamable = true,
          .layout = sized(170, 200)});
    ui.close();

    titled(ui, "f", "Dragged into a folder");
    list(ui, "drop",
         {.name = literal_text("Folders"),
          .model = &targets,
          .accept = takes,
          .dropInto = true,
          .layout = sized(170, 140)});
    ui.close();

    ui.open("g", group(Direction::Column, Space::X4));
    label(ui, "empty", {.text = literal_text("Empty, and off"), .dim = true, .font = FontStep::Small});
    list(ui, "none",
         {.name = literal_text("Nothing"),
          .model = &none,
          .placeholder = literal_text("No files yet"),
          .layout = sized(170, 60)});
    list(ui, "off",
         {.name = literal_text("Off"),
          .model = &targets,
          .enabled = false,
          .reason = literal_text("Not while the game runs"),
          .layout = sized(170, 110)});
    ui.close();
    ui.close();
    ui.close();
}

void views_act(Ui& ui) {
    ui.set_focus("views/page/bottom/e/rename");
    ui.feed(InputEvent::key_down(UiKey::F2));
    const fa::Rect r = ui.last_rect("views/page/bottom/f/drop/view/rows/Levels");
    DragData data;
    data.kind = "asset";
    data.label = "hero.png";
    data.icon = Icon::File;
    ui.drag_external(std::move(data), r.x + r.w * 0.5f, r.y + r.h * 0.5f);
}

}  // namespace toolui_gallery
