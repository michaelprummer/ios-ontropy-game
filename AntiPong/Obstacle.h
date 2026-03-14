// Copyright (c) 2013 Michael Prummer. MIT License.
#import "Spawnables.h"
#import "SpriteEntity.h"

@interface Obstacle : Spawnables
@property bool isDestructible;
@property int lifes;
@property int colorType;
@property (nonatomic) NSArray *sprites;
@property (nonatomic) SpriteEntity *gameViewRef;
@property float borderOpacity;

- (id)initWithRect:(CGRect) frame andIsDestructible:(BOOL) isDestructible;
- (id) init:(CGRect) frame destructable:(BOOL)isDestructable andSprites:(NSArray*) sprites withLifes:(int) lifes;
- (BOOL) stillHasLife;
@end
