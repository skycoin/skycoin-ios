//
//  Formatter.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-26.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "Formatter.h"
#import "../Config/Defines.h"

@implementation Formatter

+ (NSString*) epochToISODate: (unsigned long) timestamp {
    NSDateFormatter *dateformatter= [[NSDateFormatter alloc]init];
    NSTimeInterval timeInterval = timestamp;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval];
    [dateformatter setDateFormat:@"yyyy-MM-dd hh:mm"];
    NSString* dateString = [dateformatter stringFromDate:date];
    return dateString;
}

@end
