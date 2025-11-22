//
//  Bip21.m
//  Skycoin
//
//  Created by Daniel Strand on 2019-01-03.
//  Copyright © 2019 Skycoin. All rights reserved.
//

#import "Bip21.h"
#import "../Config/Defines.h"

@implementation Bip21

+ (NSString*) buildSkycoinBip21UrlForAddress: (NSString*) address withAmount: (NSString* _Nullable) amount withHours: (NSString* _Nullable) hours andLabel: (NSString* _Nullable) label andMessage: (NSString* _Nullable) message {
    NSURLComponents *components = [[NSURLComponents alloc] init];
    components.scheme = BIP21_SCHEME_ID;
    components.host = address;
    
    NSMutableArray* params = [[NSMutableArray alloc] initWithCapacity:5];
    
    if (amount != nil && amount.length > 0) {
        NSURLQueryItem* amountItem = [NSURLQueryItem queryItemWithName:BIP21_AMOUNT value:amount];
        [params addObject:amountItem];
    }
    if (hours != nil && hours.length > 0) {
        NSURLQueryItem* hoursItem = [NSURLQueryItem queryItemWithName:BIP21_HOURS value:hours];
        [params addObject:hoursItem];
    }
    if (label != nil && label.length > 0) {
        NSURLQueryItem* labelItem = [NSURLQueryItem queryItemWithName:BIP21_LABEL value:label];
        [params addObject:labelItem];
    }
    if (message != nil && message.length > 0) {
        NSURLQueryItem* messageItem = [NSURLQueryItem queryItemWithName:BIP21_MESSAGE value:message];
        [params addObject:messageItem];
    }
    
    if (params.count > 0) {
        components.queryItems = params;
    }
    
    return [components.URL.absoluteString stringByReplacingOccurrencesOfString:@"://" withString:@":"];
}

+ (NSDictionary*) parseSkycoinBip21UrlStr: (NSString*) urlStr {
    NSURL* url = [NSURL URLWithString:urlStr];
    return [Bip21 parseSkycoinBip21Url:url];
}
+ (NSDictionary*) parseSkycoinBip21Url: (NSURL*) url {
    
    NSURLComponents* comps = nil;
    @try {
        comps = [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:NO];
    } @catch (NSException* ex) {
        return nil;
    }
    NSString* scheme = comps.scheme;
    
    NSString* address = comps.host;
    // We want to support both "skycoin://" and "skycoin:"
    // NSURL required scheme to be "://" to parse host.
    if (address == nil || address.length == 0) {
        // try path-component instead
        address = comps.path;
    }
    scheme = scheme.lowercaseString;
    if (![scheme isEqualToString:BIP21_SCHEME_ID]) {
        DBGLOG(@"not a skycoin url: %@",url.absoluteString);
        NSMutableDictionary* res = [[NSMutableDictionary alloc] initWithCapacity:5];
        res[BIP21_INVALID] = url.absoluteString;
        return res;
    }
    
    NSMutableDictionary* res = [[NSMutableDictionary alloc] initWithCapacity:5];
    res[BIP21_SCHEME] = scheme;
    res[BIP21_ADDRESS] = address;
    
    for (NSURLQueryItem* item in comps.queryItems) {
        NSString* name = item.name;
        if ([name isEqualToString:BIP21_LABEL]) {
            NSString* label = item.value;
            res[BIP21_LABEL] = label;
        } else if ([name isEqualToString:BIP21_MESSAGE]) {
            NSString* message = item.value;
            res[BIP21_MESSAGE] = message;
        } else if ([name isEqualToString:BIP21_AMOUNT]) {
            NSString* amount = item.value;
            res[BIP21_AMOUNT] = amount;
        } else if ([name isEqualToString:BIP21_HOURS]) {
            NSString* hours = item.value;
            res[BIP21_HOURS] = hours;
        }
    }
    
    return res;
}

+ (NSString*) getAddressFromSkycoinBip21Url: (NSURL*) url {
    NSDictionary* res = [Bip21 parseSkycoinBip21Url:url];
    return [Bip21 getAddressFromBip21Data:res];
}
+ (NSString*) getAmountFromSkycoinBip21Url: (NSURL*) url {
    NSDictionary* res = [Bip21 parseSkycoinBip21Url:url];
    return [Bip21 getAmountFromBip21Data:res];
}
+ (NSString*) getLabelFromSkycoinBip21Url: (NSURL*) url {
    NSDictionary* res = [Bip21 parseSkycoinBip21Url:url];
    return [Bip21 getLabelFromBip21Data:res];
}
+ (NSString*) getMessageFromSkycoinBip21Url: (NSURL*) url {
    NSDictionary* res = [Bip21 parseSkycoinBip21Url:url];
    return [Bip21 getMessageFromBip21Data:res];
}
+ (NSString*) getHoursFromSkycoinBip21Url: (NSURL*) url {
    NSDictionary* res = [Bip21 parseSkycoinBip21Url:url];
    return [Bip21 getHoursFromBip21Data:res];
}

+ (NSString*) getAddressFromBip21Data: (NSDictionary*) data {
    return data[BIP21_ADDRESS];
}
+ (NSString*) getAmountFromBip21Data: (NSDictionary*) data {
    return data[BIP21_AMOUNT];
}
+ (NSString*) getLabelFromBip21Data: (NSDictionary*) data {
    return data[BIP21_LABEL];
}
+ (NSString*) getMessageFromBip21Data: (NSDictionary*) data {
    return data[BIP21_MESSAGE];
}
+ (NSString*) getHoursFromBip21Data: (NSDictionary*) data {
    return data[BIP21_HOURS];
}




@end
