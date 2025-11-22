//
//  NewWalletViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-16.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "NewWalletViewController.h"
#import "Config/Defines.h"
#import "Wallet/WalletManager.h"
#import "Utils/Alerts.h"
#import "Utils/ViewUtils.h"
#import "MBProgressHUD.h"

@interface NewWalletViewController ()

@end

@implementation NewWalletViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.view.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    [self.view.layer insertSublayer:gradient atIndex:0];
    
    self.seedText.layer.cornerRadius = 5.0f;
    self.confirmText.layer.cornerRadius = 5.0f;
    
    self.createButton.layer.cornerRadius = self.createButton.frame.size.height / 2.0;
    [ViewUtils setShadowOnView:self.createButton];
    [self.createButton setTitle:NSLocalizedString(@"Create",@"") forState:UIControlStateNormal];
    
    self.cancelButton.layer.cornerRadius = self.cancelButton.frame.size.height / 2.0;
    [ViewUtils setShadowOnView:self.cancelButton];
    [self.cancelButton setTitle:NSLocalizedString(@"Cancel",@"") forState:UIControlStateNormal];
    
    if (self.hideCancel) {
        self.cancelButton.hidden = YES;
    }
    
    self.switcher = [[DGRunkeeperSwitch alloc] init];
    self.switcher.titles = @[NSLocalizedString(@"new_wallet", @""), NSLocalizedString(@"load_wallet", @"")];
    self.switcher.backgroundColor = [UIColor colorWithRed: 255.0/255.0 green: 255.0/255.0 blue: 255.0/255.0 alpha: 25.0/255.0];
    self.switcher.selectedBackgroundColor = [UIColor blackColor];
    self.switcher.titleColor = [UIColor colorWithRed: 30.0/255.0 green: 34.0/255.0 blue: 39.0/255.0 alpha: 51.0/255.0];
    self.switcher.selectedTitleColor = [UIColor colorWithRed: 255.0/255.0 green: 255.0/255.0 blue: 255.0/255.0 alpha: 1.0];
    self.switcher.titleFont = [UIFont fontWithName:@"Skycoin" size:13];
    [self.scrollContainer addSubview:self.switcher];
    [self.switcher addTarget:self action:@selector(switcherChanged:) forControlEvents:UIControlEventValueChanged];
    
    if (self.showMessage && self.message != nil) {
        NSMutableParagraphStyle* paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.lineSpacing = 6;
        paragraphStyle.alignment = NSTextAlignmentCenter;
        
        NSMutableAttributedString* attrString = [[NSMutableAttributedString alloc] initWithString:NSLocalizedString(@"new wallet message", @"")];
        [attrString addAttribute: NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, attrString.length)];
        
        self.messageText.attributedText = attrString;
        self.topConstraints.constant = 190.0f;
    } else {
        self.topConstraints.constant = 104.0f;
    }
    
    [self updateFields];
}

- (void) viewDidLayoutSubviews {
    // the DGRunkeeperSwitch crashes Interface Builder so we
    // do this to easily get it to a good place in the layout
    CGRect f = self.switcherPlaceholder.frame;
    self.switcher.frame = f;
}

- (void) updateFields {
    if (self.switcher.selectedIndex == 1) { // Load existing
        self.seedText.text = nil;
        self.seedText.editable = YES;
        self.confirmLabel.hidden = YES;
        self.confirmText.hidden = YES;
    } else {
        self.seedText.text = [WalletManager generateNewWallet];
        self.seedText.editable = NO;
        self.confirmLabel.hidden = NO;
        self.confirmText.hidden = NO;
    }
    
}

- (IBAction)switcherChanged:(id)sender {
    [self updateFields];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(BOOL) textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    return YES;
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    
    if([text isEqualToString:@"\n"]) {
        [textView resignFirstResponder];
        return NO;
    }
    
    return YES;
}

- (IBAction)createNew:(id)sender {
    NSString* seed = self.seedText.text;
    seed = [seed stringByTrimmingCharactersInSet:
            [NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    int numAddr = 1; // default for new wallet
    if (seed == nil || seed.length == 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"") body:NSLocalizedString(@"You must provide a seed", @"") button:NSLocalizedString(@"OK",@"")];
        return;
    }
    
    if (self.switcher.selectedIndex == 0) { // create new, so verify confirm-text is correct
        NSString* confirm = self.confirmText.text;
        confirm = [confirm stringByTrimmingCharactersInSet:
                   [NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (![seed isEqualToString:confirm]) {
            DBGLOG(@"incorrect confirm seed");
            [Alerts showAlertForView:self withTitle:@"Seed" body:NSLocalizedString(@"Seed must be identical",@"") button:NSLocalizedString(@"OK",@"")];
            return;
        }
    }
    
    // TODO: no longer used, remove
    if (self.shouldImport) {
        numAddr = DEFAULT_ADDRESSES_IN_IMPORTED_WALLET;
    }
    
    if (self.showSafetyTip) {
        [self displaySafetyTip: seed withName:self.nameText.text numAddresses:numAddr];
    } else {
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        [WalletManager saveNewSeed:seed withName:self.nameText.text withCallback:^(NSString *result, NSError *error) {
            [MBProgressHUD hideHUDForView:self.view animated:YES];
            [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
        }];
    }
}

- (void) displaySafetyTip: (NSString*) seed withName: (NSString*) name numAddresses: (int) numAddr {
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"Safeguard your seed",@"") message:NSLocalizedString(@"safeguard seed message",@"") preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* ok = [UIAlertAction actionWithTitle:NSLocalizedString(@"it is safe",@"") style:UIAlertActionStyleDefault handler:^(UIAlertAction* alert) {
        // OK, save and go ahead
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        [WalletManager saveNewSeed:seed withName:name withCallback:^(NSString *result, NSError *error) {
            [MBProgressHUD hideHUDForView:self.view animated:YES];
            [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
        }];
        
    }];
    UIAlertAction* wait = [UIAlertAction actionWithTitle:NSLocalizedString(@"no wait",@"") style:UIAlertActionStyleDestructive handler:^(UIAlertAction* alert) {
        // no, dismiss this and stay
    }];
    
    [alert addAction:ok];
    [alert addAction:wait];
    
    [self presentViewController:alert animated:YES completion:nil];
    
}

- (IBAction)cancel:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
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
