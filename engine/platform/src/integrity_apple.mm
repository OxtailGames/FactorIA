// game.integrity() on macOS and iOS. macOS: the Security framework checks the code signature of the running program (an ad hoc
// signature, the one an export gets, is valid; a Developer ID one too); resources are not validated, so a game pack of
// gigabytes is not read. iOS has no such API and runs only code the system verified (see running_code_signature).
#include <TargetConditionals.h>
#include <mach-o/dyld.h>

#import <Foundation/Foundation.h>
#if TARGET_OS_OSX
#import <Security/Security.h>
#endif

#include <string>

#include <mach/mach_time.h>

#include "fa/platform/integrity.h"

namespace fa {

std::filesystem::path running_executable_path() {
    uint32_t size = 0;
    _NSGetExecutablePath(nullptr, &size);
    std::string buffer(size, '\0');
    if (_NSGetExecutablePath(buffer.data(), &size) != 0) return {};
    buffer.resize(std::char_traits<char>::length(buffer.c_str()));
    std::error_code ec;
    std::filesystem::path real = std::filesystem::canonical(std::filesystem::path(buffer), ec);
    return ec ? std::filesystem::path(buffer) : real;
}

CodeSignatureResult running_code_signature() {
#if TARGET_OS_OSX
    SecCodeRef self = nullptr;
    SecStaticCodeRef code = nullptr;
    CodeSignatureResult out;
    out.detail = "the system could not open this program's code signature";
    if (SecCodeCopySelf(kSecCSDefaultFlags, &self) != errSecSuccess || !self) return out;
    if (SecCodeCopyStaticCode(self, kSecCSDefaultFlags, &code) != errSecSuccess || !code) {
        CFRelease(self);
        return out;
    }
    const OSStatus status = SecStaticCodeCheckValidity(code, kSecCSDoNotValidateResources, nullptr);
    if (status == errSecSuccess) {
        std::string how = "signed";  // the text of `detail`; `signer` is "ad hoc", the team id or "" (below)
        std::string signer;
        CFDictionaryRef info = nullptr;
        if (SecCodeCopySigningInformation(code, kSecCSSigningInformation, &info) == errSecSuccess && info) {
            CFTypeRef team = CFDictionaryGetValue(info, kSecCodeInfoTeamIdentifier);
            CFTypeRef flags = CFDictionaryGetValue(info, kSecCodeInfoFlags);
            uint32_t bits = 0;
            if (flags && CFGetTypeID(flags) == CFNumberGetTypeID()) CFNumberGetValue((CFNumberRef)flags, kCFNumberSInt32Type, &bits);
            if (team && CFGetTypeID(team) == CFStringGetTypeID()) {
                signer = [(__bridge NSString*)team UTF8String];
                how = "team " + signer;
            } else if (bits & kSecCodeSignatureAdhoc) {
                signer = "ad hoc";
                how = "ad hoc";
            } else {
                how = "signed, no team id";
            }
            CFRelease(info);
        }
        out = {CodeSignature::Valid, "the code signature of the executable is valid (" + how + "); the system checked it", signer};
    } else if (status == errSecCSUnsigned) {
        out = {CodeSignature::Unsigned, "the executable has no code signature"};
    } else {
        std::string text = "SecStaticCodeCheckValidity " + std::to_string(static_cast<int>(status));
        if (CFStringRef message = SecCopyErrorMessageString(status, nullptr)) {
            text += ": ";
            text += [(__bridge NSString*)message UTF8String];
            CFRelease(message);
        }
        out = {CodeSignature::Invalid, "the code signature of the executable does not verify (" + text + ")"};
    }
    CFRelease(code);
    CFRelease(self);
    return out;
#else
    // iOS has no public call that checks a signature, and none is needed: the system starts only code that carries a valid
    // signature and verifies its pages as they load. The game does not check it again; a jailbroken device can run another.
    return {CodeSignature::Valid, "iOS runs only code with a valid signature and verifies it as it loads (the game does not ask again)"};
#endif
}

std::optional<ExecutableIntegrity> platform_executable_answer() { return std::nullopt; }

std::optional<InstallerIntegrity> installer_integrity() { return std::nullopt; }

// mach_continuous_time keeps counting while the machine sleeps; std::chrono::steady_clock (CLOCK_UPTIME_RAW) does not. A sleep makes
// them disagree, which SpeedWatch drops as a long step; a hook of one of them is seen as a disagreement the rest of the time.
double platform_clock_seconds() {
    static const mach_timebase_info_data_t tb = [] {
        mach_timebase_info_data_t t{};
        mach_timebase_info(&t);
        return t;
    }();
    if (tb.denom == 0) return -1.0;
    return double(mach_continuous_time()) * double(tb.numer) / double(tb.denom) * 1e-9;
}

}  // namespace fa
