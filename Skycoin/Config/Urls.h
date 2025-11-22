//
//  Urls.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-25.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#include "SkyNodes.h"

#ifndef Urls_h
#define Urls_h

#define API_GET_TRANSACTIONS_FOR_ADDRESS @"/api/v1/explorer/address"
#define API_GET_OUTPUTS_FOR_ADDRESSES @"/api/v1/outputs" // addrs is a comma-separated list
#define API_GET_BALANCE_FOR_ADDRESSES @"/api/v1/balance" // addrs is a comma-separated list
#define API_POST_RAW_TX @"/api/v1/injectTransaction"
#define API_GET_NODE_HEALTH @"/api/v1/health"
#define API_GET_NODE_VERSION @"/api/v1/version"
#define API_GET_FULL_TRANSACTIONS @"/api/v1/transactions"


#define CMC_API_URL @"https://api.coinmarketcap.com"
#define API_GET_SKY_INFO @"/v2/ticker/1619/"

#define CP_API_URL @"https://api.coinpaprika.com/v1"
#define CP_API_GET_SKY_INFO @"/tickers/sky-skycoin"


#endif /* Urls_h */
