//
//  AppSecurity.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-27.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "AppSecurity.h"
#import "AppDelegate.h"
#import "../Config/Defines.h"
#import "SAMKeychain/SAMKeychain.h"
#import "../Config/SkyNodes.h"
#import "Crashlytics/Crashlytics.h"

/**** TOPasscode uses delegates but sometimes we want to use a callback so we do this
 stupid rigging to make it happen ****/
@interface DelegateWorkaround : NSObject<TOPasscodeViewControllerDelegate>
@property (nonatomic, copy) void (^callback)(BOOL canceled);
@end
@implementation DelegateWorkaround

- (BOOL)passcodeViewController:(TOPasscodeViewController *)pVC isCorrectCode:(NSString *)code {
        DBGLOG(@"trying code %@",code);
        NSString* correct = [AppSecurity loadPinCodeFromKeychain];
        if ([code isEqualToString:correct]) {
            return YES;
        } else {
            return NO;
        }
}

- (void)didTapCancelInPasscodeViewController:(TOPasscodeViewController *)pVC {
        DBGLOG(@"did cancel");
        [pVC dismissViewControllerAnimated:YES completion:nil];
        self.callback(YES);
        self.callback = nil;
}

- (void)didInputCorrectPasscodeInPasscodeViewController:(TOPasscodeViewController *)pVC {
        DBGLOG(@"did enter correct code");
        [pVC dismissViewControllerAnimated:YES completion:nil];
        self.callback(NO);
        self.callback = nil;
}
@end


@implementation AppSecurity

#define SKYCOIN_PIN_SERVICE @"skycoin_pin_service"
#define APP_PIN_ACCOUNT @"skycoin_pin_code"

#define USER_DEFAULT_SHOWN_WELCOME @"shownWelcome"
#define USER_DEFAULT_HAS_PIN @"hasPin"
#define USER_DEFAULT_NODE_ADDR @"nodeAddr"

+ (void) forceShowLockscreenForParent: (UIViewController*) parent withCallback: (void (^)(BOOL canceled))pinCallback {
    /* since the TOPasscode stuff has a weak ref to delegate we need
     to keep a ref here as well or the DelegateWorkaround will get collected
     once we leave local scope. Not good at all but since this method is
     called strictly from modal blocking GUI-events, we are fine for now
     TODO: refactor and make good*/
    static DelegateWorkaround* delegate = nil;
    delegate = [[DelegateWorkaround alloc] init];
    delegate.callback = pinCallback;
    
    TOPasscodeViewController *passcodeViewController = [[TOPasscodeViewController alloc] initWithStyle:TOPasscodeViewStyleOpaqueDark passcodeType:TOPasscodeTypeFourDigits];
    passcodeViewController.delegate = delegate;
    passcodeViewController.allowBiometricValidation = NO;
    passcodeViewController.keypadButtonBackgroundTintColor = [UIColor whiteColor];
    passcodeViewController.keypadButtonHighlightedTextColor = [UIColor whiteColor];
    [parent presentViewController:passcodeViewController animated:YES completion:nil];
}

+ (BOOL) showLockscreenIfNeeded: (UIViewController<TOPasscodeViewControllerDelegate>*) parent {
    AppDelegate* appdel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    DBGLOG(@"should show lock screen %d",appdel.shouldShowLockScreen);
    if (appdel.shouldShowLockScreen) {
        appdel.shouldShowLockScreen = NO;
        TOPasscodeViewController *passcodeViewController = [[TOPasscodeViewController alloc] initWithStyle:TOPasscodeViewStyleOpaqueDark passcodeType:TOPasscodeTypeFourDigits];
        passcodeViewController.delegate = parent;
        passcodeViewController.allowBiometricValidation = NO;
        passcodeViewController.keypadButtonBackgroundTintColor = [UIColor whiteColor];
        passcodeViewController.keypadButtonHighlightedTextColor = [UIColor whiteColor];
        
        [parent presentViewController:passcodeViewController animated:YES completion:nil];
        return YES;
    }
    return NO;
}

+ (NSString*) loadPinCodeFromKeychain {
    [SAMKeychain setAccessibilityType:kSecAttrAccessibleWhenUnlocked];
    NSString* pin = [SAMKeychain passwordForService:SKYCOIN_PIN_SERVICE account:APP_PIN_ACCOUNT];
    
    DBGLOG(@"got pin from keychain %@",pin);
    
    if (pin == nil || pin.length == 0) {
        [Crashlytics logEvent:@"NO PIN LOADED"];
    }
    
    return pin;
}
+ (void) savePinCodeToKeychain: (NSString*) pin {
    [SAMKeychain setAccessibilityType:kSecAttrAccessibleWhenUnlocked];
    [SAMKeychain setPassword:pin forService:SKYCOIN_PIN_SERVICE account:APP_PIN_ACCOUNT];
    [AppSecurity setHasPinCode:YES];
    DBGLOG(@"saved new pin to keychain %@",pin);
}

+ (BOOL) shouldShowWelcome {
    NSString* val = [[NSUserDefaults standardUserDefaults] stringForKey:USER_DEFAULT_SHOWN_WELCOME];
    if (val != nil && val.length > 0) {
        return NO;
    }
    return YES;
}

+ (void) setHasShownWelcome: (BOOL) hasShown {
    if (hasShown) {
        [[NSUserDefaults standardUserDefaults] setValue:@"hasshown" forKey:USER_DEFAULT_SHOWN_WELCOME];
    } else {
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:USER_DEFAULT_SHOWN_WELCOME];
    }
}

+ (BOOL) hasPinCode {
    NSString* val = [[NSUserDefaults standardUserDefaults] stringForKey:USER_DEFAULT_HAS_PIN];
    if (val != nil && val.length > 0) {
        return YES;
    }
    return NO;
}
+ (void) setHasPinCode: (BOOL) hasPin {
    if (hasPin) {
        [[NSUserDefaults standardUserDefaults] setValue:@"hasspin" forKey:USER_DEFAULT_HAS_PIN];
    } else {
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:USER_DEFAULT_HAS_PIN];
    }
}

+ (NSString*) loadNodeAddr {
    NSString* val = [[NSUserDefaults standardUserDefaults] stringForKey:USER_DEFAULT_NODE_ADDR];
    if (val == nil || val.length == 0) {
        val = DEFAULT_NODE;
    }
    return val;
}
+ (void) saveNodeAddr: (NSString*) addr {
    [[NSUserDefaults standardUserDefaults] setValue:addr forKey:USER_DEFAULT_NODE_ADDR];
}

@end
