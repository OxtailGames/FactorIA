// The Documentation tab of the Help window: the pages built into the editor, read with the toolkit's Markdown reader,
// with a search over their titles and text, a way back and forward, links between pages and to the web, and find in
// the page. What reads or parses runs aside (BackgroundJob); a build only shows what is ready.
#pragma once

#include <cstddef>
#include <functional>
#include <memory>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "background_job.h"
#include "fa/tooling/docs.h"
#include "fa/toolui/markdown.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/markdown.h"

namespace fa::editor {

// Where a link of a page goes.
struct HelpLink {
    enum class Kind {
        Anchor,  // a heading of the same page
        Page,    // `target`: the path of another file of the documentation
        Web,     // `target`: the address
        Other,   // anything else, which is not opened
    };
    Kind kind = Kind::Other;
    std::string target, anchor;
};
// `from`: the path of the page the link is on ("docs/design/X.md").
HelpLink help_link(std::string_view from, std::string_view link);

struct HelpDocsHost {
    std::function<void(const std::string& url)> openWeb;  // after the person said yes to the address
    std::function<void(const std::string& name, const std::string& nodeId)> mark;
};

Json help_panel_strings();  // the Help window's texts (help_strings.cpp)

class HelpDocs {
public:
    // Shows `page` (a name as docs.read takes it, or a path), at the heading `anchor` when it is not empty.
    void show(std::string_view page, std::string_view anchor = {});
    void declare(toolui::Ui& ui, const HelpDocsHost& host);

    bool idle() const;                                    // nothing is being read, parsed or searched
    const std::string& page() const { return current_; }  // the path of the page shown, "": none yet
    const std::vector<DocHit>& results() const { return results_; }
    const std::vector<toolui::MarkdownMatch>& matches() const { return matches_; }
    std::size_t match() const { return match_; }
    std::uint32_t block() const { return place_.block; }
    const std::string& web_asked() const { return web_; }
    void set_search(std::string text) { search_ = std::move(text); }
    void set_find(std::string text) { find_ = std::move(text); }
    void follow(const std::string& link);  // as pressing it on the page does
    void back();
    void forward();
    bool can_back() const { return at_ > 0; }
    bool can_forward() const { return at_ + 1 < history_.size(); }
    void step_match(int by);

private:
    struct Step {
        std::string path, anchor;
        toolui::MarkdownPlace place;
    };
    struct Loaded {
        std::string path;
        std::shared_ptr<const toolui::MarkdownDoc> doc;
        std::string error;
    };
    struct Found {
        std::string query;
        std::vector<DocHit> hits;
    };
    struct InPage {
        std::string query;
        std::shared_ptr<const toolui::MarkdownDoc> doc;
        std::vector<toolui::MarkdownMatch> matches;
    };

    void start_jobs();
    void take_jobs(toolui::Ui& ui);
    void go(std::string path, std::string anchor);
    void arrive(const Loaded& loaded);
    std::string path_of(std::string_view page) const;

    bool listed_ = false;
    std::vector<DocInfo> pages_;
    toolui::VectorModel pageRows_, hitRows_;
    BackgroundJob<std::vector<DocInfo>> listing_;
    std::string want_, wantAnchor_;  // asked for before the list of pages was there

    std::string current_;
    std::shared_ptr<const toolui::MarkdownDoc> doc_;
    std::string error_;  // why the page could not be read
    BackgroundJob<Loaded> loading_;
    std::string loadingPath_;
    std::vector<Loaded> kept_;  // the last pages read, newest last
    std::vector<Step> history_;
    std::size_t at_ = 0;
    toolui::MarkdownPlace place_;
    std::string anchor_;  // the heading to go to when the page is there

    std::string search_, searched_;
    BackgroundJob<Found> searching_;
    std::vector<DocHit> results_;
    toolui::Selection pageSelection_, hitSelection_;

    std::string find_, finding_;
    std::shared_ptr<const toolui::MarkdownDoc> findIn_;
    BackgroundJob<InPage> looking_;
    std::vector<toolui::MarkdownMatch> matches_;
    std::size_t match_ = 0;

    std::string web_;   // a web link that waits for the person's yes
    std::string note_;  // why a link went nowhere
};

}  // namespace fa::editor
