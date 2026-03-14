// Copyright (c) 2013 Michael Prummer. MIT License.
//  GameFieldViewController.h

#import "GameView.h"
#import "DynamicDrawView.h"
#import "Model.h"
#import "FallingStar.h"
#import "SpriteEntity.h"
#import "GameLogic.h"
#import "Levels.h"

@class Model;
@class GameLogic;

@interface GameFieldViewController : UIViewController <UIActionSheetDelegate>

@property NSDictionary *settings;
@property NSTimer *gameLoopTimer;
@property float gameLoopCallsInSeconds;

// Classes
@property (strong, nonatomic) Model *m;
@property (strong, nonatomic) GameLogic *g;
@property (strong, nonatomic) GameView *gameView;
@property (strong, nonatomic) GameView *savedGameView;

// UI
@property (weak, nonatomic) IBOutlet UIView *topView;
@property (weak, nonatomic) IBOutlet UIView *pauseView;
@property (weak, nonatomic) IBOutlet UILabel *levelLabel;
@property (weak, nonatomic) IBOutlet UILabel *scoreLabel;
@property (weak, nonatomic) IBOutlet UILabel *labelScoreMultiplier;
@property (weak, nonatomic) IBOutlet UILabel *labelPointsToAdd;
@property (weak, nonatomic) IBOutlet UILabel *labelLevelTimer;
@property (weak, nonatomic) IBOutlet UILabel *labelLevelPingPong;
@property (weak, nonatomic) IBOutlet UIView *fadeBlackView;
@property (weak, nonatomic) IBOutlet UIImageView *levelBackgroundImage;
@property (weak, nonatomic) IBOutlet DynamicDrawView *bgView;
@property (weak, nonatomic) IBOutlet StaticDrawView *staticDrawView;
@property UIActionSheet *menuActionSheet;

@property int touchAreaLeft;
@property int touchAreaRight;
@property int savedGameState;
@property float kiSpeed;
@property BOOL readyToBegin;
@property BOOL playPaddleSound;

- (IBAction)pauseBtn:(id)sender;
- (IBAction)backToMenu:(id)sender;
- (void)setModel:(NSNumber *)currentlevel;
- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex;
@end
