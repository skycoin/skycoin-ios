//
//  Alerts.m
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-21.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import "Alerts.h"

@implementation Alerts

+ (void) showAlertForView: (UIViewController*) parent withTitle: (NSString*) titleText body: (NSString*) bodyText button: (NSString*) buttonText {
    UIAlertController* alert = [UIAlertController
                                 alertControllerWithTitle:titleText
                                 message:bodyText
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* button = [UIAlertAction
                                actionWithTitle:buttonText
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    [alert dismissViewControllerAnimated:YES completion:nil];
                                }];
    
    [alert addAction:button];
    [parent presentViewController:alert animated:YES completion:nil];
}

+ (void) showQuestionAlertForView: (UIViewController*) parent withTitle: (NSString*) titleText body: (NSString*) bodyText yesButton: (NSString*) yesbuttontext noButton: (NSString*) nobuttontext andCallback: (void (^)(BOOL wasYes)) callback {
    UIAlertController* alert = [UIAlertController
                                alertControllerWithTitle:titleText
                                message:bodyText
                                preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* yesbutton = [UIAlertAction
                             actionWithTitle:yesbuttontext
                             style:UIAlertActionStyleDefault
                             handler:^(UIAlertAction * action) {
                                 [alert dismissViewControllerAnimated:YES completion:nil];
                                 callback(YES);
                             }];
    UIAlertAction* nobutton = [UIAlertAction
                                actionWithTitle:nobuttontext
                                style:UIAlertActionStyleCancel
                                handler:^(UIAlertAction * action) {
                                    [alert dismissViewControllerAnimated:YES completion:nil];
                                    callback(NO);
                                }];
    
    
    [alert addAction:yesbutton];
    [alert addAction:nobutton];
    [parent presentViewController:alert animated:YES completion:nil];
}


@end
