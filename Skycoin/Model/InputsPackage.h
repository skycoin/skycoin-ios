//
//  InputsPackage.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-08-23.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "TransactionInput.h"
#import "Utxo.h"

@interface InputsPackage : NSObject

- (NSArray*) convertInputsToDicts;

@property (nonatomic, strong) NSMutableArray<TransactionInput*>* inputs;
@property (nonatomic, strong) NSMutableArray<Utxo*>* utxos;
@property (nonatomic, assign) unsigned long consumedDroplets;
@property (nonatomic, assign) unsigned long consumedHours;

@end
