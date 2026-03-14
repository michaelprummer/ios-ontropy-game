// Copyright (c) 2013 Michael Prummer. MIT License.
//  Model.h
#import "Ball.h"
#import "Cannon.h"
#import "Collectable.h"
#import "Paddle.h"
#import "Obstacle.h"
#import "Portal.h"
#import "GravityField.h"
#import "Blackhole.h"
#import "ModelSizes.h"
#import "Constants.h"

#define kCurveTriggerTime 4
#define minDistanceBetweenObjects 30

#define kMaxBalls 5

// Game Modes
#define kGameModeRandom 0
#define kGameModeLevel 1
#define kGameModeAI 2

// Game States
#define kGameStateReady    0
#define kGameStateRunning  1
#define kGameStatePaused   2
#define kGameStateGameOver 3
#define kGameStateLevelComplete 4
#define kGameStateRestart 5

// Collectables
#define kCollectableBiggerPaddle 0
#define kCollectableSmallerPaddle 1
#define kCollectableLife 2
#define kCollectableMultipleBalls 3
#define kCollectablePortalPainter 4
#define kCollectableStar 5
#define kCollectableBiggerBall 6
#define kCollectableSmallerBall 7

// Number of level in challange mode
#define kNumberOfLevels 40

// Destroy Obs Wintype
#define kDestroyObstacleWinTypeAll 0
#define kDestroyObstacleWinTypeWithColor 1
#define kDestroyObstacleWinTypeOnlyWithColor 2

// Level build helper
#define kHeight 0
#define kWidth 1

// ColorTypes
#define kColorBlack 0
#define kColorGreen 1
#define kColorBlue 2
#define kColorRed 3
#define kColorPurple 4
#define kColorOrange 5


// iPhone 3.5
#define kiPhone3InchScale 1.183375
#define kiPhone3InchReverseScale 1.183375

@class Ball;
@class Paddle;
@class ModelSizes;

@interface Model : NSObject

@property ModelSizes *sizes;
@property float minBallSpeed;
@property int comboTimeLimit;
@property int comboMulToAdd;
@property int currentLevel;
@property int time;
@property int gameMode;
@property int gameState;
@property int savedGameState;
@property Paddle *paddleLeft;
@property Paddle *paddleRight;
@property NSMutableArray *balls;
@property NSMutableArray *lifeImages;
@property int ballIdentifier;
@property int obstacleIdentifier;
@property int lifes;
@property int initialLifes;
@property int portalPainter;
@property int scoreCurrent;
@property int scoreNeeded;
@property float comboMultiplier;
@property int collectedStarsAchieved;
@property int levelTime;
@property int levelPingPongCounter;

@property bool isPaddleLeftTurn;
@property bool isPaintedPortals;
@property bool islevelTime;
@property bool islevelLimitedTouches;
@property bool isSwitchPosInLevelMode;

@property bool isWinTypeCollectStars;
@property int collectedStarsNeeded;

@property bool isWintypeDestroyObstacles;
@property int destroyObstacleWinType;
@property int destroyObsColorType;
@property int destroyObstacleNeeded;
@property int destroyObstacleAchieved;

@property NSMutableArray *colors;
@property int currentPortalPainterColor;

@property NSMutableArray *portals;
@property NSMutableArray *obstacles;
@property NSMutableArray *gravityFields;
@property NSMutableArray *blackholes;
@property NSMutableArray *cannons;
@property NSMutableArray *collectables;
@property NSMutableArray *fallingStars;
@property NSMutableArray *bonusLevelCollectables;
@property (nonatomic,retain) NSDictionary *physicalObjects;

// Micro achievment 1-3 stars
@property NSMutableArray *levelStars;

-(id)init;
-(void)spawnObstacles:(int)numObstacles random:(BOOL)rnd obstacle: (CGRect)r andIsDestructible:(BOOL) isDestructible color:(int)colorType  andLifes:(int) lifes;
-(void)spawnPortals:(int)numPortals;
-(Collectable *) spawnCollectable:(CGPoint) center withType: (int) type reactivationTime:(int) reTime;
-(void)spawnBallCanons:(int)numCanons random:(BOOL) rnd atPosition:(CGPoint) p;
-(void)spawnGravityField:(int)numFields inverseForce:(BOOL)inverseForceDirection;
-(float)randomNumFrom:(float)min To:(float) max;
-(CGPoint)getRandomPositionForObject:(PhysicalObject *) newObject;
-(void)spawnGravityFieldAtPosition:(CGPoint) p;
-(void)spawnBlackholes:(int)num;


-(void)spawnPortal:(CGPoint) frame out:(int) outSide in:(int) inSide axis:(int) axis;
-(void)spawnPortal:(CGPoint) point withColorType:(int) colorType out:(int) outSide in:(int) inSide axis:(int) axis;
-(void)spawnPortalRandomColor:(CGRect) frame out:(int) outSide in:(int) inSide axis:(int) axis;
-(void)spawnCollectable:(CGPoint) origin withType: (int) type reactivationTime:(int) reTime animationPath:(NSMutableArray*)path speed:(float)speed;
-(void)spawnBallCanon:(CGPoint) point;
-(bool)isTeleportPositionFree:(Ball *) b;
-(void)spawnBlackholeAtPosition:(CGPoint) frame withBonusLevel:(bool) isBonusLevel;
-(void)spawnObstacleSolid:(CGRect) r;
-(void)spawnObstacleDestructible:(CGRect) r  withColorType:(int)colorTpye andLifes:(int) lifes;

-(float)getScreenCenterForWidth:(float) num;
-(float)getScreenBottomForHeight:(float) num;
-(float)getScreenCenterForHeight:(float) num;
-(CGPoint)getScreenCenterPointForWidth:(int) w Height:(int) h;
-(float)getScreenCenterFor:(NSString*) gameObject mode:(bool) isWidth;
-(CGPoint)getScreenCenterPoint:(CGSize) size;
-(CGPoint)getScreenCenterPointSize:(CGSize)size PaddingX:(float) paddX Y:(float) paddY;
-(CGSize)getScreenSize;

+(float)randomNumFrom:(float)min To:(float) max;
+(UIImage *)crop:(CGRect)rect andImage:(UIImage*) image withScale:(float) scale;
+(UIImage *)scaleImage:(UIImage*) image scale:(float) scale;
+(CGRect)getScreenFrameForOrientation;
+(UIImage *)convertImageToGrayScale:(UIImage *)image;
+(UIImage *)convertImageToTintedColor:(UIImage *)image withTint:(UIColor *)color;
+(int) getNumberFromString:(NSString*)str;
+(NSMutableArray*) createSpritesWithWidth:(int)width height:(int)height num:(int)num image:(UIImage*)image scale:(float)scale yPad:(int) yPad;
+(NSMutableArray*) generateMovementPath:(id) num, ...;


#define CLAMP(x, low, high) ({\
__typeof__(x) __x = (x); \
__typeof__(low) __low = (low);\
__typeof__(high) __high = (high);\
__x > __high ? __high : (__x < __low ? __low : __x);\
})

@end
