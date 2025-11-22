//
//  TransactionsCell.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-25.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface TransactionsCell : UITableViewCell

@property (nonatomic, weak) IBOutlet UIImageView* icon;
@property (nonatomic, weak) IBOutlet UILabel* heading;
@property (nonatomic, weak) IBOutlet UILabel* date;
@property (nonatomic, weak) IBOutlet UILabel* addrLabel;
@property (nonatomic, weak) IBOutlet UILabel* skyLabel;
@property (nonatomic, weak) IBOutlet UILabel* fiatLabel;
@property (nonatomic, weak) IBOutlet UILabel* hoursLabel;
@property (nonatomic, weak) IBOutlet UIImageView* burnIcon;
@property (nonatomic, weak) IBOutlet UILabel* burnLabel;

@end
