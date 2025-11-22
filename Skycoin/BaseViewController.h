//
//  BaseViewController.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-27.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "TOPasscodeViewController.h"

@interface BaseViewController : UIViewController <TOPasscodeViewControllerDelegate>

- (void) pinCheckWasSuccessful;

@end
