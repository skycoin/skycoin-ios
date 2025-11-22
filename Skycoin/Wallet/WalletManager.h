//
//  WalletUtils.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-15.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "../Model/Wallet.h"
#import "../Model/Utxo.h"

typedef struct walletBalance {
    unsigned long skyCoins;
    unsigned long coinHours;
} WalletBalance;

#define RES_OK 0
#define RES_NETWORK_ERROR 1
#define RES_NOT_ENOUGH_COINS_ERROR 2
#define RES_NO_ADDRESS_IN_WALLET_ERROR 3
#define RES_AMOUNT_TOO_SMALL_ERROR 4
#define RES_NOT_ENOUGH_COIN_HOURS_ERROR 5
#define RES_BUILD_TRANSACTION_ERROR 6
#define RES_TRANSACTION_SERVER_ERROR 7
#define RES_FAILED_TO_FETCH_UTXO_ERROR 8

// iOS keychain API is thread safe and reentrant so this is just static methods
@interface WalletManager : NSObject

// deletes all wallet data. BE CAREFUL!
+ (void) clearAllWallets;

+ (void) deleteWallet: (NSString*) walletId;

+ (void) clearCache;

+ (long) getNumActiveAddressesForWallet: (NSString*) walletId;
+ (void) setNumActiveAddresses: (long)num forWallet: (NSString*) walletId;


// saves a new wallet seed under a unique seed_id
+ (void) saveNewSeed: (NSString*) seed withName: (NSString*) name withCallback: (void (^)(NSString* result, NSError *error)) seedCallback;

// reads a list of all existing wallet ids from the keychain
// each entry in the array is a string UUID which can be used
// to ask the keychain for the wallet seed
+ (NSArray*) getAllExistingWalletIds;


// convenience method. Loads all wallet ids, queries their data, and puts them into Wallet objects
+ (void) getAllWalletsWithCallback: (void (^)(NSArray* result, NSError *error))callback;

+ (void) updateSingleWallet: (NSString*) walletId withCallback: (void (^)(Wallet* updated, NSError *error))callback;

// loads the seed for an associated wallet id from the keychain.
// treat with cuation...
+ (NSString*) getSeedForWalletId: (NSString*) walletId;

// generates a new wallet seed
+ (NSString*) generateNewWallet;

+ (void) getBalancesForAddresses: (NSArray*) addrList withCallback: (void (^)(NSDictionary* result, NSError *error))callback;

//+ (NSString*) getBalancesForWalletSeed: (NSString*) seed forNumberOfAddresses: (int) numAddr;

+ (NSString*) getAddressesForWalletSeed: (NSString*) seed forNumberOfAddresses: (int) numAddr;

+ (NSString*) getOutputsForWalletSeed: (NSString*) seed forNumberOfAddresses: (int) numAddr;

+ (void) send: (Wallet*) wallet toDestination: (NSString*) address withAmount: (unsigned long) dropletsAmount burn: (int) burnFactor withCallback: (void (^)(NSString* result, NSError *error, int code))callback;

+ (void) advancedSend: (Wallet*) wallet withUxos: (NSArray<Utxo*>*) selectedInputs toAddress: (NSString*) address changeAddress: (NSString*) changeAddress withAmount: (unsigned long) dropletsAmount hoursToSend: (unsigned long) hoursToSend burn: (int) burnFactor withCallback: (void (^)(NSString* result, NSError *error, int code))callback;

+ (void) saveBackendUrl: (NSString*) url;

@end
