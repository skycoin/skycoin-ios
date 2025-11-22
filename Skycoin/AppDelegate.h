//
//  AppDelegate.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-14.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AppDelegate : UIResponder <UIApplicationDelegate>

@property (strong, nonatomic) UIWindow *window;
@property (assign, nonatomic) BOOL shouldShowLockScreen;
@property (strong, nonatomic) NSURL *pendingExternalUrlRequest;


@end

