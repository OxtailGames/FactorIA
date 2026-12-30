// The Export panel's logic (export_job.h): rows from fa::plan_export, exports with fa::export_project.
#include "export_job.h"
#include "editor_strings.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include "fa/core/fs.h"
#include "fa/platform/app.h"

namespace fa::editor {

using toolui::operator""_k;

namespace stdfs = std::filesystem;

const std::vector<ExportTarget>& export_targets() {
    static const std::vector<ExportTarget> targets = {
        {"windows", "Windows", false}, {"macos", "macOS", false}, {"linux", "Linux", false},
        {"android", "Android", true},  {"ios", "iOS", true},      {"web", "Web", false},
    };
    return targets;
}

const ExportTarget* find_export_target(const std::string& platform) {
    const std::string p = normalize_export_platform(platform);
    for (const ExportTarget& t : export_targets())
        if (p == t.platform) return &t;
    return nullptr;
}

std::string export_format_label(const std::string& format) {
    if (format == "apk") return "APK";
    if (format == "aab") return "AAB";
    if (format == "gradle") return "Gradle project";
    if (format == "msix") return "MSIX";
    return "";
}

toolui::Text export_target_note(const ExportTarget& target, const std::string& format) {
    const std::string p = target.platform;
    if (p == "android") {
        if (format == "aab") return toolui::Text("editor.export_job.say.noteBuildsAGooglePlayBundle"_k);
        if (format == "gradle") return toolui::Text("editor.export_job.say.noteAGradleProjectOnlyNothing"_k);
        return toolui::Text("editor.export_job.say.noteBuildsTheApkWithGradle"_k);
    }
    if (p == "ios") return toolui::Text("editor.export_job.say.noteAnXcodeProjectAndBuildiossh"_k);
    if (p == "web") return toolui::Text("editor.export_job.say.noteAFolderWithIndexhtmlThe"_k);
    if (p == "macos") return toolui::Text("editor.export_job.say.noteAnAppWithTheGame"_k);
    if (p == "windows" && format == "msix") return toolui::Text("editor.export_job.say.noteAFolderWithTheGame"_k);
    return toolui::Text("editor.export_job.say.noteAFolderWithTheGame"_k);
}

std::string export_parent_dir(const std::string& projectDir, const ExportSettings& settings) {
    stdfs::path out = settings.outDir.empty() ? stdfs::path("build") / "export" : stdfs::path(settings.outDir);
    if (out.is_relative()) out = stdfs::path(projectDir) / out;
    return out.lexically_normal().generic_string();
}

ExportOptions export_options(const std::string& projectDir, const std::string& platform,
                             const ExportSettings& settings) {
    ExportOptions o;
    o.projectDir = projectDir;
    o.platform = platform;
    o.outDir = export_parent_dir(projectDir, settings);
    o.release = settings.release;
    o.singleFile = settings.webSingleFile && normalize_export_platform(platform) == "web";
    if (auto it = settings.players.find(normalize_export_platform(platform)); it != settings.players.end())
        o.playerBinary = it->second;
    return o;
}

bool export_needs_player(const std::string& platform) {
    const ExportTarget* t = find_export_target(platform);
    // The web player is a folder of two files, not "another OS's factoria_player": its row offers the download instead.
    return t && !t->mobile && std::string(t->platform) != "web" &&
           normalize_export_platform(platform) != normalize_export_platform("");
}

ExportStatus check_export(const ExportOptions& options) {
    ExportStatus s;
    ExportOptions planned = options;
    // The panel plans every platform again as often as every two seconds: the scripts are read at most every ten
    // seconds (and again at once after a save, a reload or an export: forget_script_check), never once per platform.
    planned.scriptCheckMaxAgeMs = 10000;
    auto plan = plan_export(planned);
    if (plan.ok()) {
        s.ready = true;
        s.plan = std::move(plan.value());
    } else {
        s.error = plan.error().message;
        s.hint = plan.error().hint;
    }
    return s;
}

namespace {

// Adds up what the export wrote. A file that cannot be asked counts as nothing.
void measure_export(const ExportReport& report, ExportOutcome& out) {
    const stdfs::path dir = fs::path_from_utf8(report.outputDir);
    auto size_of = [](const stdfs::path& file) -> std::uint64_t {
        std::error_code ec;
        const std::uintmax_t size = stdfs::file_size(file, ec);
        return ec ? 0 : std::uint64_t(size);
    };
    for (const std::string& f : report.files) out.bytes += size_of(dir / fs::path_from_utf8(f));
    if (!report.artifact.empty()) out.artifactBytes = size_of(fs::path_from_utf8(report.artifact));
}

}  // namespace

ExportOutcome run_export(const ExportOptions& options) {
    ExportOutcome out;
    out.platform = normalize_export_platform(options.platform);
    if (out.platform.empty()) out.platform = options.platform;
    const auto t0 = std::chrono::steady_clock::now();
    auto r = export_project(options);
    if (r.ok()) measure_export(r.value(), out);  // here: the disk is read on the export's thread
    out.seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    if (r.ok()) {
        out.ok = true;
        out.report = std::move(r.value());
    } else if (is_cancelled(options.cancel) && r.error().message.find("cancel") != std::string::npos) {
        out.cancelled = true;  // the flag was set and the export stopped because of it (its error says "cancelled")
        out.error = r.error().message;
        out.hint = r.error().hint;
    } else {
        out.error = r.error().message;
        out.hint = r.error().hint;
    }
    return out;
}

std::string export_error_text(const std::string& message) {
    return message.rfind("export: ", 0) == 0 ? message.substr(8) : message;
}

static std::string label_of(const std::string& platform) {
    const ExportTarget* t = find_export_target(platform);
    return t ? t->label : platform;
}

toolui::Text export_summary(const ExportOutcome& outcome) {
    const std::string platform = label_of(outcome.platform);
    if (outcome.cancelled) return toolui::Text("editor.export_job.say.cancelled"_k, Json{{"platform", platform}});
    if (!outcome.ok)
        return toolui::Text("editor.export_job.say.failed"_k,
                            Json{{"platform", platform}, {"why", export_error_text(outcome.error)}});
    const std::string format = export_format_label(outcome.report.format);
    const std::string made = format.empty() ? platform : platform + " " + format;  // both are names
    const std::size_t warnings = outcome.report.warnings.size();
    if (!warnings)
        return toolui::Text("editor.export_job.say.exported"_k,
                            Json{{"what", made}, {"folder", outcome.report.outputDir}});
    return toolui::Text("editor.export_job.say.exportedWarnings"_k,
                        Json{{"what", made}, {"folder", outcome.report.outputDir}, {"count", warnings}});
}

std::string export_size_text(std::uint64_t b) {
    char buf[32];
    if (b >= 1024ull * 1024)
        std::snprintf(buf, sizeof buf, "%.1f MB", double(b) / (1024.0 * 1024.0));
    else if (b >= 1024)
        std::snprintf(buf, sizeof buf, "%.0f KB", double(b) / 1024.0);
    else
        std::snprintf(buf, sizeof buf, "%llu B", static_cast<unsigned long long>(b));
    return buf;
}

std::vector<ExportGeometryRow> export_geometry_rows(const ExportReport& report) {
    auto ms = [](double v) {
        char buf[32];
        std::snprintf(buf, sizeof buf, "%.1f ms", v);
        return std::string(buf);
    };
    std::vector<const ExportGeometry*> order;
    for (const ExportGeometry& g : report.geometry)
        if (g.quantized || g.compressed) order.push_back(&g);  // like the CLI's Models: one row per REWRITTEN model
    std::stable_sort(order.begin(), order.end(), [](const ExportGeometry* a, const ExportGeometry* b) {
        return a->bytesBefore - std::min(a->bytesBefore, a->bytesAfter) >
               b->bytesBefore - std::min(b->bytesBefore, b->bytesAfter);
    });
    std::vector<ExportGeometryRow> rows;
    for (const ExportGeometry* g : order) {
        ExportGeometryRow r;
        const int pct =
            g->bytesBefore
                ? int(std::lround(100.0 * (double(g->bytesAfter) - double(g->bytesBefore)) / double(g->bytesBefore)))
                : 0;
        r.text = toolui::Text("editor.export_job.say.geometryRow"_k, Json{{"file", g->file},
                                                                          {"before", export_size_text(g->bytesBefore)},
                                                                          {"after", export_size_text(g->bytesAfter)},
                                                                          {"percent", pct},
                                                                          {"loadBefore", ms(g->loadMsBefore)},
                                                                          {"loadAfter", ms(g->loadMsAfter)}});
        std::string notes;  // what the exporter said of the model, shown as it is
        for (const std::string& n : g->notes) notes += (notes.empty() ? "" : "\n") + n;
        if (!notes.empty()) r.notes = toolui::literal_text(notes);
        rows.push_back(std::move(r));
    }
    return rows;
}

std::string export_report_text(const ExportOutcome& outcome) {
    std::string t;
    if (outcome.cancelled) return "Export for " + label_of(outcome.platform) + " cancelled.\n";
    if (!outcome.ok) {
        t = "Export for " + label_of(outcome.platform) + " failed: " + export_error_text(outcome.error) + "\n";
        if (!outcome.hint.empty()) t += "How to fix it: " + outcome.hint + "\n";
        return t;
    }
    const ExportReport& r = outcome.report;
    t = "Export for " + label_of(outcome.platform) + "\nOutput folder: " + r.outputDir + "\n";
    if (!r.format.empty()) t += "Format: " + export_format_label(r.format) + "\n";
    if (!r.artifact.empty()) t += "Artifact: " + r.artifact + "\n";
    if (outcome.bytes)
        t += "Size: " + export_size_text(outcome.bytes) + " in " + std::to_string(r.files.size()) + " files\n";
    if (!r.mode.empty()) t += "Mode: " + r.mode + "\n";
    if (const auto geometry = export_geometry_rows(r); !geometry.empty()) {
        t += "Models:\n";
        for (const ExportGeometryRow& g : geometry) t += "- " + english_of(g.text) + "\n";
    }
    if (!r.warnings.empty()) {
        t += "Warnings:\n";
        for (const std::string& w : r.warnings) t += "- " + w + "\n";
    }
    if (!r.nextSteps.empty()) {
        t += "Next steps:\n";
        for (size_t i = 0; i < r.nextSteps.size(); ++i) t += std::to_string(i + 1) + ". " + r.nextSteps[i] + "\n";
    }
    return t;
}

bool ExportJob::start(ExportOptions options) {
    if (running_) return false;
    wait();  // the previous export's thread has finished: join it
    {
        std::lock_guard<std::mutex> lock(mu_);
        result_.reset();
    }
    {
        std::lock_guard<std::mutex> lock(mu_);
        lines_.clear();
    }
    cancel_.store(false);
    options.cancel = &cancel_;
    options.progress = [this, outer = std::move(options.progress)](const std::string& line) {
        add_line(line);
        if (outer) outer(line);
    };
    platform_ = normalize_export_platform(options.platform);
    running_ = true;
    thread_ = std::thread([this, o = std::move(options), own = run] {
        const AppWakeOnExit wake("export");
        ExportOutcome out;
        try {
            out = own ? own(o) : run_export(o);
        } catch (const std::exception& e) {  // nothing may end a thread of its own: it would end the editor
            out = {};
            out.platform = normalize_export_platform(o.platform);
            out.error = std::string("export: stopped by an error: ") + e.what();
            out.hint = "Close other programs if the computer is out of memory, and export again.";
        }
        {
            std::lock_guard<std::mutex> lock(mu_);
            result_ = std::move(out);
        }
        running_ = false;  // after the result: take_result() sees both
    });
    return true;
}

void ExportJob::add_line(const std::string& raw) {
    size_t b = 0, e = raw.size();
    while (b < e && (raw[b] == ' ' || raw[b] == '\t')) ++b;
    while (e > b && (raw[e - 1] == '\r' || raw[e - 1] == '\n' || raw[e - 1] == ' ' || raw[e - 1] == '\t')) --e;
    if (b == e) return;
    std::lock_guard<std::mutex> lock(mu_);
    lines_.push_back(raw.substr(b, e - b));
    while (lines_.size() > kMaxLines) lines_.pop_front();
}

std::string ExportJob::progress_line() const {
    std::lock_guard<std::mutex> lock(mu_);
    return lines_.empty() ? std::string() : lines_.back();
}

std::vector<std::string> ExportJob::recent_lines() const {
    std::lock_guard<std::mutex> lock(mu_);
    return std::vector<std::string>(lines_.begin(), lines_.end());
}

std::optional<ExportOutcome> ExportJob::take_result() {
    if (running_) return std::nullopt;
    wait();
    std::lock_guard<std::mutex> lock(mu_);
    std::optional<ExportOutcome> r = std::move(result_);
    result_.reset();
    return r;
}

void ExportJob::wait() {
    if (thread_.joinable()) thread_.join();
}

}  // namespace fa::editor
