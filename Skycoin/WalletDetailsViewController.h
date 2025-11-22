//
//  WalletDetailsViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-16.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Model/Wallet.h"
#import "BaseViewController.h"

@interface WalletDetailsViewController : BaseViewController <UITableViewDelegate, UITableViewDataSource> {
    BOOL isReloading;
}

@property (nonatomic, strong) Wallet* wallet;
@property (nonatomic, weak) IBOutlet UILabel* walletBalanceSkyLabel;
@property (nonatomic, weak) IBOutlet UILabel* walletBalanceHoursLabel;
@property (nonatomic, weak) IBOutlet UILabel* walletBalanceFiatLabel;
@property (nonatomic, weak) IBOutlet UIButton* sendButton;
@property (nonatomic, weak) IBOutlet UIButton* receiveButton;
@property (nonatomic, weak) IBOutlet UIView* balanceView;
@property (nonatomic, weak) IBOutlet UITableView* transactionsTable;
@property (nonatomic, strong) NSMutableArray* transactions;
@property (nonatomic, strong) UIView* emptyView;
@property (nonatomic, strong) UILabel* emptyLabel;
@property (nonatomic, weak) IBOutlet UIActivityIndicatorView* loader;
@property (nonatomic, weak) IBOutlet UILabel* addressInfo;
@property (nonatomic, weak) IBOutlet UIButton* addressButton;
@property (nonatomic, strong) UIView* headerView;
@property (nonatomic, strong) UIRefreshControl* refresh;
@property (nonatomic, assign) BOOL showFullBalance;

- (IBAction)send:(id)sender;
- (IBAction)receive:(id)sender;
- (IBAction)deleteWallet:(id)sender;
- (IBAction)showSeed:(id)sender;
- (IBAction)manageAddresses:(id)sender;

@end
