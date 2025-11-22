//
//  TransactionInput.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-08-23.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface TransactionInput : NSObject

@property (nonatomic, strong) NSString* txhash;
@property (nonatomic, strong) NSString* secret;
@property (nonatomic, strong) NSString* owningAddress;

@end
