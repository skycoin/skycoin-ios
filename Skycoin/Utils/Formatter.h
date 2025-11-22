//
//  Formatter.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-26.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Formatter : NSObject

+ (NSString*) epochToISODate: (unsigned long) timestamp;

@end
