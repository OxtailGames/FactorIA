// Tool windows of macOS (tool_window.h, docs/design/TOOLUI_WINDOWS.md): an NSWindow of our own beside sokol_app's, its view
// hosting a CAMetalLayer on the renderer's one device. sokol_app is not edited: it runs [NSApp run], so AppKit delivers
// each window's events to that window's own views.
//
// Vsync: the layers do not wait for the display (displaySyncEnabled = NO); the app's window paces the loop alone.
#include <TargetConditionals.h>

#include "fa/platform/tool_window.h"

#if TARGET_OS_OSX

#include <algorithm>
#include <cmath>
#include <cstring>

#include "app_keys.h"
#include "ime_text.h"
#include "sokol_app.h"
#include "sokol_gfx.h"
#include "sokol_window.h"

#import <Cocoa/Cocoa.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>

@class FaToolView;
@class FaToolDelegate;

namespace fa {
namespace {

class CocoaToolWindow;
// The windows alive, shared by the system and by each window so that either may go first.
using Registry = std::shared_ptr<std::vector<CocoaToolWindow*>>;

std::uint8_t modifiers_of(NSEventModifierFlags flags) {
    std::uint8_t out = 0;
    if (flags & NSEventModifierFlagShift) out |= modifier::Shift;
    if (flags & NSEventModifierFlagControl) out |= modifier::Ctrl;
    if (flags & NSEventModifierFlagOption) out |= modifier::Alt;
    if (flags & NSEventModifierFlagCommand) out |= modifier::Super;
    return out;
}

// What a key or the input method typed, without control characters and AppKit's codes for function keys.
std::string typed_text(NSString* text) {
    NSMutableString* kept = [NSMutableString stringWithCapacity:text.length];
    for (NSUInteger i = 0; i < text.length; ++i) {
        const unichar c = [text characterAtIndex:i];
        if (c < 32 || c == 127 || (c >= 0xF700 && c <= 0xF8FF)) continue;
        [kept appendFormat:@"%C", c];
    }
    const char* utf8 = kept.UTF8String;
    return utf8 ? std::string(utf8) : std::string();
}

NSString* ns_text(std::string_view utf8) {
    NSString* s = [[NSString alloc] initWithBytes:utf8.data() length:utf8.size() encoding:NSUTF8StringEncoding];
    return s ? s : @"";
}

// The desktop's origin here is the top left corner of the primary screen, AppKit's its bottom left one, y up.
CGFloat primary_height() {
    NSScreen* primary = NSScreen.screens.firstObject;
    return primary ? primary.frame.size.height : 0.0;
}

DesktopRect from_cocoa(NSRect r) {
    DesktopRect out;
    out.x = static_cast<int>(std::lround(r.origin.x));
    out.y = static_cast<int>(std::lround(primary_height() - r.origin.y - r.size.height));
    out.width = static_cast<int>(std::lround(r.size.width));
    out.height = static_cast<int>(std::lround(r.size.height));
    return out;
}

NSRect to_cocoa(const DesktopRect& r) {
    return NSMakeRect(r.x, primary_height() - r.y - r.height, r.width, r.height);
}

float scale_of(NSWindow* window) {
    return sapp_high_dpi() ? static_cast<float>(window.backingScaleFactor) : 1.0f;
}

bool is_covered(NSWindow* window) {
    return window.miniaturized || !window.visible || !(window.occlusionState & NSWindowOcclusionStateVisible);
}

ToolWindowState state_of(NSWindow* window) {
    ToolWindowState out;
    out.rect = from_cocoa([window contentRectForFrameRect:window.frame]);
    out.scale = scale_of(window);
    const NSSize size = window.contentView.bounds.size;
    out.framebufferWidth = static_cast<int>(std::lround(size.width * out.scale));
    out.framebufferHeight = static_cast<int>(std::lround(size.height * out.scale));
    out.focused = window.keyWindow;
    out.minimized = window.miniaturized;
    out.covered = is_covered(window);
    return out;
}

NSCursor* cursor_of(AppCursor cursor) {
    switch (cursor) {
        case AppCursor::Default:
        case AppCursor::Arrow: return NSCursor.arrowCursor;
        case AppCursor::Text: return NSCursor.IBeamCursor;
        case AppCursor::Crosshair: return NSCursor.crosshairCursor;
        case AppCursor::Pointer: return NSCursor.pointingHandCursor;
        case AppCursor::ColumnResize:
        case AppCursor::ResizeNWSE:
        case AppCursor::ResizeNESW: return NSCursor.resizeLeftRightCursor;
        case AppCursor::RowResize: return NSCursor.resizeUpDownCursor;
        case AppCursor::Move:
        case AppCursor::Grab: return NSCursor.openHandCursor;
        case AppCursor::Grabbing: return NSCursor.closedHandCursor;
        case AppCursor::NotAllowed: return NSCursor.operationNotAllowedCursor;
        case AppCursor::Hidden: break;
    }
    static NSCursor* nothing = [[NSCursor alloc] initWithImage:[[NSImage alloc] initWithSize:NSMakeSize(16, 16)]
                                                       hotSpot:NSZeroPoint];
    return nothing;
}

}  // namespace
}  // namespace fa

// ---- The view: pointer, keys and the input method ---------------------------------------------------------------------------
@interface FaToolView : NSView <NSTextInputClient> {
@public
    std::vector<fa::ToolEvent>* events;  // of the window that owns the view; null once that is gone
    NSCursor* cursor;
    BOOL textWanted;
    unsigned held;  // the buttons that went down here and have not come up
    BOOL hasMarked;
    NSUInteger markedLength;  // UTF-16 units of the unfinished text
    NSRange markedSelection;
    std::string markedText;
    NSRect caret;  // view points
    // While keyDown: runs interpretKeyEvents:
    BOOL inKeyDown;
    BOOL consumed;
    BOOL command;
    NSString* plain;
}
- (void)push:(fa::ToolEvent)event;
- (void)dropComposition;
@end

@implementation FaToolView

- (void)push:(fa::ToolEvent)event {
    if (!events) return;
    // A move or a change says nothing a later one of its kind does not.
    const bool replaces = event.type == fa::ToolEvent::Type::PointerMove || event.type == fa::ToolEvent::Type::Changed;
    if (replaces && !events->empty() && events->back().type == event.type)
        events->back() = std::move(event);
    else
        events->push_back(std::move(event));
    fa::app_note_event("toolwindow");
}

- (BOOL)isFlipped {
    return YES;
}
- (BOOL)acceptsFirstResponder {
    return YES;
}
- (BOOL)acceptsFirstMouse:(NSEvent*)event {
    return YES;
}

- (void)updateTrackingAreas {
    for (NSTrackingArea* area in [self.trackingAreas copy]) [self removeTrackingArea:area];
    const NSTrackingAreaOptions options = NSTrackingMouseEnteredAndExited | NSTrackingMouseMoved | NSTrackingActiveAlways |
                                          NSTrackingInVisibleRect | NSTrackingCursorUpdate;
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:NSZeroRect options:options owner:self userInfo:nil]];
    [super updateTrackingAreas];
}

- (void)cursorUpdate:(NSEvent*)event {
    [cursor set];
}

- (fa::ToolEvent)pointerEvent:(NSEvent*)event type:(fa::ToolEvent::Type)type {
    fa::ToolEvent out;
    out.type = type;
    const NSPoint p = [self convertPoint:event.locationInWindow fromView:nil];
    const float scale = self.window ? fa::scale_of(self.window) : 1.0f;
    out.x = static_cast<float>(p.x) * scale;
    out.y = static_cast<float>(p.y) * scale;
    out.modifiers = fa::modifiers_of(event.modifierFlags);
    return out;
}

- (void)button:(int)button event:(NSEvent*)event down:(BOOL)down {
    fa::ToolEvent out = [self pointerEvent:event
                                      type:down ? fa::ToolEvent::Type::PointerDown : fa::ToolEvent::Type::PointerUp];
    out.button = button;
    held = down ? held | (1u << button) : held & ~(1u << button);
    [self push:std::move(out)];
}

// The system can keep a release for itself (something of its own that came up over the drag). What says so is a move, an
// entry or an exit with no button down while one is thought held: AppKit sends drags, not moves, while one is.
- (void)lostButtons {
    if (held == 0 || NSEvent.pressedMouseButtons != 0) return;
    held = 0;
    fa::ToolEvent out;
    out.type = fa::ToolEvent::Type::PointerCancel;
    [self push:std::move(out)];
}

- (void)moved:(NSEvent*)event {
    [self push:[self pointerEvent:event type:fa::ToolEvent::Type::PointerMove]];
}

- (void)mouseDown:(NSEvent*)event {
    [self button:0 event:event down:YES];
}
- (void)mouseUp:(NSEvent*)event {
    [self button:0 event:event down:NO];
}
- (void)rightMouseDown:(NSEvent*)event {
    [self button:1 event:event down:YES];
}
- (void)rightMouseUp:(NSEvent*)event {
    [self button:1 event:event down:NO];
}
- (void)otherMouseDown:(NSEvent*)event {
    if (event.buttonNumber == 2) [self button:2 event:event down:YES];
}
- (void)otherMouseUp:(NSEvent*)event {
    if (event.buttonNumber == 2) [self button:2 event:event down:NO];
}
- (void)mouseMoved:(NSEvent*)event {
    [self lostButtons];
    [self moved:event];
}
- (void)mouseDragged:(NSEvent*)event {
    [self moved:event];
}
- (void)rightMouseDragged:(NSEvent*)event {
    [self moved:event];
}
- (void)otherMouseDragged:(NSEvent*)event {
    [self moved:event];
}
- (void)mouseEntered:(NSEvent*)event {
    [cursor set];
    [self lostButtons];
    [self moved:event];
}
- (void)mouseExited:(NSEvent*)event {
    if (NSEvent.pressedMouseButtons != 0) return;  // a held button still reports its moves here
    [self lostButtons];
    [self push:[self pointerEvent:event type:fa::ToolEvent::Type::PointerLeave]];
}

- (void)scrollWheel:(NSEvent*)event {
    fa::ToolEvent out = [self pointerEvent:event type:fa::ToolEvent::Type::Wheel];
    // AppKit's deltas are how the content moves; ToolEvent's are how the view goes over it (positive dy is down).
    out.dx = -static_cast<float>(event.scrollingDeltaX);
    out.dy = -static_cast<float>(event.scrollingDeltaY);
    out.precise = event.hasPreciseScrollingDeltas;
    if (out.dx != 0.0f || out.dy != 0.0f) [self push:std::move(out)];
}

- (void)pushKey:(NSEvent*)event down:(BOOL)down {
    const int code = fa_sapp_native_key(event.keyCode);
    fa::ToolEvent out;
    out.type = down ? fa::ToolEvent::Type::KeyDown : fa::ToolEvent::Type::KeyUp;
    out.key = fa::key_from_sapp(code);
    out.menuKey = code == SAPP_KEYCODE_MENU;
    out.repeat = event.type == NSEventTypeKeyDown && event.isARepeat;
    out.modifiers = fa::modifiers_of(event.modifierFlags);
    if (out.key != fa::Key::Unknown || out.menuKey) [self push:std::move(out)];
}

- (void)pushText:(std::string)text type:(fa::ToolEvent::Type)type {
    if (text.empty() && type == fa::ToolEvent::Type::Text) return;
    fa::ToolEvent out;
    out.type = type;
    out.text = std::move(text);
    [self push:std::move(out)];
}

- (void)keyDown:(NSEvent*)event {
    const NSEventModifierFlags chord = event.modifierFlags & (NSEventModifierFlagCommand | NSEventModifierFlagControl);
    if (!textWanted || (!hasMarked && chord != 0)) {
        [self pushKey:event down:YES];
        if (chord == 0) [self pushText:fa::typed_text(event.characters) type:fa::ToolEvent::Type::Text];
        return;
    }
    fa::ime_text::KeyOutcome o;
    o.wasComposing = hasMarked;
    inKeyDown = YES;
    consumed = NO;
    command = NO;
    plain = nil;
    [self interpretKeyEvents:@[ event ]];
    inKeyDown = NO;
    NSString* text = plain;
    plain = nil;
    o.composing = hasMarked;
    o.consumed = consumed;
    o.command = command;
    o.plainText = text != nil;
    o.plainTextIsEventText = text != nil && [text isEqualToString:event.characters];
    const fa::ime_text::KeyAction action = fa::ime_text::decide_key(o);
    if (action == fa::ime_text::KeyAction::Swallow) return;
    [self pushKey:event down:YES];
    NSString* typed = action == fa::ime_text::KeyAction::GameWithoutText ? text : event.characters;
    [self pushText:fa::typed_text(typed) type:fa::ToolEvent::Type::Text];
}

- (void)keyUp:(NSEvent*)event {
    [self pushKey:event down:NO];
}

- (void)flagsChanged:(NSEvent*)event {
    NSEventModifierFlags mask = 0;
    switch (event.keyCode) {
        case 56:
        case 60: mask = NSEventModifierFlagShift; break;
        case 59:
        case 62: mask = NSEventModifierFlagControl; break;
        case 58:
        case 61: mask = NSEventModifierFlagOption; break;
        case 55:
        case 54: mask = NSEventModifierFlagCommand; break;
        default: return;
    }
    [self pushKey:event down:(event.modifierFlags & mask) != 0];
}

- (void)dropComposition {
    if (!hasMarked) return;
    hasMarked = NO;
    markedLength = 0;
    markedText.clear();
    [self.inputContext discardMarkedText];
}

// ---- NSTextInputClient
- (void)insertText:(id)string replacementRange:(NSRange)replacementRange {
    NSString* s = [string isKindOfClass:[NSAttributedString class]] ? [string string] : (NSString*)string;
    if (hasMarked) {  // the composition ends as this text: delivered once, as a commit
        hasMarked = NO;
        markedLength = 0;
        markedText.clear();
        consumed = YES;
        [self pushText:fa::typed_text(s) type:fa::ToolEvent::Type::CompositionCommit];
    } else if (inKeyDown) {
        plain = plain ? [plain stringByAppendingString:s] : s;
    } else {  // the emoji picker, dictation: no key event
        [self pushText:fa::typed_text(s) type:fa::ToolEvent::Type::Text];
    }
}

- (void)setMarkedText:(id)string selectedRange:(NSRange)selectedRange replacementRange:(NSRange)replacementRange {
    if (!textWanted) return;
    NSString* s = [string isKindOfClass:[NSAttributedString class]] ? [string string] : (NSString*)string;
    consumed = YES;
    std::u16string units16(s.length, u'\0');
    if (!units16.empty())
        [s getCharacters:reinterpret_cast<unichar*>(units16.data()) range:NSMakeRange(0, s.length)];
    const std::size_t at = selectedRange.location == NSNotFound ? units16.size() : selectedRange.location;
    const fa::ime_text::Marked marked = fa::ime_text::marked_from_utf16(units16, at, selectedRange.length, {});
    hasMarked = s.length != 0;
    markedLength = s.length;
    markedSelection = NSMakeRange(std::min<NSUInteger>(at, s.length), selectedRange.length);
    markedText = fa::typed_text(s);
    fa::ToolEvent out;
    out.type = fa::ToolEvent::Type::Composition;
    out.text = markedText;
    out.caret = marked.caret;
    out.selection = marked.selLength;
    [self push:std::move(out)];
}

// The window lost the keyboard or a click landed: AppKit accepts the unfinished text as typed.
- (void)unmarkText {
    if (!hasMarked) return;
    consumed = YES;
    hasMarked = NO;
    markedLength = 0;
    std::string text = std::move(markedText);
    markedText.clear();
    [self pushText:std::move(text) type:fa::ToolEvent::Type::CompositionCommit];
}

- (NSRange)selectedRange {
    return hasMarked ? markedSelection : NSMakeRange(NSNotFound, 0);
}
- (NSRange)markedRange {
    return hasMarked ? NSMakeRange(0, markedLength) : NSMakeRange(NSNotFound, 0);
}
- (BOOL)hasMarkedText {
    return hasMarked;
}
- (NSAttributedString*)attributedSubstringForProposedRange:(NSRange)range actualRange:(NSRangePointer)actualRange {
    return nil;
}
- (NSArray<NSAttributedStringKey>*)validAttributesForMarkedText {
    return @[];
}
- (NSRect)firstRectForCharacterRange:(NSRange)range actualRange:(NSRangePointer)actualRange {
    if (!self.window) return NSZeroRect;
    return [self.window convertRectToScreen:[self convertRect:caret toView:nil]];
}
- (NSUInteger)characterIndexForPoint:(NSPoint)point {
    return 0;
}
- (void)doCommandBySelector:(SEL)selector {
    command = YES;  // Enter, arrows, Backspace: they are keys; nothing to do here, and no beep
}
@end

// ---- The window's own news ----------------------------------------------------------------------------------------------------
@interface FaToolDelegate : NSObject <NSWindowDelegate> {
@public
    FaToolView* view;
}
@end

@implementation FaToolDelegate
- (void)push:(fa::ToolEvent::Type)type {
    fa::ToolEvent event;
    event.type = type;
    [view push:std::move(event)];
}
- (BOOL)windowShouldClose:(NSWindow*)sender {
    [self push:fa::ToolEvent::Type::CloseRequest];
    return NO;
}
- (void)windowDidMove:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::Changed];
}
- (void)windowDidResize:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::Changed];
}
- (void)windowDidMiniaturize:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::Changed];
}
- (void)windowDidDeminiaturize:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::Changed];
}
- (void)windowDidChangeOcclusionState:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::Changed];
}
- (void)windowDidChangeScreen:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::Changed];
}
- (void)windowDidChangeBackingProperties:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::Changed];
}
- (void)windowDidBecomeKey:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::FocusIn];
}
- (void)windowDidResignKey:(NSNotification*)n {
    [self push:fa::ToolEvent::Type::FocusOut];
}
@end

namespace fa {
namespace {

MTLPixelFormat color_format(sg_pixel_format format) {
    switch (format) {
        case SG_PIXELFORMAT_BGRA8: return MTLPixelFormatBGRA8Unorm;
        case SG_PIXELFORMAT_RGBA8: return MTLPixelFormatRGBA8Unorm;
        case SG_PIXELFORMAT_SRGB8A8: return MTLPixelFormatBGRA8Unorm_sRGB;
        case SG_PIXELFORMAT_RGBA16F: return MTLPixelFormatRGBA16Float;
        case SG_PIXELFORMAT_RGB10A2: return MTLPixelFormatBGR10A2Unorm;
        default: return MTLPixelFormatInvalid;
    }
}

class CocoaToolWindow final : public ToolWindow {
public:
    CocoaToolWindow(Registry registry, const ToolWindowDesc& desc, const sg_environment& env)
        : registry_(std::move(registry)), env_(env), above_(desc.aboveMain) {
        DesktopRect rect = desc.rect;
        if (rect.width <= 0 || rect.height <= 0) {
            NSScreen* screen = NSScreen.mainScreen;
            const DesktopRect visible = from_cocoa(screen ? screen.visibleFrame : NSMakeRect(0, 0, 1280, 720));
            rect.width = std::min(640, visible.width);
            rect.height = std::min(480, visible.height);
            rect.x = visible.x + (visible.width - rect.width) / 2;
            rect.y = visible.y + (visible.height - rect.height) / 2;
        }
        const NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                                        NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
        window_ = [[NSWindow alloc] initWithContentRect:to_cocoa(rect)
                                              styleMask:style
                                                backing:NSBackingStoreBuffered
                                                  defer:NO];
        window_.releasedWhenClosed = NO;
        window_.restorable = NO;
        window_.tabbingMode = NSWindowTabbingModeDisallowed;
        // Beside a full screen main window, in its Space; never a Space of its own.
        window_.collectionBehavior = NSWindowCollectionBehaviorFullScreenAuxiliary;
        window_.contentMinSize = NSMakeSize(desc.minWidth, desc.minHeight);
        window_.title = ns_text(desc.title);

        layer_ = [CAMetalLayer layer];
        layer_.device = (__bridge id<MTLDevice>)env_.metal.device;
        layer_.pixelFormat = color_format(env_.defaults.color_format);
        layer_.framebufferOnly = YES;
        layer_.opaque = YES;
        layer_.displaySyncEnabled = NO;
        layer_.maximumDrawableCount = 3;

        view_ = [[FaToolView alloc] initWithFrame:NSMakeRect(0, 0, rect.width, rect.height)];
        view_->events = &events_;
        view_->cursor = NSCursor.arrowCursor;
        view_.layer = layer_;
        view_.wantsLayer = YES;
        delegate_ = [[FaToolDelegate alloc] init];
        delegate_->view = view_;
        window_.contentView = view_;
        window_.delegate = delegate_;
        [window_ makeFirstResponder:view_];
        if (desc.focus)
            [window_ makeKeyAndOrderFront:nil];
        else
            [window_ orderFront:nil];
        registry_->push_back(this);
    }

    ~CocoaToolWindow() override {
        std::erase(*registry_, this);
        view_->events = nullptr;
        delegate_->view = nil;
        window_.delegate = nil;
        [window_ orderOut:nil];
        [window_ close];
    }

    NSWindow* window() const { return window_; }
    bool above() const { return above_; }

    ToolWindowState state() const override { return state_of(window_); }

    std::vector<ToolEvent> take_events() override { return std::exchange(events_, {}); }

    bool acquire(GfxSwapchain& out) override {
        const ToolWindowState now = state();
        if (now.covered || now.framebufferWidth <= 0 || now.framebufferHeight <= 0) return false;
        const CGSize size = CGSizeMake(now.framebufferWidth, now.framebufferHeight);
        if (!CGSizeEqualToSize(size, sized_)) {
            sized_ = size;
            layer_.contentsScale = now.scale;
            layer_.drawableSize = size;
            make_buffers(now.framebufferWidth, now.framebufferHeight);
        }
        drawable_ = nil;
        drawable_ = [layer_ nextDrawable];
        if (!drawable_) return false;
        const int width = static_cast<int>(drawable_.texture.width);
        const int height = static_cast<int>(drawable_.texture.height);
        if (width != now.framebufferWidth || height != now.framebufferHeight) {
            drawable_ = nil;
            sized_ = CGSizeZero;
            return false;
        }
        drawableBytes_ = static_cast<std::size_t>(width) * static_cast<std::size_t>(height) *
                         (env_.defaults.color_format == SG_PIXELFORMAT_RGBA16F ? 8u : 4u);
        sg_swapchain sc{};
        sc.width = width;
        sc.height = height;
        sc.sample_count = env_.defaults.sample_count;
        sc.color_format = env_.defaults.color_format;
        sc.depth_format = env_.defaults.depth_format;
        sc.metal.current_drawable = (__bridge const void*)drawable_;
        sc.metal.depth_stencil_texture = (__bridge const void*)depth_;
        sc.metal.msaa_color_texture = (__bridge const void*)msaa_;
        static_assert(sizeof(sc) <= sizeof(out.storage));
        std::memcpy(out.storage, &sc, sizeof(sc));
        return true;
    }

    // The frame's command buffer presents and holds the drawable since its pass ended (sokol_gfx).
    bool present(bool) override {
        drawable_ = nil;
        return true;  // the display link paces the loop
    }

    std::size_t surface_bytes() const override {
        return drawableBytes_ * static_cast<std::size_t>(layer_.maximumDrawableCount) +
               static_cast<std::size_t>(depth_.allocatedSize) + static_cast<std::size_t>(msaa_.allocatedSize);
    }

    void set_title(std::string_view utf8) override { window_.title = ns_text(utf8); }

    void set_rect(const DesktopRect& content) override {
        [window_ setFrame:[window_ frameRectForContentRect:to_cocoa(content)] display:NO];
    }

    void raise() override {
        if (window_.miniaturized) [window_ deminiaturize:nil];
        [window_ makeKeyAndOrderFront:nil];
    }

    void set_cursor(AppCursor cursor) override {
        NSCursor* wanted = cursor_of(cursor);
        if (wanted == view_->cursor) return;
        view_->cursor = wanted;
        const NSPoint p = [view_ convertPoint:window_.mouseLocationOutsideOfEventStream fromView:nil];
        if (NSPointInRect(p, view_.bounds) && window_.keyWindow) [wanted set];
    }

    void set_text_input(bool wanted, const Rect& caret, bool cancel) override {
        const float scale = scale_of(window_);
        view_->caret = NSMakeRect(caret.x / scale, caret.y / scale, caret.w / scale, caret.h / scale);
        if (cancel || !wanted) [view_ dropComposition];
        view_->textWanted = wanted;
    }

    void set_icon(std::span<const std::uint8_t>, int, int) override {}

    void set_above_main(bool above) override {
        above_ = above;
        NSWindow* main = ((__bridge NSView*)fa_sapp_macos_view()).window;
        if (above_ && main) [window_ orderWindow:NSWindowAbove relativeTo:main.windowNumber];
    }

private:
    // Depth and, with multisampling, the colour it resolves from: nothing outlives the pass, so no memory backs them
    // where the GPU can do without (Apple's).
    void make_buffers(int width, int height) {
        depth_ = nil;
        msaa_ = nil;
        id<MTLDevice> device = layer_.device;
        MTLTextureDescriptor* d = [[MTLTextureDescriptor alloc] init];
        d.width = static_cast<NSUInteger>(width);
        d.height = static_cast<NSUInteger>(height);
        d.usage = MTLTextureUsageRenderTarget;
        d.storageMode = MTLStorageModePrivate;
        if (@available(macOS 11.0, *)) {
            if ([device supportsFamily:MTLGPUFamilyApple1]) d.storageMode = MTLStorageModeMemoryless;
        }
        const int samples = std::max(1, env_.defaults.sample_count);
        d.textureType = samples > 1 ? MTLTextureType2DMultisample : MTLTextureType2D;
        d.sampleCount = static_cast<NSUInteger>(samples);
        if (env_.defaults.depth_format != SG_PIXELFORMAT_NONE) {
            d.pixelFormat = env_.defaults.depth_format == SG_PIXELFORMAT_DEPTH ? MTLPixelFormatDepth32Float
                                                                               : MTLPixelFormatDepth32Float_Stencil8;
            depth_ = [device newTextureWithDescriptor:d];
        }
        if (samples > 1) {
            d.pixelFormat = layer_.pixelFormat;
            msaa_ = [device newTextureWithDescriptor:d];
        }
    }

    Registry registry_;
    sg_environment env_{};
    std::vector<ToolEvent> events_;
    NSWindow* window_ = nil;
    FaToolView* view_ = nil;
    FaToolDelegate* delegate_ = nil;
    CAMetalLayer* layer_ = nil;
    id<CAMetalDrawable> drawable_ = nil;
    id<MTLTexture> depth_ = nil;
    id<MTLTexture> msaa_ = nil;
    CGSize sized_ = CGSizeZero;
    std::size_t drawableBytes_ = 0;
    bool above_ = false;
};

class CocoaToolWindowSystem final : public ToolWindowSystem {
public:
    explicit CocoaToolWindowSystem(NSWindow* main) : main_(main) {
        Registry registry = registry_;
        NSNotificationCenter* center = NSNotificationCenter.defaultCenter;
        // The app ends when its last window closes: when the main one does, the tool windows go with it.
        closing_ = [center addObserverForName:NSWindowWillCloseNotification
                                       object:main
                                        queue:nil
                                   usingBlock:^(NSNotification*) {
                                       for (CocoaToolWindow* w : *registry) [w->window() close];
                                   }];
        // The "above the main window" setting: in front of it without floating over other programs.
        keyed_ = [center addObserverForName:NSWindowDidBecomeKeyNotification
                                     object:main
                                      queue:nil
                                 usingBlock:^(NSNotification* n) {
                                     NSWindow* front = (NSWindow*)n.object;
                                     for (CocoaToolWindow* w : *registry)
                                         if (w->above())
                                             [w->window() orderWindow:NSWindowAbove relativeTo:front.windowNumber];
                                 }];
    }

    ~CocoaToolWindowSystem() override {
        [NSNotificationCenter.defaultCenter removeObserver:closing_];
        [NSNotificationCenter.defaultCenter removeObserver:keyed_];
    }

    std::unique_ptr<ToolWindow> create(const ToolWindowDesc& desc, std::string& error) override {
        const sg_environment env = app_gfx_environment().get();
        if (!env.metal.device || color_format(env.defaults.color_format) == MTLPixelFormatInvalid) {
            error = "the window's renderer has no Metal device or a colour format a second window cannot take";
            return nullptr;
        }
        return std::make_unique<CocoaToolWindow>(registry_, desc, env);
    }

    std::vector<ToolMonitor> monitors() const override {
        std::vector<ToolMonitor> out;
        for (NSScreen* screen in NSScreen.screens) {
            ToolMonitor m;
            const char* name = screen.localizedName.UTF8String;
            m.name = name ? name : "Display";
            m.bounds = from_cocoa(screen.frame);
            m.work = from_cocoa(screen.visibleFrame);
            m.scale = sapp_high_dpi() ? static_cast<float>(screen.backingScaleFactor) : 1.0f;
            m.primary = out.empty();
            out.push_back(std::move(m));
        }
        return out;
    }

    ToolWindowState main_window() const override { return state_of(main_); }

    std::optional<Vec2> pointer() const override {
        const NSPoint p = NSEvent.mouseLocation;
        return Vec2{static_cast<float>(p.x), static_cast<float>(primary_height() - p.y)};
    }

    std::optional<const ToolWindow*> window_under_pointer() const override {
        const NSInteger number = [NSWindow windowNumberAtPoint:NSEvent.mouseLocation belowWindowWithWindowNumber:0];
        NSWindow* under = [NSApp windowWithWindowNumber:number];  // null for another program's
        if (!under) return std::nullopt;
        if (under == main_) return static_cast<const ToolWindow*>(nullptr);
        for (const CocoaToolWindow* w : *registry_)
            if (w->window() == under) return static_cast<const ToolWindow*>(w);
        return std::nullopt;
    }

    void raise_main() override {
        if (main_.miniaturized) [main_ deminiaturize:nil];
        [main_ makeKeyAndOrderFront:nil];
    }

private:
    NSWindow* __strong main_;
    Registry registry_ = std::make_shared<std::vector<CocoaToolWindow*>>();
    id closing_ = nil;
    id keyed_ = nil;
};

}  // namespace

namespace detail {

std::unique_ptr<ToolWindowSystem> native_tool_windows(std::string& why) {
    NSView* view = sapp_isvalid() ? (__bridge NSView*)fa_sapp_macos_view() : nil;
    if (!view.window) {
        why = "Panels stay docked: there is no window to open others beside.";
        return nullptr;
    }
    if (app_window_presenter() == WindowPresenter::Device) {
        why = "Panels stay docked: another GPU device presents into the window.";
        return nullptr;
    }
    return std::make_unique<CocoaToolWindowSystem>(view.window);
}

}  // namespace detail
}  // namespace fa

#else

namespace fa::detail {
std::unique_ptr<ToolWindowSystem> native_tool_windows(std::string& why) {
    why = "Panels stay docked here: windows of their own are for macOS and Windows.";
    return nullptr;
}
}  // namespace fa::detail

#endif
