#include "fa/platform/integrity.h"

#include <future>
#include <memory>
#include <mutex>
#include <system_error>
#include <thread>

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

// One check per mounted pack, started by the first request. The worker is a detached thread that fulfils a promise, so replacing
// an entry (another pack was mounted) or leaving the process never waits for a check that is still reading the executable: the
// thread holds its own copies (the pack, the promise) and the cache is never destroyed (a destructor that ran at exit would have
// to wait for it, or free what it uses).
struct Cache {
    std::mutex mutex;
    std::shared_ptr<const PackReader> pack;  // what the future was started for (held, so its address is not reused)
    std::shared_future<Computed> future;
    bool started = false;
};

Cache& cache() {
    static Cache* c = new Cache();  // intentionally never freed, see above
    return *c;
}

Computed compute_safely(const std::shared_ptr<const PackReader>& pack) {
    try {
        return compute(pack);
    } catch (...) {
        Computed c;
        c.report.pack = pack_integrity(nullptr);
        c.report.executable.detail = "the check of the executable failed unexpectedly";
        return c;
    }
}

std::shared_future<Computed> start_or_get() {
    auto pack = fs::mounted_pack();
    Cache& c = cache();
    std::shared_future<Computed>
        old;  // released after the lock: an entry that is replaced is never joined under the mutex
    std::lock_guard<std::mutex> lock(c.mutex);
    if (!c.started || c.pack != pack) {
        old = std::move(c.future);
        c.pack = pack;
        c.started = true;
        auto promise = std::make_shared<std::promise<Computed>>();
        c.future = promise->get_future().share();
#if defined(__EMSCRIPTEN__)
        // The web build has no threads: the check there reads no file, so it runs now.
        promise->set_value(compute_safely(pack));
#else
        try {
            std::thread([pack, promise] { promise->set_value(compute_safely(pack)); }).detach();
        } catch (const std::system_error&) {
            promise->set_value(compute_safely(pack));  // no thread to be had: check here, once
        }
#endif
    }
    return c.future;
}

}  // namespace

IntegrityReport integrity_report() { return start_or_get().get().report; }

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
