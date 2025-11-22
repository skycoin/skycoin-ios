//
//  SQLiteUtils.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-30.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "SQLiteUtils.h"
#import "../Config/Defines.h"
#import "../Config/Sql.h"

@implementation SQLiteUtils

+ (NSString*) getDBPath {
    NSString* docsDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    
    NSString* databasePath = [[NSString alloc]initWithString:[docsDir stringByAppendingPathComponent:DB_SQLLITE_NAME]];
    
    return databasePath;
}

+ (sqlite3*) getDb {
    sqlite3* db;
    NSString* path = [SQLiteUtils getDBPath];
    
    int res = sqlite3_open([path UTF8String], &db);
    if (res == SQLITE_OK) {
        DBGLOG(@"database opened successfully");
        return db;
    }
    DBGLOG(@"could not open database: %d",res);
    return nil;
}

+ (void) initDBOnStartup {
    
    sqlite3* db = [SQLiteUtils getDb];
    
    if (db != nil) {
        
        NSString* versionQuery = CREATE_VERSION_TABLE;
        const char* queryStatement = [versionQuery UTF8String];
        char *errorMessage;
        int res = sqlite3_exec(db, queryStatement, NULL, NULL, &errorMessage);
        if (res == SQLITE_OK) {
            if (!errorMessage) {
                DBGLOG(@"table VERSION created sucessfully!");
                
                [SQLiteUtils insertVersionIfNeeded:db];
                
            } else {
                DBGLOG(@"table VERSION sqlite ok but error : %s",errorMessage);
            }
        } else {
            DBGLOG(@"table VERSION sqlite not ok: %d", res);
        }
        
        NSString* txQuery = CREATE_TX_TABLE;
        const char* queryStatement2 = [txQuery UTF8String];
        res = sqlite3_exec(db, queryStatement2, NULL, NULL, &errorMessage);
        if (res == SQLITE_OK) {
            if (!errorMessage) {
                DBGLOG(@"table TRANSACTIONS created sucessfully!");
            } else {
                DBGLOG(@"table TRANSACTIONS sqlite ok but error : %s",errorMessage);
            }
        } else {
            DBGLOG(@"table TRANSACTIONS sqlite not ok: %d", res);
        }
        
        NSString* txIndexQuery = CREATE_TX_INDEX;
        DBGLOG(@"index sql: %@",txIndexQuery);
        const char* queryStatement3 = [txIndexQuery UTF8String];
        res = sqlite3_exec(db, queryStatement3, NULL, NULL, &errorMessage);
        if (res == SQLITE_OK) {
            if (!errorMessage) {
                DBGLOG(@"table index for TRANSACTIONS created sucessfully!");
            } else {
                DBGLOG(@"table index for TRANSACTIONS sqlite ok but error : %s",errorMessage);
            }
        } else {
            DBGLOG(@"table index for TRANSACTIONS sqlite not ok: %s", sqlite3_errmsg(db));
        }
        
        [SQLiteUtils checkDbUpgrade:db];
        
    } else {
        DBGLOG(@"could not get database error");
    }
    sqlite3_close(db);
}

// check if version has any rows. If no rows, insert one
+ (void) insertVersionIfNeeded: (sqlite3*) db {
    NSString* versionQuery = CHECK_VERSION_EXISTS;
    const char* queryStatement = [versionQuery UTF8String];
    
    sqlite3_stmt *statement;
    if (sqlite3_prepare_v2(db, queryStatement, -1, &statement, NULL) ==
        SQLITE_OK) {
        int count = 0;
        // Loop through all the returned rows (should be just one)
        while(sqlite3_step(statement) == SQLITE_ROW) {
            count = sqlite3_column_int(statement, 0);
        }
        DBGLOG(@"version row count is %d",count);
        if (count == 0) {
            // version has no value, insert current db_version
            NSString* insertQuery = INSERT_VERSION;
            const char* insertStatement = [insertQuery UTF8String];
            char *errorMessage;
            int res = sqlite3_exec(db, insertStatement, NULL, NULL, &errorMessage);
            if (res == SQLITE_OK) {
                DBGLOG(@"inserted into VERSION sucessfully!");
            } else {
                DBGLOG(@"Failed from sqlite3_exec inserting VERSION. Error is:  %s",
                       sqlite3_errmsg(db));
            }
        }
    } else {
        DBGLOG(@"Failed from sqlite3_prepare_v2. Error is:  %s",
              sqlite3_errmsg(db));
    }
    sqlite3_finalize(statement);
}

+ (void) checkDbUpgrade: (sqlite3*) db {
    
    // TODO: check current vs expected db version, update tables as needed
    // right now we have no need for this
    
}

+ (NSString*) getNoteForTx: (NSString*) txId {
    NSString* ret = nil;
    
    sqlite3* db = [SQLiteUtils getDb];
    if (db == nil) {
        return ret;
    }
    
    NSString* txQuery = QUERY_TX_BY_TXID;
    const char* queryStatement = [txQuery UTF8String];
    
    sqlite3_stmt *statement;
    int res = sqlite3_prepare_v2(db, queryStatement, -1, &statement, NULL);
    if (res == SQLITE_OK) {
        res = sqlite3_bind_text(statement, 1, [txId UTF8String], -1, SQLITE_STATIC);
        if (res == SQLITE_OK) {
            res = sqlite3_step(statement); // we could loop here but lets just grab the first hit for now
            if (res == SQLITE_ROW) {
                ret = [[NSString alloc] initWithUTF8String:(const char *) sqlite3_column_text(statement, 0)];
            } else {
                // this is also just "no note found"
                DBGLOG(@"Failed from sqlite3_step. Error is:  %s",
                       sqlite3_errmsg(db));
            }
        } else {
            DBGLOG(@"Failed from sqlite3_bind_text. Error is:  %s",
                   sqlite3_errmsg(db));
        }
    } else {
        DBGLOG(@"Failed from sqlite3_prepare_v2 QUERY_TX_BY_TXID. Error is:  %s",
               sqlite3_errmsg(db));
    }
    
    sqlite3_finalize(statement);
    sqlite3_close(db);
    DBGLOG(@"returning note %@ for txid %@",ret,txId);
    return ret;
}

+ (BOOL) insertTxNote: (NSString*) txId withNote: (NSString*) note {
    BOOL ret = YES;
    sqlite3* db = [SQLiteUtils getDb];
    if (db == nil) {
        return NO;
    }
    
    NSString* noteSql = INSERT_TXNOTE;
    const char* charSql = [noteSql UTF8String];
    
    sqlite3_stmt *statement;
    int res = sqlite3_prepare_v2(db, charSql, -1, &statement, NULL);
    if (res == SQLITE_OK) {
        NSDate* now = [NSDate new];
        int res1 = sqlite3_bind_text(statement, 1, [txId UTF8String], -1, SQLITE_STATIC);
        int res2 = sqlite3_bind_text(statement, 2, [note UTF8String], -1, SQLITE_STATIC);
        int res3 = sqlite3_bind_int(statement, 3, [now timeIntervalSince1970]);
        if (res1 == SQLITE_OK && res2 == SQLITE_OK && res3 == SQLITE_OK) {
            res = sqlite3_step(statement);
            if (res != SQLITE_DONE) {
                DBGLOG(@"Failed from sqlite3_step. Error is:  %s",
                       sqlite3_errmsg(db));
                ret = NO;
            } else {
                DBGLOG(@"inserted new tx-note %@",note);
            }
        } else {
            DBGLOG(@"Failed from sqlite3_bind. Error is:  %s",
                   sqlite3_errmsg(db));
            ret = NO;
        }
    } else {
        DBGLOG(@"Failed from sqlite3_prepare_v2 INSERT_TXNOTE. Error is:  %s",
               sqlite3_errmsg(db));
        ret = NO;
    }
    
    sqlite3_finalize(statement);
    sqlite3_close(db);
    return ret;
}

@end
