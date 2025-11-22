//
//  Preferences.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-09-07.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "Preferences.h"

@implementation Preferences

#define KEY_FIAT_USD_PRICE @"skycoin.prefs.usd_price"
#define KEY_COIN_NAME @"skycoin.prefs.coin_name"
#define KEY_BURN_FACTOR @"skycoin.prefs.burn_factor"
#define KEY_MAX_DECIMALS @"skycoin.prefs.max_decimals"

+ (void) setSkycoinFiatPrice:(float)price {
    [[NSUserDefaults standardUserDefaults] setFloat:price forKey:KEY_FIAT_USD_PRICE];
}

+ (float) getSkycoinFiatPrice {
    return [[NSUserDefaults standardUserDefaults] floatForKey:KEY_FIAT_USD_PRICE];
}

+ (void) setCoinName:(NSString*)name {
    [[NSUserDefaults standardUserDefaults] setObject:name forKey:KEY_COIN_NAME];
}

+ (NSString*) getCoinName {
    return [[NSUserDefaults standardUserDefaults] stringForKey:KEY_COIN_NAME];
}

+ (void) setBurnFactor: (int) burn {
    [[NSUserDefaults standardUserDefaults] setInteger:burn forKey:KEY_BURN_FACTOR];
}
+ (NSInteger) getBurnFactor {
    return [[NSUserDefaults standardUserDefaults] integerForKey:KEY_BURN_FACTOR];
}

+ (void) setMaxDecimals: (int) dec {
    [[NSUserDefaults standardUserDefaults] setInteger:dec forKey:KEY_MAX_DECIMALS];
}
+ (NSInteger) getMaxDecimals {
    return [[NSUserDefaults standardUserDefaults] integerForKey:KEY_MAX_DECIMALS];
}


@end
