#include "fa/platform/integrity.h"

#include <future>
#include <memory>
#include <mutex>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"

namespace fa {

namespace {

struct Computed {
    IntegrityReport report;
};

Computed compute(const std::shared_ptr<const PackReader>& pack) {
    Computed c;
    c.report.pack = pack_integrity(pack.get());
    if (auto answer = platform_executable_answer()) {
        c.report.executable = *answer;
    } else {
        c.report.executable = judge_executable(c.report.pack, running_executable_path(), running_code_signature());
    }
    c.report.installer = installer_integrity();
    return c;
}

struct Cache {
    std::mutex mutex;
    std::shared_ptr<const PackReader> pack;  // what the future was started for (held, so its address is not reused)
    std::shared_future<Computed> future;
    bool started = false;
};

Cache& cache() {
    static Cache c;
    return c;
}

std::shared_future<Computed> start_or_get() {
    auto pack = fs::mounted_pack();
    Cache& c = cache();
    std::lock_guard<std::mutex> lock(c.mutex);
    if (!c.started || c.pack != pack) {
        c.pack = pack;
        c.started = true;
        // The web build has no threads: the check there reads no file, so it runs when asked for.
#if defined(__EMSCRIPTEN__)
        const auto policy = std::launch::deferred;
#else
        const auto policy = std::launch::async;
#endif
        c.future = std::async(policy, [pack] { return compute(pack); }).share();
    }
    return c.future;
}

}  // namespace

IntegrityReport integrity_report() { return start_or_get().get().report; }

void integrity_prewarm() { (void)start_or_get(); }

Json integrity_to_json(const IntegrityReport& report, std::uint64_t frame, double time) {
    Json pack = Json::object();
    pack["present"] = report.pack.present;
    pack["encrypted"] = report.pack.encrypted;
    pack["signed"] = report.pack.isSigned;
    pack["signatureVerified"] = report.pack.signatureVerified;
    if (!report.pack.keyId.empty()) pack["keyId"] = report.pack.keyId;
    pack["release"] = report.pack.release;
    Json executable = Json::object();
    executable["checkedBy"] = report.executable.checkedBy;
    executable["ok"] = report.executable.ok;
    executable["detail"] = report.executable.detail;
    Json out = Json::object();
    out["pack"] = std::move(pack);
    out["executable"] = std::move(executable);
    if (report.installer) {
        Json certs = Json::array();
        for (const std::string& c : report.installer->signingCertSha256) certs.push_back(c);
        Json installer = Json::object();
        installer["packageName"] = report.installer->packageName;
        installer["installerPackage"] =
            report.installer->installerPackage.empty() ? Json(nullptr) : Json(report.installer->installerPackage);
        installer["signingCertSha256"] = std::move(certs);
        if (!report.installer->detail.empty()) installer["detail"] = report.installer->detail;
        out["installer"] = std::move(installer);
    }
    Json at = Json::object();
    at["frame"] = frame;
    at["time"] = time;
    out["checkedAt"] = std::move(at);
    return out;
}

}  // namespace fa
