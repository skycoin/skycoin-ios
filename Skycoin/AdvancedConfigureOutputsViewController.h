//
//  AdvancedConfigureOutputsViewController.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-09.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdvancedConfigureOutputsViewController : UIViewController <UITextFieldDelegate, AVCaptureMetadataOutputObjectsDelegate> {
    unsigned long dropletsPool;
    unsigned long hoursPool;
    NSString* changeAddress;
    float baseHeight;
    
    BOOL mIsScaning;
}

@property (nonatomic, weak) IBOutlet UILabel* infoText;

@property (nonatomic, strong) AVCaptureSession* captureSession;
@property (nonatomic, strong) AVCaptureVideoPreviewLayer* videoPreviewLayer;
@property (weak, nonatomic) IBOutlet UIView* qrPreview;

@property (nonatomic, weak) IBOutlet NSLayoutConstraint* topHeadingConstraint;
@property (nonatomic, weak) IBOutlet NSLayoutConstraint* scrollContainerHeightConstraint;
@property (nonatomic, weak) IBOutlet UIView* upperContainer;

@property (nonatomic, weak) IBOutlet UIButton* backButton;
@property (nonatomic, weak) IBOutlet UIButton* sendButton;
@property (nonatomic, weak) IBOutlet UILabel* maxSky;
@property (nonatomic, weak) IBOutlet UILabel* maxHours;
@property (nonatomic, weak) IBOutlet UILabel* fiatLabel;

@property (nonatomic, weak) IBOutlet UITextField* addressField;
@property (nonatomic, weak) IBOutlet UITextField* coinsField;
@property (nonatomic, weak) IBOutlet UITextField* hoursField;
@property (nonatomic, weak) IBOutlet UITextField* notesField;
@property (nonatomic, weak) IBOutlet UIButton* qrButton;
@property (nonatomic, weak) IBOutlet UIButton* changeButton;

@property (nonatomic, weak) IBOutlet NSLayoutConstraint* qrPreviewHeightConstraint;

- (IBAction) back: (id) sender;
- (IBAction) send: (id) sender;
- (IBAction) chooseChange:(id)sender;
- (IBAction) qr: (id) sender;

@end

NS_ASSUME_NONNULL_END
