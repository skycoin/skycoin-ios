//
//  CMCService.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-09-07.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "CMCService.h"
#import "Urls.h"
#import "AFNetworking.h"
#import "Defines.h"
#import "Preferences.h"

@implementation CMCService

+ (void) getSkyInfoWithCallback: (void (^)(BOOL success))callback {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSString* url = [NSString stringWithFormat:@"%@%@", CMC_API_URL , API_GET_SKY_INFO];
    
    [manager GET: url parameters:nil progress:nil success: ^(NSURLSessionTask *task, id responseObject) {
        DBGLOG(@"got sky info %@", responseObject);
        
        /*
        "data": {
            "id": 1619,
            "name": "Skycoin",
            "symbol": "SKY",
            "website_slug": "skycoin",
            "rank": 135,
            "circulating_supply": 10000000.0,
            "total_supply": 25000000.0,
            "max_supply": 100000000.0,
            "quotes": {
                "USD": {
                    "price": 3.1855723275,
                    "volume_24h": 620717.459461588,
                    "market_cap": 31855723.0,
                    "percent_change_1h": -4.1,
                    "percent_change_24h": 1.38,
                    "percent_change_7d": -26.61
                }
            },
            "last_updated": 1536318987
        },
        "metadata": {
            "timestamp": 1536318490,
            "error": null
        }*/
        
        NSMutableDictionary* data = ((NSMutableDictionary*) responseObject)[@"data"];
        NSMutableDictionary* quotes = (NSMutableDictionary*) data[@"quotes"];
        NSMutableDictionary* usd = (NSMutableDictionary*) quotes[@"USD"];
        NSNumber* price = (NSNumber*) usd[@"price"];
        [Preferences setSkycoinFiatPrice:price.floatValue];
        callback(true);
    } failure:^(NSURLSessionTask *operation, NSError *error) {
        DBGLOG(@"Error getting fiat price: %@", error);
        callback(false);
    }];
    
    
    
}


@end
