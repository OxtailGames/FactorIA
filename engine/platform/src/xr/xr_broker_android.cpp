// The broker query on the framework: ContentResolver.query, as the loader specification asks ("Android Active Runtime
// Broker"). Everything the cursor answers goes into a BrokerReply, which xr_broker.cpp checks.
#include <algorithm>

#include "android_jni.h"
#include "xr/xr_broker.h"
#include "xr/xr_discovery.h"

namespace fa::xr {

namespace {

#if defined(__aarch64__)
constexpr const char* kAbi = "arm64-v8a";
#elif defined(__arm__)
constexpr const char* kAbi = "armeabi-v7a";
#elif defined(__x86_64__)
constexpr const char* kAbi = "x86_64";
#else
constexpr const char* kAbi = "x86";
#endif

// A column's text. One longer than `limit` comes back as limit + 1 marks, so the check says it is too long without the
// engine copying it.
std::string column_text(JNIEnv* env, jobject cursor, jmethodID getString, jint column, std::size_t limit) {
    if (column < 0) return {};
    auto text = static_cast<jstring>(env->CallObjectMethod(cursor, getString, column));
    if (android_clear_exception(env) || !text) return {};
    std::string out;
    if (static_cast<std::size_t>(env->GetStringUTFLength(text)) > limit)
        out.assign(limit + 1, '?');
    else
        out = android_string(env, text);
    env->DeleteLocalRef(text);
    return out;
}

struct Cursor {
    JNIEnv* env = nullptr;
    jobject object = nullptr;
    jmethodID moveToNext = nullptr, getColumnIndex = nullptr, getString = nullptr, getInt = nullptr, close = nullptr;

    jint column(const char* name) const {
        jstring text = env->NewStringUTF(name);
        if (!text) {
            android_clear_exception(env);
            return -1;
        }
        const jint index = env->CallIntMethod(object, getColumnIndex, text);
        env->DeleteLocalRef(text);
        return android_clear_exception(env) ? -1 : index;
    }
    bool next() const {
        const jboolean more = env->CallBooleanMethod(object, moveToNext);
        return !android_clear_exception(env) && more;
    }
    ~Cursor() {
        if (!object) return;
        if (close) env->CallVoidMethod(object, close);
        android_clear_exception(env);
        env->DeleteLocalRef(object);
    }
};

// ContentResolver.query of a whole table. False with `problem` when the query threw; true with no cursor when there is
// no such provider.
bool query(JNIEnv* env, const std::string& address, Cursor& cursor, std::string& problem) {
    const ANativeActivity* activity = android_activity();
    jclass activityClass = env->GetObjectClass(activity->clazz);
    jmethodID getResolver =
        env->GetMethodID(activityClass, "getContentResolver", "()Landroid/content/ContentResolver;");
    env->DeleteLocalRef(activityClass);
    jclass uriClass = env->FindClass("android/net/Uri");
    jmethodID parse = uriClass ? env->GetStaticMethodID(uriClass, "parse", "(Ljava/lang/String;)Landroid/net/Uri;")
                               : nullptr;
    jclass resolverClass = env->FindClass("android/content/ContentResolver");
    jmethodID ask = resolverClass ? env->GetMethodID(resolverClass, "query",
                                                     "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;"
                                                     "[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;")
                                  : nullptr;
    jclass cursorClass = env->FindClass("android/database/Cursor");
    if (android_clear_exception(env) || !getResolver || !parse || !ask || !cursorClass) {
        problem = "the framework classes of a content query were not found";
        return false;
    }
    cursor.env = env;
    cursor.moveToNext = env->GetMethodID(cursorClass, "moveToNext", "()Z");
    cursor.getColumnIndex = env->GetMethodID(cursorClass, "getColumnIndex", "(Ljava/lang/String;)I");
    cursor.getString = env->GetMethodID(cursorClass, "getString", "(I)Ljava/lang/String;");
    cursor.getInt = env->GetMethodID(cursorClass, "getInt", "(I)I");
    cursor.close = env->GetMethodID(cursorClass, "close", "()V");

    jobject resolver = env->CallObjectMethod(activity->clazz, getResolver);
    jstring text = env->NewStringUTF(address.c_str());
    jobject uri = text ? env->CallStaticObjectMethod(uriClass, parse, text) : nullptr;
    jobject rows = nullptr;
    if (!env->ExceptionCheck() && resolver && uri)
        rows = env->CallObjectMethod(resolver, ask, uri, static_cast<jobjectArray>(nullptr),
                                     static_cast<jstring>(nullptr), static_cast<jobjectArray>(nullptr),
                                     static_cast<jstring>(nullptr));
    bool answered = true;
    if (env->ExceptionCheck()) {
        const JavaError thrown = android_take_exception(env);
        problem = thrown.cls + ": " + thrown.message;
        answered = false;
        rows = nullptr;
    }
    cursor.object = rows;
    for (jobject local : {resolver, static_cast<jobject>(text), uri, static_cast<jobject>(uriClass),
                          static_cast<jobject>(resolverClass), static_cast<jobject>(cursorClass)})
        if (local) env->DeleteLocalRef(local);
    return answered;
}

void read_functions(JNIEnv* env, const std::string& authority, BrokerRow& row) {
    Cursor cursor;
    std::string problem;
    // A table that cannot be read leaves the functions their own names.
    if (!query(env, broker_uri(authority, kAbi, row.packageName), cursor, problem) || !cursor.object) return;
    const jint name = cursor.column("function_name");
    const jint symbol = cursor.column("symbol_name");
    while (row.functions.size() < kMaxBrokerFunctions && cursor.next())
        row.functions.push_back({column_text(env, cursor.object, cursor.getString, name, kMaxBrokerNameBytes),
                                 column_text(env, cursor.object, cursor.getString, symbol, kMaxBrokerNameBytes)});
}

BrokerReply ask_broker(JNIEnv* env, const char* authority) {
    BrokerReply reply;
    reply.uri = broker_uri(authority, kAbi);
    Cursor cursor;
    if (!query(env, reply.uri, cursor, reply.problem) || !cursor.object) return reply;
    const jint package = cursor.column("package_name");
    const jint dir = cursor.column("native_lib_dir");
    const jint so = cursor.column("so_filename");
    const jint hasFunctions = cursor.column("has_functions");
    if (package < 0 || dir < 0 || so < 0) {
        reply.problem = "its answer lacks the columns package_name, native_lib_dir or so_filename";
        return reply;
    }
    while (reply.rows.size() < kMaxBrokerRows && cursor.next()) {
        BrokerRow row;
        row.packageName = column_text(env, cursor.object, cursor.getString, package, kMaxBrokerNameBytes);
        row.nativeLibDir = column_text(env, cursor.object, cursor.getString, dir, kMaxManifestPathBytes);
        row.soFilename = column_text(env, cursor.object, cursor.getString, so, kMaxBrokerNameBytes);
        jint functions = 0;
        if (hasFunctions >= 0) {
            functions = env->CallIntMethod(cursor.object, cursor.getInt, hasFunctions);
            if (android_clear_exception(env)) functions = 0;
        }
        if (functions != 0 && broker_package_name(row.packageName)) read_functions(env, authority, row);
        reply.rows.push_back(std::move(row));
    }
    return reply;
}

}  // namespace

std::vector<BrokerReply> query_brokers() {
    std::vector<BrokerReply> replies;
    JNIEnv* env = android_thread_env();
    if (!env) return replies;
    for (const char* authority : kBrokerAuthorities) replies.push_back(ask_broker(env, authority));
    return replies;
}

}  // namespace fa::xr
