#include "settings_window.h"

#include <algorithm>

#include "fa/toolui/theme.h"
#include "panel_parts.h"

namespace fa::editor {

using namespace toolui;

namespace {

constexpr float kNavWidth = 176.0f;
constexpr float kNarrowBelow = 640.0f;  // the window's width in logical units
constexpr double kLitSeconds = 1.6;

Layout column(Space gap) {
    Layout layout;
    layout.direction = Direction::Column;
    layout.gap = gap;
    return layout;
}

void box(Ui& ui, std::string_view key, const Layout& layout) {
    NodeDesc desc;
    desc.layout = layout;
    ui.open(key, desc);
}

TextKey group_title(SettingsArea group) {
    switch (group) {
        case SettingsArea::Project: return "editor.settings.group.project"_k;
        case SettingsArea::Computer: return "editor.settings.group.computer"_k;
        case SettingsArea::Editor: return "editor.settings.group.editor"_k;
        case SettingsArea::Ai: break;
    }
    return "editor.settings.group.ai"_k;
}

// Room over a section's title, so it belongs to what is under it and not to the row above.
void section_room(Ui& ui, std::string_view key) {
    NodeDesc desc;
    desc.layout.height = ui.theme().space(Space::X8);
    desc.layout.shrink = 0.0f;
    ui.leaf(std::string("room:") + std::string(key), desc);
}

// An entry of the list of pages: a row of a list, its name at the left, amber while it is the page shown.
bool page_entry(Ui& ui, std::string_view key, const Text& name, bool chosen, const Text& off) {
    const Response response = ui.response(ui.child_id(key));
    NodeDesc desc;
    desc.kind = "button";
    desc.role = Role::Toggle;
    desc.name = name;
    desc.value = chosen;
    desc.selected = chosen;
    desc.input.click = desc.input.focus = desc.input.hover = true;
    if (!off.empty()) {
        desc.enabled = false;
        desc.reason = off;
    }
    desc.layout.direction = Direction::Row;
    desc.layout.align = Align::Center;
    desc.layout.height = ui.theme().size(Size::Control);
    desc.layout.paddingX = Space::X8;
    desc.layout.shrink = 0.0f;
    desc.decor.skin = Skin::Row;
    desc.decor.ring = true;
    ui.open(key, desc);
    NodeDesc text;
    text.kind = "label";
    text.text = name;
    text.enabled = off.empty();
    text.layout.shrink = 1.0f;
    text.layout.minWidth = 0.0f;
    ui.leaf("text", text);
    ui.close();
    return response.clicks > 0;
}

// The first node under `from` that the keyboard can be on.
const Node* first_focusable(const Ui& ui, const Node& from) {
    for (NodeIndex child = from.firstChild; child != kNoNode; child = ui.node(child).nextSibling) {
        const Node& node = ui.node(child);
        if (node.input.focus && node.enabled) return &node;
        if (const Node* inside = first_focusable(ui, node)) return inside;
    }
    return nullptr;
}

}  // namespace

void SettingsWindow::set_page(std::string_view id, Body body, Body footer) {
    const SettingsPage* page = settings_page(id);
    if (!page) return;
    for (Page& known : pages_) {
        if (known.id == page->id) {
            known = {page->id, std::move(body), std::move(footer)};
            return;
        }
    }
    pages_.push_back({page->id, std::move(body), std::move(footer)});
}

const SettingsWindow::Page* SettingsWindow::body_of(std::string_view id) const {
    for (const Page& page : pages_)
        if (page.id == id) return &page;
    return nullptr;
}

void SettingsWindow::show(std::string_view page) {
    const SettingsPage* known = settings_page(page);
    if (!known) return;
    page_ = known->id;
    query_.clear();
    ++searchReset_;
    lit_.clear();
    reveal_.clear();
}

void SettingsWindow::set_hidden(std::string_view row, bool hidden) {
    const SettingsRow* known = settings_row(row);
    if (!known || hidden == (std::find(hidden_.begin(), hidden_.end(), known->id) != hidden_.end())) return;
    if (hidden)
        hidden_.push_back(known->id);
    else
        std::erase(hidden_, known->id);
    resultsMade_ = false;
}

std::vector<const SettingsRow*> SettingsWindow::found(const Strings& strings) const {
    std::vector<const SettingsRow*> rows = settings_search(strings, query_);
    std::erase_if(rows, [this](const SettingsRow* row) {
        return std::find(hidden_.begin(), hidden_.end(), row->id) != hidden_.end();
    });
    return rows;
}

void SettingsWindow::go_to(std::string_view row) {
    const SettingsRow* known = settings_row(row);
    if (!known) return;
    show(known->page);
    lit_ = known->id;
    reveal_ = known->id;
    revealTries_ = 0;
    litNew_ = true;
}

void SettingsWindow::forget() {
    query_.clear();
    lit_.clear();
    reveal_.clear();
    ++searchReset_;
}

std::string SettingsWindow::row_node(std::string_view row) const {
    for (const auto& [id, node] : rows_)
        if (id == row) return node;
    return {};
}

void SettingsWindow::drop_secrets(Ui& ui) {
    for (const std::string& id : secrets_) ui.forget_within(id);
    secrets_.clear();
}

void SettingsWindow::declare(Ui& ui) {
    reading_ = false;
    // Before the fields are declared again: what a build declared is not forgotten in it.
    std::erase_if(secrets_, [&](const std::string& id) {
        if (ui.response(id).focused) return false;
        ui.forget_within(id);
        return true;
    });
    nodes_.clear();
    rows_.clear();
    if (litNew_) {
        litNew_ = false;
        litUntil_ = ui.now() + kLitSeconds;
    }
    if (!lit_.empty()) {
        if (ui.now() >= litUntil_)
            lit_.clear();
        else
            ui.wake_in(litUntil_ - ui.now());
    }

    rootId_ = ui.child_id("settings");
    Layout root = panel_filling();
    root.gap = Space::X8;
    root.padding(Space::X8);
    box(ui, "settings", root);

    TextFieldProps search;
    search.name = "editor.settings.search"_k;
    search.value = query_;
    search.placeholder = "editor.settings.search"_k;
    search.search = true;
    search.reportsEdits = false;
    search.holdsEscape = !query_.empty();
    search.reset = searchReset_;
    search.layout.shrink = 0.0f;
    const TextFieldResult typed = text_field(ui, "search", search);
    mark("set:search", ui.child_id("search"));
    if (typed.cancelled) {
        query_.clear();
        ++searchReset_;
    } else {
        query_ = typed.value;
    }
    if (typed.submitted && !query_.empty()) {
        const std::vector<const SettingsRow*> rows = found(ui.strings());
        if (!rows.empty()) {
            go_to(rows.front()->id);
            ui.invalidate();
        }
    }

    if (narrow_) {
        std::vector<DropOption> options;
        options.reserve(pages_.size());
        for (const SettingsPage& page : settings_pages()) {
            if (!body_of(page.id)) continue;
            DropOption option;
            option.key = page.id;
            option.name = page.title;
            option.group = group_title(page.group);
            if (!project_ && needs_project(page)) {
                option.enabled = false;
                option.reason = "editor.settings.openFirst"_k;
            }
            options.push_back(std::move(option));
        }
        DropDownProps props;
        props.name = "editor.settings.pages"_k;
        props.options = options;
        props.value = page_;
        props.layout.shrink = 0.0f;
        const DropDownResult chosen = drop_down(ui, "pages", props);
        mark("set:pages", ui.child_id("pages"));
        if (chosen.changed && chosen.value != page_) show(chosen.value);
    }

    Layout split = panel_filling();
    split.direction = Direction::Row;
    split.gap = Space::X12;
    box(ui, "split", split);
    if (!narrow_) declare_nav(ui);
    Layout main = panel_filling();
    main.gap = Space::X8;
    box(ui, "main", main);
    if (query_.empty())
        declare_page(ui);
    else
        declare_results(ui);
    ui.close();  // main
    ui.close();  // split
    ui.close();  // settings
}

void SettingsWindow::declare_nav(Ui& ui) {
    ScrollAreaProps area;
    area.name = "editor.settings.pages"_k;
    area.layout = column(Space::X2);
    area.layout.width = kNavWidth;
    area.layout.shrink = 0.0f;
    area.layout.minHeight = 0.0f;
    scroll_area_begin(ui, "nav", area);
    std::optional<SettingsArea> group;
    for (const SettingsPage& page : settings_pages()) {
        if (!body_of(page.id)) continue;
        if (group != page.group) {
            if (group) section_room(ui, page.id);
            group = page.group;
            LabelProps title;
            title.text = group_title(page.group);
            title.dim = true;
            title.font = FontStep::Small;
            label(ui, std::string("group:") + std::string(page.id), title);
        }
        const std::string key = std::string("page:") + std::string(page.id);
        const Text off = !project_ && needs_project(page) ? Text("editor.settings.openFirst"_k) : Text();
        const bool pressed = page_entry(ui, key, page.title, page_ == page.id, off);
        mark(page.alias, ui.child_id(key));
        if (pressed) {
            show(page.id);
            ui.invalidate();
        }
    }
    scroll_area_end(ui);
}

void SettingsWindow::declare_results(Ui& ui) {
    if (!resultsMade_ || resultsFor_ != query_ || resultsGeneration_ != ui.strings().generation()) {
        resultsMade_ = true;
        resultsFor_ = query_;
        resultsGeneration_ = ui.strings().generation();
        results_.items.clear();
        for (const SettingsRow* row : found(ui.strings())) {
            const SettingsPage* page = settings_page(row->page);
            std::string text = ui.strings().resolve(row->name);
            if (page) text += "  -  " + std::string(ui.strings().resolve(page->title));
            results_.items.push_back({std::string(row->id), std::move(text), std::nullopt});
        }
        results_.changed();
        resultSelection_.clear();
    }
    ListProps props;
    props.name = "editor.settings.results"_k;
    props.model = &results_;
    props.selection = &resultSelection_;
    props.multiple = false;
    props.typeToFind = false;
    props.placeholder = "editor.settings.noResults"_k;
    props.layout = panel_filling();
    const ListResult picked = list(ui, "results", props);
    mark("set:results", ui.child_id("results"));
    std::string chosen;
    if (picked.activated)
        chosen = *picked.activated;
    else if (picked.clicked)
        chosen = resultSelection_.cursor;
    if (!chosen.empty()) {
        go_to(chosen);
        ui.invalidate();
    }
}

void SettingsWindow::declare_page(Ui& ui) {
    const Page* shown = body_of(page_);
    const SettingsPage* page = settings_page(page_);
    if (!shown || !page) return;
    // Copies: a body may show another page.
    const Body body = shown->body, footer = shown->footer;
    ScrollAreaProps area;
    area.name = page->title;
    area.layout = panel_filling();
    area.layout.gap = Space::X6;
    const std::string key = std::string("page:") + std::string(page->id);
    scroll_area_begin(ui, key, area);
    HeadingProps title;
    title.text = page->title;
    heading(ui, "title", title);
    SettingsForm form(ui, *this);
    if (!project_ && needs_project(*page)) {  // asked for by a search: nothing of it exists yet
        form.note("openFirst", "editor.settings.openFirst"_k);
        scroll_area_end(ui);
        return;
    }
    body(form);
    scroll_area_end(ui);
    if (!footer) return;
    separator(ui, "rule");
    Layout bottom = column(Space::X6);
    bottom.shrink = 0.0f;
    box(ui, "footer:" + std::string(page->id), bottom);
    footer(form);
    ui.close();
}

void SettingsWindow::after_layout(Ui& ui) {
    const float width = ui.last_rect(rootId_).w / std::max(ui.scale(), 0.01f);
    if (width > 0.0f && (width < kNarrowBelow) != narrow_) {
        narrow_ = !narrow_;
        ui.invalidate();
        return;
    }
    if (reveal_.empty() || reading_) return;
    const std::string node = row_node(reveal_);
    const Node* found = node.empty() ? nullptr : ui.find(node);
    if (!found || found->rect.h <= 0.0f) {
        // The page may need a build or two before the row is there (something it reads aside).
        if (++revealTries_ <= 3) {
            ui.invalidate();
            return;
        }
        // Another setting's value keeps it off the page: that one is shown, lit.
        const std::string_view by = settings_shown_by(reveal_);
        reveal_.clear();
        if (by.empty()) return;
        go_to(by);
        ui.invalidate();
        return;
    }
    reveal_.clear();
    if (ui.scroll_into_view(node)) ui.invalidate();
    if (const Node* control = first_focusable(ui, *found)) {
        ui.set_focus(std::string(control->id));
        ui.invalidate();
    }
}

// ---- A page's rows ---------------------------------------------------------------------------------------------------

FormRowProps SettingsForm::row_begin(std::string_view id, bool enabled, const Text& reason) {
    const SettingsRow* known = settings_row(id);
    open_row(id, {});
    FormRowProps props;
    if (known) {
        props.name = known->name;
        props.tooltip = known->doc;
    }
    props.enabled = enabled;
    props.reason = reason;
    if (!tip_.empty()) props.tooltip = std::move(tip_);
    tip_ = {};
    form_row_begin(ui, "f", props);
    return props;
}

void SettingsForm::open_row(std::string_view id, NodeDesc desc) {
    const SettingsRow* known = settings_row(id);
    const std::string key = "row:" + std::string(id);
    if (window.lit_ == id) {
        desc.decor.skin = Skin::Row;
        desc.selected = true;
    }
    window.rows_.emplace_back(known ? known->id : std::string_view(), ui.child_id(key));
    begun_ = true;
    ui.open(key, desc);
}

void SettingsForm::block_begin(std::string_view id) {
    NodeDesc desc;
    desc.layout.direction = Direction::Column;
    desc.layout.gap = Space::X4;
    desc.layout.shrink = 0.0f;
    const SettingsRow* known = settings_row(id);
    if (begun_) section_room(ui, id);
    open_row(id, desc);
    begun_ = false;  // its own title stands right under the room just left
    if (known) heading("name", known->name);
}

FormRowResult SettingsForm::row_end(const FormRowProps& props) {
    const FormRowResult result = form_row_end(ui, "f", props);
    ui.close();
    return result;
}

bool SettingsForm::text(std::string_view id, std::string mark, std::string& value, const Text& placeholder,
                        const Text& error, bool enabled, const Text& reason) {
    bool changed = false;
    const SettingsRow* known = settings_row(id);
    row(
        id,
        [&] {
            TextFieldProps props;
            if (known) {
                props.name = known->name;
                props.tooltip = known->doc;
            }
            props.value = value;
            props.placeholder = placeholder;
            props.error = error;
            props.enabled = enabled;
            props.reason = reason;
            props.layout.grow = 1.0f;
            const TextFieldResult typed = text_field(ui, "v", props);
            this->mark(std::move(mark), "v");
            if ((typed.changed || typed.committed) && typed.value != value) {
                value = typed.value;
                changed = true;
            }
        },
        enabled, reason);
    return changed;
}

bool SettingsForm::choice(std::string_view id, std::string mark, std::span<const DropOption> options,
                          std::string& value, bool enabled, const Text& reason) {
    bool changed = false;
    const SettingsRow* known = settings_row(id);
    row(
        id,
        [&] {
            DropDownProps props;
            if (known) {
                props.name = known->name;
                props.tooltip = known->doc;
            }
            props.options = options;
            props.value = value;
            props.enabled = enabled;
            props.reason = reason;
            props.layout.grow = 1.0f;
            changed = drop("v", mark, props, value);
        },
        enabled, reason);
    return changed;
}

bool SettingsForm::drop(std::string_view key, const std::string& mark, const DropDownProps& props, std::string& value) {
    const DropDownResult chosen = drop_down(ui, key, props);
    this->mark(mark, key);
    if (chosen.open) {  // its options, by name too
        const std::string node = ui.child_id(key);
        for (const DropOption& option : props.options)
            window.mark(mark + ":" + option.key, node + ".list/rows/" + menus::escaped_key("o:" + option.key));
    }
    if (!chosen.changed || chosen.value == value) return false;
    value = chosen.value;
    return true;
}

bool SettingsForm::toggle(std::string_view id, std::string mark, bool& value, bool enabled, const Text& reason) {
    bool changed = false;
    const SettingsRow* known = settings_row(id);
    row(
        id,
        [&] {
            SwitchProps props;
            if (known) {
                props.name = known->name;
                props.tooltip = known->doc;
            }
            props.value = value;
            props.hideName = true;
            props.enabled = enabled;
            props.reason = reason;
            const ToggleResult flipped = toggle_switch(ui, "v", props);
            this->mark(std::move(mark), "v");
            if (flipped.on != value) {
                value = flipped.on;
                changed = true;
            }
        },
        enabled, reason);
    return changed;
}

bool SettingsForm::number(std::string_view id, std::string mark, double& value, NumberFieldProps props,
                          bool onRelease) {
    bool changed = false;
    if (const SettingsRow* known = settings_row(id)) {
        props.name = known->name;
        props.tooltip = known->doc;
    }
    row(
        id,
        [&] {
            props.value = value;
            props.layout.grow = 1.0f;
            const NumberFieldResult typed = number_field(ui, "v", props);
            this->mark(std::move(mark), "v");
            if ((onRelease ? typed.committed : typed.changed || typed.committed) && typed.value != value) {
                value = typed.value;
                changed = true;
            }
        },
        props.enabled, props.reason);
    return changed;
}

bool SettingsForm::slider(std::string_view id, std::string mark, double& value, SliderProps props) {
    bool changed = false;
    if (const SettingsRow* known = settings_row(id)) {
        props.name = known->name;
        props.tooltip = known->doc;
    }
    row(
        id,
        [&] {
            props.value = value;
            props.layout.grow = 1.0f;
            const NumberFieldResult typed = toolui::slider(ui, "v", props);
            this->mark(std::move(mark), "v");
            if ((typed.changed || typed.committed) && typed.value != value) {
                value = typed.value;
                changed = true;
            }
        },
        props.enabled, props.reason);
    return changed;
}

void SettingsForm::shown(std::string_view id, const Text& value) {
    row(id, [&] {
        LabelProps props;
        props.text = value;
        props.wrap = true;
        props.layout.grow = 1.0f;
        label(ui, "v", props);
    });
}

bool SettingsForm::secret(std::string_view key, std::string mark, TextFieldProps props, std::string& value) {
    props.password = true;
    props.reportsEdits = false;  // no undo step holds it
    props.value.clear();
    const TextFieldResult typed = text_field(ui, key, props);
    this->mark(std::move(mark), key);
    if (!typed.changed) return false;
    const std::string id = ui.child_id(key);
    if (std::find(window.secrets_.begin(), window.secrets_.end(), id) == window.secrets_.end())
        window.secrets_.push_back(id);
    ui.invalidate();
    if (typed.value == value) return false;
    value = typed.value;
    return true;
}

void SettingsForm::heading(std::string_view key, const Text& title) {
    if (begun_) section_room(ui, key);
    begun_ = true;
    HeadingProps props;
    props.text = title;
    toolui::heading(ui, key, props);
}

void SettingsForm::note(std::string_view key, const Text& text, bool bad) {
    begun_ = true;
    panel_note(ui, key, text, bad, true, !bad);
}

void SettingsForm::note_of(std::string_view key, const Text& text, ColorRole ink) {
    NodeDesc desc;
    desc.kind = "label";
    desc.role = Role::Alert;
    desc.text = text;
    desc.look.wrap = true;
    desc.decor.ink = ink;
    desc.layout.shrink = 0.0f;
    begun_ = true;
    ui.leaf(key, desc);
}

bool SettingsForm::button(std::string_view key, std::string mark, ButtonProps props) {
    begun_ = true;
    const bool pressed = toolui::button(ui, key, props).clicked;
    this->mark(std::move(mark), key);
    return pressed;
}

}  // namespace fa::editor
