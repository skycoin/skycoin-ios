//
//  TransactionOutput.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-08-23.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "TransactionOutput.h"

@implementation TransactionOutput

+ (NSArray*) convertOutputsToDicts: (NSArray<TransactionOutput*>*) outputs {
    NSMutableArray* res = [[NSMutableArray alloc] initWithCapacity:outputs.count];
    
    for (TransactionOutput* output in outputs) {
        NSMutableDictionary* dict = [NSMutableDictionary new];
        
        dict[@"Address"] = output.address;
        dict[@"Coins"] = [NSNumber numberWithUnsignedLong:output.coins];
        dict[@"Hours"] = [NSNumber numberWithUnsignedLong:output.hours];
        
        [res addObject:dict];
    }
    
    return res;
}

@end
