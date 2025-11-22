//
//  Preferences.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-09-07.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Preferences : NSObject

+ (void) setSkycoinFiatPrice: (float) price;
+ (float) getSkycoinFiatPrice;

+ (void) setCoinName: (NSString*) name;
+ (NSString*) getCoinName;

+ (void) setBurnFactor: (int) burn;
+ (NSInteger) getBurnFactor;

+ (void) setMaxDecimals: (int) dec;
+ (NSInteger) getMaxDecimals;

@end
