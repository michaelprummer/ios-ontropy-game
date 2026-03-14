// Copyright (c) 2013 Michael Prummer. MIT License.
//  FallingStar.m
#import "FallingStar.h"
@implementation FallingStar

- (id)initWithRect:(CGRect) frame birth:(int) time velX:(float)velX velY:(float)velY spawnMultiplicator:(int)mul{
    self = [super init];
    if (self) {
        self.frame = frame;
        self.birth = time + (800 + arc4random()%2048 + 10)*mul;
        //self.birth = time + arc4random()%2048;
        self.points = 3 + velY*velX;
        self.velY = velY;
        self.velX = velX;
        self.tapped = NO;
    }
    return self;
}

-(void) fall {
    CGRect f = self.frame;
    if(arc4random()%2==0)
        f.origin.x +=_velX;
    else
        f.origin.x -=_velX;

    f.origin.y +=_velY;
    
    self.frame = f;
    
}

@end
