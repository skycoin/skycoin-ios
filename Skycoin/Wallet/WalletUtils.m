//
//  WalletUtils.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-26.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "WalletUtils.h"
#import "../Config/Defines.h"
#import "../Model/Address.h"

@implementation WalletUtils

+ (NSArray<NSString*>*) getReceivingAddressesInTransaction: (NSDictionary*) fullTx forAdresses: (NSArray*) addrList {
    
    NSMutableArray* resList = [[NSMutableArray alloc] initWithCapacity:5];
    
    NSArray* txOutputs = fullTx[@"outputs"];
    for (Address* wAddr in addrList) {
        for (NSDictionary* output in txOutputs) {
            NSString* dstAddrInTx = output[@"dst"];
            if ([wAddr.address isEqualToString:dstAddrInTx]) {
                // this transactions moves coins to one of the addresses in the wallets list
                [resList addObject:wAddr.address];
            }
        }
    }
    return resList;
}

+ (double) checkTransactionTotalAmount: (NSDictionary*) fullTx forAddresses: (NSArray*) addrList {
    double totalDelta = 0;
    NSArray* inputs = fullTx[@"inputs"];
    NSArray* outputs = fullTx[@"outputs"];
    
    for (Address* wAddr in addrList) {
        //DBGLOG(@"checking inputs for wadrr %@",wAddr.address);
        for (NSDictionary* input in inputs) {
            NSString* ownerAddr = input[@"owner"];
            if ([wAddr.address isEqualToString:ownerAddr]) {
                // this transactions moves coins from one of the addresses in the wallets list
                NSNumber* coins = input[@"coins"];
                totalDelta -= coins.doubleValue; // remove this since it is an input
                //DBGLOG(@"%@ in wallet is an input to this tx so consume %f coins",wAddr.address, coins.doubleValue);
            }
        }
        
        //DBGLOG(@"checking outputs for wadrr %@",wAddr.address);
        for (NSDictionary* output in outputs) {
            NSString* dstAddr = output[@"dst"];
            if ([wAddr.address isEqualToString:dstAddr]) {
                // this transactions moves coins to one of the addresses in the wallets list
                NSNumber* coins = output[@"coins"];
                totalDelta += coins.doubleValue; // add this since it is an output
                //DBGLOG(@"%@ in wallet is an input to this tx so add %f coins",wAddr.address, coins.doubleValue);
            }
        }
    }
    
    return totalDelta;
}

+ (long long) checkTransactionTotalHoursReceived: (NSDictionary*) fullTx forAddresses: (NSArray*) addrList {
    long long totalReceived = 0;
    NSArray* outputs = fullTx[@"outputs"];
    
    for (Address* wAddr in addrList) {
        for (NSDictionary* output in outputs) {
            NSString* dstAddr = output[@"dst"];
            if ([wAddr.address isEqualToString:dstAddr]) {
                // this transaction moves hours to one of the addresses in the list
                NSNumber* coins = output[@"hours"];
                totalReceived += coins.longLongValue;
            }
        }
    }
    
    return totalReceived;
}

+ (long long) checkTransactionTotalHoursSent: (NSDictionary*) fullTx excludeAddresses: (NSArray*) exclude {
    long long totalSent = 0;
    NSArray* outputs = fullTx[@"outputs"];
    
    for (NSDictionary* output in outputs) {
        NSString* dstAddr = output[@"dst"];
        if ([exclude containsObject:dstAddr]) {
            continue;
        }
        NSNumber* hours = output[@"hours"];
        totalSent += hours.longLongValue;
    }
    
    return totalSent;
}

+ (long long) checkTransactionTotalHoursInput: (NSDictionary*) fullTx {
    long long total = 0;
    NSArray* inputs = fullTx[@"inputs"];
    
    for (NSDictionary* input in inputs) {
        NSNumber* hours = input[@"calculated_hours"];
        total += hours.longLongValue;
    }
    
    return total;
}

+ (long long) checkTransactionTotalHoursOutput: (NSDictionary*) fullTx {
    long long total = 0;
    NSArray* outputs = fullTx[@"outputs"];
    
    for (NSDictionary* output in outputs) {
        NSNumber* hours = output[@"hours"];
        total += hours.longLongValue;
    }
    
    return total;
}



// doesnt work with negative values but that really shouldnt happen
+ (NSString*) formatDecimalWithSuffix: (double) value useCompact: (BOOL) compact {
    
    NSString* unit = nil;
    double absVal = fabs(value);
    if (!compact) {
        NSNumber* num = [NSNumber numberWithDouble:value];
        NSNumberFormatter *numberFormatter = [[NSNumberFormatter alloc]init];
        numberFormatter.locale = [NSLocale currentLocale];
        numberFormatter.numberStyle = NSNumberFormatterDecimalStyle;
        numberFormatter.usesGroupingSeparator = YES;
        numberFormatter.maximumFractionDigits = 3; // TODO: use maxDecimals
        unit = [NSString stringWithFormat:@"%@", [numberFormatter stringFromNumber:num]];
    } else if (absVal >= 1000*1000*1000) { // Giga
        unit = [NSString stringWithFormat:@"%.3fB", (value / (1000*1000*1000))];
    } else if (absVal >= 1000*1000) { // Mega
        unit = [NSString stringWithFormat:@"%.1fM", (value / (1000*1000))];
    } else if (absVal >= 10000) { // Kilo only if at least 10K
        unit = [NSString stringWithFormat:@"%.1fK", (value / 1000)];
    } else { // keep singles unit, only adjust decimals
        if (absVal >= 1000) {
            unit = [NSString stringWithFormat:@"%.1f", value]; // 1 decimal if more than 1000
        } else if (absVal >= 10) {
            unit = [NSString stringWithFormat:@"%.2f", value]; // 2 decimals if 10-999
        } else if (absVal >= 0.1) {
            unit = [NSString stringWithFormat:@"%.3f", value]; // 3 decimals if 0.1-9
        } else if (absVal >= 0.001)  {
            unit = [NSString stringWithFormat:@"%.4f", value]; // 4 decimals if 0.001-1
        } else if (absVal >= 0.0000005)  {
            unit = [NSString stringWithFormat:@"%.6f", value]; // 6 decimals if <0.001
        } else {
            unit = @"0";
        }
    }
    return unit;
}

+ (NSString*) formatLongWithSuffix: (long) value useCompact: (BOOL) compact {
    
    NSString* unit = nil;
    
    if (!compact) {
        NSNumber* num = [NSNumber numberWithLong:value];
        NSNumberFormatter *numberFormatter = [[NSNumberFormatter alloc]init];
        numberFormatter.locale = [NSLocale currentLocale];
        numberFormatter.numberStyle = NSNumberFormatterDecimalStyle;
        numberFormatter.usesGroupingSeparator = YES;
        numberFormatter.maximumFractionDigits = 3; // TODO: use maxDecimals
        unit = [NSString stringWithFormat:@"%@", [numberFormatter stringFromNumber:num]];
    } else if (value >= 1000*1000*1000) { // Giga
        unit = [NSString stringWithFormat:@"%.3fB", (value / (1000.0*1000.0*1000.0))];
    } else if (value >= 1000*1000) { // Mega
        unit = [NSString stringWithFormat:@"%.1fM", (value / (1000.0*1000.0))];
    } else if (value >= 10000) { // Kilo only if at least 10K
        unit = [NSString stringWithFormat:@"%.1fK", (value / 1000.0)];
    } else { // less than 10000
        unit = [NSString stringWithFormat:@"%ld", value];
    }
    return unit;
}

/*+ (NSString*) buildBip21Url: (NSString*) address {
    NSString* scheme = @"skycoin";
    
    return [NSString stringWithFormat:@"%@:%@",scheme, address];
    
}*/

+ (BOOL) validateDecimals: (NSString*) amountStr maxDec: (int) max {
    NSString* separator = [NSLocale currentLocale].decimalSeparator;
    
    NSRange sepPos = [amountStr rangeOfString:separator];
    
    if (sepPos.location == NSNotFound) {
        DBGLOG(@"no decimal separator %@ amount is valid",separator);
        return true;
    }
    
    if (sepPos.location < amountStr.length) {
        NSString* decimalPart = [amountStr substringFromIndex:sepPos.location];
        DBGLOG(@"decimalPart of %@ is %@",amountStr, decimalPart);
        if (decimalPart.length -1 <= max) { // -1 because it contains the separator
            DBGLOG(@"decimal part is ok");
            return true;
        } else {
            DBGLOG(@"decimal part is too long");
            return false;
        }
    }
    
    return true;
}

@end
