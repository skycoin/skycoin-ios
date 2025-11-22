//
//  CMCService.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-09-07.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface CMCService : NSObject

+ (void) getSkyInfoWithCallback: (void (^)(BOOL))callback;


@end
