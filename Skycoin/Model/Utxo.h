//
//  Utxo.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-08-23.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Utxo : NSObject

- (instancetype) initWithDict: (NSDictionary*) dict;

@property (nonatomic, strong) NSString* utxoHash;
@property (nonatomic, assign) long time;
@property (nonatomic, assign) long blockSeq;
@property (nonatomic, strong) NSString* srcTx;
@property (nonatomic, strong) NSString* address;
@property (nonatomic, assign) unsigned long coins;
@property (nonatomic, assign) unsigned long hours;
@property (nonatomic, assign) unsigned long calcHours;


@end
