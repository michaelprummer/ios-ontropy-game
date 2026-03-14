// Copyright (c) 2013 Michael Prummer. MIT License.
//  GameView.m
#import "GameView.h"
#import "Model.h"
#import "Paddle.h"
#import "Ball.h"
#import "SpriteEntity.h"
#import "ParticleEmitter.h"
#import "Constants.h"

@implementation GameView
@synthesize m;

- (id)initWithFrame:(CGRect)frame andModel:(Model*) model {
    self = [super initWithFrame:frame];
    if (self) {
        self.m = model;
        
        self.particleEmitter = [[ParticleEmitter alloc] init];
        self.paddleLeft = [self createPaddle:m.paddleLeft.frame];
        [self addSubview:self.paddleLeft];
        self.paddleRight = [self createPaddle:m.paddleRight.frame];
        [self addSubview:self.paddleRight];
        
        self.paddleLeftShine = [self createPaddleShine:CGRectMake(m.paddleLeft.frame.origin.x + m.sizes.paddleWidth, m.paddleLeft.frame.origin.y, m.paddleLeft.frame.size.width*4, m.paddleLeft.frame.size.height)];
        [self addSubview:self.paddleLeftShine];

        self.paddleRightShine = [self createPaddleShine:CGRectMake(m.paddleRight.frame.origin.x - m.sizes.paddleWidth*4, m.paddleRight.frame.origin.y, m.paddleRight.frame.size.width*4, m.paddleRight.frame.size.height)];
        [self addSubview:self.paddleRightShine];
        
        self.balls = [[NSMutableArray alloc] init];
        
        // Create kMaxBalls Ball emitter obj
        self.ballLayers =[[NSMutableArray alloc] init];
        for (int i=0; i < kMaxBalls; i++) {
            [self.ballLayers addObject:[[CAEmitterLayer alloc] init]];
        }
        
        // Create start balls
        for (Ball *ball in m.balls) {
            [self createBall: ball];
        }
        
        self.obstacles = [[NSMutableArray alloc] init];
        self.portals = [[NSMutableArray alloc] init];
        self.gravityFields = [[NSMutableArray alloc] init];
        self.blackholes = [[NSMutableArray alloc] init];
        self.cannons = [[NSMutableArray alloc] init];
        self.collectables = [[NSMutableArray alloc] init];
        self.bonusLevelCollectables = [[NSMutableArray alloc] init];
        [self addObjectToGameView];
        [self initComboBonusLabel];
    }
    return self;
}


- (void) addObjectToGameView {
    for (Blackhole *blackhole in self.m.blackholes) {
        SpriteEntity *blackholeView = [self createBlackhole:blackhole];
        [self.blackholes addObject:blackholeView];
        blackhole.gameViewRef = blackholeView;
        [self addSubview:blackholeView];
    }
    
    for (Obstacle *obstacle in self.m.obstacles) {
        SpriteEntity *obstacleView = [self createObstacle:obstacle];
        obstacle.gameViewRef = obstacleView;
        [self.obstacles addObject:obstacleView];
        [self addSubview:obstacleView];
    }
    for (GravityField *gravityField in self.m.gravityFields) {
        CALayer *gravityFieldView = [self createGravityField:gravityField.frame];
        gravityField.gameViewRef = gravityFieldView;
        [self.gravityFields addObject:gravityFieldView];
        [self.layer addSublayer:gravityFieldView];
    }

    for (Cannon *cannon in self.m.cannons) {
        UIImageView *cannonView = [self createCannon:cannon];
        cannon.gameViewRef = cannonView;
        [self.cannons addObject:cannonView];
        [self addSubview:cannonView];
    }
    
    for (Collectable *collectable in self.m.collectables) {
        SpriteEntity *collectableView = [self createCollectables:collectable];
        collectable.gameViewRef = collectableView;
        [self.collectables addObject:collectableView];
        [self addSubview:collectableView];
    }
}

-(void) resetGameViewAfterBonusLevel {
    for (int i=0; i<self.bonusLevelCollectables.count; i++) {
        [self.bonusLevelCollectables[i] removeFromSuperview];
    }
    
    self.bonusLevelCollectables = [[NSMutableArray alloc] init];

    
    // Readd
    for (SpriteEntity *blackholeView in self.blackholes) {
        [self addSubview:blackholeView];
    }
    
    for (SpriteEntity *obstacleView in self.obstacles) {
        [self addSubview:obstacleView];
    }
    
    for (CALayer *portalView in self.portals) {
        [self.layer addSublayer:portalView];
    }
    
    for (CALayer *gravityFieldView in self.gravityFields) {
        [self.layer addSublayer:gravityFieldView];
    }
    
    for (UIImageView *cannonView in self.cannons) {
        [self addSubview:cannonView];
    }
    
    for (SpriteEntity *collectableView in self.collectables) {
        [self addSubview:collectableView];
    }
    
    [self bringSubviewToFront:self.comboBonusLabel];
}

- (void) removeObjectFromGameView {
    for (int i=0; i < self.blackholes.count; i++) {
        [[self.blackholes objectAtIndex:i] removeFromSuperview];
    }

    for (int i=0; i < self.portals.count; i++) {
        [[self.portals objectAtIndex:i] removeFromSuperview];
    }
    
    for (int i=0; i < self.obstacles.count; i++) {
        [[self.obstacles objectAtIndex:i] removeFromSuperview];
    }

    for (int i=0; i < self.gravityFields.count; i++) {
        [[self.gravityFields objectAtIndex:i] removeFromSuperlayer];
    }

    for (int i=0; i < self.cannons.count; i++) {
        [[self.cannons objectAtIndex:i] removeFromSuperview];
    }

    for (int i=0; i < self.collectables.count; i++) {
        [[self.collectables objectAtIndex:i] removeFromSuperview];
    }
    
    // Add Bonus Level
    for (Collectable *bonus in self.m.bonusLevelCollectables) {
        SpriteEntity *bonusItem = [self createCollectables:bonus];

        [self.bonusLevelCollectables addObject:bonusItem];
        [self addSubview:bonusItem];
    }
}

- (void) initComboBonusLabel {
    self.comboBonusView = [[UIImageView alloc] initWithImage:[Model scaleImage:[UIImage imageNamed:@"combo.png"] scale:2]];
    self.comboBonusView.frame = CGRectMake([m getScreenCenterForWidth:self.comboBonusView.frame.size.width], 0, self.comboBonusView.frame.size.width, self.comboBonusView.frame.size.height);
    self.comboBonusLabel = [[UILabel alloc] initWithFrame:CGRectMake(self.comboBonusView.frame.size.width*.6, 15, self.comboBonusView.frame.size.width/2, self.comboBonusView.frame.size.height/2)];
    self.comboBonusLabel.font = [UIFont boldSystemFontOfSize:36.0f];
    [self.comboBonusView addSubview:self.comboBonusLabel];
    [self addSubview:self.comboBonusView];
    self.comboBonusView.alpha = 0;
}

- (UIImageView *)createPaddle:(CGRect) rect {
    UIImageView *paddle = [[UIImageView alloc] initWithFrame:rect];
    paddle.backgroundColor = [UIColor blackColor];
    paddle.layer.cornerRadius = 1;
    
    paddle.layer.masksToBounds = NO;
    paddle.layer.shadowColor = [[UIColor blackColor] CGColor];
    paddle.layer.shadowOpacity = .5;
    paddle.layer.shadowRadius = (rect.size.width + rect.size.height)/33;
    paddle.layer.shadowOffset = CGSizeMake((rect.size.width + rect.size.height)/42, (rect.size.width + rect.size.height)/42);
    paddle.layer.shouldRasterize = YES;
    
    return paddle;
}

- (UIImageView *)createPaddleShine:(CGRect)rect {
    UIImageView *paddle = [[UIImageView alloc] initWithFrame:rect];
    [paddle setBackgroundColor:[[UIColor alloc] initWithRed:0 green:0 blue:0 alpha:0.05]];
    paddle.layer.cornerRadius = 5;
    paddle.layer.masksToBounds = YES;
    return paddle;
}


/*
 * Creates ball image and ball-emitter
 */
- (void)createBall:(Ball*)modelBall  {
    modelBall.emitterRef = [self.particleEmitter ballSparkleWith: modelBall.frame andVelX: modelBall.velX andVelY: modelBall.velY];
    SpriteEntity * b = [[SpriteEntity alloc] initWithFrame:modelBall.frame];
    b.layer.masksToBounds = NO;
    b.layer.shadowColor = [[UIColor blackColor] CGColor];
    b.layer.shadowOpacity = .6;
    b.layer.shadowRadius = 1.15;
    b.layer.shadowOffset = CGSizeMake(.85,.85);
    b.layer.shouldRasterize = YES;
    b.image = [Model scaleImage:[UIImage imageNamed:@"ball.png"] scale: (b.image.size.width/2)/modelBall.radius];
    [self.balls addObject: b];
    [self.layer addSublayer: modelBall.emitterRef];
    [self addSubview: b];
    modelBall.gameViewRef = b;
}

- (SpriteEntity *)createObstacle:(Obstacle*) obstacleModel {
    SpriteEntity *obstacleView = [[SpriteEntity alloc] initWithFrame:obstacleModel.frame];

    obstacleView.layer.cornerRadius = 5;
    obstacleView.layer.masksToBounds = NO; // Otherwise it will clip the shadow away
    obstacleView.layer.shadowColor = [[UIColor blackColor] CGColor];
    obstacleView.layer.shadowOpacity = .4;
    obstacleView.layer.shadowRadius = 3.66;
    obstacleView.layer.shadowOffset = CGSizeMake((obstacleModel.frame.size.width + obstacleModel.frame.size.height)*.01,
                                                 (obstacleModel.frame.size.width + obstacleModel.frame.size.height)*.01);

    obstacleView.layer.shouldRasterize = YES;
    
    [obstacleView setSubViewImage:[[UIImageView alloc] initWithFrame:CGRectMake(0,0,obstacleModel.frame.size.width, obstacleModel.frame.size.height)]];
    obstacleView.subView.layer.cornerRadius = 5;
    obstacleView.subView.layer.masksToBounds = YES;
    obstacleView.subView.layer.shouldRasterize = YES;
    
    
    if(obstacleModel.isDestructible) {
        obstacleView.subView.image = [obstacleModel.sprites objectAtIndex:0];
        obstacleView.subView.layer.borderColor = [[UIColor colorWithRed:100/255.0 green:100/255.0 blue:100/255.0 alpha:.5] CGColor];
        obstacleView.subView.layer.borderWidth = 3;
    } else {
        obstacleView.subView.backgroundColor = [UIColor colorWithRed:.8 green:.8 blue:.8 alpha:.85];
        obstacleView.layer.borderColor = [[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:.5] CGColor];
        obstacleView.layer.borderWidth = 3;
    }

    return obstacleView;
}

- (SpriteEntity *)createPortal:(CGRect)rect isSecond: (Boolean) isSecond andColor:(int) c {
    SpriteEntity *portalView = [[SpriteEntity alloc] initWithFrame:rect];
    UIImage *img = [UIImage imageNamed:@"portal.png"];
    
    
    UIColor *color = NULL;
    if(c > -1 && c < m.colors.count) {
        color = [m.colors objectAtIndex:c];
    }
    
    portalView.image = [Model convertImageToTintedColor:img withTint:color];
    
    return portalView;
    //return [self.particleEmitter createPortalEmitter:rect andIsSecondPortal:isSecond andColor:color];
}


- (CALayer *)createGravityField:(CGRect)rect {
    CALayer *gravityField = [self.particleEmitter createGravityEmitter:rect];
    return gravityField;
}

- (SpriteEntity *)createBlackhole:(Blackhole*) blackholeModel {
    SpriteEntity *blackholeView = [[SpriteEntity alloc] initWithFrame:blackholeModel.frame];
    blackholeView.sprites = [Model createSpritesWithWidth:128 height:128 num:3 image:[UIImage imageNamed:@"blackHoleSprites.png"] scale:1 yPad:0];
    blackholeView.image = [blackholeView.sprites objectAtIndex:0];
    blackholeView.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:.08];
    blackholeView.layer.cornerRadius = 64;
    blackholeView.isAnimated = YES;
    
    return blackholeView;
}


- (UIImageView *)createCannon:(Cannon*) cannon {
    UIImageView *cannonView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ballCanon2.png"]];
    cannonView.frame = cannon.frame;

    if (cannon.isRotating) {
        cannonView.transform = [cannon rotate:arc4random()];
    }
    
    return cannonView;
}

/*+
 * Create Collectable
 * */
- (SpriteEntity *)createCollectables:(Collectable*)collectable  {
    SpriteEntity *collectableView = [[SpriteEntity alloc] initWithFrame:collectable.frame];
    
    switch (collectable.type) {
        case kCollectableBiggerPaddle:
            collectableView.sprites = [Model createSpritesWithWidth:32 height:32 num:1 image: [UIImage imageNamed:@"colBiggerPaddle.png"] scale:1 yPad:0];
            collectableView.image = [collectableView.sprites objectAtIndex:0];
            collectableView.isRotateAnimition = YES;
            break;
            
        case kCollectableSmallerPaddle:
            collectableView.sprites = [Model createSpritesWithWidth:32 height:32 num:1 image: [UIImage imageNamed:@"colSmallerPaddle.png"] scale:1 yPad:0];
            collectableView.image = [collectableView.sprites objectAtIndex:0];
            collectableView.isRotateAnimition = YES;
            break;
            
        case kCollectableLife:{
            collectableView.sprites = [Model createSpritesWithWidth:32 height:32 num:1 image: [UIImage imageNamed:@"colLife.png"] scale:1 yPad:0];
            collectableView.image = [collectableView.sprites objectAtIndex:0];
            collectableView.isRotateAnimition = YES;
            collectableView.isRotateSubViewOnly = YES;
            UIImageView* uiv = [[UIImageView alloc] initWithImage:[Model scaleImage:[UIImage imageNamed:@"colRing.png"] scale:1.6]];
            [collectableView setSubViewImage:uiv];

            } break;
            
        case kCollectableMultipleBalls:{
            collectableView.sprites = [Model createSpritesWithWidth:32 height:32 num:1 image: [UIImage imageNamed:@"colMultiball.png"] scale:1 yPad:0];
            collectableView.image = [collectableView.sprites objectAtIndex:0];
            collectableView.isRotateAnimition = YES;
            collectableView.isRotateSubViewOnly = YES;
        
            UIImageView* uiv = [[UIImageView alloc] initWithImage:[Model scaleImage:[UIImage imageNamed:@"colRing.png"] scale:1.6]];
            [collectableView setSubViewImage:uiv];
            
            } break;
            
        case kCollectablePortalPainter:
            collectableView.sprites = [Model createSpritesWithWidth:64 height:64 num:4 image: [UIImage imageNamed:@"colPortalPainter2.png"] scale:1 yPad:0];
            collectableView.image = [collectableView.sprites objectAtIndex:0];
            collectableView.isAnimated = YES;
            collectableView.isRotateAnimition = YES;
            break;
            
        case kCollectableStar:{
            collectableView.sprites = [Model createSpritesWithWidth:64 height:64 num:1 image: [UIImage imageNamed:@"colStarInside.png"] scale:1 yPad:0];
            collectableView.image = [collectableView.sprites objectAtIndex:0];
            collectableView.isRotateAnimition = YES;
            collectableView.isRotateSubViewOnly = YES;
            
            UIImageView* subView = [[UIImageView alloc] init];
            subView.frame = CGRectMake(0, 0, collectableView.frame.size.width, collectableView.frame.size.height);
            subView.image = [Model scaleImage:[UIImage imageNamed:@"colStarOutside.png"] scale:1];
            [collectableView setSubViewImage:subView];
            collectableView.subView.frame = subView.frame;
            
        } break;
            
        case kCollectableBiggerBall: {
            collectableView.sprites = [Model createSpritesWithWidth:32 height:32 num:1 image: [UIImage imageNamed:@"colBiggerBall.png"] scale:1 yPad:0];
            collectableView.image = [collectableView.sprites objectAtIndex:0];
            collectableView.isRotateAnimition = YES;
            collectableView.isRotateSubViewOnly = YES;
            
            UIImageView* uiv = [[UIImageView alloc] initWithImage:[Model scaleImage:[UIImage imageNamed:@"colRing.png"] scale:1.6]];
            [collectableView setSubViewImage:uiv];
            
            } break;
        case kCollectableSmallerBall: {
            collectableView.sprites = [Model createSpritesWithWidth:32 height:32 num:1 image: [UIImage imageNamed:@"colSmallerBall.png"] scale:1 yPad:0];
            collectableView.image = [collectableView.sprites objectAtIndex:0];
            collectableView.isRotateAnimition = YES;
            collectableView.isRotateSubViewOnly = YES;
            
            UIImageView* uiv = [[UIImageView alloc] initWithImage:[Model scaleImage:[UIImage imageNamed:@"colRing.png"] scale:1.6]];
            [collectableView setSubViewImage:uiv];
        } break;
            
    }
    
    if (collectable.isRotating) {
        collectableView.transform = [collectable rotate:arc4random()];
    }
    
    return collectableView;
}

- (void)spinLayer:(CALayer *)inLayer duration:(CFTimeInterval)inDuration
        direction:(int)direction
{
    CABasicAnimation* rotationAnimation;
    
    rotationAnimation =
    [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    
    rotationAnimation.toValue = [NSNumber numberWithFloat: M_PI * 2.0 * direction];
    
    rotationAnimation.duration = inDuration;
    
    rotationAnimation.timingFunction =
    [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear];
    rotationAnimation.repeatCount = HUGE_VALF;

    [inLayer addAnimation:rotationAnimation forKey:@"rotationAnimation"];
}

// effect direction: r = 0, l = 1
- (void) firePortalEffectOn:(int)portalIndex withDirection:(double)direction {
    Portal *sourcePortal = [self.m.portals objectAtIndex:portalIndex];

    UIColor* pColor = [m.colors objectAtIndex:sourcePortal.colorType];
    if(m.isPaintedPortals) {
        pColor = [m.colors objectAtIndex:m.currentPortalPainterColor];
    }
    
    CAEmitterLayer *effectLayer = [self.particleEmitter firePortalEffectOn:sourcePortal.frame withDirection:direction andPortalID:portalIndex withColor:pColor];
    
    [self.layer addSublayer: effectLayer];
    double delayInSeconds = 0.5;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
    
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void) {
        [effectLayer setLifetime:0.0];
        [effectLayer setValue:[NSNumber numberWithFloat:0.0]
               forKeyPath:@"emitterCells.portalEffekt.birthRate"];
    });
    
    delayInSeconds = 1;
    popTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void) {
            [effectLayer removeFromSuperlayer];
    });
}

- (void) explodeObstacleEffectOn:(CGRect) rect withColorType:(int) colorType {
    CAEmitterLayer *effectLayer;
    
    if (colorType == -1) {
        effectLayer = [self.particleEmitter explodeObstacleEffectOn:rect withColor:[UIColor lightGrayColor]];
    } else {
        effectLayer = [self.particleEmitter explodeObstacleEffectOn:rect withColor:[m.colors objectAtIndex:colorType]];
    }
    
    [self.layer addSublayer: effectLayer];
    double delayInSeconds = 0.5;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
    
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void) {
        [effectLayer setLifetime:0.0];
        [effectLayer setValue:[NSNumber numberWithFloat:0.0]
                   forKeyPath:@"emitterCells.obstacleEffekt.birthRate"];
    });
    
    delayInSeconds = 1;
    popTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void) {
        [effectLayer removeFromSuperlayer];
    });
}

-(void)obstacleCollisionWithColorType:(Ball*)b {
    CAEmitterLayer *effectLayer = [self.particleEmitter obstacleCollision:b withColor:[m.colors objectAtIndex:b.emitterColorType]];
    
    [self.layer addSublayer: effectLayer];
    double delayInSeconds = 0.25;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
    
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void) {
        [effectLayer setLifetime:0.0];
        [effectLayer setValue:[NSNumber numberWithFloat:0.0]
                   forKeyPath:@"emitterCells.obstacleEffekt.birthRate"];
    });
    
    delayInSeconds = 1;
    popTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void) {
        [effectLayer removeFromSuperlayer];
    });
}


- (void)fireBallCannonEffectOn:(int) cannonIndex withDirection:(double) direction
{
    Cannon *sourceBallCannon = [self.cannons objectAtIndex:cannonIndex];
    CAEmitterLayer *effectLayer = [self.particleEmitter fireBallCannonEffectOn:sourceBallCannon.frame
                                                                 withDirection:direction];
    [self.layer addSublayer: effectLayer];
    double delayInSeconds = 0.4;
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
    
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void) {
        [effectLayer setLifetime:0.0];
        [effectLayer setValue:[NSNumber numberWithFloat:0.0]
                   forKeyPath:@"emitterCells.ballCannonEffekt.birthRate"];
    });
    
    delayInSeconds = 1.5;
    popTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
    dispatch_after(popTime, dispatch_get_main_queue(), ^(void) {
        [effectLayer removeFromSuperlayer];
    });
}


- (void)ballSparkleEffect {
    for(int i = 0; i < m.balls.count; i++) {
        Ball *b = [m.balls objectAtIndex:i];
        b.emitterRef.emitterPosition = CGPointMake(b.center.x + b.velX, b.center.y + b.velY);
        
        if (b.isLerpHitted == YES && b.isCurving == YES) {
            [[b.emitterRef.emitterCells firstObject] setVelocityRange:200];
            self.ballWasCurving = YES;
            
        } else if(self.ballWasCurving && b.isCurving == NO) {
            [[b.emitterRef.emitterCells firstObject] setVelocityRange:40];
            self.ballWasCurving = NO;
        }
    }
}

- (void)fallingStarParticles:(FallingStar*) star {
    if(!self.starParticlesCreated) {
    self.starLayer = [self.particleEmitter starSparkleWith:star.frame andVelX:star.velX andVelY:star.velY];
        self.starParticlesCreated = YES;
        [self.layer addSublayer: self.starLayer];
    }
    self.starLayer.emitterPosition = CGPointMake(star.center.x, star.center.y);
}

-(UIColor*) createUIColorR:(float)r G:(float)g B:(float)b A:(float)a {
    return [UIColor colorWithRed:r/255.0 green:g/255.0 blue:b/255.0 alpha:a];
}
         
@end