//
//  AdvancedAddressSelectViewController.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-12-09.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "AdvancedAddressSelectViewController.h"
#import "AdvancedSendPageViewController.h"
#import "Config/Defines.h"
#import "Utils/ViewUtils.h"
#import "Model/Address.h"
#import "TableCells/AdvAddressCell.h"

@interface AdvancedAddressSelectViewController ()

@end

#define BASE_HEIGHT 440.0f;

@implementation AdvancedAddressSelectViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = self.view.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    [self.view.layer insertSublayer:gradient atIndex:0];
    
    [ViewUtils setShadowOnView:self.cancelButton];
    self.cancelButton.layer.cornerRadius = self.cancelButton.frame.size.height / 2.0;
    [self.cancelButton setTitle:NSLocalizedString(@"Cancel","") forState:UIControlStateNormal];
    
    [ViewUtils setShadowOnView:self.nextButton];
    self.nextButton.layer.cornerRadius = self.nextButton.frame.size.height / 2.0;
    [self.nextButton setTitle:NSLocalizedString(@"Next","") forState:UIControlStateNormal];
    
    self.upperBackground.layer.cornerRadius = CORNER_RADIUS;
    self.tableView.layer.cornerRadius = CORNER_RADIUS;
    
    [ViewUtils setCustomLineSpacing:10 onLabel:self.infoText forString:NSLocalizedString(@"advanced step1", @"")];
    
    self.addresses = [[NSMutableArray<NSDictionary*> alloc] init];
    [self fillAddressData: self.wallet];
}

- (void) fillAddressData: (Wallet*) wallet {
    [self.addresses removeAllObjects];
    
    for (NSString* key in wallet.addressMap.allKeys) {
        Address* addr = wallet.addressMap[key];
        if (addr.droplets == 0) {
            continue;
        }
        DBGLOG(@"copying wallet address %@, sky: %lu, ch: %lu",addr.address,addr.droplets, addr.calculatedHours);
        NSMutableDictionary* newMap = [NSMutableDictionary new];
        newMap[@"address"] = addr.address;
        newMap[@"coins"] = [NSNumber numberWithUnsignedLong:addr.droplets];
        newMap[@"hours"] = [NSNumber numberWithUnsignedLong:addr.calculatedHours];
        [self.addresses addObject:newMap];
    }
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

- (IBAction)cancel:(id)sender {
    DBGLOG(@"cancel");
    [self dismissViewControllerAnimated:YES completion:nil];
}
- (IBAction)next:(id)sender {
    DBGLOG(@"next");
    AdvancedSendPageViewController* pc = (AdvancedSendPageViewController*) self.parentViewController;
    [pc nextFromAdressSelect];
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    AdvAddressCell* cell = [tableView dequeueReusableCellWithIdentifier:@"adv_address"];
    NSDictionary* data = [self.addresses objectAtIndex:indexPath.row];
    
    cell.addrLabel.text = data[@"address"];
    NSNumber* cn = (NSNumber*)data[@"coins"];
    double cd = cn.unsignedLongValue / 1000000.0;
    cell.coinsLabel.text = [NSString stringWithFormat:@"%.3f",cd];
    cell.hoursLabel.text = ((NSNumber*)data[@"hours"]).stringValue;
    
    return cell;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.addresses != nil ? self.addresses.count : 0;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return nil;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 60.0f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self updateSelectedBalances: tableView];
}

- (void)tableView:(UITableView *)tableView didDeselectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self updateSelectedBalances: tableView];
}

- (void) updateSelectedBalances: (UITableView*) tableView {
    AdvancedSendPageViewController* parent = (AdvancedSendPageViewController*) self.parentViewController;
    
    [parent.selectedAddresses removeAllObjects];
    
    NSArray<NSIndexPath*>* selected = [tableView indexPathsForSelectedRows];
    
    unsigned long coins = 0;
    unsigned long hours = 0;
    
    for (NSIndexPath* path in selected) {
        NSDictionary* data = [self.addresses objectAtIndex:path.row];
        Address* adr = parent.wallet.addressMap[data[@"address"]];
        [parent.selectedAddresses addObject:adr];
        
        NSNumber* c = (NSNumber*)data[@"coins"];
        NSNumber* h = (NSNumber*)data[@"hours"];
        
        coins += c.unsignedLongValue;
        hours += h.unsignedLongValue;
    }
    
    self.selectedSky.text = [NSString stringWithFormat:@"%.3f",coins/1000000.0];
    self.selectedHours.text = [NSString stringWithFormat:@"%lu",hours];
    
    [self updateNavButtons: coins];
}

- (void) updateNavButtons: (unsigned long) coins {
    if (coins > 0) {
        self.nextButton.enabled = YES;
    } else {
        self.nextButton.enabled = NO;
    }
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
