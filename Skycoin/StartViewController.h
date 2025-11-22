//
//  ViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-14.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BaseViewController.h"

@interface StartViewController : BaseViewController <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, weak) IBOutlet UITableView* walletTable;
@property (nonatomic, strong) NSMutableArray* wallets;
@property (nonatomic, strong) UIRefreshControl* refresh;
@property (nonatomic, strong) UIView* emptyView;
@property (nonatomic, weak) IBOutlet UIView* blueView;
@property (nonatomic, strong) UILabel* emptyLabel;
@property (nonatomic, weak) IBOutlet UILabel* balLabel;
@property (nonatomic, weak) IBOutlet UILabel* hoursLabel;
@property (nonatomic, weak) IBOutlet UILabel* fiatLabel;
@property (nonatomic, strong) UIView* tableHeader;
@property (nonatomic, assign) BOOL showFullBalance;


- (IBAction)createNew:(id)sender;

@end

