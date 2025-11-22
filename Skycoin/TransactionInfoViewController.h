//
//  TransactionInfoViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-30.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Wallet.h"

@interface TransactionInfoViewController : UIViewController

@property (nonatomic, strong) NSDictionary* transaction;
@property (nonatomic, strong) Wallet* wallet;

@property (nonatomic, weak) IBOutlet UIView* container;
@property (nonatomic, weak) IBOutlet UIView* headerContainer;
@property (nonatomic, weak) IBOutlet UILabel* headingLabel;
@property (nonatomic, weak) IBOutlet UIButton* closeButton;

@property (nonatomic, weak) IBOutlet UILabel* txidLabel;

@property (nonatomic, weak) IBOutlet UIImageView* sendIcon;
@property (nonatomic, weak) IBOutlet UILabel* amountLabel;
@property (nonatomic, weak) IBOutlet UILabel* fiatLabel;
@property (nonatomic, weak) IBOutlet UILabel* hoursLabel;
@property (nonatomic, weak) IBOutlet UIImageView* burnIcon;
@property (nonatomic, weak) IBOutlet UILabel* burnLabel;
@property (nonatomic, weak) IBOutlet UIImageView* checkmark;
@property (nonatomic, weak) IBOutlet NSLayoutConstraint* checkMarkConstraint;

@property (nonatomic, weak) IBOutlet UILabel* dateLabel;
@property (nonatomic, weak) IBOutlet UILabel* statusLabel;
@property (nonatomic, weak) IBOutlet UILabel* fromLabel;
@property (nonatomic, weak) IBOutlet UILabel* toLabel;
@property (nonatomic, weak) IBOutlet UILabel* noteLabel;
@property (nonatomic, weak) IBOutlet UIButton* sendAgainButton;

- (IBAction)close:(id)sender;
- (IBAction)sendAgain:(id)sender;

@end
