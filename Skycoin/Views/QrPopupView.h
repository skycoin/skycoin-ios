//
//  QrPopupView.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-09-27.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QrPopupView : UIView


- (IBAction)doCopy:(id)sender;

@property (strong, nonatomic) IBOutlet UILabel* text;
@property (strong, nonatomic) IBOutlet UIButton* doCopyButton;



@end


NS_ASSUME_NONNULL_END
