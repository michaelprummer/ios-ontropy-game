// Copyright (c) 2013 Michael Prummer. MIT License.
//  FallingStar.h
#import "PhysicalObject.h"
@interface FallingStar : PhysicalObject
@property int points;
@property int birth;

@property bool tapped;

@property float velX;
@property float velY;

- (id)initWithRect:(CGRect) frame birth:(int) time velX:(float)velX velY:(float)velY spawnMultiplicator:(int)mul;
- (void) fall;
@end
