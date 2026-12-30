#include "settings_trust_page.h"

#include <algorithm>
#include <array>
#include <cstddef>

#include "fa/toolui/widgets/layout.h"

namespace fa::editor {

using namespace toolui;

namespace {

bool record_only(const ProjectTrustStatus& t) { return !t.needsDecision && !t.inRecord; }

std::string word(Ui& ui, TextKey key) { return std::string(ui.strings().resolve(key)); }

void say(Ui& ui, std::string_view key, const Text& text, ColorRole ink = ColorRole::Text) {
    NodeDesc desc;
    desc.kind = "label";
    desc.role = Role::Text;
    desc.text = text;
    desc.look.wrap = true;
    desc.decor.ink = ink;
    desc.layout.shrink = 0.0f;
    ui.leaf(key, desc);
}

std::string joined(const std::vector<std::string>& list) {
    std::string out;
    for (const std::string& s : list) out += (out.empty() ? "" : ", ") + s;
    return out;
}

}  // namespace

void declare_trust_state(Ui& ui, const TrustView& view) {
    const ProjectTrustStatus& t = view.trust;
    if (record_only(t)) {
        // Nothing needs a decision about code: the question is only whether the person accepts the project, which is
        // what makes the AI follow its AGENTS.md, CLAUDE.md and skills.
        if (t.recorded && t.mode == TrustMode::Version && !t.changes.empty())
            say(ui, "state", "editor.settings.trust.filesChanged"_k);
        else if (t.recorded && t.mode == TrustMode::Folder)
            say(ui, "state", "editor.settings.trust.idChanged"_k);
        else
            say(ui, "state", "editor.settings.trust.notInRecord"_k);
        say(ui, "onlyIf", "editor.settings.trust.onlyIf"_k);
    } else if (t.trusted) {
        std::string line;
        if (t.source == "environment") {
            line = word(ui, "editor.settings.trust.environment"_k);
        } else {
            line = word(ui, t.mode == TrustMode::Folder ? "editor.settings.trust.asFolder"_k
                                                        : "editor.settings.trust.asVersion"_k);
            if (!t.when.empty()) line += " " + word(ui, "editor.settings.trust.since"_k) + " " + t.when;
            line += ".";
        }
        say(ui, "state", literal_text(line));
    } else if (view.asked) {
        say(ui, "state", "editor.settings.trust.runsUnread"_k);
        say(ui, "onlyIf", "editor.settings.trust.alsoInstructions"_k, ColorRole::TextDim);
    } else {
        say(ui, "state", "editor.settings.trust.notTrusted"_k);
    }
}

namespace {

// Plugins first (a library runs in this process with the person's rights), then tools and tests.
void declare_items(Ui& ui, const TrustView& view) {
    const ProjectTrustStatus& t = view.trust;
    int line = 0;
    const auto put = [&](const std::string& text, ColorRole ink = ColorRole::Text) {
        say(ui, "l" + std::to_string(line++), literal_text(text), ink);
    };
    if (t.incomplete && !t.trusted) {
        put(word(ui, view.checkFailed ? "editor.settings.trust.listFailed"_k : "editor.settings.trust.folderOnly"_k),
            ColorRole::Danger);
        for (const std::string& p : t.problems) put("- " + p);
    }
    if (!t.changes.empty() && t.recorded) {
        put(word(ui, "editor.settings.trust.changedSince"_k), ColorRole::Danger);
        for (const std::string& c : t.changes) put("- " + c);
    }
    int shown = 0;
    for (const TrustItem& it : t.items) {
        if (it.kind == TrustItemKind::PluginsSection && t.items.size() > 1) continue;  // its plugins say it
        const bool plain = it.kind != TrustItemKind::Plugin && it.kind != TrustItemKind::PluginsSection && !it.wide;
        if (plain && it.status == TrustItemStatus::Unchanged) continue;  // plain tests: not what is asked about
        ++shown;
        std::string head = std::string(trust_kind_name(it.kind)) + " " + it.name;
        if (it.outsideProject) head += "  (" + word(ui, "editor.settings.trust.outside"_k) + ")";
        if (it.status == TrustItemStatus::Missing || (t.recorded && it.status != TrustItemStatus::Unchanged))
            head += std::string("  [") + trust_status_name(it.status) + "]";
        put(head);
        std::string about;
        if (it.kind == TrustItemKind::Plugin) {
            about = word(ui, "editor.settings.trust.library"_k) + " " + it.path;
        } else if (it.kind == TrustItemKind::PluginsSection) {
            about = word(ui, "editor.settings.trust.pluginsSection"_k);
        } else if (it.kind == TrustItemKind::Module) {
            std::vector<std::string> by(it.importedBy.begin(),
                                        it.importedBy.begin() + std::min<std::size_t>(it.importedBy.size(), 3));
            about = word(ui, "editor.settings.trust.module"_k) + " " + joined(by);
            if (it.importedBy.size() > 3)
                about += " (+" + std::to_string(it.importedBy.size() - 3) + " " +
                         word(ui, "editor.settings.trust.more"_k) + ")";
        } else if (!it.declaredCapabilities.empty()) {
            about = word(ui, "editor.settings.trust.asksFor"_k) + " " + joined(it.declaredCapabilities) + " (" +
                    it.capabilitiesSource + ")";
        }
        if (!about.empty()) put("    " + about, ColorRole::TextDim);
    }
    if (shown == 0) put(word(ui, "editor.settings.trust.nothing"_k), ColorRole::TextDim);
}

}  // namespace

TextKey trust_title(const TrustView& view) {
    if (!view.asked) return "editor.settings.trust.title"_k;
    return record_only(view.trust) ? "editor.settings.trust.askRecord"_k : "editor.settings.trust.askRun"_k;
}

void declare_trust_body(Ui& ui, const TrustView& view, std::vector<std::pair<std::string, std::string>>& marks) {
    const ProjectTrustStatus& t = view.trust;
    const bool recordOnly = record_only(t);
    if (!recordOnly || !t.items.empty() || !t.problems.empty() || !t.changes.empty()) {
        ScrollAreaProps area;
        area.name = "editor.settings.trust.listName"_k;
        area.focusable = true;
        area.layout.maxHeight =
            std::clamp(static_cast<float>(ui.frame_size().height) / ui.scale() - 330.0f, 90.0f, 280.0f);
        area.layout.shrink = 0.0f;
        scroll_area_begin(ui, "list", area);
        marks.emplace_back("trust:list", ui.child_id("list"));
        declare_items(ui, view);
        scroll_area_end(ui);
    }
    if (!view.error.empty()) say(ui, "error", literal_text(std::string(view.error)), ColorRole::Danger);
    if (recordOnly) {
        const std::string later = word(ui, "editor.settings.trust.laterData"_k) +
                                  (view.asked ? word(ui, "editor.settings.trust.noMoreAsk"_k) : std::string()) + ".";
        if (view.hasId) {
            say(ui, "note", literal_text(word(ui, "editor.settings.trust.folderNote"_k) + " " + later),
                ColorRole::TextDim);
        } else if (view.checkFailed) {
            const std::string why = t.problems.empty() ? word(ui, "editor.settings.trust.noReason"_k) : t.problems[0];
            say(ui, "note",
                literal_text(word(ui, "editor.settings.trust.failedNote"_k) + " (" + why + "). " +
                             word(ui, "editor.settings.trust.reopenToCheck"_k) + " " + later),
                ColorRole::Danger);
            marks.emplace_back("trust:checkfailed", ui.child_id("note"));
        } else if (t.incomplete) {
            say(ui, "note", literal_text(word(ui, "editor.settings.trust.needIdNote"_k) + " " + later),
                ColorRole::Danger);
            marks.emplace_back("trust:needid", ui.child_id("note"));
        } else {
            say(ui, "note", literal_text(word(ui, "editor.settings.trust.versionOnlyNote"_k) + " " + later),
                ColorRole::TextDim);
        }
    } else if (!t.trusted) {
        say(ui, "note", t.incomplete ? "editor.settings.trust.folderOnlyNote"_k : "editor.settings.trust.bothNote"_k,
            ColorRole::TextDim);
    }
}

std::vector<TrustButton> trust_buttons(const TrustView& view) {
    const ProjectTrustStatus& t = view.trust;
    const TrustButton later{"later", "trust:later", "editor.settings.trust.notNow"_k, TrustAct::Later};
    // Three at most, put together here: GCC 13 warns of a vector that grows by push_back in these branches.
    std::array<TrustButton, 3> list{later, later, later};
    std::size_t count = 0;
    const auto add = [&list, &count](const TrustButton& button) { list[count++] = button; };
    if (record_only(t)) {
        // The folder when factoria.json has an id (what a project of the person's own keeps), else this version of it.
        const bool cannot = !view.hasId && t.incomplete;  // grant_project_trust refuses a version of that
        add({"record", "trust:record", "editor.settings.trust.trustProject"_k, TrustAct::Record, !cannot});
        if (view.asked) add(later);
    } else if (!t.trusted && (t.needsDecision || !t.items.empty())) {
        if (!t.incomplete)  // what cannot all be hashed can be trusted by folder only
            add({"version", "trust:version", "editor.settings.trust.trustVersion"_k, TrustAct::Version});
        add({"folder", "trust:folder", "editor.settings.trust.trustFolder"_k, TrustAct::Folder});
        if (view.asked) add(later);
    } else {
        if (t.recorded) add({"forget", "trust:forget", "editor.settings.trust.forget"_k, TrustAct::Forget, true, true});
        if (view.asked) add(later);
    }
    return std::vector<TrustButton>(list.begin(), list.begin() + std::ptrdiff_t(count));
}

}  // namespace fa::editor
