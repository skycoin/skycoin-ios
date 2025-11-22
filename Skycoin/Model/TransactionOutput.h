//
//  TransactionOutput.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-08-23.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface TransactionOutput : NSObject

+ (NSArray*) convertOutputsToDicts: (NSArray<TransactionOutput*>*) output;

@property (nonatomic, strong) NSString* address;
@property (nonatomic, assign) unsigned long coins;
@property (nonatomic, assign) unsigned long hours;

@end
