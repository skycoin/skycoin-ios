//
//  Address.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-18.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "Address.h"
#import "../Config/Defines.h"

@implementation Address

/*- (instancetype) initWithJsonString: (NSString*) json {
    self = [super init];
    if (self != nil) {
        NSError* err;
        NSDictionary* add = [NSJSONSerialization JSONObjectWithData:[json dataUsingEncoding:NSUTF8StringEncoding] options:0 error:&err];
        _address = add[@"Address"];
        _skycoinRaw = add[@"Coins"];
        //_skycoin = (_skycoinRaw.intValue / 1000000.0);
        _coinHours = add[@"Hours"];
        _calculatedCoinHours = add[@"CalculatedHours"];
    }
    
    return self;
}

- (instancetype) initWithDict: (NSDictionary*) dict {
    self = [super init];
    if (self != nil) {
        _address = dict[@"Address"];
        _skycoinRaw = dict[@"Coins"];
        //_skycoin = (_skycoinRaw.intValue / 1000000.0);
        _coinHours = dict[@"Hours"];
        _calculatedCoinHours = dict[@"CalculatedHours"];
    }
    
    return self;
}*/

@end
