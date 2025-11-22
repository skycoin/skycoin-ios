//
//  ReceiveViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-18.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Model/Wallet.h"
#import "BaseViewController.h"

@interface ReceiveViewController : BaseViewController <UITextViewDelegate>

- (IBAction)cancel:(id)sender;
- (IBAction)tapToCopy:(id)sender;
- (IBAction)chooseAddress:(id)sender;
- (IBAction)updateQR:(id)sender;

@property (weak, nonatomic) Wallet* wallet;
@property (weak, nonatomic) IBOutlet UILabel* walletName;
@property (weak, nonatomic) IBOutlet UILabel* walletHeading;
@property (weak, nonatomic) IBOutlet UILabel* addressHeading;
@property (weak, nonatomic) IBOutlet UIButton* address;
@property (weak, nonatomic) IBOutlet UIImageView* qr;
@property (weak, nonatomic) IBOutlet UIButton* cancelButton;
@property (weak, nonatomic) IBOutlet UIButton* updateButton;
@property (weak, nonatomic) IBOutlet UIView* upperContainer;
@property (weak, nonatomic) IBOutlet UIView* upperHeader;
@property (strong, nonatomic) NSString* selectedAddress;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint* topConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint* heightConstraint;

@property (weak, nonatomic) IBOutlet UILabel* qrDataLabel;
@property (weak, nonatomic) IBOutlet UILabel* coinsHeading;
@property (weak, nonatomic) IBOutlet UILabel* hoursHeading;
@property (weak, nonatomic) IBOutlet UILabel* messageHeading;
@property (weak, nonatomic) IBOutlet UITextField* requestCoins;
@property (weak, nonatomic) IBOutlet UITextField* requestHours;
@property (weak, nonatomic) IBOutlet UITextField* requestMessage;

@property (weak, nonatomic) IBOutlet UILabel* qrData;


@end
