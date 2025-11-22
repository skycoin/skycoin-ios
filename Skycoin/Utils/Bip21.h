//
//  Bip21.h
//  Skycoin
//
//  Created by Daniel Strand on 2019-01-03.
//  Copyright © 2019 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/*
 
 example url with all options:
 

 skycoin:2hYbwYudg34AjkJJCRVRcMeqSWHUixjkfwY?amount=123.456&hours=70&label=friend&message=Birthday%20Gift
 
 
*/

#define BIP21_SCHEME_ID @"skycoin"
#define BIP21_SCHEME @"scheme"
#define BIP21_ADDRESS @"address"
#define BIP21_AMOUNT @"amount"
#define BIP21_HOURS @"hours"
#define BIP21_LABEL @"label"
#define BIP21_MESSAGE @"message"
#define BIP21_INVALID @"__invalid__"

@interface Bip21 : NSObject

// builds a bip21-url with url-escaped param values
+ (NSString*) buildSkycoinBip21UrlForAddress: (NSString*) address withAmount: (NSString* _Nullable) amount withHours: (NSString* _Nullable) hours andLabel: (NSString* _Nullable) label andMessage: (NSString* _Nullable) message;

+ (NSDictionary*) parseSkycoinBip21UrlStr: (NSString*) urlStr;
+ (NSDictionary*) parseSkycoinBip21Url: (NSURL*) url;
+ (NSString*) getAddressFromSkycoinBip21Url: (NSURL*) url;
+ (NSString*) getAmountFromSkycoinBip21Url: (NSURL*) url;
+ (NSString*) getLabelFromSkycoinBip21Url: (NSURL*) url;
+ (NSString*) getMessageFromSkycoinBip21Url: (NSURL*) url;
+ (NSString*) getHoursFromSkycoinBip21Url: (NSURL*) url;
+ (NSString*) getAddressFromBip21Data: (NSDictionary*) data;
+ (NSString*) getAmountFromBip21Data: (NSDictionary*) data;
+ (NSString*) getLabelFromBip21Data: (NSDictionary*) data;
+ (NSString*) getMessageFromBip21Data: (NSDictionary*) data;
+ (NSString*) getHoursFromBip21Data: (NSDictionary*) data;



@end

NS_ASSUME_NONNULL_END
