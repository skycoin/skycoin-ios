//
//  Wallet.m
//
//  Created by Daniel Strand on 2018-03-18.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "Wallet.h"
#import "Address.h"
#import "../Config/Defines.h"

@implementation Wallet

- (instancetype) initWallet: (NSString*) name withId: (NSString*) walletId {
    self = [super init];
    if (self != nil) {
        _walletName = name;
        _walletId = walletId;
        _addressMap = [[NSMutableDictionary alloc] initWithCapacity:5];
    }
    return self;
}

// DEPRECATED DONT USE
/*- (instancetype) initWallet: (NSString*) name withId: (NSString*) walletId andJsonString: (NSString*) json {
    self = [super init];
    if (self != nil) {
        _walletName = name;
        _walletId = walletId;
        _addressMap = [[NSMutableDictionary alloc] initWithCapacity:5];
        NSError* err;
        NSArray* arr = [NSJSONSerialization JSONObjectWithData:[json dataUsingEncoding:NSUTF8StringEncoding] options:0 error:&err];
        
        for (NSDictionary* addr in arr) {
            Address* add = [[Address alloc] initWithDict: addr];
            [_addressMap setObject:add forKey:add.address];
            NSNumber* h = add.hours;
            NSNumber* ch = add.calculatedCoinHours;
            if (h != nil) {
                _totalCoinHours += h.longValue;
            }
            if (ch != nil) {
                _totalCalculatedCoinHours += ch.longValue;
            }
        }
    }
    return self;
}*/

@end
