// game.integrity() on Android: the system checks the APK's signature when it installs it, so there is no executable to hash;
// what a server can judge is who installed the app and which certificate(s) signed the APK (the same SHA-256 `apksigner` and
// Play Integrity's certificateSha256Digest give). Framework classes only, through the activity's JavaVM (android_jni.h).
#include <cstdarg>
#include <vector>

#include "android_jni.h"
#include "fa/core/crypto.h"
#include <time.h>

#include "fa/platform/integrity.h"

namespace fa {

std::filesystem::path running_executable_path() { return {}; }

CodeSignatureResult running_code_signature() {
    return {CodeSignature::Unavailable, "Android checks the signature of the APK when it installs it"};
}

std::optional<ExecutableIntegrity> platform_executable_answer() {
    ExecutableIntegrity out;
    out.detail = "Android checks the signature of the APK when it installs it; installer.signingCertSha256 lists the "
                 "certificate(s) it was signed with, for a server to compare";
    return out;
}

namespace {

jobject call_object(JNIEnv* env, jobject obj, const char* name, const char* sig, ...) {
    jclass cls = env->GetObjectClass(obj);
    jmethodID id = cls ? env->GetMethodID(cls, name, sig) : nullptr;
    if (cls) env->DeleteLocalRef(cls);
    if (!id) {
        android_clear_exception(env);
        return nullptr;
    }
    va_list args;
    va_start(args, sig);
    jobject result = env->CallObjectMethodV(obj, id, args);
    va_end(args);
    if (android_clear_exception(env)) return nullptr;
    return result;
}

std::string sha256_of_signature(JNIEnv* env, jobject signature) {
    jobject bytes = call_object(env, signature, "toByteArray", "()[B");
    if (!bytes) return {};
    jbyteArray array = static_cast<jbyteArray>(bytes);
    const jsize n = env->GetArrayLength(array);
    std::vector<std::uint8_t> der(static_cast<std::size_t>(n));
    if (n > 0) env->GetByteArrayRegion(array, 0, n, reinterpret_cast<jbyte*>(der.data()));
    env->DeleteLocalRef(array);
    if (android_clear_exception(env)) return {};
    return crypto::hex_encode(crypto::sha256(der));
}

}  // namespace

std::optional<InstallerIntegrity> installer_integrity() {
    InstallerIntegrity out;
    const ANativeActivity* act = android_activity();
    JNIEnv* env = android_thread_env();
    if (!act || !env || !act->clazz) {
        out.detail = "the Android activity is not available";
        return out;
    }
    jobject activity = act->clazz;
    jstring packageJ = static_cast<jstring>(call_object(env, activity, "getPackageName", "()Ljava/lang/String;"));
    out.packageName = android_string(env, packageJ);
    jobject pm = call_object(env, activity, "getPackageManager", "()Landroid/content/pm/PackageManager;");
    if (!pm || !packageJ) {
        out.detail = "the PackageManager is not available";
        if (pm) env->DeleteLocalRef(pm);
        if (packageJ) env->DeleteLocalRef(packageJ);
        return out;
    }
    // Who installed it: getInstallSourceInfo (API 30), else getInstallerPackageName.
    jstring installer = nullptr;
    if (act->sdkVersion >= 30) {
        jobject source = call_object(env, pm, "getInstallSourceInfo",
                                     "(Ljava/lang/String;)Landroid/content/pm/InstallSourceInfo;", packageJ);
        if (source) {
            installer =
                static_cast<jstring>(call_object(env, source, "getInstallingPackageName", "()Ljava/lang/String;"));
            env->DeleteLocalRef(source);
        }
    } else {
        installer = static_cast<jstring>(
            call_object(env, pm, "getInstallerPackageName", "(Ljava/lang/String;)Ljava/lang/String;", packageJ));
    }
    out.installerPackage = android_string(env, installer);
    if (installer) env->DeleteLocalRef(installer);
    // The signing certificates: PackageInfo.signingInfo (API 28, GET_SIGNING_CERTIFICATES = 0x08000000), else .signatures
    // (GET_SIGNATURES = 0x40).
    const bool signingInfo = act->sdkVersion >= 28;
    jobject info = call_object(env, pm, "getPackageInfo", "(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;",
                               packageJ, static_cast<jint>(signingInfo ? 0x08000000 : 0x40));
    jobjectArray signatures = nullptr;
    if (info) {
        jclass infoCls = env->GetObjectClass(info);
        if (signingInfo) {
            jfieldID field = env->GetFieldID(infoCls, "signingInfo", "Landroid/content/pm/SigningInfo;");
            jobject si = field ? env->GetObjectField(info, field) : nullptr;
            if (si) {
                signatures = static_cast<jobjectArray>(
                    call_object(env, si, "getApkContentsSigners", "()[Landroid/content/pm/Signature;"));
                env->DeleteLocalRef(si);
            }
        } else {
            jfieldID field = env->GetFieldID(infoCls, "signatures", "[Landroid/content/pm/Signature;");
            if (field) signatures = static_cast<jobjectArray>(env->GetObjectField(info, field));
        }
        android_clear_exception(env);
        env->DeleteLocalRef(infoCls);
    }
    if (signatures) {
        const jsize n = env->GetArrayLength(signatures);
        for (jsize i = 0; i < n && i < 16; ++i) {
            jobject signature = env->GetObjectArrayElement(signatures, i);
            if (!signature) continue;
            if (std::string hash = sha256_of_signature(env, signature); !hash.empty())
                out.signingCertSha256.push_back(hash);
            env->DeleteLocalRef(signature);
        }
        env->DeleteLocalRef(signatures);
    }
    if (info) env->DeleteLocalRef(info);
    env->DeleteLocalRef(pm);
    env->DeleteLocalRef(packageJ);
    if (out.signingCertSha256.empty()) out.detail = "the APK's signing certificates could not be read";
    return out;
}

// CLOCK_BOOTTIME counts the time asleep too; std::chrono::steady_clock is CLOCK_MONOTONIC.
double platform_clock_seconds() {
    timespec ts{};
    if (clock_gettime(CLOCK_BOOTTIME, &ts) != 0) return -1.0;
    return double(ts.tv_sec) + double(ts.tv_nsec) * 1e-9;
}

}  // namespace fa
