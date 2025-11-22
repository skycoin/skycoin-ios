//
//  AdvancedUtxoCell.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-15.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdvancedUtxoCell : UITableViewCell

@property (nonatomic, weak) IBOutlet UILabel* addrLabel;
@property (nonatomic, weak) IBOutlet UILabel* coinsLabel;
@property (nonatomic, weak) IBOutlet UILabel* hoursLabel;
@property (nonatomic, weak) IBOutlet UILabel* coins;
@property (nonatomic, weak) IBOutlet UILabel* hours;



@end

NS_ASSUME_NONNULL_END
