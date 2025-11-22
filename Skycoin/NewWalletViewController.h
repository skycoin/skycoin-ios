//
//  NewWalletViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-16.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BaseViewController.h"
#import "DGRunkeeperSwitch-Swift.h"

@interface NewWalletViewController : BaseViewController <UITextFieldDelegate,UITextViewDelegate>

- (IBAction)createNew:(id)sender;
- (IBAction)cancel:(id)sender;
- (IBAction)switcherChanged:(id)sender;

@property (nonatomic, weak) IBOutlet UILabel* nameLabel;
@property (nonatomic, weak) IBOutlet UITextField* nameText;

@property (nonatomic, weak) IBOutlet UILabel* seedLabel;
@property (nonatomic, weak) IBOutlet UITextView* seedText;

@property (nonatomic, weak) IBOutlet UILabel* confirmLabel;
@property (nonatomic, weak) IBOutlet UITextView* confirmText;

@property (nonatomic, weak) IBOutlet UIButton* createButton;
@property (nonatomic, weak) IBOutlet UIButton* cancelButton;

@property (nonatomic, weak) IBOutlet NSLayoutConstraint* topConstraints;

@property (nonatomic, weak) IBOutlet UIView* scrollContainer;
@property (nonatomic, weak) IBOutlet UIView* switcherPlaceholder;
@property (nonatomic, strong) DGRunkeeperSwitch* switcher;

@property (nonatomic, weak) IBOutlet UILabel* messageText;
@property (nonatomic, strong) NSString* message;
@property (nonatomic, assign) BOOL showMessage;
@property (nonatomic, assign) BOOL showSafetyTip;
@property (nonatomic, assign) BOOL hideCancel;

@property (nonatomic, assign) BOOL shouldImport;

@end
