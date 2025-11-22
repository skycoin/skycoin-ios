//
//  TransactionInfoViewController.m
//  Wings
//
//  Created by Daniel Strand on 2018-03-30.
//  Copyright © 2018 Daniel Strand. All rights reserved.
//

#import "TransactionInfoViewController.h"
#import "Config/Defines.h"
#import "Utils/Formatter.h"
#import "ViewUtils.h"
#import "WalletUtils.h"
#import "Preferences.h"
#import "Utils/SQLiteUtils.h"
#import "SendViewController.h"

@interface TransactionInfoViewController ()

@end

@implementation TransactionInfoViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    DBGLOG(@"show transaction %@",self.transaction);
    
    self.container.layer.cornerRadius = 16.0f;
    [ViewUtils setShadowOnView:self.container];
    
    self.headerContainer.layer.cornerRadius = 16.0f;
    
    CAGradientLayer* gradient = [CAGradientLayer layer];
    gradient.frame = self.sendAgainButton.bounds;
    gradient.colors = @[(id)BLUE_GRADIENT_START.CGColor, (id)BLUE_GRADIENT_END.CGColor];
    gradient.cornerRadius = self.sendAgainButton.frame.size.height / 2.0;
    gradient.masksToBounds = YES;
    [ViewUtils setShadowOnView:self.sendAgainButton];
    [self.sendAgainButton.layer insertSublayer:gradient below: self.sendAgainButton.imageView.layer];
    [self.sendAgainButton setTitle:NSLocalizedString(@"send_again","") forState:UIControlStateNormal];

    
    [self updateTxInfo];
}

- (void) updateTxInfo {
    
    NSDictionary* status = self.transaction[@"status"];
    NSNumber* confirmed = status[@"confirmed"];
    if (confirmed.intValue == 1) {
        self.statusLabel.text = NSLocalizedString(@"Confirmed",@"");
        self.checkmark.hidden = NO;
        self.checkMarkConstraint.constant = self.checkmark.frame.size.width + 8;
    } else {
        self.statusLabel.text = NSLocalizedString(@"Unconfirmed",@"");
        self.checkmark.hidden = YES;
        self.checkMarkConstraint.constant = 8;
    }

    NSDictionary* txn = self.transaction[@"txn"];
    
    self.txidLabel.text = txn[@"txid"];
    
    NSArray* inputs = txn[@"inputs"];
    NSArray* outputs = txn[@"outputs"];
    
    NSNumber* ts = txn[@"timestamp"];
    self.dateLabel.text = [Formatter epochToISODate:ts.longValue];
    
    
    double totalCoinDelta = [WalletUtils checkTransactionTotalAmount:txn forAddresses:self.wallet.addressMap.allValues];
    
    // from label is always first input because we are lazy FIXME
    self.fromLabel.text = [NSString stringWithFormat:@"%@", inputs[0][@"owner"]];
    NSArray* myRcvAddr = [WalletUtils getReceivingAddressesInTransaction: txn forAdresses:self.wallet.addressMap.allValues];
    
    if (totalCoinDelta >= 0) {
        // We received coins
        self.sendAgainButton.hidden = YES;
        
        // no burn
        self.burnIcon.hidden = YES;
        self.burnLabel.text = @"";
        
        self.headingLabel.text = NSLocalizedString(@"Received SKY", @"");
        self.sendIcon.image = [UIImage imageNamed:@"recv_icon_32"];
        
        long long totalHoursReceived = [WalletUtils checkTransactionTotalHoursReceived:txn forAddresses:self.wallet.addressMap.allValues];
        
        
        if (myRcvAddr.count > 0) {
            self.toLabel.text = [NSString stringWithFormat:@"%@", myRcvAddr[0]];
        } // else not my tx, should not happen
        
        self.hoursLabel.text = [NSString stringWithFormat:@"%@ %@",[WalletUtils formatLongWithSuffix:totalHoursReceived useCompact:NO], NSLocalizedString(@"Hours name",@"")];
        
    } else {
        self.sendAgainButton.hidden = NO;
        
        long long totalHoursSent = [WalletUtils checkTransactionTotalHoursSent:txn excludeAddresses:myRcvAddr];
        
        // show burn
        self.burnIcon.hidden = NO;
        self.hoursLabel.text = [NSString stringWithFormat:@"-%@ %@",[WalletUtils formatLongWithSuffix:totalHoursSent useCompact:NO], NSLocalizedString(@"Hours name",@"")];
        
        long long totalHoursIn = [WalletUtils checkTransactionTotalHoursInput:txn];
        long long totalHoursOut = [WalletUtils checkTransactionTotalHoursOutput:txn];
        long long diff = totalHoursIn - totalHoursOut;
        self.burnLabel.text = [NSString stringWithFormat:@"%@",[WalletUtils formatLongWithSuffix:diff useCompact:NO]];

        // we sent coins, just grab first output
        self.toLabel.text = [NSString stringWithFormat:@"%@", outputs[0][@"dst"]];
        self.headingLabel.text = NSLocalizedString(@"Sent SKY", @"");
        self.sendIcon.image = [UIImage imageNamed:@"send_icon_32"];
        
    }
    
    self.amountLabel.text = [NSString stringWithFormat:@"%f",totalCoinDelta];
    
    float f = [Preferences getSkycoinFiatPrice];
    if (f > 0) {
        self.fiatLabel.text = [NSString stringWithFormat:@"$%.2f", (totalCoinDelta >= 0 ? (f*totalCoinDelta) : (f * totalCoinDelta * -1))];
    } else {
        self.fiatLabel.text = @"$?";
    }
    
    NSString* note = [SQLiteUtils getNoteForTx:txn[@"txid"]];
    self.noteLabel.text = note;
    
    UITapGestureRecognizer* tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(copyTxid:)];
    self.txidLabel.userInteractionEnabled = YES;
    [self.txidLabel addGestureRecognizer:tap];
}

- (void) copyTxid:(id) sender {
    NSDictionary* txn = self.transaction[@"txn"];
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    pasteboard.string = txn[@"txid"];
    
    __block UIColor* current = self.txidLabel.backgroundColor;
    [UIView animateWithDuration:0.5f animations:^{
        self.txidLabel.layer.backgroundColor = [[[UIColor grayColor] colorWithAlphaComponent:0.3] CGColor];
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.5f delay: 0.25 options: UIViewAnimationOptionPreferredFramesPerSecondDefault animations:^{
            self.txidLabel.layer.backgroundColor = [current CGColor];
        } completion:nil];
    }];
}

- (IBAction)close:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)sendAgain:(id)sender {
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
    if ([segue.identifier isEqualToString:@"tx_to_send"]) {
        SendViewController* vc = (SendViewController*) [segue destinationViewController];
        vc.preSetDest = self.toLabel.text;
    }
}


@end
