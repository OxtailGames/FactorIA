// The Memory window (AI > Memory...; docs/editor/EDITOR_ASSISTANT.md, "Memory window"): what the assistant remembers about the open
// project, by kind. The logic (the commands, the grouping, the undo, Tidy on a worker thread) is in ai_memory_model.h; this file only
// draws it and passes the clicks on.
#include <algorithm>
#include <cfloat>
#include <ctime>
#include <functional>

#include "editor_internal.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

const char* const kKindItems[] = {"fact", "decision", "preference"};

const char* kind_tip(std::string_view kind) {
    if (kind == "fact") return "Something true about the project.";
    if (kind == "decision") return "Something you chose.";
    return "How you like things done.";
}

ImVec4 source_colour(std::string_view source) {
    if (source == "user") return ImVec4(0.55f, 0.85f, 0.6f, 1);
    if (source == "savers") return ImVec4(0.85f, 0.75f, 0.5f, 1);
    return ImVec4(0.55f, 0.75f, 1.0f, 1);
}

const char* source_tip(std::string_view source) {
    if (source == "user") return "user: you wrote it (in this window or through a command you ran).";
    if (source == "savers") return "savers: a project fact the token savers found and you accepted.";
    return "ai: the assistant kept it. Check it: an AI can be wrong. Edit it and it becomes yours.";
}

int kind_index(std::string_view kind) {
    for (int i = 0; i < 3; ++i)
        if (kind == kKindItems[i]) return i;
    return 0;
}

long long now_epoch() { return memory_epoch_seconds(ai::memory_now()); }

}  // namespace

void Editor::open_ai_memory() {
    if (projectDir_.empty()) {
        notify("Open a project first: the memory belongs to a project.", 1);
        return;
    }
    showAiMemory_ = true;
    aiMemoryFocus_ = true;
    if (aiMemory_ && aiMemory_->project_dir() == projectDir_ && !aiMemory_->tidy_running()) {
        aiMemory_->refresh();
        aiMemory_->dismiss_tidy();  // a preview from an earlier visit describes a file that may be different now
    }
}

void Editor::reset_ai_memory_state() {
    aiMemory_.reset();  // a Tidy still running is cancelled and joined
    aiMemoryUi_ = AiMemoryUi{};
    showAiMemory_ = false;
    aiMemoryFocus_ = false;
}

void Editor::draw_ai_memory_window() {
    if (!showAiMemory_) return;
    if (projectDir_.empty()) {
        showAiMemory_ = false;
        return;
    }
    if (!aiMemory_ || aiMemory_->project_dir() != projectDir_) {
        aiMemory_.reset();
        aiMemoryUi_ = AiMemoryUi{};
        ai::AiCommandOptions ao;
        ao.loadConfig = [this]() -> Result<ai::AiConfig> {
            return ai_project_config(true);
        };  // also from Tidy's thread
        ao.providerFactory = aiFactory_;
        aiMemory_ = std::make_unique<AiMemoryModel>(projectDir_, std::move(ao));
        aiMemory_->refresh();
    }
    AiMemoryModel& m = *aiMemory_;
    AiMemoryUi& ui = aiMemoryUi_;
    m.poll_tidy();
    const double now = ImGui::GetTime();
    // An agent (or a Tidy of the automatic pass) may have written the file: one stat per second, never a read per frame.
    if (files_due(ui.lastCheck, ui.seen, 1.0) && !m.tidy_running() && m.changed_on_disk()) m.refresh();

    const ImGuiViewport* vp = ImGui::GetMainViewport();
    ImGui::SetNextWindowSize(fit_work_area(ImVec2(760, 640)), ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowPos(ImVec2(vp->WorkPos.x + vp->WorkSize.x * 0.5f, vp->WorkPos.y + vp->WorkSize.y * 0.5f),
                            ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    if (aiMemoryFocus_) {
        ImGui::SetNextWindowFocus();
        aiMemoryFocus_ = false;
    }
    if (!ImGui::Begin("Memory###AiMemory", &showAiMemory_, ImGuiWindowFlags_NoDocking)) {
        ImGui::End();
        return;
    }
    const bool busy = m.tidy_running();
    std::function<void()>
        later;  // the one change of this frame: made after the lists are drawn (it reads the file again)
    const long long nowSec = now_epoch();

    ImGui::PushTextWrapPos(0);
    ImGui::TextDisabled(
        "What the assistant remembers about this project between chats. It is kept in .factoria/ai/memory.json on this "
        "computer (not in the project's git); the newest entries go into each chat's prompt. Text between <private> "
        "and "
        "</private> is never stored.");
    ImGui::PopTextWrapPos();

    // ---- search, refresh, undo, tidy. In a narrow window a control that does not fit goes to the next line instead of past the edge.
    const ImGuiStyle& style = ImGui::GetStyle();
    auto next_control = [&style](const char* label, bool checkbox = false) {
        const float w = ImGui::CalcTextSize(label, nullptr, true).x +
                        (checkbox ? ImGui::GetFrameHeight() + style.ItemInnerSpacing.x : style.FramePadding.x * 2);
        ImGui::SameLine();
        if (ImGui::GetContentRegionAvail().x < w) ImGui::NewLine();
    };
    ImGui::SetNextItemWidth(std::clamp(ImGui::GetContentRegionAvail().x * 0.4f, 100.0f, 220.0f));
    ImGui::InputTextWithHint("##memsearch", "Search the memory", &ui.search);
    at_track("mem:search");
    next_control("Refresh");
    ImGui::BeginDisabled(busy);  // the file is being read and maybe rewritten by Tidy
    if (ImGui::SmallButton("Refresh")) later = [&m] { m.refresh(); };
    at_track("mem:refresh", !busy);
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip))
        ImGui::SetTooltip("%s", busy ? "Tidy is running: wait for it to finish."
                                     : "Read the file again (the assistant may have changed it).");
    next_control("Undo");
    ImGui::BeginDisabled(!m.can_undo() || busy);
    if (ImGui::SmallButton("Undo")) later = [&m] { m.undo(); };
    at_track("mem:undo", m.can_undo() && !busy);
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip))
        ImGui::SetTooltip(
            "%s", m.can_undo() ? ("Take back the " + m.undo_label() + " made in this window.").c_str()
                               : "Nothing to take back: Undo covers the edits, adds and deletes made in this window.");
    if (m.tidy_available()) {
        next_control("Tidy");
        ImGui::BeginDisabled(busy);
        if (ImGui::SmallButton("Tidy")) later = [&m, &ui] { m.start_tidy(true, ui.tidyModel); };
        at_track("mem:tidy", !busy);
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip))
            ImGui::SetTooltip(
                "Merge duplicates, drop facts about files and commands that are gone, and link related entries.\n"
                "It shows what it would do first; nothing changes until you press Apply. The old file is kept as "
                "memory.json.bak.");
        next_control("Ask the AI model too", true);
        ImGui::BeginDisabled(busy);
        ImGui::Checkbox("Ask the AI model too##tidymodel", &ui.tidyModel);
        at_track("mem:tidy:model", !busy);
        ImGui::EndDisabled();
        ImGui::SetItemTooltip(
            "Also ask a text model for merges and links (it uses tokens of the fast role). Off: rules only, free.\n"
            "A model can answer differently when you apply than in the preview.");
    }

    // ---- add
    ImGui::SetNextItemWidth(110);
    ImGui::Combo("##addkind", &ui.addKind, kKindItems, 3);
    at_track("mem:add:kind");
    ImGui::SetItemTooltip("%s", kind_tip(kKindItems[std::clamp(ui.addKind, 0, 2)]));
    ImGui::SameLine();
    ImGui::SetNextItemWidth(-70);
    const bool enter = ImGui::InputTextWithHint("##addtext", "Add something the assistant should remember", &ui.addText,
                                                ImGuiInputTextFlags_EnterReturnsTrue);
    at_track("mem:add:text");
    const std::string addProblem = ui.addText.empty() ? std::string() : memory_text_problem(ui.addText);
    ImGui::SameLine();
    ImGui::BeginDisabled(ui.addText.empty() || !addProblem.empty() || busy);
    const bool addClicked = ImGui::Button("Add");
    at_track("mem:add", !(ui.addText.empty() || !addProblem.empty() || busy));
    ImGui::EndDisabled();
    if (addClicked || (enter && !ui.addText.empty() && addProblem.empty() && !busy))
        later = [&m, &ui] {
            if (m.add(kKindItems[std::clamp(ui.addKind, 0, 2)], ui.addText)) ui.addText.clear();
        };
    if (!addProblem.empty()) {
        ImGui::TextColored(kStatusWarn, "%s", addProblem.c_str());
        at_track("mem:add:problem");
    } else if (!ui.addText.empty() && memory_has_private(ui.addText)) {
        ImGui::TextDisabled("The <private> part is cut out; the rest is stored.");
    }

    ImGui::PushTextWrapPos(0);
    if (!m.error().empty()) {
        ImGui::TextColored(kStatusFailed, "%s", m.error().c_str());
        at_track("mem:error");
    } else if (!m.notice().empty()) {
        ImGui::TextColored(kStatusReady, "%s", m.notice().c_str());
        at_track("mem:notice");
    }
    ImGui::PopTextWrapPos();

    // ---- the entries, with the Tidy preview on top of them (a small window scrolls both)
    ImGui::BeginChild("##memlist", ImVec2(0, 0), ImGuiChildFlags_Borders);
    // ---- Tidy: running, or the preview / the result
    if (busy) {
        ImGui::TextColored(kProjectBlue, "Tidying%.*s", int(1 + int(now * 2) % 3), "...");
        at_track("mem:tidy:running");
    } else if (m.tidy_report()) {
        const MemoryTidyReport& rep = *m.tidy_report();
        ImGui::Separator();
        ImGui::PushTextWrapPos(0);
        if (!rep.ok) {
            ImGui::TextColored(kStatusFailed, "Tidy failed: %s", rep.error.c_str());
            at_track("mem:tidy:error");
        } else {
            const bool changed = rep.result.value("changed", false);
            const std::string summary = rep.result.value("summary", std::string());
            ImGui::TextColored(kProjectBlue, "%s %s",
                               rep.dryRun ? "Tidy preview (nothing is changed yet):" : "Tidied:", summary.c_str());
            at_track("mem:tidy:summary");
            for (const std::string& line : memory_tidy_lines(rep.result)) ImGui::BulletText("%s", line.c_str());
            const std::string modelNote = rep.result.value("modelNote", std::string());
            if (!modelNote.empty()) ImGui::TextDisabled("Model: %s", modelNote.c_str());
            if (rep.dryRun) {
                if (m.tidy_preview_stale()) {
                    ImGui::TextColored(
                        kStatusWarn,
                        "The memory changed since this preview (the assistant or another program wrote it). "
                        "Press Tidy again to see what it would do now.");
                    at_track("mem:tidy:stale");
                } else if (changed) {
                    if (ImGui::Button("Apply")) later = [&m, rep = rep] { m.start_tidy(false, rep.useModel); };
                    at_track("mem:tidy:apply");
                    ImGui::SetItemTooltip("Make these changes. The old file is kept as memory.json.bak; what a merge "
                                          "replaces is under Recently removed.");
                    if (rep.useModel) {
                        ImGui::SameLine();
                        ImGui::TextDisabled("A model can answer differently now.");
                    }
                } else {
                    ImGui::TextDisabled("Nothing to tidy.");
                }
            } else {
                const std::string backup = rep.result.value("backup", std::string());
                if (!backup.empty()) ImGui::TextDisabled("The old file: %s", backup.c_str());
            }
        }
        ImGui::PopTextWrapPos();
        if (rep.ok && rep.dryRun && rep.result.value("changed", false) && !m.tidy_preview_stale()) ImGui::SameLine();
        if (ImGui::Button("Dismiss##tidy")) later = [&m] { m.dismiss_tidy(); };
        at_track("mem:tidy:dismiss");
        ImGui::Separator();
    }

    const std::vector<MemoryGroup> groups = memory_groups(m.entries(), ui.search);
    if (groups.empty()) {
        ImGui::PushTextWrapPos(0);
        ImGui::TextDisabled(
            "%s", m.unreadable() ? "The memory file cannot be read (the message is above), so no entry is shown. "
                                   "The first change moves the file aside as memory.json.broken (and says so), then "
                                   "the memory starts empty."
                  : m.entries().empty() ? "Nothing is remembered yet. Add an entry above, or ask the assistant to "
                                          "remember something."
                                        : "No entry matches the search.");
        ImGui::PopTextWrapPos();
        at_track("mem:empty");
    }
    for (const MemoryGroup& g : groups) {
        if (ui.openKind == g.kind) {
            ImGui::SetNextItemOpen(true, ImGuiCond_Always);
            ui.openKind.clear();
        }
        const std::string title = g.title + " (" + std::to_string(g.entries.size()) + ")###memgroup_" + g.kind;
        const bool open = ImGui::CollapsingHeader(title.c_str(), ImGuiTreeNodeFlags_DefaultOpen);
        at_track("mem:group:" + g.kind);
        if (!open) continue;
        for (const ai::MemoryEntry& e : g.entries) {
            ImGui::PushID(e.id.c_str());
            const ImVec2 top = ImGui::GetCursorScreenPos();
            const bool highlighted = ui.highlight == e.id && now < ui.highlightUntil;
            if (highlighted) wake_in(ui.highlightUntil - now, "highlight");
            if (ui.scrollTo == e.id) {
                ImGui::SetScrollHereY(0.25f);
                ui.scrollTo.clear();
            }
            ImGui::TextDisabled("%s", e.id.c_str());
            at_track("mem:row:" + e.id);
            ImGui::SameLine();
            ImGui::TextColored(source_colour(e.source), "[%s]", memory_source_label(e.source).c_str());
            ImGui::SetItemTooltip("%s", source_tip(e.source));
            ImGui::SameLine();
            ImGui::TextDisabled("seen %s", memory_age_label(e.lastSeen, nowSec).c_str());
            ImGui::SetItemTooltip("Written %s\nLast written %s\n(UTC)", e.created.c_str(), e.lastSeen.c_str());
            const bool editing = ui.editId == e.id;
            if (!editing) {
                ImGui::SameLine();
                ImGui::BeginDisabled(busy);
                if (ImGui::SmallButton("Edit")) {
                    ui.editId = e.id;
                    ui.editText = e.text;
                    ui.editKind = kind_index(e.kind);
                    ui.focusEdit = true;
                    ui.confirmDelete.clear();
                }
                at_track("mem:edit:" + e.id, !busy);
                ImGui::SameLine();
                if (ImGui::SmallButton("Delete")) ui.confirmDelete = e.id;
                at_track("mem:delete:" + e.id, !busy);
                ImGui::EndDisabled();
            }
            if (editing) {
                ImGui::SetNextItemWidth(110);
                ImGui::Combo("##editkind", &ui.editKind, kKindItems, 3);
                at_track("mem:edit:kind:" + e.id);
                if (ui.focusEdit) {
                    ImGui::SetKeyboardFocusHere();
                    ui.focusEdit = false;
                }
                ImGui::InputTextMultiline("##edittext", &ui.editText,
                                          ImVec2(-FLT_MIN, ImGui::GetTextLineHeight() * 4.5f));
                at_track("mem:edit:text:" + e.id);
                const std::string problem = memory_text_problem(ui.editText);
                if (!problem.empty()) ImGui::TextColored(kStatusWarn, "%s", problem.c_str());
                ImGui::BeginDisabled(!problem.empty() || busy);
                if (ImGui::Button("Save")) {
                    later = [&m, &ui, id = e.id] {
                        if (m.edit(id, kKindItems[std::clamp(ui.editKind, 0, 2)], ui.editText)) ui.editId.clear();
                    };
                }
                at_track("mem:edit:save:" + e.id, problem.empty() && !busy);
                ImGui::EndDisabled();
                ImGui::SameLine();
                if (ImGui::Button("Cancel")) ui.editId.clear();
                at_track("mem:edit:cancel:" + e.id);
                ImGui::SameLine();
                ImGui::TextDisabled(
                    "Saving makes the entry yours (source user); the assistant's Tidy never rewrites it.");
            } else {
                ImGui::PushTextWrapPos(0);
                ImGui::TextUnformatted(e.text.c_str());
                ImGui::PopTextWrapPos();
                if (ImGui::IsItemHovered() && ImGui::IsMouseDoubleClicked(0) && !busy) {
                    ui.editId = e.id;
                    ui.editText = e.text;
                    ui.editKind = kind_index(e.kind);
                    ui.focusEdit = true;
                }
            }
            if (ui.confirmDelete == e.id) {
                const std::size_t links = m.linked_from(e.id);
                ImGui::TextColored(kStatusWarn, "Delete %s?%s It stays under Recently removed, so you can restore it.",
                                   e.id.c_str(),
                                   links > 0 ? (" " + std::to_string(links) + " link(s) to it will go.").c_str() : "");
                if (ImGui::SmallButton("Delete it##confirm")) {
                    later = [&m, &ui, id = e.id] {
                        if (m.remove(id)) ui.confirmDelete.clear();
                    };
                }
                at_track("mem:delete:confirm:" + e.id);
                ImGui::SameLine();
                if (ImGui::SmallButton("Keep it")) ui.confirmDelete.clear();
                at_track("mem:delete:cancel:" + e.id);
            }
            if (!e.links.empty()) {
                ImGui::TextDisabled("Linked:");
                for (const std::string& to : e.links) {
                    ImGui::SameLine();
                    ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.25f, 0.35f, 0.5f, 0.6f));
                    if (ImGui::SmallButton((to + "##link_" + to).c_str())) {
                        ui.scrollTo = to;
                        ui.highlight = to;
                        ui.highlightUntil = now + 2.5;
                        if (const ai::MemoryEntry* target = m.find(to)) ui.openKind = target->kind;
                        if (!ui.search.empty()) ui.search.clear();
                    }
                    ImGui::PopStyleColor();
                    at_track("mem:link:" + e.id + ":" + to);
                    if (ImGui::IsItemHovered(ImGuiHoveredFlags_ForTooltip)) {
                        const ai::MemoryEntry* target = m.find(to);
                        ImGui::SetTooltip("%s", target ? target->text.substr(0, 200).c_str() : "This entry is gone.");
                    }
                }
            }
            if (highlighted) {
                const ImVec2 bottom(top.x + ImGui::GetContentRegionAvail().x, ImGui::GetCursorScreenPos().y);
                ImGui::GetWindowDrawList()->AddRectFilled(ImVec2(top.x - 2, top.y - 1), bottom,
                                                          IM_COL32(255, 210, 80, 45));
            }
            ImGui::Spacing();
            ImGui::Separator();
            ImGui::PopID();
        }
    }
    ui.scrollTo.clear();
    if (!ui.editId.empty() && !m.find(ui.editId)) ui.editId.clear();  // removed outside this window

    // ---- recently removed
    if (!m.removed().empty()) {
        const std::string title = "Recently removed (" + std::to_string(m.removed().size()) + ")###memremoved";
        const bool open = ImGui::CollapsingHeader(title.c_str());
        at_track("mem:removed");
        if (open) {
            ImGui::PushTextWrapPos(0);
            ImGui::TextDisabled(
                "Deleted entries, and the ones Tidy merged or dropped. Restore brings one back with its id; the "
                "links other entries had to it do not come back.");
            ImGui::PopTextWrapPos();
            int index = 0;
            for (const ai::MemoryDeleted& d : m.removed()) {
                ImGui::PushID(index++);
                ImGui::TextDisabled("%s  %s  removed %s: %s", d.entry.id.c_str(), d.entry.kind.c_str(),
                                    memory_age_label(d.deletedAt, nowSec).c_str(), d.reason.c_str());
                ImGui::PushTextWrapPos(0);
                ImGui::TextUnformatted(d.entry.text.c_str());
                ImGui::PopTextWrapPos();
                ImGui::BeginDisabled(busy);
                if (ImGui::SmallButton("Restore")) later = [&m, id = d.entry.id] { m.restore(id); };
                at_track("mem:restore:" + d.entry.id, !busy);
                ImGui::EndDisabled();
                ImGui::Separator();
                ImGui::PopID();
            }
        }
    }
    ImGui::EndChild();
    ImGui::End();
    if (later) later();
}

}  // namespace fa::editor
