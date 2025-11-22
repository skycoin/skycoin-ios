//
//  AppDelegate.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-14.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "AppDelegate.h"
#import "Wallet/WalletManager.h"
#import "Config/Defines.h"
#import <Fabric/Fabric.h>
#import <Crashlytics/Crashlytics.h>
#import "AFNetworking/AFNetworking.h"
#import "AFNetworkActivityLogger.h"
#import "Utils/SQLiteUtils.h"
#import "Utils/Bip21.h"


@interface AppDelegate ()

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [Fabric with:@[[Crashlytics class]]];
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
    //Clear keychain on first run in case of reinstallation
    if (![[NSUserDefaults standardUserDefaults] objectForKey:@"FirstRun"]) {
        DBGLOG(@"first run");
        [WalletManager clearAllWallets];
        
        [[NSUserDefaults standardUserDefaults] setValue:@"hasrun" forKey:@"FirstRun"];
    } else {
        DBGLOG(@"not first run");
    }
    self.shouldShowLockScreen = YES;
    
    [SQLiteUtils initDBOnStartup];
    
    return YES;
}

- (BOOL)application:(UIApplication *)app
            openURL:(NSURL *)url
            options:(NSDictionary<UIApplicationOpenURLOptionsKey, id> *)options {
    
    if (url == nil || url.scheme == nil || ![url.scheme.lowercaseString isEqualToString:BIP21_SCHEME_ID]) {
        return NO;
    }
    
    DBGLOG(@"open url: %@",url);
    ((AppDelegate*)app.delegate).pendingExternalUrlRequest = url;
    
    return YES;
}


- (void)applicationWillResignActive:(UIApplication *)application {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    
    
    
}


- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    [[NSUserDefaults standardUserDefaults] synchronize];
}


- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
    self.shouldShowLockScreen = YES;
}


- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
}


- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    [[NSUserDefaults standardUserDefaults] synchronize];
}


@end
