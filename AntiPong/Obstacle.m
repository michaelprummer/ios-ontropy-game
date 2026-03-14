// Copyright (c) 2013 Michael Prummer. MIT License.
#import "Obstacle.h"
@implementation Obstacle

- (id)initWithRect:(CGRect) frame andIsDestructible:(BOOL) isDestructible {
    self = [super initWithRect:frame];
    if (self) {
        if(isDestructible == YES) {
            self.isDestructible = YES;
            self.lifes = 2;
        } else {
            self.isDestructible = NO;
        }
    }
    return self;
}

- (id) init:(CGRect) frame destructable:(BOOL)isDestructable andSprites:(NSArray*) sprites withLifes:(int) lifes {
    self = [self initWithRect:frame andIsDestructible:isDestructable];
    
    self.sprites = sprites;
    self.lifes = lifes;
    
    return self;
}

- (BOOL) stillHasLife {
    bool alive = YES;
    if(self.lifes > 1)
        self.lifes--;
    else
        alive = NO;
    return alive;
}


@end
