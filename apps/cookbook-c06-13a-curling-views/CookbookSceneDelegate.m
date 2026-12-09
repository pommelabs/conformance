/*
 Added to the iPhone 3.0 Developer's Cookbook recipes by pommelabs/conformance
 (scripts/import-cookbook.py), BSD License.

 Apps built with the iOS 27 SDK must adopt scenes. The recipe's app delegate
 still makes its window in applicationDidFinishLaunching:, as it did on iPhone
 OS 3; on iOS 13 and later this scene delegate, which Info.plist's scene
 manifest names, moves that window into the app's window scene. Earlier
 versions of iOS never load it.

 A window made before any scene exists isn't in -[UIApplication windows] on
 iOS 27, and some recipes keep theirs in a local variable, so +load records
 each scene-less window that is shown (makeKeyAndVisible or setHidden:NO)
 for the scene delegate to find.
 */

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"

static NSHashTable *cookbookShownWindows;
static IMP cookbookMakeKeyAndVisible;
static IMP cookbookSetHidden;

static void cookbookRecord(UIWindow *window)
{
	if (![window windowScene]) [cookbookShownWindows addObject:window];
}

static void cookbookRecordMakeKeyAndVisible(UIWindow *self, SEL _cmd)
{
	cookbookRecord(self);
	((void (*)(id, SEL))cookbookMakeKeyAndVisible)(self, _cmd);
}

static void cookbookRecordSetHidden(UIWindow *self, SEL _cmd, BOOL hidden)
{
	if (!hidden) cookbookRecord(self);
	((void (*)(id, SEL, BOOL))cookbookSetHidden)(self, _cmd, hidden);
}

// Replaces UIWindow's method, or overrides the one it inherits, and returns
// the implementation it called before.
static IMP cookbookHook(SEL selector, IMP replacement)
{
	Class cls = [UIWindow class];
	Method method = class_getInstanceMethod(cls, selector);
	IMP original = method_getImplementation(method);
	if (!class_addMethod(cls, selector, replacement, method_getTypeEncoding(method)))
		method_setImplementation(method, replacement);
	return original;
}

@interface CookbookSceneDelegate : UIResponder <UIWindowSceneDelegate>
@end

@implementation CookbookSceneDelegate
+ (void)load
{
	if (!NSClassFromString(@"UIWindowScene")) return;
	// By name: iPhone OS 3, which the ios3 variant runs on, has no NSHashTable.
	cookbookShownWindows = [[NSClassFromString(@"NSHashTable") weakObjectsHashTable] retain];
	cookbookMakeKeyAndVisible = cookbookHook(@selector(makeKeyAndVisible), (IMP)cookbookRecordMakeKeyAndVisible);
	cookbookSetHidden = cookbookHook(@selector(setHidden:), (IMP)cookbookRecordSetHidden);
}

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions
{
	NSMutableArray *windows = [NSMutableArray arrayWithArray:[cookbookShownWindows allObjects]];
	for (UIWindow *window in [[UIApplication sharedApplication] windows])
		if (![windows containsObject:window]) [windows addObject:window];
	UIWindow *shown = nil;
	for (UIWindow *window in windows)
	{
		if ([window windowScene]) continue;
		[window setWindowScene:(UIWindowScene *)scene];
		if (![window isHidden]) shown = window;
	}
	[cookbookShownWindows removeAllObjects];
	[shown makeKeyAndVisible];
}
@end
