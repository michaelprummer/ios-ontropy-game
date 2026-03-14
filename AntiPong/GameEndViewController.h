// Copyright (c) 2013 Michael Prummer. MIT License.
//  LevelGameEndViewController.h
#import <UIKit/UIKit.h>
#import "Model.h"
#import "Constants.h"
#import "Levels.h"

@interface GameEndViewController : UIViewController

@property (strong, nonatomic) Model *m;
@property (strong, nonatomic) NSDictionary *settings;
@property (weak, nonatomic) IBOutlet UILabel *requiredScoreValue;
@property (weak, nonatomic) IBOutlet UILabel *achievedScoreValue;
@property (weak, nonatomic) IBOutlet UILabel *labelHeadline;
@property (weak, nonatomic) IBOutlet UILabel *labelAchivedScore;
@property (weak, nonatomic) IBOutlet UILabel *labelRequiredScore;
@property (weak, nonatomic) IBOutlet UIButton *btnRight;
@property (weak, nonatomic) IBOutlet UIButton *btnLeft;
@property (weak, nonatomic) IBOutlet UIButton *unlockBackBtn;

@property (weak, nonatomic) IBOutlet UIImageView *levelStar3;
@property (weak, nonatomic) IBOutlet UIImageView *levelStar2;
@property (weak, nonatomic) IBOutlet UIImageView *levelStar1;
@property UIImage * grayStar;
@property (weak, nonatomic) UIImage * normalStar;

- (IBAction)btnRightAction:(id)sender;
- (void)setModel:(Model *)model_ withSettings:()settings_;

@property (weak, nonatomic) IBOutlet UIView *mainView;

@property (weak, nonatomic) IBOutlet UIView *unlockView;
@property (weak, nonatomic) IBOutlet UILabel *unlockCurrencyLabel;
- (IBAction)unlockWorld:(id)sender;
- (IBAction)unlockBackBtn:(id)sender;
@property (weak, nonatomic) IBOutlet UIButton *unlockBtn;


@end
