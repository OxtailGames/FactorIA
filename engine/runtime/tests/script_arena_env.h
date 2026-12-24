// Asks for the script heap that can be copied while it lives: an AddressSanitizer build leaves it off by default, and a test that
// captures the engine needs it. Declare it before the Engine.
#pragma once
#include <cstdlib>
#include <string>

struct ScriptArenaOn {
    std::string before;
    ScriptArenaOn() {
        if (const char* v = std::getenv("FA_SCRIPT_ARENA")) before = v;
        set("1");
    }
    ~ScriptArenaOn() { set(before.c_str()); }
    ScriptArenaOn(const ScriptArenaOn&) = delete;
    ScriptArenaOn& operator=(const ScriptArenaOn&) = delete;
    static void set(const char* value) {
#if defined(_WIN32)
        _putenv_s("FA_SCRIPT_ARENA", value);  // an empty value removes the variable
#else
        if (*value)
            setenv("FA_SCRIPT_ARENA", value, 1);
        else
            unsetenv("FA_SCRIPT_ARENA");
#endif
    }
};
