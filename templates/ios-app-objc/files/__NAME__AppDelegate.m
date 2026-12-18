#import "__NAME__AppDelegate.h"
#import "__NAME__RootViewController.h"
#import "DLErrorHandling.h"

@implementation __NAME__AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
	DLErrorHandlingSetLogTag(@"__NAME__");
	// No UIScene manifest in Info.plist -> classic single-window lifecycle (works iOS 15+).
	self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
	UINavigationController *nav = [[UINavigationController alloc]
		initWithRootViewController:[[__NAME__RootViewController alloc] initWithStyle:UITableViewStyleInsetGrouped]];
	nav.navigationBar.prefersLargeTitles = YES;
	self.window.rootViewController = nav;
	[self.window makeKeyAndVisible];
	return YES;
}

@end
