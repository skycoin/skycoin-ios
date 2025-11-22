//
//  CoinPaprikaService.h
//  Skycoin
//
//  Created by Daniel Strand on 2019-03-03.
//  Copyright © 2019 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CoinPaprikaService : NSObject

+ (void) getSkyInfoWithCallback: (void (^)(BOOL))callback;

@end

NS_ASSUME_NONNULL_END
