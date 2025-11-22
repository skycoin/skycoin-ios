//
//  WelcomeViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-27.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "TOPasscodeSettingsViewController.h"
#import "BEMCheckBox.h"

@interface WelcomeViewController : UIViewController <TOPasscodeSettingsViewControllerDelegate,BEMCheckBoxDelegate>

@property (nonatomic, weak) IBOutlet UILabel* headingLabel;
@property (nonatomic, weak) IBOutlet UILabel* messageLabel;
@property (nonatomic, weak) IBOutlet UILabel* checkboxLabel;
@property (nonatomic, weak) IBOutlet BEMCheckBox* checkBox;


@end
