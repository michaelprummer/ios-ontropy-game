// Copyright (c) 2013 Michael Prummer. MIT License.
#import "Spawnables.h"
#import "SpriteEntity.h"
@interface Collectable : Spawnables
@property int type;
@property int creationTime;
@property BOOL active;
@property BOOL reActivate;
@property int deactivationTime;
@property int timeToStaydeactivated;
@property (nonatomic) SpriteEntity *gameViewRef;
- (id)initCollectableWithRect:(CGRect)frame;
@end
