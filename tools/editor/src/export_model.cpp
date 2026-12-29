#include "export_model.h"

#include <filesystem>
#include <system_error>
#include <utility>

#include "fa/core/fs.h"

namespace fa::editor {

ExportCheck look_at_exports(const std::string& projectDir, const ExportSettings& settings,
                            const std::atomic<bool>& cancel) {
    ExportCheck out;
    try {
        for (const ExportTarget& t : export_targets()) {
            if (cancel.load()) return out;
            out.rows.push_back(check_export(export_options(projectDir, t.platform, settings)));
        }
        if (auto saved = load_export_settings(projectDir); saved.ok())
            out.saved = std::move(*saved);
        else
            out.savedError = saved.error().message + " " + saved.error().hint;
        std::error_code ec;
        out.folderExists =
            std::filesystem::is_directory(fs::path_from_utf8(export_parent_dir(projectDir, settings)), ec);
    } catch (const std::exception& e) {  // nothing may end a thread of its own: it would end the editor
        ExportStatus failed;
        failed.error = std::string("export: the project could not be checked: ") + e.what();
        out.rows.resize(export_targets().size(), failed);
    }
    return out;
}

std::string ExportModel::signature(const ExportCheck& check) {
    std::string s = check.savedError + '\n' + check.saved.windows.format + '\n' + check.saved.android.format +
                    (check.folderExists ? "\n+" : "\n-");
    for (const ExportStatus& r : check.rows) {
        s += r.ready ? '+' : '-';
        for (const std::string* part :
             {&r.error, &r.hint, &r.plan.outputDir, &r.plan.artifact, &r.plan.format, &r.plan.mode, &r.plan.player}) {
            s += *part;
            s += '\n';
        }
        for (const std::string& w : r.plan.warnings) {
            s += w;
            s += '\n';
        }
    }
    return s;
}

void ExportModel::reset() {
    job.wait();
    (void)job.take_result();
    check_.cancel();
    settings = ExportSettings{};
    found = ExportCheck{};
    last.reset();
    checkedAt = -100.0;
    forget_script_check();  // another project, or the same one reloaded
}

void ExportModel::refresh(const std::string& projectDir, double now) {
    if (projectDir.empty() || check_.valid() || now - checkedAt < kRecheckSeconds) return;
    checkedAt = now;
    // The editor is woken only when there is something else to show: a still panel draws no frame.
    check_.start_quiet(
        "export",
        [look = look, dir = projectDir, chosen = settings](const std::atomic<bool>& cancel) {
            return look(dir, chosen, cancel);
        },
        [shown = found.rows.empty() ? std::string() : signature(found)](const ExportCheck& check) {
            return signature(check) != shown;
        });
}

bool ExportModel::poll() {
    if (!check_.ready()) return false;
    ExportCheck next = check_.take();
    const bool changed = found.rows.empty() || signature(next) != signature(found);
    found = std::move(next);
    return changed;
}

bool ExportModel::start(const std::string& projectDir, const std::string& platform) {
    if (projectDir.empty() || !job.start(export_options(projectDir, platform, settings))) return false;
    last.reset();
    return true;
}

std::optional<ExportOutcome> ExportModel::take_finished() {
    std::optional<ExportOutcome> done = job.take_result();
    if (!done) return done;
    last = *done;
    check_.cancel();  // a look that ran beside the export saw the folder half written
    invalidate();     // the output folder exists now
    forget_script_check();
    return done;
}

const ExportStatus* ExportModel::row(const std::string& platform) const {
    const std::vector<ExportTarget>& targets = export_targets();
    for (std::size_t i = 0; i < targets.size() && i < found.rows.size(); ++i)
        if (platform == targets[i].platform) return &found.rows[i];
    return nullptr;
}

}  // namespace fa::editor
