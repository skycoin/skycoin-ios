//
//  AdvancedAddressSelectViewController.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-09.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Model/Wallet.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdvancedAddressSelectViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, weak) IBOutlet UILabel* infoText;

@property (nonatomic, weak) IBOutlet UILabel* selectedSkyHeading;
@property (nonatomic, weak) IBOutlet UILabel* selectedHoursHeading;
@property (nonatomic, weak) IBOutlet UILabel* selectedSky;
@property (nonatomic, weak) IBOutlet UILabel* selectedHours;

@property (nonatomic, weak) IBOutlet UIButton* cancelButton;
@property (nonatomic, weak) IBOutlet UIButton* nextButton;

@property (nonatomic, weak) IBOutlet UIView* scrollContainer;
@property (nonatomic, weak) IBOutlet UIView* upperBackground;

@property (nonatomic, weak) IBOutlet UITableView* tableView;
@property (nonatomic, weak) IBOutlet NSLayoutConstraint* topHeadingConstraint;
@property (nonatomic, weak) IBOutlet NSLayoutConstraint* tableHeightConstraint;
@property (nonatomic, weak) IBOutlet NSLayoutConstraint* scrollContainerConstraint;

@property (nonatomic, strong) Wallet* wallet;

// these are just for displaying ALL addresses in wallet. The selected addresses are
// in the parent UIPageViewController
@property (nonatomic, strong) NSMutableArray<NSDictionary*>* addresses;

- (IBAction)cancel:(id)sender;
- (IBAction)next:(id)sender;

@end


NS_ASSUME_NONNULL_END
