//
//  Defines.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-15.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#ifndef Defines_h
#define Defines_h

//#define DEBUG 1
#undef DEBUG

#if DEBUG
#define DBGLOG(fmt, ...) NSLog((@"%s[line %d]  ->  " fmt), __func__, __LINE__, ##__VA_ARGS__);
#else
#define DBGLOG(fmt, ...)
#endif

#define BLUE_GRADIENT_START [UIColor colorWithRed:(float)0x00/0xFF green:(float)0x72/0xFF blue:(float)0xff/0xFF alpha:1.0f]
#define BLUE_GRADIENT_END [UIColor colorWithRed:(float)0x00/0xFF green:(float)0xc3/0xFF blue:(float)0xff/0xFF alpha: 1.0f]

#define DEFAULT_ADDRESSES_IN_IMPORTED_WALLET 5

#define HEADER_FONT_SIZE 14.0f
#define HEADER_FONT_COLOR [UIColor colorWithRed: (float) 0x1e / (float) 0xff green: (float) 0x22 / (float) 0xff blue: (float) 0x27 / (float) 0xff alpha: 0.5]

#define VERSION_24 @"0.24"
#define DEFAULT_BURN 2
#define DEFAULT_MAX_DECIMALS 3
#define DEFAULT_MAX_WALLET_SCAN_ADDRESSES 100

#define DB_SQLLITE_NAME @"skycoin_tx.db"

#define CORNER_RADIUS 10.0f

#define IS_IPAD UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad

#endif /* Defines_h */

