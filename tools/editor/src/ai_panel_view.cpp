#include "ai_panel_view.h"

#include <algorithm>
#include <cmath>
#include <cstdio>

#include "fa/ai/activity.h"
#include "fa/ai/asset_cost.h"
#include "fa/core/strings.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/tabs.h"
#include "fa/toolui/widgets/text.h"

namespace fa::editor {

using toolui::operator""_k;
using toolui::NodeDesc;
using toolui::Space;

namespace {

constexpr std::size_t kHistoryShown = 30;       // the rows of the history: typing narrows them
constexpr std::size_t kActivityShown = 60;      // bytes of what the run did last
constexpr double kSpinnerStep = 0.2;            // seconds: 5 frames a second while a run is shown at work
constexpr std::uint64_t kAskBits = 0x7FFFFFFF;  // of a card's number that its block keeps

toolui::Layout wrapping_row() {
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.wrap = true;
    row.gap = Space::X8;
    row.align = toolui::Align::Center;
    row.shrink = 0.0f;
    return row;
}

toolui::Layout block() {
    toolui::Layout column;
    column.gap = Space::X4;
    column.paddingX = Space::X8;
    column.shrink = 0.0f;
    return column;
}

// Words on as many lines as they take.
void say(toolui::Ui& ui, std::string_view key, const toolui::Text& text,
         toolui::ColorRole ink = toolui::ColorRole::Text, std::optional<toolui::Icon> icon = std::nullopt) {
    NodeDesc line;
    line.role = toolui::Role::Text;
    line.name = line.text = text;
    line.look.wrap = true;
    line.decor.ink = ink;
    line.decor.icon = icon;
    ui.leaf(key, line);
}

// One line of them, cut where it has no room, with `tip` under the pointer.
void note(toolui::Ui& ui, std::string_view key, const toolui::Text& text, const toolui::Text& tip = {}) {
    toolui::LabelProps props;
    props.text = text;
    props.dim = true;
    props.tooltip = tip;
    toolui::label(ui, key, props);
}

std::string one_line(std::string_view text, std::size_t most) {
    std::string out(text.substr(0, most));
    for (char& c : out)
        if (c == '\n' || c == '\r' || c == '\t') c = ' ';
    if (text.size() > most) {
        // Never half a character.
        std::size_t end = most;
        while (end > 0 && (static_cast<unsigned char>(text[end]) & 0xC0) == 0x80) --end;
        out.resize(end);
        out += "...";
    }
    return out;
}

std::string score_text(double score) {
    if (score < 0.0) return "-";
    char out[16];
    std::snprintf(out, sizeof out, "%.1f", std::min(score, 999.0));
    return out;
}

toolui::Text kind_name(std::string_view role) {
    return role == "artCritic" ? toolui::Text("editor.ai.panel.kindArt"_k) : toolui::Text("editor.ai.panel.kindGame"_k);
}

}  // namespace

void AiPanel::declare(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    nodes_.clear();
    later_.clear();

    // Another chat: what was read and selected of the one before is let go.
    if (chat_ != state.chat) {
        chat_ = state.chat;
        conversation_.clear();
        transcript_.reset();
        lastCard_ = 0;
    }

    toolui::Layout root;
    root.grow = 1.0f;
    root.minHeight = 0.0f;
    root.gap = Space::X4;
    ui.column("ai", root);
    tabs(ui, state, host);
    if (state.sheetsShown) {
        if (host.sheets) host.sheets(ui);
    } else if (state.reviewsShown) {
        reviews(ui, state, host);
    } else {
        providers(ui, state, host);
        review_row(ui, state, host);
        usage(ui, state);
        talk(ui, state, host);
        run(ui, state, host);
        compose(ui, state, host);
    }
    review_dialog(ui, state, host);
    ui.close();

    // Last: what was pressed may move the chats this build was reading.
    if (!later_.empty()) {
        std::vector<std::function<void()>> pressed;
        pressed.swap(later_);
        for (const std::function<void()>& act : pressed) act();
        ui.invalidate();
    }
}

// ---- The chats --------------------------------------------------------------------------------------------------------

void AiPanel::tabs(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    std::vector<toolui::TabItem> items;
    items.reserve(state.chats.size());
    for (const AiChatRow& chat : state.chats) {
        toolui::TabItem item;
        item.key = chat.id;
        item.name =
            chat.title.empty() ? toolui::Text("editor.ai.panel.newChatName"_k) : toolui::literal_text(chat.title);
        item.closable = true;
        if (chat.asking) {
            item.icon = toolui::Icon::Warning;
            item.tooltip = "editor.ai.panel.askingTip"_k;
        } else if (chat.running) {
            item.icon = toolui::Icon::Refresh;
            item.tooltip = "editor.ai.panel.runningTip"_k;
        }
        items.push_back(std::move(item));
    }

    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.gap = Space::X4;
    row.align = toolui::Align::Center;
    row.shrink = 0.0f;
    ui.row("chats", row);
    toolui::TabsProps props;
    props.name = "editor.ai.panel.chats"_k;
    props.tabs = items;
    props.value = std::string(state.chat);
    props.layout.grow = 1.0f;
    props.layout.shrink = 1.0f;
    props.layout.minWidth = 0.0f;
    const toolui::TabsResult result = toolui::tabs(ui, "tabs", props);
    if (result.changed && result.value != state.chat)
        later([choose = host.selectChat, id = result.value] {
            if (choose) choose(id);
        });
    if (!result.closeRequested.empty())
        later([close = host.closeChat, id = result.closeRequested] {
            if (close) close(id);
        });

    toolui::ButtonProps add;
    add.name = "editor.ai.panel.add"_k;
    add.icon = toolui::Icon::Add;
    add.bare = true;
    add.tooltip = "editor.ai.panel.addTip"_k;
    if (toolui::button(ui, "add", add).clicked)
        later([make = host.newChat] {
            if (make) make();
        });

    toolui::ButtonProps past;
    past.name = "editor.ai.panel.history"_k;
    past.tooltip = "editor.ai.panel.historyTip"_k;
    const std::string anchor = ui.child_id("history");
    if (toolui::button(ui, "history", past).clicked) {
        historyOpen_ = !historyOpen_;
        historyDelete_.clear();
        historyQuery_.clear();
        saved_ = historyOpen_ && host.history ? host.history() : std::vector<ChatHistoryEntry>{};
        ui.invalidate();
    }
    ui.close();
    if (historyOpen_) history(ui, state, host, anchor);
}

void AiPanel::history(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host, const std::string& anchor) {
    toolui::PopoverProps props;
    props.name = "editor.ai.panel.history"_k;
    props.anchor = anchor;
    props.align = toolui::Align::End;
    props.layout.width = 360.0f;
    props.layout.maxHeight = 420.0f;
    const toolui::PopoverResult result = toolui::popover_begin(ui, "past", props);
    if (result.node != toolui::kNoNode) {
        toolui::TextFieldProps find;
        find.name = "editor.ai.panel.historySearch"_k;
        find.value = historyQuery_;
        find.placeholder = "editor.ai.panel.historyHint"_k;
        find.search = true;
        find.reportsEdits = false;
        const toolui::TextFieldResult typed = toolui::text_field(ui, "find", find);
        if (typed.changed) {
            historyQuery_ = typed.value;
            historyDelete_.clear();
            ui.invalidate();
        }
        toolui::ScrollAreaProps area;
        area.name = "editor.ai.panel.history"_k;
        area.layout.shrink = 1.0f;
        area.layout.minHeight = 0.0f;
        toolui::scroll_area_begin(ui, "rows", area);
        std::size_t shown = 0, more = 0;
        const std::string wanted = to_lower(historyQuery_);
        for (const ChatHistoryEntry& entry : saved_) {
            if (!wanted.empty() && to_lower(entry.title).find(wanted) == std::string::npos) continue;
            if (shown == kHistoryShown) {
                ++more;
                continue;
            }
            ++shown;
            const bool open = std::any_of(state.chats.begin(), state.chats.end(),
                                          [&entry](const AiChatRow& chat) { return chat.id == entry.id; });
            toolui::Layout row;
            row.direction = toolui::Direction::Row;
            row.gap = Space::X4;
            row.shrink = 0.0f;
            ui.row(entry.id, row);
            const toolui::Text title = entry.title.empty() ? toolui::Text("editor.ai.panel.untitled"_k)
                                                           : toolui::literal_text(one_line(entry.title, 80));
            toolui::ButtonProps pick;
            pick.name =
                open ? toolui::Text("editor.ai.panel.openOne"_k, Json::object({{"title", ui.strings().resolve(title)}}))
                     : title;
            pick.tooltip =
                toolui::Text("editor.ai.panel.openTip"_k, Json::object({{"when", format_date_time(entry.updated)}}));
            pick.layout.grow = 1.0f;
            pick.layout.shrink = 1.0f;
            pick.layout.minWidth = 0.0f;
            if (toolui::button(ui, "open", pick).clicked) {
                historyOpen_ = false;
                later([reopen = host.reopenChat, id = entry.id] {
                    if (reopen) reopen(id);
                });
            }
            const bool sure = historyDelete_ == entry.id;
            const bool working = host.chatBusy && host.chatBusy(entry.id);
            toolui::ButtonProps drop;
            drop.name = sure ? toolui::Text("editor.ai.panel.deleteSure"_k) : toolui::Text("editor.ai.panel.delete"_k);
            drop.style = sure ? toolui::ButtonStyle::Danger : toolui::ButtonStyle::Plain;
            drop.tooltip = "editor.ai.panel.deleteTip"_k;
            drop.enabled = !working;
            drop.reason = "editor.ai.panel.deleteBusy"_k;
            if (toolui::button(ui, "delete", drop).clicked) {
                if (sure) {
                    historyDelete_.clear();
                    later([this, erase = host.eraseChat, list = host.history, id = entry.id] {
                        if (erase) erase(id);
                        if (list) saved_ = list();
                    });
                } else {
                    historyDelete_ = entry.id;
                    ui.invalidate();
                }
            }
            ui.close();
        }
        if (saved_.empty())
            say(ui, "none", "editor.ai.panel.historyEmpty"_k, toolui::ColorRole::TextDim);
        else if (!shown)
            say(ui, "none", "editor.ai.panel.historyNone"_k, toolui::ColorRole::TextDim);
        if (more)
            say(ui, "more", toolui::Text("editor.ai.panel.historyMore"_k, Json::object({{"count", more}})),
                toolui::ColorRole::TextDim);
        toolui::scroll_area_end(ui);
    }
    toolui::popover_end(ui, result);
    if (result.closed) {
        historyOpen_ = false;
        saved_.clear();
        ui.invalidate();
    }
}

// ---- What is above the conversation -----------------------------------------------------------------------------------

void AiPanel::providers(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    if (state.providers == AiProviders::Ready && state.configError.empty()) return;
    ui.column("providers", block());
    if (state.providers == AiProviders::Detecting) {
        say(ui, "detecting", "editor.ai.panel.detecting"_k, toolui::ColorRole::TextDim);
    } else if (state.providers == AiProviders::NotStarted) {
        say(ui, "detecting", "editor.ai.panel.notStarted"_k, toolui::ColorRole::TextDim);
    } else if (state.providers == AiProviders::None) {
        say(ui, "none", "editor.ai.panel.noProvider"_k, toolui::ColorRole::Text, toolui::Icon::Warning);
        say(ui, "help",
            state.localListed ? toolui::Text("editor.ai.panel.helpLocal"_k) : toolui::Text("editor.ai.panel.help"_k),
            toolui::ColorRole::TextDim);
        ui.row("buttons", wrapping_row());
        toolui::ButtonProps docs;
        docs.name = "editor.ai.panel.openDocs"_k;
        if (toolui::button(ui, "docs", docs).clicked)
            later([open = host.openProviderDocs] {
                if (open) open();
            });
        toolui::ButtonProps again;
        again.name = "editor.ai.panel.redetect"_k;
        if (toolui::button(ui, "redetect", again).clicked)
            later([detect = host.redetect] {
                if (detect) detect();
            });
        ui.close();
    }
    if (!state.configError.empty())
        say(ui, "config", toolui::Text("editor.ai.panel.configError"_k, Json::object({{"error", state.configError}})),
            toolui::ColorRole::Danger, toolui::Icon::Error);
    ui.close();
}

void AiPanel::review_row(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    toolui::Layout row = wrapping_row();
    row.paddingX = Space::X8;
    ui.row("review", row);
    note(ui, "label", "editor.ai.panel.review"_k);
    const auto ask = [&](const char* key, const char* kind, const char* track, const toolui::Text& name,
                         const toolui::Text& tip) {
        toolui::ButtonProps props;
        props.name = name;
        props.tooltip = tip;
        props.enabled = !state.reviewBusy && !state.gameRuns;
        props.reason =
            state.gameRuns ? toolui::Text("editor.ai.panel.gameRuns"_k) : toolui::Text("editor.ai.panel.reviewBusy"_k);
        node(track, ui.child_id(key));
        if (toolui::button(ui, key, props).clicked) {
            reviewAsk_ = kind;
            ui.invalidate();
        }
    };
    const bool artOff = host.reviewRole && host.reviewRole("art").off;
    const bool gameOff = host.reviewRole && host.reviewRole("game").off;
    ask("art", "art", "ai:review:art", "editor.ai.panel.art"_k,
        artOff ? toolui::Text("editor.ai.panel.artTipOff"_k) : toolui::Text("editor.ai.panel.artTip"_k));
    ask("game", "game", "ai:review:game", "editor.ai.panel.game"_k,
        gameOff ? toolui::Text("editor.ai.panel.gameTipOff"_k) : toolui::Text("editor.ai.panel.gameTip"_k));
    toolui::ButtonProps list;
    list.name = "editor.ai.panel.reviews"_k;
    list.tooltip = "editor.ai.panel.reviewsTip"_k;
    node("ai:review:list", ui.child_id("list"));
    if (toolui::button(ui, "list", list).clicked)
        later([show = host.showReviews] {
            if (show) show(true);
        });
    if (!state.reviewRunning.empty()) {
        const Json at = Json::object({{"n", state.reviewAt}, {"count", state.reviewOf}});
        note(ui, "progress",
             state.reviewRunning == "art" ? toolui::Text("editor.ai.panel.artProgress"_k, at)
                                          : toolui::Text("editor.ai.panel.gameProgress"_k, at));
    }
    ui.close();
}

void AiPanel::usage(toolui::Ui& ui, const AiPanelState& state) {
    const bool plan = state.limits && !state.limits->windows.empty();
    const ai::Usage& u = state.usage;
    const bool tokens = u.inputTokens || u.outputTokens || u.cacheReadTokens || u.cacheCreationTokens;
    const bool unknown = state.limitsExpected && !plan;  // nothing of the plan yet
    if (!state.contextTokens && state.cost <= 0.0 && !tokens && !unknown) return;
    toolui::Layout row = wrapping_row();
    row.paddingX = Space::X8;
    ui.row("usage", row);
    if (state.contextTokens) {
        const bool known = state.contextWindow > 0;
        const toolui::Text words = known ? toolui::Text("editor.ai.panel.contextOf"_k,
                                                        Json::object({{"used", format_tokens(state.contextTokens)},
                                                                      {"window", format_tokens(state.contextWindow)}}))
                                         : toolui::Text("editor.ai.panel.context"_k,
                                                        Json::object({{"used", format_tokens(state.contextTokens)}}));
        const float used =
            known ? float(std::min(1.0, double(state.contextTokens) / double(state.contextWindow))) : 0.0f;
        std::string tip = ui.strings().resolve("editor.ai.panel.contextTip"_k);
        const ai::ContextSplit& split = state.split;
        if (split.known()) {
            // Estimates from the request's size, not the provider's count.
            const auto tokens_of = [](u64 bytes) { return format_tokens(ai::estimate_tokens(bytes)); };
            tip += "\n" + ui.strings().resolve("editor.ai.panel.splitTitle"_k);
            tip +=
                "\n" + ui.strings().resolve(toolui::Text(split.catalogCount > 0 ? "editor.ai.panel.splitCatalog"_k
                                                                                : "editor.ai.panel.splitSystem"_k,
                                                         Json::object({{"tokens", tokens_of(split.systemBytes)},
                                                                       {"count", split.catalogCount},
                                                                       {"catalog", tokens_of(split.catalogBytes)}})));
            tip += "\n" + ui.strings().resolve(toolui::Text(
                              "editor.ai.panel.splitTools"_k,
                              Json::object({{"tokens", tokens_of(split.toolBytes)}, {"count", split.toolCount}})));
            tip += "\n" +
                   ui.strings().resolve(toolui::Text("editor.ai.panel.splitTalk"_k,
                                                     Json::object({{"tokens", tokens_of(split.conversationBytes)}})));
        }
        NodeDesc label;
        label.role = toolui::Role::Text;
        label.name = label.text = words;
        label.tooltip = toolui::literal_text(tip);
        label.look.tabular = true;
        label.input.hover = true;
        if (used >= 0.9f) label.decor.icon = toolui::Icon::Warning;
        ui.leaf("context", label);
        if (known) {
            toolui::ProgressProps bar;
            bar.name = words;
            bar.value = used;
            bar.showPercent = false;
            bar.tooltip = toolui::literal_text(tip);
            bar.layout.width = 120.0f;
            toolui::progress(ui, "bar", bar);
        }
    }
    if (state.cost > 0.0) {
        char cost[32];
        std::snprintf(cost, sizeof cost, "%.4f", std::min(state.cost, 1e9));
        const Json args = Json::object({{"cost", cost}});
        note(ui, "cost",
             state.limitsExpected ? toolui::Text("editor.ai.panel.costPlan"_k, args)
                                  : toolui::Text("editor.ai.panel.cost"_k, args),
             "editor.ai.panel.costTip"_k);
    }
    if (tokens)
        note(ui, "tokens",
             toolui::Text("editor.ai.panel.tokens"_k,
                          Json::object({{"input", format_tokens(u.inputTokens)},
                                        {"output", format_tokens(u.outputTokens)},
                                        {"cache", format_tokens(u.cacheReadTokens + u.cacheCreationTokens)}})),
             "editor.ai.panel.tokensTip"_k);
    if (unknown) note(ui, "later", "editor.ai.panel.planLater"_k);
    ui.close();
}

// ---- The conversation -------------------------------------------------------------------------------------------------

void AiPanel::talk(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    static const std::vector<ChatItem> none;
    const std::vector<ChatItem>& items = state.items ? *state.items : none;
    conversation_.set_labels(ai_labels(ui.strings()));
    conversation_.set_changes(host.changes);
    // A long chat is read over a few frames, so that none of them waits for it.
    if (!conversation_.sync(items, AiConversation::kSyncBytes)) ui.wake_in(0.0);
    asks_.clear();
    for (const AiPanelCard& card : state.cards) {
        AiAsk ask;
        ask.id = card.id;
        ask.title = ui.strings().resolve("editor.ai.panel.askTitle"_k);
        ask.what =
            card.title + "\n" + card.what + "\n" +
            ui.strings().resolve(toolui::Text("editor.ai.block.estimate"_k, Json::object({{"value", card.estimate}})));
        if (!card.prompt.empty())
            ask.prompt =
                ui.strings().resolve(toolui::Text("editor.ai.panel.prompt"_k, Json::object({{"value", card.prompt}})));
        asks_.push_back(std::move(ask));
    }
    conversation_.set_asks(asks_);
    // A question that has just arrived is brought into sight.
    const std::uint64_t newest = state.cards.empty() ? 0 : state.cards.back().id;
    if (newest && newest != lastCard_) transcript_.to_end();
    lastCard_ = newest;

    AiTranscriptHost view;
    view.isLink = host.isLink;
    view.openLink = [this, &host](const std::string& target) {
        later([open = host.openLink, target] {
            if (open) open(target);
        });
    };
    view.picture = host.compose.picture;
    view.full = host.fullPicture;
    view.fold = [this, &items](std::size_t i, bool open) { conversation_.set_open(i, open, items); };
    view.stale = host.staleChange;
    // Keep, undo, put back and open on a block of changes: the entries it stands for.
    const auto change = [this, &items, &host](const AiBlock& b, const std::string& act) {
        if (act == "compare") return host.change ? host.change(b.item, 0, 0, act) : void();
        if (!b.changes) return;
        conversation_.keep_model(b.item);
        std::size_t first = 0, count = b.changes->changes.size();
        if (b.kind == AiBlockKind::ChangeEntry) {
            first = b.row;
            count = 1;
        } else if (b.kind == AiBlockKind::ChangeGroup && b.row < b.changes->groups.size()) {
            const ChangeGroup& group = b.changes->groups[b.row];
            first = group.first;
            count = group.count;
            if (act == "open" && group.isFile) {
                later([open = host.openLink, path = group.path] {
                    if (open) open(path);
                });
                return;
            }
        }
        const std::size_t item = b.item;
        later([act_ = host.change, item, first, count, act] {
            if (act_) act_(item, first, count, act);
        });
        // "Keep all" also folds the block.
        if (act == "keep" && (b.kind == AiBlockKind::Change || b.kind == AiBlockKind::ChangeFoot))
            later([this, item, all = &items] {
                conversation_.set_item_open(static_cast<std::uint32_t>(item), false, *all);
            });
    };
    view.change = [change](const AiBlock& b, std::string_view act) { change(b, std::string(act)); };
    view.buttons = [&state, &host](const AiBlock& b, std::vector<AiBlockButton>& out) {
        const auto add = [&out](const char* key, const char* track, const toolui::Text& name, const toolui::Text& tip) {
            AiBlockButton button{key, track, name, tip};
            out.push_back(std::move(button));
        };
        if (b.kind == AiBlockKind::Permission) {
            // None of the three is the one Enter presses, and none has a shortcut.
            add("yes", "ai:approve:yes", "editor.ai.panel.approve"_k, "editor.ai.panel.approveTip"_k);
            add("all", "ai:approve:all", "editor.ai.panel.approveAll"_k, "editor.ai.panel.approveAllTip"_k);
            add("cancel", "ai:approve:cancel", "editor.ai.panel.refuse"_k, "editor.ai.panel.refuseTip"_k);
            return;
        }
        if (b.kind == AiBlockKind::ChangeAsk) {
            // None of the three is the one Enter presses, and none has a shortcut.
            add("overwrite", "ai:change:overwrite", "editor.ai.changes.overwrite"_k,
                "editor.ai.changes.overwriteTip"_k);
            add("skip", "ai:change:skip", "editor.ai.changes.skip"_k, "editor.ai.changes.skipTip"_k);
            add("cancel", "ai:change:cancel", "editor.ai.changes.cancel"_k, "editor.ai.changes.cancelTip"_k);
        } else if ((b.kind == AiBlockKind::Change || b.kind == AiBlockKind::ChangeFoot) && !b.reverted) {
            if (b.changes && b.row > 0)
                add("keep", "ai:change:keepAll", "editor.ai.changes.keepAll"_k, "editor.ai.changes.keepAllTip"_k);
            add("revert", "ai:revert", "editor.ai.panel.revert"_k, "editor.ai.panel.revertTip"_k);
            if (host.compare && (b.changes || b.sceneChanged)) {
                const AiCompareButton compare = host.compare(b.item);
                add("compare", "ai:change:compare",
                    compare.open ? "editor.ai.changes.compareClose"_k : "editor.ai.changes.compare"_k,
                    "editor.ai.changes.compareTip"_k);
                out.back().enabled = compare.reason.empty();
                out.back().reason = compare.reason;
            }
        } else if (b.kind == AiBlockKind::Revert && !b.isUndo && !b.undone)
            add("undoRevert", "ai:undo-revert", "editor.ai.panel.undoRevert"_k, "editor.ai.panel.undoRevertTip"_k);
        else
            return;
        for (AiBlockButton& button : out) {
            if (button.key == std::string_view("keep") || button.key == std::string_view("cancel") ||
                button.key == std::string_view("compare"))
                continue;
            button.enabled = !state.busy && !state.gameRuns;
            button.reason =
                state.gameRuns ? toolui::Text("editor.ai.panel.gameRuns"_k) : toolui::Text("editor.ai.compose.busy"_k);
        }
    };
    view.press = [this, &state, &host, change](const AiBlock& b, const std::string& key) {
        const std::size_t item = b.item;
        if (b.kind == AiBlockKind::ChangeAsk || key == "keep" || key == "compare") return change(b, key);
        if (key == "revert" || key == "undoRevert") {
            later([act = key == "revert" ? host.revert : host.undoRevert, item] {
                if (act) act(item);
            });
            return;
        }
        for (const AiPanelCard& card : state.cards) {
            if ((card.id & kAskBits) != (b.item & kAskBits)) continue;
            const AiAnswer answer = key == "yes" ? AiAnswer::Yes : key == "all" ? AiAnswer::All : AiAnswer::Cancel;
            later([act = host.answer, id = card.id, answer] {
                if (act) act(id, answer);
            });
            return;
        }
    };
    view.sheet = [this, &host](const std::string& sheet, int n) {
        later([act = host.openSheet, sheet, n] {
            if (act) act(sheet, n);
        });
    };
    view.attach = [this, &host](const std::string& path) {
        later([attach = host.compose.attach, path] {
            if (attach) attach(path);
        });
    };
    toolui::Layout room;
    room.grow = 1.0f;
    room.shrink = 1.0f;
    room.minHeight = 80.0f;
    ui.column("talk", room);
    transcript_.declare(ui, "conversation", conversation_, view);
    ui.close();
    for (const auto& [name, id] : transcript_.tracked()) node(name, id);
}

// ---- The run at work --------------------------------------------------------------------------------------------------

void AiPanel::run(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    if (!state.playNotice.empty()) {
        toolui::Layout row = wrapping_row();
        row.paddingX = Space::X8;
        ui.row("notice", row);
        note(ui, "words", toolui::literal_text(std::string(state.playNotice)),
             toolui::literal_text(std::string(state.playNotice)));
        toolui::ButtonProps add;
        add.name = "editor.ai.panel.attach"_k;
        add.tooltip = "editor.ai.compose.attachSessionTip"_k;
        if (toolui::button(ui, "attach", add).clicked)
            later([attach = host.compose.attachSession] {
                if (attach) attach();
            });
        ui.close();
    }
    if (!state.running) return;
    ui.column("run", block());
    if (state.detached) {
        node("ai:detached", ui.child_id("detached"));
        say(ui, "detached", "editor.ai.panel.detached"_k, toolui::ColorRole::Text, toolui::Icon::Info);
    }

    toolui::Layout pulse;
    pulse.direction = toolui::Direction::Row;
    pulse.gap = Space::X8;
    pulse.align = toolui::Align::Center;
    pulse.shrink = 0.0f;
    ui.row("pulse", pulse);
    {
        // Three dots, one lit: a few frames a second while a run is in sight, none otherwise.
        const float s = ui.scale();
        NodeDesc dots;
        dots.kind = "aiSpinner";
        dots.role = toolui::Role::Text;
        dots.name = "editor.ai.panel.working"_k;
        dots.layout.width = 24.0f;
        dots.layout.height = 8.0f;
        dots.layout.shrink = 0.0f;
        auto canvas = std::make_shared<toolui::Canvas>();
        canvas->width = 24.0f * s;
        canvas->height = 8.0f * s;
        const bool still = ui.input_settings().reduceMotion;
        const int phase = still ? -1 : static_cast<int>(std::fmod(ui.now() / kSpinnerStep, 3.0));
        for (int i = 0; i < 3; ++i)
            canvas->under.push_back(
                {{float(i) * 9.0f * s, 1.0f * s, 6.0f * s, 6.0f * s},
                 ui.theme().color(i == phase ? toolui::ColorRole::Text : toolui::ColorRole::LineStrong),
                 3.0f * s});
        dots.canvas = std::move(canvas);
        ui.leaf("spinner", dots);
        if (!still) ui.wake_in(kSpinnerStep);

        std::string words = ui.strings().resolve(
            toolui::Text("editor.ai.panel.status"_k, Json::object({{"elapsed", ai::format_duration(state.elapsed)},
                                                                   {"idle", ai::format_duration(state.idle)}})));
        if (!state.activity.empty()) words += "  |  " + one_line(state.activity, kActivityShown);
        if (state.assetSpent > 0.0)
            words += "  |  " +
                     ui.strings().resolve(toolui::Text("editor.ai.panel.assets"_k,
                                                       Json::object({{"value", ai::format_usd(state.assetSpent)}})));
        // It changes with the clock: the second it says, not the frame, asks for the next build.
        ui.wake_in(1.0);
        node("ai:status", ui.child_id("status"));
        note(ui, "status", toolui::literal_text(words), toolui::literal_text(words));
    }
    ui.close();

    for (const AiPanelLock& lock : state.locks) {
        toolui::Layout row = wrapping_row();
        ui.row("lock:" + lock.folder, row);
        note(ui, "words", toolui::Text("editor.ai.panel.lock"_k, Json::object({{"folder", lock.label}})));
        toolui::ButtonProps free;
        free.name = "editor.ai.panel.release"_k;
        free.tooltip = toolui::Text("editor.ai.panel.releaseTip"_k, Json::object({{"folder", lock.label}}));
        node("ai:lock:release:" + lock.folder, ui.child_id("release"));
        if (toolui::button(ui, "release", free).clicked)
            later([release = host.releaseLock, folder = lock.folder] {
                if (release) release(folder);
            });
        ui.close();
    }
    if (state.moreLocks)
        note(ui, "more", toolui::Text("editor.ai.panel.moreLocks"_k, Json::object({{"count", state.moreLocks}})));

    if (state.stuck) {
        node("ai:stuck", ui.child_id("stuck"));
        say(ui, "stuck",
            toolui::Text("editor.ai.panel.stuck"_k, Json::object({{"time", ai::format_duration(state.idle)}})),
            toolui::ColorRole::Text, toolui::Icon::Warning);
        ui.row("stuckButtons", wrapping_row());
        toolui::ButtonProps stop;
        stop.name = "editor.ai.compose.stop"_k;
        stop.tooltip = "editor.ai.panel.stuckStopTip"_k;
        node("ai:stuck:stop", ui.child_id("stop"));
        if (toolui::button(ui, "stop", stop).clicked)
            later([act = host.stuckStop] {
                if (act) act();
            });
        toolui::ButtonProps check;
        check.name = "editor.ai.panel.check"_k;
        check.tooltip = "editor.ai.panel.checkTip"_k;
        node("ai:stuck:check", ui.child_id("check"));
        if (toolui::button(ui, "check", check).clicked)
            later([act = host.stuckCheck] {
                if (act) act();
            });
        ui.close();
    }
    ui.close();
}

// ---- The field --------------------------------------------------------------------------------------------------------

void AiPanel::compose(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    const i64 now = state.now;
    plan_.clear();
    if (state.limits) {
        const std::string provider(state.limitsName);
        for (const ai::LimitWindow& window : sorted_limits(state.limits->windows)) {
            const LimitView v = limit_view(window, now);
            const std::string percent = format_percent(v.used);
            AiPlanRow row;
            row.label =
                v.known ? ui.strings().resolve(toolui::Text("editor.ai.panel.planUsed"_k,
                                                            Json::object({{"label", v.label}, {"percent", percent}})))
                        : v.label;
            row.used = float(std::clamp(v.used, 0.0, 1.0));
            const toolui::TextKey reset = v.resetsAt <= 0 ? "editor.ai.panel.resetUnknown"_k
                                          : v.wasReset    ? "editor.ai.panel.resetAt"_k
                                                          : "editor.ai.panel.resets"_k;
            row.reset = ui.strings().resolve(toolui::Text(
                reset, Json::object({{"time", v.resetsAt > 0 ? format_clock(v.resetsAt, now) : std::string()}})));
            row.tip = ui.strings().resolve(
                v.known ? toolui::Text("editor.ai.panel.planTip"_k,
                                       Json::object({{"label", v.label}, {"percent", percent}}))
                        : toolui::Text("editor.ai.panel.planTipUnknown"_k, Json::object({{"label", v.label}})));
            if (v.wasReset)
                row.tip += "\n" + ui.strings().resolve(toolui::Text("editor.ai.panel.planWasReset"_k,
                                                                    Json::object({{"provider", provider}})));
            else if (v.resetsAt > 0)
                row.tip +=
                    "\n" + ui.strings().resolve(toolui::Text("editor.ai.panel.planResets"_k,
                                                             Json::object({{"time", format_date_time(v.resetsAt)}})));
            if (state.limits->updated > 0)
                row.tip +=
                    "\n" +
                    ui.strings().resolve(toolui::Text(
                        "editor.ai.panel.planAsOf"_k,
                        Json::object({{"time", format_clock(state.limits->updated, now)}, {"provider", provider}})));
            plan_.push_back(std::move(row));
        }
    }
    AiComposerState field;
    field.chat = state.chat;
    field.draft = state.draft;
    if (state.items) field.items = *state.items;
    field.pending = state.pending;
    field.plan = plan_;
    field.provider = state.provider;
    field.running = state.running;
    field.gameRuns = state.gameRuns;
    field.noProvider = state.noProvider;
    field.otherRunning = state.otherRunning;
    field.atCap = state.atCap;
    const std::string root = ui.child_id("compose");
    composer_.declare(ui, "compose", field, host.compose);
    node("ai:input", root + "/message/view");
    node("ai:input:grip", root + "/grip");
    node("ai:run", root + "/buttons/run");
    node("ai:stop", root + "/buttons/stop");
}

// ---- The reviews ------------------------------------------------------------------------------------------------------

void AiPanel::reviews(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    toolui::Layout root;
    root.grow = 1.0f;
    root.minHeight = 0.0f;
    root.gap = Space::X8;
    root.paddingX = root.paddingY = Space::X8;
    ui.column("reviews", root);
    toolui::ButtonProps back;
    back.name = "editor.ai.panel.back"_k;
    back.icon = toolui::Icon::ChevronLeft;
    back.tooltip = "editor.ai.panel.backTip"_k;
    back.layout.alignSelf = toolui::Align::Start;
    node("ai:review:back", ui.child_id("back"));
    if (toolui::button(ui, "back", back).clicked)
        later([show = host.showReviews] {
            if (show) show(false);
        });
    if (!state.reviews || state.reviews->empty()) {
        say(ui, "empty", "editor.ai.panel.noReviews"_k, toolui::ColorRole::TextDim);
        ui.close();
        return;
    }
    const ai::Review* chosen = &state.reviews->front();
    for (const ai::Review& r : *state.reviews)
        if (r.id == state.review) chosen = &r;

    toolui::ScrollAreaProps area;
    area.name = "editor.ai.panel.reviewList"_k;
    area.layout.maxHeight = 150.0f;
    area.layout.shrink = 0.0f;
    toolui::scroll_area_begin(ui, "list", area);
    for (const ai::Review& r : *state.reviews) {
        toolui::ButtonProps row;
        row.name = toolui::literal_text(r.time + "  " + ui.strings().resolve(kind_name(r.role)) + "  " +
                                        score_text(r.score) + "  " + r.persona + "  " + r.gameVersion);
        row.style = toolui::ButtonStyle::Toggle;
        row.on = &r == chosen;
        row.layout.shrink = 0.0f;
        if (toolui::button(ui, r.id, row).clicked)
            later([choose = host.selectReview, id = r.id] {
                if (choose) choose(id);
            });
    }
    toolui::scroll_area_end(ui);

    const ai::Review& r = *chosen;
    say(ui, "score", toolui::Text("editor.ai.panel.score"_k, Json::object({{"score", score_text(r.score)}})));
    const Json meta = Json::object({{"persona", r.persona}, {"time", r.time}, {"model", r.model}});
    say(ui, "meta",
        r.model.empty() ? toolui::Text("editor.ai.panel.meta"_k, meta)
                        : toolui::Text("editor.ai.panel.metaModel"_k, meta),
        toolui::ColorRole::TextDim);
    if (!r.subScores.empty()) {
        std::string subs;
        for (const auto& [name, value] : r.subScores)
            subs += (subs.empty() ? "" : "   ") + name + " " + score_text(value);
        say(ui, "subs", toolui::literal_text(subs), toolui::ColorRole::TextDim);
    }
    if (r.pixelArt.is_object()) {  // the pixel-art checklist: one score per rule, the notes under the pointer
        std::string rules, notes;
        for (auto it = r.pixelArt.begin(); it != r.pixelArt.end(); ++it) {
            const Json& rule = it.value();
            double value = -1.0;
            std::string why;
            if (rule.is_object()) {  // a reviewer wrote it: anything may be there
                if (const auto score = rule.find("score"); score != rule.end() && score->is_number())
                    value = score->get<double>();
                if (const auto said = rule.find("note"); said != rule.end() && said->is_string())
                    why = said->get<std::string>();
            }
            rules += (rules.empty() ? "" : "   ") + it.key() + " " + score_text(value);
            if (!why.empty()) notes += (notes.empty() ? "" : "\n") + it.key() + ": " + why;
        }
        NodeDesc line;
        line.role = toolui::Role::Text;
        line.name = line.text = toolui::Text("editor.ai.panel.pixel"_k, Json::object({{"rules", rules}}));
        line.tooltip = toolui::literal_text(notes);
        line.look.wrap = true;
        line.decor.ink = toolui::ColorRole::TextDim;
        line.input.hover = !notes.empty();
        ui.leaf("pixel", line);
    }

    if (reportOf_ != r.id) {
        reportOf_ = r.id;
        report_.set_text(r.text);
    }
    toolui::TextEditorProps text;
    text.name = "editor.ai.panel.report"_k;
    text.readOnly = true;
    text.wrap = true;
    text.lineNumbers = text.currentLine = text.monospace = text.tabIndents = false;
    text.layout.grow = 1.0f;
    text.layout.shrink = 1.0f;
    text.layout.minHeight = 80.0f;
    toolui::text_editor(ui, "report", report_, text);

    ui.row("actions", wrapping_row());
    toolui::ButtonProps send;
    send.name = "editor.ai.panel.send"_k;
    send.tooltip = "editor.ai.panel.sendTip"_k;
    send.enabled = !state.sendBusy && !state.gameRuns;
    send.reason =
        state.gameRuns ? toolui::Text("editor.ai.panel.gameRuns"_k) : toolui::Text("editor.ai.panel.sendBusy"_k);
    node("ai:review:send", ui.child_id("send"));
    if (toolui::button(ui, "send", send).clicked)
        later([act = host.sendReview, review = r] {  // a copy: sending may read the list again
            if (act) act(review);
        });
    toolui::ButtonProps copy;
    copy.name = "editor.ai.block.copy"_k;
    if (toolui::button(ui, "copy", copy).clicked) ui.clipboard().set(r.text);
    ui.close();
    note(ui, "path", toolui::literal_text(r.path), toolui::literal_text(r.path));
    ui.close();
}

// A review costs tokens: the buttons only ask, Start runs it.
void AiPanel::review_dialog(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host) {
    if (reviewAsk_.empty() || !state.reviewCount || !state.reviewFocus) return;
    const bool art = reviewAsk_ == "art";
    const int most = std::max(1, state.maxReviewers);
    const int count = std::clamp(*state.reviewCount, 1, most);
    const AiPanelReviewRole who = host.reviewRole ? host.reviewRole(reviewAsk_) : AiPanelReviewRole{};

    toolui::DialogProps props;
    props.title = "editor.ai.panel.startTitle"_k;
    // Neither is the main one: no key pressed by habit starts what costs money.
    props.buttons = {{.key = "cancel", .name = "editor.ai.panel.refuse"_k, .cancel = true},
                     {.key = "start",
                      .name = "editor.ai.panel.start"_k,
                      .enabled = !state.reviewBusy && !state.gameRuns,
                      .reason = state.gameRuns ? toolui::Text("editor.ai.panel.gameRuns"_k)
                                               : toolui::Text("editor.ai.panel.reviewBusy"_k)}};
    props.layout.width = 440.0f;
    const std::string id = ui.child_id("aireview");
    toolui::DialogResult answer = toolui::dialog_begin(ui, "aireview", props);
    const Json n = Json::object({{"count", count}});
    say(ui, "summary",
        art ? toolui::Text("editor.ai.panel.artSummary"_k, n) : toolui::Text("editor.ai.panel.gameSummary"_k, n));
    const Json by = Json::object(
        {{"role", who.name}, {"who", who.model.empty() ? who.provider : who.provider + " / " + who.model}});
    say(ui, "role",
        who.off ? toolui::Text("editor.ai.panel.roleOff"_k, by) : toolui::Text("editor.ai.panel.role"_k, by),
        toolui::ColorRole::TextDim);
    say(ui, "about", art ? toolui::Text("editor.ai.panel.artAbout"_k) : toolui::Text("editor.ai.panel.gameAbout"_k));
    say(ui, "costs", "editor.ai.panel.reviewCosts"_k);
    toolui::NumberFieldProps number;
    number.name = "editor.ai.panel.reviewers"_k;
    number.value = count;
    number.min = 1.0;
    number.max = most;
    number.step = 1.0;
    number.decimals = 0;
    number.reportsEdits = false;
    number.tooltip = toolui::Text("editor.ai.panel.reviewersTip"_k, Json::object({{"max", most}}));
    const toolui::NumberFieldResult typed = toolui::number_field(ui, "count", number);
    if (typed.changed && std::isfinite(typed.value)) {
        *state.reviewCount = static_cast<int>(std::clamp(std::round(typed.value), 1.0, double(most)));
        ui.invalidate();
    }
    toolui::TextFieldProps focus;
    focus.name = "editor.ai.panel.focus"_k;
    focus.value = *state.reviewFocus;
    focus.placeholder = "editor.ai.panel.focusHint"_k;
    focus.tooltip = "editor.ai.panel.focusTip"_k;
    focus.reportsEdits = false;
    const toolui::TextFieldResult looked = toolui::text_field(ui, "focus", focus);
    if (looked.changed) *state.reviewFocus = looked.value;
    toolui::dialog_end(ui, props, answer);
    node("ai:review:start", id + "/buttons/start");
    node("ai:review:cancel", id + "/buttons/cancel");
    if (!answer.chosen.empty()) {
        if (answer.chosen == "start")
            later([start = host.startReview, kind = reviewAsk_] {
                if (start) start(kind);
            });
        reviewAsk_.clear();
        ui.invalidate();
    }
}

}  // namespace fa::editor
