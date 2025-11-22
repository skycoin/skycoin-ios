//
//  WalletUtils.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-15.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "WalletManager.h"
#import "SAMKeychain/SAMKeychain.h"
#import "../Config/Defines.h"
#import "Mobile/Mobile.h"
#import "../Model/Wallet.h"
#import "../Model/Address.h"
#import "AFNetworking.h"
#import "../Utils/Alerts.h"
#import "AFNetworking.h"
#import "../Config/Urls.h"
#import "../Utils/AppSecurity.h"
#import "SkyService.h"
#import "InputsPackage.h"
#import "TransactionOutput.h"

#define SKYCOIN_KEYCHAIN_SERVICE @"skycoin_keychain_service"
#define WALLET_IDS_ACCOUNT @"skycoin_wallet_ids"

#define SKYCOIN_SEED_KEY_BASE @"skycoin_wallet_seed_"
#define SKYCOIN_SEED_KEY_ID_SEPARATOR_TOKEN @","

#define SKYCOIN_WALLET_NAME_KEY_POSTFIX @"_name"
#define SKYCOIN_WALLET_NUM_ADDR_ACTIVE_POSTFIX @"_num_addr"
#define SKYCOIN_WALLET_LASTUPDATED_KEY_POSTFIX @"_updated"


@implementation WalletManager

// this is just a cached list of wallets. Keyed on walletId.
static NSMutableDictionary* mAllWallets = nil;

+ (void) initialize {
    mAllWallets = [[NSMutableDictionary alloc] initWithCapacity:5];
}

+ (void) clearCache {
    [mAllWallets removeAllObjects];
}

+ (void) clearAllWallets {
    [SAMKeychain setAccessibilityType:kSecAttrAccessibleWhenUnlocked];
    NSArray* ids = [WalletManager getAllExistingWalletIds];
    NSError* err;
    for (NSString* wid in ids) {
        if([SAMKeychain deletePasswordForService:SKYCOIN_KEYCHAIN_SERVICE account:wid error:&err]) {
            DBGLOG(@"deleted %@",wid);
        } else {
            DBGLOG(@"could not delete %@, error: %@",wid,err);
        }
    }
    [SAMKeychain deletePasswordForService:SKYCOIN_KEYCHAIN_SERVICE account:WALLET_IDS_ACCOUNT error:&err];
    [mAllWallets removeAllObjects];
    DBGLOG(@"deleted wallet_id_list, error: %@",err);
}

+ (void) deleteWallet: (NSString*) walletId {
    [SAMKeychain setAccessibilityType:kSecAttrAccessibleWhenUnlocked];
    
    NSError* err;
    if([SAMKeychain deletePasswordForService:SKYCOIN_KEYCHAIN_SERVICE account:walletId error:&err]) {
        DBGLOG(@"deleted %@ from keychain",walletId);
    } else {
        DBGLOG(@"could not delete %@, error: %@",walletId,err);
    }
    
    NSString* currentWalletIds = [SAMKeychain passwordForService:SKYCOIN_KEYCHAIN_SERVICE account:WALLET_IDS_ACCOUNT];
    NSMutableArray* walletIdArr = [[NSMutableArray alloc] initWithArray: [currentWalletIds componentsSeparatedByString:SKYCOIN_SEED_KEY_ID_SEPARATOR_TOKEN]];
    for (int i = 0; i < walletIdArr.count; i++) {
        NSString* wid = [walletIdArr objectAtIndex:i];
        if ([wid isEqualToString:walletId]) {
            DBGLOG(@"found walletid %@ in array",wid);
            [walletIdArr removeObject:wid]; // we can do this since we dont continue to iterate
            break;
        }
    }
    
    NSString* newIdListString = [walletIdArr componentsJoinedByString:SKYCOIN_SEED_KEY_ID_SEPARATOR_TOKEN];
    DBGLOG(@"updated string list without %@: %@",walletId, newIdListString);
    // save updated wallet id list
    [SAMKeychain setPassword:newIdListString forService:SKYCOIN_KEYCHAIN_SERVICE account:WALLET_IDS_ACCOUNT];
    [mAllWallets removeObjectForKey:walletId];
}

+ (long) getNumActiveAddressesForWallet: (NSString*) walletId {
    NSString* defaultsKey = [NSString stringWithFormat:@"%@%@",walletId,SKYCOIN_WALLET_NUM_ADDR_ACTIVE_POSTFIX];
    
    DBGLOG(@"defaults key %@",defaultsKey);
    
    NSInteger num = [[NSUserDefaults standardUserDefaults] integerForKey:defaultsKey];
    DBGLOG(@"wallet has %ld active addrs",(long)num);
    if (num < 1) { // fallback if corrupted data. show at least 1 adress
        num = 1;
    }
    return num;
}
+ (void) setNumActiveAddresses: (long)num forWallet: (NSString*) walletId {
    NSString* defaultsKey = [NSString stringWithFormat:@"%@%@",walletId,SKYCOIN_WALLET_NUM_ADDR_ACTIVE_POSTFIX];
    [[NSUserDefaults standardUserDefaults] setInteger:num forKey:defaultsKey];
}


// random uuid for wallet id and add a static tag for readability
+ (NSString*) getNewWalletId {
    NSString* uuid = [[NSUUID UUID] UUIDString];
    return [NSString stringWithFormat:@"%@%@",SKYCOIN_SEED_KEY_BASE, uuid];
}

+ (void) saveNewSeed: (NSString*) seed withName: (NSString*) name withCallback: (void (^)(NSString* result, NSError *error)) seedCallback {
    
    [SAMKeychain setAccessibilityType:kSecAttrAccessibleWhenUnlocked];
    NSString* currentWalletIds = [SAMKeychain passwordForService:SKYCOIN_KEYCHAIN_SERVICE account:WALLET_IDS_ACCOUNT];
    NSString* newId = [self getNewWalletId];
    
    NSString* newWalletIdList;
    if (currentWalletIds == nil || currentWalletIds.length == 0) { // special case for first wallet
        newWalletIdList = newId;
    } else {
        newWalletIdList = [NSString stringWithFormat:@"%@,%@",currentWalletIds,newId];
    }
    
    // save new wallet seed under id
    [SAMKeychain setPassword:seed forService:SKYCOIN_KEYCHAIN_SERVICE account:newId];
    // save updated wallet id list
    [SAMKeychain setPassword:newWalletIdList forService:SKYCOIN_KEYCHAIN_SERVICE account:WALLET_IDS_ACCOUNT];
    
    // save name
    if (name == nil || name.length == 0) {
        name = NSLocalizedString(@"Unnamed wallet", @"wallet without name");
    }
    [[NSUserDefaults standardUserDefaults] setValue:name forKey:[NSString stringWithFormat:@"%@%@",newId,SKYCOIN_WALLET_NAME_KEY_POSTFIX]];
    
    [WalletManager findHighestAddressWithFunds: seed maxNum: DEFAULT_MAX_WALLET_SCAN_ADDRESSES withCallback:^(unsigned long highest, NSError *error) {
            [WalletManager setNumActiveAddresses: highest+1 forWallet: newId]; // +1 because index vs numcount
        seedCallback(newId,error);
    }];
    
}

+ (void) findHighestAddressWithFunds: (NSString*) seed maxNum: (int) maxNum withCallback: (void (^)(unsigned long highest, NSError *error)) highestCallback {
    NSString* addresses = [WalletManager getAddressesForWalletSeed:seed forNumberOfAddresses:maxNum];
    DBGLOG(@"got address json: %@",addresses);
    
    NSError* err;
    NSArray* arr = [NSJSONSerialization JSONObjectWithData:[addresses dataUsingEncoding:NSUTF8StringEncoding] options:0 error:&err];
    if (err != nil) {
        // TODO: bad address json. warn?
        highestCallback(0, err);
        return;
    }
    
    NSMutableArray* addrArr = [[NSMutableArray alloc] initWithCapacity:maxNum];
    for (int i = 0; i < arr.count; i++) {
        NSDictionary* addrDict = arr[i];
        NSString* addrString = addrDict[@"Address"];
        [addrArr addObject:addrString];
    }
    
    // now all addresses for all wallets are in addrArr so we ask the Node for their balances
    [WalletManager getBalancesForAddresses: addrArr withCallback:^(NSDictionary* result, NSError* err) {
        unsigned long highest = 0;
        DBGLOG(@"load address balances callback. error: %@, result: %@",err,result);
        if (err != nil) {
            DBGLOG(@"get balances from Node error: %@",err);
            highestCallback(highest, err);
            return;
        }
        
        for (NSString* addrKey in result.allKeys) {
            NSDictionary* data = result[addrKey];
            NSString* ownerAddr = data[@"address"];
            NSNumber* coins = data[@"coins"]; // droplets
            if (coins.unsignedLongLongValue > 0) {
                unsigned long index = [addrArr indexOfObject:ownerAddr];
                if (index != NSNotFound && index > highest) {
                    highest = index;
                }
            }
        }
        DBGLOG(@"highest address num found with coins: %lu",highest);
        highestCallback(highest, err);
    }];
    
}

+ (NSArray*) getAllExistingWalletIds {
    [SAMKeychain setAccessibilityType:kSecAttrAccessibleWhenUnlocked];
    NSString* commaSeparatedList = [SAMKeychain passwordForService:SKYCOIN_KEYCHAIN_SERVICE account:WALLET_IDS_ACCOUNT];
    NSArray* list = [commaSeparatedList componentsSeparatedByString:SKYCOIN_SEED_KEY_ID_SEPARATOR_TOKEN];
    return list;
}

+ (void) getAllWalletsWithCallback: (void (^)(NSArray* result, NSError *error))callback {
    NSArray* idList = [WalletManager getAllExistingWalletIds];
    __block NSMutableArray* wallets = [[NSMutableArray alloc] initWithCapacity:idList.count];
    
    // this is just to avoid having to scan all wallets and all their addresses every
    // time we add a result object
    __block NSMutableDictionary* revAddrMap = [[NSMutableDictionary alloc] initWithCapacity:idList.count*5];
    
    // first get all addresses for all wallets.
    NSMutableArray* addrArr = [[NSMutableArray alloc] initWithCapacity:idList.count*5];
    for (NSString* walletId in idList) {
        // check if we already have this wallet loaded
        Wallet* loadedWallet = [mAllWallets objectForKey:walletId];
        if (loadedWallet != nil) {
            DBGLOG(@"wallet already loaded, just use that one");
            [wallets addObject:loadedWallet];
            continue;
        }
        
        // make new wallet to hold the new info
        NSString* name = [[NSUserDefaults standardUserDefaults] stringForKey:[NSString stringWithFormat:@"%@%@",walletId,SKYCOIN_WALLET_NAME_KEY_POSTFIX]];
        DBGLOG(@"wallet name %@ : %@", walletId, name);
        Wallet* newWallet = [[Wallet alloc] initWallet:name withId:walletId];
        [mAllWallets setValue:newWallet forKey:walletId]; // put into global wallet cache
        [wallets addObject:newWallet];
        
        NSString* seed = [WalletManager getSeedForWalletId:walletId];
        
        //  This is a local call to Cipher code. No network.
        NSString* addresses = [WalletManager getAddressesForWalletSeed:seed forNumberOfAddresses:(int)[WalletManager getNumActiveAddressesForWallet:walletId]];
        NSError* err;
        NSArray* arr = [NSJSONSerialization JSONObjectWithData:[addresses dataUsingEncoding:NSUTF8StringEncoding] options:0 error:&err];
        for (int i = 0; i < arr.count; i++) {
            NSDictionary* addrDict = arr[i];
            NSString* addrString = addrDict[@"Address"];
            [addrArr addObject:addrString];
            Address* addrObj = [[Address alloc] init];
            addrObj.address = addrString;
            addrObj.index = i;
            [newWallet.addressMap setObject:addrObj forKey:addrString];
            
            //keep a temp ref to the wallet via address so we can get it easily on callback
            [revAddrMap setValue:newWallet forKey:addrString];
        }
    }
    
    // now all addresses for all wallets are in addrArr so we ask the Node for their balances
    [WalletManager getBalancesForAddresses: addrArr withCallback:^(NSDictionary* result, NSError* err) {
        
        DBGLOG(@"load address balances callback. error: %@, result: %@",err,result);
        if (err != nil) {
            // TODO: show error?
            DBGLOG(@"get balances from Node error: %@",err);
            callback(nil, err);
            return;
        }
        
        for (NSString* addrKey in result.allKeys) {
            NSDictionary* data = result[addrKey];
            NSString* ownerAddr = data[@"address"];
            NSNumber* hours = data[@"hours"];
            NSNumber* coins = data[@"coins"]; // droplets
            Wallet* newWallet = [revAddrMap valueForKey:ownerAddr];
            newWallet.totCalculatedCoinHours += hours.longValue;
            newWallet.totDroplets += coins.unsignedLongValue;
            
            Address* addrObj = newWallet.addressMap[ownerAddr];
            addrObj.calculatedHours = hours.unsignedLongValue;
            addrObj.droplets = coins.unsignedLongValue;
        }
        callback(wallets, err);
    }];
}

+ (void) updateSingleWallet: (NSString*) walletId withCallback: (void (^)(Wallet* updated, NSError *error))callback {
    __block Wallet* oldWallet = mAllWallets[walletId];
    if (oldWallet == nil) {
        // bad walletid
        if (callback != nil) {
            callback(nil, nil);
        }
        return;
    }
    
    //  This is a local call to Cipher code. No network.
    NSString* seed = [WalletManager getSeedForWalletId:walletId];
    NSString* addresses = [WalletManager getAddressesForWalletSeed:seed forNumberOfAddresses:(int)[WalletManager getNumActiveAddressesForWallet:walletId]];
    NSError* err;
    NSArray* arr = [NSJSONSerialization JSONObjectWithData:[addresses dataUsingEncoding:NSUTF8StringEncoding] options:0 error:&err];
    NSMutableArray* addrArr = [[NSMutableArray alloc] initWithCapacity:(int)[WalletManager getNumActiveAddressesForWallet:walletId]];
    
    int counter = 0;
    for (NSDictionary* addrDict in arr) {
        NSString* addrString = addrDict[@"Address"];
        [addrArr addObject:addrString];
        // check for newly added address that might have 0 balance
        if ([oldWallet.addressMap objectForKey:addrString] == nil) {
            Address* addrObj = [[Address alloc] init];
            addrObj.address = addrString;
            addrObj.index = counter;
            oldWallet.addressMap[addrString] = addrObj;
        }
        counter++;
    }
    // now all addresses for the wallet is in addrArr so we ask a Node for the balances
    [WalletManager getBalancesForAddresses: addrArr withCallback:^(NSDictionary* result, NSError* err) {
        
        DBGLOG(@"load address balances callback. error: %@, result: %@",err,result);
        if (err != nil) {
            // TODO: show error?
            DBGLOG(@"get balances from Node error: %@",err);
            if (callback != nil) {
                callback(nil, err);
            }
            return;
        }
        
        oldWallet.totCoinHours = 0L;
        oldWallet.totCalculatedCoinHours = 0L;
        oldWallet.totDroplets = 0L;
        
        for (NSString* addrKey in result.allKeys) {
            NSDictionary* data = result[addrKey];
            NSString* ownerAddr = data[@"address"];
            NSNumber* hours = data[@"hours"];
            NSNumber* coins = data[@"coins"];
            oldWallet.totCalculatedCoinHours += hours.unsignedLongValue;
            oldWallet.totDroplets += coins.unsignedLongValue;
            
            Address* addrObj = oldWallet.addressMap[ownerAddr];
            addrObj.calculatedHours = hours.unsignedLongValue;
            addrObj.droplets = coins.unsignedLongValue;
        }
        if (callback != nil) {
            callback(oldWallet, nil);
        }
    }];
}

+ (NSString*) getSeedForWalletId: (NSString*) walletId {
    [SAMKeychain setAccessibilityType:kSecAttrAccessibleWhenUnlocked];
    DBGLOG(@"fetching seed for wallet %@",walletId);
    NSString* seed = [SAMKeychain passwordForService:SKYCOIN_KEYCHAIN_SERVICE account:walletId];
    //DBGLOG(@"got seed '%@'",seed);
    return seed;
}

+ (NSString*) generateNewWallet {
    NSError* err;
    NSString* res = MobileNewWordSeed(&err);
    if (err == nil) {
        return res;
    }
    DBGLOG(@"failed to generate seed: %@",err.localizedDescription);
    return nil; // TODO: report error
}

+ (void) getBalancesForAddresses: (NSArray*) addrList withCallback: (void (^)(NSDictionary* result, NSError *error))callback {
    
    if (addrList == nil || addrList.count == 0) {
        DBGLOG(@"no addresses provided");
        callback(nil,nil);
        return;
    }
    
    [SkyService getBalanceForAddresses:addrList success: ^(NSURLSessionTask *task, id responseObject) {
        DBGLOG(@"got balances for addresses %@", responseObject);
        // each address can have any number of uotx so we store them in a map
        // we only look at confirmed transactions
        // TODO: deal with unconfirmed incoming/outgoing
        NSMutableDictionary* addrMap = ((NSMutableDictionary*) responseObject)[@"addresses"];
        NSMutableDictionary* addrResultDict = [[NSMutableDictionary alloc] init];
        for (NSString* addr in addrMap.allKeys) {
            NSDictionary* singleAddrBal = addrMap[addr];
            // COnfirmed
            NSDictionary* singleAddrConfirmed = singleAddrBal[@"confirmed"];
            
            NSNumber* hours = singleAddrConfirmed[@"hours"]; // unsigned long
            NSNumber* coins = singleAddrConfirmed[@"coins"]; // droplets, unsigned long
            
            NSMutableDictionary* balanceDict = addrResultDict[addr];
            if (balanceDict == nil) {
                balanceDict = [[NSMutableDictionary alloc] init];
                addrResultDict[addr] = balanceDict;
                balanceDict[@"address"] = addr;
            }
            
            balanceDict[@"hours"] = hours;
            balanceDict[@"coins"] = coins; // droplets
            addrResultDict[addr] = balanceDict;
        }
        callback(addrResultDict, nil);
        
    } failure:^(NSURLSessionTask *operation, NSError *error) {
        DBGLOG(@"Error getting outputs: %@", error);
        callback(nil,error);
    }];
    
}



+ (NSString*) getAddressesForWalletSeed: (NSString*) seed forNumberOfAddresses: (int) numAddr {
    NSError* err;
    NSString* addr = MobileGetAddresses(seed, numAddr, &err);
    //DBGLOG(@"addresses %@",addr);
    return addr;
}

+ (NSString*) getOutputsForWalletSeed: (NSString*) seed forNumberOfAddresses: (int) numAddr {
    //NSError* err;
    NSString* addr = @"";// MobileGetOutputs(seed, numAddr, &err);
    /*DBGLOG(@"outputs %@",addr);*/
    return addr;
}

+ (void) send: (Wallet*) wallet toDestination: (NSString*) address withAmount: (unsigned long) droplets burn: (int) burnFactor withCallback: (void (^)(NSString* result, NSError *error, int code))callback {
    
    // want to load so check internet
    if (![[AFNetworkReachabilityManager sharedManager] isReachable]) {
        
        callback(NSLocalizedString(@"No internet connection", @"no internet connection avaiable"), nil, RES_NETWORK_ERROR);
        return;
    }
    
    /**********************************************/
    // fetch all utxos for the entire wallet
    
    if (wallet == nil || wallet.addressMap == nil || wallet.addressMap.allKeys.count == 0) {
        // empty wallet
        callback(NSLocalizedString(@"Wallet has no addresses", @""), nil, RES_NO_ADDRESS_IN_WALLET_ERROR);
        return;
    }
    __block Wallet* localWallet = wallet;
    
    [SkyService getUtxosForAddresses:wallet.addressMap.allValues success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable responseObject) {
        
        if (responseObject == nil) {
            DBGLOG("network error");
            
            callback(NSLocalizedString(@"Could not get wallet info from network node", @""),nil, RES_NETWORK_ERROR);
            return;
        }
        
        NSDictionary* res = (NSDictionary*) responseObject;
        NSArray* headOutputs = res[@"head_outputs"];
        if (headOutputs == nil || headOutputs.count == 0) {
            
            callback(NSLocalizedString(@"The wallet has zero balance", @""),nil, RES_NOT_ENOUGH_COINS_ERROR);
            return;
        }
        
        NSMutableArray* utxoArr = [[NSMutableArray alloc] initWithCapacity:headOutputs.count];
        for (NSDictionary* utdict in headOutputs) {
            Utxo* ut = [[Utxo alloc] initWithDict: utdict];
            [utxoArr addObject:ut];
        }
        
        InputsPackage* inputs = [WalletManager selectTransactionInputs:utxoArr dropletsToSend:droplets withCallback:callback];
        if (inputs == nil) {
            // callback has been made
            return; // abort
        }
        
        NSString* changeAddress = ((Address*)localWallet.addressMap.allValues[0]).address;
        
        NSArray<TransactionOutput*>* outputs = [WalletManager buildTransactionOutputs:inputs amount:droplets toAddress:address change: changeAddress burn: burnFactor];
        
        // get secret key for address owning the utxo
        [WalletManager fillWalletAddresses:inputs.inputs withId:localWallet.walletId];
        
        DBGLOG(@"phew, all done. Build TX!");
        NSError* jsonError;
        NSData *jsonData = [NSJSONSerialization dataWithJSONObject:[inputs convertInputsToDicts]
                                                           options:NSJSONWritingPrettyPrinted
                                                             error:&jsonError];
        NSString* inputsJson = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        jsonData = [NSJSONSerialization dataWithJSONObject:[TransactionOutput convertOutputsToDicts:outputs]
                                                           options:NSJSONWritingPrettyPrinted
                                                             error:&jsonError];
        NSString* outputsJson = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        
        NSError* signingError;
        NSString* signedRawTx = MobilePrepareTransaction(inputsJson, outputsJson, &signingError);
        if (signingError != nil) {
            DBGLOG(@"tx building error: %@", signingError);
            callback(nil, signingError, RES_BUILD_TRANSACTION_ERROR);
            return;
        }
        DBGLOG(@"signed raw tx: %@", signedRawTx);
        
        [SkyService postRawTransaction:signedRawTx success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable result) {
            
            if (result == nil) {
                callback(nil,nil,RES_TRANSACTION_SERVER_ERROR);
                return;
            }
            
            NSData* data = (NSData*) result;
            NSString* txid = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            
            DBGLOG(@"posted tx result: %@", txid);
            txid = [txid stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"\""]];
            callback(txid,nil,RES_OK);
        } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
            DBGLOG(@"ERROR: signed raw tx: %@", error);
            DBGLOG(@"ERROR: response: %@", task.response);
            callback(nil,error,RES_TRANSACTION_SERVER_ERROR);
        }];
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        DBGLOG("network error: %@",error);
        callback(nil,error,RES_FAILED_TO_FETCH_UTXO_ERROR);
    }];
}

+ (void) advancedSend: (Wallet*) wallet withUxos: (NSArray<Utxo*>*) selectedInputs toAddress: (NSString*) address changeAddress: (NSString*) changeAddress withAmount: (unsigned long) dropletsAmount hoursToSend: (unsigned long) hoursToSend burn: (int) burnFactor withCallback: (void (^)(NSString* result, NSError *error, int code))callback {

    
    InputsPackage* inputsToUse = [WalletManager makeUtxosToInputs:selectedInputs];
    DBGLOG(@"using inputs %@",inputsToUse);
    
    NSArray<TransactionOutput*>* outputs = [WalletManager advancedBuildTransactionOutputs:inputsToUse amount:dropletsAmount toAddress:address change:changeAddress hoursToSend:hoursToSend burn:burnFactor];
    
    // get secret key for address owning the utxo
    [WalletManager fillWalletAddresses:inputsToUse.inputs withId:wallet.walletId];
    
    DBGLOG(@"phew, all done. Build TX!");
    NSError* jsonError;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:[inputsToUse convertInputsToDicts]
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&jsonError];
    NSString* inputsJson = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    jsonData = [NSJSONSerialization dataWithJSONObject:[TransactionOutput convertOutputsToDicts:outputs]
                                               options:NSJSONWritingPrettyPrinted
                                                 error:&jsonError];
    NSString* outputsJson = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    
    NSError* signingError;
    NSString* signedRawTx = MobilePrepareTransaction(inputsJson, outputsJson, &signingError);
    DBGLOG(@"signed raw tx: %@", signedRawTx);
    if (signingError != nil) {
        DBGLOG(@"tx building error: %@", signingError);
        callback(nil, signingError, RES_BUILD_TRANSACTION_ERROR);
        return;
    }
    
    
    // post that shit
    [SkyService postRawTransaction:signedRawTx success:^(NSURLSessionDataTask * _Nonnull task, id _Nullable result) {
        
        if (result == nil) {
            callback(nil,nil,RES_TRANSACTION_SERVER_ERROR);
            return;
        }
        
        NSData* data = (NSData*) result;
        NSString* txid = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        
        DBGLOG(@"posted tx result: %@", txid);
        txid = [txid stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"\""]];
        callback(txid,nil,RES_OK);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        DBGLOG(@"ERROR: signed raw tx: %@", error);
        DBGLOG(@"ERROR: response: %@", task.response);
        callback(nil,error,RES_TRANSACTION_SERVER_ERROR);
    }];
    
    
}

+ (void) saveBackendUrl: (NSString*) url {
    DBGLOG(@"updating backend url to %@",url);
    //MobileSetBackendNodeAddress(url);
}

+ (InputsPackage*) selectTransactionInputs: (NSArray<Utxo*>*) inputs dropletsToSend: (unsigned long) droplets withCallback: (void (^)(NSString* result, NSError *error, int code))callback {
    
    unsigned long used = 0;
    
    if (droplets < 1) {
        DBGLOG(@"amount too small");
        callback(nil,nil, RES_AMOUNT_TOO_SMALL_ERROR);
        return nil;
    }
    
    /* loop though utxos and pick until we have the required amount */
    // 1 sort descending on SKY amount
    NSArray<Utxo*>* sorted = [inputs sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
        
        unsigned long bal1 = ((Utxo*)obj1).coins;
        unsigned long bal2 = ((Utxo*)obj2).coins;
        
        if (bal1 == bal2) {
            return NSOrderedSame;
        }
        
        // this is reversed because the api orders ascending but we want descending
        return bal1 > bal2 ? NSOrderedAscending : NSOrderedDescending;
    }];
    for (Utxo* utxo in sorted) {
        DBGLOG(@"Sorted utxo %lu", utxo.coins);
    }
    
    NSMutableArray<Utxo*>* useThese = [[NSMutableArray<Utxo*> alloc] initWithCapacity:5];
    
    // first find the biggest utxo with at least 1 Coin Hour
    for (Utxo* utxo in sorted) {
        unsigned long calc = utxo.calcHours;
        if (calc > 0) {
            [useThese addObject:utxo];
            DBGLOG(@"using utxo %@",utxo);
            break;
        }
    }
    
    if (useThese.count == 0) {
        // no coin hours available in wallet
        DBGLOG(@"no coin hours in wallet abort tx building");
        callback(nil,nil,RES_NOT_ENOUGH_COIN_HOURS_ERROR);
        return nil;
    }
    
    used = useThese[0].coins;
    if (used >= droplets) {
        // enough to cover the amount
        return [WalletManager makeUtxosToInputs:useThese];
    }
    DBGLOG(@"remaining droplets: %ld",droplets - used);
    
    // need more utxos, check all with 0 coin hours
    for (Utxo* utxo in sorted) {
        if (![useThese containsObject:utxo] && utxo.calcHours == 0) {
            [useThese addObject: utxo];
            DBGLOG(@"also using utxo %@", utxo);
            used += utxo.coins;
            
            if (used >= droplets) {
                break;
            }
            DBGLOG(@"remaining droplets: %ld",droplets - used);
        }
    }
    DBGLOG(@"remaining droplets: %ld",droplets - used);
    if (used >= droplets) {
        return [WalletManager makeUtxosToInputs:useThese];
    }
    
    // need even more utxos, check all with any coin hours
    for (Utxo* utxo in sorted) {
        if (![useThese containsObject:utxo]) {
            [useThese addObject: utxo];
            DBGLOG(@"also using utxo %@", utxo);
            used += utxo.coins;
            if (used >= droplets) {
                break;
            }
            DBGLOG(@"remaining droplets: %ld",droplets - used);
        }
    }
    DBGLOG(@"remaining droplets: %ld",droplets - used);
    if (used >= droplets) {
        return [WalletManager makeUtxosToInputs:useThese];
    }
    
    DBGLOG(@"insufficient balance");
    // TODO: popup
    callback(nil,nil, RES_NOT_ENOUGH_COINS_ERROR);
    return nil;
}

+ (InputsPackage*) makeUtxosToInputs: (NSArray<Utxo*>*) txos {
    InputsPackage* res = [InputsPackage new];
    res.inputs = [[NSMutableArray<TransactionInput*> alloc] initWithCapacity:txos.count];
    res.utxos =  [[NSMutableArray<Utxo*> alloc] initWithCapacity:txos.count];
    
    for (int i = 0; i < txos.count; i++) {
        Utxo* utx = [txos objectAtIndex:i];
        TransactionInput* inp = [TransactionInput new];
        inp.txhash = utx.utxoHash;
        inp.owningAddress = utx.address;
        inp.secret = nil;
        [res.inputs addObject:inp];
        [res.utxos addObject:utx];
        res.consumedDroplets += utx.coins;
        res.consumedHours += utx.calcHours;
    }
    
    return res;
}

+ (NSArray<TransactionOutput*>*) buildTransactionOutputs: (InputsPackage*) inputs amount:(unsigned long) droplets toAddress: (NSString*) toAddress change: (NSString*) changeAddress burn: (int) burnFactor {
    
    unsigned long change = inputs.consumedDroplets - droplets;
    
    long hoursToBurn = (long) ceil(inputs.consumedHours / (double)burnFactor);
    
    NSMutableArray<TransactionOutput*>* outs = [NSMutableArray new];
    if (change > 0) {
        DBGLOG(@"change: %lu",change);
        outs[0] = [TransactionOutput new];
        outs[0].address = toAddress;
        outs[0].coins = droplets;
        
        unsigned long totCHChange = inputs.consumedHours - hoursToBurn;
        int remains = totCHChange % 2;
        outs[0].hours = remains + (inputs.consumedHours - hoursToBurn) / 2;
        
        outs[1] = [TransactionOutput new];
        outs[1].address = changeAddress;
        outs[1].coins = change;
        outs[1].hours = (inputs.consumedHours - hoursToBurn) / 2;
    } else {
        // special case. No SKY change exists so we cant make a change transaction with 25%
        // of the remaining coin hours. This means all un-burnt goes to the receiver.
        DBGLOG(@"no change, send all CH to receiver");
        outs[0] = [TransactionOutput new];
        outs[0].address = toAddress;
        outs[0].coins = droplets;
        outs[0].hours = inputs.consumedHours - hoursToBurn;
    }
    
    return outs;
    
}

+ (NSArray<TransactionOutput*>*) advancedBuildTransactionOutputs: (InputsPackage*) inputs amount:(unsigned long) droplets toAddress: (NSString*) toAddress change: (NSString*) changeAddress hoursToSend: (unsigned long) hoursToSend burn: (int) burnFactor {
    
    unsigned long change = inputs.consumedDroplets - droplets;
    
    unsigned long hoursToBurn = (unsigned long) ceil(inputs.consumedHours / (double)burnFactor);
    
    NSMutableArray<TransactionOutput*>* outs = [NSMutableArray new];
    if (change > 0) {
        DBGLOG(@"change: %lu",change);
        
        outs[0] = [TransactionOutput new];
        outs[0].address = toAddress;
        outs[0].coins = droplets;
        outs[0].hours = hoursToSend;
        
        outs[1] = [TransactionOutput new];
        outs[1].address = changeAddress;
        outs[1].coins = change;
        outs[1].hours = inputs.consumedHours - hoursToSend - hoursToBurn;
        
        DBGLOG(@"send: %lu, burn:%lu, keep:%lu",hoursToSend, hoursToBurn, outs[1].hours);
        
    } else {
        // special case. No SKY change exists so we cant make a change transaction with 25%
        // of the remaining coin hours. This means all un-burnt goes to the receiver.
        DBGLOG(@"no change, send all CH to receiver");
        outs[0] = [TransactionOutput new];
        outs[0].address = toAddress;
        outs[0].coins = droplets;
        outs[0].hours = inputs.consumedHours - hoursToBurn;
        DBGLOG(@"send: %lu, burn: %lu",outs[0].hours, hoursToBurn);
    }
    
    return outs;
    
}


+ (void) fillUtxosWithAddressSecretKey: (NSString*) walletId forInputs: (InputsPackage*) inputsPackage {
    
    /*Wallet tmpWallet = new Wallet();
    
    fillWalletAddresses(ctx, tmpWallet, id);
    
    // now the tmp wallet is filled with address objects including the secret keys
    // make a map of them for easy access
    Map<String, String> secMap = new HashMap<>();
    for (Address ad : tmpWallet.getAddresses()) {
        secMap.put(ad.getAddress(), ad.getSecret());
    }
    
    for (TransactionInput inp : inputsPackage.inputs) {
        Log.d(TAG,"finding secret key for address "+inp.owningAddress);
        inp.secret = secMap.get(inp.owningAddress);
    }
    */
    //now all inps have the secret set, remember to throw them away as soon as you are done with them
}

/**
 * Addresses returned contain secret keys, make sure to clean them
 *
 */
+ (void) fillWalletAddresses: (NSArray<TransactionInput*>*) inputs withId: (NSString*) walletId {
    
    NSString* seed = [WalletManager getSeedForWalletId:walletId];
    NSString* addresses = [WalletManager getAddressesForWalletSeed:seed forNumberOfAddresses:(int)[WalletManager getNumActiveAddressesForWallet:walletId]];
    
    NSError* err;
    NSArray* arr = [NSJSONSerialization JSONObjectWithData:[addresses dataUsingEncoding:NSUTF8StringEncoding] options:0 error:&err];
    
    for (TransactionInput* input in inputs) {
        for (NSDictionary* addrDict in arr) {
            if ([input.owningAddress isEqualToString:addrDict[@"Address"]]) {
                input.secret = addrDict[@"Secret"];
            }
        }
    }
}


@end
