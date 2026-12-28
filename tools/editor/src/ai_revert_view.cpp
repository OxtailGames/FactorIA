#include "ai_revert_view.h"

#include <algorithm>

#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

namespace {

using toolui::literal_text;
using toolui::operator""_k;

constexpr std::size_t kListedFiles = 60;  // of each kind
constexpr std::size_t kListedShared = 8;

toolui::Text counted(toolui::TextKey key, std::size_t count) {
    return {key, Json::object({{"count", count}})};
}

// Words on as many lines as they take.
void line(toolui::Ui& ui, std::string_view key, const toolui::Text& text,
          toolui::ColorRole ink = toolui::ColorRole::Text) {
    toolui::NodeDesc d;
    d.role = toolui::Role::Text;
    d.name = d.text = text;
    d.look.wrap = true;
    d.decor.ink = ink;
    ui.leaf(key, d);
}

// A warning sign, and the words beside it.
void warn(toolui::Ui& ui, std::string_view key, const toolui::Text& text) {
    ui.row(key, toolui::Layout{.gap = toolui::Space::X8, .align = toolui::Align::Start});
    toolui::NodeDesc sign;
    sign.role = toolui::Role::Text;
    sign.name = "editor.ai.block.warning"_k;
    sign.decor.icon = toolui::Icon::Warning;
    sign.layout.width = sign.layout.height = ui.theme().font(toolui::FontStep::Body) + 3.0f;
    sign.layout.shrink = 0.0f;
    ui.leaf("sign", sign);
    toolui::NodeDesc words;
    words.role = toolui::Role::Text;
    words.name = words.text = text;
    words.look.wrap = true;
    words.layout.grow = words.layout.shrink = 1.0f;
    words.layout.minWidth = 0.0f;
    ui.leaf("words", words);
    ui.close();
}

std::string quoted(const std::vector<std::string>& names) {
    std::string out;
    for (const std::string& n : names) out += (out.empty() ? "\"" : ", \"") + n + "\"";
    return out;
}

void body(toolui::Ui& ui, const AiRevertView& view) {
    const CheckpointDiff& d = *view.diff;
    const RevertPlan& plan = *view.plan;
    if (d.empty()) {
        line(ui, "none", "editor.ai.revert.noFiles"_k, toolui::ColorRole::TextDim);
    } else {
        if (!d.modified.empty()) line(ui, "written", counted("editor.ai.revert.written"_k, d.modified.size()));
        if (!d.deleted.empty()) line(ui, "created", counted("editor.ai.revert.created"_k, d.deleted.size()));
        if (!d.added.empty()) line(ui, "deleted", counted("editor.ai.revert.deletes"_k, d.added.size()));
        ui.column("files", toolui::Layout{.gap = toolui::Space::X2});
        const auto list = [&](const std::vector<std::string>& names, std::string_view id, toolui::TextKey tag) {
            ui.column(id, toolui::Layout{.gap = toolui::Space::X2});
            for (std::size_t i = 0; i < names.size() && i < kListedFiles; ++i)
                line(ui, std::to_string(i), {tag, Json::object({{"path", names[i]}})}, toolui::ColorRole::TextDim);
            if (names.size() > kListedFiles)
                line(ui, "more", counted("editor.ai.revert.more"_k, names.size() - kListedFiles),
                     toolui::ColorRole::TextDim);
            ui.close();
        };
        list(d.modified, "modified", "editor.ai.revert.modified"_k);
        list(d.added, "added", "editor.ai.revert.added"_k);
        list(d.deleted, "gone", "editor.ai.revert.gone"_k);
        ui.close();
    }
    if (view.laterRuns > 0)
        warn(ui, "later", counted("editor.ai.revert.later"_k, static_cast<std::size_t>(view.laterRuns)));
    // Other chats' runs changed files too (they ran at the same time, or after this one): never silently clobbered.
    if (!plan.whole && !view.undo) warn(ui, "scoped", "editor.ai.revert.scoped"_k);
    if (plan.whole && !view.undo && !plan.shared.empty()) warn(ui, "tooLong", "editor.ai.revert.tooLong"_k);
    if (!plan.running.empty())
        warn(ui, "running", {"editor.ai.revert.running"_k, Json{{"chats", quoted(plan.running)}}});
    if (!plan.shared.empty() || plan.sceneShared) {
        warn(ui, "shared", "editor.ai.revert.shared"_k);
        ui.column("sharedFiles", toolui::Layout{.gap = toolui::Space::X2});
        const std::size_t shown = std::min(plan.shared.size(), kListedShared);
        for (std::size_t i = 0; i < shown; ++i)
            line(ui, std::to_string(i),
                 literal_text(plan.shared[i].file + "  (" + quoted(plan.shared[i].chats) + ")"),
                 toolui::ColorRole::Text);
        if (plan.shared.size() > shown)
            line(ui, "more", counted("editor.ai.revert.more"_k, plan.shared.size() - shown),
                 toolui::ColorRole::TextDim);
        ui.close();
        if (plan.sceneShared) warn(ui, "sceneShared", "editor.ai.revert.sceneShared"_k);
    } else {
        warn(ui, "byHand", "editor.ai.revert.byHand"_k);
    }
    line(ui, "safety", "editor.ai.revert.safety"_k, toolui::ColorRole::TextDim);
}

}  // namespace

AiRevertChoice declare_ai_revert(toolui::Ui& ui, const AiRevertView& view,
                                 std::vector<std::pair<std::string, std::string>>* nodes) {
    const bool keepable = view.keepable();
    toolui::DialogProps props;
    props.title = view.undo ? toolui::Text("editor.ai.revert.undoTitle"_k) : toolui::Text("editor.ai.revert.title"_k);
    props.message = view.undo ? toolui::Text("editor.ai.revert.undoLead"_k) : toolui::Text("editor.ai.revert.lead"_k);
    props.layout.width = 520.0f;
    props.buttons.push_back({.key = "cancel", .name = "editor.ai.revert.cancel"_k, .cancel = true});
    toolui::DialogButton go;
    go.key = "revert";
    go.name = view.undo   ? toolui::Text("editor.ai.revert.undoGo"_k)
              : keepable ? toolui::Text("editor.ai.revert.keep"_k)
                          : toolui::Text("editor.ai.revert.go"_k);
    if (keepable) go.tooltip = "editor.ai.revert.keepTip"_k;
    go.danger = true;  // Enter does not press it, and the keyboard starts on Cancel
    props.buttons.push_back(go);
    if (keepable) {
        toolui::DialogButton all;
        all.key = "all";
        all.name = "editor.ai.revert.all"_k;
        all.tooltip = "editor.ai.revert.allTip"_k;
        all.danger = true;
        props.buttons.push_back(all);
    }
    const toolui::DialogResult result =
        toolui::dialog(ui, "ai-revert", props, [&](toolui::DialogResult&) { body(ui, view); });
    if (nodes && result.node != toolui::kNoNode) {
        const std::string id(ui.node(result.node).id);
        nodes->emplace_back("ai:revert:cancel", id + "/buttons/cancel");
        nodes->emplace_back("ai:revert:confirm", id + "/buttons/revert");
        if (keepable) nodes->emplace_back("ai:revert:confirm-all", id + "/buttons/all");
    }
    if (result.chosen == "revert") return AiRevertChoice::Revert;
    if (result.chosen == "all") return AiRevertChoice::RevertAll;
    return result.chosen.empty() ? AiRevertChoice::None : AiRevertChoice::Cancel;
}

}  // namespace fa::editor
