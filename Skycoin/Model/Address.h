//
//  Address.h
//
//  Created by Daniel Strand on 2018-03-18.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Address : NSObject

//- (instancetype) initWithJsonString: (NSString*) json;
//- (instancetype) initWithDict: (NSDictionary*) dict;

@property (nonatomic, assign) NSInteger index;
@property (nonatomic, strong) NSString* address;
@property (nonatomic, strong) NSString* secret;
@property (nonatomic, assign) unsigned long droplets;
@property (nonatomic, assign) unsigned long hours;
@property (nonatomic, assign) unsigned long calculatedHours;

@end
