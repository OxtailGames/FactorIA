#include "ai_composer.h"

#include <algorithm>

#include "fa/platform/clipboard.h"
#include "fa/toolui/drag.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/text.h"

namespace fa::editor {

using toolui::operator""_k;
using toolui::NodeDesc;
using toolui::Space;
using toolui::UiKey;

namespace {

constexpr std::size_t kRows = 3, kMaxRows = 12;
constexpr float kLeastHeight = 36.0f, kMostHeight = 480.0f, kHeightStep = 16.0f, kPlanBar = 120.0f;

NodeDesc wrapping_row() {
    NodeDesc row;
    row.layout.direction = toolui::Direction::Row;
    row.layout.wrap = true;
    row.layout.align = toolui::Align::Center;
    row.layout.gap = Space::X8;
    row.layout.shrink = 0.0f;  // squeezed, its lines would overlap
    return row;
}

void dim_text(toolui::Ui& ui, std::string_view key, const toolui::Text& text) {
    toolui::TextLook look;
    look.wrap = true;
    ui.text(key, text, look);
}

}  // namespace

void AiComposer::declare(toolui::Ui& ui, std::string_view key, const AiComposerState& state,
                         const AiComposerHost& host) {
    if (!state.draft) return;
    std::string& draft = *state.draft;
    bool edited = false;  // the field's text was changed from outside its own input

    NodeDesc root;
    root.kind = "aiComposer";
    root.role = toolui::Role::Group;
    root.name = "editor.ai.compose.name"_k;
    root.layout.gap = Space::X8;
    root.layout.paddingX = root.layout.paddingY = Space::X8;
    // In a short window only the plan below gives way: every other child is as small as what it holds.
    root.layout.shrink = state.plan.empty() ? 0.0f : 1.0f;
    const std::string rootId = ui.child_id(key);
    ui.open(key, root);
    const std::string view = ui.child_id("message") + "/view";

    // The field holds what the chat's draft says: another chat, or the host writing to it, replaces it.
    const bool other = chat_ != state.chat;
    if (other) {
        chat_ = state.chat;
        recalled_.clear();
    }
    if (other || draft != shadow_) {  // another chat: Ctrl+Z must not bring back the text of the one before
        editor_.set_text(draft);
        editor_.set_caret(editor_.buffer().size());
        shadow_ = draft;
    }

    // What a menu asked for in the last build.
    if (act_ != Act::None) {
        if (act_ == Act::SelectAll) editor_.select_all();
        if (act_ == Act::Copy || act_ == Act::Cut) {
            const std::string text = act_ == Act::Cut ? editor_.cut() : editor_.selected_text();
            if (!text.empty()) ui.clipboard().set(text);
        }
        if (act_ == Act::Paste) editor_.paste(ui.clipboard().get());
        act_ = Act::None;
        draft = shadow_ = editor_.text();
        edited = true;
    }

    // What the keys of this build ask for, read before the field takes them.
    bool commandEnter = false, pastePicture = false;
    int recallBy = 0;
    for (const toolui::FieldInput& in : ui.response(view).input) {
        if (in.kind != toolui::FieldInput::Kind::Key) continue;
        const bool command = (in.modifiers & (toolui::mods::kCtrl | toolui::mods::kSuper)) != 0;
        if (in.key == UiKey::Enter && command) commandEnter = true;
        if (in.key == UiKey::V && command && ui.clipboard().get().empty()) pastePicture = true;
        // Up and Down bring earlier messages back only where they have no line of the field to go to.
        const std::size_t head = std::min(editor_.caret().head, draft.size());
        const bool mine = draft.empty() || draft == recalled_;
        if (in.key == UiKey::Up && !in.modifiers && mine && draft.find('\n') >= head) recallBy = -1;
        if (in.key == UiKey::Down && !in.modifiers && !draft.empty() && draft == recalled_ &&
            draft.find('\n', head) == std::string::npos)
            recallBy = 1;
    }

    if (!state.provider.empty()) dim_text(ui, "provider", toolui::literal_text(std::string(state.provider)));

    if (!state.plan.empty()) {
        // It scrolls when the panel is short, so Run and Stop below stay in sight.
        toolui::ScrollAreaProps plan;
        plan.name = "editor.ai.compose.plan"_k;
        plan.layout.shrink = 1.0f;
        plan.layout.minHeight = 28.0f;
        toolui::scroll_area_begin(ui, "planBox", plan);
        ui.open("plan", wrapping_row());
        for (std::size_t i = 0; i < state.plan.size(); ++i) {
            const AiPlanRow& row = state.plan[i];
            ui.open("w" + std::to_string(i), wrapping_row());
            NodeDesc label;
            label.role = toolui::Role::Text;
            label.name = label.text = toolui::literal_text(row.label);
            label.tooltip = toolui::literal_text(row.tip);
            label.look.tabular = true;
            label.input.hover = true;
            if (row.used >= 0.9f) label.decor.icon = toolui::Icon::Warning;
            ui.leaf("label", label);
            toolui::ProgressProps bar;
            bar.name = toolui::literal_text(row.label);
            bar.value = row.used;
            bar.showPercent = false;
            bar.tooltip = toolui::literal_text(row.tip);
            bar.layout.width = kPlanBar;
            toolui::progress(ui, "bar", bar);
            dim_text(ui, "reset", toolui::literal_text(row.reset));
            ui.close();
        }
        ui.close();
        toolui::scroll_area_end(ui);
    }

    if (state.running)
        dim_text(ui, "status", "editor.ai.compose.running"_k);
    else if (state.otherRunning > 0)
        dim_text(ui, "status", {"editor.ai.compose.others"_k, Json{{"count", state.otherRunning}}});
    else if (state.gameRuns)
        dim_text(ui, "status", "editor.ai.compose.gameStatus"_k);

    std::optional<std::size_t> remove;
    if (!state.pending.empty()) {
        ui.open("pending", wrapping_row());
        for (std::size_t i = 0; i < state.pending.size(); ++i) {
            const ChatAttachment& a = state.pending[i];
            const std::optional<toolui::Thumbnail> t = host.picture ? host.picture(a.path) : std::nullopt;
            NodeDesc item;
            item.layout.gap = Space::X4;
            item.layout.align = toolui::Align::Center;
            ui.open("p" + std::to_string(i), item);
            NodeDesc picture;
            picture.kind = "aiPicture";
            picture.role = toolui::Role::Text;
            picture.name = picture.tooltip = toolui::literal_text(a.name);
            picture.input.hover = true;
            picture.layout.width = picture.layout.height = kThumb;
            if (t) {
                picture.decor.picture = t->view;
                picture.decor.pictureSize = t->size;
                picture.decor.uv0 = t->uv0;
                picture.decor.uv1 = t->uv1;
                picture.decor.nearest = t->nearest;
            } else {
                picture.decor.icon = toolui::Icon::Warning;
            }
            ui.leaf("picture", picture);
            toolui::ButtonProps drop;
            drop.name = "editor.ai.compose.remove"_k;
            drop.tooltip = {"editor.ai.compose.removeTip"_k, Json{{"name", a.name}}};
            if (toolui::button(ui, "remove", drop).clicked) remove = i;
            ui.close();
        }
        ui.close();
    }

    grip(ui);

    toolui::TextEditorProps props;
    props.name = "editor.ai.compose.field"_k;
    props.placeholder = state.gameRuns ? toolui::Text("editor.ai.compose.placeholderGame"_k)
                                       : toolui::Text("editor.ai.compose.placeholder"_k);
    props.wrap = true;
    props.lineNumbers = props.currentLine = props.monospace = props.find = props.tabIndents = false;
    props.submitOnEnter = true;
    props.rows = kRows;
    props.maxRows = height_ > 0.0f ? 0 : kMaxRows;
    if (height_ > 0.0f) props.layout.height = height_;
    props.layout.shrink = 0.0f;
    props.enabled = !state.running;
    props.reason = "editor.ai.compose.busy"_k;
    if (focus_ && !state.running) {
        ui.set_focus(view);
        editor_.set_caret(editor_.buffer().size());
        focus_ = false;
    }
    const toolui::TextEditorResult field = toolui::text_editor(ui, "message", editor_, props);
    if (field.node != toolui::kNoNode) shownHeight_ = ui.last_rect(ui.child_id("message")).h / ui.scale();
    if (field.changed) draft = shadow_ = editor_.text();

    bool send = false;
    if (field.submitted && commandEnter) {  // Ctrl+Enter is a new line, as Shift+Enter
        editor_.new_line();
        draft = shadow_ = editor_.text();
        edited = true;
    } else if (field.submitted) {
        send = true;
    }
    if (recallBy) {
        recall(recallBy, state);
        draft = shadow_ = editor_.text();
        edited = true;
    }

    if (field.contextMenu) {
        const Rect at = ui.last_rect(view);
        const toolui::Response& r = ui.response(view);
        const Vec2 pointer = r.hovered ? r.pointer : Vec2{};
        menuAt_ = {at.x + pointer.x * ui.scale(), at.y + pointer.y * ui.scale(), 1.0f, 1.0f};
        menu_.clear();
        const bool selected = !editor_.selected_text().empty();
        const auto item = [this, &ui](const char* name, const char* at, const toolui::Text& label, Act act,
                                      const char* why) {
            toolui::menus::Item out = toolui::menus::action(ui.strings().resolve(label), [this, act] { act_ = act; });
            out.key = name;
            out.atName = at;  // the names the text menus have everywhere (agent_ui_person.cpp)
            if (why) {
                out.enabled = false;
                out.reason = ui.strings().resolve(toolui::literal_text(why));
            }
            menu_.push_back(std::move(out));
        };
        const std::string nothing = ui.strings().resolve("editor.ai.menu.nothing"_k);
        const std::string noText = ui.strings().resolve("editor.ai.compose.noText"_k);
        item("cut", "textmenu:Cut", "editor.ai.compose.cut"_k, Act::Cut, selected ? nullptr : nothing.c_str());
        item("copy", "textmenu:Copy", "editor.ai.menu.copy"_k, Act::Copy, selected ? nullptr : nothing.c_str());
        item("paste", "textmenu:Paste", "editor.ai.compose.paste"_k, Act::Paste,
             ui.clipboard().get().empty() ? noText.c_str() : nullptr);
        item("all", "textmenu:Select all", "editor.ai.menu.all"_k, Act::SelectAll,
             draft.empty() ? nothing.c_str() : nullptr);
        ui.invalidate();
    }

    // Sending, stopping and attaching.
    bool stop = false, pick = false, session = false;
    ui.open("buttons", wrapping_row());
    {
        toolui::ButtonProps run;
        run.name = "editor.ai.compose.run"_k;
        run.style = toolui::ButtonStyle::Primary;
        run.enabled = false;
        if (state.gameRuns)
            run.reason = "editor.ai.compose.runGame"_k;
        else if (state.atCap > 0)
            run.reason = {"editor.ai.compose.runCap"_k, Json{{"count", state.atCap}}};
        else if (state.running)
            run.reason = "editor.ai.compose.busy"_k;
        else if (state.noProvider)
            run.reason = "editor.ai.compose.noProvider"_k;
        else if (draft.empty())
            run.reason = "editor.ai.compose.empty"_k;
        else
            run.enabled = true;
        if (toolui::button(ui, "run", run).clicked) send = true;

        toolui::ButtonProps halt;
        halt.name = "editor.ai.compose.stop"_k;
        halt.enabled = state.running;
        halt.reason = "editor.ai.compose.idle"_k;
        stop = toolui::button(ui, "stop", halt).clicked;

        toolui::ButtonProps image;
        image.name = "editor.ai.compose.attachImage"_k;
        image.tooltip = "editor.ai.compose.attachImageTip"_k;
        pick = toolui::button(ui, "attach", image).clicked;

        toolui::ButtonProps play;
        play.name = "editor.ai.compose.attachSession"_k;
        play.tooltip = "editor.ai.compose.attachSessionTip"_k;
        session = toolui::button(ui, "session", play).clicked;
    }
    ui.close();

    std::vector<std::string> dropped;
    const toolui::DropHover hover = ui.drop_target(rootId);
    if (hover.data && hover.data->kind == toolui::kFilesKind) {
        ui.drop_verdict(toolui::drop_accept());
        if (hover.dropped)
            for (const Json& path : hover.data->data)
                if (path.is_string()) dropped.push_back(path.get<std::string>());
    }

    if (!menu_.empty()) {
        toolui::PopupMenuProps popup;
        popup.name = "editor.ai.compose.menu"_k;
        popup.items = menu_;
        popup.where.rect = menuAt_;
        if (toolui::popup_menu(ui, "menu", popup).closed) {
            menu_.clear();
            ui.invalidate();
        }
        if (act_ != Act::None) ui.invalidate();
    }
    ui.close();
    if (edited) ui.invalidate();

    // The host is asked last: what it does may move the chats this build was reading.
    if (pastePicture && host.pastePicture) host.pastePicture();
    if (pick && host.pickPicture) host.pickPicture();
    if (session && host.attachSession) host.attachSession();
    if (stop && host.stop) host.stop();
    if (remove && host.removePending) host.removePending(*remove);
    for (const std::string& path : dropped)
        if (host.attach) host.attach(path);
    const bool may = !state.running && !state.gameRuns && !state.noProvider && state.atCap == 0 && !draft.empty();
    if (send && may && host.send) {
        const std::string task = std::move(draft);
        draft.clear();
        shadow_.clear();
        recalled_.clear();
        editor_.set_text("");
        host.send(task);
        ui.invalidate();
    }
    if (pastePicture || pick || session || remove || !dropped.empty()) ui.invalidate();
}

void AiComposer::grip(toolui::Ui& ui) {
    NodeDesc bar;
    bar.kind = "aiGrip";
    bar.role = toolui::Role::Splitter;  // wider than tall: the pointer shows it moves up and down
    bar.name = "editor.ai.compose.grip"_k;
    bar.tooltip = "editor.ai.compose.gripTip"_k;
    bar.value = height_;
    bar.input.click = bar.input.drag = bar.input.focus = bar.input.arrows = bar.input.hover = true;
    bar.layout.height = 8.0f;
    bar.layout.align = toolui::Align::Center;
    bar.layout.justify = toolui::Justify::Center;
    const std::string id = ui.child_id("grip");
    ui.open("grip", bar);
    NodeDesc line;
    line.layout.width = 40.0f;
    line.layout.height = 2.0f;
    line.decor.skin = toolui::Skin::Button;
    ui.leaf("line", line);
    ui.close();

    const toolui::Response& r = ui.response(id);
    float wanted = height_;
    if (r.dragStarted) dragFrom_ = shownHeight_;
    if (r.dragging || r.dragEnded)
        if (r.dragTotal.y != 0.0f) wanted = std::clamp(dragFrom_ - r.dragTotal.y, kLeastHeight, kMostHeight);
    for (const toolui::FieldInput& in : r.input) {
        if (in.kind != toolui::FieldInput::Kind::Key || (in.key != UiKey::Up && in.key != UiKey::Down)) continue;
        const float from = wanted > 0.0f ? wanted : shownHeight_;
        wanted = std::clamp(from + (in.key == UiKey::Up ? kHeightStep : -kHeightStep), kLeastHeight, kMostHeight);
    }
    if (r.doubleClicked) wanted = 0.0f;  // back to growing with the text
    if (wanted != height_) {
        height_ = wanted;
        ui.invalidate();
    }
}

void AiComposer::recall(int direction, const AiComposerState& state) {
    const auto said = [&state](std::size_t i) {
        return state.items[i].kind == ChatItem::Kind::User && !state.items[i].text.empty();
    };
    const bool known = !recalled_.empty() && recallAt_ < state.items.size() && state.items[recallAt_].text == recalled_;
    std::optional<std::size_t> found;
    if (direction < 0) {
        for (std::size_t i = known ? recallAt_ : state.items.size(); i-- > 0 && !found;)
            if (said(i)) found = i;
        if (!found) return;  // the first one stays
    } else {
        for (std::size_t i = known ? recallAt_ + 1 : state.items.size(); i < state.items.size() && !found; ++i)
            if (said(i)) found = i;
    }
    recallAt_ = found.value_or(0);
    recalled_ = found ? state.items[*found].text : std::string();
    editor_.set_text(recalled_);
    editor_.set_caret(editor_.buffer().size());
}

}  // namespace fa::editor
