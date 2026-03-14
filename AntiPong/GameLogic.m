// Copyright (c) 2013 Michael Prummer. MIT License.
//  GameLogic.m
//  Game Physics

#import "GameLogic.h"
#import "OpenALHelper.h"

@implementation GameLogic
@synthesize m;

-(id)initWithModel:(Model *) model andController:(GameFieldViewController*)controller {
    self = [super init];

    if(self) {
        self.m = model;
        self.controller = controller;
        [self initLifes];
        [self initStaticDrawView];
        [self updateScoreLabel];
    }

    return self;
}

- (void) lerpCurve:(Ball*) b {
    if(b.isInBallCanon == NO) {
        float deltaLerpHit = b.lerpHit1 - b.lerpHit2;

        if (fabsf(deltaLerpHit) > kCurveTriggerTime && b.isCurving) {
            [self scoreMultiplier:0.01];
            
            if (fabsf(deltaLerpHit) < 11) {
                b.newVelY1 -= .04;
                
            } else if (fabsf(deltaLerpHit) < 16) {
                b.newVelY1 -= .06;
            } else {
                b.newVelY1 -= .08;
            }
            
            b.velY = b.newVelY1;
            if(deltaLerpHit < 0)
                b.velY*=-1;
    
        } else if(b.isCurving) {
            [self curveBallOff:b];
        }
    }
}

- (void) checkCurveBall:(Ball*)b {
    if(b.lerpCounter == 0) {
        if(m.isPaddleLeftTurn)
            b.lerpHit1 = m.paddleLeft.frame.origin.y;
        else
            b.lerpHit1 = m.paddleRight.frame.origin.y;
        b.isLerpHitted = YES;
    }
}

- (void) curveBallOff:(Ball*) b {
    b.isCurving = NO;
    b.lerpCounter = 0;
    b.isLerpHitted = NO;
    b.newVelY1 = kMaxBallSpeedY;
}

- (void)showComboBonusLabel:(NSString*)combo withColor:(UIColor*) color {
    self.controller.gameView.comboBonusLabel.text = combo;
    self.controller.gameView.comboBonusLabel.textColor = color;
    self.controller.gameView.comboBonusView.alpha = 1;
    
    CGRect r = self.controller.gameView.comboBonusLabel.frame;

    if (combo.length > 2) {
        self.controller.gameView.comboBonusLabel.font = [UIFont boldSystemFontOfSize:22];
        r.origin.x = 70;
        
    } else if (combo.length > 1){
        self.controller.gameView.comboBonusLabel.font = [UIFont boldSystemFontOfSize:30];
        r.origin.x = 68;

    } else {
        self.controller.gameView.comboBonusLabel.font = [UIFont boldSystemFontOfSize:36];
        r.origin.x = 82;
    }

    self.controller.gameView.comboBonusLabel.frame = r;
    [UIView animateWithDuration:1 delay:1 options:nil animations:^{
        self.controller.gameView.comboBonusView.alpha = 0;
    } completion:nil];
}

- (void) checkCombo:(Ball*)b addComboBonus:(int) bonus {
    if(b.comboObstacles.x < 2) {
        b.comboObstacles = CGPointMake(b.comboObstacles.x+1, m.time);
    } else if(b.comboObstacles.x > 1 && m.time - (int)b.comboObstacles.y < m.comboTimeLimit) {
        b.comboObstacles = CGPointMake(CLAMP(b.comboObstacles.x+1, 3, 999), m.time);
        m.comboMulToAdd += bonus;
        [self showComboBonusLabel: [[NSString alloc] initWithFormat:@"%d", (int)b.comboObstacles.x] withColor:[UIColor colorWithRed:1 green:50/255.0 blue:0 alpha:1]];
    } else {
        b.comboObstacles = CGPointMake(0,0);
    }
}

- (void)initLifes {
    m.lifeImages = [[NSMutableArray alloc] init];
    for (int i=0; i<m.lifes; i++) {
        SpriteEntity *iv = [[SpriteEntity alloc] initWithImage:[UIImage imageNamed:@"icon_star.png"]];
        CGRect b = iv.frame;
        b.origin.x = 150 + i*17;
        b.origin.y = 3;
        iv.frame = b;
        [self.controller.topView addSubview:iv];
        [m.lifeImages addObject:iv];
    }
}

- (void)removeLife {
    if(m.lifes > 0) {
        m.lifes -= 1;
        [[m.lifeImages lastObject] fadeOut:.8 andRemove:YES];
        [m.lifeImages removeLastObject];
        
    } else {
        m.gameState = kGameStateGameOver;
    }
}

- (void)checkMinMaxBallSpeed:(Ball*)b {
    if(b.isInterpolatingVelXDown || b.isInterpolatingVelXUp || b.isInterpolatingVelYDown){
        [self interpolateBallSpeed:b];

    } else if(b.isInBallCanon == NO){
        if (ABS(b.velX) > kMaxBallSpeedX)
            b.isInterpolatingVelXDown = YES;
            
        else if (ABS(b.velX) < m.minBallSpeed)
            b.isInterpolatingVelXUp = YES;
        
        if (ABS(b.velY) > kMaxBallSpeedY)
            b.isInterpolatingVelYDown = YES;
    }
}


- (void) interpolateBallSpeed:(Ball*) b {
    if(b.isInterpolatingVelXDown) {
        if(ABS(b.velX) > m.minBallSpeed ) {
            if(b.velX > 0)
                b.velX -= .02;
            else
                b.velX += .02;
        } else {
            b.isInterpolatingVelXDown = NO;
        }

    } else if(b.isInterpolatingVelXUp) {
        if(ABS(b.velX) < m.minBallSpeed) {
            if(b.velX < 0)
                b.velX -= .02;
            else
                b.velX += .02;
        } else {
            b.isInterpolatingVelXUp = NO;
        }
    }
    
    if(b.isInterpolatingVelYDown){
        if(ABS(b.velY) > kMaxBallSpeedY/2) {
            if(b.velY > 0)
                b.velY -= .02;
            else
                b.velY += .02;
        } else {
            b.isInterpolatingVelYDown = NO;
        }
    }
}

- (void) turnOffBallInterpolate:(Ball*) b {
    b.isInterpolatingVelXUp=NO;
    b.isInterpolatingVelXDown=NO;
    b.isInterpolatingVelYDown=NO;
}

- (bool) intersectsObject:(PhysicalObject*) object ball:(Ball*) b {
    
    double distanceX = abs(b.center.x + b.velX*2 - object.center.x);
    double distanceY = abs(b.center.y + b.velY*2 - object.center.y);
    
    if (distanceX > (object.frame.size.width/2 + b.radius)) { return false; }
    if (distanceY > (object.frame.size.height/2 + b.radius)) { return false; }
    
    if (distanceX <= (object.frame.size.width/2)) { return true; }
    if (distanceY <= (object.frame.size.height/2)) { return true; }
    
    float cornerDistance_sq = pow((distanceX - object.frame.size.width/2),2) +
    pow((distanceY - object.frame.size.height/2),2);
    
    return (cornerDistance_sq <= pow(b.radius,2));
}

- (void)checkObstacles:(Ball*)b {
    for (int i = 0; i < m.obstacles.count; i++) {
        Obstacle *obstacle = [m.obstacles objectAtIndex:i];
        
        if(obstacle.isRotating) {
            obstacle.gameViewRef.transform = [obstacle rotate:1];
        }
             
         if(obstacle.isMoving){
             [obstacle moveAlongPath];
             UIImageView *o = self.controller.gameView.obstacles[i];
             o.frame = obstacle.frame;
         }
         
         
         bool ballIsIntersecting = [self intersectsObject:obstacle ball:b];
         
         if (!ballIsIntersecting) {
             b.isColliding = false;
             continue;
             
         } else if (ballIsIntersecting && !b.isColliding) {
             //start collisionchain
             b.isColliding = true;
             [self curveBallOff:b];
             [self turnOffBallInterpolate:b];
             
             CGRect tmp = b.frame;
             
             // Ball is at the y-height of the obstacle
             if ((b.center.y > obstacle.frame.origin.y) && b.center.y < (obstacle.frame.origin.y + obstacle.frame.size.height)) {
                 
                 if (b.center.x < obstacle.frame.origin.x                                     // ball intersects left
                  || b.center.x > (obstacle.frame.origin.x + obstacle.frame.size.width)) { // ball intersects right
                     b.velX = -b.velX;
                 }
                 
             // Ball is at the x-height of the obstacle
             } else if ((b.center.x > obstacle.frame.origin.x) && (b.center.x < (obstacle.frame.origin.x + obstacle.frame.size.width))) {
                 
                 if (b.center.y < obstacle.frame.origin.y                                   // ball intersects top
                     || b.center.y > (obstacle.frame.origin.y + obstacle.frame.size.height)){ // ball intersects bottom
                     b.velY = -b.velY;
                 }
                 
             } else if(b.center.y != obstacle.center.y){
                 CGPoint cornerPoint;
                 // Ball is above
                 if ( b.center.y < obstacle.center.y ) {
                     // Top-left
                     if(b.center.x < obstacle.center.x){
                         cornerPoint = CGPointMake(obstacle.frame.origin.x, obstacle.frame.origin.y);
                     // Top-right
                     } else if (b.center.x > obstacle.center.x) {
                         cornerPoint = CGPointMake(obstacle.frame.origin.x + obstacle.frame.size.width, obstacle.frame.origin.y);
                     }
                 // Ball is below
                 } else if ( b.center.y > obstacle.center.y){
                     // Bottom-left
                     if(b.center.x < obstacle.center.x){
                         cornerPoint = CGPointMake(obstacle.frame.origin.x,
                                                   obstacle.frame.origin.y + obstacle.frame.size.height);
                     // Bottom-right
                     } else if (b.center.x > obstacle.center.x){
                         cornerPoint = CGPointMake(obstacle.frame.origin.x + obstacle.frame.size.width,
                                                   obstacle.frame.origin.y + obstacle.frame.size.height);
                     }
                 }
                 
                 // Corner collision calculation
                 float x = b.center.x - cornerPoint.x;
                 float y = (b.center.y - cornerPoint.y)/2;
                 float c = -2 * (b.velX * x + b.velY * y) / (x * x + y * y);
                 b.velX = b.velX + c * x;
                 b.velY = b.velY + c * y;
                 
                 if(b.velY > b.velX) {
                     b.isInterpolatingVelYDown = YES;
                 }
                 
             }
             b.frame = tmp;
             
             // Check if obstcle will be destroyed
             if(ballIsIntersecting == YES) {
                 if(obstacle.isDestructible == NO) {
                     obstacle.gameViewRef.layer.borderColor = [[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:.7] CGColor];
                     [self performSelector:@selector(resetObstacleBorder:) withObject:obstacle afterDelay:.5];
                     
                 } else {
                     if(obstacle.colorType == b.emitterColorType){
                         if(obstacle.stillHasLife) {
                             // Sets the next Sprite as UIColor Pattern
                             obstacle.gameViewRef.subView.image = obstacle.sprites[CLAMP(obstacle.sprites.count-obstacle.lifes, 0, obstacle.sprites.count-1)];
                             [self.controller.gameView obstacleCollisionWithColorType:b];
                              
                              } else {
                             [self.controller.gameView.obstacles removeObject:obstacle.gameViewRef];
                             [m.obstacles removeObjectAtIndex:i];
                             [obstacle.gameViewRef removeFromSuperview];

                             [self.controller.gameView explodeObstacleEffectOn:obstacle.frame withColorType:obstacle.colorType];
                             
                             // Check if game is won
                             if(m.isWintypeDestroyObstacles){
                                 [self checkDestroyObsToWin];
                             
                             }
                    
                             [self addScoreWithLabel:20 multiplier:NO];
                             [self checkCombo:b addComboBonus:1];
                         }
                         
                     } else if(obstacle.isDestructible == YES) {
                         [self changeColorOfBallEmitter:obstacle.colorType forBall:b];
                     }
                 }
             }
             break;
         }
    }
}

-(void) resetObstacleBorder:(Obstacle*) obstacle {
    if (obstacle.isDestructible) {
        // Change not working correctly for desructalbe(is rasterized?)
    } else {
        obstacle.gameViewRef.layer.borderColor = [[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:.5] CGColor];
    }
    
}


-(void)checkDestroyObsToWin {
    if(m.destroyObstacleWinType == kDestroyObstacleWinTypeAll) {
        int c = 0;
        for(int i=0; i< m.obstacles.count;i++) {
            Obstacle * obstacle = [m.obstacles objectAtIndex:i];
            if(obstacle.isDestructible){
                c++;
            }
        }
        if(c == 0){
            m.gameState = kGameStateLevelComplete;
            m.savedGameState = kGameStateLevelComplete;
        }
        m.destroyObstacleAchieved = ABS(c - m.destroyObstacleNeeded);
        
    } else if(m.destroyObstacleWinType == kDestroyObstacleWinTypeWithColor) {
        int c = 0;
        for(int i=0; i< m.obstacles.count;i++) {
            Obstacle * obstacle = [m.obstacles objectAtIndex:i];
            
            if(obstacle.colorType == m.destroyObsColorType){
                c++;
            }
        }
        if(c == 0){
            m.gameState = kGameStateLevelComplete;
            m.savedGameState = kGameStateLevelComplete;
        }
        
        m.destroyObstacleAchieved = ABS(c - m.destroyObstacleNeeded);
        
    } else if(m.destroyObstacleWinType == kDestroyObstacleWinTypeOnlyWithColor) {
        // Not yet implemented: game over if wrong obstacle gets destroyed
    }
}

/**
 * Calculates the Ball behavior in a Gravity Field
 * */
- (void)checkGravityFields:(Ball*)b {
    for (int i=0; i<m.gravityFields.count;i++) {
        GravityField *gravityField = [m.gravityFields objectAtIndex:i];
        if(CGRectIntersectsRect(gravityField.frame, b.frame)) {
            float velY;

            // Curve the ball
            if(gravityField.center.y - b.center.y < 0)
                velY = 0.0008*(ABS(gravityField.center.x - b.center.x) + ABS(gravityField.center.y - b.center.y) + ABS(b.velX) + ABS(b.velY));
            else
                velY = -0.0008*(ABS(gravityField.center.x - b.center.x) + ABS(gravityField.center.y - b.center.y) + ABS(b.velX) + ABS(b.velY));


            b.velY += velY;
            b.velY = CLAMP(b.velY, -kMaxBallSpeedY, kMaxBallSpeedY);

            [self scoreMultiplier:0.002];
            
            b.affectedByGravityField = i;
        } else if(i == b.affectedByGravityField){
            b.affectedByGravityField = -1;
        }
    }
}

/**
 * Game Logic of all Collectables
 * */
- (void)checkCollectables:(Ball*)b {
    for (int i=0; i<m.collectables.count; i++) {
        Collectable *collectable = [m.collectables objectAtIndex:i];
        
        if(collectable.active == YES) {
            if (CGRectIntersectsRect(collectable.frame, b.frame)) {
                switch (collectable.type) {
                    case kCollectableBiggerPaddle: {
                        [self showComboBonusLabel: @"Bigger Paddle"  withColor:[UIColor greenColor]];
                            if(m.isPaddleLeftTurn) {
                                if(m.paddleLeft.frame.size.height < m.sizes.fieldHeight/1.8)
                                    [m.paddleLeft scalePaddle:1.35];
                            } else {
                                if(m.paddleLeft.frame.size.height < m.sizes.fieldHeight/1.8)
                                    [m.paddleRight scalePaddle:1.35];
                            }
                            self.controller.gameView.paddleLeft.frame = m.paddleLeft.frame;
                            self.controller.gameView.paddleRight.frame = m.paddleRight.frame;
                        } break;
                        
                        case kCollectableSmallerPaddle: {
                            [self showComboBonusLabel: @"Smaller Paddle" withColor:[UIColor redColor]];
                            if(m.isPaddleLeftTurn) {
                                if(m.paddleLeft.frame.size.height > 20)
                                    [m.paddleLeft scalePaddle:0.75];
                                [self scoreMultiplier:3];
                            } else {
                                if(m.paddleLeft.frame.size.height > 20)
                                    [m.paddleRight scalePaddle:0.75];
                                [self scoreMultiplier:3];
                            }
                            self.controller.gameView.paddleLeft.frame = m.paddleLeft.frame;
                            self.controller.gameView.paddleRight.frame = m.paddleRight.frame;
                        } break;
                        
                        case kCollectableLife: {
                            [self showComboBonusLabel: @"+ 1 Life." withColor:[UIColor greenColor]];
                            m.lifes += 1;
                            SpriteEntity *iv = [[SpriteEntity alloc] initWithImage:[UIImage imageNamed:@"icon_star.png"]];
                            CGRect b = iv.frame;
                            b.origin.x = 150 + 15 * m.lifeImages.count;
                            b.origin.y = 3;
                            iv.frame = b;
                            [m.lifeImages addObject:iv];
                            [self.controller.topView addSubview:iv];
                        } break;

                        case kCollectableMultipleBalls: {
                            int ballsToAdd = m.balls.count;
                            [b setRandomVelocityWithMaxX:kMaxBallSpeedX/2 maxY:kMaxBallSpeedY/2];
                            b.linePoints = [[NSMutableArray alloc] init];
                            for(int i = m.balls.count; i < kMaxBalls; i++) {
                                Ball *newBall = [[Ball alloc] initWithRect: b.frame];
                                [newBall setRandomVelocityWithMaxX:kMaxBallSpeedX/2 maxY:kMaxBallSpeedY/2];
                                [m.balls addObject: newBall];
                                [self.controller.gameView createBall:newBall];
                                
                                // Add 2 balls
                                if(ballsToAdd + 1 == i)
                                    break;
                            }
                            
                        } break;

                        case kCollectablePortalPainter: {
                            m.isPaintedPortals = YES;
                            m.currentPortalPainterColor = arc4random()%m.colors.count;
                            [self.controller.staticDrawView redraw];
                        } break;
                        
                        case kCollectableStar: {
                            if (m.isWinTypeCollectStars) {
                                m.collectedStarsAchieved++;
                                [self addScoreWithLabel:5 multiplier:NO];
                                if (m.collectedStarsAchieved >= m.collectedStarsNeeded) {
                                    m.gameState = kGameStateLevelComplete;
                                    m.savedGameState = kGameStateLevelComplete;
                                    
                                    [self.controller.gameLoopTimer invalidate];
                                    self.controller.gameLoopTimer = nil;
                                    [self performSelector:@selector(levelComplete:) withObject:nil afterDelay:0.5];
                                }
                            }
                        } break;
                            
                        case kCollectableBiggerBall: {
                            if(b.maxRadius > b.radius){
                                b.radius+=2;
                                b.frame = CGRectMake(b.frame.origin.x, b.frame.origin.y, b.radius*2,b.radius*2);
                                b.gameViewRef.image = [Model scaleImage:[UIImage imageNamed:@"ball.png"] scale: (b.gameViewRef.image.size.width/2)/b.radius];
                            }
                        } break;

                        case kCollectableSmallerBall: {
                            if(b.minRadius < b.radius){
                                b.radius-=2;
                                b.frame = CGRectMake(b.frame.origin.x, b.frame.origin.y, b.radius*2,b.radius*2);
                                b.gameViewRef.image = [Model scaleImage:[UIImage imageNamed:@"ball.png"] scale: (b.gameViewRef.image.size.width/2)/b.radius];
                            }
                        } break;
                }
                
                [self.controller.gameView.collectables[i] removeFromSuperview];
                [self.controller.gameView explodeObstacleEffectOn:collectable.frame withColorType:-1];
                
                if(collectable.reActivate == NO) {
                    [self.m.collectables removeObjectAtIndex:i];
                    [self.controller.gameView.collectables removeObjectAtIndex:i];
                    
                } else {
                    collectable.active = NO;
                    collectable.deactivationTime = m.time;
                }
                
                // Avoid multi collides with the new created balls
                if(collectable.type == kCollectableMultipleBalls) {
                    break;
                }
                
            }
            
            
        } else if(collectable.deactivationTime + collectable.timeToStaydeactivated < m.time) {
            collectable.active = YES;
            collectable.deactivationTime = 0;
            [self.controller.gameView addSubview: self.controller.gameView.collectables[i]];
        }
    }
}

- (void)checkBallCanons:(Ball*)b {
    for (int i = 0; i < m.cannons.count; i++) {
        Cannon *cannon = [m.cannons objectAtIndex:i];
        
        if (CGRectIntersectsRect(cannon.frame, b.frame)) {
            // Catch ball
            if (cannon.shoot == NO && cannon.isActive == YES) {
                b.isInBallCanon = YES;
                b.frame = CGRectMake(cannon.center.x - b.radius, cannon.center.y - b.radius, b.frame.size.width, b.frame.size.height);
                b.velX = 0;
                b.velY = 0;
                
                cannon.isActive = NO;
                cannon.isRotating = NO;
                CGPoint p = CGPointMake([m randomNumFrom:m.minBallSpeed To:kMaxBallSpeedX], [m randomNumFrom:0 To:kMaxBallSpeedY]);
                if (arc4random()%2==0) {
                    p.x = cannon.shootDirection.x*-1;
                }

                if (arc4random()%2==0) {
                    p.y = cannon.shootDirection.y*-1;
                }
                
                cannon.shootDirection = p;
                
                [self scoreMultiplier:1];
                [self curveBallOff:b];
                [self turnOffBallInterpolate:b];
                [self.controller.staticDrawView redraw];
            // Shoot
            } else if (cannon.shoot == YES && cannon.isActive == NO) {
                b.isInBallCanon = NO;
                b.velX = cannon.shootDirection.x;
                b.velY = cannon.shootDirection.y;
                cannon.shoot = NO;
                cannon.isRotating = YES;
                cannon.gameViewRef.alpha = .5;
                [OpenALHelper playEffectNamed:@"ballCannonSound"];
                [self performSelector:@selector(activeCannon:) withObject:cannon afterDelay:1.2];
                [self.controller.gameView fireBallCannonEffectOn:i withDirection:[self getDirectionForX:b.velX andY:b.velY]];
                [self checkCombo:b addComboBonus:1];
                [self.controller.staticDrawView redraw];
            // Hold ball
            } else {
                [cannon holdAndShoot];
            }
        }
    }
}

-(void)activeCannon:(Cannon*)cannon {
    cannon.isActive = YES;
    cannon.gameViewRef.alpha = 1;
    [self.controller.staticDrawView redraw];
}

- (double) getDirectionForX:(double) velX andY:(double) velY {
    return atan2(velY, velX);
}

/**
 * Check Blackholes and access for bonus level
 * */
- (void)checkBlackholes:(Ball*)b {
    for(int i=0; i<m.blackholes.count; i++) {
        Blackhole *blackhole = [m.blackholes objectAtIndex:i];
        if(CGRectIntersectsRect(blackhole.frame, b.frame)) {
            b.affectedByBlackhole = i;
            
            float velY = (blackhole.center.y - b.center.y < 0) ? (-.03*erfcf(.5/(ABS(blackhole.center.x - b.center.x) + ABS(blackhole.center.y - b.center.y)))):
            (.03*erfcf(.5/(ABS(blackhole.center.x - b.center.x) + ABS(blackhole.center.y - b.center.y))));
            
            
            
            if(ABS(b.velY + velY) < kMaxBallSpeedY)
                b.velY += velY;
            
            
            if (blackhole.isBonusLevel) {
                int dy = ABS(blackhole.center.y - b.center.y);
                int dx = ABS(blackhole.center.x - b.center.x);
                
                if (dy < 12 && dx < 12) {
                    b.velY = 0;
                    b.velX = 0;
                    b.isInBallCanon = YES;
                    
                    self.isBonusLevel = YES;
                    
                    [self.controller.view bringSubviewToFront:self.controller.fadeBlackView];
                    self.controller.fadeBlackView.hidden = NO;
                    self.controller.fadeBlackView.alpha = 0;
                    
                    [UIView animateWithDuration:.5 delay:0 options:nil animations:^{
                        self.controller.fadeBlackView.alpha = 1;
                    } completion:nil];
                    
                    // Remove Blackhole
                    [blackhole.gameViewRef removeFromSuperview];
                    [self.controller.gameView.blackholes removeObject:blackhole.gameViewRef];
                    [m.blackholes removeObjectAtIndex:i];
                    
                    [self performSelector:@selector(changeToBonusLevel:) withObject:b afterDelay:1.5];
                    break;
                }
                
            }
        } else if(b.affectedByBlackhole == i){
            b.affectedByBlackhole = -1;
        }
    }
}

-(void) changeToNormalLevel:(Ball *) b {
    [self.controller.gameView resetGameViewAfterBonusLevel];
    self.isBonusLevel = NO;
    [self curveBallOff:b];
    
    m.bonusLevelCollectables = [[NSMutableArray alloc] init];
}


-(void) changeToBonusLevel:(Ball*) b {
    [b setRandomVelocity];
    b.isInBallCanon = NO;
    b.affectedByBlackhole = -1;
    
    for (int i=0; i < (m.sizes.screenSize.size.width - 120 - 60)/32 ; i++) {
        for (int k=0; k < (m.sizes.screenSize.size.height - 80)/32; k++) {
            Collectable * c = [[Collectable alloc] initWithRect:CGRectMake(i * 32 + 60 + 30,
                                                                           k * 32 + 10,
                                                                           20, 20)];
            c.type = kCollectableStar;
            

            
            [m.bonusLevelCollectables addObject:c];
        }
    }
    
    [self.controller.gameView removeObjectFromGameView];
    self.controller.fadeBlackView.hidden = YES;
    self.controller.fadeBlackView.alpha = 0;
    [self performSelector:@selector(changeToNormalLevel:) withObject:b afterDelay:10];
}

-(void) checkBonusLevel:(Ball*)b {
    for (int i = (int)m.bonusLevelCollectables.count - 1; i >= 0; i--) {
        Collectable *c = [m.bonusLevelCollectables objectAtIndex:i];
        if(CGRectIntersectsRect(c.frame, b.frame)) {
            [self.controller.gameView.bonusLevelCollectables[i] removeFromSuperview];
            [self.controller.gameView.bonusLevelCollectables removeObjectAtIndex:i];
            [m.bonusLevelCollectables removeObjectAtIndex:i];
            [self addScoreWithLabel:1 multiplier:YES];
        }
    }
}

/**
 * Portals
 * */
- (void)checkPortals:(Ball*)b {
    for (int i=0; i<m.portals.count; i+=2) {
        if (i+1 >= (int)m.portals.count) break;
        Portal *portal1 = [m.portals objectAtIndex:i];
        Portal *portal2 = [m.portals objectAtIndex:i+1];
        
        if(portal1.isActive == YES && CGRectIntersectsRect(portal1.frame, b.frame)) {
            [self doPortalCollision:portal2 sourcePortal:portal1 withBall:b andPortalIndex:i];
            break;
            
        } else if(portal2.isActive == YES && CGRectIntersectsRect(portal2.frame, b.frame)) {
            [self doPortalCollision:portal1 sourcePortal:portal2 withBall:b andPortalIndex:i];
            break;
        }
    }
}

- (void) doPortalCollision:(Portal*) targetPortal sourcePortal:(Portal*) sourcePortal withBall:(Ball*)b andPortalIndex:(int) i {
    if (sourcePortal.inputSide == portalInRight && b.center.x < sourcePortal.center.x) {
        sourcePortal.isActive = NO;
        targetPortal.isActive = NO;
        [self.controller.staticDrawView redraw];
        
        [self performSelector:@selector(activePortal:) withObject:sourcePortal afterDelay:2];
        [self performSelector:@selector(activePortal:) withObject:targetPortal afterDelay:2];
        
    } else if (sourcePortal.inputSide == portalInLeft && b.center.x > sourcePortal.center.x) {
        sourcePortal.isActive = NO;
        targetPortal.isActive = NO;
        [self.controller.staticDrawView redraw];
        
        [self performSelector:@selector(activePortal:) withObject:sourcePortal afterDelay:2];
        [self performSelector:@selector(activePortal:) withObject:targetPortal afterDelay:2];

    } else {
        int outputDirection;
        CGRect ballFrame = b.frame;

        if(targetPortal.outputSide == portalOutRight) {
            outputDirection=1;
        } else if (targetPortal.outputSide == portalOutLeft){
            outputDirection=-1;
        } else {
            outputDirection=(arc4random()%2==0)?(1):(-1);
        }
        
        ballFrame.origin.x = (outputDirection == 1) ? (targetPortal.frame.origin.x + targetPortal.frame.size.width):(targetPortal.frame.origin.x - b.frame.size.width);
        ballFrame.origin.y = targetPortal.center.y;
        b.frame = ballFrame;
        
        b.isColliding = true;
        [self scoreMultiplier: .5];
        [self checkCombo:b addComboBonus:1];
        
        if([m isTeleportPositionFree:b] == NO) {
            // Ball landed inside another object after teleport - skip velocity update
        } else {
            // Draw cirlce around output portal
            [self.controller.staticDrawView drawCircle:targetPortal];
            
            // velX
            b.velX = (outputDirection == 1) ? (fabsf(b.velX)) : (-1*fabsf(b.velX));
            
            // velY
            switch (targetPortal.outputAxis) {
                case portalAxisDown:
                    b.velY = [m randomNumFrom:.25 To:b.velX/2];
                    break;
                case portalAxisUp:
                    b.velY = -[m randomNumFrom:.25 To:b.velX/2];
                    break;
                case portalAxisStraight:
                    b.velY = 0;
                    break;
                case portalAxisRandom:
                    if (arc4random()%2==0) {
                        b.velY = [m randomNumFrom:0 To:b.velX/4];
                    } else {
                        b.velY = -1*[m randomNumFrom:0 To:b.velX/4];
                    }
                    break;
                case portalAxisUnchanged:
                    break;
            }
            
            if(!m.isPaintedPortals) {
                [self changeColorOfBallEmitter:targetPortal.colorType forBall:b];
            } else {
                [self changeColorOfBallEmitter:m.currentPortalPainterColor forBall:b];
            }
            
            [self.controller.gameView firePortalEffectOn:[m.portals indexOfObject:targetPortal] withDirection: [self getDirectionForX:b.velX andY:b.velY]];
        }
    }
}

-(void) activePortal:(Portal*) portal {
    portal.isActive = YES;
    [self.controller.staticDrawView redraw];
}

-(void)changeColorOfBallEmitter:(int)newColor forBall:(Ball*)b {
    b.emitterColorType = newColor;
    for(CAEmitterCell *ec in b.emitterRef.emitterCells) {
        ec.color = [[m.colors objectAtIndex:newColor] CGColor];
    }
}

/*
 * Adds Points for every Touch from LR or RL Paddle
 * */
- (void)addScoreWithLabel:(float) points multiplier:(bool) mul {
    float p = (!mul) ? (points) : (points*m.comboMultiplier);
    m.scoreCurrent += p;
    int fontSize = (18 + p * 2 > 80) ? (80) : (18+(p * 2));
    
    self.controller.labelPointsToAdd.font=[self.controller.labelPointsToAdd.font fontWithSize:fontSize];
    self.controller.labelPointsToAdd.text = [[NSString alloc] initWithFormat:@"+ %.0f", p];
    [self.controller.labelPointsToAdd sizeToFit];
    self.controller.labelPointsToAdd.alpha = 1;
    CGRect r = self.controller.labelPointsToAdd.frame;
    r.origin.x = m.sizes.fieldWidth - (2 * fontSize);
    self.controller.labelPointsToAdd.frame = r;
    
    [UIView animateWithDuration:.85 delay:.85 options:nil animations:^{
        self.controller.labelPointsToAdd.alpha = 0;
   } completion:nil];
    
   [self updateScoreLabel];
    
    if (!m.isWintypeDestroyObstacles && !m.isWinTypeCollectStars && m.gameMode == kGameModeLevel && m.scoreCurrent >= m.scoreNeeded) {
        m.gameState = kGameStateLevelComplete;
        m.savedGameState = kGameStateLevelComplete;
    }
}

- (void)levelComplete:(id) sender {
    m.currentLevel++;
    for (int i=0; i<self.m.lifeImages.count; i++) {
        [[m.lifeImages objectAtIndex:i] removeFromSuperview];
    }
    
    [m.lifeImages removeAllObjects];
    [self.controller.gameView removeFromSuperview];
    self.controller.gameView = nil;
    self.controller.view.hidden = YES;
    [self.controller performSegueWithIdentifier:@"levelEnd" sender:self];
}

-(void) updateScoreLabel {
    if (m.scoreNeeded != 0 && !m.isWintypeDestroyObstacles && !m.isWinTypeCollectStars) {
        self.controller.scoreLabel.text = [NSString stringWithFormat:@"Score: %d/%d", m.scoreCurrent, m.scoreNeeded];
        
    } else if (m.isWintypeDestroyObstacles) {
        self.controller.scoreLabel.text = [NSString stringWithFormat:@"Score: %d/%d (%d)", m.destroyObstacleAchieved, m.destroyObstacleNeeded, m.scoreCurrent];
        
    } else if(m.isWinTypeCollectStars) {
        self.controller.scoreLabel.text = [NSString stringWithFormat:@"Score: %d/%d (%d)", m.collectedStarsAchieved, m.collectedStarsNeeded, m.scoreCurrent];
    }
}
-(void) resetComboCounter:(Ball*)b {
    b.comboObstacles = CGPointMake(0, 0);
}

- (void)scoreMultiplier:(float)mul {
    m.comboMultiplier +=mul;
    self.controller.labelScoreMultiplier.text = [NSString stringWithFormat:@"%dx", (int)m.comboMultiplier];
}

-(void) initStaticDrawView {
    self.controller.staticDrawView.backgroundColor = [UIColor clearColor];
    self.controller.staticDrawView.circles = [[NSMutableArray alloc] init];
    self.controller.staticDrawView.m = m;

    int arrowBodyMargin = 16;
    int arrowBodyWidth = arrowBodyMargin + 6;
    int arrowHeadWidth = arrowBodyWidth + 8;
    int arrowHeadHeight = 6;
    int arrowHeadBodyHeightConnection = arrowHeadHeight *.4;
    
    self.controller.staticDrawView.arrowStraight = [[NSArray alloc] initWithObjects:
            [NSValue valueWithCGPoint: CGPointMake(arrowHeadWidth, 0)],
            [NSValue valueWithCGPoint: CGPointMake(arrowBodyWidth,    arrowHeadHeight)],
            [NSValue valueWithCGPoint: CGPointMake(arrowBodyWidth,    arrowHeadBodyHeightConnection)],
            [NSValue valueWithCGPoint: CGPointMake(arrowBodyMargin,   arrowHeadBodyHeightConnection)],
            [NSValue valueWithCGPoint: CGPointMake(arrowBodyMargin,  -arrowHeadBodyHeightConnection)],
            [NSValue valueWithCGPoint: CGPointMake(arrowBodyWidth,   -arrowHeadBodyHeightConnection)],
            [NSValue valueWithCGPoint: CGPointMake(arrowBodyWidth,   -arrowHeadHeight)],
    nil];
    
    self.controller.staticDrawView.arrowRightDown = [self createPointArrow: M_PI_4];
    self.controller.staticDrawView.arrowLeftDown = [self createPointArrow: M_PI_4*3];
    self.controller.staticDrawView.arrowLeftUP = [self createPointArrow: M_PI_4*5];
    self.controller.staticDrawView.arrowRightUp = [self createPointArrow: M_PI_4*7];
    
    [self.controller.staticDrawView redraw];
}

-(NSArray*) createPointArrow:(double) rotation {
    NSMutableArray *arrow = [[NSMutableArray alloc] init];
    for (NSValue *val in self.controller.staticDrawView.arrowStraight) {
        [arrow addObject:[NSValue valueWithCGPoint: [self rotatePoint:val radian:rotation] ]];
    }
    return arrow;
}

-(CGPoint) rotatePoint:(NSValue*) val radian:(float) radian {
    CGPoint p = [val CGPointValue];
    return CGPointMake(p.x * cosf(radian) - p.y*sinf(radian), p.x*sinf(radian) + p.y*cosf(radian));
}

@end
