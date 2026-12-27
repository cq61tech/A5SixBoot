#import <UIKit/UIKit.h>
#import "Home.h"
#import "Style.h"

@interface A5AppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation A5AppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
    UIImage *bar = A5Gradient([UIColor colorWithRed:0.69f green:0.76f blue:0.85f alpha:1.0f],
                              [UIColor colorWithRed:0.43f green:0.52f blue:0.65f alpha:1.0f], 0);
    [[UINavigationBar appearance] setBackgroundImage:bar forBarMetrics:UIBarMetricsDefault];
    [[UINavigationBar appearance] setTintColor:[UIColor whiteColor]];
    [[UINavigationBar appearance] setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor]}];
    [[UIToolbar appearance] setBackgroundImage:bar forToolbarPosition:UIBarPositionAny barMetrics:UIBarMetricsDefault];
    [[UIToolbar appearance] setTintColor:[UIColor whiteColor]];
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:[[A5Home alloc] init]];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([A5AppDelegate class]));
    }
}
