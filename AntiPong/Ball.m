// Copyright (c) 2013 Michael Prummer. MIT License.
//  Ball.m
#import "Ball.h"

@implementation Ball
- (id)initWithRect:(CGRect)ballFrame {
    self = [super init];
    if (self) {
        self.frame = ballFrame;

        self.radius = ballFrame.size.width/2;
        self.initRadius = ballFrame.size.width/2;
        self.minRadius = 2;
        self.maxRadius = 32;
        self.pingPonged = YES;
        self.lastCollision = 0;
        self.newVelY1 =3.5;
        
        self.linePoints = [[NSMutableArray alloc] init];
        self.affectedByGravityField = -1;
        self.affectedByBlackhole = -1;
    }
    return self;
}

- (void) setVelocityX:(float) x Y:(float)y{
    self.velX = x;
    self.velY = y;
}

-(void)setRandomVelocityWithMaxX:(float) maxX maxY:(float)maxY {
    self.velX = [self randomNumFrom:1.5f To:maxX];
    self.velY = [self randomNumFrom:0 To:maxY];
    
    if(arc4random()% 2 ==0){
        self.velX*=-1;
    }
    
    if(arc4random()% 2 ==0){
        self.velY*=-1;
    }
    
}

- (void) setRandomVelocity {
    [self setRandomVelocityWithMaxX:kMaxBallSpeedX maxY:kMaxBallSpeedY];
}

- (float)randomNumFrom:(float)min To:(float) max {
    return (fmodf(arc4random() % 11 * 0.1 + arc4random() % 11,(max-min))+min);
}

-(int) velXSgn {
    int sgn = 1;
    if (self.velX < 0) {
        sgn = -1;
    }
    return sgn;
}

-(int) velYSgn {
    int sgn = 1;
    if (self.velY < 0) {
        sgn = -1;
    }
    return sgn;
}


-(bool) velXGreaterZero {
    bool sgn = YES;
    if (self.velX < 0) {
        sgn = NO;
    }
    return sgn;
}

-(bool) velYGreaterZero {
    bool sgn = YES;
    if (self.velY < 0) {
        sgn = NO;
    }
    return sgn;
}

@end
