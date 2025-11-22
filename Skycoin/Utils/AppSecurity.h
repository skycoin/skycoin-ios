//
//  AppSecurity.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-27.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "TOPasscodeViewController.h"

@interface AppSecurity : NSObject

/*
 The akwardness of saving stuff to keychain and then saving a flag for it into userdefaults
 is beacuse depending on iOS version, keychain values are not automatically deleted when app
 is uninstalled while userdefaults are. This means that if you just check the keychain directly
 for values existing you will get bad information if the user has uninstalled and then
 reinstalled the app. So if userdefaults indicate there are no values, we just overwrite anything
 remaining in the keychain.
 */

+ (void) forceShowLockscreenForParent: (UIViewController*) parent withCallback: (void (^)(BOOL canceled))pinCallback;
+ (BOOL) showLockscreenIfNeeded: (UIViewController<TOPasscodeViewControllerDelegate>*) parent;
+ (NSString*) loadPinCodeFromKeychain;
+ (void) savePinCodeToKeychain: (NSString*) pin;
+ (BOOL) shouldShowWelcome;
+ (void) setHasShownWelcome: (BOOL) hasShown;
+ (BOOL) hasPinCode;
+ (void) setHasPinCode: (BOOL) hasPin;
+ (NSString*) loadNodeAddr;
+ (void) saveNodeAddr: (NSString*) addr;


@end
