//
//  SettingsViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-20.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "SettingsViewController.h"
#import "Wallet/WalletManager.h"
#import "Config/SkyNodes.h"
#import "Config/Defines.h"
#import "Utils/AppSecurity.h"
#import "ViewUtils.h"
#import "Network/SkyService.h"
#import "Utils/Alerts.h"
#import "Config/Sql.h"

@interface SettingsViewController ()

@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [ViewUtils setShadowOnView:self.resetBackendButton];
    self.resetBackendButton.layer.cornerRadius = self.changePin.frame.size.height / 2.0;
    [self.resetBackendButton setTitle:NSLocalizedString(@"Reset to default",@"") forState:UIControlStateNormal];
    
    [ViewUtils setShadowOnView:self.testNodeButton];
    self.testNodeButton.layer.cornerRadius = self.testNodeButton.frame.size.height / 2.0;
    [self.testNodeButton setTitle:NSLocalizedString(@"Test node",@"") forState:UIControlStateNormal];
    CAGradientLayer* gradient = [CAGradientLayer layer];
    gradient.frame = self.testNodeButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.testNodeButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [self.testNodeButton.layer insertSublayer:gradient atIndex:0];
    
    
    [ViewUtils setShadowOnView:self.changePin];
    self.changePin.layer.cornerRadius = self.cancelButton.frame.size.height / 2.0;
    [self.changePin setTitle:NSLocalizedString(@"Change PIN",@"") forState:UIControlStateNormal];
    
    
    [ViewUtils setShadowOnView:self.cancelButton];
    self.cancelButton.layer.cornerRadius = self.cancelButton.frame.size.height / 2.0;
    [self.cancelButton setTitle:NSLocalizedString(@"Cancel",@"") forState:UIControlStateNormal];
    
    CAGradientLayer* gradient2 = [CAGradientLayer layer];
    gradient2.frame = self.saveButton.bounds;
    gradient2.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient2.cornerRadius = self.saveButton.frame.size.height / 2.0;
    gradient2.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.saveButton];
    [self.saveButton.layer insertSublayer:gradient2 atIndex:0];
    
    gradient = [CAGradientLayer layer];
    gradient.frame = self.changePin.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.changePin.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [self.changePin.layer insertSublayer:gradient atIndex:0];
    
    NSDictionary* infoDict = [[NSBundle mainBundle] infoDictionary];
    NSString* version = [infoDict objectForKey:@"CFBundleShortVersionString"];
    
    BOOL isDebug = NO;
#ifdef DEBUG
    isDebug = YES;
#endif
    
    self.versionLabel.text = [NSString stringWithFormat:@"Version: %@ (%@)", version, (isDebug ? @"debug" : @"release")];
    self.nodeVersionLabel.text = @"Backend node min. version: 0.25"; // TODO: set this in Defines.h or somewhere better
    self.dbVersionLabel.text = [NSString stringWithFormat:@"DB version: %@", DB_VERSION_STR];
    
    self.nodeInfoContainer.hidden = NO;
    self.loadingSpinner.hidden = YES;
    
}

- (IBAction)testNode:(id)sender {
    self.nodeInfoContainer.hidden = YES;
    self.loadingSpinner.hidden = NO;
    
    self.coinLabel.text = @"Coin: -";
    self.realVersionLabel.text = @"Node Version: -";
    self.burnLabel.text = @"Coin Hour burn: -";
    
    
    [SkyService getNodeRulesForUrl: self.nodeText.text withSuccess: ^(NSURLSessionDataTask* task, id resultObject) {
        self.nodeInfoContainer.hidden = NO;
        self.loadingSpinner.hidden = YES;
        
        /* We dont store the burn and decimals in preferences here since
         the user is just testing we dont know if they will keep them */
        
        if (resultObject == nil || ![resultObject isKindOfClass:NSDictionary.class]) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"") body:NSLocalizedString(@"Network error",@"") button:NSLocalizedString(@"OK",@"")];
            return;
        }
        
        self.coinLabel.text = @"Coin: -";
        self.realVersionLabel.text = @"Node Version: -";
        self.burnLabel.text = @"Coin Hour burn: -";
        
        NSDictionary* data = (NSDictionary*) resultObject;
        NSString* coin = data[@"coin"];
        if (coin != nil) {
            self.coinLabel.text = [NSString stringWithFormat: @"Coin: %@",coin];
        }
        
        NSDictionary* versionData = data[@"version"];
        if (versionData != nil) {
            NSString* version = versionData[@"version"];
            if (version != nil) {
                self.realVersionLabel.text = [NSString stringWithFormat: @"Node Version: %@",version];
            }
        }

        NSDictionary* rulesData = data[@"user_verify_transaction"];
        if (rulesData != nil) {
            NSString* burnStr = rulesData[@"burn_factor"];
            int burnInt = burnStr.intValue;
            self.burnLabel.text = [NSString stringWithFormat: @"Coin Hour burn: %d%%",
                                   ((int) ((1.0 / burnInt) * 100))];
        }
    } failure:^(NSURLSessionDataTask* task, NSError* error) {
        self.nodeInfoContainer.hidden = NO;
        self.loadingSpinner.hidden = YES;
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"") body:NSLocalizedString(@"Network error",@"") button:NSLocalizedString(@"OK",@"")];
    }];
    
    
}

- (IBAction)changePin:(id)sender {
    TOPasscodeSettingsViewController* vc = [[TOPasscodeSettingsViewController alloc] init];
    vc.delegate = self;
    vc.requireCurrentPasscode = YES;
    vc.style = TOPasscodeSettingsViewStyleDark;
    vc.passcodeType = TOPasscodeTypeFourDigits;
    vc.headingTitle = NSLocalizedString(@"enter current pin",@"");
    vc.secondTitle = NSLocalizedString(@"choose new pin",@"");
    
    [self presentViewController:vc animated:YES completion:nil];
}

- (IBAction)cancel:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (BOOL)passcodeSettingsViewController:(TOPasscodeSettingsViewController *)passcodeSettingsViewController
             didAttemptCurrentPasscode:(NSString *)passcode {
    NSString* correct = [AppSecurity loadPinCodeFromKeychain];
    if ([passcode isEqualToString:correct]) {
        DBGLOG(@"code is correct %@",correct);
        return YES;
    } else {
        DBGLOG(@"code is incorrect %@",correct);
        return NO;
    }
}

- (void)passcodeSettingsViewController:(TOPasscodeSettingsViewController *)pSVC
                didChangeToNewPasscode:(NSString *)passcode ofType:(TOPasscodeType)type {
    DBGLOG(@"changed to code %@",passcode);
    [AppSecurity savePinCodeToKeychain:passcode];
    [pSVC dismissViewControllerAnimated:YES completion:nil];
}


- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    self.nodeText.text = [AppSecurity loadNodeAddr];
    
    [self testNode:nil];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)save:(id)sender {
    
    [AppSecurity saveNodeAddr:self.nodeText.text];
    [WalletManager saveBackendUrl:self.nodeText.text];
    
}

- (IBAction)resetBackend:(id)sender {
    
    self.nodeText.text = DEFAULT_NODE;
    [AppSecurity saveNodeAddr:DEFAULT_NODE];
    [WalletManager saveBackendUrl:self.nodeText.text];
    
}

-(BOOL) textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    return YES;
}


/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
