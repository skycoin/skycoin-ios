//
//  SendViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-18.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "SendViewController.h"
#import "Config/Defines.h"
#import "Wallet/WalletManager.h"
#import "Utils/Alerts.h"
#import "Utils/AppSecurity.h"
#import "Utils/ViewUtils.h"
#import "WalletUtils.h"
#import "MBProgressHUD.h"
#import "Network/SkyService.h"
#import "Utils/Preferences.h"
#import "AdvancedAddressSelectViewController.h"
#import "Utils/SQLiteUtils.h"
#import "Utils/Bip21.h"
#import "AppDelegate.h"

@interface SendViewController ()

@end

@implementation SendViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.qrButton.layer.borderWidth = 1.0f;
    self.qrButton.layer.borderColor = [UIColor blackColor].CGColor;
    
    self.allWallets = [NSMutableArray new];
    
    mIsScaning = NO;
    
    if (IS_IPAD) {
        self.heightConstraint.constant = 1300;
    }
    
    CAGradientLayer* gradient = [CAGradientLayer layer];
    gradient.frame = self.sendButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.sendButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.sendButton];
    [self.sendButton.layer insertSublayer:gradient below: self.sendButton.imageView.layer];
    [self.sendButton setTitle:NSLocalizedString(@"Send","") forState:UIControlStateNormal];
    
    [ViewUtils setShadowOnView:self.cancelButton];
    self.cancelButton.layer.cornerRadius = self.cancelButton.frame.size.height / 2.0;
    [self.cancelButton setTitle:NSLocalizedString(@"Cancel","") forState:UIControlStateNormal];
    
    
    gradient = [CAGradientLayer layer];
    gradient.frame = self.advancedSendButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.advancedSendButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.advancedSendButton];
    [self.advancedSendButton.layer insertSublayer:gradient below: self.advancedSendButton.imageView.layer];
    [self.advancedSendButton setTitle:NSLocalizedString(@"Advanced Send","") forState:UIControlStateNormal];
    
    self.destAddr.text = self.preSetDest;
        
}

- (void) updateWallets {
    self.walletBalance.enabled = NO;
    self.sendButton.enabled = NO;
    
    [WalletManager getAllWalletsWithCallback:^(NSArray *result, NSError *error) {
        self.walletBalance.enabled = YES;
        self.sendButton.enabled = YES;
        DBGLOG(@"got final updated wallet error: %@, list %@",error, result);
        if (error != nil) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                body:error.localizedDescription button:NSLocalizedString(@"OK", @"")];
            self.walletBalance.enabled = NO;
        }
        
        [self.allWallets removeAllObjects];
        [self.allWallets addObjectsFromArray: result];
        if (self.allWallets == nil || self.allWallets.count == 0) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                body:NSLocalizedString(@"no_wallets_error", @"") button:NSLocalizedString(@"OK", @"")];
            self.walletBalance.enabled = NO;
        }
        
        [self populateWalletData];
        
    }];
}

- (void) populateWalletData {
    
    if (self.wallet != nil) {
        // search for updated wallet
        for (Wallet* w in self.allWallets) {
            if ([w.walletId isEqualToString:self.wallet.walletId]) {
                self.wallet = w;
                break;
            }
        }
    } else if (self.allWallets != nil && self.allWallets.count > 0) {
        self.wallet = self.allWallets[0]; // just pick first wallet
    }
    
    NSAttributedString* title = [self buildStringForWallet:self.wallet];
    
    [self.walletBalance setAttributedTitle: title forState:UIControlStateNormal];
    
    [self checkPending];
}

- (NSMutableAttributedString*) buildStringForWallet: (Wallet*) wallet {
    NSString* valueStr = [NSString stringWithFormat:@"%@ %@",[WalletUtils formatDecimalWithSuffix:(wallet.totDroplets / 1000000.0) useCompact:YES], NSLocalizedString(@"Currency short name",@"")];
    
    NSString* baseString = [NSString stringWithFormat:@"%@ - %@", wallet.walletName, valueStr];
    
    NSMutableAttributedString* coloredString = [[NSMutableAttributedString alloc] initWithString:baseString];
    NSRange range = [baseString rangeOfString: valueStr];
    
    UIColor* valueColor = [UIColor colorWithRed:(float)0x21/(float)0xff green:(float)0xc4/(float)0xff blue:(float)0xfc/(float)0xff alpha:1.0f];
    
    [coloredString addAttribute:NSForegroundColorAttributeName
                          value:valueColor
                          range:range];
    
    return coloredString;
}

- (void) checkPending {
    NSURL* pending = self.pendingSendRequest;
    self.pendingSendRequest = nil;
    
    if (pending != nil) {
        [self handlePendingRequest: pending];
    }
}

- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void) handlePendingRequest: (NSURL*) pending {
    DBGLOG(@"handling pending %@",pending);
    
    NSString* urlStr = pending.absoluteString;
    
    NSDictionary* data = [Bip21 parseSkycoinBip21UrlStr: urlStr];
    if (data == nil || data[BIP21_INVALID] != nil) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"") body:NSLocalizedString(@"bad qr url",@"") button:NSLocalizedString(@"OK",@"")];
        return;
    }
    NSString* addr = [Bip21 getAddressFromBip21Data:data];
    NSString* amount = [Bip21 getAmountFromBip21Data:data];
    NSString* message = [Bip21 getMessageFromBip21Data:data];
    
    // these are not supposed to be validation, but protection from overflow issues
    // by having at least some kind of max length
    if (addr != nil && addr.length > 50) {
        addr = [addr substringToIndex:50];
    }
    if (amount != nil && amount.length > 15) {
        amount = [amount substringToIndex:15];
    }
    if (message != nil && message.length > 100) {
        message = [message substringToIndex:100];
    }
    
    self.destAddr.text = addr;
    self.amount.text = amount;
    self.notesField.text = message;
    
}

- (IBAction)walletChange:(id)sender {
    UIAlertController* alert = [UIAlertController
                                alertControllerWithTitle:NSLocalizedString(@"select_wallet", @"")
                                message:nil
                                preferredStyle:UIAlertControllerStyleActionSheet];
    
    for (Wallet* w in self.allWallets) {
        NSAttributedString* title = [self buildStringForWallet: w];
        UIAlertAction* newButton = [UIAlertAction
                                    actionWithTitle:title.string
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        DBGLOG(@"choose wallet %@",title);
                                        self.wallet = w;
                                        [self populateWalletData];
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

- (IBAction)send:(id)sender {
    __block NSString* skyToSendStr = self.amount.text;
    if (skyToSendStr == nil || skyToSendStr.length == 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"You must provide an amount to send",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    double convStr = [skyToSendStr doubleValue];
    if (convStr == 0.0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"You must provide an amount to send",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    NSDecimalNumber* bigDec = [NSDecimalNumber decimalNumberWithString:skyToSendStr];
    if(bigDec == nil ) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"You must provide an amount to send",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    bigDec = [bigDec decimalNumberByMultiplyingBy:[NSDecimalNumber decimalNumberWithString:@"1000000"]];
    
    unsigned long skyDropletsToSend = bigDec.unsignedLongValue;
    if (skyDropletsToSend <= 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"The amount to send must be a number > 0",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    if (skyDropletsToSend > self.wallet.totDroplets) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"Not enough sky",@"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    if (self.wallet.totCalculatedCoinHours <= 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:@"Not enough hours" button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    NSString* sendToAddress = self.destAddr.text;
    if (sendToAddress == nil || sendToAddress.length == 0) {
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Send",@"") body:NSLocalizedString(@"No address given", @"") button:NSLocalizedString(@"OK", @"")];
        return;
    }
    
    [AppSecurity forceShowLockscreenForParent:self withCallback: ^(BOOL canceled) {
        if (canceled) {
            DBGLOG(@"pin code canceled. No send for you.");
            return;
        }
        DBGLOG(@"pin code correct. Horray!");
        
        DBGLOG(@"sending %lu to %@", skyDropletsToSend, sendToAddress);
        
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        
        // start send process by first querying server configuration
        [SkyService getNodeRules:^(NSURLSessionDataTask *task, id resultObject) {
            DBGLOG(@"got node rules: %@",resultObject);
            [MBProgressHUD hideHUDForView:self.view animated:YES];
            if (resultObject == nil) {
                [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                    body:NSLocalizedString(@"No node rules", @"") button:NSLocalizedString(@"OK", @"ok")];
                return;
            }
            
            NSDictionary* data = (NSDictionary*) resultObject;
            if (data[@"coinName"] != nil) {
                [Preferences setCoinName:data[@"coinName"]];
            }
            
            if (data[@"user_verify_transaction"] != nil) {
                NSDictionary* rules = data[@"user_verify_transaction"];
                int burn = ((NSNumber*) rules[@"burn_factor"]).intValue;
                DBGLOG(@"pinged node health burn %d",burn);
                [Preferences setBurnFactor:burn];
                
                int decimals = ((NSNumber*) rules[@"max_decimals"]).intValue;
                DBGLOG(@"pinged node health maxdecimals %d",decimals);
                [Preferences setMaxDecimals:decimals];
            } else {
                // 0.24 does not return any userVerifyTxRules so if all else is fine
                // but we dont get any we assume 0.24 and default to burn=2 and maxdec = 3
                //
                // TODO: we no longer support 0.24 so this should be removed
                if (data[@"version"] == nil ||
                    ((NSDictionary*)data[@"version"])[@"version"] == nil ||
                    [((NSString*)((NSDictionary*)data[@"version"])[@"version"]) hasPrefix:VERSION_24]) {
                    DBGLOG(@"no info but node is v0.24 so assume defaults");
                    [Preferences setBurnFactor:DEFAULT_BURN];
                    [Preferences setMaxDecimals:DEFAULT_MAX_DECIMALS];
                } else {
                    // this is only if we dont have userVerifyTxRules and version is not 0.24
                    // should never happen unless Node is a weird version
                    DBGLOG(@"got weird node rules, skipping Send");
                    [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                        body:NSLocalizedString(@"No node rules", @"") button:NSLocalizedString(@"OK", @"ok")];
                    return;
                }
            }
            
            // all data good, validate
            if ([WalletUtils validateDecimals: skyToSendStr maxDec: (int) [Preferences getMaxDecimals]]) {
                // all good, send!
                DBGLOG(@"all good, send!");
                [self doSend:sendToAddress ammount:skyDropletsToSend];
            } else {
                DBGLOG(@"invalid max dec %@",skyToSendStr);
                [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                    body:[NSString stringWithFormat:NSLocalizedString(@"too many decimals", @""), [Preferences getMaxDecimals]]  button:NSLocalizedString(@"OK", @"ok")];
                
            }
        } failure:^(NSURLSessionDataTask *task, NSError *error) {
            DBGLOG(@"failed to load node rules %@",error);
            [MBProgressHUD hideHUDForView:self.view animated:NO];
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                body:NSLocalizedString(@"No node rules", @"") button:NSLocalizedString(@"OK", @"ok")];
            
        }];
        
    }];
}

- (void) doSend: (NSString*) sendToAddress ammount: (unsigned long) skyDropletsToSend {
    [MBProgressHUD showHUDAddedTo:self.view animated:YES];
    [WalletManager send:self.wallet toDestination:sendToAddress withAmount:skyDropletsToSend burn: (int)[Preferences getBurnFactor] withCallback:^(NSString* res, NSError *error, int code) {
        
        [MBProgressHUD hideHUDForView:self.view animated:YES];
        
        if (code == RES_NETWORK_ERROR) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                body:res button:NSLocalizedString(@"OK", @"ok")];
        } else if (code == RES_OK) {
            
            [SQLiteUtils insertTxNote:res withNote:self.notesField.text];
            
            [WalletManager updateSingleWallet:self.wallet.walletId withCallback:nil];
            
            UIAlertController* alert = [UIAlertController
                                        alertControllerWithTitle:NSLocalizedString(@"success", @"")
                                        message:[NSString stringWithFormat: @"TxID: %@",res]
                                        preferredStyle:UIAlertControllerStyleAlert];
            
            UIAlertAction* buttonCopy = [UIAlertAction
                                         actionWithTitle:NSLocalizedString(@"copy txid", @"")
                                         style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction * action) {
                                             UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
                                             pasteboard.string = res;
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
            
        } else if (code == RES_NO_ADDRESS_IN_WALLET_ERROR) {
            
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"") body:res button:NSLocalizedString(@"OK", @"ok")];
        } else if (code == RES_NOT_ENOUGH_COINS_ERROR) {
            
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"") body: res button:NSLocalizedString(@"OK", @"ok")];
        } else if (code == RES_BUILD_TRANSACTION_ERROR) {
            
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"") body:error.localizedDescription button:NSLocalizedString(@"OK", @"ok")];
            
        } else if (code == RES_TRANSACTION_SERVER_ERROR) {
            if (error != nil) {
                [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"") body:error.localizedDescription button:NSLocalizedString(@"OK", @"ok")];
            } else {
                [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"") body:NSLocalizedString(@"unknown server error",@"") button:NSLocalizedString(@"OK", @"ok")];
            }
        } else if (code == RES_FAILED_TO_FETCH_UTXO_ERROR) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"") body:NSLocalizedString(@"Could not get wallet info from network node", @"") button:NSLocalizedString(@"OK", @"")];
        }
        
    }];
}

- (void) viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if ([ViewUtils screenHasNotch]) {
        self.topConstraint.constant = 50.0f;
    }
    [self updateWallets];
}

- (IBAction)cancel:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void) viewWillDisappear:(BOOL)animated {
    [self stopQrScan];
}

- (IBAction)qr:(id)sender {
    if (mIsScaning) {
        [self stopQrScan];
        return;
    }
    
    NSError *error;
    AVCaptureDevice *captureDevice = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    AVCaptureDeviceInput *input = [AVCaptureDeviceInput deviceInputWithDevice:captureDevice error:&error];
    
    if (!input) {
        DBGLOG(@"%@", [error localizedDescription]);
        return;
    }
    mIsScaning = YES;
    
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
}

-(void)captureOutput:(AVCaptureOutput *)captureOutput didOutputMetadataObjects:(NSArray *)metadataObjects fromConnection:(AVCaptureConnection *)connection{
    if (metadataObjects != nil && [metadataObjects count] > 0) {
        AVMetadataMachineReadableCodeObject *metadataObj = [metadataObjects objectAtIndex:0];
        if ([[metadataObj type] isEqualToString:AVMetadataObjectTypeQRCode]) {
            NSString* fullStr = [metadataObj stringValue];
            
            NSDictionary* data = [Bip21 parseSkycoinBip21UrlStr: fullStr];
            if (data == nil || data[BIP21_INVALID] != nil) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if (data == nil) {
                            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"") body:NSLocalizedString(@"bad qr url",@"") button:NSLocalizedString(@"OK",@"")];
                        } else if (data[BIP21_INVALID] != nil) {
                            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Warning",@"") body:NSLocalizedString(@"invalid qr url",@"") button:NSLocalizedString(@"OK",@"")];
                            NSString* addr = data[BIP21_INVALID];
                            self.destAddr.text = addr;
                        }
                    });
                
                [self performSelectorOnMainThread:@selector(stopQrScan) withObject:nil waitUntilDone:NO];
                return;
            }
            NSString* addr = [Bip21 getAddressFromBip21Data:data];
            NSString* message = [Bip21 getMessageFromBip21Data:data];
            NSString* amount = [Bip21 getAmountFromBip21Data:data];
            
            [self.destAddr performSelectorOnMainThread:@selector(setText:) withObject: addr waitUntilDone:NO];
            [self.amount performSelectorOnMainThread:@selector(setText:) withObject: amount waitUntilDone:NO];
            [self.notesField performSelectorOnMainThread:@selector(setText:) withObject: message waitUntilDone:NO];
            
            [self performSelectorOnMainThread:@selector(stopQrScan) withObject:nil waitUntilDone:NO];
        }
    }
}

- (void) stopQrScan {
    if (self.captureSession != nil) {
        [self.captureSession stopRunning];
        self.captureSession = nil;
    }
    
    if (self.videoPreviewLayer != nil) {
        [self.videoPreviewLayer removeFromSuperlayer];
        self.videoPreviewLayer = nil;
    }
    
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

-(BOOL) textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    return YES;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)advancedSend:(id)sender {
    [self dismissViewControllerAnimated:NO completion:nil];
    AdvancedAddressSelectViewController* vc = [self.storyboard instantiateViewControllerWithIdentifier:@"advanced_send"];
    vc.wallet = self.wallet;
    [self.presentingViewController presentViewController:vc animated:YES completion:nil];
}

#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
/*- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
    DBGLOG(@"segue %@",segue.identifier);
    if ([segue.identifier isEqualToString:@"send_to_advanced"]) {
        
    }
}*/


@end
