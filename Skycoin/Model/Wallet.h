//
//  Wallet.h
//  Wings
//
//  Created by Daniel Strand on 2018-03-18.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Wallet : NSObject

- (instancetype) initWallet: (NSString*) name withId: (NSString*) walletId;

//- (instancetype) initWallet: (NSString*) name withId: (NSString*) walletId andJsonString: (NSString*) json;

@property (nonatomic, strong) NSString* walletId;
@property (nonatomic, strong) NSString* walletName;
@property (nonatomic, assign) unsigned long totDroplets;
@property (nonatomic, assign) unsigned long totCoinHours;
@property (nonatomic, assign) unsigned long totCalculatedCoinHours;
@property (nonatomic, strong) NSMutableDictionary* addressMap; // map Addr-string->Addr-objects


@end
