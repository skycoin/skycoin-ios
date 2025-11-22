//
//  AddressTableViewCell.h
//  Wings
//
//  Created by Daniel Strand on 2018-04-05.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AddressTableViewCell : UITableViewCell

@property (nonatomic, weak) IBOutlet UILabel* address;
@property (nonatomic, weak) IBOutlet UILabel* sky;
@property (nonatomic, weak) IBOutlet UILabel* hours;
@property (nonatomic, weak) IBOutlet UILabel* index;

@end
