//
//  WalletDetailsViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-16.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "WalletDetailsViewController.h"
#import "Config/Defines.h"
#import "Wallet/WalletManager.h"
#import "Wallet/WalletUtils.h"
#import "SendViewController.h"
#import "ReceiveViewController.h"
#import "Utils/Alerts.h"
#import "AFNetworking.h"
#import "Config/Urls.h"
#import "TableCells/TransactionsCell.h"
#import "Utils/Formatter.h"
#import "Model/Address.h"
#import "Utils/AppSecurity.h"
#import "TransactionInfoViewController.h"
#import "Utils/ViewUtils.h"
#import "AddressDetailsViewController.h"
#import "SkyService.h"
#import "Preferences.h"

@interface WalletDetailsViewController ()

@end

@implementation WalletDetailsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    // simple empty-message view will be hidden if transactions exist
    self.emptyView = [[UIView alloc] initWithFrame: CGRectMake(0,0, self.transactionsTable.frame.size.width,self.transactionsTable.frame.size.height)];
    self.emptyView.backgroundColor = [UIColor clearColor];
    self.emptyLabel = [[UILabel alloc] initWithFrame:CGRectMake(self.transactionsTable.frame.size.width / 2 - 75, 64, 150, 70)];
    self.emptyLabel.text = NSLocalizedString(@"No transactions yet", @"");
    self.emptyLabel.numberOfLines = 2;
    self.emptyLabel.backgroundColor = [UIColor clearColor];
    self.emptyLabel.textColor = [UIColor darkGrayColor];
    self.emptyLabel.adjustsFontSizeToFitWidth = YES;
    [self.emptyLabel setTextAlignment:NSTextAlignmentCenter];
    [self.emptyView addSubview:self.emptyLabel];
    self.emptyLabel.hidden = YES;
    self.transactionsTable.backgroundView = self.emptyView;
    
    UILabel* titleView = [[UILabel alloc] init];
    titleView.font = [UIFont fontWithName:@"Skycoin-bold" size:13.0f];
    titleView.text = self.wallet.walletName;
    titleView.textColor = [UIColor whiteColor];
    self.navigationItem.titleView = titleView;
    
    CAGradientLayer* gradient = [CAGradientLayer layer];
    gradient.frame = self.sendButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.sendButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.sendButton];
    [self.sendButton.layer insertSublayer:gradient below: self.sendButton.imageView.layer];
    //[self.sendButton setTitle:NSLocalizedString(@"Send","") forState:UIControlStateNormal];
    
    gradient = [CAGradientLayer layer];
    gradient.frame = self.receiveButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.receiveButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.receiveButton];
    [self.receiveButton.layer insertSublayer:gradient below: self.receiveButton.imageView.layer];
    //[self.receiveButton setTitle:NSLocalizedString(@"Receive","") forState:UIControlStateNormal];
    
    gradient = [CAGradientLayer layer];
    gradient.frame = self.addressButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    //gradient.borderWidth = 0.5f;
    //gradient.borderColor = [UIColor whiteColor].CGColor;
    gradient.cornerRadius = self.addressButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.addressButton];
    [self.addressButton.layer insertSublayer:gradient atIndex:0];
    [self.addressButton setTitle:NSLocalizedString(@"Addresses","") forState:UIControlStateNormal];
    
    self.refresh = [[UIRefreshControl alloc] init];
    [self.refresh addTarget:self action:@selector(reloadWallet) forControlEvents:UIControlEventValueChanged];
    self.transactionsTable.refreshControl = self.refresh;
    self.refresh.enabled = YES;
    self.transactions = [NSMutableArray new];
    self.headerView = [self buildHeader];
    
    [self.walletBalanceSkyLabel setUserInteractionEnabled:YES];
    UITapGestureRecognizer* tap = [[UITapGestureRecognizer alloc] initWithTarget:self action: @selector(switchBalanceFormat:)];
    [self.walletBalanceSkyLabel addGestureRecognizer:tap];
    self.showFullBalance = YES;
    
}

- (void) viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self readValuesFromWallet];
}

- (void) viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.emptyView.frame = CGRectMake(0,0, self.transactionsTable.frame.size.width,self.transactionsTable.frame.size.height);
    self.emptyLabel.frame = CGRectMake(self.emptyView.frame.size.width / 2 - 75, 64, 150, 70);
    self.emptyLabel.hidden = NO;
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.balanceView.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    [self.balanceView.layer insertSublayer:gradient atIndex:0];
}

- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    self.loader.hidden = NO;
    
    [self reloadWallet];
    
}

- (void) reloadWallet {
    if (isReloading) {
        return;
    }
    
    isReloading = YES;
    [WalletManager updateSingleWallet:self.wallet.walletId withCallback: ^(Wallet* updated, NSError *error) {
        self->isReloading = NO;
        self.loader.hidden = YES;
        DBGLOG(@"callback from update single wallet: %@ error: %@",updated, error);
        if (error != nil) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"") body:error.localizedDescription button:NSLocalizedString(@"OK", @"")];
            return;
        }
        [self readValuesFromWallet];
        [self loadTransactionHistory];
    }];
    
}

- (void) loadTransactionHistory {
    
    NSMutableArray* addrList = [[NSMutableArray alloc] initWithArray:self.wallet.addressMap.allKeys];
    
    if (addrList.count == 0) {
        return; // no addresses in wallet
    }
    NSMutableArray<NSString*>* newList = [[NSMutableArray alloc] init];
    // recursively load one address at a time
    [self getTransactionsForAddressList: addrList newList: newList];
}

- (void) getTransactionsForAddressList: (NSMutableArray<NSString*>*) addressArray newList: (NSMutableArray<NSString*>*) newList {
    self->isReloading = YES;
    self.loader.hidden = NO;
    
    [self loadTxHistory: addressArray];
    
    // check if node is running 0.24 or newer
    /*[SkyService getNodeVersion:^(NSURLSessionDataTask *task, id responseObject) {
        
        DBGLOG(@"got node version: %@", responseObject);
        if (responseObject == nil || ![responseObject isKindOfClass:NSDictionary.class]) {
            DBGLOG(@"got no node version, assume 0.24");
            [self.refresh endRefreshing];
            [self loadV24TxHistory: addressArray newList: newList];
            return;
        }
        
        NSDictionary* data = (NSDictionary*)responseObject;
        NSString* versionStr = data[@"version"];
        if (versionStr == nil || [versionStr hasPrefix:VERSION_24]) {
            // old or unknown version fallback to ugly tx history
            [self.refresh endRefreshing];
            [self loadV24TxHistory: addressArray newList: newList];
            return;
        }
        
        // not 0.24, assume shiny new 0.25 or better
        [self.refresh endRefreshing];
        [self loadTxHistory: addressArray];
        
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        DBGLOG(@"Error loading node version: %@", error);
        [self.refresh endRefreshing];
        self->isReloading = NO;
        self.loader.hidden = YES;
        [self.transactions removeAllObjects];
        [self.transactions addObjectsFromArray: newList];
        if (self.transactions == nil || self.transactions.count == 0) {
            self.transactionsTable.backgroundView = self.emptyView;
        } else {
            self.transactionsTable.backgroundView = nil;
        }
        [self.transactionsTable reloadData];
        
    }];*/
    
}

- (void) loadTxHistory: (NSArray*) addressArray {
    DBGLOG(@"using nice 0.25 api");
    [self.refresh beginRefreshing];
    [SkyService getFullTransactionsForAddresses:addressArray success:^(NSURLSessionDataTask *task, id responseObject) {
        DBGLOG(@"got v25v %lu transactions: %@",((NSArray*)responseObject).count, responseObject);
        self->isReloading = NO;
        self.loader.hidden = YES;
        [self.refresh endRefreshing];
        
        NSArray* resList = (NSArray*) responseObject;
        
        NSArray* sorted = [resList sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
            NSDictionary* txn1 = [obj1 valueForKey:@"txn"];
            NSDictionary* txn2 = [obj2 valueForKey:@"txn"];
            unsigned long t1 = ((NSNumber*) [txn1 valueForKey:@"timestamp"]).unsignedLongValue;
            unsigned long t2 = ((NSNumber*) [txn2 valueForKey:@"timestamp"]).unsignedLongValue;
            return (t1 < t2) ? 1 : -1;
        }];
        
            // all addresses loaded, swap new list into transaction list
            [self.transactions removeAllObjects];
            [self.transactions addObjectsFromArray: sorted];
            if (self.transactions == nil || self.transactions.count == 0) {
                self.transactionsTable.backgroundView = self.emptyView;
            } else {
                self.transactionsTable.backgroundView = nil;
            }
            
            [self.transactionsTable reloadData];
            [self.refresh endRefreshing];
        
    } failure:^(NSURLSessionDataTask *task, NSError *error) {
        DBGLOG(@"Error loading transactions: %@", error);
        self->isReloading = NO;
        self.loader.hidden = YES;
        [self.refresh endRefreshing];
    }];
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void) switchBalanceFormat: (id) sender {
    self.showFullBalance = !self.showFullBalance;
    [self readValuesFromWallet];
}


- (void) readValuesFromWallet {
    //self.walletBalanceSkyLabel.text = [NSString stringWithFormat:@"%.3f SKY", self.wallet.totalSkycoin];
    NSString* curStr = NSLocalizedString(@"Currency short name", @"");
    NSString* fullStr = @"";
    
    fullStr = [NSString stringWithFormat:@" %@%@",[WalletUtils formatDecimalWithSuffix:(self.wallet.totDroplets / 1000000.0) useCompact:!self.showFullBalance],curStr];
    
    NSMutableAttributedString* at = [[NSMutableAttributedString alloc] initWithString:fullStr];
    NSRange smallTextRange = [fullStr rangeOfString:curStr];
    [at addAttribute:NSFontAttributeName value: [UIFont fontWithName:@"Skycoin-bold" size:12.0f] range:smallTextRange];
    self.walletBalanceSkyLabel.attributedText = at;
    
    NSString* unit = @"";
    unit = [WalletUtils formatLongWithSuffix:self.wallet.totCalculatedCoinHours useCompact: !self.showFullBalance];
    
    self.walletBalanceHoursLabel.text = [NSString stringWithFormat:@"%@ %@",unit, NSLocalizedString(@"Hours name", @"")];
    
    float fiatPrice = [Preferences getSkycoinFiatPrice];
    if (fiatPrice > 0) {
        self.walletBalanceFiatLabel.text = [NSString stringWithFormat:@"%.2f %@ (%@%.2f)", fiatPrice*(self.wallet.totDroplets / 1000000.0),NSLocalizedString(@"Fiat USD", @""), @"$", fiatPrice];
    } else {
        self.walletBalanceFiatLabel.text = [NSString stringWithFormat:@"? %@", NSLocalizedString(@"Fiat USD", @"")];
    }
    
    self.walletBalanceHoursLabel.layer.cornerRadius = self.walletBalanceHoursLabel.frame.size.height / 2.0;
    self.walletBalanceHoursLabel.clipsToBounds = YES;
    self.walletBalanceHoursLabel.layer.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.1].CGColor;
    
}

/********************
 
 Table view data source
 
 *****************/
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    TransactionsCell* cell = [tableView dequeueReusableCellWithIdentifier:@"transaction_cell"];
    NSDictionary* trans = [self.transactions objectAtIndex:indexPath.row][@"txn"];
    NSArray* outputs = trans[@"outputs"];
    //NSArray* inputs = trans[@"inputs"];
    double totalCoinDelta = [WalletUtils checkTransactionTotalAmount:trans forAddresses:self.wallet.addressMap.allValues];
    NSArray* myRcvAddr = [WalletUtils getReceivingAddressesInTransaction: trans forAdresses:self.wallet.addressMap.allValues];
    
    if (totalCoinDelta >= 0) {
        // RECEIVED COINS
        cell.heading.text = NSLocalizedString(@"Received SKY",@"received sky");
        
        // no burn
        cell.burnIcon.hidden = YES;
        cell.burnLabel.text = @"";
        
        long long totalHoursReceived = [WalletUtils checkTransactionTotalHoursReceived:trans forAddresses:self.wallet.addressMap.allValues];
        
        if (myRcvAddr.count > 0) {
            cell.addrLabel.text = [NSString stringWithFormat:@"%@", myRcvAddr[0]];
        } // else not my tx, should not happen
        
        cell.icon.image = [UIImage imageNamed:@"recv_icon_32"];
        
        cell.hoursLabel.text = [NSString stringWithFormat:@"%@ %@",[WalletUtils formatLongWithSuffix:totalHoursReceived useCompact:YES], NSLocalizedString(@"Hours name",@"")];
        
    } else {
        // SENT COINS
        long long totalHoursSent = [WalletUtils checkTransactionTotalHoursSent:trans excludeAddresses:myRcvAddr];
        
        // show burn
        cell.burnIcon.hidden = NO;
        cell.hoursLabel.text = [NSString stringWithFormat:@"-%@ %@",[WalletUtils formatLongWithSuffix:totalHoursSent useCompact:YES], NSLocalizedString(@"Hours name",@"")];
        
        long long totalHoursIn = [WalletUtils checkTransactionTotalHoursInput:trans];
        long long totalHoursOut = [WalletUtils checkTransactionTotalHoursOutput:trans];
        long long diff = totalHoursIn - totalHoursOut;
        cell.burnLabel.text = [NSString stringWithFormat:@"%@",[WalletUtils formatLongWithSuffix:diff useCompact:YES]];
        
        cell.heading.text = NSLocalizedString(@"Sent SKY", @"sent sky");
        cell.addrLabel.text = [NSString stringWithFormat:@"%@", outputs[0][@"dst"]];
        cell.icon.image = [UIImage imageNamed:@"send_icon_32"];
    }
    NSNumber* ts = trans[@"timestamp"];
    cell.date.text = [Formatter epochToISODate:ts.longValue];
    
    cell.skyLabel.text = [WalletUtils formatDecimalWithSuffix:totalCoinDelta useCompact:YES];
    
    float fiatPrice = [Preferences getSkycoinFiatPrice];
    if (fiatPrice > 0) {
        cell.fiatLabel.text = [NSString stringWithFormat:@"$%.2f", (totalCoinDelta >= 0 ? (fiatPrice*totalCoinDelta) : (fiatPrice * totalCoinDelta * -1))];
    } else {
        cell.fiatLabel.text = @"$?";
    }
    return cell;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.transactions == nil) {
        return 0;
    }
    return self.transactions.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 48.0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return self.headerView;
}

/******************
 TableViewDelegate
 ***************/

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 90.0;
}

- (void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    DBGLOG(@"clicked transaction %d", (int)indexPath.row);
    NSDictionary* trans = [self.transactions objectAtIndex:indexPath.row];
    [self performSegueWithIdentifier:@"wallet_to_transaction" sender:trans];
}

/***********************/


- (IBAction)send:(id)sender {
    DBGLOG(@"send");
    
    
}
- (IBAction)receive:(id)sender {
    DBGLOG(@"receive");
    
    
}

- (IBAction)manageAddresses:(id)sender {
    
    
}

- (IBAction)deleteWallet:(id)sender {
    UIAlertController* alert = [UIAlertController
                                alertControllerWithTitle:NSLocalizedString(@"Warning",@"")
                                message:NSLocalizedString(@"delete_wallet_warning",@"")
                                preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* okButton = [UIAlertAction
                             actionWithTitle: NSLocalizedString(@"delete_it",@"")
                             style:UIAlertActionStyleDestructive
                             handler:^(UIAlertAction * action) {
                                 
                    [AppSecurity forceShowLockscreenForParent:self withCallback: ^(BOOL canceled) {
                        
                        if (canceled) {
                            DBGLOG(@"pin code canceled. Dont delete.");
                            [alert dismissViewControllerAnimated:YES completion:nil];
                            return;
                        }
                        
                        DBGLOG(@"pin code correct. Delete wallet!");
                        
                        [WalletManager deleteWallet:self.wallet.walletId];
                        [self.navigationController popViewControllerAnimated:YES];
                        [alert dismissViewControllerAnimated:YES completion:^{
                            [self presentViewController:alert animated:YES completion:nil];
                        }];
                    }];
    }];
    
    UIAlertAction* cancelButton = [UIAlertAction
                               actionWithTitle: NSLocalizedString(@"keep_it",@"")
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction * action) {
                                   [alert dismissViewControllerAnimated:YES completion:nil];
                               }];
    
    [alert addAction:okButton];
    [alert addAction:cancelButton];
    [self presentViewController:alert animated:YES completion:nil];
}

- (IBAction)showSeed:(id)sender {
    DBGLOG(@"show seed");
    [AppSecurity forceShowLockscreenForParent:self withCallback:^(BOOL canceled) {
        if (canceled) {
            DBGLOG(@"not showing seed");
            return;
        }
        
        NSString* seed = [WalletManager getSeedForWalletId:self.wallet.walletId];
        [Alerts showAlertForView:self withTitle: NSLocalizedString(@"wallet_seed", @"") body:seed button:NSLocalizedString(@"OK",@"")];
        
    }];
    
}

- (UIView*) buildHeader {
    UIView* v = [[UIView alloc] initWithFrame:CGRectMake(0,0,self.transactionsTable.frame.size.width, 48.0f)];
    v.backgroundColor = [UIColor colorWithRed:0.95 green:0.95 blue:0.95 alpha:1.0f];
    
    UILabel* hist = [[UILabel alloc] init];
    hist.backgroundColor = UIColor.clearColor;
    [v addSubview:hist];
    
    hist.text = NSLocalizedString(@"Transaction History", @"");
    hist.font = [UIFont fontWithName:@"Skycoin-regular" size:HEADER_FONT_SIZE];
    hist.translatesAutoresizingMaskIntoConstraints = NO;
    hist.textAlignment = NSTextAlignmentLeft;
    hist.textColor = HEADER_FONT_COLOR;
    [hist.trailingAnchor constraintEqualToAnchor:v.trailingAnchor].active = YES;
    [hist.heightAnchor constraintEqualToConstant:48.0f].active = YES;
    [hist.leadingAnchor constraintEqualToAnchor:v.leadingAnchor constant:16.f].active = YES;
    
    [self.addressButton removeFromSuperview];
    
    [v addSubview:self.addressButton];
    [self.addressButton.trailingAnchor constraintEqualToAnchor:v.trailingAnchor constant:-8.0f].active = YES;
    [self.addressButton.bottomAnchor constraintEqualToAnchor:v.bottomAnchor constant:-8.0f].active = YES;
    
    return v;
}

#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
    if ([segue.identifier isEqualToString:@"detail_to_send"]) {
        SendViewController* vc = (SendViewController*) [segue destinationViewController];
        vc.wallet = self.wallet;
    } else if ([segue.identifier isEqualToString:@"detail_to_receive"]) {
        ReceiveViewController* vc = (ReceiveViewController*) [segue destinationViewController];
        vc.wallet = self.wallet;
    } else if ([segue.identifier isEqualToString:@"wallet_to_transaction"]) {
        TransactionInfoViewController* vc = (TransactionInfoViewController*) [segue destinationViewController];
        vc.transaction = (NSDictionary*)sender;
        vc.wallet = self.wallet;
    } else if ([segue.identifier isEqualToString:@"view_addresses"]) {
        AddressDetailsViewController* vc = (AddressDetailsViewController*)[segue destinationViewController];
        vc.wallet = self.wallet;
    }
}


@end
