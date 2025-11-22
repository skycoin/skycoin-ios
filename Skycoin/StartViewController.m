//
//  ViewController.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-14.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "StartViewController.h"
#import "WalletManager.h"
#import "Config/Defines.h"
#import "Mobile/Mobile.h"
#import "WalletCellTableViewCell.h"
#import "WalletDetailsViewController.h"
#import "Model/Wallet.h"
#import "PFNavigationDropdownMenu.h"
#import "NewWalletViewController.h"
#import "Utils/AppSecurity.h"
#import "Utils/Alerts.h"
#import "Utils/ViewUtils.h"
#import "Wallet/WalletUtils.h"
#import "Preferences.h"
#import "CoinPaprikaService.h"
#import "AppDelegate.h"


@interface StartViewController ()

@end

@implementation StartViewController

BOOL mFirstLoad;

- (void)viewDidLoad {
    [super viewDidLoad];
    
    mFirstLoad = YES;
    
    if (self.wallets == nil) {
        self.wallets = [[NSMutableArray alloc] init];
    }
    self.walletTable.bounces = YES;
    self.walletTable.alwaysBounceVertical = YES;
    
    self.refresh = [[UIRefreshControl alloc] init];
    [self.refresh addTarget:self action:@selector(forceReloadWallets:) forControlEvents:UIControlEventValueChanged];
    self.walletTable.refreshControl = self.refresh;
    self.refresh.enabled = YES;
    
    // simple empty-message view will be hidden if a wallet exists
    self.emptyView = [[UIView alloc] initWithFrame: CGRectMake(0,0, self.walletTable.frame.size.width,self.walletTable.frame.size.height)];
    self.emptyView.backgroundColor = [UIColor clearColor];
    // these bounds are not correct in viewdidload so we re-set them later
    self.emptyLabel = [[UILabel alloc] initWithFrame:CGRectMake(self.emptyView.frame.size.width / 2 - 120, 64, 240, 100)];
    self.emptyLabel.numberOfLines = 0;
    self.emptyLabel.text = NSLocalizedString(@"wallet info",@"");
    self.emptyLabel.backgroundColor = [UIColor clearColor];
    self.emptyLabel.textColor = [UIColor darkGrayColor];
    self.emptyLabel.adjustsFontSizeToFitWidth = YES;
    [self.emptyLabel setTextAlignment:NSTextAlignmentCenter];
    [self.emptyView addSubview:self.emptyLabel];
    
    //self.walletTable.backgroundView = self.emptyView;
    
    //[ViewUtils setShadowOnView:self.blueView];
    
    //self.navigationItem.title = NSLocalizedString(@"Wallets", @"");
    self.tableHeader = [self buildHeader];
    
    UILabel* titleView = [[UILabel alloc] init];
    titleView.font = [UIFont fontWithName:@"Skycoin-bold" size:13.0f];
    titleView.text = NSLocalizedString(@"Wallets", @"");
    titleView.textColor = [UIColor whiteColor];
    self.navigationItem.titleView = titleView;
    
    self.hoursLabel.layer.cornerRadius = self.hoursLabel.frame.size.height / 2.0;
    self.hoursLabel.clipsToBounds = YES;
    self.hoursLabel.layer.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.1].CGColor;
    
    [self.balLabel setUserInteractionEnabled:YES];
    UITapGestureRecognizer* tap = [[UITapGestureRecognizer alloc] initWithTarget:self action: @selector(switchBalanceFormat:)];
    [self.balLabel addGestureRecognizer:tap];
    self.showFullBalance = YES;
}

- (UIView*) buildHeader {
    UIView* v = [[UIView alloc] initWithFrame:CGRectMake(0,0,self.walletTable.frame.size.width, 50.0f)];
    v.backgroundColor = [UIColor colorWithRed:0.95 green:0.95 blue:0.95 alpha:1.0f];
    
    UILabel* coin = [[UILabel alloc] init];
    coin.backgroundColor = UIColor.clearColor;
    UILabel* hours = [[UILabel alloc] init];
    hours.backgroundColor = UIColor.clearColor;
    UILabel* name = [[UILabel alloc] init];
    name.backgroundColor = UIColor.clearColor;
    
    [v addSubview:name];
    [v addSubview:hours];
    [v addSubview:coin];
    
    coin.text = NSLocalizedString(@"Coins", @"");
    coin.font = [UIFont fontWithName:@"Skycoin-regular" size:HEADER_FONT_SIZE];
    coin.translatesAutoresizingMaskIntoConstraints = NO;
    coin.textAlignment = NSTextAlignmentRight;
    coin.textColor = HEADER_FONT_COLOR;
    [coin.trailingAnchor constraintEqualToAnchor:v.trailingAnchor constant:-32.0f].active = YES;
    [coin.heightAnchor constraintEqualToConstant:50.0f].active = YES;
    [coin.widthAnchor constraintEqualToConstant:80.0f].active = YES;
    
    hours.text = NSLocalizedString(@"Hours", @"");
    hours.font = [UIFont fontWithName:@"Skycoin-regular" size:HEADER_FONT_SIZE];
    hours.translatesAutoresizingMaskIntoConstraints = NO;
    hours.textAlignment = NSTextAlignmentLeft;
    hours.textColor = HEADER_FONT_COLOR;
    [hours.trailingAnchor constraintEqualToAnchor:coin.leadingAnchor constant:-4.0f].active = YES;
    [hours.widthAnchor constraintEqualToConstant:80.0f].active = YES;
    [hours.heightAnchor constraintEqualToConstant:50.0f].active = YES;
    
    name.text = NSLocalizedString(@"Wallet", @"");
    name.font = [UIFont fontWithName:@"Skycoin-regular" size:HEADER_FONT_SIZE];
    name.textAlignment = NSTextAlignmentLeft;
    name.translatesAutoresizingMaskIntoConstraints = NO;
    name.textColor = HEADER_FONT_COLOR;
    [name.leadingAnchor constraintEqualToAnchor:v.leadingAnchor constant:8.0f].active = YES;
    [name.trailingAnchor constraintEqualToAnchor:hours.leadingAnchor constant:-4.0f].active = YES;
    [name.heightAnchor constraintEqualToConstant:50.0f].active = YES;
    
    return v;
}

- (void) switchBalanceFormat: (id) sender {
    self.showFullBalance = !self.showFullBalance;
    [self updateTotal];
}

- (void) forceReloadWallets: (id) sender {
    DBGLOG(@"force reload event!");
    [WalletManager clearCache];
    [self loadWalletsFromKeychain];
}

- (void) viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    [self.navigationController.navigationBar setBackgroundImage:[UIImage new]
                                                  forBarMetrics:UIBarMetricsDefault];
    self.navigationController.navigationBar.shadowImage = [UIImage new];
    self.navigationController.navigationBar.translucent = YES;
    self.navigationController.view.backgroundColor = [UIColor clearColor];
    self.navigationController.navigationBar.backgroundColor = [UIColor clearColor];
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];
    
}

- (void) viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.emptyView.frame = CGRectMake(0,0, self.walletTable.frame.size.width,self.walletTable.frame.size.height);
    self.emptyLabel.frame = CGRectMake(self.emptyView.frame.size.width / 2 - 120, 64, 240, 100);
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.blueView.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    [self.blueView.layer insertSublayer:gradient atIndex:0];
    
}


- (void) viewDidAppear:(BOOL)animated {
    if ([AppSecurity shouldShowWelcome]) {
        DBGLOG(@"showing welcome screen");
        [self performSegueWithIdentifier:@"show_onboarding" sender:nil];
        return;
    }
    DBGLOG(@"welcome screen already shown");
    [super viewDidAppear:animated];
    
    
    if (mFirstLoad) {
        mFirstLoad = NO;
        DBGLOG(@"first load! force wallet refresh");
        // on first load, do full refresh
        [self forcePullToRefresh];
    } else {
        DBGLOG(@"not first load!");
        [self loadWalletsFromKeychain];
    }
}

- (void) forcePullToRefresh {
    // beginRefreshing doesn't make the tableView reveal the refreshControl, so we have to do it manually
    [self.walletTable setContentOffset:CGPointMake(0, self.walletTable.contentOffset.y-self.refresh.frame.size.height) animated:YES];
    [self.refresh beginRefreshing];
    DBGLOG(@"forcing pull to refresh");
    // This is what actually triggers the refresh action/selector
    [self.refresh sendActionsForControlEvents:UIControlEventValueChanged];
}

- (BOOL) checkExistingWallets {
    NSArray* ids = [WalletManager getAllExistingWalletIds];
    DBGLOG(@"existing wallets: %@",ids);
    return !(ids == nil || ids.count == 0);
}

- (IBAction)createNew:(id)sender {
    /*UIAlertController* alert = [UIAlertController
                                alertControllerWithTitle:nil
                                message:nil
                                preferredStyle:UIAlertControllerStyleActionSheet];
    
    UIAlertAction* newButton = [UIAlertAction
                             actionWithTitle:NSLocalizedString(@"Create new wallet", @"")
                             style:UIAlertActionStyleDefault
                             handler:^(UIAlertAction * action) {
                                 [self performSegueWithIdentifier:@"start_to_new_wallet" sender:@"new"];
                             }];
    UIAlertAction* importButton = [UIAlertAction
                                actionWithTitle:NSLocalizedString(@"Import wallet from seed", @"")
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    [self performSegueWithIdentifier:@"start_to_new_wallet" sender:@"import"];
                                }];
    
    UIAlertAction* cancelButton = [UIAlertAction
                                   actionWithTitle:NSLocalizedString(@"Cancel", @"")
                                   style:UIAlertActionStyleCancel
                                   handler:^(UIAlertAction * action) {
                                       [alert dismissViewControllerAnimated:YES completion:nil];
                                   }];
    
    
    [alert addAction:newButton];
    [alert addAction:importButton];
    [alert addAction:cancelButton];
    
    [alert setModalPresentationStyle:UIModalPresentationPopover];
    
    UIPopoverPresentationController *popPresenter = [alert popoverPresentationController];
    popPresenter.barButtonItem = sender;
    
    [self presentViewController:alert animated:YES completion:nil];*/
    [self performSegueWithIdentifier:@"start_to_new_wallet" sender:@"new"];
    
}

- (void) loadWalletsFromKeychain {
    
    DBGLOG(@"loading local balances");
    [WalletManager getAllWalletsWithCallback:^(NSArray *result, NSError *error) {
        DBGLOG(@"got final updated wallet error: %@, list %@",error, result);
        [self.refresh endRefreshing];
        if (error != nil) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error", @"")
                                body:error.localizedDescription button:NSLocalizedString(@"OK", @"")];
            return;
        }
        [self.wallets removeAllObjects];
        [self.wallets addObjectsFromArray: result];
        if (self.wallets == nil || self.wallets.count == 0) {
            self.walletTable.backgroundView = self.emptyView;
        } else {
            self.walletTable.backgroundView = nil;
        }
        [self updateTotal];
        [self.walletTable reloadData];
    }];
    
    [CoinPaprikaService getSkyInfoWithCallback:^(BOOL success) {
        [self updateTotal];
    }];
    
}

- (void) updateTotal {
    unsigned long totC = 0;
    unsigned long totH = 0;
    for (Wallet* w in self.wallets) {
        totC += w.totDroplets;
        totH += w.totCalculatedCoinHours;
    }
    NSString* curStr = NSLocalizedString(@"Currency short name", @"");
    NSString* fullStr = @"";
        fullStr = [NSString stringWithFormat:@" %@%@",[WalletUtils formatDecimalWithSuffix:(totC / 1000000.0) useCompact:!self.showFullBalance],curStr];
    
    NSMutableAttributedString* at = [[NSMutableAttributedString alloc] initWithString:fullStr];
    NSRange smallTextRange = [fullStr rangeOfString:curStr];
    [at addAttribute:NSFontAttributeName value: [UIFont fontWithName:@"Skycoin-bold" size:12.0f] range:smallTextRange];
    
    self.balLabel.attributedText = at;
    
    NSString* unit = @"";
    unit = [WalletUtils formatLongWithSuffix:totH useCompact:!self.showFullBalance];
    
    self.hoursLabel.text = [NSString stringWithFormat:@"%@ %@",unit, NSLocalizedString(@"Hours name", @"")];
    
    float fiatPrice = [Preferences getSkycoinFiatPrice];
    if (fiatPrice > 0) {
        self.fiatLabel.text = [NSString stringWithFormat:@"%.2f %@ (%@%.2f)", fiatPrice*(totC / 1000000.0),NSLocalizedString(@"Fiat USD", @""), @"$", fiatPrice];
    } else {
        self.fiatLabel.text = [NSString stringWithFormat:@"? %@", NSLocalizedString(@"Fiat USD", @"")];
    }
    
}

/********************
 
 Table view data source
 
 *****************/
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    WalletCellTableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:@"walletCell"];
    
    Wallet* wallet = [self.wallets objectAtIndex:indexPath.row];
    cell.walletName.text = wallet.walletName;
    cell.coins.text = [WalletUtils formatDecimalWithSuffix:(wallet.totDroplets / 1000000.0) useCompact:YES];
    cell.hours.text = [WalletUtils formatLongWithSuffix: wallet.totCalculatedCoinHours useCompact:YES];
    
    return cell;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.wallets == nil) {
        return 0;
    }
    
    return self.wallets.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 50.0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return self.tableHeader;
}

/******************
 TableViewDelegate
 ***************/

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 70.0;
}

- (void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    DBGLOG(@"clicked wallet %d", (int)indexPath.row);
    Wallet* wallet = [self.wallets objectAtIndex:indexPath.row];
    [self performSegueWithIdentifier:@"wallet_details" sender:wallet];
}

/***********************/

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    DBGLOG(@"performing segue %@",segue.identifier);
    if ([segue.identifier isEqualToString:@"wallet_details"]) {
        WalletDetailsViewController* target = [segue destinationViewController];
        target.wallet = (Wallet*) sender;
    } else if ([segue.identifier isEqualToString:@"start_to_new_wallet"]) {
        NSString* param = (NSString*)sender;
        NewWalletViewController* vc = [segue destinationViewController];
        if ([param isEqualToString:@"import"]) {
            vc.shouldImport = YES;
        } else {
            vc.shouldImport = NO;
        }
    }
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


@end
