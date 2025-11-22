//
//  AdvAddressCell.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-10.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdvAddressCell : UITableViewCell

@property (nonatomic, weak) IBOutlet UILabel* addrLabel;
@property (nonatomic, weak) IBOutlet UILabel* coinsLabel;
@property (nonatomic, weak) IBOutlet UILabel* hoursLabel;

@end

NS_ASSUME_NONNULL_END
