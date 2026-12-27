// The player's permissions of a headset: hand joints and eye gaze are "dangerous" permissions there, declared in the
// manifest and asked for while the app runs. Only a name that the manifest of this app declares, that the system knows
// and that is not granted yet is asked for, so a phone and a headset without them show nothing.
#include <algorithm>
#include <array>
#include <chrono>
#include <string>
#include <vector>

#include "../android_jni.h"
#include "fa/core/log.h"
#include "xr_input.h"

namespace fa::xr {

namespace {

// The permissions of the app's manifest; none when the system does not answer.
std::vector<std::string> declared_permissions(JNIEnv* env, jobject activity) {
    std::vector<std::string> out;
    jclass activityClass = env->GetObjectClass(activity);
    jmethodID getManager =
        env->GetMethodID(activityClass, "getPackageManager", "()Landroid/content/pm/PackageManager;");
    jmethodID getName = env->GetMethodID(activityClass, "getPackageName", "()Ljava/lang/String;");
    if (android_clear_exception(env) || !getManager || !getName) return out;
    jobject manager = env->CallObjectMethod(activity, getManager);
    jobject name = env->CallObjectMethod(activity, getName);
    if (android_clear_exception(env) || !manager || !name) return out;
    jclass managerClass = env->GetObjectClass(manager);
    jmethodID getInfo =
        env->GetMethodID(managerClass, "getPackageInfo", "(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;");
    if (android_clear_exception(env) || !getInfo) return out;
    constexpr jint kGetPermissions = 0x1000;  // PackageManager.GET_PERMISSIONS
    jobject info = env->CallObjectMethod(manager, getInfo, name, kGetPermissions);
    if (android_clear_exception(env) || !info) return out;
    jclass infoClass = env->GetObjectClass(info);
    jfieldID field = env->GetFieldID(infoClass, "requestedPermissions", "[Ljava/lang/String;");
    if (android_clear_exception(env) || !field) return out;
    auto array = static_cast<jobjectArray>(env->GetObjectField(info, field));
    if (!array) return out;
    const jsize count = env->GetArrayLength(array);
    for (jsize i = 0; i < count; ++i) {
        auto item = static_cast<jstring>(env->GetObjectArrayElement(array, i));
        out.push_back(android_string(env, item));
        env->DeleteLocalRef(item);
    }
    return out;
}

}  // namespace

namespace {

struct Asked {
    std::vector<const char*> missing;  // of what was wanted: declared by the app, known by the system, not granted
    bool rationale = false;            // the system would explain one of them: the player has refused it once
    bool read = false;                 // the system answered
};

// Of `wanted`, what this app declares, the system knows and is not granted; asked for when `ask`.
Asked missing_permissions(const std::vector<const char*>& wanted, bool ask) {
    Asked out;
    const ANativeActivity* native = android_activity();
    JNIEnv* env = android_thread_env();
    if (wanted.empty() || !native || !env) return out;
    if (env->PushLocalFrame(64) != 0) {
        android_clear_exception(env);
        return out;
    }
    jobject activity = native->clazz;
    const std::vector<std::string> declared = declared_permissions(env, activity);
    jclass activityClass = env->GetObjectClass(activity);
    jmethodID check = env->GetMethodID(activityClass, "checkSelfPermission", "(Ljava/lang/String;)I");
    jmethodID rationale =
        env->GetMethodID(activityClass, "shouldShowRequestPermissionRationale", "(Ljava/lang/String;)Z");
    jmethodID request = env->GetMethodID(activityClass, "requestPermissions", "([Ljava/lang/String;I)V");
    jmethodID getManager =
        env->GetMethodID(activityClass, "getPackageManager", "()Landroid/content/pm/PackageManager;");
    jobject manager = getManager ? env->CallObjectMethod(activity, getManager) : nullptr;
    jclass managerClass = manager ? env->GetObjectClass(manager) : nullptr;
    jmethodID permissionInfo = managerClass
                                   ? env->GetMethodID(managerClass, "getPermissionInfo",
                                                      "(Ljava/lang/String;I)Landroid/content/pm/PermissionInfo;")
                                   : nullptr;
    if (!android_clear_exception(env) && check && rationale && request && permissionInfo) {
        out.read = true;
        for (const char* name : wanted) {
            if (std::find(declared.begin(), declared.end(), name) == declared.end()) continue;
            jstring text = env->NewStringUTF(name);
            env->CallObjectMethod(manager, permissionInfo, text, 0);  // throws for a name the system does not know
            if (android_clear_exception(env)) continue;
            const jint granted = env->CallIntMethod(activity, check, text);
            if (android_clear_exception(env) || granted == 0) continue;  // 0: PERMISSION_GRANTED
            out.missing.push_back(name);
            const jboolean explain = env->CallBooleanMethod(activity, rationale, text);
            out.rationale = (!android_clear_exception(env) && explain) || out.rationale;
        }
    }
    if (ask && !out.missing.empty()) {
        jclass stringClass = env->FindClass("java/lang/String");
        jobjectArray array =
            stringClass ? env->NewObjectArray(static_cast<jsize>(out.missing.size()), stringClass, nullptr) : nullptr;
        if (array) {
            for (std::size_t i = 0; i < out.missing.size(); ++i)
                env->SetObjectArrayElement(array, static_cast<jsize>(i), env->NewStringUTF(out.missing[i]));
            env->CallVoidMethod(activity, request, array, 0x5852);  // the answer is read by asking again
            FA_INFO("xr", "asked the player for {} permission(s) of the headset", out.missing.size());
        }
        android_clear_exception(env);
    }
    env->PopLocalFrame(nullptr);
    return out;
}

}  // namespace

void ask_headset_permissions(bool hands, bool eyes) {
    std::vector<const char*> wanted;
    if (hands)
        wanted.insert(wanted.end(), {"org.khronos.openxr.permission.ACCESS_DETAILED_HAND_DATA",
                                     "com.oculus.permission.HAND_TRACKING", "android.permission.HAND_TRACKING"});
    if (eyes)
        wanted.insert(wanted.end(), {"com.oculus.permission.EYE_TRACKING", "android.permission.EYE_TRACKING_FINE"});
    missing_permissions(wanted, true);
}

Access headset_access(Need need) {
    using Clock = std::chrono::steady_clock;
    struct Wait {
        Access access = Access::NotAsked;
        Clock::time_point since, read;
        bool rationale = false, again = false;
    };
    static std::array<Wait, kNeedCount> waits;  // the session's thread only
    Wait& w = waits[static_cast<std::size_t>(need)];
    const Clock::time_point now = Clock::now();
    if (w.access == Access::Granted || (w.access != Access::NotAsked && now - w.read < std::chrono::seconds(1)))
        return w.access;
    // Quest's anchor permission is granted at install; its scene one and Android XR's are the player's to give.
    const std::vector<const char*> wanted =
        need == Need::Room ? std::vector<const char*>{"com.oculus.permission.USE_SCENE",
                                                      "android.permission.SCENE_UNDERSTANDING_COARSE"}
                           : std::vector<const char*>{"com.oculus.permission.USE_ANCHOR_API",
                                                      "android.permission.SCENE_UNDERSTANDING_COARSE"};
    const bool first = w.access == Access::NotAsked;
    // Android drops a request made while another one's dialog is up: it is made once more.
    const bool again = !first && !w.again && w.access == Access::Asking && now - w.since > std::chrono::seconds(5);
    const Asked asked = missing_permissions(wanted, first || again);
    w.read = now;
    if (first) {
        w.since = now;
        w.rationale = asked.rationale;
    }
    w.again = w.again || again;
    if (asked.read && asked.missing.empty())
        w.access = Access::Granted;
    else if (first)
        w.access = Access::Asking;
    else if (w.access == Access::Asking && (asked.rationale != w.rationale || now - w.since > std::chrono::minutes(1)))
        w.access = Access::Refused;
    return w.access;
}

}  // namespace fa::xr
