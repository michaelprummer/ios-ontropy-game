// Copyright (c) 2013 Michael Prummer. MIT License.
//  OptionsViewController.h
#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

@interface OptionsViewController : UIViewController

@property (weak, nonatomic) IBOutlet UISwitch *optionsParticle;
@property (weak, nonatomic) IBOutlet UISwitch *optionsSound;
@property (weak, nonatomic) IBOutlet UISwitch *optionsMusic;

- (IBAction)visitDevspike:(id)sender;



@end
