// The Image panel's side column: the layers (a tree of the document with a thumbnail of each), the art tools, the
// terrain preview of a tileset, the inspector of the selected layer with its adjustments and effects, and the art
// check of the baked picture.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <utility>

#include "fa/tooling/image_doc.h"
#include "image_layer_thumb.h"
#include "image_panel.h"
#include "image_panel_parts.h"
#include "inspector_model.h"  // command_error_text

namespace fa::editor {

using namespace image_parts;
using toolui::literal_text;
using toolui::operator""_k;
using toolui::Layout;
using toolui::NodeDesc;
using toolui::Text;
using toolui::Ui;

// ------------------------------------------------------------------------------------------------- the layers as a tree --
struct ImagePanel::Tree : toolui::TreeModel {
    struct Entry {
        std::string name, parent;
        std::vector<std::string> children;  // the one on top first
        bool group = false;

        bool operator==(const Entry&) const = default;
    };
    std::map<std::string, Entry, std::less<>> entries;  // by index path; "" is the document
    std::uint64_t made = 1;
    std::string document;
    std::uint64_t documentRevision = 0;

    void add(const std::vector<ImageLayer>& layers, const std::string& parent) {
        for (std::size_t i = layers.size(); i-- > 0;) {
            const ImageLayer& l = layers[i];
            const std::string key = parent.empty() ? std::to_string(i) : parent + "/" + std::to_string(i);
            entries[parent].children.push_back(key);
            Entry& e = entries[key];
            e.name = l.name;
            e.parent = parent;
            e.group = l.kind == ImageLayerKind::Group;
            if (e.group) add(l.children, key);
        }
    }
    void read(const ImageModel& m) {
        if (document == m.path() && documentRevision == m.doc_revision()) return;
        document = m.path();
        documentRevision = m.doc_revision();
        const auto before = std::move(entries);
        entries.clear();
        entries[""].group = true;
        add(m.doc().layers, "");
        if (before != entries) ++made;
    }
    const Entry* at(std::string_view key) const {
        const auto found = entries.find(key);
        return found == entries.end() ? nullptr : &found->second;
    }

    std::size_t child_count(std::string_view key) const override {
        const Entry* e = at(key);
        return e ? e->children.size() : 0;
    }
    std::string child(std::string_view key, std::size_t i) const override {
        const Entry* e = at(key);
        return e && i < e->children.size() ? e->children[i] : std::string();
    }
    std::optional<std::string> parent(std::string_view key) const override {
        const Entry* e = at(key);
        if (!e || key.empty()) return std::nullopt;
        return e->parent;
    }
    std::string text(std::string_view key) const override {
        const Entry* e = at(key);
        return e ? e->name : std::string();
    }
    std::uint64_t revision() const override { return made; }
};

namespace {

constexpr float kThumb = 22.0f;
constexpr float kBadge = 18.0f;
constexpr float kLabel = 62.0f;  // of the names of the inspector's rows

const char* badge_of(ImageLayerKind k) {
    switch (k) {
        case ImageLayerKind::Pixels: return "PX";
        case ImageLayerKind::Indexed: return "IX";
        case ImageLayerKind::Fill: return "FL";
        case ImageLayerKind::Gradient: return "GR";
        case ImageLayerKind::Procedural: return "PR";
        case ImageLayerKind::Svg: return "SV";
        case ImageLayerKind::Text: return "T";
        case ImageLayerKind::Provider: return "AI";
        case ImageLayerKind::Group: return "GP";
        case ImageLayerKind::Adjustment: return "AD";
        case ImageLayerKind::Tileset: return "TS";
    }
    return "?";
}

// "1/0/2" as {1, 0, 2}.
std::vector<int> index_path(const std::string& path) {
    std::vector<int> out;
    int value = 0;
    bool any = false;
    for (const char c : path) {
        if (c == '/') {
            out.push_back(value);
            value = 0;
            any = false;
        } else if (c >= '0' && c <= '9' && value < 100000) {
            value = value * 10 + (c - '0');
            any = true;
        }
    }
    if (any) out.push_back(value);
    return out;
}

std::string joined(const std::vector<int>& path, std::size_t count) {
    std::string out;
    for (std::size_t i = 0; i < count && i < path.size(); ++i) {
        if (i) out += '/';
        out += std::to_string(path[i]);
    }
    return out;
}

const ImageLayer* layer_at(const std::vector<ImageLayer>& layers, const std::string& path) {
    const std::vector<ImageLayer>* list = &layers;
    const ImageLayer* found = nullptr;
    for (const int i : index_path(path)) {
        if (i < 0 || static_cast<std::size_t>(i) >= list->size()) return nullptr;
        found = &(*list)[static_cast<std::size_t>(i)];
        list = &found->children;
    }
    return found;
}

Color color_of(const Json* value, const std::string& otherwise) {
    Color out = Color::white();
    parse_color(otherwise, out);
    if (!value) return out;
    if (value->is_string()) {
        parse_color(value->get<std::string>(), out);
    } else if (value->is_array() && value->size() >= 3) {
        float c[4] = {0, 0, 0, 1};
        for (std::size_t i = 0; i < 4 && i < value->size(); ++i)
            if ((*value)[i].is_number()) c[i] = (*value)[i].get<float>();
        out = Color{c[0], c[1], c[2], c[3]};
    }
    return out;
}

Layout growing() {
    Layout l;
    l.grow = 1.0f;
    l.minWidth = 0.0f;
    l.width = 0.0f;
    return l;
}

Layout column_of(toolui::Space gap = toolui::Space::X4) {
    Layout l;
    l.gap = gap;
    l.shrink = 0.0f;
    l.minWidth = 0.0f;
    return l;
}

Layout line_of() {
    Layout l = row_of();
    l.paddingX.reset();
    l.paddingY.reset();
    return l;
}

toolui::ButtonProps bare(toolui::Icon icon, Text name, Text tip, bool enabled = true, Text reason = {}) {
    toolui::ButtonProps p = button_of(std::move(name), std::move(tip), enabled, std::move(reason));
    p.icon = icon;
    p.bare = true;
    return p;
}

void dim(Ui& ui, std::string_view key, const Text& text, float width = 0.0f) {
    toolui::LabelProps p;
    p.text = text;
    p.dim = true;
    if (width > 0.0f) {
        p.layout = sized(width);
        p.layout.shrink = 0.0f;
    }
    toolui::label(ui, key, p);
}

void words(Ui& ui, std::string_view key, const Text& text, bool wrap, bool isDim = false) {
    toolui::LabelProps p;
    p.text = text;
    p.wrap = wrap;
    p.dim = isDim;
    toolui::label(ui, key, p);
}

void line(Ui& ui, std::string_view key) { toolui::separator(ui, key, toolui::SeparatorProps{}); }

Text art_why(bool editable, bool haveLayer, bool animated) {
    if (!editable) return playing_reason();
    if (!haveLayer) return "editor.image.art.noLayer"_k;
    if (animated) return "editor.image.art.animated"_k;
    return {};
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- made and unmade --
ImagePanel::ImagePanel(PictureStore& pictures, bool threaded)
    : store_(pictures), feed_(pictures, threaded), tintPicture_(pictures), terrainPicture_(pictures),
      litPicture_(pictures), light_(threaded), tree_(std::make_unique<Tree>()),
      thumbSource_(std::make_shared<ThumbSource>()), threaded_(threaded) {
    FileThumbnails::Textures textures;
    textures.make = [this](const Image& image, std::uint32_t& texture, std::uint32_t& view) {
        const std::uint64_t id = store_.make(image.width, image.height);
        if (!id) return false;
        store_.update(id, 0, 0, image.width, image.height, image.rgba.data(), image.width * 4);
        texture = nextThumb_++;
        thumbTextures_[texture] = id;
        view = store_.view(id);
        return true;
    };
    textures.drop = [this](std::uint32_t texture, std::uint32_t) {
        const auto found = thumbTextures_.find(texture);
        if (found == thumbTextures_.end()) return;
        store_.destroy(found->second);
        thumbTextures_.erase(found);
    };
    // Runs on a worker: it reads its own copies and the source under its lock.
    thumbs_.set_functions(std::move(textures), [source = thumbSource_](const std::string& key) {
        std::shared_ptr<const ImageDocument> doc, shell;
        ImageRenderOptions options;
        {
            const std::lock_guard<std::mutex> lock(source->mutex);
            doc = source->doc;
            shell = source->shell;
            options = source->options;
        }
        // It cannot set the project root for itself (ImageModel::render_options).
        if (!doc || !shell || !options.keepProjectRoot) return Image{};
        const ImageLayer* layer = layer_at(doc->layers, key);
        if (!layer) return Image{};
        return image_layer_thumb(*shell, *layer, options);
    });
}

ImagePanel::~ImagePanel() { thumbs_.clear(); }

// ------------------------------------------------------------------------------------------------------- the side column --
void ImagePanel::side(Ui& ui, const ImageHost& host) {
    const float scale = std::max(0.1f, ui.scale());
    const float panel = ui.last_rect(root_).w / scale;
    const float width = panel > 0.0f ? std::clamp(panel * 0.34f, 200.0f, 270.0f) : 240.0f;
    Layout l;
    l.width = width;
    l.minWidth = width;
    l.shrink = 0.0f;
    l.minHeight = 0.0f;
    l.gap = toolui::Space::X4;
    l.paddingX = toolui::Space::X6;
    l.paddingY = toolui::Space::X4;
    ui.scroll("side", l, "editor.image.side"_k);
    layers(ui, host);
    line(ui, "after-layers");
    art_tools(ui, host);
    terrain(ui, host);
    inspector(ui, host);
    art_check(ui, host);
    ui.close();
}

void ImagePanel::layers(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    const bool editable = host.editable;
    const std::string selected = m.selected_layer();
    const bool have = m.layer(selected) != nullptr;

    // What the thumbnails are made of, and the stamp of each layer: only one whose stamp changed is drawn again.
    if (thumbDoc_ != m.path() || thumbRevision_ != m.doc_revision()) {
        // The layer an edit most likely wrote into (and the groups around it) is drawn again whatever its stamp says:
        // a picture written over itself within one tick of the file clock keeps its time and size.
        if (thumbDoc_ == m.path())
            for (std::string at = selected; !at.empty();) {
                ++thumbBumps_[at];
                const std::size_t slash = at.rfind('/');
                at = slash == std::string::npos ? std::string() : at.substr(0, slash);
            }
        else
            thumbBumps_.clear();
        thumbDoc_ = m.path();
        thumbRevision_ = m.doc_revision();
        auto doc = std::make_shared<const ImageDocument>(m.doc());
        auto shell = std::make_shared<ImageDocument>(*doc);
        shell->layers.clear();
        ImageRenderOptions options = m.render_options(*doc);
        options.onion.reset();
        std::uint64_t seed = static_cast<std::uint64_t>(options.frame) * 1000003u +
                             static_cast<std::uint64_t>(doc->width) * 65537u + static_cast<std::uint64_t>(doc->height);
        for (const auto& entry : doc->palette.entries)
            for (const std::uint8_t c : entry.rgb) seed = seed * 31u + c;
        thumbStamps_.clear();
        for (const ImageLayerRow& r : m.layer_rows())
            if (const Json* json = m.layer_json(r.path))
                thumbStamps_[r.path] =
                    image_layer_stamp(*json, options.projectDir, seed) + thumbBumps_[r.path] * 0x100000001b3ull;
        const std::lock_guard<std::mutex> lock(thumbSource_->mutex);
        thumbSource_->doc = std::move(doc);
        thumbSource_->shell = std::move(shell);
        thumbSource_->options = std::move(options);
    }

    {
        NodeDesc d;
        d.kind = "box";
        d.layout = line_of();
        ui.open("head", d);
        words(ui, "title", "editor.image.layers.title"_k, false);
        ui.spacer("gap", 1.0f);
        const std::string addId = ui.child_id("add");
        toolui::ButtonProps add =
            button_of("editor.image.layers.add"_k, "editor.image.layers.addTip"_k, editable, playing_reason());
        add.icon = toolui::Icon::Add;
        add.compactable = true;
        if (push(ui, nodes_, "add", "img:layer:add", add)) addMenu_ = addMenu_ == "layer" ? "" : "layer";
        if (push(ui, nodes_, "duplicate", "img:layer:duplicate",
                 bare(toolui::Icon::Duplicate, "editor.image.layers.duplicate"_k, "editor.image.layers.duplicateTip"_k,
                      editable && have, editable ? Text("editor.image.layers.selectFirst"_k) : playing_reason())))
            host.edited(m.duplicate_layer(selected));
        if (push(ui, nodes_, "remove", "img:layer:remove",
                 bare(toolui::Icon::Delete, "editor.image.layers.remove"_k, "editor.image.layers.removeTip"_k,
                      editable && have, editable ? Text("editor.image.layers.selectFirst"_k) : playing_reason())))
            host.edited(m.remove_layer(selected));
        if (addMenu_ == "layer" && editable) {
            toolui::PopoverProps p;
            p.name = "editor.image.layers.add"_k;
            p.anchor = addId;
            const toolui::PopoverResult r = toolui::popover(ui, "add-menu", p, [&] {
                static const char* const kKinds[] = {"pixels", "indexed", "fill",      "gradient",
                                                     "text",   "group",   "adjustment"};
                for (const char* kind : kKinds) {
                    if (push(ui, nodes_, kind, std::string("img:layer:add:") + kind, button_of(literal_text(kind)))) {
                        host.edited(m.add_layer(kind));
                        addMenu_.clear();
                    }
                }
                dim(ui, "more", "editor.image.layers.more"_k);
            });
            if (r.closed) addMenu_.clear();
        }
        ui.close();
    }
    provider_buttons(ui, host);

    tree_->read(m);
    // The tree's selection and open groups are the model's.
    const std::string now = m.selected_layer();
    if (layerSelection_.size() != (now.empty() ? 0u : 1u) || (!now.empty() && !layerSelection_.contains(now))) {
        layerSelection_.clear();
        if (!now.empty()) layerSelection_.select(now);
    }
    std::vector<std::pair<std::string, bool>> groups;
    for (const auto& [key, e] : tree_->entries) {
        if (key.empty() || !e.group) continue;
        groups.emplace_back(key, m.is_open(key));
        openGroups_.set(key, groups.back().second, true);
    }

    std::function<void()> act;  // an edit reloads the document: it waits for the rows to be declared
    const std::string treeId = ui.child_id("tree");
    const float scale = std::max(0.1f, ui.scale());
    const float panelH = ui.last_rect(root_).h / scale;

    toolui::TreeProps tree;
    tree.name = "editor.image.layers.title"_k;
    tree.model = tree_.get();
    tree.selection = &layerSelection_;
    tree.open = &openGroups_;
    tree.startOpen = true;
    tree.multiple = false;
    tree.renamable = editable;
    tree.placeholder = "editor.image.layers.none"_k;
    tree.layout.height = panelH > 0.0f ? std::clamp(panelH * 0.4f, 120.0f, 400.0f) : 200.0f;
    tree.layout.shrink = 0.0f;
    tree.content = [&](Ui& u, const toolui::RowInfo& row) {
        const ImageLayer* l = m.layer(row.key);
        if (!l) return;
        const std::string key = row.key, name = l->name;
        const bool visible = l->visible;
        const std::string id = u.child_id("thumb");
        track("img:layer:" + name, toolui::view_row_id(treeId, key));
        if (l->kind == ImageLayerKind::Group)
            track("img:layer:" + name + ":open", toolui::view_row_id(treeId, key) + "/twist");
        if (push(u, nodes_, "eye", "img:layer:" + name + ":visible",
                 bare(visible ? toolui::Icon::Eye : toolui::Icon::EyeOff,
                      visible ? Text("editor.image.layers.hide"_k) : Text("editor.image.layers.show"_k),
                      "editor.image.layers.eyeTip"_k, editable, playing_reason())))
            act = [&host, &m, key, visible] {
                host.edited(
                    m.set_layer(key, Json::object({{"visible", !visible}}), visible ? "Hide layer" : "Show layer"));
            };
        dim(u, "kind", literal_text(badge_of(l->kind)), kBadge);

        const Rect before = u.last_rect(id);
        const float px = before.w > 0.0f ? before.w : std::round(kThumb * u.scale());
        const ThumbnailPicture* t = thumbs_.get(key, thumbStamps_[key], static_cast<int>(px));
        auto picture = std::make_shared<toolui::Canvas>();
        picture->width = px;
        picture->height = before.h > 0.0f ? before.h : px;
        const float cell = std::max(1.0f, std::round(5.0f * u.scale()));
        picture->checkers.push_back({{0, 0, picture->width, picture->height},
                                     cell,
                                     u.theme().color(toolui::ColorRole::CheckerA),
                                     u.theme().color(toolui::ColorRole::CheckerB)});
        if (t && t->width > 0 && t->height > 0) {
            const float f = std::min(picture->width / static_cast<float>(t->width),
                                     picture->height / static_cast<float>(t->height));
            const float w = static_cast<float>(t->width) * f, h = static_cast<float>(t->height) * f;
            picture->images.push_back({{(picture->width - w) * 0.5f, (picture->height - h) * 0.5f, w, h}, t->view});
        }
        NodeDesc thumb;
        thumb.kind = "canvas";
        thumb.role = toolui::Role::Image;
        thumb.name = literal_text(name);
        thumb.layout = sized(kThumb);
        thumb.layout.height = kThumb;
        thumb.layout.shrink = 0.0f;
        thumb.layout.alignSelf = toolui::Align::Center;
        thumb.canvas = std::move(picture);
        u.leaf("thumb", thumb);

        std::string label = name;
        if (l->opacity < 0.999f) label += std::format("  {}%", static_cast<int>(std::lround(l->opacity * 100)));
        if (l->blend != ImageBlend::Normal) label += std::string("  ") + image_blend_name(l->blend);
        if (l->clip) label += "  clip";
        toolui::LabelProps p;
        p.text = literal_text(label);
        p.dim = !visible;
        p.layout = growing();
        toolui::label(u, "name", p);
    };
    tree.tail = [&](Ui& u, const toolui::RowInfo& row) {
        const ImageLayer* l = m.layer(row.key);
        if (!l) return;
        const std::string key = row.key;
        const bool locked = m.is_locked(key);
        if (push(u, nodes_, "lock", "img:layer:" + l->name + ":lock",
                 bare(locked ? toolui::Icon::Lock : toolui::Icon::Unlock,
                      locked ? Text("editor.image.layers.unlock"_k) : Text("editor.image.layers.lock"_k),
                      "editor.image.layers.lockTip"_k)))
            m.set_locked(key, !locked);
    };
    if (editable) {
        tree.drag = [&](const std::vector<std::string>& keys) -> std::optional<toolui::DragData> {
            if (keys.empty()) return std::nullopt;
            toolui::DragData data;
            data.kind = "imageLayer";
            data.data = keys.front();
            data.label = tree_->text(keys.front());
            return data;
        };
        tree.accept = [](const toolui::DragData& data, const toolui::DropPlace& place) {
            if (data.kind != "imageLayer" || !data.data.is_string()) return toolui::drop_refuse();
            const std::string source = data.data.get<std::string>();
            if (place.key == source || place.key.starts_with(source + "/"))
                return toolui::drop_refuse("editor.image.layers.intoItself"_k);
            return toolui::drop_accept();
        };
        tree.dropsInto = [this](const std::string& key) {
            const Tree::Entry* e = tree_->at(key);
            return e && e->group;
        };
    }
    const toolui::ListResult result = toolui::tree(ui, "tree", tree);
    if (!result.renameField.empty()) track("img:layer:rename", result.renameField);

    for (const auto& [key, was] : groups) {
        const bool open = openGroups_.open(key, true);
        if (open != was) m.set_open(key, open);
    }
    if (layerSelection_.size() == 1 && !layerSelection_.contains(now)) {
        const std::string picked = *layerSelection_.keys.begin();
        m.select_layer(picked);
        if (view_.tool == ImageTool::Transform) m.cancel_transform();
        ui.invalidate();
    }
    if (act) act();
    if (result.renamed && !result.renamed->value.empty() && result.renamed->value != tree_->text(result.renamed->key))
        host.edited(m.rename_layer(result.renamed->key, result.renamed->value));
    if (result.dropped && result.dropped->data.data.is_string()) {
        // The paths count from the bottom; the rows show the top first.
        const std::string source = result.dropped->data.data.get<std::string>();
        const toolui::DropPlace& place = result.dropped->place;
        std::vector<int> from = index_path(source), to = index_path(place.key);
        if (!from.empty()) {
            const std::string fromParent = joined(from, from.size() - 1);
            std::string parent;
            int index = 0;
            if (to.empty()) {  // under the last row: the bottom of the document
                index = 0;
            } else if (place.side == toolui::DropSide::Into) {  // on top of the group
                parent = place.key;
                const Tree::Entry* e = tree_->at(place.key);
                index = e ? static_cast<int>(e->children.size()) : 0;
                if (fromParent == place.key) index = std::max(0, index - 1);
            } else {
                parent = joined(to, to.size() - 1);
                int at = to.back();
                if (fromParent == parent && from.back() < at) --at;  // the layer leaves its place first
                index = place.side == toolui::DropSide::Before ? at + 1 : at;
            }
            host.edited(m.move_layer(source, parent, index));
        }
    }
}

// ------------------------------------------------------------------------------------------------------------- art tools --
void ImagePanel::art_tools(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    toolui::SectionProps head;
    head.name = "editor.image.art.title"_k;
    head.tooltip = "editor.image.art.tip"_k;
    head.open = view_.artOpen;
    head.layout.shrink = 0.0f;
    track("img:art", ui.child_id("art") + "/header");
    const toolui::SectionResult section = toolui::section_begin(ui, "art", head);
    if (section.changed) view_.artOpen = section.open;
    if (section.open) {
        const bool editable = host.editable && m.valid();
        const bool haveLayer = m.layer(m.selected_layer()) != nullptr;
        const bool animated = m.animated();
        const bool usable = editable && haveLayer;
        const Json options = Json::object({{"minCell", view_.gridMinCell},
                                           {"maxCell", view_.gridMaxCell},
                                           {"minConfidence", static_cast<double>(view_.gridMinConfidence)}});
        // The grid shown belongs to the layer and the options it was found with.
        const std::string key =
            m.path() + "|" + m.selected_layer() + "|" + std::to_string(m.doc_revision()) + "|" + options.dump();
        const auto done = [&](const ImageEditOutcome& out) {
            host.edited(out);
            view_.artError = out.ok ? std::string() : out.error;
        };
        const auto button = [&](const char* id, const char* test, Text name, Text tip, bool on, Text why) {
            return push(ui, nodes_, id, test, button_of(std::move(name), std::move(tip), on, std::move(why)));
        };
        dim(ui, "on", "editor.image.art.onLayer"_k);
        {
            NodeDesc d;
            d.kind = "box";
            d.layout = line_of();
            d.layout.wrap = true;
            ui.open("grid-row", d);
            if (button("detect", "img:art:detect", "editor.image.art.detect"_k, "editor.image.art.detectTip"_k, usable,
                       art_why(editable, haveLayer, false))) {
                view_.grid = m.detect_pixel_grid(options);
                view_.gridKey = key;
                view_.artError.clear();
                ui.invalidate();
            }
            if (button("pixel", "img:art:pixelart", "editor.image.art.pixelart"_k, "editor.image.art.pixelartTip"_k,
                       usable, art_why(editable, haveLayer, false)))
                done(m.to_pixel_art_auto(options));
            const std::string optionsId = ui.child_id("options");
            if (push(ui, nodes_, "options", "img:art:options",
                     bare(toolui::Icon::Settings, "editor.image.art.options"_k, "editor.image.art.optionsTip"_k)))
                addMenu_ = addMenu_ == "grid" ? "" : "grid";
            if (addMenu_ == "grid") {
                toolui::PopoverProps p;
                p.name = "editor.image.art.options"_k;
                p.anchor = optionsId;
                const toolui::PopoverResult r = toolui::popover(ui, "options-pop", p, [&] {
                    words(ui, "title", "editor.image.art.options"_k, false);
                    const auto cells = [&](const char* id, const char* test, Text name, int value, int least) {
                        NodeDesc row;
                        row.kind = "box";
                        row.layout = line_of();
                        ui.open(id, row);
                        dim(ui, "label", name, 90.0f);
                        track(test, ui.child_id("value"));
                        const toolui::NumberFieldResult n = number(ui, "value", name, value, least, 4096, 80.0f, 0);
                        ui.close();
                        return n.changed ? static_cast<int>(std::clamp(n.value, double(least), 4096.0)) : value;
                    };
                    view_.gridMinCell =
                        cells("min", "img:art:mincell", "editor.image.art.smallest"_k, view_.gridMinCell, 2);
                    view_.gridMaxCell =
                        std::max(view_.gridMinCell, cells("max", "img:art:maxcell", "editor.image.art.largest"_k,
                                                          view_.gridMaxCell, view_.gridMinCell));
                    NodeDesc row;
                    row.kind = "box";
                    row.layout = line_of();
                    ui.open("confidence", row);
                    track("img:art:confidence", ui.child_id("value"));
                    view_.gridMinConfidence = static_cast<float>(slid(ui, "value", "editor.image.art.confidence"_k,
                                                                      view_.gridMinConfidence, 0.0, 1.0, 0.0, 120.0f));
                    ui.close();
                    dim(ui, "help", "editor.image.art.confidenceTip"_k);
                });
                if (r.closed) addMenu_.clear();
            }
            ui.close();
        }
        {
            NodeDesc d;
            d.kind = "box";
            d.layout = line_of();
            d.layout.wrap = true;
            ui.open("edge-row", d);
            const bool one = usable && !animated;
            if (button("clean", "img:art:clean", "editor.image.art.clean"_k,
                       animated ? Text("editor.image.art.cleanAnimated"_k) : Text("editor.image.art.cleanTip"_k), one,
                       art_why(editable, haveLayer, animated)))
                done(m.clean_layer_edges());
            if (button("background", "img:art:background", "editor.image.art.background"_k,
                       animated ? Text("editor.image.art.backgroundAnimated"_k)
                                : Text("editor.image.art.backgroundTip"_k),
                       one, art_why(editable, haveLayer, animated)))
                done(m.remove_layer_background());
            if (button("check", "img:art:check", "editor.image.art.check"_k, "editor.image.art.checkTip"_k, m.valid(),
                       "editor.image.invalidShort"_k)) {
                const Json bake = Json::object({{"path", m.path()}, {"onlyIfNeeded", true}});
                const CommandResult r = host.command("image.bake", bake);
                if (r.ok)
                    open_art_check(image_document_output(m.doc(), m.path()), host);
                else
                    view_.artError = "Check art: could not bake the picture first: " + command_error_text(r.error);
                ui.invalidate();
            }
            ui.close();
        }
        if (view_.gridKey == key) {
            const ImageModel::PixelGridInfo& g = view_.grid;
            if (g.found) {
                track("img:art:grid", ui.child_id("found"));
                words(ui, "found",
                      Text("editor.image.art.grid"_k, Json::object({{"w", std::format("{:.4g}", g.cellWidth)},
                                                                    {"h", std::format("{:.4g}", g.cellHeight)},
                                                                    {"x", std::format("{:.4g}", g.offsetX)},
                                                                    {"y", std::format("{:.4g}", g.offsetY)},
                                                                    {"columns", g.columns},
                                                                    {"rows", g.rows},
                                                                    {"confidence", std::format("{:.2f}", g.confidence)},
                                                                    {"method", g.method}})),
                      true);
                const bool palette = !m.palette().entries.empty();
                if (button("snap", "img:art:snap", "editor.image.art.snap"_k,
                           palette ? Text("editor.image.art.snapTip"_k) : Text("editor.image.art.noPalette"_k),
                           editable && palette, editable ? Text("editor.image.art.noPalette"_k) : playing_reason()))
                    done(m.to_pixel_art_auto(options));
            } else {
                track("img:art:nogrid", ui.child_id("nogrid"));
                words(ui, "nogrid", "editor.image.art.noGrid"_k, false);
                words(ui, "why", literal_text(g.error), true, true);
            }
        }
        if (!view_.artError.empty()) {
            toolui::LabelProps p;
            p.text = literal_text(view_.artError);
            p.wrap = true;
            track("img:art:error", ui.child_id("error"));
            toolui::label(ui, "error", p);
        }
    }
    toolui::section_end(ui, section);
}

// --------------------------------------------------------------------------------------------------------------- terrain --
void ImagePanel::terrain(Ui& ui, const ImageHost& host) {
    if (!host.model->tileset_layer()) return;
    toolui::SectionProps head;
    head.name = "editor.image.terrain.title"_k;
    head.open = view_.terrainOpen;
    head.layout.shrink = 0.0f;
    track("img:terrain", ui.child_id("terrain") + "/header");
    const toolui::SectionResult section = toolui::section_begin(ui, "terrain", head);
    if (section.changed) {
        view_.terrainOpen = section.open;
        ui.invalidate();
    }
    if (section.open) {
        if (terrainW_ <= 0 || terrainH_ <= 0) {
            words(ui, "none", "editor.image.terrain.none"_k, true, true);
        } else {
            const float scale = std::max(0.1f, ui.scale());
            const std::string id = ui.child_id("sheet");
            const Rect before = ui.last_rect(id);
            const float side = ui.last_rect(root_).w / scale;
            const float room = before.w > 0.0f ? before.w : std::clamp(side * 0.34f, 200.0f, 270.0f) * scale;
            float f = room / static_cast<float>(terrainW_);
            if (f >= 1.0f) f = std::floor(f);
            const float w = std::floor(static_cast<float>(terrainW_) * f),
                        h = std::floor(static_cast<float>(terrainH_) * f);
            auto picture = std::make_shared<toolui::Canvas>();
            picture->width = before.w > 0.0f ? before.w : w;
            picture->height = before.h > 0.0f ? before.h : h;
            const Color back = ui.theme().color(toolui::ColorRole::Sunken);
            picture->checkers.push_back({{0, 0, w, h}, std::max(w, h) + 1.0f, back, back});
            std::vector<ImagePicture::Piece> pieces;
            terrainPicture_.pieces({0, 0, terrainPicture_.width(), terrainPicture_.height()}, pieces);
            const float k = w / static_cast<float>(std::max(1, terrainPicture_.width()));
            for (const ImagePicture::Piece& p : pieces)
                picture->images.push_back({{static_cast<float>(p.rect.x) * k, static_cast<float>(p.rect.y) * k,
                                            static_cast<float>(p.rect.w) * k, static_cast<float>(p.rect.h) * k},
                                           p.view,
                                           {p.u0, p.v0},
                                           {p.u1, p.v1},
                                           true});
            NodeDesc d;
            d.kind = "canvas";
            d.role = toolui::Role::Image;
            d.name = "editor.image.terrain.title"_k;
            d.layout.height = h / scale;
            d.layout.shrink = 0.0f;
            d.canvas = std::move(picture);
            ui.leaf("sheet", d);
            words(ui, "note", "editor.image.terrain.note"_k, true, true);
        }
    }
    toolui::section_end(ui, section);
}

// ------------------------------------------------------------------------------------------------------------- inspector --
void ImagePanel::inspector(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    const std::string path = m.selected_layer();
    const std::string mine = m.path() + "|" + path + "|";
    // A drag whose field went away (another layer was selected) is kept as it was left.
    if (!previewing_.empty() && !previewing_.starts_with(mine)) {
        if (m.previewing()) host.edited(m.commit_preview());
        previewing_.clear();
        jsonDraft_.clear();
    }
    const ImageLayer* found = m.layer(path);
    if (!found) {
        words(ui, "no-layer", "editor.image.insp.none"_k, true, true);
        return;
    }
    // A copy: every edit below reloads the document, which frees the layers.
    const ImageLayer layer = *found;

    NodeDesc box;
    box.kind = "box";
    box.role = toolui::Role::Group;
    box.name = "editor.image.insp.title"_k;
    box.layout = column_of();
    box.enabled = host.editable;
    box.reason = playing_reason();
    ui.open("insp", box);
    words(ui, "name",
          literal_text((layer.name.empty() ? std::string("(unnamed)") : layer.name) + "  (" +
                       image_layer_kind_name(layer.kind) + ")"),
          false);
    const auto set = [&](const char* key, const Json& value, const char* label) {
        host.edited(m.set_layer(path, Json::object({{key, value}}), label));
    };
    const auto row = [&](const char* id, const Text& name, auto&& control) {
        NodeDesc d;
        d.kind = "box";
        d.layout = line_of();
        ui.open(id, d);
        dim(ui, "label", name, kLabel);
        control();
        ui.close();
    };
    // What a drag or a typed field shows at once, and is one Undo step when it ends.
    const auto preview = [&](const char* field, const Json& fields, bool changed, bool committed, bool cancelled,
                             const char* label = nullptr) {
        if (cancelled) {
            m.cancel_preview();
            previewing_.clear();
            return;
        }
        if (changed) {
            m.preview_layer(path, fields);
            previewing_ = mine + field;
        }
        if (committed && previewing_ == mine + field) {
            host.edited(label ? m.commit_preview(label) : m.commit_preview());
            previewing_.clear();
        }
    };
    const auto slide = [&](const char* field, Text name, double value, double min, double max, int decimals,
                           std::string unit, auto&& fields, const char* label = nullptr) {
        row(field, name, [&] {
            toolui::SliderProps p;
            p.name = name;
            p.value = value;
            p.min = min;
            p.max = max;
            p.step = decimals == 0 ? 1.0 : 0.0;
            p.decimals = decimals;
            p.unit = unit;
            p.layout = growing();
            track(std::string("img:insp:") + field, ui.child_id("value"));
            const toolui::NumberFieldResult r = toolui::slider(ui, "value", p);
            preview(field, fields(r.value), r.changed, r.committed, r.cancelled, label);
        });
    };

    {
        NodeDesc d;
        d.kind = "box";
        d.layout = line_of();
        d.layout.wrap = true;
        ui.open("flags", d);
        track("img:insp:visible", ui.child_id("visible"));
        const bool visible = tick(ui, "visible", "editor.image.insp.visible"_k, {}, layer.visible);
        track("img:insp:clip", ui.child_id("clip"));
        const bool clip = tick(ui, "clip", "editor.image.insp.clip"_k, "editor.image.insp.clipTip"_k, layer.clip);
        ui.close();
        if (visible != layer.visible) set("visible", visible, visible ? "Show layer" : "Hide layer");
        if (clip != layer.clip) set("clip", clip, "Change clipping");
    }
    slide("opacity", "editor.image.opacity"_k, layer.opacity, 0.0, 1.0, 2, {},
          [](double v) { return Json::object({{"opacity", static_cast<float>(v)}}); });
    row("blend", "editor.image.insp.blend"_k, [&] {
        std::vector<toolui::DropOption> options;
        for (const std::string& n : image_blend_names()) options.push_back({n, literal_text(n)});
        toolui::DropDownProps p;
        p.name = "editor.image.insp.blend"_k;
        p.options = options;
        p.value = image_blend_name(layer.blend);
        p.layout = growing();
        track("img:insp:blend", ui.child_id("value"));
        const toolui::DropDownResult r = toolui::drop_down(ui, "value", p);
        if (r.changed) set("blend", r.value, "Change blend mode");
    });
    const double across = std::max(1, m.width()), down = std::max(1, m.height());
    slide("x", "editor.image.insp.x"_k, layer.x, -across, across, 0, {},
          [](double v) { return Json::object({{"x", static_cast<int>(std::lround(std::clamp(v, -1e6, 1e6)))}}); });
    slide("y", "editor.image.insp.y"_k, layer.y, -down, down, 0, {},
          [](double v) { return Json::object({{"y", static_cast<int>(std::lround(std::clamp(v, -1e6, 1e6)))}}); });

    if (layer.kind == ImageLayerKind::Fill || layer.kind == ImageLayerKind::Text) {
        row("color", "editor.image.colour"_k, [&] {
            toolui::ColorFieldProps p;
            p.name = "editor.image.colour"_k;
            p.value = layer.color;
            p.dropper = host.dropper;
            p.layout = growing();
            track("img:insp:color", ui.child_id("value"));
            const toolui::ColorFieldResult r = toolui::color_field(ui, "value", p);
            preview("color", Json::object({{"color", hex_of(r.value)}}), r.changed, r.committed, r.cancelled);
        });
    }
    if (layer.kind == ImageLayerKind::Text) {
        row("text", "editor.image.insp.text"_k, [&] {
            toolui::TextFieldProps p;
            p.name = "editor.image.insp.text"_k;
            p.value = layer.text;
            p.layout = growing();
            track("img:insp:text", ui.child_id("value"));
            const toolui::TextFieldResult r = toolui::text_field(ui, "value", p);
            preview("text", Json::object({{"text", r.value}}), r.changed, r.committed, r.cancelled, "Change text");
        });
        slide("size", "editor.image.size"_k, layer.size, 4.0, 256.0, 0, "px",
              [](double v) { return Json::object({{"size", static_cast<float>(v)}}); });
    }
    if (layer.kind == ImageLayerKind::Gradient) {
        slide("angle", "editor.image.insp.angle"_k, layer.gradient.angle, 0.0, 360.0, 0, "deg",
              [](double v) { return Json::object({{"gradient", Json::object({{"angle", static_cast<float>(v)}})}}); });
        words(ui, "stops",
              Text("editor.image.insp.stops"_k, Json::object({{"n", static_cast<int>(layer.gradient.stops.size())}})),
              true, true);
    }
    if (layer.kind == ImageLayerKind::Pixels || layer.kind == ImageLayerKind::Indexed) {
        if (layer.hasCels)
            words(ui, "source", Text("editor.image.insp.cels"_k, Json::object({{"source", layer.source}})), true, true);
        else if (!layer.source.empty())
            words(ui, "source", literal_text(layer.source), true, true);
    }
    if (layer.kind == ImageLayerKind::Svg) {
        words(ui, "source", layer.source.empty() ? Text("editor.image.insp.inlineSvg"_k) : literal_text(layer.source),
              true, true);
        if (push(ui, nodes_, "vector", "img:insp:edit_vector",
                 button_of("editor.image.insp.editVector"_k, "editor.image.insp.editVectorTip"_k, host.editable,
                           playing_reason())) &&
            host.editVector)
            host.editVector(m.path(), path);
    }
    if (!layer.masks.empty())
        words(ui, "masks",
              Text("editor.image.insp.masks"_k, Json::object({{"n", static_cast<int>(layer.masks.size())}})), true,
              true);
    operations(ui, host, false);
    operations(ui, host, true);
    ui.close();
}

// Adjustments (colour operations) or effects (footprint operations) of the selected layer, each with the fields of
// its type. A drag shows the result live and is one Undo step when it ends.
void ImagePanel::operations(Ui& ui, const ImageHost& host, bool effect) {
    ImageModel& m = *host.model;
    const std::string path = m.selected_layer();
    const ImageLayer* layer = m.layer(path);
    if (!layer) return;
    // A copy: adding, moving and removing reload the document.
    const std::vector<Json> list = effect ? layer->effects : layer->adjustments;
    const std::string mine = m.path() + "|" + path + "|";
    const Text title = effect ? Text("editor.image.ops.effects"_k) : Text("editor.image.ops.adjustments"_k);
    const std::string area = effect ? "effect" : "op";

    NodeDesc group;
    group.kind = "box";
    group.role = toolui::Role::Group;
    group.name = title;
    group.layout = column_of();
    ui.open(effect ? "effects" : "adjustments", group);
    {
        NodeDesc d;
        d.kind = "box";
        d.layout = line_of();
        ui.open("head", d);
        words(ui, "title", title, false);
        ui.spacer("gap", 1.0f);
        const std::string addId = ui.child_id("add");
        toolui::ButtonProps add = button_of("editor.image.layers.add"_k, "editor.image.ops.addTip"_k);
        add.icon = toolui::Icon::Add;
        add.compactable = true;
        if (push(ui, nodes_, "add", "img:" + area + ":add", add)) addMenu_ = addMenu_ == area ? "" : area;
        if (addMenu_ == area && host.editable) {
            toolui::PopoverProps p;
            p.name = title;
            p.anchor = addId;
            const toolui::PopoverResult r = toolui::popover(ui, "add-menu", p, [&] {
                for (const ImageOpInfo& t : effect ? image_effect_types() : image_adjustment_types()) {
                    if (push(ui, nodes_, t.name, "img:" + area + ":add:" + t.name,
                             button_of(literal_text(t.name), literal_text(t.description)))) {
                        host.edited(m.add_operation(path, effect, t.name));
                        view_.selectedOp = static_cast<int>(list.size());
                        view_.selectedOpEffect = effect;
                        addMenu_.clear();
                    }
                }
            });
            if (r.closed) addMenu_.clear();
        }
        ui.close();
    }
    const int count = static_cast<int>(list.size());
    for (int i = 0; i < count; ++i) {
        const Json& op = list[static_cast<std::size_t>(i)];
        const std::string type =
            op.is_object() && op.contains("type") && op["type"].is_string() ? op["type"].get<std::string>() : "?";
        const bool open = view_.selectedOp == i && view_.selectedOpEffect == effect;
        const std::string test = "img:" + area + ":" + std::to_string(i);
        NodeDesc item;
        item.kind = "box";
        item.layout = column_of();
        ui.open(std::to_string(i), item);
        {
            NodeDesc d;
            d.kind = "box";
            d.layout = line_of();
            ui.open("row", d);
            toolui::ButtonProps head = button_of(literal_text(type), open ? Text("editor.image.ops.close"_k)
                                                                          : Text("editor.image.ops.open"_k));
            head.icon = open ? toolui::Icon::ChevronDown : toolui::Icon::ChevronRight;
            head.layout = growing();
            if (push(ui, nodes_, "head", test, head)) {
                view_.selectedOp = open ? -1 : i;
                view_.selectedOpEffect = effect;
                ui.invalidate();
            }
            const bool up = push(ui, nodes_, "up", test + ":up",
                                 bare(toolui::Icon::ChevronUp, "editor.image.ops.up"_k, "editor.image.ops.upTip"_k,
                                      i > 0, "editor.image.ops.first"_k));
            const bool down = push(ui, nodes_, "down", test + ":down",
                                   bare(toolui::Icon::ChevronDown, "editor.image.ops.down"_k,
                                        "editor.image.ops.downTip"_k, i + 1 < count, "editor.image.ops.last"_k));
            const bool remove =
                push(ui, nodes_, "remove", test + ":remove",
                     bare(toolui::Icon::Close, "editor.image.ops.remove"_k, "editor.image.ops.removeTip"_k));
            ui.close();
            if (up || down || remove) {
                if (up) host.edited(m.move_operation(path, effect, i, i - 1));
                if (down) host.edited(m.move_operation(path, effect, i, i + 1));
                if (remove) {
                    host.edited(m.remove_operation(path, effect, i));
                    view_.selectedOp = -1;
                }
                ui.invalidate();
                ui.close();
                break;  // the list is another one now
            }
        }
        if (open) {
            const char* help = type == "cleanEdges"         ? "image.clean_edges"
                               : type == "removeBackground" ? "image.remove_background"
                                                            : nullptr;
            for (const ImageOpField& f : image_op_fields(type, effect)) {
                const Json* cur = op.is_object() && op.contains(f.key) ? &op[f.key] : nullptr;
                const std::string field = area + std::to_string(i) + "|" + f.key;
                const std::string name = "img:field:" + f.key;
                Text tip;
                if (effect && help && host.help) {
                    const std::string said =
                        host.help(help, type == "removeBackground" && f.key == "color" ? "colour" : f.key);
                    if (!said.empty()) tip = literal_text(said);
                }
                const auto preview = [&](const Json& value) {
                    m.preview_operation(path, effect, i, Json::object({{f.key, value}}));
                    previewing_ = mine + field;
                };
                const auto commit = [&] {
                    if (previewing_ != mine + field) return;
                    host.edited(m.commit_operation_preview(std::string("Change ") + type));
                    previewing_.clear();
                };
                const auto ended = [&](bool committed, bool cancelled) {
                    if (cancelled) {
                        m.cancel_preview();
                        previewing_.clear();
                    } else if (committed) {
                        commit();
                    }
                };
                NodeDesc d;
                d.kind = "box";
                d.layout = line_of();
                ui.open("f:" + f.key, d);
                if (f.kind != ImageOpField::Kind::Bool) dim(ui, "label", literal_text(f.label), kLabel);
                switch (f.kind) {
                    case ImageOpField::Kind::Number:
                    case ImageOpField::Kind::Int: {
                        const bool whole = f.kind == ImageOpField::Kind::Int;
                        toolui::SliderProps p;
                        p.name = literal_text(f.label);
                        p.value = cur && cur->is_number() ? cur->get<double>() : f.def;
                        p.min = f.min;
                        p.max = f.max;
                        p.step = whole ? 1.0 : 0.0;
                        p.decimals = whole ? 0 : 2;
                        p.tooltip = tip;
                        p.layout = growing();
                        track(name, ui.child_id("value"));
                        const toolui::NumberFieldResult r = toolui::slider(ui, "value", p);
                        if (r.changed) {
                            const double v = std::clamp(r.value, -1e9, 1e9);
                            preview(whole ? Json(static_cast<int>(std::lround(v))) : Json(static_cast<float>(v)));
                        }
                        ended(r.committed, r.cancelled);
                        break;
                    }
                    case ImageOpField::Kind::Bool: {
                        const bool now = cur && cur->is_boolean() ? cur->get<bool>() : f.def != 0;
                        track(name, ui.child_id("value"));
                        const bool next = tick(ui, "value", literal_text(f.label), tip, now);
                        if (next != now) {
                            preview(next);
                            commit();
                        }
                        break;
                    }
                    case ImageOpField::Kind::Choice: {
                        static const char* const kDefault = "(default)";
                        const std::string now = cur && cur->is_string() ? cur->get<std::string>() : f.defText;
                        std::vector<toolui::DropOption> options;
                        for (const std::string& o : f.options) {
                            if (o.empty())
                                options.push_back({kDefault, "editor.image.ops.default"_k});
                            else
                                options.push_back({o, literal_text(o)});
                        }
                        toolui::DropDownProps p;
                        p.name = literal_text(f.label);
                        p.options = options;
                        p.value = now.empty() ? kDefault : now;
                        p.tooltip = tip;
                        p.layout = growing();
                        track(name, ui.child_id("value"));
                        const toolui::DropDownResult r = toolui::drop_down(ui, "value", p);
                        if (r.changed) {
                            preview(r.value == kDefault ? Json(nullptr) : Json(r.value));
                            commit();
                        }
                        break;
                    }
                    case ImageOpField::Kind::Color: {
                        toolui::ColorFieldProps p;
                        p.name = literal_text(f.label);
                        p.value = color_of(cur, f.defText.empty() ? "#ffffff" : f.defText);
                        p.dropper = host.dropper;
                        p.tooltip = tip;
                        p.layout = growing();
                        track(name, ui.child_id("value"));
                        const toolui::ColorFieldResult r = toolui::color_field(ui, "value", p);
                        if (r.changed && !r.cancelled) preview(hex_of(r.value));
                        ended(r.committed, r.cancelled);
                        break;
                    }
                    case ImageOpField::Kind::Text: {
                        toolui::TextFieldProps p;
                        p.name = literal_text(f.label);
                        p.value = cur && cur->is_string() ? cur->get<std::string>() : f.defText;
                        p.tooltip = tip;
                        p.layout = growing();
                        track(name, ui.child_id("value"));
                        const toolui::TextFieldResult r = toolui::text_field(ui, "value", p);
                        if (r.changed && !r.cancelled) preview(r.value);
                        ended(r.committed, r.cancelled);
                        break;
                    }
                    case ImageOpField::Kind::Vec3: {
                        double v[3] = {f.def, f.def, f.def};
                        if (cur && cur->is_array())
                            for (std::size_t k = 0; k < 3 && k < cur->size(); ++k)
                                if ((*cur)[k].is_number()) v[k] = (*cur)[k].get<double>();
                        bool changed = false, committed = false, cancelled = false;
                        static const char* const kParts[3] = {"x", "y", "z"};
                        for (int k = 0; k < 3; ++k) {
                            toolui::NumberFieldProps p;
                            p.name = literal_text(f.label + " " + kParts[k]);
                            p.value = v[k];
                            p.min = f.min;
                            p.max = f.max;
                            p.decimals = 2;
                            p.tooltip = tip;
                            p.layout = growing();
                            if (k == 0) track(name, ui.child_id(kParts[k]));
                            const toolui::NumberFieldResult r = toolui::number_field(ui, kParts[k], p);
                            if (r.changed) v[k] = r.value;
                            changed |= r.changed;
                            committed |= r.committed;
                            cancelled |= r.cancelled;
                        }
                        if (changed && !cancelled)
                            preview(Json::array(
                                {static_cast<float>(v[0]), static_cast<float>(v[1]), static_cast<float>(v[2])}));
                        ended(committed, cancelled);
                        break;
                    }
                    case ImageOpField::Kind::Curve:
                    case ImageOpField::Kind::Stops: {
                        // Lists of points or colour stops, typed as JSON and shown once the text is a list.
                        const auto draft = jsonDraft_.find(mine + field);
                        toolui::TextFieldProps p;
                        p.name = literal_text(f.label);
                        p.value = draft != jsonDraft_.end() ? draft->second : cur ? cur->dump() : std::string("[]");
                        p.tooltip = f.kind == ImageOpField::Kind::Curve ? Text("editor.image.ops.curveTip"_k)
                                                                        : Text("editor.image.ops.stopsTip"_k);
                        p.layout = growing();
                        track(name, ui.child_id("value"));
                        const toolui::TextFieldResult r = toolui::text_field(ui, "value", p);
                        if (r.changed && !r.cancelled) {
                            jsonDraft_[mine + field] = r.value;
                            const Json parsed = Json::parse(r.value, nullptr, false);
                            if (!parsed.is_discarded() && parsed.is_array()) preview(parsed);
                        }
                        ended(r.committed, r.cancelled);
                        if (r.committed || r.cancelled) jsonDraft_.erase(mine + field);
                        break;
                    }
                }
                ui.close();
            }
        }
        ui.close();
    }
    if (list.empty()) words(ui, "none", "editor.image.ops.none"_k, false, true);
    ui.close();
}

// ------------------------------------------------------------------------------------------------------------- art check --
void ImagePanel::art_check(Ui& ui, const ImageHost& host) {
    if (!art_.open) return;
    NodeDesc box;
    box.kind = "box";
    box.role = toolui::Role::Group;
    box.name = "editor.image.check.title"_k;
    box.layout = column_of();
    ui.open("check", box);
    if (art_.focusNext) {
        // Its title goes to the top of the column, once the column has been laid out with it.
        std::string column = ui.child_id("");
        const std::size_t slash = column.rfind('/', column.size() >= 2 ? column.size() - 2 : 0);
        column = slash == std::string::npos ? std::string() : column.substr(0, slash);
        const Rect head = ui.last_rect(ui.child_id("head")), view = ui.last_rect(column);
        if (head.h > 0.0f && view.h > 0.0f) {
            Vec2 offset = ui.scroll_offset(column);
            offset.y = std::max(0.0f, offset.y + (head.y - view.y) / std::max(0.1f, ui.scale()));
            ui.set_scroll(column, offset);
            art_.focusNext = false;
        }
        ui.invalidate();
    }
    line(ui, "top");
    {
        NodeDesc d;
        d.kind = "box";
        d.layout = line_of();
        ui.open("head", d);
        words(ui, "title", "editor.image.check.title"_k, false);
        ui.spacer("gap", 1.0f);
        if (push(ui, nodes_, "close", "art:close",
                 bare(toolui::Icon::Close, "editor.image.check.close"_k, "editor.image.check.closeTip"_k))) {
            art_.open = false;
            ui.invalidate();
        }
        ui.close();
    }
    track("art:path", ui.child_id("path"));
    words(ui, "path", literal_text(art_.path), true);
    if (push(ui, nodes_, "again", "art:check",
             button_of("editor.image.check.again"_k, "editor.image.check.againTip"_k))) {
        art_.note.clear();
        art_check_run(art_, host.command);
        ui.invalidate();
    }
    if (art_.ran) {
        track("art:verdict", ui.child_id("verdict"));
        words(ui, "verdict",
              art_.verdict == "ok"     ? Text("editor.image.check.allFine"_k)
              : art_.verdict == "warn" ? Text("editor.image.check.warnings"_k)
                                       : Text("editor.image.check.problems"_k),
              false);
        words(ui, "counts",
              Text("editor.image.check.counts"_k,
                   Json::object({{"fail", art_.fail}, {"warn", art_.warn}, {"ok", art_.ok}})),
              true, true);
    }
    if (!art_.error.empty()) {
        track("art:error", ui.child_id("error"));
        words(ui, "error", literal_text(art_.error), true);
    }
    if (!art_.note.empty()) words(ui, "note", literal_text(art_.note), true);
    if (art_.ran && art_.rows.empty()) words(ui, "nothing", "editor.image.check.nothing"_k, true, true);
    for (std::size_t i = 0; i < art_.rows.size(); ++i) {
        const ArtCheckRow row = art_.rows[i];  // a copy: a fix replaces the rows
        NodeDesc d;
        d.kind = "box";
        d.layout = column_of(toolui::Space::X2);
        ui.open("rule-" + std::to_string(i), d);  // a rule may report more than once
        line(ui, "top");
        track("art:rule:" + row.rule, ui.child_id("head"));
        words(ui, "head",
              Text(row.verdict == "ok"     ? "editor.image.check.ok"_k
                   : row.verdict == "warn" ? "editor.image.check.warning"_k
                                           : "editor.image.check.error"_k,
                   Json::object({{"rule", row.rule}})),
              true);
        words(ui, "message", literal_text(row.message), true, true);
        bool fix = false;
        if (row.verdict != "ok") {
            if (row.hasFix)
                fix = push(ui, nodes_, "fix", "art:fix:" + row.rule,
                           button_of(literal_text(row.fixLabel),
                                     Text("editor.image.check.runs"_k,
                                          Json::object({{"command", row.fixCommand}, {"args", row.fixArgs.dump()}}))));
            else if (!row.hint.empty())
                words(ui, "hint", literal_text(row.hint), true, true);
        }
        ui.close();
        if (fix) {
            art_check_apply_fix(art_, i, host.command);
            ui.invalidate();
            break;  // the rows are new
        }
    }
    ui.close();
}

}  // namespace fa::editor
