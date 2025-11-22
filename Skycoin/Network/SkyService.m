//
//  SkyService.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-08-14.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "SkyService.h"
#import "AFNetworking.h"
#import "../Utils/AppSecurity.h"
#import "Defines.h"
#import "Urls.h"
#import "Address.h"

@implementation SkyService

+ (void) getBalanceForAddresses: (NSArray*) addresses success:(void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSString* url = [NSString stringWithFormat:@"%@%@",[AppSecurity loadNodeAddr], API_GET_BALANCE_FOR_ADDRESSES];
    
    NSString* addrString = addresses[0];
    for (int i = 1; i < addresses.count; i++) {
        addrString = [NSString stringWithFormat:@"%@,%@", addrString, addresses[i]];
    }
    
    DBGLOG(@"addrlist substring %@",addrString);
    
    NSDictionary* params = @{@"addrs" : addrString};
    
    [manager GET: url parameters:params progress:nil success:success failure:failure];
    
}


+ (void) getUtxosForAddresses: (NSArray*) addresses success:(void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSString* url = [NSString stringWithFormat:@"%@%@",[AppSecurity loadNodeAddr], API_GET_OUTPUTS_FOR_ADDRESSES];
    
    NSString* addrString = ((Address*) addresses[0]).address;
    for (int i = 1; i < addresses.count; i++) {
        addrString = [NSString stringWithFormat:@"%@,%@", addrString, ((Address*) addresses[i]).address];
    }
    
    DBGLOG(@"addrlist substring %@",addrString);
    
    NSDictionary* params = @{@"addrs" : addrString};
    
    [manager GET: url parameters:params progress:nil success:success failure:failure];
}

+ (void) postRawTransaction: (NSString*) rawTx success:(void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    manager.responseSerializer = [AFHTTPResponseSerializer serializer];
    NSString* url = [NSString stringWithFormat:@"%@%@",[AppSecurity loadNodeAddr], API_POST_RAW_TX];
    
    NSDictionary* params = @{@"rawtx" : rawTx};
    [manager POST:url parameters:params progress:nil success:success failure:failure];
}

+ (void) getTransactionsForAddress: (NSString*) address success:(void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSString* url = [NSString stringWithFormat:@"%@%@",[AppSecurity loadNodeAddr], API_GET_TRANSACTIONS_FOR_ADDRESS];
    
    NSDictionary* params = @{@"address" : address};
    [manager GET: url parameters:params progress:nil success:success failure:failure];
    
}

+ (void) getFullTransactionsForAddresses: (NSArray*) addresses success:(void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSString* url = [NSString stringWithFormat:@"%@%@",[AppSecurity loadNodeAddr], API_GET_FULL_TRANSACTIONS];
    
    //make params
    NSString* addrStr = @"";
    if (addresses.count > 0) {
        for (NSString* ad in addresses) {
            addrStr = [NSString stringWithFormat:@"%@,%@",addrStr,ad];
        }
        // remove leading comma
        addrStr = [addrStr substringFromIndex:1];
    }
    
    NSDictionary* params = @{@"verbose":@YES,
                             @"confirmed":@1,
                             @"addrs": addrStr};
    
    DBGLOG(@"final tx history v25 params %@",params);
    
    [manager GET: url parameters:params progress:nil success:success failure:failure];
}


+ (void) getNodeVersion: (void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSString* url = [NSString stringWithFormat:@"%@%@",[AppSecurity loadNodeAddr], API_GET_NODE_VERSION];
    
    [manager GET: url parameters:nil progress:nil success:success failure:failure];
    
}

+ (void) getNodeRules: (void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSString* url = [NSString stringWithFormat:@"%@%@",[AppSecurity loadNodeAddr], API_GET_NODE_HEALTH];
    
    [manager GET: url parameters:nil progress:nil success:success failure:failure];
    
}

+ (void) getNodeRulesForUrl: (NSString*) urlStr withSuccess: (void (^)(NSURLSessionDataTask * _Nonnull, id _Nullable))success failure:(void (^)(NSURLSessionDataTask * _Nullable, NSError * _Nonnull))failure {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    NSString* url = [NSString stringWithFormat:@"%@%@",urlStr, API_GET_NODE_HEALTH];
    
    [manager GET: url parameters:nil progress:nil success:success failure:failure];
    
}


@end
