// The state of the Export panel: what was chosen in this session, what fa::plan_export says of each platform (asked on a
// thread, nothing on screen waits for the disk), the export that runs (export_job.h) and its last report.
#pragma once

#include <atomic>
#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <vector>

#include "background_job.h"
#include "export_job.h"
#include "fa/tooling/export_settings.h"

namespace fa::editor {

// What one look at the project found.
struct ExportCheck {
    std::vector<ExportStatus> rows;  // one per export_targets() entry
    ProjectExportSettings saved;     // what factoria.json says now
    std::string savedError;          // why it could not be read ("" = fine)
    bool folderExists = false;       // the output folder is there
};
// The look itself. It reads the project's files, so it runs on a thread; never throws.
ExportCheck look_at_exports(const std::string& projectDir, const ExportSettings& settings,
                            const std::atomic<bool>& cancel);

class ExportModel {
public:
    static constexpr double kRecheckSeconds =
        2.0;  // at most this often, when the panel is built: no frame is asked for it

    ExportSettings settings;
    ExportJob job;
    std::optional<ExportOutcome> last;  // the last export's report (or why it failed)
    ExportCheck found;                  // of the last look; no rows before the first
    double checkedAt = -100.0;          // the editor's clock at the last look
    // Replaced by tests before the first refresh.
    std::function<ExportCheck(const std::string&, const ExportSettings&, const std::atomic<bool>&)> look =
        look_at_exports;

    // Another project (or none): waits for a running export, forgets what belonged to the last one.
    void reset();
    // Looks again at the next refresh: a save, another setting, an export that ended. A look that runs saw things as
    // they were before: its answer is dropped.
    void invalidate() {
        check_.cancel();
        checkedAt = -100.0;
    }
    // Starts a look when one is due and none runs. `projectDir` empty: nothing to look at.
    void refresh(const std::string& projectDir, double now);
    bool checking() const { return check_.running(); }
    // Takes a finished look; true when what is shown changed.
    bool poll();
    // What the autotest shows in place of a look (a computer with things missing), kept until invalidate().
    void inject(ExportCheck check, double at) {
        check_.cancel();
        found = std::move(check);
        checkedAt = at;
    }
    // Starts exporting to `platform` (export_job.h); false while one runs.
    bool start(const std::string& projectDir, const std::string& platform);
    // The finished export's outcome, once: it is also `last` from then on, and the rows are looked at again.
    std::optional<ExportOutcome> take_finished();
    // The row of `platform`; null before the first look.
    const ExportStatus* row(const std::string& platform) const;
    // What a look would not repeat: every part of it that the panel shows.
    static std::string signature(const ExportCheck& check);

private:
    BackgroundJob<ExportCheck> check_;
};

}  // namespace fa::editor
