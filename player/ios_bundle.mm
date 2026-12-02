// iOS helpers for the player: locate the game folder inside the app bundle and the Documents directory.
// UNTESTED locally (needs Xcode); built by the CI "ios" job.
#import <Foundation/Foundation.h>
#import <MetalKit/MetalKit.h>
#import <UIKit/UIKit.h>

#include <string>

std::string fa_player_ios_game_dir() {
    @autoreleasepool {
        NSString* res = [[NSBundle mainBundle] resourcePath];
        return std::string([res UTF8String]) + "/game";
    }
}

std::string fa_player_ios_documents_dir() {
    @autoreleasepool {
        NSArray* dirs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
        NSString* d = dirs.count > 0 ? dirs[0] : NSTemporaryDirectory();
        return std::string([d UTF8String]);
    }
}

// Turns the app's window scene to "portrait" or "landscape" (the check run of `player.run_ios_sim`: `simctl` has no rotate
// command). The scene exists a moment after the start, so the request waits for it; the Info.plist must allow the
// orientation (export.ios / display.orientation), else iOS refuses and the error is logged.
void fa_player_ios_request_orientation(const std::string& orientation) {
    @autoreleasepool {
        const bool landscape = orientation == "landscape";
        if (!landscape && orientation != "portrait") {
            NSLog(@"player: FA_ORIENTATION '%s' is not 'portrait' or 'landscape'; ignored", orientation.c_str());
            return;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            for (UIScene* scene in UIApplication.sharedApplication.connectedScenes) {
                if (![scene isKindOfClass:[UIWindowScene class]]) continue;
                UIWindowScene* windowScene = (UIWindowScene*)scene;
                if (@available(iOS 16.0, *)) {
                    UIInterfaceOrientationMask mask = landscape ? UIInterfaceOrientationMaskLandscape : UIInterfaceOrientationMaskPortrait;
                    UIWindowSceneGeometryPreferencesIOS* prefs = [[UIWindowSceneGeometryPreferencesIOS alloc] initWithInterfaceOrientations:mask];
                    [windowScene requestGeometryUpdateWithPreferences:prefs errorHandler:^(NSError* error) {
                        NSLog(@"player: cannot turn the screen to %@: %@", landscape ? @"landscape" : @"portrait", error.localizedDescription);
                    }];
                    NSLog(@"player: screen orientation requested: %@", landscape ? @"landscape" : @"portrait");
                } else {
                    NSLog(@"player: turning the screen needs iOS 16 or newer");
                }
                break;
            }
        });
    }
}

bool fa_player_ios_on_main_thread() { return [NSThread isMainThread]; }

// The view controller an alert can be shown from: the topmost one of the key window of a window scene (nil until the
// window is up).
static UIViewController* fa_player_ios_top_view_controller() {
    UIWindow* window = nil;
    for (UIScene* scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow* candidate in ((UIWindowScene*)scene).windows) {
            if (candidate.isKeyWindow) {
                window = candidate;
                break;
            }
        }
        if (!window) window = ((UIWindowScene*)scene).windows.firstObject;
        if (window) break;
    }
    UIViewController* controller = window.rootViewController;
    while (controller.presentedViewController) controller = controller.presentedViewController;
    return controller;
}

// The alert needs the window: right after the start there may be none yet, so this tries again for a few seconds.
static void fa_player_ios_present_alert(NSString* text, int attemptsLeft) {
    UIViewController* top = fa_player_ios_top_view_controller();
    if (!top) {
        if (attemptsLeft > 0)
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                               fa_player_ios_present_alert(text, attemptsLeft - 1);
                           });
        return;  // no window: the timer of fa_player_ios_show_fatal_dialog ends the process
    }
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:text
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK"
                                              style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction*) {
                                                _Exit(1);
                                            }]];
    [top presentViewController:alert animated:YES completion:nil];
}

// Shows `message` in an alert with one OK button and ends the process when the player presses it or after `seconds`.
// The alert and the timer belong to the main thread, so this may be called from any thread and returns at once.
bool fa_player_ios_show_fatal_dialog(const std::string& message, int seconds) {
    NSString* text = [NSString stringWithUTF8String:message.c_str()];
    if (!text) return false;
    dispatch_async(dispatch_get_main_queue(), ^{
        fa_player_ios_present_alert(text, 25);
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        _Exit(1);
    });
    return true;
}

// Runs the main run loop for `seconds` (the caller is on the main thread), so that a queued alert shows and its OK
// button works. The player's frame and event callbacks keep coming in this loop: main.cpp's g_iosFatal makes them do
// nothing.
void fa_player_ios_run_main_loop(int seconds) {
    if (![NSThread isMainThread]) return;
    NSDate* end = [NSDate dateWithTimeIntervalSinceNow:seconds];
    while ([end timeIntervalSinceNow] > 0)
        [[NSRunLoop currentRunLoop] runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
}

// The main thread's variant: the failure was found while the main thread was running the game (a block read on it), so
// nothing else can show the alert. It presents the alert at once, stops the game's drawing (the frame callback would
// run the game in the middle of the call that found the damage) and runs the main run loop for up to `seconds`, so that
// the OK button works. The OK button ends the process; false when there is no window to show the alert in (the caller
// ends the process).
bool fa_player_ios_show_fatal_dialog_here(const std::string& message, int seconds) {
    NSString* text = [NSString stringWithUTF8String:message.c_str()];
    if (!text || ![NSThread isMainThread]) return false;
    UIViewController* top = fa_player_ios_top_view_controller();
    if (!top) return false;
    UIView* gameView = top.view.window.rootViewController.view;
    if ([gameView isKindOfClass:[MTKView class]]) ((MTKView*)gameView).paused = YES;
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:text
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK"
                                              style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction*) {
                                                _Exit(1);
                                            }]];
    [top presentViewController:alert animated:YES completion:nil];
    fa_player_ios_run_main_loop(seconds);
    return true;
}
