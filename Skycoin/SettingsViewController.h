//
//  SettingsViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-20.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BaseViewController.h"
#import "TOPasscodeSettingsViewController.h"

@interface SettingsViewController : BaseViewController <TOPasscodeSettingsViewControllerDelegate, UITextFieldDelegate>

@property (nonatomic, weak) IBOutlet UITextField* nodeText;
@property (nonatomic, weak) IBOutlet UIButton* saveButton;
@property (nonatomic, weak) IBOutlet UIButton* resetBackendButton;
@property (nonatomic, weak) IBOutlet UIButton* testNodeButton;
@property (nonatomic, weak) IBOutlet UIButton* changePin;
@property (nonatomic, weak) IBOutlet UIButton* cancelButton;
@property (nonatomic, weak) IBOutlet UILabel* versionLabel;
@property (nonatomic, weak) IBOutlet UILabel* nodeVersionLabel;
@property (nonatomic, weak) IBOutlet UILabel* dbVersionLabel;
@property (nonatomic, weak) IBOutlet UIView* nodeInfoContainer;
@property (nonatomic, weak) IBOutlet UIActivityIndicatorView* loadingSpinner;

@property (nonatomic, weak) IBOutlet UILabel* coinLabel;
@property (nonatomic, weak) IBOutlet UILabel* realVersionLabel;
@property (nonatomic, weak) IBOutlet UILabel* burnLabel;



- (IBAction)save:(id)sender;
- (IBAction)resetBackend:(id)sender;
- (IBAction)changePin:(id)sender;
- (IBAction)cancel:(id)sender;
- (IBAction)testNode:(id)sender;

@end
