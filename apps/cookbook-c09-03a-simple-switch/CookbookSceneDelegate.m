/*
 Added to the iPhone 3.0 Developer's Cookbook recipes by pommelabs/conformance
 (scripts/import-cookbook.py), BSD License.

 Apps built with the iOS 27 SDK must adopt scenes. The recipe's app delegate
 still makes its window in applicationDidFinishLaunching:, as it did on iPhone
 OS 3; on iOS 13 and later this scene delegate, which Info.plist's scene
 manifest names, moves that window into the app's window scene. Earlier
 versions of iOS never load it.
 */

#import <UIKit/UIKit.h>

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"

@interface CookbookSceneDelegate : UIResponder <UIWindowSceneDelegate>
@end

@implementation CookbookSceneDelegate
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions
{
	UIWindow *shown = nil;
	for (UIWindow *window in [[UIApplication sharedApplication] windows])
	{
		if ([window windowScene]) continue;
		[window setWindowScene:(UIWindowScene *)scene];
		if (![window isHidden]) shown = window;
	}
	[shown makeKeyAndVisible];
}
@end
