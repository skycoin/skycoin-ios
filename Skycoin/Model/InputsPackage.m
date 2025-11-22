//
//  InputsPackage.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-08-23.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "InputsPackage.h"

@implementation InputsPackage

- (NSArray*) convertInputsToDicts {
    NSMutableArray* res = [[NSMutableArray alloc] initWithCapacity:self.inputs.count];
    
    for (TransactionInput* input in self.inputs) {
        NSMutableDictionary* dict = [NSMutableDictionary new];
        
        dict[@"Hash"] = input.txhash;
        dict[@"Secret"] = input.secret;
        
        [res addObject:dict];
    }
    
    return res;
}

@end
