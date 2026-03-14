// Copyright (c) 2013 Michael Prummer. MIT License.
//  BallCanon.m
#import "Cannon.h"

@implementation Cannon

-(void) holdAndShoot {
    if(self.timer == 60){
        self.shoot = YES;
        self.isActive = NO;
        self.timer = 0;

    } else {
        self.timer++;
     }
}

- (void)setActiveTrue {
    self.isActive = YES;
}

@end
