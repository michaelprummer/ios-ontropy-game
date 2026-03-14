// Copyright (c) 2013 Michael Prummer. MIT License.
#import "Spawnables.h"
#import "SpriteEntity.h"

#define portalOutBoth 0
#define portalOutLeft 1
#define portalOutRight 2

#define portalInBoth 0
#define portalInLeft 1
#define portalInRight 2


#define portalAxisUp 0
#define portalAxisDown 1
#define portalAxisStraight 2
#define portalAxisRandom 3
#define portalAxisUnchanged 4

@interface Portal : Spawnables
@property int outputSide;
@property int inputSide;
@property int outputAxis;
@property int colorType;
@property CGPoint shootDirection;
@property (nonatomic) SpriteEntity *gameViewRef;

@end