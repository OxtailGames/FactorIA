// The certificate an Android export will be signed with, for the pack to record (kSigningCertFile, fa/core/integrity.h): the
// player compares it with the one the system reports for the installed app, and a repacked APK (signed with someone else's
// key) shows up as a mismatch. Gradle signs the APK AFTER the pack is written, so the certificate is read from the keystore
// here with the `keytool` of the JDK the export uses, the same keystore Gradle is then given.
#include <algorithm>
#include <filesystem>
#include <system_error>

#include "export_internal.h"
#include "fa/core/crypto.h"
#include "fa/core/process.h"
#include "fa/core/pubkey.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"

namespace fa::export_detail {

namespace {

// The environment variable that carries the keystore password to keytool (-storepass:env): not on the command line, where a
// process list shows it.
constexpr const char* kPasswordVariable = "FACTORIA_KEYTOOL_STOREPASS";

// The first few lines of what keytool said, for an error message.
std::string keytool_words(const ProcessResult& run) {
    std::string text = std::string(trim(run.stderrText));
    if (text.empty()) text = std::string(trim(run.stdoutText));
    constexpr std::size_t kMax = 400;
    if (text.size() > kMax) text = text.substr(0, kMax) + "...";
    return text.empty() ? "it printed nothing" : text;
}

}  // namespace

Result<std::string> keystore_cert_sha256(const std::string& jdkDir, const std::string& keystore,
                                         const std::string& alias, const std::string& password) {
    const bool debugKey = alias == "androiddebugkey";
    const bool windows = host_platform() == "windows";
    const stdfs::path keytool = stdfs::path(jdkDir) / "bin" / (windows ? "keytool.exe" : "keytool");
    std::error_code ec;
    if (jdkDir.empty() || !stdfs::is_regular_file(os_path(keytool), ec))
        return err("export: keytool was not found" +
                       (jdkDir.empty() ? std::string(", because no JDK was found") : " in the JDK " + jdkDir) +
                       ", and the export needs it to record the certificate the APK is signed with (so that the player "
                       "can notice a repacked copy)",
                   "Run `factoria setup android` to install a JDK and the Android SDK, or point JAVA_HOME (or the JDK "
                   "folder of ~/.factoria/export.json) at a JDK that has bin/keytool.");
    ProcessOptions po;
    // The paths reach a child process as UTF-8 (the native strings of the plan are the ANSI code page on Windows).
    po.argv = {fs::path_to_utf8(keytool),
               "-exportcert",
               "-rfc",
               "-keystore",
               fs::path_to_utf8(stdfs::path(keystore)),
               "-alias",
               alias,
               std::string("-storepass:env"),
               kPasswordVariable};
    po.env[kPasswordVariable] = password;
    po.timeoutSeconds = 120;  // a safety net: keytool answers in well under a second
    auto run = run_process(po);
    if (!run.ok())
        return err(
            "export: cannot run keytool (" + generic(keytool) + "): " + run.error().message,
            "Check that the JDK is complete (bin/keytool must be executable); `factoria setup android` installs one.");
    if (run->timedOut)
        return err("export: keytool did not answer within two minutes while reading the certificate of the keystore " +
                       keystore,
                   "Check that the keystore file is on a disk that answers, then export again.");
    if (run->exitCode != 0)
        return err("export: keytool could not read the certificate '" + alias + "' of the keystore " + keystore + ": " +
                       keytool_words(*run),
                   debugKey
                       ? "The debug keystore of this computer cannot be read (it may be damaged): delete it so that "
                         "Gradle makes a new one at the next build (" +
                             keystore + "), or use a release keystore (export.android.signing)."
                       : "Check the alias (keytool -list -keystore <file> shows it) and the keystore password "
                         "(FACTORIA_ANDROID_KEYSTORE_PASSWORD). The pack records this certificate so that the player "
                         "can tell a repacked APK from yours.");
    auto der = crypto::pem_decode(run->stdoutText, "CERTIFICATE");
    if (!der.ok())
        return err("export: keytool printed no certificate for '" + alias + "' of the keystore " + keystore + ": " +
                       der.error().message,
                   "Check that the alias names a key entry with a certificate (keytool -list -v -keystore <file>).");
    return crypto::hex_encode(crypto::sha256(der.value()));
}

Result<std::vector<std::string>> android_signing_certs(const Project& p, const AndroidPlan& a,
                                                       std::vector<std::string>& warnings) {
    const std::vector<std::string>& extra = p.settings.android.signingCerts;
    std::vector<std::string> certs;
    if (a.format == "aab" && extra.empty()) {
        warnings.push_back(
            "An Android App Bundle is signed again by Google Play (Play App Signing), so the certificate of this "
            "export is "
            "not the one the players' devices will see, and the pack records no signing certificate: the player cannot "
            "tell "
            "a repacked copy (game.integrity().signature stays \"unknown\"). Add the \"App signing key certificate\" "
            "SHA-256 "
            "of the Play Console (Test and release > Setup > App signing) to export.android.signingCerts.");
        return certs;
    }
    // The certificate of the export itself: the release keystore when a release build has one, else the debug key.
    std::string keystore, alias, password, what;
    if (!a.keystore.empty()) {
        keystore = a.keystore;
        alias = a.alias;
        password = a.secrets.keystorePassword;
        what = "the release keystore";
        if (password.empty()) {
            // Only a "gradle" export gets here with no password (an apk or aab export stopped in the plan).
            warnings.push_back("The pack records no signing certificate: the release keystore's password is not set, "
                               "so keytool cannot read "
                               "it now (set FACTORIA_ANDROID_KEYSTORE_PASSWORD to have the certificate recorded; the "
                               "build you run in the "
                               "Gradle project needs it anyway).");
            return certs;
        }
    } else if (a.format == "gradle") {
        // A Gradle project is built somewhere else (Android Studio on another computer, a CI that makes a fresh debug keystore
        // each run): its debug key is not the one of this computer, so recording this computer's would make every honest
        // install look repacked. Only what the game lists itself is recorded.
        if (extra.empty())
            warnings.push_back("The pack records no signing certificate: this Gradle project has no release keystore, "
                               "so its build is signed "
                               "with the debug key of whichever computer builds it, which this export cannot know. For "
                               "the player to tell a "
                               "repacked copy, set a release keystore (export.android.signing) or list the certificate "
                               "the build is signed "
                               "with in export.android.signingCerts.");
        else
            certs = extra;
        return certs;
    } else {
        keystore = a.debugKeystore;
        alias = "androiddebugkey";
        password = "android";  // the fixed password of the Android debug keystore
        what = "the debug key";
        std::error_code ec;
        if (keystore.empty() || !stdfs::is_regular_file(os_path(stdfs::path(keystore)), ec)) {
            warnings.push_back(
                "The pack records no signing certificate: this build is signed with the debug key, and this computer "
                "has no "
                "debug keystore yet (" +
                (keystore.empty() ? std::string("no home folder is known") : keystore) +
                "). Gradle makes it at the first build: export again afterwards, or use a release keystore "
                "(export.android.signing).");
            return certs;
        }
    }
    auto own = keystore_cert_sha256(a.toolchain.jdk, keystore, alias, password);
    if (!own.ok()) {
        // An apk or aab export builds here, with this JDK and this keystore: a keystore that cannot be read stops it. A
        // Gradle project is built somewhere else (Android Studio, another computer), so it only loses the record.
        if (a.format != "gradle") return own.error();
        warnings.push_back("The pack records no signing certificate: the certificate of " + what +
                           " could not be read. " + own.error().message + " " + own.error().hint);
        return certs;
    }
    certs.push_back(own.value());
    for (const std::string& cert : extra)
        if (std::find(certs.begin(), certs.end(), cert) == certs.end()) certs.push_back(cert);
    return certs;
}

}  // namespace fa::export_detail
