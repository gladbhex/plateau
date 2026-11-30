//
//  TouchBarPrivateBridge.m
//  Plateau
//
//  Runtime-resolved private API bridge for persistent Touch Bar presentation.
//  Inspired by publicly documented techniques in MIT-licensed reference projects
//  (touch-baer, touchtest, TouchBarKit, MTMR) — implementation is original.
//

#import "TouchBarPrivateBridge.h"

#import <dlfcn.h>
#import <objc/message.h>
#import <objc/runtime.h>

typedef void (*DFRElementSetControlStripPresenceForIdentifierFn)(NSTouchBarItemIdentifier, BOOL);
typedef void (*DFRSystemModalShowsCloseBoxWhenFrontMostFn)(BOOL);

static void *PlateauDFRHandle = NULL;
static DFRElementSetControlStripPresenceForIdentifierFn PlateauDFRSetPresence = NULL;
static DFRSystemModalShowsCloseBoxWhenFrontMostFn PlateauDFRShowsCloseBox = NULL;
static dispatch_once_t PlateauDFROnceToken;
static NSString *PlateauDFRFailureReason = nil;

static void PlateauLoadDFR(void) {
    dispatch_once(&PlateauDFROnceToken, ^{
        const char *path = "/System/Library/PrivateFrameworks/DFRFoundation.framework/DFRFoundation";
        PlateauDFRHandle = dlopen(path, RTLD_LAZY);
        if (PlateauDFRHandle == NULL) {
            const char *err = dlerror();
            PlateauDFRFailureReason = [NSString stringWithFormat:@"Unable to load DFRFoundation: %s",
                                                                err ? err : "unknown error"];
            return;
        }

        PlateauDFRSetPresence = (DFRElementSetControlStripPresenceForIdentifierFn)dlsym(
            PlateauDFRHandle, "DFRElementSetControlStripPresenceForIdentifier");
        PlateauDFRShowsCloseBox = (DFRSystemModalShowsCloseBoxWhenFrontMostFn)dlsym(
            PlateauDFRHandle, "DFRSystemModalShowsCloseBoxWhenFrontMost");

        if (PlateauDFRSetPresence == NULL || PlateauDFRShowsCloseBox == NULL) {
            PlateauDFRFailureReason = @"DFRFoundation loaded but required symbols are missing.";
        }
    });
}

@implementation PlateauTouchBarPrivateAPI

+ (BOOL)isBackgroundPresentationAvailable {
    PlateauLoadDFR();

    if (PlateauDFRSetPresence == NULL || PlateauDFRShowsCloseBox == NULL) {
        return NO;
    }

    Class touchBarClass = [NSTouchBar class];
    Class touchBarItemClass = [NSTouchBarItem class];

    BOOL canPresent =
        [touchBarClass respondsToSelector:@selector(presentSystemModalTouchBar:systemTrayItemIdentifier:)] ||
        [touchBarClass respondsToSelector:@selector(presentSystemModalTouchBar:placement:systemTrayItemIdentifier:)];
    BOOL canDismiss = [touchBarClass respondsToSelector:@selector(dismissSystemModalTouchBar:)];
    BOOL canAddTray = [touchBarItemClass respondsToSelector:@selector(addSystemTrayItem:)];
    BOOL canRemoveTray = [touchBarItemClass respondsToSelector:@selector(removeSystemTrayItem:)];

    return canPresent && canDismiss && canAddTray && canRemoveTray;
}

+ (nullable NSString *)unavailabilityReason {
    if ([self isBackgroundPresentationAvailable]) {
        return nil;
    }

    PlateauLoadDFR();
    if (PlateauDFRFailureReason != nil) {
        return PlateauDFRFailureReason;
    }

    NSMutableArray<NSString *> *missing = [NSMutableArray array];
    Class touchBarClass = [NSTouchBar class];
    Class touchBarItemClass = [NSTouchBarItem class];

    if (![touchBarClass respondsToSelector:@selector(presentSystemModalTouchBar:systemTrayItemIdentifier:)]) {
        [missing addObject:@"presentSystemModalTouchBar:systemTrayItemIdentifier:"];
    }
    if (![touchBarClass respondsToSelector:@selector(dismissSystemModalTouchBar:)]) {
        [missing addObject:@"dismissSystemModalTouchBar:"];
    }
    if (![touchBarItemClass respondsToSelector:@selector(addSystemTrayItem:)]) {
        [missing addObject:@"addSystemTrayItem:"];
    }
    if (![touchBarItemClass respondsToSelector:@selector(removeSystemTrayItem:)]) {
        [missing addObject:@"removeSystemTrayItem:"];
    }

    if (missing.count > 0) {
        return [NSString stringWithFormat:@"Missing NSTouchBar selectors: %@",
                                          [missing componentsJoinedByString:@", "]];
    }

    return @"Background Touch Bar presentation is unavailable on this system.";
}

+ (BOOL)setControlStripPresence:(BOOL)present forIdentifier:(NSTouchBarItemIdentifier)identifier {
    PlateauLoadDFR();
    if (PlateauDFRSetPresence == NULL) {
        return NO;
    }
    PlateauDFRSetPresence(identifier, present);
    return YES;
}

+ (BOOL)setSystemModalShowsCloseBoxWhenFrontMost:(BOOL)show {
    PlateauLoadDFR();
    if (PlateauDFRShowsCloseBox == NULL) {
        return NO;
    }
    PlateauDFRShowsCloseBox(show);
    return YES;
}

+ (void)addSystemTrayItem:(NSTouchBarItem *)item {
    Class cls = [NSTouchBarItem class];
    SEL sel = @selector(addSystemTrayItem:);
    if ([cls respondsToSelector:sel]) {
        ((void (*)(id, SEL, id))objc_msgSend)(cls, sel, item);
    }
}

+ (void)removeSystemTrayItem:(NSTouchBarItem *)item {
    Class cls = [NSTouchBarItem class];
    SEL sel = @selector(removeSystemTrayItem:);
    if ([cls respondsToSelector:sel]) {
        ((void (*)(id, SEL, id))objc_msgSend)(cls, sel, item);
    }
}

+ (void)presentSystemModalTouchBar:(NSTouchBar *)touchBar
         systemTrayItemIdentifier:(NSTouchBarItemIdentifier)identifier {
    [self presentSystemModalTouchBar:touchBar placement:0 systemTrayItemIdentifier:identifier];
}

+ (void)presentSystemModalTouchBar:(NSTouchBar *)touchBar
                         placement:(long long)placement
         systemTrayItemIdentifier:(NSTouchBarItemIdentifier)identifier {
    Class cls = [NSTouchBar class];
    SEL placed = @selector(presentSystemModalTouchBar:placement:systemTrayItemIdentifier:);
    if ([cls respondsToSelector:placed]) {
        ((void (*)(id, SEL, id, long long, id))objc_msgSend)(cls, placed, touchBar, placement, identifier);
        return;
    }

    SEL basic = @selector(presentSystemModalTouchBar:systemTrayItemIdentifier:);
    if ([cls respondsToSelector:basic]) {
        ((void (*)(id, SEL, id, id))objc_msgSend)(cls, basic, touchBar, identifier);
    }
}

+ (void)dismissSystemModalTouchBar:(NSTouchBar *)touchBar {
    Class cls = [NSTouchBar class];
    SEL sel = @selector(dismissSystemModalTouchBar:);
    if ([cls respondsToSelector:sel]) {
        ((void (*)(id, SEL, id))objc_msgSend)(cls, sel, touchBar);
    }
}

+ (void)minimizeSystemModalTouchBar:(NSTouchBar *)touchBar {
    Class cls = [NSTouchBar class];
    SEL sel = @selector(minimizeSystemModalTouchBar:);
    if ([cls respondsToSelector:sel]) {
        ((void (*)(id, SEL, id))objc_msgSend)(cls, sel, touchBar);
    }
}

@end

// Silence incomplete-implementation warnings for private selectors used only via respondsToSelector.
@interface NSTouchBar (PlateauPrivateDeclarations)
+ (void)presentSystemModalTouchBar:(NSTouchBar *)touchBar systemTrayItemIdentifier:(NSTouchBarItemIdentifier)identifier;
+ (void)presentSystemModalTouchBar:(NSTouchBar *)touchBar
                         placement:(long long)placement
         systemTrayItemIdentifier:(NSTouchBarItemIdentifier)identifier;
+ (void)dismissSystemModalTouchBar:(NSTouchBar *)touchBar;
+ (void)minimizeSystemModalTouchBar:(NSTouchBar *)touchBar;
@end

@interface NSTouchBarItem (PlateauPrivateDeclarations)
+ (void)addSystemTrayItem:(NSTouchBarItem *)item;
+ (void)removeSystemTrayItem:(NSTouchBarItem *)item;
@end
