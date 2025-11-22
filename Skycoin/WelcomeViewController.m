//
//  WelcomeViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-27.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "WelcomeViewController.h"
#import "Utils/AppSecurity.h"
#import "Config/Defines.h"
#import "NewWalletViewController.h"
#import "Utils/ViewUtils.h"

@interface WelcomeViewController ()

@end

@implementation WelcomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationController.navigationBar.hidden = YES;
    
    [AppSecurity setHasPinCode:NO]; // remove old pin
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.view.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    [self.view.layer insertSublayer:gradient atIndex:0];
    
    self.checkBox.onAnimationType = BEMAnimationTypeBounce;
    self.checkBox.offAnimationType = BEMAnimationTypeBounce;
    
    [ViewUtils setCustomLineSpacing:12 onLabel:self.messageLabel forString:NSLocalizedString(@"onboarding disclaimer", @"")];
    
    self.checkboxLabel.text = NSLocalizedString(@"I understand",@"");
    
}

- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    //[self showConfirmationPopup];
}

- (void) animationDidStopForCheckBox:(BEMCheckBox *)checkBox {
    DBGLOG(@"checkbox is %d",checkBox.on);
    if (checkBox.on) {
        TOPasscodeSettingsViewController* vc = [[TOPasscodeSettingsViewController alloc] init];
        vc.delegate = self;
        vc.requireCurrentPasscode = NO;
        vc.style = TOPasscodeSettingsViewStyleLight;
        vc.passcodeType = TOPasscodeTypeFourDigits;
        vc.headingTitle = NSLocalizedString(@"choose pin",@"");
        vc.secondTitle = NSLocalizedString(@"choose pin",@"");
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (void) checkBoxAction: (id) sender {
    UIButton* but = (UIButton*) sender;
    
    if (but.isSelected) {
        but.selected = NO;
        UIImage* btnImage = [UIImage imageNamed:@"checkbox_unchecked"];
        [but setBackgroundImage:btnImage forState:UIControlStateNormal];
    } else {
        but.selected = YES;
        UIImage* btnImage = [UIImage imageNamed:@"checkbox_checked"];
        [but setBackgroundImage:btnImage forState:UIControlStateNormal];
    }
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/******************************** delegate*/

- (BOOL)passcodeSettingsViewController:(TOPasscodeSettingsViewController *)passcodeSettingsViewController
             didAttemptCurrentPasscode:(NSString *)passcode {
    DBGLOG(@"attepted current code %@",passcode);
    return YES;
}

- (void)passcodeSettingsViewController:(TOPasscodeSettingsViewController *)passcodeSettingsViewController
                didChangeToNewPasscode:(NSString *)passcode ofType:(TOPasscodeType)type {
    DBGLOG(@"changed to code %@",passcode);
    [AppSecurity savePinCodeToKeychain:passcode];
    
    NewWalletViewController* vc = [self.storyboard instantiateViewControllerWithIdentifier:@"new_wallet_vc"];
    vc.message = NSLocalizedString(@"new wallet message", @"");
    vc.showMessage = YES;
    vc.showSafetyTip = YES;
    vc.hideCancel = YES;
    [self.navigationController pushViewController:vc animated:YES];
    [AppSecurity setHasShownWelcome:YES]; // once we are here we have shown the disclaimer and have a pin
                                        // so we consider the onboarding done (even though use has no wallet still)
}

/**************************/

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
