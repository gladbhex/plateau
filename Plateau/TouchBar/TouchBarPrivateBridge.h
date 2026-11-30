//
//  TouchBarPrivateBridge.h
//  Plateau
//
//  Isolates undocumented Touch Bar Control Strip / system-modal APIs.
//  All DFRFoundation usage is resolved at runtime via dlsym.
//  Do not call these symbols directly from Swift without going through this bridge.
//

#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Runtime availability of private Touch Bar presentation APIs on this Mac.
@interface PlateauTouchBarPrivateAPI : NSObject

/// YES when DFRFoundation loaded and required selectors respond.
+ (BOOL)isBackgroundPresentationAvailable;

/// Human-readable reason when unavailable; nil when available.
+ (nullable NSString *)unavailabilityReason;

/// Shows or hides a Control Strip presence marker for the given item identifier.
/// Returns NO if the private DFR symbol could not be resolved.
+ (BOOL)setControlStripPresence:(BOOL)present forIdentifier:(NSTouchBarItemIdentifier)identifier;

/// Prefer showing the system-modal close box when Plateau is frontmost.
/// Returns NO if the private DFR symbol could not be resolved.
+ (BOOL)setSystemModalShowsCloseBoxWhenFrontMost:(BOOL)show;

+ (void)addSystemTrayItem:(NSTouchBarItem *)item;
+ (void)removeSystemTrayItem:(NSTouchBarItem *)item;

+ (void)presentSystemModalTouchBar:(NSTouchBar *)touchBar
         systemTrayItemIdentifier:(NSTouchBarItemIdentifier)identifier;

/// Prefer this when available. Placement 0 is the system-modal function row used by
/// community agents for cross-app persistence. Falls back to the two-argument present.
+ (void)presentSystemModalTouchBar:(NSTouchBar *)touchBar
                         placement:(long long)placement
         systemTrayItemIdentifier:(NSTouchBarItemIdentifier)identifier;

+ (void)dismissSystemModalTouchBar:(NSTouchBar *)touchBar;
+ (void)minimizeSystemModalTouchBar:(NSTouchBar *)touchBar;

@end

NS_ASSUME_NONNULL_END
