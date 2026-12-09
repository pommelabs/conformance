#import <UIKit/UIKit.h>

// iOS 13 and later: the app's window lives in a window scene (iOS 27
// terminates apps without a scene delegate). iOS 10 to 12 have no scenes;
// there AppDelegate makes the window itself.
API_AVAILABLE(ios(13.0))
@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>

@property (strong, nonatomic) UIWindow *window;

@end
