//
//  BaseViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-27.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "BaseViewController.h"
#import "Config/Defines.h"
#import "Utils/AppSecurity.h"
#import "AppDelegate.h"
#import "SendViewController.h"

@interface BaseViewController ()

@end

@implementation BaseViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void) viewWillAppear:(BOOL)animated {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(appDidBecomeActive:) name:UIApplicationDidBecomeActiveNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(appWillEnterForeground:) name:UIApplicationWillEnterForegroundNotification object:nil];
}

- (void) viewDidAppear:(BOOL)animated {
    [AppSecurity showLockscreenIfNeeded:self];
}

- (void)appDidBecomeActive:(NSNotification *)notification {
    DBGLOG(@"did become active notification");
}

- (void)appWillEnterForeground:(NSNotification *)notification {
    DBGLOG(@"will enter foreground notification");
    [AppSecurity showLockscreenIfNeeded:self];
}

- (void) viewWillDisappear:(BOOL)animated {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

/******************** TOPasscodeViewControllerDelegate */
- (BOOL)passcodeViewController:(TOPasscodeViewController *)passcodeViewController isCorrectCode:(NSString *)code {
    DBGLOG(@"did attempt code %@",code);
    NSString* correct = [AppSecurity loadPinCodeFromKeychain];
    if ([code isEqualToString:correct]) {
        DBGLOG(@"code is correct %@",correct);
        return YES;
    } else {
        DBGLOG(@"code is incorrect %@",correct);
        return NO;
    }
}

/** The user tapped the 'Cancel' button. Any dismissing of confidential content should be done in here. */
- (void)didTapCancelInPasscodeViewController:(TOPasscodeViewController *)passcodeViewController {
    
    DBGLOG(@"did cancel"); // not allowed!
    
}

/** The user successfully entered the correct code, as validated by `isCorrectCode:` */
- (void)didInputCorrectPasscodeInPasscodeViewController:(TOPasscodeViewController *)passcodeViewController {
    
    DBGLOG(@"did enter correct code");
    [passcodeViewController dismissViewControllerAnimated:YES completion:^{
        [self pinCheckWasSuccessful];
    }];
}

- (void) pinCheckWasSuccessful {
    NSURL* pending = ((AppDelegate*) UIApplication.sharedApplication.delegate).pendingExternalUrlRequest;
    if (pending != nil) {
        ((AppDelegate*) UIApplication.sharedApplication.delegate).pendingExternalUrlRequest = nil;
        DBGLOG(@"open url in baseVC: %@",pending);
        // special case: popup the sendVC no matter where we are
        SendViewController* vc = (SendViewController*) [self.storyboard instantiateViewControllerWithIdentifier:@"send_controller"];
        vc.modalTransitionStyle = UIModalTransitionStyleCoverVertical;
        vc.pendingSendRequest = pending;
        [self presentViewController:vc animated:YES completion:NULL];
    }
}

/*****************************/

@end
