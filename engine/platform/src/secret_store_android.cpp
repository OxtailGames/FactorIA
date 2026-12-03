// The secret store on Android (secret_store_impl.h): the Android Keystore, through the framework's own classes over JNI (no
// Java code of the engine).
//
// A key is an HMAC-SHA256 key of the Keystore ("factoria/<app id>/key/<name>", PURPOSE_SIGN, 256 bits), made in StrongBox
// when the device lists FEATURE_STRONGBOX_KEYSTORE (and in the TEE when it does not, or when StrongBox refuses the key); the
// Keystore computes the HMAC (Mac.doFinal) and never hands the key out, so system_read(Item::Key) only says whether it is
// there. A counter is a file in the app's no-backup folder (getNoBackupFilesDir(), which Android's backups never copy):
// "<no-backup>/<app id>/secret-store/<name>.counter", signed with the Keystore key "factoria/<app id>/counter-mac"
// (secret_store_parts.h: the record and what its HMAC covers), so an edited file, or one copied from another counter, reads
// as Damaged. A copy of the same counter's older, validly signed file is not detected: that needs root, or a restore of the
// whole app data folder by a tool that can write it. The marks, the backend record and the lock are files next to the counters
// (secret_store.cpp). There is no file fallback: a key made in a file while the Keystore does not answer would be another key
// once it does.
//
// Every call runs under secret_store.cpp's process lock, on whatever thread called it: android_thread_env() attaches a
// thread that is not attached yet (and detaches it when it ends). Every local reference is released (Local), and every Java
// exception is cleared and becomes the message of a SystemError.
#include <jni.h>

#include <atomic>
#include <cstdint>
#include <filesystem>
#include <mutex>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <system_error>

#include "android_jni.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/private_file.h"
#include "secret_store_impl.h"
#include "secret_store_parts.h"

namespace fa::secret_store_detail {

namespace {

constexpr jint kPurposeSign = 4;              // KeyProperties.PURPOSE_SIGN
constexpr jint kSecurityLevelTee = 1;         // KeyProperties.SECURITY_LEVEL_TRUSTED_ENVIRONMENT (API 31)
constexpr jint kSecurityLevelStrongBox = 2;   // KeyProperties.SECURITY_LEVEL_STRONGBOX (API 31)
constexpr std::size_t kCounterFileMax = 256;  // "factoria-counter 1", 20 digits, 64 hex digits and line ends

// A local reference, deleted when it goes.
template <class T>
class Local {
public:
    Local(JNIEnv* env, T ref) : env_(env), ref_(ref) {}
    Local(const Local&) = delete;
    Local& operator=(const Local&) = delete;
    ~Local() {
        if (ref_) env_->DeleteLocalRef(ref_);
    }
    T get() const { return ref_; }
    explicit operator bool() const { return ref_ != nullptr; }

private:
    JNIEnv* env_;
    T ref_;
};

// The JNIEnv of this thread and the first Java exception of a sequence of calls, cleared and kept as text. It also holds a
// local frame: every local reference made while it lives (the Local<> wrappers delete theirs earlier; any one that escapes
// them, as JNI calls inside android_take_exception may make) is freed when it goes, so a thread the engine attached once and
// that calls the store again and again never fills its local reference table. Declared before the Local<> of its scope.
struct Jni {
    JNIEnv* env = nullptr;
    std::string failure;       // "<what>: <exception class>: <message>"
    std::string failureClass;  // the exception's class name
    bool framed = false;
    std::string frameFailure;  // the local frame could not be made (the calls go on without it); never a call's failure

    explicit Jni(JNIEnv* e) : env(e) {
        framed = env->PushLocalFrame(64) == 0;
        if (!framed && env->ExceptionCheck()) {
            // Out of memory for the frame: the references the Local<> wrappers hold are still freed one by one. The
            // exception is cleared and kept apart: `failure` says "a call of this sequence failed", and it has not.
            const JavaError err = android_take_exception(env);
            frameFailure = "PushLocalFrame: " + err.cls + (err.message.empty() ? "" : ": " + err.message);
        }
    }
    ~Jni() {
        if (framed) env->PopLocalFrame(nullptr);
    }
    Jni(const Jni&) = delete;
    Jni& operator=(const Jni&) = delete;

    // False (and the exception taken) when the last call threw.
    bool ok(const char* what) {
        if (!env->ExceptionCheck()) return true;
        const JavaError e = android_take_exception(env);
        if (failure.empty()) {
            failure = std::string(what) + ": " + e.cls + (e.message.empty() ? "" : ": " + e.message);
            if (!e.causeCls.empty())
                failure += " (" + e.causeCls + (e.causeMessage.empty() ? "" : ": " + e.causeMessage) + ")";
            failureClass = e.cls;
        }
        return false;
    }
    void forget() {
        failure.clear();
        failureClass.clear();
    }
    Local<jclass> find(const char* name) {
        jclass c = env->FindClass(name);
        ok(name);
        return Local<jclass>(env, c);
    }
    Local<jstring> string(std::string_view text) {
        jstring s = env->NewStringUTF(std::string(text).c_str());
        ok("NewStringUTF");
        return Local<jstring>(env, s);
    }
    Local<jbyteArray> bytes(std::span<const std::uint8_t> data) {
        jbyteArray a = env->NewByteArray(static_cast<jsize>(data.size()));
        if (!ok("NewByteArray") || !a) return Local<jbyteArray>(env, nullptr);
        Local<jbyteArray> out(env, a);
        if (!data.empty())
            env->SetByteArrayRegion(a, 0, static_cast<jsize>(data.size()), reinterpret_cast<const jbyte*>(data.data()));
        if (!ok("SetByteArrayRegion")) return Local<jbyteArray>(env, nullptr);
        return Local<jbyteArray>(env, static_cast<jbyteArray>(env->NewLocalRef(out.get())));
    }
};

Error keystore_error(const Jni& jni, const std::string& what, SecretStoreFailure& why) {
    why = SecretStoreFailure::SystemError;
    return make_error("The Android Keystore refused to " + what + ": " +
                          (jni.failure.empty() ? "no answer" : jni.failure),
                      "Try again; if it keeps failing the device's Keystore is broken (a custom ROM, a lock screen "
                      "reset by a tool): what was sealed with its keys cannot be opened on it.");
}

Error no_vm(SecretStoreFailure& why) {
    why = SecretStoreFailure::Unavailable;
    return make_error(
        "The Android Keystore cannot be reached: there is no Java VM (the game's activity is not running)",
        "Call the secret store while the game's activity runs.");
}

std::string key_alias(std::string_view appId, std::string_view name) {
    return "factoria/" + std::string(appId) + "/key/" + std::string(name);
}

std::string counter_mac_alias(std::string_view appId) { return "factoria/" + std::string(appId) + "/counter-mac"; }

// KeyStore.getInstance("AndroidKeyStore"), loaded.
Local<jobject> open_keystore(Jni& jni) {
    JNIEnv* env = jni.env;
    Local<jclass> cls = jni.find("java/security/KeyStore");
    if (!cls) return Local<jobject>(env, nullptr);
    jmethodID getInstance =
        env->GetStaticMethodID(cls.get(), "getInstance", "(Ljava/lang/String;)Ljava/security/KeyStore;");
    if (!jni.ok("KeyStore.getInstance") || !getInstance) return Local<jobject>(env, nullptr);
    jmethodID load = env->GetMethodID(cls.get(), "load", "(Ljava/security/KeyStore$LoadStoreParameter;)V");
    if (!jni.ok("KeyStore.load") || !load) return Local<jobject>(env, nullptr);
    Local<jstring> type = jni.string("AndroidKeyStore");
    jobject ks = env->CallStaticObjectMethod(cls.get(), getInstance, type.get());
    if (!jni.ok("KeyStore.getInstance(\"AndroidKeyStore\")") || !ks) return Local<jobject>(env, nullptr);
    Local<jobject> out(env, ks);
    env->CallVoidMethod(ks, load, static_cast<jobject>(nullptr));
    if (!jni.ok("KeyStore.load")) return Local<jobject>(env, nullptr);
    return Local<jobject>(env, env->NewLocalRef(ks));
}

// The key `alias` of the Keystore; null when there is none (and jni.failure empty) or when the call failed.
Local<jobject> get_key(Jni& jni, jobject ks, std::string_view alias) {
    JNIEnv* env = jni.env;
    Local<jclass> cls(env, env->GetObjectClass(ks));
    jmethodID getKey = env->GetMethodID(cls.get(), "getKey", "(Ljava/lang/String;[C)Ljava/security/Key;");
    if (!jni.ok("KeyStore.getKey") || !getKey) return Local<jobject>(env, nullptr);
    Local<jstring> a = jni.string(alias);
    jobject key = env->CallObjectMethod(ks, getKey, a.get(), static_cast<jcharArray>(nullptr));
    if (!jni.ok("KeyStore.getKey")) return Local<jobject>(env, nullptr);
    return Local<jobject>(env, key);
}

bool contains_alias(Jni& jni, jobject ks, std::string_view alias) {
    JNIEnv* env = jni.env;
    Local<jclass> cls(env, env->GetObjectClass(ks));
    jmethodID contains = env->GetMethodID(cls.get(), "containsAlias", "(Ljava/lang/String;)Z");
    if (!jni.ok("KeyStore.containsAlias") || !contains) return false;
    Local<jstring> a = jni.string(alias);
    const jboolean there = env->CallBooleanMethod(ks, contains, a.get());
    return jni.ok("KeyStore.containsAlias") && there == JNI_TRUE;
}

void delete_entry(Jni& jni, jobject ks, std::string_view alias) {
    JNIEnv* env = jni.env;
    Local<jclass> cls(env, env->GetObjectClass(ks));
    jmethodID del = env->GetMethodID(cls.get(), "deleteEntry", "(Ljava/lang/String;)V");
    if (!jni.ok("KeyStore.deleteEntry") || !del) return;
    Local<jstring> a = jni.string(alias);
    env->CallVoidMethod(ks, del, a.get());
    jni.ok("KeyStore.deleteEntry");
}

// The activity, a Context (a global reference sokol_app keeps).
jobject context() {
    const ANativeActivity* activity = android_activity();
    return activity ? activity->clazz : nullptr;
}

bool has_strongbox(Jni& jni) {
    JNIEnv* env = jni.env;
    jobject ctx = context();
    if (!ctx) return false;
    Local<jclass> ctxCls(env, env->GetObjectClass(ctx));
    jmethodID getPm = env->GetMethodID(ctxCls.get(), "getPackageManager", "()Landroid/content/pm/PackageManager;");
    if (!jni.ok("getPackageManager") || !getPm) return false;
    Local<jobject> pm(env, env->CallObjectMethod(ctx, getPm));
    if (!jni.ok("getPackageManager") || !pm) return false;
    Local<jclass> pmCls(env, env->GetObjectClass(pm.get()));
    jmethodID has = env->GetMethodID(pmCls.get(), "hasSystemFeature", "(Ljava/lang/String;)Z");
    if (!jni.ok("hasSystemFeature") || !has) return false;
    Local<jstring> feature = jni.string("android.hardware.strongbox_keystore");
    const jboolean yes = env->CallBooleanMethod(pm.get(), has, feature.get());
    return jni.ok("hasSystemFeature") && yes == JNI_TRUE;
}

// A new HMAC-SHA256 key `alias` in the Keystore, in StrongBox when `strongBox`. False with jni.failure set when it failed;
// `strongBoxRefused` when StrongBox said no (StrongBoxUnavailableException), so the caller may make it in the TEE.
bool generate_key(Jni& jni, std::string_view alias, bool strongBox, bool& strongBoxRefused) {
    JNIEnv* env = jni.env;
    strongBoxRefused = false;
    Local<jclass> builderCls = jni.find("android/security/keystore/KeyGenParameterSpec$Builder");
    if (!builderCls) return false;
    jmethodID ctor = env->GetMethodID(builderCls.get(), "<init>", "(Ljava/lang/String;I)V");
    if (!jni.ok("KeyGenParameterSpec.Builder()") || !ctor) return false;
    jmethodID setKeySize =
        env->GetMethodID(builderCls.get(), "setKeySize", "(I)Landroid/security/keystore/KeyGenParameterSpec$Builder;");
    if (!jni.ok("KeyGenParameterSpec.Builder.setKeySize") || !setKeySize) return false;
    jmethodID build = env->GetMethodID(builderCls.get(), "build", "()Landroid/security/keystore/KeyGenParameterSpec;");
    if (!jni.ok("KeyGenParameterSpec.Builder.build") || !build) return false;
    Local<jstring> a = jni.string(alias);
    Local<jobject> builder(env, env->NewObject(builderCls.get(), ctor, a.get(), kPurposeSign));
    if (!jni.ok("new KeyGenParameterSpec.Builder") || !builder) return false;
    Local<jobject> sized(env, env->CallObjectMethod(builder.get(), setKeySize, static_cast<jint>(256)));
    if (!jni.ok("KeyGenParameterSpec.Builder.setKeySize")) return false;
    if (strongBox) {
        jmethodID setStrongBox = env->GetMethodID(builderCls.get(), "setIsStrongBoxBacked",
                                                  "(Z)Landroid/security/keystore/KeyGenParameterSpec$Builder;");
        if (!jni.ok("KeyGenParameterSpec.Builder.setIsStrongBoxBacked") || !setStrongBox) return false;
        Local<jobject> boxed(env, env->CallObjectMethod(builder.get(), setStrongBox, JNI_TRUE));
        if (!jni.ok("KeyGenParameterSpec.Builder.setIsStrongBoxBacked")) return false;
    }
    Local<jobject> spec(env, env->CallObjectMethod(builder.get(), build));
    if (!jni.ok("KeyGenParameterSpec.Builder.build") || !spec) return false;

    Local<jclass> genCls = jni.find("javax/crypto/KeyGenerator");
    if (!genCls) return false;
    jmethodID getInstance = env->GetStaticMethodID(genCls.get(), "getInstance",
                                                   "(Ljava/lang/String;Ljava/lang/String;)Ljavax/crypto/KeyGenerator;");
    if (!jni.ok("KeyGenerator.getInstance") || !getInstance) return false;
    jmethodID init = env->GetMethodID(genCls.get(), "init", "(Ljava/security/spec/AlgorithmParameterSpec;)V");
    if (!jni.ok("KeyGenerator.init") || !init) return false;
    jmethodID generate = env->GetMethodID(genCls.get(), "generateKey", "()Ljavax/crypto/SecretKey;");
    if (!jni.ok("KeyGenerator.generateKey") || !generate) return false;
    Local<jstring> alg = jni.string("HmacSHA256");
    Local<jstring> provider = jni.string("AndroidKeyStore");
    Local<jobject> gen(env, env->CallStaticObjectMethod(genCls.get(), getInstance, alg.get(), provider.get()));
    if (!jni.ok("KeyGenerator.getInstance(\"HmacSHA256\", \"AndroidKeyStore\")") || !gen) return false;
    env->CallVoidMethod(gen.get(), init, spec.get());
    if (!jni.ok("KeyGenerator.init")) return false;
    Local<jobject> key(env, env->CallObjectMethod(gen.get(), generate));
    if (!jni.ok("KeyGenerator.generateKey")) {
        strongBoxRefused = strongBox && jni.failureClass.find("StrongBoxUnavailableException") != std::string::npos;
        return false;
    }
    return static_cast<bool>(key);
}

// Mac.getInstance("HmacSHA256"), init(key), doFinal(data): computed inside the Keystore.
std::optional<SecretBytes> hmac_with(Jni& jni, jobject key, std::span<const std::uint8_t> data) {
    JNIEnv* env = jni.env;
    Local<jclass> macCls = jni.find("javax/crypto/Mac");
    if (!macCls) return std::nullopt;
    jmethodID getInstance =
        env->GetStaticMethodID(macCls.get(), "getInstance", "(Ljava/lang/String;)Ljavax/crypto/Mac;");
    if (!jni.ok("Mac.getInstance") || !getInstance) return std::nullopt;
    jmethodID init = env->GetMethodID(macCls.get(), "init", "(Ljava/security/Key;)V");
    if (!jni.ok("Mac.init") || !init) return std::nullopt;
    jmethodID doFinal = env->GetMethodID(macCls.get(), "doFinal", "([B)[B");
    if (!jni.ok("Mac.doFinal") || !doFinal) return std::nullopt;
    Local<jstring> alg = jni.string("HmacSHA256");
    Local<jobject> mac(env, env->CallStaticObjectMethod(macCls.get(), getInstance, alg.get()));
    if (!jni.ok("Mac.getInstance(\"HmacSHA256\")") || !mac) return std::nullopt;
    env->CallVoidMethod(mac.get(), init, key);
    if (!jni.ok("Mac.init")) return std::nullopt;
    Local<jbyteArray> in = jni.bytes(data);
    if (!in) return std::nullopt;
    Local<jbyteArray> out(env, static_cast<jbyteArray>(env->CallObjectMethod(mac.get(), doFinal, in.get())));
    if (!jni.ok("Mac.doFinal") || !out) return std::nullopt;
    SecretBytes bytes{};
    if (env->GetArrayLength(out.get()) != static_cast<jsize>(bytes.size())) {
        jni.failure = "Mac.doFinal: the HMAC is not 32 bytes";
        return std::nullopt;
    }
    env->GetByteArrayRegion(out.get(), 0, static_cast<jsize>(bytes.size()), reinterpret_cast<jbyte*>(bytes.data()));
    if (!jni.ok("GetByteArrayRegion")) return std::nullopt;
    return bytes;
}

// Where the key lives, from its KeyInfo: 2 StrongBox, 1 the TEE (or secure hardware before API 31), 0 software, -1 unknown.
int security_level(Jni& jni, jobject key) {
    JNIEnv* env = jni.env;
    Local<jclass> factoryCls = jni.find("javax/crypto/SecretKeyFactory");
    if (!factoryCls) return -1;
    Local<jclass> infoCls = jni.find("android/security/keystore/KeyInfo");
    if (!infoCls) return -1;
    jmethodID getInstance = env->GetStaticMethodID(
        factoryCls.get(), "getInstance", "(Ljava/lang/String;Ljava/lang/String;)Ljavax/crypto/SecretKeyFactory;");
    if (!jni.ok("SecretKeyFactory.getInstance") || !getInstance) return -1;
    jmethodID getKeySpec = env->GetMethodID(factoryCls.get(), "getKeySpec",
                                            "(Ljavax/crypto/SecretKey;Ljava/lang/Class;)Ljava/security/spec/KeySpec;");
    if (!jni.ok("SecretKeyFactory.getKeySpec") || !getKeySpec) return -1;
    Local<jstring> alg = jni.string("HmacSHA256");
    Local<jstring> provider = jni.string("AndroidKeyStore");
    Local<jobject> factory(env, env->CallStaticObjectMethod(factoryCls.get(), getInstance, alg.get(), provider.get()));
    if (!jni.ok("SecretKeyFactory.getInstance") || !factory) return -1;
    Local<jobject> info(env, env->CallObjectMethod(factory.get(), getKeySpec, key, infoCls.get()));
    if (!jni.ok("SecretKeyFactory.getKeySpec") || !info) return -1;
    // getSecurityLevel() is API 31; an older system only says whether the key is in secure hardware (NoSuchMethodError).
    jmethodID level = env->GetMethodID(infoCls.get(), "getSecurityLevel", "()I");
    android_clear_exception(env);
    if (level) {
        const jint l = env->CallIntMethod(info.get(), level);
        if (!jni.ok("KeyInfo.getSecurityLevel")) return -1;
        return l == kSecurityLevelStrongBox ? 2 : l == kSecurityLevelTee ? 1 : 0;
    }
    jmethodID inside = env->GetMethodID(infoCls.get(), "isInsideSecureHardware", "()Z");
    if (!jni.ok("KeyInfo.isInsideSecureHardware") || !inside) return -1;
    const jboolean yes = env->CallBooleanMethod(info.get(), inside);
    if (!jni.ok("KeyInfo.isInsideSecureHardware")) return -1;
    return yes == JNI_TRUE ? 1 : 0;
}

SystemStatus base_status() {
    SystemStatus s;
    s.kind = SecretStoreKind::AndroidKeystore;
    s.derivesItself = true;
    s.fileFallback = false;
    return s;
}

// The statuses system_status() hands out. Readers copy a status without a lock, so none that was published is ever written
// again: a good probe publishes `ok`, and the key's security level (known later) publishes `leveled`, a copy of it with the
// level, instead of editing `ok`. Both are written under `m`.
struct StatusSlots {
    std::mutex m;
    std::atomic<const SystemStatus*> good{nullptr};  // the status of a good probe; null until the Keystore answered
    std::atomic<bool> levelKnown{false};
    SystemStatus ok = base_status();
    SystemStatus leveled = base_status();
    SystemStatus noVm = [] {
        SystemStatus s = base_status();
        s.detail =
            "the Android Keystore cannot be reached: there is no Java VM (the game's activity is not running yet)";
        return s;
    }();
    SystemStatus broken = base_status();
    bool brokenSet = false;
};
StatusSlots& status_slots() {
    static StatusSlots slots;
    return slots;
}

// Probed until a probe succeeds: a first call before the activity runs (no Java VM yet) or while the Keystore does not
// answer is not the answer for the rest of the process. A failed probe returns one of two fixed statuses (written once,
// under the mutex), so a reader never sees one change; the good one is written before `good` is published.
const SystemStatus& probed_status() {
    StatusSlots& S = status_slots();
    if (const SystemStatus* g = S.good.load(std::memory_order_acquire)) return *g;
    std::lock_guard<std::mutex> guard(S.m);
    if (const SystemStatus* g = S.good.load(std::memory_order_acquire)) return *g;
    JNIEnv* env = android_thread_env();
    if (!env) return S.noVm;
    Jni jni(env);
    Local<jobject> ks = open_keystore(jni);
    if (!ks) {
        if (!S.brokenSet) {
            S.broken.detail = "the Android Keystore does not answer: " + jni.failure;
            S.brokenSet = true;
        }
        return S.broken;
    }
    S.ok.available = true;
    S.ok.detail = has_strongbox(jni)
                      ? "the Android Keystore (new keys are made in StrongBox, which this device has)"
                      : "the Android Keystore (new keys are made in the TEE: this device has no StrongBox)";
    S.good.store(&S.ok, std::memory_order_release);
    return S.ok;
}

// Once per process: where the first key used lives (secret_store_info). Only written when the probe was good, under the
// probe's mutex, as a new status (see StatusSlots).
void note_security_level(Jni& jni, jobject key) {
    StatusSlots& S = status_slots();
    if (S.levelKnown.load(std::memory_order_acquire)) return;
    const int level = security_level(jni, key);
    jni.forget();  // only informative: a KeyInfo that cannot be read changes nothing else
    if (level < 0) return;
    std::lock_guard<std::mutex> guard(S.m);
    const SystemStatus* g = S.good.load(std::memory_order_acquire);
    if (!g || S.levelKnown.load(std::memory_order_acquire)) return;  // no good probe yet: the next key use notes it
    S.leveled = *g;
    S.leveled.hardwareBacked = level > 0;
    if (level == 2)
        S.leveled.detail = "the Android Keystore (this app's keys are in StrongBox)";
    else if (level == 1)
        S.leveled.detail = "the Android Keystore (this app's keys are in the TEE, the device's secure hardware)";
    else
        S.leveled.detail =
            "the Android Keystore (this app's keys are in software: the device has no secure hardware for them)";
    S.good.store(&S.leveled, std::memory_order_release);
    S.levelKnown.store(true, std::memory_order_release);
}

// HMAC-SHA256(the Keystore key `alias`, data). The key is made first when `create` and it is not there (StrongBox when the
// device has it, else the TEE). Nothing when the key is not there and `create` is false.
Result<std::optional<SecretBytes>> hmac_of_alias(std::string_view alias, std::span<const std::uint8_t> data,
                                                 bool create, SecretStoreFailure& why) {
    JNIEnv* env = android_thread_env();
    if (!env) return no_vm(why);
    Jni jni(env);
    Local<jobject> ks = open_keystore(jni);
    if (!ks) return keystore_error(jni, "open", why);
    Local<jobject> key = get_key(jni, ks.get(), alias);
    if (!jni.failure.empty()) return keystore_error(jni, "read the key '" + std::string(alias) + "'", why);
    if (!key) {
        if (!create) return std::optional<SecretBytes>();
        const bool strongBox = has_strongbox(jni);
        jni.forget();
        bool refused = false;
        bool made = generate_key(jni, alias, strongBox, refused);
        if (!made && refused) {  // listed, but StrongBox refuses this key: the TEE then
            jni.forget();
            made = generate_key(jni, alias, false, refused);
        }
        if (!made) return keystore_error(jni, "make the key '" + std::string(alias) + "'", why);
        Local<jobject> fresh = get_key(jni, ks.get(), alias);
        if (!fresh) return keystore_error(jni, "read the key '" + std::string(alias) + "' it just made", why);
        note_security_level(jni, fresh.get());
        auto out = hmac_with(jni, fresh.get(), data);
        if (!out) return keystore_error(jni, "compute an HMAC with '" + std::string(alias) + "'", why);
        return std::optional<SecretBytes>(*out);
    }
    note_security_level(jni, key.get());
    auto out = hmac_with(jni, key.get(), data);
    if (!out) return keystore_error(jni, "compute an HMAC with '" + std::string(alias) + "'", why);
    return std::optional<SecretBytes>(*out);
}

std::filesystem::path counter_file(const Call& call, std::string_view name) {
    return call.folder / fs::path_from_utf8(std::string(name) + ".counter");
}

Error damaged_counter(const Call& call, std::string_view name, const std::string& what, SecretStoreFailure& why) {
    why = SecretStoreFailure::Damaged;
    return make_error("The secret store counter '" + std::string(name) + "' of '" + std::string(call.appId) + "' (" +
                          fs::path_to_utf8(counter_file(call, name)) + ") " + what,
                      "It was edited, copied from another counter, or its signing key was removed from the Keystore. "
                      "It is never replaced by itself: erase it with secret_store_erase to start over.");
}

}  // namespace

const SystemStatus& system_status() { return probed_status(); }

std::filesystem::path system_app_data_base() {
    JNIEnv* env = android_thread_env();
    jobject ctx = context();
    if (!env || !ctx) return {};
    Jni jni(env);
    Local<jclass> ctxCls(env, env->GetObjectClass(ctx));
    jmethodID getDir = env->GetMethodID(ctxCls.get(), "getNoBackupFilesDir", "()Ljava/io/File;");
    if (!jni.ok("getNoBackupFilesDir") || !getDir) return {};
    Local<jobject> dir(env, env->CallObjectMethod(ctx, getDir));
    if (!jni.ok("getNoBackupFilesDir") || !dir) return {};
    Local<jclass> fileCls(env, env->GetObjectClass(dir.get()));
    jmethodID getPath = env->GetMethodID(fileCls.get(), "getAbsolutePath", "()Ljava/lang/String;");
    if (!jni.ok("File.getAbsolutePath") || !getPath) return {};
    Local<jstring> path(env, static_cast<jstring>(env->CallObjectMethod(dir.get(), getPath)));
    if (!jni.ok("File.getAbsolutePath") || !path) return {};
    return fs::path_from_utf8(android_string(env, path.get()));
}

std::string system_new_record() { return kind_new_record(); }

std::optional<std::string> system_record_status(std::string_view recorded) { return kind_record_status(recorded); }

Result<std::optional<SecretBytes>> system_derive(const Call& call, std::string_view name,
                                                 std::span<const std::uint8_t> info, bool create,
                                                 SecretStoreFailure& why) {
    return hmac_of_alias(key_alias(call.appId, name), info, create, why);
}

Result<std::optional<std::string>> system_read(const Call& call, Item item, std::string_view name,
                                               SecretStoreFailure& why) {
    if (item == Item::Key) {
        JNIEnv* env = android_thread_env();
        if (!env) return no_vm(why);
        Jni jni(env);
        Local<jobject> ks = open_keystore(jni);
        if (!ks) return keystore_error(jni, "open", why);
        const bool there = contains_alias(jni, ks.get(), key_alias(call.appId, name));
        if (!jni.failure.empty()) return keystore_error(jni, "look for the key '" + std::string(name) + "'", why);
        return there ? std::optional<std::string>(std::string()) : std::optional<std::string>();
    }
    if (item != Item::Counter) return std::optional<std::string>();  // the marks are files (secret_store.cpp)
    auto text = read_small_file(counter_file(call, name), kCounterFileMax, why);
    if (!text) return text.error();
    if (!text->has_value()) return std::optional<std::string>();
    const auto record = parse_counter_record(**text);
    if (!record) return damaged_counter(call, name, "is not a counter record", why);
    const std::string message = counter_mac_message(call.appId, name, record->valueText);
    auto mac = hmac_of_alias(counter_mac_alias(call.appId), crypto::as_bytes(message), false, why);
    if (!mac) return mac.error();
    if (!mac->has_value()) return damaged_counter(call, name, "is signed with a key the Keystore no longer has", why);
    if (!crypto::constant_time_equal(crypto::ByteView(mac->value().data(), mac->value().size()),
                                     crypto::ByteView(record->mac.data(), record->mac.size())))
        return damaged_counter(call, name, "has a signature that does not match its value", why);
    return std::optional<std::string>(record->valueText + "\n");
}

Result<void> system_write(const Call& call, Item item, std::string_view name, std::string_view bytes,
                          SecretStoreFailure& why) {
    if (item != Item::Counter) {
        why = SecretStoreFailure::SystemError;
        return make_error(
            "The Android Keystore makes its keys itself and the marks are files; nothing writes them here",
            "This is a bug of the engine: please report it.");
    }
    std::string value(bytes);
    while (!value.empty() && (value.back() == '\n' || value.back() == '\r' || value.back() == ' ')) value.pop_back();
    const std::string message = counter_mac_message(call.appId, name, value);
    auto mac = hmac_of_alias(counter_mac_alias(call.appId), crypto::as_bytes(message), true, why);
    if (!mac) return mac.error();
    if (!mac->has_value()) {
        why = SecretStoreFailure::SystemError;
        return make_error("The Android Keystore did not make the counter signing key of '" + std::string(call.appId) +
                              "'",
                          "Try again; if it keeps failing, the Keystore refuses new keys.");
    }
    auto wrote = fs::write_private(fs::path_to_utf8(counter_file(call, name)), counter_record(value, mac->value()));
    if (!wrote) {
        why = SecretStoreFailure::Busy;
        return wrote.error();
    }
    return {};
}

Result<void> system_erase(const Call& call, Item item, std::string_view name, SecretStoreFailure& why) {
    if (item == Item::Key) {
        JNIEnv* env = android_thread_env();
        if (!env) return no_vm(why);
        Jni jni(env);
        Local<jobject> ks = open_keystore(jni);
        if (!ks) return keystore_error(jni, "open", why);
        delete_entry(jni, ks.get(), key_alias(call.appId, name));
        if (!jni.failure.empty()) return keystore_error(jni, "remove the key '" + std::string(name) + "'", why);
        return {};
    }
    if (item != Item::Counter) return {};
    const std::filesystem::path file = counter_file(call, name);
    std::error_code ec;
    fs::remove_file(fs::os_path(file), ec);
    if (ec && ec != std::errc::no_such_file_or_directory) {
        why = SecretStoreFailure::SystemError;
        return make_error("Cannot remove '" + fs::path_to_utf8(file) + "': " + ec_text(ec), "Try again.");
    }
    return {};
}

}  // namespace fa::secret_store_detail
