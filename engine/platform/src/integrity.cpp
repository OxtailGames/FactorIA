#include "fa/platform/integrity.h"

#include <chrono>
#include <future>
#include <memory>
#include <mutex>
#include <system_error>
#include <thread>
#ifdef __EMSCRIPTEN__
#include <emscripten.h>
#include <emscripten/html5.h>  // emscripten_date_now
#endif

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"
#include "fa/platform/boot_clock.h"

namespace fa {

namespace {

struct Computed {
    IntegrityReport report;
};

// The file whose bytes are hashed. Linux: /proc/self/exe is the program this process runs even when its file was replaced or
// removed while it runs; the path of that file would now be the new version (or nothing).
std::filesystem::path executable_bytes_path() {
#if defined(__linux__) && !defined(__ANDROID__)
    return "/proc/self/exe";
#else
    return {};
#endif
}

// The executable part, on its own so that a failure here never takes the pack's part with it.
void compute_executable(const PackIntegrity& pack, IntegrityReport& report) {
    if (auto answer = platform_executable_answer()) {
        report.executable = *answer;
    } else {
        report.executable =
            judge_executable(pack, running_executable_path(), running_code_signature(), executable_bytes_path());
    }
    report.installer = installer_integrity();
}

Computed compute_safely(const std::shared_ptr<const PackReader>& pack) {
    Computed c;
    try {
        c.report.pack = pack_integrity(pack.get());
    } catch (...) {
        c.report.pack = pack_integrity(nullptr);
        c.report.pack.playerHashesNote = "the check of the pack failed unexpectedly";
    }
    try {
        compute_executable(c.report.pack, c.report);
    } catch (...) {
        c.report.executable = ExecutableIntegrity{};
        c.report.executable.detail = "the check of the executable failed unexpectedly";
    }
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
            // The thread lets go of the pack before it answers: the last holder of an old PackReader is then the cache or the
            // mount, never this thread (which may still be running when the process exits).
            std::thread([pack, promise]() mutable {
                Computed c = compute_safely(pack);
                pack.reset();
                promise->set_value(std::move(c));
            }).detach();
        } catch (const std::system_error&) {
            promise->set_value(compute_safely(pack));  // no thread to be had: check here, once
        }
#endif
    }
    return c.future;
}

}  // namespace

ClockSample sample_clocks() {
    ClockSample s;
    s.steady = std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
#ifdef __EMSCRIPTEN__
    // std::chrono::steady_clock reads performance.now() there, which is also the boot clock (boot_clock_web.cpp): the
    // second clock is Date.now() (a step of the user's clock longer than a second is dropped by SpeedWatch like a
    // sleep). The wall clock is Date.now() too, so its vote would only repeat the platform clock's: it does not vote.
    s.platform = emscripten_date_now() * 1e-3;
    s.wallIsIndependent = false;
#else
    // The boot clock (fa/platform/boot_clock.h) is a different OS clock from steady_clock on every other platform.
    const std::int64_t bootMs = boot_clock_ms();
    s.platform = bootMs > 0 ? double(bootMs) * 1e-3 : -1.0;  // 0: the system gives no boot clock, nothing to compare
#endif
    s.wall = std::chrono::duration<double>(std::chrono::system_clock::now().time_since_epoch()).count();
    return s;
}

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
    executable["signer"] = report.executable.signer;
    executable["signerSha256"] = report.executable.signerSha256;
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
