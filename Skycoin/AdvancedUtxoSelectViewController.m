//
//  AdvancedUtxoSelectViewController.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-09.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "AdvancedUtxoSelectViewController.h"
#import "Config/Defines.h"
#import "AdvancedSendPageViewController.h"
#import "Network/SkyService.h"
#import "MBProgressHUD.h"
#import "Utils/Alerts.h"
#import "TableCells/AdvancedUtxoCell.h"
#import "Wallet/WalletUtils.h"
#import "Config/Defines.h"
#import "Utils/ViewUtils.h"
#import "Utils/Preferences.h"

#define BASE_HEIGHT 490.0f;

@interface AdvancedUtxoSelectViewController ()

@end

@implementation AdvancedUtxoSelectViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.view.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    [self.view.layer insertSublayer:gradient atIndex:0];
    
    self.allUtxos = [NSMutableArray<Utxo*> new];
    
    [ViewUtils setShadowOnView:self.backButton];
    self.backButton.layer.cornerRadius = self.backButton.frame.size.height / 2.0;
    [self.backButton setTitle:NSLocalizedString(@"Back","") forState:UIControlStateNormal];
    
    [ViewUtils setShadowOnView:self.nextButton];
    self.nextButton.layer.cornerRadius = self.nextButton.frame.size.height / 2.0;
    [self.nextButton setTitle:NSLocalizedString(@"Next","") forState:UIControlStateNormal];
    
    self.upperContainer.layer.cornerRadius = CORNER_RADIUS;
    self.tableView.layer.cornerRadius = CORNER_RADIUS;
    self.nextButton.enabled = NO;
    
    [ViewUtils setCustomLineSpacing:8 onLabel:self.infoText forString:NSLocalizedString(@"advanced step2", @"")];
    
}

- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self loadUtxos];
}

- (void) loadUtxos {
    
    __block AdvancedSendPageViewController* parent = (AdvancedSendPageViewController*) self.parentViewController;
    
    
    if (parent.selectedAddresses == nil || parent.selectedAddresses.count == 0) {
        return;
    }
    
    [MBProgressHUD showHUDAddedTo:self.view animated:YES];
    
    self.totalSky.text = @"0";
    self.totalHours.text = @"0";
    self.hoursBurned.text = @"0";
    self.hoursToSend.text = @"0";
    [parent.selectedUtxos removeAllObjects];
    [self.allUtxos removeAllObjects];
    [self.tableView reloadData];
    
    // start send process by first querying server configuration
    [SkyService getNodeRules:^(NSURLSessionDataTask *task, id resultObject) {
        DBGLOG(@"got node rules: %@",resultObject);
        [MBProgressHUD hideHUDForView:self.view animated:YES];
        if (resultObject == nil) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                body:NSLocalizedString(@"No node rules", @"") button:NSLocalizedString(@"OK", @"ok")];
            return;
        }
        
        NSDictionary* data = (NSDictionary*) resultObject;
        
        if (data[@"user_verify_transaction"] != nil) {
            NSDictionary* rules = data[@"user_verify_transaction"];
            int burn = ((NSNumber*) rules[@"burn_factor"]).intValue;
            DBGLOG(@"pinged node health burn %d",burn);
            [Preferences setBurnFactor:burn];
            
            int decimals = ((NSNumber*) rules[@"max_decimals"]).intValue;
            DBGLOG(@"pinged node health maxdecimals %d",decimals);
            [Preferences setMaxDecimals:decimals];
        } else {
            // 0.24 does not return any userVerifyTxRules so if all else is fine
            // but we dont get any we assume 0.24 and default to burn=2 and maxdec = 3
            //
            // TODO: we no longer support 0.24 so this should be removed
            if (data[@"version"] == nil ||
                ((NSDictionary*)data[@"version"])[@"version"] == nil ||
                [((NSString*)((NSDictionary*)data[@"version"])[@"version"]) hasPrefix:VERSION_24]) {
                DBGLOG(@"no info but node is v0.24 so assume defaults");
                [Preferences setBurnFactor:DEFAULT_BURN];
                [Preferences setMaxDecimals:DEFAULT_MAX_DECIMALS];
            } else {
                // this is only if we dont have userVerifyTxRules and version is not 0.24
                // should never happen unless Node is a weird version
                DBGLOG(@"got weird node rules, skipping Send");
                [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                    body:NSLocalizedString(@"No node rules", @"") button:NSLocalizedString(@"OK", @"ok")];
                return;
            }
        }
        
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        // got info, now load utxos
        [SkyService getUtxosForAddresses:parent.selectedAddresses success:^(NSURLSessionDataTask* task, id responseObject) {
            
            [MBProgressHUD hideHUDForView:self.view animated:YES];
            
            if (responseObject == nil) {
                DBGLOG("network error");
                
                [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"err") body:NSLocalizedString(@"utxo load fail",@"utxo") button:NSLocalizedString(@"OK",@"ok")];
                return;
            }
            
            NSDictionary* res = (NSDictionary*) responseObject;
            NSArray* headOutputs = res[@"head_outputs"];
            if (headOutputs == nil || headOutputs.count == 0) {
                [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Info",@"info") body:NSLocalizedString(@"The wallet has zero balance",@"no_coins") button:NSLocalizedString(@"OK",@"ok")];
                return;
            }
            
            for (NSDictionary* utdict in headOutputs) {
                Utxo* ut = [[Utxo alloc] initWithDict: utdict];
                [self.allUtxos addObject:ut];
            }
            DBGLOG(@"loaded utxos %@",self.allUtxos);
            [self.tableView reloadData];
            [self updateTableHeight];
        } failure:^(NSURLSessionDataTask* task, NSError* error) {
            [MBProgressHUD hideHUDForView:self.view animated:YES];
            
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"err") body: error == nil ? [error description] : NSLocalizedString(@"Network error",@"network") button:NSLocalizedString(@"OK",@"ok")];
            [self updateTableHeight];
            return;
        }];
        
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        DBGLOG(@"failed to load node rules %@",error);
        [MBProgressHUD hideHUDForView:self.view animated:NO];
        [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                            body:NSLocalizedString(@"No node rules", @"") button:NSLocalizedString(@"OK", @"ok")];
        
    }];

}

- (void) viewDidLayoutSubviews {
    [self updateTableHeight];
}

- (void) updateTableHeight {
    // set table frame height to its content height so it shows all addresses
    CGRect frame = self.tableView.frame;
    frame.size.height = self.tableView.contentSize.height;
    self.tableView.frame = frame;
    self.tableHeightConstraint.constant = frame.size.height;
    [self.tableView setNeedsLayout];
    
    CGRect frame2 = self.scrollContainer.frame;
    frame2.size.height = frame.size.height + BASE_HEIGHT;
    self.scrollContainer.frame = frame2;
    self.scrollContainerConstraint.constant = frame2.size.height;
    [self.scrollContainer setNeedsLayout];
    DBGLOG(@"table content %f scroll container %f",frame.size.height, frame2.size.height);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    AdvancedUtxoCell* cell = [tableView dequeueReusableCellWithIdentifier:@"adv_utxo"];
    Utxo* utxo = [self.allUtxos objectAtIndex:indexPath.row];
    
    cell.addrLabel.text = utxo.address;
    cell.coins.text = [WalletUtils formatDecimalWithSuffix:utxo.coins / 1000000.0 useCompact:NO];
    cell.hours.text = [NSNumber numberWithUnsignedLong:utxo.calcHours].stringValue;
    
    return cell;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.allUtxos != nil ? self.allUtxos.count : 0;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return nil;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 72.0f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self updateSelectedBalances: tableView];
}
- (void)tableView:(UITableView *)tableView didDeselectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self updateSelectedBalances: tableView];
}
- (void) updateSelectedBalances: (UITableView*) tableView {
    AdvancedSendPageViewController* parent = (AdvancedSendPageViewController*) self.parentViewController;
    
    [parent.selectedUtxos removeAllObjects];
    
    NSArray<NSIndexPath*>* selected = [tableView indexPathsForSelectedRows];
    
    unsigned long coins = 0;
    unsigned long hours = 0;
    
    for (NSIndexPath* path in selected) {
        Utxo* data = [self.allUtxos objectAtIndex:path.row];
        [parent.selectedUtxos addObject:data];
        
        coins += data.coins;
        hours += data.calcHours;
    }
    
    self.totalSky.text = [NSString stringWithFormat:@"%.3f",coins/1000000.0];
    self.totalHours.text = [NSString stringWithFormat:@"%lu",hours];
    
    long burn = [Preferences getBurnFactor];
    unsigned long hoursToBurn = (long) ceil(hours / (double)burn);
    self.hoursBurned.text = [NSString stringWithFormat:@"%lu",hoursToBurn];
    self.hoursToSend.text = [NSString stringWithFormat:@"%lu",hours - hoursToBurn];
    
    [self updateNavButtons: coins];
}

- (void) updateNavButtons: (unsigned long) coins {
    if (coins > 0) {
        self.nextButton.enabled = YES;
    } else {
        self.nextButton.enabled = NO;
    }
}


- (IBAction) next: (id) sender {
    AdvancedSendPageViewController* pc = (AdvancedSendPageViewController*) self.parentViewController;
    [pc nextFromUtxoSelect];
}
- (IBAction) cancel: (id) sender {
    AdvancedSendPageViewController* pc = (AdvancedSendPageViewController*) self.parentViewController;
    [pc backFromUtxoSelect];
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
