//
//  WalletUtils.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-26.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface WalletUtils : NSObject

// compares an address list to a full transaction's outputs
// It returns the total address change so if positive -> wallet received coins
// if negative -> wallet sent coins
// (if no address is releated, return 0)
+ (double) checkTransactionTotalAmount: (NSDictionary*) fullTx forAddresses: (NSArray*) addrList;

+ (long long) checkTransactionTotalHoursReceived: (NSDictionary*) fullTx forAddresses: (NSArray*) addrList;

+ (long long) checkTransactionTotalHoursSent: (NSDictionary*) fullTx excludeAddresses: (NSArray*) exclude;

+ (long long) checkTransactionTotalHoursInput: (NSDictionary*) fullTx;

+ (long long) checkTransactionTotalHoursOutput: (NSDictionary*) fullTx;

+ (NSArray<NSString*>*) getReceivingAddressesInTransaction: (NSDictionary*) fullTx forAdresses: (NSArray*) addrs;
+ (NSString*) formatDecimalWithSuffix: (double) value useCompact: (BOOL) compact;
+ (NSString*) formatLongWithSuffix: (long) value useCompact: (BOOL) compact;
//+ (NSString*) buildBip21Url: (NSString*) address;

+ (BOOL) validateDecimals: (NSString*) amountStr maxDec: (int) max;


@end
