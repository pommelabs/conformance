#import <Foundation/Foundation.h>
#import <EXUpdates/EXUpdatesAppController.h>
#import <React/RCTBridgeDelegate.h>
#import <UIKit/UIKit.h>

#import <UMCore/UMAppDelegateWrapper.h>

@interface AppDelegate : UMAppDelegateWrapper <RCTBridgeDelegate, EXUpdatesAppControllerDelegate>

// Starts React Native (through expo-updates in Release) in the window: the
// scene's on iOS 13 and later, the app delegate's own before that.
- (void)startInWindow:(UIWindow *)window;

@end
