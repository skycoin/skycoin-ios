//
//  ViewUtils.m
//  Wings
//
//  Created by Daniel Strand on 2018-04-01.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "ViewUtils.h"

@implementation ViewUtils

+ (UIView*) setShadowOnView: (UIView*) view {
    view.layer.shadowColor = [UIColor blackColor].CGColor;
    view.layer.shadowOpacity = 0.3f;
    view.layer.shadowOffset = CGSizeMake(2.0,2.0f);
    return view;
}

+ (UIImage *) createQRForString: (NSString*) str forSize: (CGSize) size {
    NSData *stringData = [str dataUsingEncoding: NSISOLatin1StringEncoding];
    CIFilter *qrFilter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    [qrFilter setValue:stringData forKey:@"inputMessage"];
    
    CGSize baseSize = qrFilter.outputImage.extent.size;
    int multiple = (int) (size.width / baseSize.width);
    return [ViewUtils createNonInterpolatedUIImageFromCIImage:qrFilter.outputImage withScale:multiple];
}

+ (UIImage *)createNonInterpolatedUIImageFromCIImage:(CIImage *)image withScale:(CGFloat)scale {
    CGImageRef cgImage = [[CIContext contextWithOptions:nil] createCGImage:image fromRect:image.extent];
    
    UIGraphicsBeginImageContext(CGSizeMake(image.extent.size.width * scale, image.extent.size.width * scale));
    CGContextRef context = UIGraphicsGetCurrentContext();
    
    CGContextSetInterpolationQuality(context, kCGInterpolationNone);
    CGContextDrawImage(context, CGContextGetClipBoundingBox(context), cgImage);
    
    UIImage *scaledImage = UIGraphicsGetImageFromCurrentImageContext();
    
    UIGraphicsEndImageContext();
    CGImageRelease(cgImage);
    return scaledImage;
}

+ (BOOL) screenHasNotch {
    BOOL res = NO;
    if (@available(iOS 11.0, *)) {
        UIWindow *mainWindow = [[[UIApplication sharedApplication] delegate] window];
        if (mainWindow.safeAreaInsets.top > 0.0) {
            res = YES;
        }
    }
    return res;
}

+ (void) setCustomLineSpacing: (int) spacing onLabel: (UILabel*) label forString: (NSString*) text {
    NSMutableParagraphStyle* paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = spacing;
    paragraphStyle.alignment = NSTextAlignmentLeft;
    NSMutableAttributedString* attrString = [[NSMutableAttributedString alloc] initWithString:text];
    [attrString addAttribute: NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, attrString.length)];
    label.attributedText = attrString;
}

@end
