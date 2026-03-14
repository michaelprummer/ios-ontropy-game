// Copyright (c) 2013 Michael Prummer. MIT License.
#import "ParticleEmitter.h"

@implementation ParticleEmitter

- (id) init
{
    self =[super init];
    if (self){
    }
    return self;
}

// Not used anymore
- (CAEmitterLayer *)createPortalEmitter:(CGRect)rect andColor:(UIColor*) c
{    
    //Create the emitter layer
    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    emitter.emitterPosition = [self getCenterPoint:rect];
    emitter.emitterMode = kCAEmitterLayerOutline;
    emitter.emitterSize = CGSizeMake(rect.size.width, rect.size.height);

    emitter.emitterShape = kCAEmitterLayerRectangle; //Circle, Point, Line, Rectangle,
    emitter.renderMode = kCAEmitterLayerAdditive;
    emitter.spin = .1;
    emitter.scale= .35;
    emitter.seed = arc4random_uniform(100);

    //Create the emitter cell
    CAEmitterCell *particle = [CAEmitterCell emitterCell];
    particle.emissionLongitude =  M_PI *0;// 0->r,M_PI/2->u,M_PI->l,M_PI*1.5f->o
    particle.birthRate = 55;
    particle.lifetime = 0.83;
    particle.lifetimeRange = 0.5;
    particle.velocity = 15; //was20
    particle.velocityRange = 15;
    particle.emissionLatitude = 150;

    particle.emissionRange = 250;
    particle.scaleSpeed = 0.65; // was 0.3
    particle.color = c.CGColor;


    particle.alphaSpeed = -0.2;
    particle.alphaRange = 0.1;
    
    particle.contents = (__bridge id)([UIImage imageNamed:@"particle.png"].CGImage);
    particle.name = @"particle";
    emitter.emitterCells = [NSArray arrayWithObject:particle];
    return emitter;
}

//generates GravityEmitter on point pt
- (CAEmitterLayer *)createGravityEmitter:(CGRect)rect
 {
     float scaler = 1; // used to adjust displayed size
     
     CAEmitterLayer *emitter = [CAEmitterLayer layer];
     emitter.emitterPosition = [self getCenterPoint:rect];
     emitter.emitterMode = kCAEmitterLayerCuboid;
     emitter.emitterSize = CGSizeMake(rect.size.width/scaler,rect.size.height/scaler);
 
     emitter.emitterShape = kCAEmitterLayerPoint; //Circle, Point, Line, Rectangle,
     emitter.renderMode = kCAEmitterLayerAdditive;
     emitter.spin = 1;
     emitter.scale= 1.3;
     emitter.seed = arc4random_uniform(100);

     //Create the emitter cell
     CAEmitterCell *yellow_star = [CAEmitterCell emitterCell];
     yellow_star.emissionLongitude =  M_PI /2;
     yellow_star.emissionLatitude =  M_PI /2;
     yellow_star.scale = 1.1;
     yellow_star.birthRate = 10;
     yellow_star.lifetime = 5;
     yellow_star.lifetimeRange = 5;
     yellow_star.velocity = 10;//was20
     yellow_star.velocityRange = 10;
     yellow_star.emissionRange = 15;
     yellow_star.scaleSpeed = -0.1; // was 0.3
     yellow_star.alphaSpeed = -0.3;
     yellow_star.color = [UIColor colorWithRed:1 green:0.84 blue:0 alpha:0.8].CGColor;
  
     yellow_star.contents = (__bridge id)([UIImage imageNamed:@"particle.png"].CGImage);
     yellow_star.name = @"yellow_particle";
     
     CAEmitterCell *blue_star = [CAEmitterCell emitterCell];
     blue_star.emissionLongitude =  M_PI /2;
     blue_star.emissionLatitude =  M_PI /2;
     blue_star.scale = 0.5;
     blue_star.scaleRange = 0.3;
     blue_star.birthRate = 30;
     blue_star.lifetime = 4;
     blue_star.lifetimeRange = 2;
     blue_star.velocity = 20;
     blue_star.velocityRange = 5;
     blue_star.emissionRange = 15;
     blue_star.scaleSpeed = -0.3;
     blue_star.alphaSpeed = -0.1;
     blue_star.color = [UIColor colorWithRed:1 green:0.84 blue:0 alpha:0.7].CGColor;
     blue_star.contents = (__bridge id)([UIImage imageNamed:@"particle.png"].CGImage);
     blue_star.name = @"particle";
    
     
     emitter.emitterCells = [NSArray arrayWithObjects:yellow_star,blue_star,nil];
     return emitter;
 }


// effect direction: r = 0, l = 1
- (CAEmitterLayer *)firePortalEffectOn:(CGRect)rect withDirection:(double) direction andPortalID:(int) portalID withColor:(UIColor*) colorEffect {
    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    emitter.emitterPosition = [self getCenterPoint:rect];
    emitter.emitterMode = kCAEmitterLayerSurface;
    emitter.emitterSize = CGSizeMake(rect.size.width,rect.size.height);
    emitter.opacity = .6;
    emitter.emitterShape = kCAEmitterLayerRectangle; //Circle, Point, Line, Rectangle,
    //emitter.renderMode = kCAEmitterLayerAdditive;
    emitter.spin = 0;
    emitter.scale= 1;
    //emitter.seed = arc4random_uniform(100);
    CAEmitterCell *particle = [CAEmitterCell emitterCell];
    particle.emissionLongitude =  direction;
    particle.emissionRange = M_PI/5;
    particle.scale = 0.3;
    particle.scaleRange = 0.1;
    particle.birthRate = 50;
    particle.lifetime = 0.7;
    particle.lifetimeRange = 0.3;
    particle.velocity = 50;
    particle.velocityRange = 50;
    particle.scaleSpeed = -0.2;
    particle.alphaSpeed = 0;
    particle.color = colorEffect.CGColor;

    particle.contents = (__bridge id)([UIImage imageNamed:@"particleBall.png"].CGImage);
    particle.name = @"portalEffekt";
    emitter.emitterCells = [NSArray arrayWithObject:particle];

    return emitter;
}

- (CAEmitterLayer *)fireBallCannonEffectOn:(CGRect)rect withDirection:(double) direction;
{
    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    emitter.emitterPosition = [self getCenterPoint:rect];
    
    emitter.emitterMode = kCAEmitterLayerSurface;
    emitter.emitterSize = CGSizeMake(rect.size.width,rect.size.height);
    
    emitter.emitterShape = kCAEmitterLayerPoint; //Circle, Point, Line, Rectangle,
    emitter.renderMode = kCAEmitterLayerAdditive;
    emitter.spin = 0;
    emitter.scale= 1;
    //emitter.seed = arc4random_uniform(100);
    CAEmitterCell *particle = [CAEmitterCell emitterCell];
    particle.emissionLongitude =  direction;
    particle.emissionRange = M_PI/4;
    particle.scale = 1;
    particle.scaleRange = 0.5;
    particle.birthRate = 70;
    particle.lifetime = 0.3;
    particle.lifetimeRange = 0;
    particle.velocity = 110;
    particle.velocityRange = 50;
    particle.scaleSpeed = -0.2;
    particle.alphaSpeed = -0.5;
    particle.redSpeed = 80;
    particle.redRange = 80;
    particle.blueSpeed = 50;
    particle.blueRange = 50;
    particle.greenSpeed = 20;
    particle.greenRange = 20;

    //particle.color = [UIColor colorWithRed:100 green:0.0 blue:50 alpha:1].CGColor;
    particle.contents = (__bridge id)([UIImage imageNamed:@"particle.png"].CGImage);
    particle.name = @"ballCannonEffekt";
    emitter.emitterCells = [NSArray arrayWithObject:particle];
    
    return emitter;
}

- (CAEmitterLayer *) ballSparkleWith:(CGRect) rect andVelX:(float) velX andVelY:(float) velY
{
    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    emitter.emitterPosition = [self getCenterPoint:rect];
    emitter.emitterMode     = kCAEmitterLayerSurface;
    emitter.emitterShape    = kCAEmitterLayerCircle;
    emitter.scale           = .35;
    emitter.opacity         = 1;
    
    //Create the emitter cell
    CAEmitterCell *ballTail = [CAEmitterCell emitterCell];
    
    ballTail.birthRate = 60;
    ballTail.velocity = 0;
    ballTail.velocityRange = 40;
    ballTail.emissionRange = 20;
    ballTail.lifetime = 0.5;
    ballTail.lifetimeRange = 0;
    ballTail.scaleSpeed = -.7;
    ballTail.alphaSpeed = -1; // 0, FadeOut
    
    ballTail.color = [UIColor lightGrayColor].CGColor;
    ballTail.contents = (__bridge id)([UIImage imageNamed:@"particleBall.png"].CGImage);
    ballTail.name = @"ball_tail";
    
    
    emitter.emitterCells = [NSArray arrayWithObjects:ballTail,nil];
    return emitter;
}


- (CAEmitterLayer *) starSparkleWith:(CGRect) rect andVelX:(float) velX andVelY:(float) velY {
    CAEmitterLayer * emitter = [CAEmitterLayer layer];
    CAEmitterCell *particle = [CAEmitterCell emitterCell];
    emitter.emitterPosition = CGPointMake(rect.origin.x + rect.size.width/2, rect.origin.y + rect.size.height/2);
    emitter.emitterMode = kCAEmitterLayerOutline;
    emitter.emitterShape = kCAEmitterLayerLine;
    emitter.renderMode = kCAEmitterLayerAdditive;
    emitter.emitterSize = CGSizeMake(16, 0);
    
    particle.emissionLongitude =  M_PI_2;
    particle.emissionLatitude =  M_PI_2;
    particle.scale = 1.5;
    particle.birthRate = 25;
    particle.lifetime = 0.5;
    particle.velocity = velY*velY;
    particle.velocityRange = velY;
    particle.scaleSpeed = -1;
    particle.alphaSpeed = -0.3;
    particle.alphaRange = 0.2;
    particle.color = [UIColor colorWithRed:0.7 green:0.5 blue:0.2 alpha:1].CGColor;
    particle.contents = (__bridge id)([UIImage imageNamed:@"sparkle.png"].CGImage);
    emitter.emitterCells = [NSArray arrayWithObject:particle];
    return emitter;
}


- (CAEmitterLayer *)explodeObstacleEffectOn:(CGRect)rect withColor:(UIColor*)c
{
    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    emitter.emitterPosition = [self getCenterPoint:rect];
    emitter.emitterMode = kCAEmitterLayerSurface;
    emitter.emitterSize = CGSizeMake(rect.size.width,rect.size.height);
    emitter.emitterShape = kCAEmitterLayerRectangle; //Circle, Point, Line, Rectangle,
    emitter.renderMode = kCAEmitterLayerAdditive;
    emitter.spin = .5;
    emitter.scale= 1.5;
    
    emitter.seed = arc4random_uniform(100);
    CAEmitterCell *particle = [CAEmitterCell emitterCell];
    particle.emissionRange = M_PI;
    particle.scale = (rect.size.width + rect.size.height)/22.0;
    particle.birthRate = 30;
    particle.lifetime = 1;
    particle.velocity = 80 + arc4random()%30;
    particle.spin = 3 + arc4random()%3;
    particle.scaleSpeed = -0.2;
    particle.alphaSpeed = -0.8;
    particle.color = c.CGColor;
    
    particle.contents = (__bridge id)([UIImage imageNamed:@"pixel.png"].CGImage);
    particle.name = @"obstacleEffekt";
    emitter.emitterCells = [NSArray arrayWithObject:particle];
    
    return emitter;
}

- (CAEmitterLayer *)obstacleCollision:(Ball*)b withColor:(UIColor *)color {
    CAEmitterLayer *emitter = [CAEmitterLayer layer];
    CGRect rect=b.frame;

    emitter.emitterPosition = [self getCenterPoint:rect];
    emitter.emitterMode = kCAEmitterLayerSurface;
    emitter.emitterSize = CGSizeMake(rect.size.width,rect.size.height);
    emitter.emitterShape = kCAEmitterLayerRectangle; //Circle, Point, Line, Rectangle,
    emitter.scale = 4;
    
    CAEmitterCell *particle = [CAEmitterCell emitterCell];
    particle.emissionLongitude = atan2f(b.velY, b.velX) - M_PI;
    particle.emissionRange = M_PI_4;
    particle.scale=1;
    particle.birthRate = 20;
    particle.lifetime = 1;
    particle.velocity = -30;
    particle.scaleSpeed = -0.2;
    particle.alphaSpeed = -0.4;
    particle.color = color.CGColor;
    
    particle.contents = (__bridge id)([UIImage imageNamed:@"pixel.png"].CGImage);
    particle.name = @"obstacleEffekt";
    emitter.emitterCells = [NSArray arrayWithObject:particle];
    
    return emitter;



}

-(CGPoint) getCenterPoint:(CGRect) rect {
        return CGPointMake(rect.origin.x + rect.size.width/2, rect.origin.y + rect.size.height/2);
}

@end
