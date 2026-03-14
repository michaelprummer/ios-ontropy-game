// Copyright (c) 2013 Michael Prummer. MIT License.
//  GameView.h
#import <UIKit/UIKit.h>
#import "Model.h"
#import <QuartzCore/QuartzCore.h>
#import "ParticleEmitter.h"
#import "FallingStar.h"
#import "SpriteEntity.h"

@class Model;
@interface GameView : UIView

@property Model *m;

// Paddles
@property UIImageView *paddleLeft;
@property UIImageView *paddleRight;
@property UIImageView *paddleLeftShine;
@property UIImageView *paddleRightShine;
@property UIImageView *comboBonusView;

// Game Objects
@property NSMutableArray *balls;
@property NSMutableArray *portals;
@property NSMutableArray *obstacles;
@property NSMutableArray *gravityFields;
@property NSMutableArray *cannons;
@property NSMutableArray *collectables;
@property NSMutableArray *blackholes;
@property NSMutableArray *bonusLevelCollectables;
@property ParticleEmitter *particleEmitter;
// Pop up Msg
@property UILabel *comboBonusLabel;
@property bool ballWasCurving;
@property NSMutableArray *ballLayers;
@property bool starParticlesCreated;
@property CAEmitterLayer *starLayer;

-(void) initComboBonusLabel;
-(id)initWithFrame:(CGRect)frame andModel:(Model*) model;
-(void)firePortalEffectOn:(int)portalIndex withDirection:(double)direction;
-(void)fireBallCannonEffectOn:(int) cannonIndex withDirection:(double) direction;
-(void)ballSparkleEffect;
-(SpriteEntity*)createObstacle:(Obstacle*) o;
-(CALayer *)createGravityField:(CGRect)rect;
-(UIImageView *)createCannon:(Cannon*) cannon;
-(SpriteEntity *)createPortal:(CGRect)rect isSecond: (Boolean) isSecond andColor:(int) c;
-(SpriteEntity *)createCollectables:(Collectable*)collectable;
-(void)fallingStarParticles:(FallingStar*) star;
-(void)addObjectToGameView;
-(void)createBall:(Ball*)modelBall;
-(void)removeObjectFromGameView;
-(void)explodeObstacleEffectOn:(CGRect) rect withColorType:(int) colorType;
-(void)obstacleCollisionWithColorType:(Ball*)b;
-(void)resetGameViewAfterBonusLevel;
@end
