//
//  ReceiveViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-18.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "ReceiveViewController.h"
#import "Model/Address.h"
#import "Config/Defines.h"
#import "Utils/ViewUtils.h"
#import "WalletUtils.h"
#import "Utils/Bip21.h"
#import "Utils/Alerts.h"

@interface ReceiveViewController ()

@end

@implementation ReceiveViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    NSString* valueStr = [NSString stringWithFormat:@"%@ %@",[WalletUtils formatDecimalWithSuffix:(self.wallet.totDroplets / 1000000.0) useCompact:YES], NSLocalizedString(@"Currency short name",@"")];
    
    NSString* baseString = [NSString stringWithFormat:@"%@ - %@", self.wallet.walletName, valueStr];
    
    NSMutableAttributedString* coloredString = [[NSMutableAttributedString alloc] initWithString:baseString];
    NSRange range = [baseString rangeOfString: valueStr];
    
    UIColor* valueColor = [UIColor colorWithRed:(float)0x21/(float)0xff green:(float)0xc4/(float)0xff blue:(float)0xfc/(float)0xff alpha:1.0f];
    
    [coloredString addAttribute:NSForegroundColorAttributeName
                          value:valueColor
                          range:range];
    
    [self.walletName setAttributedText: coloredString];
    
    self.selectedAddress = ((Address*)[self.wallet.addressMap.allValues sortedArrayUsingComparator:^NSComparisonResult(id a, id b) {
        NSInteger first = ((Address*)a).index;
        NSInteger second = ((Address*)b).index;
        return first > second;
    }][0]).address;
    
    [ViewUtils setShadowOnView:self.cancelButton];
    self.cancelButton.layer.cornerRadius = self.cancelButton.frame.size.height / 2.0;
    [self.cancelButton setTitle:NSLocalizedString(@"Close","") forState:UIControlStateNormal];
    
    CAGradientLayer* gradient = [CAGradientLayer layer];
    gradient.frame = self.updateButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.updateButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.updateButton];
    [self.updateButton.layer insertSublayer:gradient below: self.updateButton.imageView.layer];
    [self.updateButton setTitle:NSLocalizedString(@"update qr","") forState:UIControlStateNormal];
    
    self.qrDataLabel.text = NSLocalizedString(@"qr data","");
    self.coinsHeading.text = NSLocalizedString(@"request_coins","");
    self.hoursHeading.text = NSLocalizedString(@"request_hours","");
    self.messageHeading.text = NSLocalizedString(@"request_message","");
    
    if (IS_IPAD) {
        self.heightConstraint.constant = 1600.0;
    }
    
}

- (void) viewDidLayoutSubviews {
    [self updateAddress];
}

- (void) viewWillAppear:(BOOL)animated {
    if ([ViewUtils screenHasNotch]) {
        self.topConstraint.constant = 50.0f;
    }
}


- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (IBAction)cancel:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)tapToCopy:(id)sender {
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    pasteboard.string = self.selectedAddress;
    
    __block UIColor* current = self.address.backgroundColor;
    
    [UIView animateWithDuration:0.5f animations:^{
        self.address.backgroundColor = [[UIColor grayColor] colorWithAlphaComponent:0.3];
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.5f delay: 0.25 options: UIViewAnimationOptionPreferredFramesPerSecondDefault animations:^{
            self.address.backgroundColor = current;
        } completion:nil];
    }];
}

- (IBAction)chooseAddress:(id)sender {
    // sort addresses
    NSArray* addrArr = [self.wallet.addressMap.allValues sortedArrayUsingComparator:^NSComparisonResult(id a, id b) {
        NSInteger first = ((Address*)a).index;
        NSInteger second = ((Address*)b).index;
        return first > second;
    }];
    
    
    UIAlertController* alert = [UIAlertController
                                alertControllerWithTitle:nil
                                message:nil
                                preferredStyle:UIAlertControllerStyleActionSheet];
    
    for (Address* addr in addrArr) {
        UIAlertAction* newButton = [UIAlertAction
                                    actionWithTitle:addr.address
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        DBGLOG(@"choose address %@",addr);
                                        self.selectedAddress = addr.address;
                                        [self updateAddress];
                                    }];
        
        [alert addAction:newButton];
    }
    
    [alert setModalPresentationStyle:UIModalPresentationPopover];
    alert.view.tintColor = [UIColor darkGrayColor];
    
    UIPopoverPresentationController *popPresenter = [alert popoverPresentationController];
    popPresenter.sourceView = self.view;
    popPresenter.sourceRect = ((UIView*) sender).frame;
    
    [self presentViewController:alert animated:YES completion:nil];
    
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (void) updateAddress {
    [self.address setTitle:self.selectedAddress forState:UIControlStateNormal];
    [self updateQrData];
}

- (void) updateQrData {
    
    // amount : max 13 digits
    NSString* amount = self.requestCoins.text;
    if (amount != nil && amount.length > 13) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Validation",@"") body:NSLocalizedString(@"request_coins_length",@"") button:NSLocalizedString(@"OK",@"")];
        self.qr.image = [UIImage imageNamed:@"alert_red_60"];
        self.qrData.text = NSLocalizedString(@"request_encode_error",@"");
        return;
    }
    // hours : max 9 digits
    NSString* hours = self.requestHours.text;
    if (hours != nil && hours.length > 9) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Validation",@"") body:NSLocalizedString(@"request_hours_length",@"") button:NSLocalizedString(@"OK",@"")];
        self.qr.image = [UIImage imageNamed:@"alert_red_60"];
        self.qrData.text = NSLocalizedString(@"request_encode_error",@"");
        return;
    }
    // message : max 32 digits
    NSString* message = self.requestMessage.text;
    if (message != nil && message.length > 32) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Validation",@"") body:NSLocalizedString(@"request_message_length",@"") button:NSLocalizedString(@"OK",@"")];
        self.qr.image = [UIImage imageNamed:@"alert_red_60"];
        self.qrData.text = NSLocalizedString(@"request_encode_error",@"");
        return;
    }
    
    NSString* bip21Url = [Bip21 buildSkycoinBip21UrlForAddress:self.selectedAddress withAmount:amount withHours:hours andLabel:nil andMessage:message];
    
    self.qr.image = [ViewUtils createQRForString:bip21Url forSize: self.qr.frame.size];
    
    self.qrData.text = bip21Url;
}

- (IBAction)updateQR:(id)sender {
    // button clicked
    [self updateQrData];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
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
