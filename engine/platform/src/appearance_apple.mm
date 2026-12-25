// macOS: the application's effective appearance, which follows System Settings > Appearance. iOS says nothing here.
#import <Foundation/Foundation.h>
#include <TargetConditionals.h>
#if !TARGET_OS_IPHONE
#import <AppKit/AppKit.h>
#endif

#include "fa/platform/appearance.h"

namespace fa {

std::optional<bool> app_system_dark_mode() {
#if TARGET_OS_IPHONE
    return std::nullopt;
#else
    @autoreleasepool {
        if (@available(macOS 10.14, *)) {
            NSApplication* app = NSApp;
            if (app == nil) return std::nullopt;  // no window yet (a headless run)
            NSAppearanceName name = [app.effectiveAppearance
                bestMatchFromAppearancesWithNames:@[ NSAppearanceNameAqua, NSAppearanceNameDarkAqua ]];
            return [name isEqualToString:NSAppearanceNameDarkAqua];
        }
        return std::nullopt;
    }
#endif
}

}  // namespace fa
