//
//  AppDelegate.m
//  Ontropy
//
//  Copyright (c) 2013 Michael Prummer. MIT License.
//

#import "AppDelegate.h"
#import "OpenALHelper.h"


@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    return YES;
}
							
- (void)applicationWillResignActive:(UIApplication *)application {
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [OpenALHelper cleanUpOpenAL];
}

@end
