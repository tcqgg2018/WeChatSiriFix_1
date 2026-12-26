#import <Foundation/Foundation.h>
#import <Intents/Intents.h>
#import <objc/runtime.h>

// Experimental compatibility shim for LiveContainer.
// It does NOT grant Siri entitlement. It only returns nil from selected
// SiriKit singleton accessors if those selectors exist.

@interface WCSiriFixStub : NSObject
+ (id)sharedPreferences;
+ (id)sharedVocabulary;
@end

@implementation WCSiriFixStub
+ (id)sharedPreferences { return nil; }
+ (id)sharedVocabulary { return nil; }
@end

static BOOL WCSiriFixSwap(Class target, SEL selector, SEL replacement) {
    Method original = class_getClassMethod(target, selector);
    Method stub = class_getClassMethod([WCSiriFixStub class], replacement);
    if (!original || !stub) {
        NSLog(@"[WeChatSiriFix] selector unavailable: %@", NSStringFromSelector(selector));
        return NO;
    }
    method_exchangeImplementations(original, stub);
    NSLog(@"[WeChatSiriFix] hooked %@", NSStringFromSelector(selector));
    return YES;
}

__attribute__((constructor))
static void WCSiriFixInit(void) {
    @autoreleasepool {
        NSLog(@"[WeChatSiriFix] loaded; attempting SiriKit compatibility hooks");
        Class preferences = objc_getClass("INPreferences");
        if (preferences) {
            WCSiriFixSwap(preferences, @selector(sharedPreferences), @selector(sharedPreferences));
        } else {
            NSLog(@"[WeChatSiriFix] INPreferences class not found");
        }

        Class vocabulary = objc_getClass("INVocabulary");
        if (vocabulary) {
            WCSiriFixSwap(vocabulary, @selector(sharedVocabulary), @selector(sharedVocabulary));
        } else {
            NSLog(@"[WeChatSiriFix] INVocabulary class not found");
        }
        NSLog(@"[WeChatSiriFix] initialization finished (experimental)");
    }
}
