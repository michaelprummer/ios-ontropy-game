// Copyright (c) 2013 Michael Prummer. MIT License.
#import "Spawnables.h"
@interface Cannon : Spawnables
@property (nonatomic) UIImageView *gameViewRef;
@property int timer;
@property bool shoot;
@property CGPoint shootDirection;

- (void)holdAndShoot;
- (void)setActiveTrue;

@end
