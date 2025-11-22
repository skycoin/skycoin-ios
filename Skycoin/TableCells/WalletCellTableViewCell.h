//
//  WalletCellTableViewCell.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-15.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface WalletCellTableViewCell : UITableViewCell

@property (nonatomic, weak) IBOutlet UILabel* walletName;
@property (nonatomic, weak) IBOutlet UILabel* coins;
@property (nonatomic, weak) IBOutlet UILabel* hours;
@property (nonatomic, weak) IBOutlet UIImageView* chevron;

@end
