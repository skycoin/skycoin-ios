//
//  SendViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-18.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Model/Wallet.h"
#import <AVFoundation/AVFoundation.h>
#import "BaseViewController.h"

@interface SendViewController : BaseViewController <UITextFieldDelegate, AVCaptureMetadataOutputObjectsDelegate> {
    
    BOOL mIsScaning;
    
}

- (IBAction)advancedSend:(id)sender;
- (IBAction)send:(id)sender;
- (IBAction)cancel:(id)sender;
- (IBAction)qr:(id)sender;
- (IBAction)walletChange:(id)sender;

@property (nonatomic, strong) AVCaptureSession* captureSession;
@property (nonatomic, strong) AVCaptureVideoPreviewLayer* videoPreviewLayer;
@property (weak, nonatomic) IBOutlet UIView* qrPreview;
@property (strong, nonatomic) Wallet* wallet;
@property (strong, nonatomic) NSMutableArray<Wallet*>* allWallets;
@property (weak, nonatomic) IBOutlet UITextField* amount;
@property (weak, nonatomic) IBOutlet UITextField* destAddr;
@property (weak, nonatomic) IBOutlet UILabel* walletLabel;
@property (weak, nonatomic) IBOutlet UIButton* sendButton;
@property (weak, nonatomic) IBOutlet UIButton* advancedSendButton;
@property (weak, nonatomic) IBOutlet UIButton* cancelButton;
@property (weak, nonatomic) IBOutlet UIButton* qrButton;
@property (weak, nonatomic) IBOutlet UIView* upperContainer;
@property (weak, nonatomic) IBOutlet UIView* headerContainer;
@property (weak, nonatomic) IBOutlet UIButton* walletBalance;
@property (weak, nonatomic) IBOutlet UILabel* amountLabel;
@property (weak, nonatomic) IBOutlet UILabel* sendToLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint* topConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint* heightConstraint;
@property (nonatomic, weak) IBOutlet UITextField* notesField;
@property (nonatomic, strong) NSURL* pendingSendRequest;

@property (weak, nonatomic) NSString* preSetDest;

@end
