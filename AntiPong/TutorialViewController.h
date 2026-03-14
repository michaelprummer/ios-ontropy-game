// Copyright (c) 2013 Michael Prummer. MIT License.
//  TutorialViewController.h
#import <UIKit/UIKit.h>
@interface TutorialViewController : UIViewController
- (IBAction)back:(id)sender;
@property (weak, nonatomic) IBOutlet UIImageView *tutImageView;
@property (weak, nonatomic) IBOutlet UILabel *info;

@property NSString* labelInfo;

- (void) setTutorialImage:(NSNumber*)level andLabel:(NSString *) info;
@property int level;

@end
