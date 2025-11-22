//
//  AddressDetailsViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-04-05.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "AddressDetailsViewController.h"
#import "TableCells/AddressTableViewCell.h"
#import "Config/Defines.h"
#import "Model/Address.h"
#import "Utils/ViewUtils.h"
#import "Utils/Alerts.h"
#import "Wallet/WalletManager.h"
#import "WalletUtils.h"
#import "Utils/Bip21.h"
#import "Views/QrPopupView.h"

@interface AddressDetailsViewController ()

@end

@implementation AddressDetailsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.walletLabel.text = self.wallet.walletName;
    [self.addAddress setTitle:NSLocalizedString(@"Add Address","") forState:UIControlStateNormal];
    
    self.tableHeader = [self buildHeader];
}

- (void) viewDidLayoutSubviews {
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.topView.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    [self.topView.layer insertSublayer:gradient atIndex:0];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction) addAddressPressed: (id) sender {
    long count = [WalletManager getNumActiveAddressesForWallet:self.wallet.walletId];
    count++;
    [WalletManager setNumActiveAddresses:count forWallet:self.wallet.walletId];
    [WalletManager updateSingleWallet:self.wallet.walletId withCallback: ^(Wallet* updated, NSError *error) {
        //self.loader.hidden = YES;
        DBGLOG(@"callback from update single wallet: %@ error: %@",updated, error);
        if (error != nil) {
            [Alerts showAlertForView:self withTitle:NSLocalizedString(@"Error",@"") body:error.localizedDescription button:NSLocalizedString(@"OK",@"")];
            return;
        }
        [self.addressTable reloadData];
    }];
}

/********************
 
 Table view data source
 
 *****************/
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    AddressTableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:@"address_cell"];
    Address* addr = [self.wallet.addressMap.allValues sortedArrayUsingComparator:^NSComparisonResult(id a, id b) {
        NSInteger first = ((Address*)a).index;
        NSInteger second = ((Address*)b).index;
        return first > second;
    }][indexPath.row];
    cell.address.text = addr.address;
    
    cell.sky.text = [WalletUtils formatDecimalWithSuffix:(addr.droplets / 1000000.0) useCompact:YES];
    cell.hours.text = [WalletUtils formatLongWithSuffix: addr.calculatedHours useCompact:YES];
    
    cell.index.text = [NSString stringWithFormat:@"%ld",indexPath.row];
    
    return cell;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 50.0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return self.tableHeader;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.wallet.addressMap == nil) {
        return 0;
    }
    
    return self.wallet.addressMap.allValues.count;
}

/******************
 TableViewDelegate
 ***************/

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 70.0;
}

- (void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    Address* addr = [self.wallet.addressMap.allValues sortedArrayUsingComparator:^NSComparisonResult(id a, id b) {
        NSInteger first = ((Address*)a).index;
        NSInteger second = ((Address*)b).index;
        return first > second;
    }][indexPath.row];
    
    if (self.outerQrContainer != nil) {
        [self.outerQrContainer removeFromSuperview];
    }
    
    CGRect viewf = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width, [UIScreen mainScreen].bounds.size.height);
    self.outerQrContainer = [[UIView alloc] initWithFrame:viewf];
    self.outerQrContainer.backgroundColor = [UIColor colorWithWhite:0.2 alpha:0.3];
    // outercontainer is fullscreen
    
    // we make this first because we dont know the exact final image until we make it
    // we aim for fullscreen with 20 margin on each side
    CGSize imageSize = CGSizeMake(self.outerQrContainer.frame.size.width - 40, self.outerQrContainer.frame.size.width - 40);
    UIImage* qr = [ViewUtils createQRForString:[Bip21 buildSkycoinBip21UrlForAddress:addr.address withAmount:nil withHours:nil andLabel:nil andMessage:nil] forSize:imageSize];
    
    QrPopupView* qv = [[NSBundle mainBundle] loadNibNamed:@"QrPopup" owner:self options:nil][0];
    qv.frame = CGRectMake(0, 0, qr.size.width, qr.size.width + 40); // space for bottom label
    qv.center = self.outerQrContainer.center;
    // qv-container is centered and same widht as the qr-image
    
    UIImageView* imv = [[UIImageView alloc] initWithImage: qr];
    imv.backgroundColor = [UIColor greenColor];
    [imv setContentMode:UIViewContentModeCenter];
    [qv addSubview:imv];
    [self.outerQrContainer addSubview:qv];
    [self.view addSubview:self.outerQrContainer];
    
    qv.text.text = addr.address;
    
    DBGLOG(@"generate qr for address %@", addr.address);
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    
    UITouch *touch = [touches anyObject];
    if (touch.view == self.outerQrContainer) {
        [self.outerQrContainer removeFromSuperview];
        self.outerQrContainer = nil;
    }
}

- (IBAction)closePressed:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (UIView*) buildHeader {
    UIView* v = [[UIView alloc] initWithFrame:CGRectMake(0,0,self.addressTable.frame.size.width, 50.0f)];
    v.backgroundColor = [UIColor colorWithRed:0.95 green:0.95 blue:0.95 alpha:1.0f];
    
    UILabel* balance = [[UILabel alloc] init];
    balance.backgroundColor = UIColor.clearColor;
    UILabel* hours = [[UILabel alloc] init];
    hours.backgroundColor = UIColor.clearColor;
    UILabel* address = [[UILabel alloc] init];
    address.backgroundColor = UIColor.clearColor;
    UILabel* addId = [[UILabel alloc] init];
    addId.backgroundColor = UIColor.clearColor;
    
    [v addSubview:balance];
    [v addSubview:hours];
    [v addSubview:address];
    [v addSubview:addId];
    
    balance.text = NSLocalizedString(@"Balance", @"");
    balance.font = [UIFont fontWithName:@"Skycoin-regular" size:HEADER_FONT_SIZE];
    balance.translatesAutoresizingMaskIntoConstraints = NO;
    balance.textAlignment = NSTextAlignmentRight;
    balance.textColor = HEADER_FONT_COLOR;
    [balance.trailingAnchor constraintEqualToAnchor:v.trailingAnchor constant:-16.0f].active = YES;
    [balance.heightAnchor constraintEqualToConstant:50.0f].active = YES;
    [balance.widthAnchor constraintEqualToConstant:70.0f].active = YES;
    
    hours.text = NSLocalizedString(@"Hours name", @"");
    hours.font = [UIFont fontWithName:@"Skycoin-regular" size:HEADER_FONT_SIZE];
    hours.translatesAutoresizingMaskIntoConstraints = NO;
    hours.textAlignment = NSTextAlignmentRight;
    hours.textColor = HEADER_FONT_COLOR;
    [hours.trailingAnchor constraintEqualToAnchor:balance.leadingAnchor constant:-8.0f].active = YES;
    [hours.widthAnchor constraintEqualToConstant:70.0f].active = YES;
    [hours.heightAnchor constraintEqualToConstant:50.0f].active = YES;
    
    addId.text = NSLocalizedString(@"ID", @"");
    addId.font = [UIFont fontWithName:@"Skycoin-regular" size:HEADER_FONT_SIZE];
    addId.textAlignment = NSTextAlignmentLeft;
    addId.textColor = HEADER_FONT_COLOR;
    addId.translatesAutoresizingMaskIntoConstraints = NO;
    [addId.leadingAnchor constraintEqualToAnchor:v.leadingAnchor constant:8.0f].active = YES;
    [addId.widthAnchor constraintEqualToConstant:30.0f].active = YES;
    [addId.heightAnchor constraintEqualToConstant:50.0f].active = YES;
    
    address.text = NSLocalizedString(@"Address", @"");
    address.font = [UIFont fontWithName:@"Skycoin-regular" size:HEADER_FONT_SIZE];
    address.textAlignment = NSTextAlignmentLeft;
    address.textColor = HEADER_FONT_COLOR;
    address.translatesAutoresizingMaskIntoConstraints = NO;
    [address.leadingAnchor constraintEqualToAnchor:addId.trailingAnchor constant:5.0f].active = YES;
    [address.trailingAnchor constraintEqualToAnchor:hours.leadingAnchor constant:-4.0f].active = YES;
    [address.heightAnchor constraintEqualToConstant:50.0f].active = YES;
    
    return v;
}


/***********************/

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
