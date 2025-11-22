//
//  SQLiteUtils.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-30.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <sqlite3.h>

NS_ASSUME_NONNULL_BEGIN

@interface SQLiteUtils : NSObject

/**
 Creates tables and indexes if not already existing.
 Can be called any time but stick to doing it on application startup.
 */
+ (void) initDBOnStartup;

+ (NSString*) getNoteForTx: (NSString*) txId;

// returns YES if success, else NO
+ (BOOL) insertTxNote: (NSString*) txId withNote: (NSString*) note;

@end

NS_ASSUME_NONNULL_END
