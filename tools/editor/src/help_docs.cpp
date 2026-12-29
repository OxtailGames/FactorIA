#include "help_docs.h"

#include <algorithm>
#include <cctype>

#include "fa/platform/clipboard.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "panel_parts.h"

namespace fa::editor {

using namespace toolui;

namespace {

constexpr std::size_t kKeptPages = 6;
constexpr std::size_t kHits = 40;
constexpr std::size_t kHistory = 100;

bool starts_no_case(std::string_view text, std::string_view head) {
    if (text.size() < head.size()) return false;
    for (std::size_t i = 0; i < head.size(); ++i)
        if (std::tolower(static_cast<unsigned char>(text[i])) != head[i]) return false;
    return true;
}

std::string file_of(std::string_view path) {
    const std::size_t slash = path.rfind('/');
    return std::string(slash == std::string_view::npos ? path : path.substr(slash + 1));
}

}  // namespace

HelpLink help_link(std::string_view from, std::string_view link) {
    HelpLink out;
    if (link.empty()) return out;
    if (starts_no_case(link, "http://") || starts_no_case(link, "https://")) {
        out.kind = HelpLink::Kind::Web;
        out.target = std::string(link);
        return out;
    }
    const std::size_t hash = link.find('#');
    const std::string_view path = link.substr(0, hash);
    if (hash != std::string_view::npos) out.anchor = std::string(link.substr(hash + 1));
    if (path.empty()) {
        out.kind = HelpLink::Kind::Anchor;
        return out;
    }
    // A scheme ("mailto:", "file:") or a drive: nothing of the documentation.
    if (path.find(':') != std::string_view::npos || path.front() == '/' || path.find('\\') != std::string_view::npos) {
        out.target = std::string(link);
        return out;
    }
    const std::size_t dir = from.rfind('/');
    std::string joined =
        dir == std::string_view::npos ? std::string(path) : std::string(from.substr(0, dir + 1)) + std::string(path);
    std::vector<std::string_view> parts;
    const std::string_view all = joined;
    for (std::size_t i = 0; i <= all.size();) {
        std::size_t end = all.find('/', i);
        if (end == std::string_view::npos) end = all.size();
        const std::string_view part = all.substr(i, end - i);
        if (part == "..") {
            if (parts.empty()) {
                out.target = std::string(link);
                return out;
            }
            parts.pop_back();
        } else if (!part.empty() && part != ".") {
            parts.push_back(part);
        }
        i = end + 1;
    }
    for (const std::string_view part : parts) {
        if (!out.target.empty()) out.target += '/';
        out.target += part;
    }
    out.kind = HelpLink::Kind::Page;
    return out;
}

void HelpDocs::show(std::string_view page, std::string_view anchor) {
    web_.clear();
    note_.clear();
    search_.clear();
    if (!listed_) {
        want_ = std::string(page);
        wantAnchor_ = std::string(anchor);
        return;
    }
    const std::string path = path_of(page);
    if (path.empty()) {
        note_ = "There is no page \"" + std::string(page) + "\" in the documentation.";
        return;
    }
    go(path, std::string(anchor));
}

std::string HelpDocs::path_of(std::string_view page) const {
    for (const DocInfo& d : pages_)
        if (d.path == page || d.name == page || file_of(d.path) == page) return d.path;
    return {};
}

void HelpDocs::go(std::string path, std::string anchor) {
    if (!history_.empty()) {
        history_[at_].place = place_;
        history_[at_].anchor.clear();
        history_.resize(at_ + 1);
    }
    if (history_.size() >= kHistory) history_.erase(history_.begin());
    history_.push_back({path, anchor, {}});
    at_ = history_.size() - 1;
    current_ = std::move(path);
    place_ = {};
    anchor_ = std::move(anchor);
    doc_.reset();
    error_.clear();
}

void HelpDocs::back() {
    if (!can_back()) return;
    history_[at_].place = place_;
    --at_;
    const Step& step = history_[at_];
    current_ = step.path;
    place_ = step.place;
    place_.jump = true;
    anchor_.clear();
    doc_.reset();
    error_.clear();
    note_.clear();
    web_.clear();
}

void HelpDocs::forward() {
    if (!can_forward()) return;
    history_[at_].place = place_;
    ++at_;
    const Step& step = history_[at_];
    current_ = step.path;
    place_ = step.place;
    place_.jump = true;
    anchor_ = step.anchor;
    doc_.reset();
    error_.clear();
    note_.clear();
    web_.clear();
}

void HelpDocs::follow(const std::string& link) {
    web_.clear();
    note_.clear();
    const HelpLink to = help_link(current_, link);
    switch (to.kind) {
        case HelpLink::Kind::Web: web_ = to.target; break;
        case HelpLink::Kind::Anchor:
            if (doc_ && doc_->anchor(to.anchor))
                go(current_, to.anchor);
            else
                note_ = "This page has no heading \"#" + to.anchor + "\".";
            break;
        case HelpLink::Kind::Page:
            if (const std::string path = path_of(to.target); !path.empty()) {
                go(path, to.anchor);
                break;
            }
            note_ = "\"" + to.target + "\" is not part of the documentation.";
            if (to.target == "docs/COMPONENTS.md" || to.target.starts_with("docs/reference/"))
                note_ += " The reference is not a page here: factoria docs components prints the components, "
                         "factoria call docs.commands the commands.";
            break;
        case HelpLink::Kind::Other: note_ = "This link is not opened: " + to.target; break;
    }
}

void HelpDocs::step_match(int by) {
    if (matches_.empty()) return;
    const auto n = static_cast<std::ptrdiff_t>(matches_.size());
    match_ = static_cast<std::size_t>(((static_cast<std::ptrdiff_t>(match_) + by) % n + n) % n);
    place_ = {matches_[match_].block, -48.0f, true};
}

bool HelpDocs::idle() const {
    return listed_ && !listing_.valid() && !loading_.valid() && !searching_.valid() && !looking_.valid() &&
           (current_.empty() || doc_ || !error_.empty()) && searched_ == search_ &&
           (finding_ == find_ && (find_.empty() || findIn_ == doc_));
}

void HelpDocs::start_jobs() {
    if (!listed_ && !listing_.valid())
        listing_.start("help pages", [](const std::atomic<bool>&) { return list_docs(); });
    if (!current_.empty() && !doc_ && error_.empty() && (!loading_.valid() || loadingPath_ != current_)) {
        for (const Loaded& k : kept_)
            if (k.path == current_) {
                const Loaded again = k;
                arrive(again);
                break;
            }
        if (!doc_) {
            loadingPath_ = current_;
            loading_.start("help page", [path = current_](const std::atomic<bool>&) {
                Loaded out;
                out.path = path;
                if (auto text = read_doc(path))
                    out.doc = MarkdownDoc::parse(*text);
                else
                    out.error = text.error().to_string();
                return out;
            });
        }
    }
    if (search_ != searched_ && !searching_.valid()) {
        if (search_.empty()) {
            searched_.clear();
            results_.clear();
            hitRows_.items.clear();
            hitRows_.changed();
        } else {
            searching_.start("help search", [query = search_](const std::atomic<bool>&) {
                return Found{query, search_docs(query, kHits)};
            });
        }
    }
    if ((find_ != finding_ || (!find_.empty() && findIn_ != doc_)) && !looking_.valid()) {
        if (find_.empty() || !doc_) {
            finding_ = find_;
            findIn_ = doc_;
            matches_.clear();
            match_ = 0;
        } else {
            looking_.start("help find", [doc = doc_, query = find_](const std::atomic<bool>&) {
                return InPage{query, doc, doc->find(query)};
            });
        }
    }
}

void HelpDocs::arrive(const Loaded& loaded) {
    doc_ = loaded.doc;
    error_ = loaded.error;
    std::erase_if(kept_, [&](const Loaded& k) { return k.path == loaded.path; });
    if (doc_) kept_.push_back(loaded);
    if (kept_.size() > kKeptPages) kept_.erase(kept_.begin());
    if (!anchor_.empty() && doc_) {
        if (const auto block = doc_->anchor(anchor_))
            place_ = {*block, -8.0f, true};
        else
            note_ = "This page has no heading \"#" + anchor_ + "\".";
        anchor_.clear();
    } else {
        place_.jump = true;
    }
}

void HelpDocs::take_jobs(Ui& ui) {
    if (listing_.ready()) {
        pages_ = listing_.take();
        listed_ = true;
        // Each page of a split document under its entry page.
        std::stable_sort(pages_.begin(), pages_.end(), [](const DocInfo& a, const DocInfo& b) {
            const std::string& fa = a.family.empty() ? a.name : a.family;
            const std::string& fb = b.family.empty() ? b.name : b.family;
            if (fa != fb) return fa < fb;
            return a.family.empty() && !b.family.empty();
        });
        pageRows_.items.clear();
        for (const DocInfo& d : pages_)
            pageRows_.items.push_back(
                {d.path, (d.family.empty() ? "" : "    ") + (d.title.empty() ? d.name : d.title), std::nullopt});
        pageRows_.changed();
        const std::string want = want_.empty() ? std::string("ai-guide") : want_;
        const std::string path = path_of(want);
        if (!path.empty()) go(path, wantAnchor_);
        want_.clear();
        wantAnchor_.clear();
        ui.invalidate();
    }
    if (loading_.ready()) {
        const Loaded loaded = loading_.take();
        if (loaded.path == current_) arrive(loaded);
        ui.invalidate();
    }
    if (searching_.ready()) {
        Found found = searching_.take();
        searched_ = found.query;
        results_ = std::move(found.hits);
        hitRows_.items.clear();
        for (std::size_t i = 0; i < results_.size(); ++i) {
            const DocHit& h = results_[i];
            hitRows_.items.push_back({std::to_string(i), h.heading + "  (" + file_of(h.path) + ")", std::nullopt});
        }
        hitRows_.changed();
        hitSelection_.clear();
        ui.invalidate();
    }
    if (looking_.ready()) {
        InPage in = looking_.take();
        finding_ = in.query;
        findIn_ = in.doc;
        if (in.doc == doc_) {
            matches_ = std::move(in.matches);
            // The first one from where the reader is.
            const auto from = std::find_if(matches_.begin(), matches_.end(),
                                           [&](const MarkdownMatch& m) { return m.block >= place_.block; });
            match_ = from == matches_.end() ? 0 : static_cast<std::size_t>(from - matches_.begin());
            if (!matches_.empty()) place_ = {matches_[match_].block, -48.0f, true};
        }
        ui.invalidate();
    }
}

void HelpDocs::declare(Ui& ui, const HelpDocsHost& host) {
    take_jobs(ui);
    const std::string before = current_ + '\n' + web_ + '\n' + note_;
    const std::size_t step = at_;
    if (findIn_ != doc_) {
        matches_.clear();
        match_ = 0;
    }
    const auto mark = [&](std::string name, std::string_view key) {
        if (host.mark) host.mark(name, ui.child_id(key));
    };

    NodeDesc column;
    column.layout = panel_filling();
    column.layout.gap = Space::X6;
    ui.open("docs", column);

    NodeDesc bar;
    bar.layout = panel_wrapping_row();
    bar.layout.paddingX = Space::X8;
    ui.open("bar", bar);
    {
        ButtonProps b;
        b.name = "editor.help.back"_k;
        b.icon = Icon::ChevronLeft;
        b.bare = true;
        b.tooltip = "editor.help.back"_k;
        b.enabled = can_back();
        b.reason = "editor.help.noBack"_k;
        mark("help:back", "back");
        if (button(ui, "back", b).clicked) back();
        b.name = "editor.help.forward"_k;
        b.icon = Icon::ChevronRight;
        b.tooltip = "editor.help.forward"_k;
        b.enabled = can_forward();
        b.reason = "editor.help.noForward"_k;
        mark("help:forward", "forward");
        if (button(ui, "forward", b).clicked) forward();

        TextFieldProps search;
        search.name = "editor.help.search"_k;
        search.placeholder = "editor.help.searchHint"_k;
        search.search = true;
        search.reportsEdits = false;
        search.value = search_;
        search.layout.width = 220.0f;
        search.layout.minWidth = 120.0f;
        mark("help:search", "search");
        const TextFieldResult s = text_field(ui, "search", search);
        if (s.changed) search_ = s.value;

        TextFieldProps find;
        find.name = "editor.help.find"_k;
        find.placeholder = "editor.help.findHint"_k;
        find.reportsEdits = false;
        find.value = find_;
        find.layout.width = 160.0f;
        find.layout.minWidth = 100.0f;
        find.enabled = doc_ != nullptr;
        find.reason = "editor.help.noPage"_k;
        mark("help:find", "find");
        const TextFieldResult f = text_field(ui, "find", find);
        if (f.changed) find_ = f.value;
        if (f.submitted && !f.changed) step_match(1);

        const bool any = !matches_.empty();
        ButtonProps m;
        m.name = "editor.help.previous"_k;
        m.icon = Icon::ChevronUp;
        m.bare = true;
        m.tooltip = "editor.help.previous"_k;
        m.enabled = any;
        m.reason = "editor.help.noMatch"_k;
        mark("help:previous", "previous");
        if (button(ui, "previous", m).clicked) step_match(-1);
        m.name = "editor.help.next"_k;
        m.icon = Icon::ChevronDown;
        m.tooltip = "editor.help.next"_k;
        mark("help:next", "next");
        if (button(ui, "next", m).clicked) step_match(1);
        if (!find_.empty() && finding_ == find_ && doc_) {
            const std::string count = matches_.empty()
                                          ? std::string(ui.strings().resolve(Text("editor.help.noMatch"_k)))
                                          : std::to_string(match_ + 1) + " / " + std::to_string(matches_.size());
            mark("help:count", "count");
            panel_note(ui, "count", literal_text(count), false, false);
        }
    }
    ui.close();

    if (!web_.empty()) {
        NodeDesc ask;
        ask.layout = panel_wrapping_row();
        ask.layout.paddingX = Space::X8;
        ui.open("web", ask);
        mark("help:web:address", "address");
        panel_note(ui, "address", literal_text(web_), false, true, false);
        ButtonProps b;
        b.name = "editor.help.openWeb"_k;
        b.tooltip = literal_text(web_);
        mark("help:web:open", "open");
        if (button(ui, "open", b).clicked) {
            if (host.openWeb) host.openWeb(web_);
            web_.clear();
        }
        b.name = "editor.help.copyAddress"_k;
        mark("help:web:copy", "copy");
        if (button(ui, "copy", b).clicked) {
            ui.clipboard().set(web_);
            web_.clear();
        }
        b.name = "editor.help.notNow"_k;
        b.tooltip = {};
        mark("help:web:cancel", "cancel");
        if (button(ui, "cancel", b).clicked) web_.clear();
        ui.close();
    }
    if (!note_.empty()) {
        mark("help:note", "note");
        panel_note(ui, "note", literal_text(note_), false, true, false);
    }

    SplitterProps split;
    split.name = "editor.help.split"_k;
    split.size = 240.0f;
    split.min = 120.0f;
    split.minOther = 220.0f;
    split.layout = panel_filling();
    const SplitterFrame frame = splitter_begin(ui, "split", split);
    {
        ListProps list;
        list.multiple = false;
        list.layout = panel_filling();
        if (search_.empty()) {
            list.name = "editor.help.pages"_k;
            list.model = &pageRows_;
            list.selection = &pageSelection_;
            list.placeholder = "editor.help.loading"_k;
            if (!current_.empty() && pageSelection_.cursor != current_) pageSelection_.select(current_);
            mark("help:pages", "pages");
            const ListResult r = toolui::list(ui, "pages", list);
            // Selected by a press or the arrows: that page.
            if (r.changed && !pageSelection_.cursor.empty() && pageSelection_.cursor != current_)
                go(pageSelection_.cursor, {});
        } else {
            list.name = "editor.help.results"_k;
            list.model = &hitRows_;
            list.selection = &hitSelection_;
            list.typeToFind = false;
            list.placeholder = searched_ == search_ ? "editor.help.noResults"_k : "editor.help.searching"_k;
            mark("help:results", "results");
            const ListResult r = toolui::list(ui, "results", list);
            std::string chosen;
            if (r.changed) chosen = hitSelection_.cursor;
            if (r.activated) chosen = *r.activated;
            if (!chosen.empty()) {
                const std::size_t i = static_cast<std::size_t>(std::stoul(chosen));
                if (i < results_.size()) {
                    const DocHit& hit = results_[i];
                    find_ = searched_;
                    if (hit.path != current_)
                        go(hit.path, markdown_slug(hit.heading));
                    else if (doc_)
                        if (const auto block = doc_->anchor(markdown_slug(hit.heading))) place_ = {*block, -8.0f, true};
                }
            }
        }
    }
    splitter_middle(ui, "split", split, frame);
    {
        NodeDesc page;
        page.layout = panel_filling();
        ui.open("page", page);
        if (!error_.empty()) {
            panel_note(ui, "error", literal_text(error_), true);
        } else if (!doc_) {
            panel_note(ui, "loading", "editor.help.loading"_k);
        } else {
            MarkdownProps md;
            md.doc = doc_;
            md.place = &place_;
            md.matches = matches_;
            md.current = match_;
            md.name = literal_text(current_);
            md.layout = panel_filling();
            mark("help:page", "md");
            // Its own id per page, so that a page does not take another one's scroll.
            const MarkdownResult r = markdown(ui, "md", md);
            if (r.link) follow(*r.link);
        }
        ui.close();
    }
    splitter_end(ui);
    ui.close();
    const bool had = doc_ != nullptr;
    start_jobs();
    // What this build changed after showing it, or a page that was already kept: the next one shows it.
    if (before != current_ + '\n' + web_ + '\n' + note_ || step != at_ || had != (doc_ != nullptr)) ui.wake_in(0.0);
    // A job runs aside: look again soon, and stop looking when none is left.
    if (listing_.valid() || loading_.valid() || searching_.valid() || looking_.valid()) ui.wake_in(0.02);
}

}  // namespace fa::editor
