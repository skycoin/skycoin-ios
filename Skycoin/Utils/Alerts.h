//
//  Alerts.h
//  Skycoin
//
//  Created by Daniel Strand on 2018-03-21.
//  Copyright © 2018 Skycoin. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface Alerts : NSObject

+ (void) showAlertForView: (UIViewController*) parent withTitle: (NSString*) titleText body: (NSString*) bodyText button: (NSString*) buttonText;

+ (void) showQuestionAlertForView: (UIViewController*) parent withTitle: (NSString*) titleText body: (NSString*) bodyText yesButton: (NSString*) yesbuttontext noButton: (NSString*) nobuttontext andCallback: (void (^)(BOOL wasYes))callback;

@end
