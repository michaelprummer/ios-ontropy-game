// Copyright (c) 2013 Michael Prummer. MIT License.
//  GameLogic.h
#import "Ball.h"
#import "Model.h"
#import "GameView.h"
#import "SpriteEntity.h"
#import "StaticDrawView.h"
#import "GameFieldViewController.h"

@class GameFieldViewController;

@interface GameLogic : NSObject
@property Model * m;
@property (weak, nonatomic) GameFieldViewController *controller;
@property int lerpMove;
@property bool isBonusLevel;

-(id)initWithModel:(Model *) model andController:(GameFieldViewController*)controller;
-(void)lerpCurve:(Ball*)b;
-(void)curveBallOff:(Ball*)b;
-(void)checkCurveBall:(Ball*)b;;
-(double)getDirectionForX:(double) velX andY:(double) velY;
-(void)showComboBonusLabel:(NSString*)combo withColor:(UIColor*) color;
-(void)turnOffBallInterpolate:(Ball*)b;

// Game Objects Behavior
-(void)checkObstacles:(Ball*)b;
-(void)checkCombo:(Ball*)b addComboBonus:(int) bonus;
-(void)checkCollectables:(Ball*)b;
-(void)checkGravityFields:(Ball*)b;
-(void)checkBallCanons:(Ball*)b;
-(void)checkPortals:(Ball*)b;
-(void)checkBlackholes:(Ball*)b;
-(void)checkBonusLevel:(Ball*)b;
- (void)addScoreWithLabel:(float) points multiplier:(bool) mul;
-(void) initStaticDrawView;
// Game Controll
-(void)initLifes;
-(void)removeLife;
-(void)checkMinMaxBallSpeed:(Ball*)b;
-(void)resetComboCounter:(Ball*)b;
-(void)scoreMultiplier:(float)mul;
-(void)updateScoreLabel;

#define CLAMP(x, low, high) ({\
__typeof__(x) __x = (x); \
__typeof__(low) __low = (low);\
__typeof__(high) __high = (high);\
__x > __high ? __high : (__x < __low ? __low : __x);\
})

@end
