//
//  AdvancedSendPageViewController.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-09.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "AdvancedSendPageViewController.h"
#import "Config/Defines.h"
#import "AdvancedAddressSelectViewController.h"

@interface AdvancedSendPageViewController ()

@end

@implementation AdvancedSendPageViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.addressSelectVC = [self.storyboard instantiateViewControllerWithIdentifier:@"advanced_address"];
    self.addressSelectVC.wallet = self.wallet;
    self.utxoSelectVC = [self.storyboard instantiateViewControllerWithIdentifier:@"advanced_utxo"];
    self.outputConfigVC = [self.storyboard instantiateViewControllerWithIdentifier:@"advanced_output"];
    
    [self setViewControllers:@[self.addressSelectVC] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
    
    self.delegate = self;
    
    self.selectedAddresses = [NSMutableArray<Address*> new];
    self.selectedUtxos = [NSMutableArray<Utxo*> new];
    
    DBGLOG(@"loaded pageview");
}

- (void) nextFromAdressSelect {
    [self setViewControllers:@[self.utxoSelectVC] direction:UIPageViewControllerNavigationDirectionForward animated:YES completion:nil];
}
- (void) nextFromUtxoSelect {
    [self setViewControllers:@[self.outputConfigVC] direction:UIPageViewControllerNavigationDirectionForward animated:YES completion:nil];
}
- (void) backFromUtxoSelect {
    [self setViewControllers:@[self.addressSelectVC] direction:UIPageViewControllerNavigationDirectionReverse animated:YES completion:nil];
}
- (void) backFromConfig {
    [self setViewControllers:@[self.utxoSelectVC] direction:UIPageViewControllerNavigationDirectionReverse animated:YES completion:nil];
}


- (NSInteger)presentationCountForPageViewController:(UIPageViewController *)pageViewController {
    return 3;
}

- (NSInteger)presentationIndexForPageViewController:(UIPageViewController *)pageViewController {
    return 0;
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
