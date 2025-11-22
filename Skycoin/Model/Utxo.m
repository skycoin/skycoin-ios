//
//  Utxo.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-08-23.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "Utxo.h"
#import "Defines.h"

@implementation Utxo

- (instancetype) initWithDict: (NSDictionary*) dict {
    self = [super init];
    if (self != nil) {
        
        /*
         {
         "hash": "7669ff7350d2c70a88093431a7b30d3e69dda2319dcb048aa80fa0d19e12ebe0",
         "block_seq": 22,
         "time": 1494275011,
         "src_tx": "b51e1933f286c4f03d73e8966186bafb25f64053db8514327291e690ae8aafa5",
         "address": "6dkVxyKFbFKg9Vdg6HPg1UANLByYRqkrdY",
         "coins": "2.000000",
         "hours": 633,
         "calculated_hours": 10023
         }
         */
        
        _utxoHash = dict[@"hash"];
        _blockSeq = ((NSNumber*)dict[@"bloc_seq"]).longValue;
        _time = ((NSNumber*)dict[@"time"]).longValue;
        _srcTx = dict[@"src_tx"];
        _address = dict[@"address"];
        
        NSString* valStr = ((NSString*)dict[@"coins"]);
        NSDecimalNumber* decNum = [NSDecimalNumber decimalNumberWithString:valStr locale:[NSLocale localeWithLocaleIdentifier:@"en_US"]]; // because the servers use decimal . like in US
        // now we have an exact big decimal number
        decNum = [decNum decimalNumberByMultiplyingBy:[NSDecimalNumber decimalNumberWithString:@"1000000"]]; // now we have droplets
        
        _coins = decNum.unsignedLongValue;
        DBGLOG(@"converted %@ coins to %lu droplets", valStr, _coins);
        _hours = ((NSNumber*)dict[@"hours"]).unsignedLongValue;
        _calcHours = ((NSNumber*)dict[@"calculated_hours"]).unsignedLongValue;
    
    }
    return self;
}


@end
