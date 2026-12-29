#include "log_panel.h"

#include "editor_strings.h"

#include <algorithm>
#include <cmath>
#include <system_error>

#include "fa/core/fs.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/text.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::UiKey;

namespace {

constexpr double kWorkPerBuild = 0.0015;      // of new lines filtered and of a new filter, seconds
constexpr double kPlayingEvery = 0.1;         // how often a game that plays is looked at, seconds
constexpr std::size_t kTyped = 200;           // lines of the command line kept
constexpr std::size_t kCopyBytes = 8u << 20;  // of a copy of the selection
constexpr std::size_t kAskBytes = 4000;       // of a message handed to the AI

// The first `bytes` of `text` at most, cut between two characters.
std::string clipped(const std::string& text, std::size_t bytes) {
    if (text.size() <= bytes) return text;
    std::size_t end = bytes;
    while (end > 0 && (static_cast<unsigned char>(text[end]) & 0xC0) == 0x80) --end;
    return text.substr(0, end) + "...";
}

toolui::Text level_word(LogLevel level) {
    switch (level) {
        case LogLevel::Error: return "editor.log.word.error"_k;
        case LogLevel::Warn: return "editor.log.word.warning"_k;
        case LogLevel::Info: return "editor.log.word.info"_k;
        case LogLevel::Debug: return "editor.log.word.debug"_k;
        default: return "editor.log.word.trace"_k;
    }
}

std::string clock_of(const LogEntry& line) { return log_wall_time(line.wallMs).substr(0, 8); }

toolui::menus::Item menu_item(const char* at, std::string label, std::function<void()> run) {
    toolui::menus::Item item = toolui::menus::action(std::move(label), std::move(run));
    item.key = item.atName = at;
    return item;
}

}  // namespace

std::optional<std::filesystem::path> log_project_file(const std::filesystem::path& root, const std::string& name) {
    std::string_view rest = name;
    if (rest.starts_with("res://")) rest.remove_prefix(6);
    if (root.empty() || rest.empty()) return std::nullopt;
    std::error_code ec;
    const std::filesystem::path base = std::filesystem::weakly_canonical(fs::os_path(root), ec);
    if (ec) return std::nullopt;
    const std::filesystem::path named = fs::path_from_utf8(std::string(rest));
    const std::filesystem::path file =
        std::filesystem::weakly_canonical(fs::os_path(named.is_absolute() ? named : root / named), ec);
    if (ec || !std::filesystem::is_regular_file(file, ec)) return std::nullopt;
    const std::filesystem::path within = file.lexically_relative(base);
    if (within.empty() || *within.begin() == std::filesystem::path("..")) return std::nullopt;
    return file;
}

void LogPanel::set_query(const LogQuery& query) {
    if (query == query_) return;
    query_ = query;
    rows_.set_query(query_);
    selection_.clear();
    atEnd_ = true;
    readTo_ = 0;
}

void LogPanel::set_input(std::string line) {
    input_ = std::move(line);
    tabFrom_.reset();
    recalled_ = -1;
    ++reset_;
}

void LogPanel::select(const std::string& key) { selection_.select(key); }

std::optional<std::size_t> LogPanel::selected_row() const {
    if (selection_.size() == 0) return std::nullopt;
    if (selection_.keys.contains(selection_.cursor)) return rows_.index_of(selection_.cursor);
    return rows_.index_of(*selection_.keys.begin());
}

void LogPanel::copy(toolui::Ui& ui) const {
    if (selection_.size() == 0) return;
    std::size_t left = 0;
    std::string out = rows_.text_of(selection_.keys, kCopyBytes, &left);
    if (left > 0) out += "\n" + ui.strings().resolve(toolui::Text("editor.log.leftOut"_k, Json{{"count", left}}));
    ui.clipboard().set(out);
}

void LogPanel::clear_log(const LogHost& host) {
    if (host.clear)
        host.clear();
    else
        clear_recent_logs();
    selection_.clear();
    readTo_ = 0;
}

void LogPanel::ask_ai(const std::function<void(const std::string&)>& askAi) const {
    const std::optional<std::size_t> i = selected_row();
    if (!i || !askAi) return;
    const LogEntry& line = rows_.shown(*i);
    askAi("Fix this " + std::string(line.level == LogLevel::Warn ? "warning" : "error") + " (" + line.category +
          "):\n" + clipped(line.message, kAskBytes));
}

void LogPanel::take(toolui::Ui& ui, const LogHost& host) {
    const double now = ui.now();
    if (host.playing && takenAt_ >= 0.0 && now - takenAt_ < kPlayingEvery && now >= takenAt_) {
        ui.wake_in(kPlayingEvery - (now - takenAt_));
    } else {
        std::vector<LogSpan> spans;
        // Asked before the read: a line another thread logs meanwhile is read now or is still to be read.
        const std::uint64_t newest = host.history ? 0 : log_last_seq();
        const LogHistory read =
            host.history ? host.history(rows_.seen(), spans) : read_log_history(rows_.seen(), spans);
        rows_.take(read, std::move(spans));
        checked_ = newest;
        takenAt_ = now;
        // The history began again (another project, a clear from outside): nothing of it has been read.
        if (rows_.appended() < readTo_) readTo_ = 0;
    }
    if (!rows_.work(kWorkPerBuild)) ui.invalidate();
}

void LogPanel::idle(const LogHost& host) {
    if (rows_.kept() == 0) return;
    std::vector<LogSpan> none;
    constexpr std::uint64_t kAll = std::numeric_limits<std::uint64_t>::max();
    const LogHistory read = host.history ? host.history(kAll, none) : read_log_history(kAll, none);
    if (read.first != 0 && read.first <= rows_.oldest()) return;
    rows_.release();
    checked_ = 0;
    detail_ = {};
    message_.set_text({});
    place_.clear();
    readTo_ = 0;
}

void LogPanel::forget_project() {
    selection_.clear();
    detail_ = {};
    message_.set_text({});
    place_.clear();
    commands_.clear();
    menu_.clear();
}

void LogPanel::declare_toolbar(toolui::Ui& ui, const LogHost& host) {
    static const std::vector<toolui::DropOption> levels = {{"4", "editor.log.level.error"_k},
                                                           {"3", "editor.log.level.warning"_k},
                                                           {"2", "editor.log.level.info"_k},
                                                           {"1", "editor.log.level.debug"_k},
                                                           {"0", "editor.log.level.trace"_k}};
    static const std::vector<toolui::DropOption> joins = {
        {"row", "editor.log.join.row"_k}, {"all", "editor.log.join.all"_k}, {"off", "editor.log.join.off"_k}};
    // The categories seen, and the one asked for though the log no longer has it.
    const auto& seen = rows_.categories();
    const bool extra = !query_.category.empty() && !seen.count(query_.category);
    bool same = categories_.size() == seen.size() + (extra ? 2 : 1);
    std::size_t at = 1;
    for (auto it = seen.begin(); same && it != seen.end(); ++it) same = categories_[at++].key == *it;
    if (same && extra) same = categories_[at].key == query_.category;
    if (!same) {
        std::vector<std::string> names(seen.begin(), seen.end());
        if (extra) names.push_back(query_.category);
        categories_.clear();
        categories_.push_back({"", "editor.log.allCategories"_k});
        for (const std::string& name : names) categories_.push_back({name, literal_text(name)});
        ++categoriesKey_;
    }

    ui.row("top", toolui::Layout{.gap = toolui::Space::X4,
                                 .paddingX = toolui::Space::X4,
                                 .paddingY = toolui::Space::X2,
                                 .align = toolui::Align::Center});
    const std::string area = ui.child_id("");
    LogQuery query = query_;

    toolui::DropDownProps level;
    level.name = "editor.log.level.name"_k;
    level.options = levels;
    level.value = std::to_string(static_cast<int>(query_.level));
    level.tooltip = "editor.log.level.tip"_k;
    level.layout.width = 140.0f;
    level.layout.minWidth = 0.0f;
    node("log:level", area + "level");
    if (const toolui::DropDownResult r = toolui::drop_down(ui, "level", level); r.value != level.value)
        query.level = static_cast<LogLevel>(std::clamp(r.value.empty() ? 2 : r.value[0] - '0', 0, 4));

    toolui::DropDownProps category;
    category.name = "editor.log.category"_k;
    category.options = categories_;
    category.revision = categoriesKey_;
    category.value = query_.category;
    category.tooltip = "editor.log.categoryTip"_k;
    category.layout.width = 140.0f;
    category.layout.minWidth = 0.0f;
    node("log:category", area + "category");
    if (const toolui::DropDownResult r = toolui::drop_down(ui, "category", category); r.value != category.value)
        query.category = r.value;

    toolui::TextFieldProps search;
    search.name = "editor.log.search"_k;
    search.value = query_.text;
    search.placeholder = "editor.log.searchHint"_k;
    search.search = true;
    search.reportsEdits = false;
    search.tooltip = "editor.log.searchTip"_k;
    search.layout.grow = 1.0f;
    search.layout.minWidth = 60.0f;
    node("log:search", area + "search");
    if (const toolui::TextFieldResult r = toolui::text_field(ui, "search", search); r.value != search.value)
        query.text = r.value;

    toolui::DropDownProps join;
    join.name = "editor.log.join.name"_k;
    join.options = joins;
    join.value = query_.join == LogJoin::InARow ? "row" : query_.join == LogJoin::All ? "all" : "off";
    join.tooltip = "editor.log.join.tip"_k;
    join.layout.width = 170.0f;
    join.layout.minWidth = 0.0f;
    node("log:join", area + "join");
    if (const toolui::DropDownResult r = toolui::drop_down(ui, "join", join); r.value != join.value)
        query.join = r.value == "row" ? LogJoin::InARow : r.value == "all" ? LogJoin::All : LogJoin::Off;

    toolui::ButtonProps clear;
    clear.name = "editor.log.clear"_k;
    clear.tooltip = "editor.log.clearTip"_k;
    node("log:clear", area + "clear");
    if (toolui::button(ui, "clear", clear).clicked) {
        clear_log(host);
        ui.invalidate();
    }
    ui.close();

    if (query != query_) {
        set_query(query);
        ui.invalidate();
    }
}

void LogPanel::row_content(toolui::Ui& ui, const toolui::RowInfo& row) {
    const std::optional<std::size_t> i = rows_.index_of(row.key);
    if (!i) return;
    const LogEntry& line = rows_.shown(*i);
    const std::uint32_t count = rows_.row(*i).count;
    const bool quiet = line.level < LogLevel::Info;
    const toolui::ColorRole ink = line.level == LogLevel::Error ? toolui::ColorRole::Danger
                                  : quiet                       ? toolui::ColorRole::TextDim
                                                                : toolui::ColorRole::Text;
    toolui::NodeDesc icon;
    icon.kind = "icon";
    icon.layout.width = icon.layout.height = ui.theme().iconSize;
    icon.layout.shrink = 0.0f;
    icon.decor.icon = line.level == LogLevel::Error  ? toolui::Icon::Error
                      : line.level == LogLevel::Warn ? toolui::Icon::Warning
                                                     : toolui::Icon::Info;
    icon.decor.ink = ink;
    ui.leaf("icon", icon);
    // A column of words, each as wide in every row.
    const auto word = [&ui](const char* key, const toolui::Text& text, toolui::ColorRole color, float width,
                            bool tabular) {
        toolui::NodeDesc d;
        d.kind = "text";
        d.role = toolui::Role::Text;
        d.text = text;
        d.look.tabular = tabular;
        d.decor.ink = color;
        d.layout.width = width;
        d.layout.minWidth = 0.0f;
        ui.leaf(key, d);
    };
    word("level", level_word(line.level), ink, 56.0f, false);
    word("time", literal_text(clock_of(line)), toolui::ColorRole::TextDim, 58.0f, true);
    word("category", literal_text(line.category), toolui::ColorRole::TextDim, 80.0f, false);
    toolui::NodeDesc message;
    message.kind = "text";
    message.role = toolui::Role::Text;
    message.text = literal_text(clipped(row.text, 400));
    message.decor.ink = ink;
    message.layout.grow = 1.0f;
    message.layout.minWidth = 0.0f;
    ui.leaf("message", message);
    if (count > 1) {
        toolui::NodeDesc times;
        times.kind = "text";
        times.role = toolui::Role::Text;
        times.text = literal_text("x" + std::to_string(count));
        times.look.tabular = true;
        times.decor.ink = toolui::ColorRole::TextDim;
        times.layout.shrink = 0.0f;
        ui.leaf("count", times);
    }
}

void LogPanel::declare_list(toolui::Ui& ui, const LogHost& host) {
    // The row fills these in itself (LogRows::when), so each stands for itself here.
    if (tipFrom_ != ui.strings().generation()) {
        tipFrom_ = ui.strings().generation();
        rows_.tipFormat = ui.strings().resolve(
            toolui::Text("editor.log.tip"_k, Json{{"date", "{date}"}, {"frame", "{frame}"}, {"seconds", "{seconds}"}}));
    }
    listId_ = ui.child_id("lines");
    node("log:list", listId_);
    toolui::ListProps list;
    list.name = "editor.log.lines"_k;
    list.model = &rows_;
    list.selection = &selection_;
    list.typeToFind = false;
    list.followEnd = selection_.size() == 0;
    list.placeholder = rows_.kept() > 0 ? toolui::Text("editor.log.noMatch"_k) : toolui::Text("editor.log.empty"_k);
    list.content = [this](toolui::Ui& u, const toolui::RowInfo& row) { row_content(u, row); };
    list.layout.grow = 1.0f;
    list.layout.minHeight = 40.0f;
    const toolui::ListResult r = toolui::list(ui, "lines", list);
    atEnd_ = r.atEnd;
    if (atEnd_) readTo_ = rows_.appended();
    if (r.clicked || r.changed || r.activated || r.context) ui.set_focus(listId_);

    const std::uint8_t primary = ui.input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    for (const toolui::FieldInput& in : ui.response(listId_).input)
        if (in.kind == toolui::FieldInput::Kind::Key && in.key == UiKey::C && in.modifiers == primary && !in.repeat)
            copy(ui);

    // Enter or a double click on a line: the entity it names, or the code it points at.
    if (r.activated) {
        if (const std::optional<std::size_t> i = rows_.index_of(*r.activated)) {
            look_at(host, rows_.shown(*i));
            const std::string& entity = detail_.at.entity;
            if (!entity.empty() && host.selectEntity && host.hasEntity && host.hasEntity(entity))
                host.selectEntity(entity);
            ui.invalidate();
        }
    }

    if (r.context && !r.context->empty()) {
        if (!selection_.contains(*r.context)) selection_.select(*r.context);
        const std::optional<std::size_t> i = rows_.index_of(*r.context);
        if (i) look_at(host, rows_.shown(*i));
    }
    if (r.context) {
        const auto say = [&ui](const toolui::Text& text) { return ui.strings().resolve(text); };
        menu_.clear();
        menuAt_ = {};
        menuKeyboard_ = false;
        // What an item runs may be chosen builds from now: it keeps no reference to this build's host.
        if (!r.context->empty()) {
            menu_.push_back(menu_item("log:copy", say("editor.log.copy"_k), [this, &ui] { copy(ui); }));
            menu_.back().shortcut = "Mod+C";
            const std::optional<std::size_t> i = rows_.index_of(*r.context);
            if (i && host.askAi && rows_.shown(*i).level >= LogLevel::Warn)
                menu_.push_back(
                    menu_item("log:fix", say("editor.log.fix"_k), [this, askAi = host.askAi] { ask_ai(askAi); }));
            if (const std::string entity = detail_.at.entity;
                !entity.empty() && host.hasEntity && host.selectEntity && host.hasEntity(entity))
                menu_.push_back(menu_item("log:entity", say("editor.log.selectEntity"_k),
                                          [select = host.selectEntity, entity] { select(entity); }));
            if (place_.file && host.open && host.canOpen && host.canOpen(*place_.file))
                menu_.push_back(menu_item("log:open", say("editor.log.open"_k),
                                          [open = host.open, file = *place_.file] { open(file); }));
            if (place_.file && host.showInFolder)
                menu_.push_back(menu_item("log:show", say("editor.log.showInFolder"_k),
                                          [show = host.showInFolder, file = *place_.file] { show(file); }));
            menu_.push_back(toolui::menus::separator());
        }
        menu_.push_back(menu_item("log:clearMenu", say("editor.log.clear"_k), [this, clear = host.clear] {
            LogHost only;
            only.clear = clear;
            clear_log(only);
        }));
        // At the pointer, unless the keyboard asked for it and the pointer is elsewhere: then at its row.
        const Rect at = ui.last_rect(r.context->empty() ? listId_ : toolui::view_row_id(listId_, *r.context));
        const std::optional<Vec2> pointer = ui.pointer();
        if (pointer && at.contains(*pointer)) {
            menuAt_.rect = Rect{pointer->x, pointer->y, 1.0f, 1.0f};
        } else {
            menuAt_.rect = at;
            menuKeyboard_ = true;
        }
        ui.invalidate();
    }
}

void LogPanel::look_at(const LogHost& host, const LogEntry& line) {
    if (detail_.seq == line.seq) return;
    detail_ = {};
    detail_.seq = line.seq;
    detail_.at = log_location(line.message);
    detail_.suggestion = log_suggestion(line.message);
    message_.set_text(line.message);
    place_.show(host.root, detail_.at.file, detail_.at.pointer, detail_.at.line, detail_.at.column);
}

void LogPanel::declare_detail(toolui::Ui& ui, const LogHost& host, float height) {
    const std::optional<std::size_t> i = selected_row();
    if (!i) return;
    const LogEntry& line = rows_.shown(*i);
    look_at(host, line);

    toolui::Layout layout;
    layout.height = height;
    layout.minHeight = 0.0f;
    layout.gap = toolui::Space::X2;
    layout.paddingX = toolui::Space::X4;
    layout.paddingY = toolui::Space::X2;
    ui.column("detail", layout);
    const std::string area = ui.child_id("");
    ui.row("head", toolui::Layout{.gap = toolui::Space::X4, .align = toolui::Align::Center});
    const std::string head = ui.child_id("");
    toolui::NodeDesc title;
    title.kind = "text";
    title.role = toolui::Role::Text;
    title.text =
        literal_text(ui.strings().resolve(level_word(line.level)) + " - " + line.category + " - " + clock_of(line));
    title.tooltip = literal_text(LogRows::when(line, rows_.tipFormat));
    title.input.hover = true;
    title.look.bold = true;
    title.layout.grow = 1.0f;
    title.layout.minWidth = 0.0f;
    ui.leaf("title", title);
    const auto button = [&](const char* at, const char* key, toolui::Text name, toolui::Text tip,
                            std::optional<toolui::Icon> icon = std::nullopt) {
        toolui::ButtonProps p;
        p.name = std::move(name);
        p.tooltip = std::move(tip);
        p.icon = icon;
        p.bare = icon == toolui::Icon::Close;
        node(at, head + key);
        return toolui::button(ui, key, p).clicked;
    };
    if (button("log:copy", "copy", "editor.log.copy"_k, "editor.log.copyTip"_k)) copy(ui);
    if (host.askAi && line.level >= LogLevel::Warn &&
        button("log:fix", "fix", "editor.log.fix"_k, "editor.log.fixTip"_k))
        ask_ai(host.askAi);
    if (place_.file && host.open && host.canOpen && host.canOpen(*place_.file) &&
        button("log:open", "open", "editor.log.open"_k, "editor.log.openTip"_k))
        host.open(*place_.file);
    if (place_.file && host.showInFolder &&
        button("log:show", "show", "editor.log.showInFolder"_k, "editor.log.showInFolderTip"_k))
        host.showInFolder(*place_.file);
    const std::string& entity = detail_.at.entity;
    if (!entity.empty() && host.hasEntity && host.selectEntity && host.hasEntity(entity) &&
        button("log:entity", "entity", "editor.log.selectEntity"_k, "editor.log.selectEntityTip"_k))
        host.selectEntity(entity);
    const bool close = button("log:close", "close", "editor.log.close"_k, "editor.log.closeTip"_k, toolui::Icon::Close);
    ui.close();

    if (!detail_.suggestion.empty()) {
        node("log:suggestion", area + "suggestion");
        ui.text("suggestion", literal_text(detail_.suggestion), toolui::TextLook{.wrap = true});
    }

    toolui::Layout texts;
    texts.gap = toolui::Space::X4;
    texts.grow = 1.0f;
    texts.minHeight = 0.0f;
    ui.row("texts", texts);
    const std::string boxes = ui.child_id("");
    toolui::TextEditorProps message;
    message.name = "editor.log.message"_k;
    message.readOnly = true;
    message.wrap = true;
    message.lineNumbers = false;
    message.currentLine = false;
    message.rows = 1;
    message.layout.grow = 1.0f;
    message.layout.minWidth = 0.0f;
    message.layout.minHeight = 0.0f;
    node("log:message", boxes + "message");
    toolui::text_editor(ui, "message", message_, message);
    if (place_.shown) {
        toolui::TextEditorProps code;
        code.name = toolui::Text("editor.log.code"_k, Json{{"file", detail_.at.file}});
        code.readOnly = true;
        code.rows = 1;
        code.layout.grow = 1.0f;
        code.layout.minWidth = 0.0f;
        code.layout.minHeight = 0.0f;
        node("log:code", boxes + "code");
        toolui::text_editor(ui, "code", place_.code, code);
    }
    ui.close();
    ui.close();
    if (close) {
        selection_.clear();
        ui.set_focus(listId_);
        ui.invalidate();
    }
}

void LogPanel::recall(int step) {
    const int count = static_cast<int>(typed_.size());
    if (count == 0 || (step > 0 && recalled_ < 0)) return;
    if (recalled_ < 0) {
        draft_ = input_;
        recalled_ = count;
    }
    recalled_ = std::max(0, recalled_ + step);
    if (recalled_ >= count) {
        recalled_ = -1;
        input_ = draft_;
    } else {
        input_ = typed_[static_cast<std::size_t>(recalled_)];
    }
    tabFrom_.reset();
    ++reset_;
}

void LogPanel::complete() {
    std::vector<std::string> lines;
    for (const LogCompletion& offer : log_completions(tabFrom_ ? *tabFrom_ : input_, commands_))
        if (!offer.line.empty()) lines.push_back(offer.line);
    if (lines.empty()) return;
    if (!tabFrom_) {
        // As far as they all go; then one after another. The only one is simply taken.
        std::string common = lines.front();
        for (const std::string& line : lines)
            common.resize(static_cast<std::size_t>(
                std::mismatch(common.begin(), common.end(), line.begin(), line.end()).first - common.begin()));
        if (lines.size() > 1 && common.size() > input_.size() && common.starts_with(input_)) {
            input_ = common;
            ++reset_;
            return;
        }
        if (lines.size() > 1) tabFrom_ = input_;
        tabAt_ = 0;
    } else {
        tabAt_ = (tabAt_ + 1) % lines.size();
    }
    input_ = lines[std::min(tabAt_, lines.size() - 1)];
    recalled_ = -1;
    ++reset_;
}

void LogPanel::declare_command(toolui::Ui& ui, const LogHost& host, const std::string& area) {
    const std::string inputId = area + "bottom/command";
    offers_.clear();
    if (host.run) {
        for (const toolui::FieldInput& in : ui.response(inputId).input) {
            if (in.kind != toolui::FieldInput::Kind::Key || in.modifiers != 0) continue;
            if (in.key == UiKey::Up) recall(-1);
            if (in.key == UiKey::Down) recall(1);
            if (in.key == UiKey::Tab) complete();
        }
        // The registry is read once for each line typed (a project's commands may have changed since the last).
        if (input_.empty()) commands_.clear();
        if (!input_.empty() && recalled_ < 0) {
            if (commands_.empty() && host.commands) commands_ = host.commands();
            offers_ = log_completions(tabFrom_ ? *tabFrom_ : input_, commands_);
        }
        const bool here = ui.focus() == inputId || ui.focus().starts_with(area + "offers/");
        if (here && !offers_.empty()) {
            ui.column("offers", toolui::Layout{.paddingX = toolui::Space::X4});
            const std::string at = ui.child_id("");
            std::string taken;
            for (std::size_t k = 0; k < offers_.size(); ++k) {
                const LogCompletion& offer = offers_[k];
                toolui::NodeDesc d;
                d.kind = "row";
                d.role = toolui::Role::Button;
                d.name = literal_text(offer.label);
                d.tooltip = described(ui.strings(), "completion", offer.label, offer.doc);
                d.input.click = true;
                d.input.hover = true;
                d.decor.skin = toolui::Skin::Row;
                d.layout.direction = toolui::Direction::Row;
                d.layout.align = toolui::Align::Center;
                d.layout.gap = toolui::Space::X4;
                d.layout.paddingX = toolui::Space::X2;
                const std::string key = std::to_string(k);
                node("log:offer:" + key, at + key);
                if (ui.response(at + key).clicked()) taken = offer.line;
                ui.open(key, d);
                ui.text("label", literal_text(offer.label), toolui::TextLook{.bold = true});
                toolui::NodeDesc doc;
                doc.kind = "text";
                doc.text = literal_text(clipped(offer.doc.substr(0, offer.doc.find('\n')), 200));
                doc.decor.ink = toolui::ColorRole::TextDim;
                doc.layout.grow = 1.0f;
                doc.layout.minWidth = 0.0f;
                ui.leaf("doc", doc);
                ui.close();
            }
            ui.close();
            if (!taken.empty()) {
                set_input(taken);
                ui.set_focus(inputId);
                ui.invalidate();
            }
        }
    }

    ui.row("bottom", toolui::Layout{.gap = toolui::Space::X4,
                                    .paddingX = toolui::Space::X4,
                                    .paddingY = toolui::Space::X2,
                                    .align = toolui::Align::Center});
    if (host.run) {
        toolui::TextFieldProps field;
        field.name = "editor.log.command"_k;
        field.value = input_;
        field.placeholder = toolui::Text("editor.log.commandHint"_k, Json{{"json", "{json}"}});
        field.tooltip = "editor.log.commandTip"_k;
        field.reportsEdits = false;
        field.takesTab =
            std::any_of(offers_.begin(), offers_.end(), [](const LogCompletion& offer) { return !offer.line.empty(); });
        field.reset = reset_;
        field.layout.grow = 1.0f;
        field.layout.minWidth = 80.0f;
        node("log:command", inputId);
        const toolui::TextFieldResult typed = toolui::text_field(ui, "command", field);
        if (typed.value != input_) {
            input_ = typed.value;
            tabFrom_.reset();
            recalled_ = -1;
            ui.invalidate();
        }
        if (typed.submitted && input_.find_first_not_of(" \t") != std::string::npos) submit(ui, host);
    } else {
        ui.spacer("room");
    }
    toolui::NodeDesc counts;
    counts.kind = "text";
    counts.role = toolui::Role::Text;
    counts.text = toolui::Text("editor.log.counts"_k,
                               Json{{"lines", rows_.kept()}, {"shown", rows_.count()}, {"errors", rows_.errors()}});
    counts.look.tabular = true;
    counts.decor.ink = toolui::ColorRole::TextDim;
    counts.layout.minWidth = 0.0f;
    node("log:counts", area + "bottom/counts");
    ui.leaf("counts", counts);
    const std::uint64_t unread = rows_.appended() > readTo_ ? rows_.appended() - readTo_ : 0;
    if (!atEnd_ && unread > 0) {
        toolui::ButtonProps more;
        more.name = toolui::Text("editor.log.newLines"_k, Json{{"count", unread}});
        more.tooltip = "editor.log.newLinesTip"_k;
        node("log:new", area + "bottom/new");
        if (toolui::button(ui, "new", more).clicked) {
            selection_.clear();
            toEnd_ = true;
            ui.invalidate();
        }
    }
    ui.close();
}

void LogPanel::submit(toolui::Ui& ui, const LogHost& host) {
    const std::string line = input_;
    if (typed_.empty() || typed_.back() != line) typed_.push_back(line);
    if (typed_.size() > kTyped) typed_.erase(typed_.begin());
    set_input({});
    offers_.clear();
    selection_.clear();
    toEnd_ = true;  // what the line answers is looked at
    host.run(line);
    ui.invalidate();
}

void LogPanel::declare(toolui::Ui& ui, const LogHost& host) {
    nodes_.clear();
    take(ui, host);
    const std::string area = ui.child_id("");  // "<the panel's body>/"
    declare_toolbar(ui, host);
    if (toEnd_ && rows_.settled()) {
        toEnd_ = false;
        if (rows_.count() > 0) {
            ui.reveal(area + "lines", rows_.key(rows_.count() - 1));
            ui.invalidate();
        }
    }
    declare_list(ui, host);
    const float body = ui.last_rect(std::string_view(area).substr(0, area.size() - 1)).h / ui.scale();
    declare_detail(ui, host, std::clamp(body * 0.45f, 90.0f, 260.0f));
    // The line now selected stays in sight above its detail.
    if (selection_.size() > 0 && selection_.cursor != cursorShown_) {
        ui.reveal(listId_, selection_.cursor);
        ui.invalidate();
    }
    cursorShown_ = selection_.size() > 0 ? selection_.cursor : std::string();
    declare_command(ui, host, area);
    if (wantsInput_ && host.run) {
        wantsInput_ = false;
        ui.set_focus(area + "bottom/command");
        ui.invalidate();
    }
    if (!menu_.empty()) {
        toolui::PopupMenuProps popup;
        popup.name = "editor.log.menu"_k;
        popup.items = menu_;
        popup.where = menuAt_;
        popup.keyboard = menuKeyboard_;
        if (toolui::popup_menu(ui, "menu", popup).closed) {
            menu_.clear();
            ui.invalidate();
        }
    }
}

}  // namespace fa::editor
