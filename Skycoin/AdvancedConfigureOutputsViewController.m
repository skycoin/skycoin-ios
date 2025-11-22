//
//  AdvancedConfigureOutputsViewController.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-09.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "AdvancedConfigureOutputsViewController.h"
#import "Config/Defines.h"
#import "AdvancedSendPageViewController.h"
#import "Utils/ViewUtils.h"
#import "Utils/Preferences.h"
#import "Utils/Alerts.h"
#import "Utils/AppSecurity.h"
#import "MBProgressHUD.h"
#import "Wallet/WalletUtils.h"
#import "Wallet/WalletManager.h"
#import "Utils/SQLiteUtils.h"
#import "Utils/Bip21.h"

@interface AdvancedConfigureOutputsViewController ()

@end

@implementation AdvancedConfigureOutputsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.view.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    [self.view.layer insertSublayer:gradient atIndex:0];
    
    self.upperContainer.layer.cornerRadius = CORNER_RADIUS;
    
    baseHeight = self.scrollContainerHeightConstraint.constant;
    
    [ViewUtils setShadowOnView:self.backButton];
    self.backButton.layer.cornerRadius = self.backButton.frame.size.height / 2.0;
    [self.backButton setTitle:NSLocalizedString(@"Back","") forState:UIControlStateNormal];
    
    gradient = [CAGradientLayer layer];
    gradient.frame = self.sendButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.sendButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.sendButton];
    [self.sendButton.layer insertSublayer:gradient below: self.sendButton.imageView.layer];
    [self.sendButton setTitle:NSLocalizedString(@"Send","") forState:UIControlStateNormal];
    
    [ViewUtils setCustomLineSpacing:8 onLabel:self.infoText forString:NSLocalizedString(@"advanced step3", @"")];
    
    [self.coinsField addTarget:self
                  action:@selector(textFieldDidChange:)
        forControlEvents:UIControlEventEditingChanged];
    
    AdvancedSendPageViewController* parent = (AdvancedSendPageViewController*) self.parentViewController;
    
    // default to first wallet address for change
    for (Address* addr in parent.wallet.addressMap.allValues) {
        changeAddress = addr.address;
        if (addr.index == 0) {
            break; // for future safety if we can hide addresses, we might never find index 0, we will always have something...
        }
    }
}

- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    self.maxSky.text = @"0";
    self.maxHours.text = @"0";
    DBGLOG(@"viewdidappear, updating labels");
    [self updateLabels];
    [self updateQrButton];
    
}

- (void)textFieldDidChange:(UITextField*) textField {
    
    self.fiatLabel.text = @"";
    
    NSString* coinsStr = textField.text;
    if (coinsStr != nil && coinsStr.doubleValue > 0) {
        double input = coinsStr.doubleValue;
        float ratio = [Preferences getSkycoinFiatPrice];
        if (ratio <= 0) {
            self.fiatLabel.text = @"?";
        } else {
            if (input >= 0) {
                self.fiatLabel.text = [NSString stringWithFormat:@"$%@",[WalletUtils formatDecimalWithSuffix:input * ratio useCompact:NO]];
            }
        }
    }
}


- (void) updateLabels {
    AdvancedSendPageViewController* parent = (AdvancedSendPageViewController*) self.parentViewController;
    
    dropletsPool = 0;
    hoursPool = 0;
    
    for (Utxo* data in parent.selectedUtxos) {
        
        dropletsPool += data.coins;
        hoursPool += data.calcHours;
    }
    
    long burn = [Preferences getBurnFactor];
    self.maxSky.text = [NSString stringWithFormat:@"%.3f",dropletsPool/1000000.0];
    unsigned long hoursToBurn = (long) ceil(hoursPool / (double)burn);
    hoursPool -= hoursToBurn;
    self.maxHours.text = [NSString stringWithFormat:@"%lu",hoursPool];
    
    [self.changeButton setTitle:changeAddress forState:UIControlStateNormal];
}


- (IBAction) back: (id) sender {
    [self stopQrScan];
    AdvancedSendPageViewController* pc = (AdvancedSendPageViewController*) self.parentViewController;
    [pc backFromConfig];
}
- (IBAction) send: (id) sender {
    __block NSString* skyToSendStr = self.coinsField.text;
    if (skyToSendStr == nil || skyToSendStr.length == 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"You must provide an amount to send",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    double convStr = [skyToSendStr doubleValue];
    if (convStr <= 0.0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"You must provide an amount to send",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    NSDecimalNumber* bigDec = [NSDecimalNumber decimalNumberWithString:skyToSendStr];
    if(bigDec == nil ) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"You must provide an amount to send",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    if(![WalletUtils validateDecimals:skyToSendStr maxDec:[Preferences getMaxDecimals]]) {
        DBGLOG(@"invalid max dec %@",skyToSendStr);
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                            body:[NSString stringWithFormat:NSLocalizedString(@"too many decimals", @""), [Preferences getMaxDecimals]]  button:NSLocalizedString(@"OK", @"ok")];
        return;
    }
    
    bigDec = [bigDec decimalNumberByMultiplyingBy:[NSDecimalNumber decimalNumberWithString:@"1000000"]];
    
    unsigned long skyDropletsToSend = bigDec.unsignedLongValue;
    if (skyDropletsToSend <= 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"The amount to send must be a number > 0",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    if (skyDropletsToSend > dropletsPool) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"Not enough sky",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    if (hoursPool <= 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"Not enough hours",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    NSString* sendToAddress = self.addressField.text;
    if (sendToAddress == nil || sendToAddress.length == 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"No address given", @"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    NSString* hoursToSendStr = self.hoursField.text;
    if (hoursToSendStr == nil || hoursToSendStr.length == 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:[NSString stringWithFormat:NSLocalizedString(@"invalid hours",@""), hoursPool]  button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    NSNumberFormatter * numberFormatter = [[NSNumberFormatter alloc] init];
    NSNumber* number = [numberFormatter numberFromString:hoursToSendStr];
    if (number == nil) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:[NSString stringWithFormat:NSLocalizedString(@"invalid hours",@""), hoursPool]  button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    unsigned long hoursToSend = number.unsignedLongValue;
    if(hoursToSend < 0 || hoursToSend > hoursPool) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:[NSString stringWithFormat:NSLocalizedString(@"invalid hours",@""), hoursPool]  button:NSLocalizedString(@"OK", @"")];
        return;
    }
    // phew. hours number seems valid
    AdvancedSendPageViewController* parent = (AdvancedSendPageViewController*) self.parentViewController;
    if (hoursToSend == 0) {
        [Alerts showQuestionAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"zero hours are you sure",@"") yesButton:NSLocalizedString(@"Yes", @"") noButton:NSLocalizedString(@"No", @"") andCallback:^(BOOL wasYes) {
            if (wasYes) {
                [self attemptSendWithPin:skyDropletsToSend withHours:hoursToSend toAddress: sendToAddress overrideUtxos:parent.selectedUtxos withChangeAddress:self->changeAddress];
            }
        }];
        
        return;
    } else if (hoursToSend == hoursPool) {
        [Alerts showQuestionAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"all hours are you sure",@"") yesButton:NSLocalizedString(@"Yes", @"") noButton: NSLocalizedString(@"No", @"") andCallback:^(BOOL wasYes) {
            if (wasYes) {
                [self attemptSendWithPin:skyDropletsToSend withHours:hoursToSend toAddress: sendToAddress overrideUtxos:parent.selectedUtxos withChangeAddress:self->changeAddress];
            }
        }];
        return;
    } else {
        [self attemptSendWithPin:skyDropletsToSend withHours:hoursToSend toAddress: sendToAddress overrideUtxos:parent.selectedUtxos withChangeAddress:self->changeAddress];
    }
}

- (void) attemptSendWithPin: (unsigned long) skyDropletsToSend withHours: (unsigned long) hours toAddress: (NSString*) sendToAddress overrideUtxos: (NSArray<Utxo*>*) utxos withChangeAddress: (NSString*) changeAddress {
    [AppSecurity forceShowLockscreenForParent:self withCallback: ^(BOOL canceled) {
        if (canceled) {
            DBGLOG(@"pin code canceled. No send for you.");
            return;
        }
        DBGLOG(@"pin code correct. Horray!");
        
        DBGLOG(@"sending %lu droplets and %lu hours to %@", skyDropletsToSend,hours,sendToAddress);
        
        AdvancedSendPageViewController* parent = (AdvancedSendPageViewController*) self.parentViewController;
        
        [WalletManager advancedSend:parent.wallet withUxos:utxos toAddress:sendToAddress changeAddress:changeAddress withAmount:skyDropletsToSend hoursToSend:hours burn:[Preferences getBurnFactor] withCallback:^(NSString *result, NSError *error, int code) {
            DBGLOG(@"send complete. Result: %@, code: %d",result,code);
            if (code == RES_OK) {
                [SQLiteUtils insertTxNote:result withNote:self.notesField.text];
                
                [WalletManager updateSingleWallet:parent.wallet.walletId withCallback:nil];
                
                UIAlertController* alert = [UIAlertController
                                            alertControllerWithTitle:NSLocalizedString(@"success", @"")
                                            message:[NSString stringWithFormat: @"TxID: %@",result]
                                            preferredStyle:UIAlertControllerStyleAlert];
                
                UIAlertAction* buttonCopy = [UIAlertAction
                                             actionWithTitle:NSLocalizedString(@"copy txid", @"")
                                             style:UIAlertActionStyleDefault
                                             handler:^(UIAlertAction * action) {
                                                 UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
                                                 pasteboard.string = result;
                                                 [alert dismissViewControllerAnimated:YES completion:nil];
                                                 [self dismissViewControllerAnimated:YES completion:nil];
                                             }];
                
                UIAlertAction* buttonOk = [UIAlertAction
                                           actionWithTitle:NSLocalizedString(@"OK", @"ok")
                                           style:UIAlertActionStyleDefault
                                           handler:^(UIAlertAction * action) {
                                               [alert dismissViewControllerAnimated:YES completion:nil];
                                               [self dismissViewControllerAnimated:YES completion:nil];
                                           }];
                
                [alert addAction:buttonCopy];
                [alert addAction:buttonOk];
                
                [self presentViewController:alert animated:YES completion:nil];
            } else {
                // show error message
                [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"") body:error != nil ? [error localizedDescription] : NSLocalizedString(@"Network error",@"") button:NSLocalizedString(@"OK",@"")];
            }
        }];
        
    }];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (IBAction)chooseChange:(id)sender {
    
    AdvancedSendPageViewController* parent = (AdvancedSendPageViewController*) self.parentViewController;
    NSMutableArray* addresses = [[NSMutableArray alloc] initWithCapacity:parent.wallet.addressMap.allValues.count];
    
    for (Address* addr in parent.wallet.addressMap.allValues) {
        [addresses addObject:addr];
    }
    [addresses sortUsingComparator:^NSComparisonResult(id  _Nonnull obj1, id  _Nonnull obj2) {
        Address* ad1 = (Address*)obj1;
        Address* ad2 = (Address*)obj2;
        return ad1.index < ad2.index ? NSOrderedAscending : ad1.index > ad2.index ? NSOrderedDescending : NSOrderedSame;
    }];
    
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"choose change", nil) message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    if(actionSheet.popoverPresentationController != nil) {
        DBGLOG(@"is ipad with popovercontroller");
        actionSheet.popoverPresentationController.sourceView = sender;
    }
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Cancel",@"") style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
    }]];
    
    for (Address* ad in addresses) {
        [actionSheet addAction:[UIAlertAction actionWithTitle:ad.address style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            
            self->changeAddress = ad.address;
            [self updateLabels];
        }]];
    }
    // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
}

- (IBAction) qr: (id) sender {
    
    if (mIsScaning) {
        [self stopQrScan];
    } else {
        [self startQrScan];
    }
    
}

-(void)captureOutput:(AVCaptureOutput *)captureOutput didOutputMetadataObjects:(NSArray *)metadataObjects fromConnection:(AVCaptureConnection *)connection{
    if (metadataObjects != nil && [metadataObjects count] > 0) {
        AVMetadataMachineReadableCodeObject *metadataObj = [metadataObjects objectAtIndex:0];
        if ([[metadataObj type] isEqualToString:AVMetadataObjectTypeQRCode]) {
            NSString* fullStr = [metadataObj stringValue];
            NSURL* scannedUrl = [NSURL URLWithString:fullStr];
            
            NSDictionary* data = [Bip21 parseSkycoinBip21Url: scannedUrl];
            if (data == nil || data[BIP21_INVALID] != nil) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (data == nil) {
                        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"") body:NSLocalizedString(@"bad qr url",@"") button:NSLocalizedString(@"OK",@"")];
                    } else if (data[BIP21_INVALID] != nil) {
                        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Warning",@"") body:NSLocalizedString(@"invalid qr url",@"") button:NSLocalizedString(@"OK",@"")];
                        NSString* addr = data[BIP21_INVALID];
                        self.addressField.text = addr;
                    }
                });
                
                [self performSelectorOnMainThread:@selector(stopQrScan) withObject:nil waitUntilDone:NO];
                return;
            }
            NSString* addr = [Bip21 getAddressFromBip21Data:data];
            NSString* message = [Bip21 getMessageFromBip21Data:data];
            NSString* amount = [Bip21 getAmountFromBip21Data:data];
            NSString* hours = [Bip21 getHoursFromBip21Data:data];
            
            [self.addressField performSelectorOnMainThread:@selector(setText:) withObject: addr waitUntilDone:NO];
            [self.coinsField performSelectorOnMainThread:@selector(setText:) withObject: amount waitUntilDone:NO];
            [self.notesField performSelectorOnMainThread:@selector(setText:) withObject: message waitUntilDone:NO];
            [self.hoursField performSelectorOnMainThread:@selector(setText:) withObject: hours waitUntilDone:NO];
            
            [self performSelectorOnMainThread:@selector(stopQrScan) withObject:nil waitUntilDone:NO];
        }
    }
}

- (void) startQrScan {
    // animate view first, then turning on scanning
    
    self.view.userInteractionEnabled = YES;
    [UIView animateWithDuration:0.3 animations:^{
        self.qrPreviewHeightConstraint.constant = !self->mIsScaning ? self.qrPreview.frame.size.width : 0;
        self.scrollContainerHeightConstraint.constant = self->baseHeight + self.qrPreview.frame.size.width;
        [self.view layoutIfNeeded];
    } completion:^(BOOL finished) {
        self.view.userInteractionEnabled = YES;
        NSError *error;
        AVCaptureDevice *captureDevice = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
        AVCaptureDeviceInput *input = [AVCaptureDeviceInput deviceInputWithDevice:captureDevice error:&error];
        
        if (!input) {
            DBGLOG(@"%@", [error localizedDescription]);
            return;
        }
        self->mIsScaning = YES;
        
        self.captureSession = [[AVCaptureSession alloc] init];
        [self.captureSession addInput:input];
        
        AVCaptureMetadataOutput *captureMetadataOutput = [[AVCaptureMetadataOutput alloc] init];
        [self.captureSession addOutput:captureMetadataOutput];
        
        dispatch_queue_t dispatchQueue;
        dispatchQueue = dispatch_queue_create("qrQueue", NULL);
        [captureMetadataOutput setMetadataObjectsDelegate:self queue:dispatchQueue];
        [captureMetadataOutput setMetadataObjectTypes:[NSArray arrayWithObject:AVMetadataObjectTypeQRCode]];
        
        self.videoPreviewLayer = [[AVCaptureVideoPreviewLayer alloc] initWithSession:self.captureSession];
        [self.videoPreviewLayer setVideoGravity:AVLayerVideoGravityResizeAspectFill];
        [self.videoPreviewLayer setFrame:self.qrPreview.layer.bounds];
        [self.qrPreview.layer addSublayer:self.videoPreviewLayer];
        [self.captureSession startRunning];
        [self updateQrButton];
    }];
}

- (void) stopQrScan {
    // turning off scanning first, animate view afterwards
    if (self.captureSession != nil) {
        [self.captureSession stopRunning];
        self.captureSession = nil;
    }
    
    if (self.videoPreviewLayer != nil) {
        [self.videoPreviewLayer removeFromSuperlayer];
        self.videoPreviewLayer = nil;
    }
    
    [self.view layoutIfNeeded];
    self.view.userInteractionEnabled = NO;
    [UIView animateWithDuration:0.25 animations:^{
        self.qrPreviewHeightConstraint.constant = 0;
        self.scrollContainerHeightConstraint.constant = self->baseHeight;
        [self.view layoutIfNeeded];
    } completion:^(BOOL finished) {
        self.view.userInteractionEnabled = YES;
    }];
    
    mIsScaning = NO;
    [self updateQrButton];
}

- (void) updateQrButton {
    if (mIsScaning) {
        self.qrButton.backgroundColor = [UIColor greenColor];
    } else {
        self.qrButton.backgroundColor = [UIColor whiteColor];
    }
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
