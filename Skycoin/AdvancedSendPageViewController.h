//
//  AdvancedSendPageViewController.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-09.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Model/Wallet.h"
#import "AdvancedAddressSelectViewController.h"
#import "AdvancedUtxoSelectViewController.h"
#import "AdvancedConfigureOutputsViewController.h"
#import "Model/Address.h"
#import "Model/Utxo.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdvancedSendPageViewController : UIPageViewController <UIPageViewControllerDelegate>

@property (nonatomic, strong) AdvancedAddressSelectViewController* addressSelectVC;
@property (nonatomic, strong) AdvancedUtxoSelectViewController* utxoSelectVC;
@property (nonatomic, strong) AdvancedConfigureOutputsViewController* outputConfigVC;

@property (nonatomic, strong) Wallet* wallet;
@property (nonatomic, strong) NSMutableArray<Address*>* selectedAddresses;
@property (nonatomic, strong) NSMutableArray<Utxo*>* selectedUtxos;

- (void) nextFromAdressSelect;
- (void) nextFromUtxoSelect;
- (void) backFromUtxoSelect;
- (void) backFromConfig;

@end


NS_ASSUME_NONNULL_END
