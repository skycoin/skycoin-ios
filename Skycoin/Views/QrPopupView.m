//
//  QrPopupView.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-09-27.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "QrPopupView.h"

@implementation QrPopupView


- (IBAction)doCopy:(id)sender {
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    pasteboard.string = self.text.text;
    
    __block UIColor* current = self.backgroundColor;
    
    [UIView animateWithDuration:0.5f animations:^{
        self.layer.backgroundColor = [[[UIColor grayColor] colorWithAlphaComponent:0.3] CGColor];
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.5f delay: 0.25 options: UIViewAnimationOptionPreferredFramesPerSecondDefault animations:^{
            self.layer.backgroundColor = [current CGColor];
        } completion:nil];
    }];
    
}

@end
