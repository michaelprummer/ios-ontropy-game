// Copyright (c) 2013 Michael Prummer. MIT License.
#import "PhysicalObject.h"
#import "SpriteEntity.h"

#define kMaxBallSpeedX 4
#define kMaxBallSpeedY 4

@interface Ball : PhysicalObject
@property float velX;
@property float velY;
@property float lastXvel;
@property float lastYvel;
@property int radius;
@property BOOL pingPonged;
@property BOOL isInBallCanon;
@property BOOL isCurving;
@property BOOL isLerpHitted;
@property float lerpHit1;
@property float lerpHit2;
@property int lerpCounter;
@property int lastCollision;
@property BOOL isColliding;
@property float newVelY1;
@property BOOL isInterpolatingVelXUp;
@property BOOL isInterpolatingVelXDown;
@property BOOL isInterpolatingVelYDown;
@property CGPoint comboObstacles;
@property CGPoint comboPortals;
@property CGPoint comboCanon;
@property int emitterColorType;

// Collectable Bigger/Smaller Ball
@property int maxRadius;
@property int minRadius;
@property int initRadius;

// Draw Lines
@property NSMutableArray *linePoints;

// Draw Line to 1 active gravity field
@property int affectedByGravityField;
@property int affectedByBlackhole;

@property (nonatomic) SpriteEntity *gameViewRef;
@property (nonatomic) CAEmitterLayer *emitterRef;

- (id)initWithRect:(CGRect)ballFrame;
- (void) setVelocityX:(float) x Y:(float)y;
- (void) setRandomVelocityWithMaxX:(float) maxX maxY:(float)maxY;
- (void) setRandomVelocity;


-(int) velXSgn;
-(int) velYSgn;
-(bool) velXGreaterZero;
-(bool) velYGreaterZero;

@end
