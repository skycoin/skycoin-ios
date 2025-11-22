//
//  ViewUtils.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-04-01.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface ViewUtils : NSObject

+ (UIView*) setShadowOnView: (UIView*) view;

+ (UIImage *) createQRForString: (NSString*) str forSize: (CGSize) size;

+ (UIImage *)createNonInterpolatedUIImageFromCIImage:(CIImage *)image withScale:(CGFloat)scale;

+ (BOOL) screenHasNotch;

+ (void) setCustomLineSpacing: (int) spacing onLabel: (UILabel*) label forString: (NSString*) text;

@end
