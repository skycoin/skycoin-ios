//
//  AddressDetailsViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-04-05.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Model/Wallet.h"

@interface AddressDetailsViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) Wallet* wallet;
@property (nonatomic, weak) IBOutlet UILabel* walletLabel;
@property (nonatomic, weak) IBOutlet UITableView* addressTable;
@property (nonatomic, weak) IBOutlet UIButton* addAddress;
@property (nonatomic, weak) IBOutlet UIButton* close;
@property (nonatomic, weak) IBOutlet UIView* topView;
@property (nonatomic, strong) UIView* tableHeader;
@property (nonatomic, strong) UIView* outerQrContainer;

- (IBAction) addAddressPressed: (id) sender;
- (IBAction) closePressed: (id) sender;

@end
