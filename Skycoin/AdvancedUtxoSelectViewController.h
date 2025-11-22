//
//  AdvancedUtxoSelectViewController.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-09.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Model/Utxo.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdvancedUtxoSelectViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, weak) IBOutlet UILabel* infoText;
@property (nonatomic, weak) IBOutlet NSLayoutConstraint* topHeadingConstraint;

@property (nonatomic, weak) IBOutlet UILabel* totalSkyHeading;
@property (nonatomic, weak) IBOutlet UILabel* totalHoursHeading;
@property (nonatomic, weak) IBOutlet UILabel* totalSky;
@property (nonatomic, weak) IBOutlet UILabel* totalHours;

@property (nonatomic, weak) IBOutlet UILabel* hoursBurnedHeading;
@property (nonatomic, weak) IBOutlet UILabel* hoursToSendHeading;
@property (nonatomic, weak) IBOutlet UILabel* hoursBurned;
@property (nonatomic, weak) IBOutlet UILabel* hoursToSend;

@property (nonatomic, weak) IBOutlet UIButton* backButton;
@property (nonatomic, weak) IBOutlet UIButton* nextButton;

@property (nonatomic, weak) IBOutlet UITableView* tableView;
@property (nonatomic, weak) IBOutlet UIView* scrollContainer;

@property (nonatomic, weak) IBOutlet UIView* upperContainer;

@property (nonatomic, weak) IBOutlet NSLayoutConstraint* tableHeightConstraint;
@property (nonatomic, weak) IBOutlet NSLayoutConstraint* scrollContainerConstraint;

@property (nonatomic, strong) NSMutableArray<Utxo*>* allUtxos;

- (IBAction)cancel:(id)sender;
- (IBAction)next:(id)sender;


@end

NS_ASSUME_NONNULL_END
