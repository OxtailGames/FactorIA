// The Wi-Fi multicast lock, through the activity's JavaVM.
#if defined(__ANDROID__)

#include "../android_jni.h"
#include "fa/core/log.h"
#include "multicast_lock.h"

namespace fa::net::lan {

std::shared_ptr<void> multicast_lock() {
    JNIEnv* env = android_thread_env();
    const ANativeActivity* activity = android_activity();
    if (!env || !activity || env->PushLocalFrame(16) != 0) {
        if (env) env->ExceptionClear();
        return nullptr;
    }
    jobject held = nullptr;
    // Each step is skipped once one before it failed: a JNI call with a pending exception is undefined.
    const auto failed = [env] { return android_clear_exception(env); };
    jclass contextClass = env->GetObjectClass(activity->clazz);
    jmethodID application =
        env->GetMethodID(contextClass, "getApplicationContext", "()Landroid/content/Context;");
    jobject context = failed() || !application ? nullptr : env->CallObjectMethod(activity->clazz, application);
    jmethodID service = failed() || !context ? nullptr
                                             : env->GetMethodID(env->GetObjectClass(context), "getSystemService",
                                                                "(Ljava/lang/String;)Ljava/lang/Object;");
    jobject wifi = failed() || !service ? nullptr : env->CallObjectMethod(context, service, env->NewStringUTF("wifi"));
    jmethodID create = failed() || !wifi
                           ? nullptr
                           : env->GetMethodID(env->GetObjectClass(wifi), "createMulticastLock",
                                              "(Ljava/lang/String;)Landroid/net/wifi/WifiManager$MulticastLock;");
    jobject lock = failed() || !create ? nullptr
                                       : env->CallObjectMethod(wifi, create, env->NewStringUTF("factoria-lan"));
    jmethodID acquire =
        failed() || !lock ? nullptr : env->GetMethodID(env->GetObjectClass(lock), "acquire", "()V");
    if (acquire && !failed()) {
        env->CallVoidMethod(lock, acquire);
        if (!failed()) held = env->NewGlobalRef(lock);
    }
    env->PopLocalFrame(nullptr);
    if (!held) {
        FA_WARN("lan", "no Wi-Fi multicast lock: other devices may not be found (network.lan in factoria.json)");
        return nullptr;
    }
    return std::shared_ptr<void>(static_cast<void*>(held), [](void* object) {
        JNIEnv* at = android_thread_env();
        if (!at) return;
        auto lockObject = static_cast<jobject>(object);
        jclass lockClass = at->GetObjectClass(lockObject);
        jmethodID release = at->GetMethodID(lockClass, "release", "()V");
        if (!android_clear_exception(at) && release) {
            at->CallVoidMethod(lockObject, release);
            android_clear_exception(at);
        }
        at->DeleteLocalRef(lockClass);
        at->DeleteGlobalRef(lockObject);
    });
}

}  // namespace fa::net::lan

#endif
