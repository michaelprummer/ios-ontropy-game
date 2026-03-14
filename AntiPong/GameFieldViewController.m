// Copyright (c) 2013 Michael Prummer. MIT License.
//  GameFieldViewController.m
#import "GameFieldViewController.h"
#import "OpenALHelper.h"
#import "LevelPathView.h"
@implementation GameFieldViewController
@synthesize m, g;

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.gameLoopCallsInSeconds = 0.01;
    self.touchAreaLeft = 60;
    self.touchAreaRight = m.sizes.fieldWidth - self.touchAreaLeft;
    [self reset:NO];
    m.comboTimeLimit = 120;
    m.comboMultiplier = 1;
    
    self.topView.layer.zPosition = 100;

    
    if(m.gameMode == kGameModeLevel)
        self.levelLabel.text = [NSString stringWithFormat:@"Level: %d", m.currentLevel];
    else
        self.levelLabel.hidden = YES;
    // GameView
    self.gameView = [[GameView alloc]initWithFrame:CGRectMake(0, 20, m.sizes.fieldWidth, m.sizes.fieldHeight) andModel:m];
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleGameViewTapGesture:)];
    [self.gameView addGestureRecognizer:tapGesture];
    
    [self.view addSubview:self.gameView];
    g = [[GameLogic alloc] initWithModel:m andController:self];
    
    [self.view bringSubviewToFront:self.labelPointsToAdd];
    [self.gameView setNeedsDisplay];

    // BackgoundView Setup
    self.bgView.backgroundColor = [UIColor clearColor];
    self.bgView.m = m;
    self.pauseView.layer.cornerRadius = 8;
    self.pauseView.layer.masksToBounds = NO;
    self.pauseView.layer.shadowOpacity = .25;
    self.pauseView.layer.shadowRadius = 8;
    
    // Load User Options
    self.playPaddleSound = [[NSUserDefaults standardUserDefaults] boolForKey:OPTIONS_SOUND];
    self.menuActionSheet = [[UIActionSheet alloc] initWithTitle:nil
                                                   delegate:self
                                          cancelButtonTitle:@"Back"
                                     destructiveButtonTitle:QUIT_TO_MENU
                                          otherButtonTitles:nil];
    // Set Game Loop
    [self setGameLoop:YES];
}

-(void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    if (m.islevelTime) {
        self.labelLevelTimer.hidden = NO;
        self.labelLevelTimer.text = [[NSString alloc] initWithFormat: @"%d s", m.levelTime / 100];
    } else {
        self.labelLevelTimer.hidden = YES;
    }
    
    if(m.islevelLimitedTouches) {
        self.labelLevelPingPong.text = [[NSString alloc] initWithFormat: @"%d", m.levelPingPongCounter];
        self.labelLevelPingPong.hidden = NO;
    } else {
        self.labelLevelPingPong.hidden = YES;
    }
    
    if (m.savedGameState == kGameStateGameOver || m.savedGameState == kGameStateLevelComplete) {
        [self dismissViewControllerAnimated:NO completion:nil];
        
    } else if (m.gameState == kGameStateRestart) {
        
        if (m.gameMode == kGameModeRandom) {
            self.settings = [Levels getRandomLevel];
            m.lifes = [[self.settings objectForKey:LIFES] intValue];
        } else {
            self.levelLabel.text = [NSString stringWithFormat:@"Level: %d", m.currentLevel];
        }
        
        [self reset:YES];
        
        self.gameView = [[GameView alloc]initWithFrame:CGRectMake(0, 20, m.sizes.fieldWidth, m.sizes.fieldHeight) andModel:m];
        [self.view addSubview:self.gameView];
        self.view.hidden = NO;
        
        g = [[GameLogic alloc] initWithModel:m andController:self];
        
        [self.staticDrawView redraw];
        [self setGameLoop: YES];
    }
}

/*
 * Model Setup (for current Level)
 * */
- (void)setModel:(NSNumber *) currentLevel {
    m = [[Model alloc] init];
    m.currentLevel = [currentLevel intValue];
    
    if (m.currentLevel == 0)
        self.settings = [Levels getRandomLevel];
    else
        self.settings = [Levels getLevelSettings:m.currentLevel];
    
    m.gameMode = [[self.settings objectForKey:GAME_MODE] intValue];
    
    
    if([[self.settings objectForKey:LEVELTIME] intValue] > 0) {
        m.islevelTime = YES;
        m.levelTime = [[self.settings objectForKey:LEVELTIME] intValue] * 100;
    } else {
        m.islevelTime = NO;
    }
    
    if([[self.settings objectForKey:LEVELPINGPONGS] intValue] > 0) {
        m.islevelLimitedTouches = YES;
        m.levelPingPongCounter = [[self.settings objectForKey:LEVELPINGPONGS] intValue];
    } else {
        m.islevelLimitedTouches = NO;
    }
    
    m.currentLevel = [[self.settings objectForKey:CURRENTLEVEL] intValue];
    m.isPaddleLeftTurn = YES;
    m.ballIdentifier = 0;
    m.isSwitchPosInLevelMode = NO;
    
    // Paddle Size
    m.paddleLeft = [[Paddle alloc] initWithRect:CGRectMake(60 - m.sizes.paddleWidth, self.gameView.center.y - m.sizes.initPaddleHeight/2, m.sizes.paddleWidth, m.sizes.initPaddleHeight)];
    m.paddleRight = [[Paddle alloc] initWithRect:CGRectMake(m.sizes.fieldWidth - 60 + m.sizes.paddleWidth/2, self.gameView.center.y - m.sizes.initPaddleHeight/2, m.sizes.paddleWidth, m.sizes.initPaddleHeight)];
    m.paddleRight.colorNormal = [UIColor blackColor];
    m.paddleRight.colorHover = [UIColor blueColor];
    m.paddleLeft.colorNormal = [UIColor blackColor];
    m.paddleLeft.colorHover = [UIColor blueColor];
    
    m.comboMultiplier = 1;
    m.lifes = [[self.settings objectForKey:LIFES] intValue];
    m.initialLifes = [[self.settings objectForKey:LIFES] intValue];
    m.balls = [[NSMutableArray alloc] init];

    Ball *b = [[Ball alloc] initWithRect:CGRectMake(0, 0, 10, 10)];
    b.pingPonged = false;
    [m.balls addObject: b];
    
    m.scoreNeeded = [[self.settings objectForKey:SCORE] intValue];

    //[self initFallingStars:2];
    
    if(m.gameMode == kGameModeLevel) {
        [Levels getLevel:m.currentLevel withModel:m];
    }
    
    // Load level stars
    m.levelStars = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] objectForKey:LEVELSTARS]];
    if(m.levelStars.count == 0) {
        m.levelStars = [[NSMutableArray alloc] init];
        for (int i=0; i<kNumberOfLevels; i++) {
            [m.levelStars addObject:@0];
        }
    }
    
    // Wintype destoy obstacle
    [self setDestoryObstacleInfo];
}


/*
 * GAME LOOP
 * */
- (void) gameLoop {
    if (m.gameState == kGameStateRunning) {
        // Global Game Time
        m.time++;
        
        // Animate GameObjects
        [self animate];
        
        // Time to complete current Level
        if(m.islevelTime){
            [self levelTimer];
        }
        
        for (int i=0; i < m.balls.count;i++) {
            Ball* b = [m.balls objectAtIndex:i];
           
           [self.gameView ballSparkleEffect];
            
            CGRect frame = b.frame;
            frame.origin.x = b.frame.origin.x + b.velX;
            frame.origin.y = b.frame.origin.y + b.velY;
            
            if(b.frame.origin.y < 0) {
                b.velY = -b.velY;
                frame.origin.y = 0;
                [g curveBallOff:b];
            } else if(b.frame.origin.y+b.frame.size.height > m.sizes.fieldHeight) {
                b.velY = -b.velY;
                frame.origin.y = m.sizes.fieldHeight-b.frame.size.height;
                [g curveBallOff:b];
            }
            
            // Update model and gameView ball position
            b.frame = frame;
            b.gameViewRef.frame = b.frame;
            
            //Paddle Check
            if (CGRectIntersectsRect(b.frame, m.paddleLeft.frame)) {
                
                if(!m.isPaddleLeftTurn)
                    m.isPaddleLeftTurn = YES;
                
                if (!b.pingPonged) {
                    b.pingPonged = !b.pingPonged;
                    [g addScoreWithLabel:1 multiplier:YES];
                    
                    if(m.islevelLimitedTouches) {
                        [self levelLimitedTouches];
                    }
                    
                    if(m.minBallSpeed < kMaxBallSpeedX*.75) {
                        m.minBallSpeed+= .01 * MAX(1, m.currentLevel/10);
                        b.velX = MAX(m.minBallSpeed, b.velY);
                    }
                }

                b.velX = fabsf(b.velX);
                [self doPaddleCollison:b withPaddle:m.paddleLeft.frame];
                
            } else if(CGRectIntersectsRect(b.frame, m.paddleRight.frame)) {
                if(m.isPaddleLeftTurn)
                    m.isPaddleLeftTurn = NO;
                
                if (b.pingPonged) {
                    b.pingPonged = !b.pingPonged;
                    [g addScoreWithLabel:1 multiplier:YES];

                    if(m.islevelLimitedTouches) {
                        [self levelLimitedTouches];
                    }
                    
                    if(m.minBallSpeed < kMaxBallSpeedX*.75)
                        m.minBallSpeed+= .02 * MAX(1, m.currentLevel/10);
                    
                }
                b.velX = -fabsf(b.velX) ;
                [self doPaddleCollison:b withPaddle:m.paddleRight.frame];
            }
            
            if (b.frame.origin.x < 0 || b.frame.origin.x > m.sizes.fieldWidth) {
                if(m.balls.count > 1) {
                    // Remove Balls
                    [b.gameViewRef removeFromSuperview];
                    [self.gameView.balls removeObject:b.gameViewRef];
                    [b.emitterRef removeFromSuperlayer];
                    [b.linePoints removeAllObjects];

                    [m.balls removeObject:b];
                } else {
                    m.isPaddleLeftTurn=!m.isPaddleLeftTurn;
                    [self reset:NO];
                    [g removeLife];
                }
            }
            
            [self checkBallCurving:b];
            
            if (!g.isBonusLevel) {
                [g checkCollectables:b];
                [g checkObstacles:b];
                [g checkBallCanons:b];
                [g checkPortals:b];
                [g checkGravityFields:b];
                [g checkBlackholes:b];
            } else {
                [g checkBonusLevel:b];
            }

            [g checkMinMaxBallSpeed:b];
            [self drawBackgroundLines:b];
        }
        
        if (m.gameMode == kGameModeRandom || m.isSwitchPosInLevelMode == YES) {
            [self spawnRandomObjects];
        }
        
    } else if (m.gameState == kGameStateGameOver) {
        m.savedGameState = kGameStateGameOver;
        [self.gameLoopTimer invalidate];
        self.gameLoopTimer = nil;
        [self.gameView removeFromSuperview];
        self.gameView = nil;
        self.view.hidden = YES;
        [self performSegueWithIdentifier:@"levelEnd" sender:self];
        
        
    } else if (m.gameState == kGameStateReady) {
        m.time++;
        [self.gameView ballSparkleEffect];
        [self animate];
        
    } else if(m.gameState == kGameStateLevelComplete) {
        [self.gameLoopTimer invalidate];
        self.gameLoopTimer = nil;
        [g performSelector:@selector(levelComplete:) withObject:nil afterDelay:0.5];
    }
}

-(void)checkBallCurving:(Ball*)b {
    if (b.isLerpHitted == YES && b.isCurving == NO && b.lerpCounter != 2) {
        b.lerpCounter = (b.lerpCounter+1)%3;
    } else if (b.lerpCounter == 2 && b.isCurving == NO) {
        if(m.isPaddleLeftTurn)
            b.lerpHit2 = m.paddleLeft.frame.origin.y;
        else
            b.lerpHit2 = m.paddleRight.frame.origin.y;
        if(abs(b.lerpHit1 - b.lerpHit2) > g.lerpMove) {
            b.isCurving = YES;
        } else {
            [g curveBallOff:b];
        }
    } else if (b.isLerpHitted == YES && b.isCurving == YES) {
        [g lerpCurve:b];
    }
}


-(void)doPaddleCollison:(Ball*)b withPaddle:(CGRect)frame {
    b.velY = ((frame.origin.y + frame.size.height/2) - (b.frame.origin.y + b.radius)) / - 12;
    [OpenALHelper playEffectNamed:@"paddleHit"];
    [g turnOffBallInterpolate:b];
    [g resetComboCounter:b];
    [g checkCurveBall:b];
}

-(void)reset:(BOOL)newGame {
    self.readyToBegin = NO;
    
    if(newGame) {
        m.comboMultiplier = 1;
        m.time = 0;
        
        // Reset Level Time
        if (m.islevelTime) {
            m.levelTime = [[self.settings objectForKey:LEVELTIME] intValue] * 100;
            self.labelLevelTimer.text = [[NSString alloc] initWithFormat: @"%d s", m.levelTime / 100];
            self.labelLevelTimer.hidden = NO;
        }
        
        // Reset Touches
        if(m.islevelLimitedTouches) {
            m.levelPingPongCounter = [[self.settings objectForKey:LEVELPINGPONGS] intValue];
            self.labelLevelPingPong.text = [[NSString alloc] initWithFormat: @"%d", m.levelPingPongCounter];
            self.labelLevelPingPong.hidden = NO;
        }
        
        if (m.levelTime > 0) {
            m.islevelTime = YES;
            self.labelLevelTimer.hidden = NO;
        } else {
            m.islevelTime = NO;
            self.labelLevelTimer.hidden = YES;
        }
        
        if (m.levelPingPongCounter > 0) {
            m.islevelLimitedTouches = YES;
            self.labelLevelPingPong.hidden = NO;
        } else {
            m.islevelLimitedTouches = NO;
            self.labelLevelPingPong.hidden = YES;
        }
        
        self.labelPointsToAdd.alpha = 0;
        
        for (int i=0; i<m.balls.count; i++) {
            if(i==0) {
                Ball *b = m.balls[0];
                [g curveBallOff:b];
                b.frame = CGRectMake(0, 0, b.initRadius*2, b.initRadius*2);
                b.pingPonged = NO;
                b.affectedByBlackhole = -1;
                b.affectedByGravityField = -1;
            } else {
                [m.balls removeObjectAtIndex:i];
            }
        }
        m.isPaddleLeftTurn = YES;
        m.scoreCurrent = 0;
        g.isBonusLevel = NO;
        
        [m.portals removeAllObjects];
        [m.obstacles removeAllObjects];
        [m.gravityFields removeAllObjects];
        [m.cannons removeAllObjects];
        [m.collectables removeAllObjects];
        [m.blackholes removeAllObjects];
        
        /*
         FREE RANDOM MODE OBJECTS
         */
        if(m.gameMode == kGameModeRandom) {
            [m spawnPortals: [[self.settings objectForKey:PORTALS] intValue]];
            [m spawnObstacles:[[self.settings objectForKey:OBSTACLES] intValue]  random:YES obstacle:CGRectMake(0,0,0,0) andIsDestructible:NO color:kColorBlack andLifes:0];
            [m spawnGravityField:[[self.settings objectForKey:GRAVITY_FIELDS] intValue] inverseForce:YES];
            [m spawnBallCanons:[[self.settings objectForKey:CANNONS] intValue] random:YES atPosition:CGPointMake(0,0)];
        } else if(m.gameMode == kGameModeLevel) {
            [Levels getLevel:m.currentLevel withModel:m];
        }
       
        m.destroyObstacleAchieved = 0;
        m.collectedStarsAchieved = 0;
        [self setDestoryObstacleInfo];
	}
    
    // Reset Portal Painter
    if(m.isPaintedPortals) {
        m.isPaintedPortals = NO;
        [self.staticDrawView redraw];
    }

    // Reset Paddle Size
    CGRect pl = CGRectMake(m.paddleLeft.frame.origin.x , m.sizes.fieldHeight/2 - m.paddleLeft.frame.size.height/2, m.sizes.paddleWidth, m.sizes.initPaddleHeight);
    CGRect pr = CGRectMake(m.paddleRight.frame.origin.x , m.sizes.fieldHeight/2 - m.paddleRight.frame.size.height/2, m.sizes.paddleWidth, m.sizes.initPaddleHeight);
    m.paddleLeft.frame = pl;
    m.paddleRight.frame = pr;
    self.gameView.paddleLeft.frame = pl;
    self.gameView.paddleRight.frame = pr;
    self.gameView.paddleLeft.backgroundColor = [UIColor blackColor];
    self.gameView.paddleRight.backgroundColor = [UIColor blackColor];
    
    
    for (Ball *b in m.balls) {
        if(m.isPaddleLeftTurn) {
            b.velX = 2;
            b.frame = CGRectMake(m.paddleLeft.frame.origin.x+m.paddleLeft.frame.size.width + 3, m.paddleLeft.center.y - b.radius, b.initRadius*2, b.initRadius*2);
        } else {
            b.velX = -2;
            b.frame = CGRectMake(m.paddleRight.frame.origin.x-b.frame.size.width - 3, m.paddleRight.center.y - b.radius, b.initRadius*2, b.initRadius*2);
        }
        
        b.radius = b.initRadius;
        b.gameViewRef.frame = b.frame;
        b.gameViewRef.image = [UIImage imageNamed:@"ball.png"];

        b.linePoints = [[NSMutableArray alloc] init];
        
        [(CAEmitterCell*)[b.emitterRef.emitterCells firstObject] setColor:[[UIColor lightGrayColor] CGColor]];
        
        b.emitterColorType = kColorBlack;

        if (arc4random()%2 == 0) {
            b.velY = 0.01;
        } else {
            b.velY = -0.01;
        }
        
        [g curveBallOff:b];
        [g turnOffBallInterpolate:b];
        b.pingPonged = YES;
        [self.bgView redraw];
    }
    
    if (m.comboMultiplier >= 2) {
        m.comboMultiplier/=2;
    } else {
        m.comboMultiplier = 1;
    }
    
    self.labelScoreMultiplier.text = [NSString stringWithFormat:@"%dx", (int)m.comboMultiplier];
    /*
    for (int i=0; i < m.fallingStars.count; i++) {
        [self removeFallingStar:m.fallingStars[i]];
    }
    */
//    [self initFallingStars:1];
    [self updatePaddleShine];

    m.gameState = kGameStateReady;
}

-(void) setGameLoop:(bool) activate {
    if(activate == YES){
        self.gameLoopTimer = [NSTimer scheduledTimerWithTimeInterval:self.gameLoopCallsInSeconds target:self selector:@selector(gameLoop) userInfo:nil repeats:YES];
    } else {
        [self.gameLoopTimer invalidate];
    }
}

/*
 * Animate Objects
 */
-(void)animate {
    for(int i=0; i < self.gameView.collectables.count; i++) {
        SpriteEntity *sprite = [self.gameView.collectables objectAtIndex:i];
        Collectable *collectable = [m.collectables objectAtIndex:i];
        
        // Switch Sprites
        if(sprite.isAnimated){
            if(m.time%30==0) {
                [sprite animate];
            }
        }
        
        // Pfadanimation
        if(collectable.isMoving) {
            [collectable moveAlongPath];
            CGRect mFrame = collectable.frame;
            if(sprite.isRotateAnimition)
                sprite.frame = CGRectMake(mFrame.origin.x, mFrame.origin.y, sprite.frame.size.width, sprite.frame.size.height);
            else
                sprite.frame = mFrame;
        }
        
        // Sprite rotation
        if(sprite.isRotateAnimition) {
            [sprite rotate:1];
        }
    }
    
    
    if(m.blackholes.count > 0){
        if(m.time%30==0) {
            for (int i=0; i < self.gameView.blackholes.count; i++) {
                SpriteEntity *s = [self.gameView.blackholes objectAtIndex:i];
                [s animate];
            }
        }
    }
    
    if (m.cannons.count > 0) {
        for (int i=0; i<m.cannons.count; i++) {
            Cannon *cannon = [m.cannons objectAtIndex:i];
            if(cannon.isActive && cannon.isRotating) {
                ((UIView*)self.gameView.cannons[i]).transform = [cannon rotate:1];
            }
        }
    }
    
    if (g.isBonusLevel) {
        for(int i=0; i < self.gameView.bonusLevelCollectables.count; i++) {
            SpriteEntity *sprite = [self.gameView.bonusLevelCollectables objectAtIndex:i];
            
            // Switch Sprites
            if(sprite.isAnimated){
                if(m.time%30==0) {
                    [sprite animate];
                }
            }
            
            // Sprite rotation
            if(sprite.isRotateAnimition) {
                [sprite rotate:1];
            }
            
        }
        
    }
}


- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    if(m.gameState == kGameStateRunning || m.gameState == kGameStateReady) {
        for (UITouch *touch in touches) {
            [self setPaddleLocation: [touch locationInView:self.gameView]];
        }
        
        if (m.gameState == kGameStateReady) {
            for (Ball *b in m.balls) {
                CGRect frame = b.frame;

                [self.gameView ballSparkleEffect];
                
                if(m.isPaddleLeftTurn) {
                    frame.origin.y = m.paddleLeft.frame.origin.y + (m.paddleLeft.frame.size.height/2) - b.radius;
                } else {
                    frame.origin.y = m.paddleRight.frame.origin.y + (m.paddleRight.frame.size.height/2) - b.radius;
                }
                
                b.frame = frame;
                b.gameViewRef.frame = b.frame;                
            }
        }
    }
    
    [self updatePaddleShine];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if(m.gameState != kGameStatePaused){
        UITouch *touch = [[touches allObjects] objectAtIndex:0];

        if (!touch.view.multipleTouchEnabled) {
            touch.view.multipleTouchEnabled = YES;
        }
    
        CGPoint location = [touch locationInView:self.gameView];

        if (location.x < self.touchAreaLeft){
            [self setPaddleLocation: location];
            if (!self.readyToBegin && m.isPaddleLeftTurn) {
                self.readyToBegin = YES;
            }
        
        } else if (location.x > self.touchAreaRight) {
            [self setPaddleLocation: location];
            if (!self.readyToBegin && !m.isPaddleLeftTurn) {
                self.readyToBegin = YES;
            }
        }
        if (m.gameState == kGameStateReady) {
            for (Ball *b in m.balls) {
                CGRect frame = b.frame;
                [self.gameView ballSparkleEffect];
                
                if(m.isPaddleLeftTurn) {
                    frame.origin.y = m.paddleLeft.frame.origin.y + (m.paddleLeft.frame.size.height/2) - b.radius;
                } else {
                    frame.origin.y = m.paddleRight.frame.origin.y + (m.paddleRight.frame.size.height/2) - b.radius;
                }
                
                b.frame = frame;
                b.gameViewRef.frame = b.frame;
            }
        }
        [self updatePaddleShine];
    }
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    if (m.gameState == kGameStateRunning ) {
         self.gameView.paddleLeft.backgroundColor = m.paddleLeft.colorNormal;
         self.gameView.paddleRight.backgroundColor = m.paddleLeft.colorNormal;
    } else if (m.gameState == kGameStateReady ){
        m.gameState = kGameStateRunning;
    }
}

/**
 * Handle Taps on GameView
 * */
- (void) handleGameViewTapGesture:(UITapGestureRecognizer *) tap {
    CGPoint tapLocation = [tap locationInView:tap.view];
        if(m.gameState == kGameStateRunning){
            for (FallingStar *star in m.fallingStars) {
                if(!star.tapped && CGRectContainsPoint(star.frame, tapLocation)) {
                    star.tapped = YES;
                    [g scoreMultiplier:star.points];
                    [g showComboBonusLabel:@"Star collected" withColor:[UIColor blackColor]];
                    [self removeFallingStar:star];
                    break;
                }
            }
        } else if (m.gameState == kGameStateReady ) {
            m.gameState = kGameStateRunning;
        }
}

-(void) setPaddleLocation:(CGPoint) location {
    // Touch on left side
    if(location.x < self.touchAreaLeft) {
        if(location.y < m.sizes.fieldHeight - (m.paddleLeft.frame.size.height/2) && location.y > (m.paddleLeft.frame.size.height/2)) {
            CGRect p = m.paddleLeft.frame;
            p.origin.y = location.y - (m.paddleLeft.frame.size.height/2);
            m.paddleLeft.frame = p;
            self.gameView.paddleLeft.frame = p;
            self.gameView.paddleLeft.backgroundColor = m.paddleLeft.colorHover;
        }
        
        // Touch on right side
    } else if(location.x > self.touchAreaRight) {
        if(location.y < m.sizes.fieldHeight - (m.paddleRight.frame.size.height/2) && location.y > (m.paddleRight.frame.size.height/2)) {
            CGRect p = m.paddleRight.frame;
            p.origin.y = location.y - (m.paddleRight.frame.size.height/2);
            m.paddleRight.frame = p;
            self.gameView.paddleRight.frame = p;
            self.gameView.paddleRight.backgroundColor = m.paddleLeft.colorHover;
        }
    }
}

- (void) removeFallingStar:(FallingStar *) s {
    [self.gameView.starLayer removeFromSuperlayer];
    self.gameView.starParticlesCreated = NO;
    [m.fallingStars removeObject:s];
}

- (void) checkFallingStar {
    for (int i = 0; i < m.fallingStars.count; i++) {
        FallingStar *s =  [m.fallingStars objectAtIndex:i];
        if(s.birth < m.time) {
            if (s.frame.origin.y < m.sizes.fieldHeight + 64 && s.frame.origin.x > - 64 && s.frame.origin.x < m.sizes.fieldWidth + 64) {
                [s fall];
                [self.gameView fallingStarParticles:s];
                
            } else {
                [self.gameView.starLayer removeFromSuperlayer];
                self.gameView.starParticlesCreated = NO;
                [m.fallingStars removeObjectAtIndex:i];
            }
        }
    }
    
    if(m.fallingStars.count == 0) {
        [self initFallingStars:1];
    }
    
}

- (void) initFallingStars:(int) num {
    for (int i=0; i<num; i++) {
        if(m.fallingStars.count == 0) {
            [m.fallingStars addObject:[[FallingStar alloc] initWithRect:CGRectMake( 100 + arc4random()%(m.sizes.fieldWidth-200), -100 , 32, 32)birth:m.time velX:[m randomNumFrom:-2.5 To:2.5] velY:[m randomNumFrom:1 To:2] spawnMultiplicator:1]];
        } else if(i>0){
            [m.fallingStars addObject:[[FallingStar alloc] initWithRect:CGRectMake( 100 + arc4random()%(m.sizes.fieldWidth-200), -100 , 32, 32)birth:m.time + [m.fallingStars[i-1] birth] velX:[m randomNumFrom:-2.5 To:2.5] velY:[m randomNumFrom:1 To:2] spawnMultiplicator:1]];
        }
    }
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"levelEnd"]) {
        self.settings = [Levels getLevelSettings:m.currentLevel];
        [segue.destinationViewController performSelector:@selector(setModel:withSettings:) withObject:self.m withObject:self.settings];

    } else if ([segue.identifier isEqualToString:QUIT_TO_MENU]) {
        // Just quit
    }
    
}

// 60000 Time -> 1min
- (void) levelTimer {
    if(m.levelTime > 0) {
        m.levelTime--;
        self.labelLevelTimer.text = [[NSString alloc] initWithFormat: @"%d s", m.levelTime / 100];
    } else {
        m.lifes = 0;
        for (SpriteEntity * apui in m.lifeImages) {
            [apui removeFromSuperview];
        }
        [m.lifeImages removeAllObjects];
        m.gameState = kGameStateGameOver;
    }
}

- (void) levelLimitedTouches {
    if(m.levelPingPongCounter > 0) {
        m.levelPingPongCounter--;
        self.labelLevelPingPong.text = [[NSString alloc] initWithFormat: @"%d", m.levelPingPongCounter];
    } else {
        m.gameState = kGameStateGameOver;
    }
}

- (IBAction)back:(UIButton *)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)resumeGame:(UIButton *)sender {
    self.pauseView.hidden = YES;
    [self resumeGame];
}

-(void)resumeGame {
    m.gameState = self.savedGameState;
    [self setGameLoop:YES];
}

-(void)pauseGame {
    self.savedGameState = m.gameState;
    [self setGameLoop:NO];
    m.gameState = kGameStatePaused;
}

/**
 * Defines the Size of the Paddle Shine
 * If changed update also the GameView Paddle Shine
 * */
- (void) updatePaddleShine {
    CGRect paddleLeftShine = m.paddleLeft.frame;
    paddleLeftShine.origin.x += m.sizes.paddleWidth;
    paddleLeftShine.size.width *=4;
    self.gameView.paddleLeftShine.frame = paddleLeftShine;
    CGRect paddleRightShine = m.paddleRight.frame;
    paddleRightShine.origin.x -= m.sizes.paddleWidth*4;
    paddleRightShine.size.width *=4;
    self.gameView.paddleRightShine.frame = paddleRightShine;
}

- (void) spawnRandomObjects {
    // Zufälliges dynamisches verteilen von Objekten
    int MINIMAL_SPAWNTIME = 20;
    int START_SPAWNTIME = 199;
    int MAX_PORTAL_COUNT = 4;
    
    int decrement = floor(m.time / 6000);
    int spawnTime = MAX(START_SPAWNTIME - decrement, MINIMAL_SPAWNTIME);
    int maxObjects  = 15;
    
    if (m.time%spawnTime == 0) {
        
        //Count active objects
        int objectCount = 0;
        for (NSString* key in self.m.physicalObjects) {
            objectCount+= [[self.m.physicalObjects objectForKey:key] count];
        }
        
        if (arc4random()%maxObjects > objectCount) {
            //SPAWN objects
            switch (arc4random()%7) {
                case 0:
                {
                    //spawn ballcannon
                    [m spawnBallCanons:1 random:YES atPosition:CGPointMake(0, 0)];
                    //fetch the newest ballCannon from the model
                    Cannon *ballCannon = [m.cannons objectAtIndex:([m.cannons count] -1)];
                    UIView *cannonView = [self.gameView createCannon:ballCannon];
                    [self.gameView.cannons addObject:cannonView];
                    [self.gameView addSubview:cannonView];
                    break;
                }
                    
                case 1:
                {
                    //spawn portals
                    int oldNumOfPortals = self.m.portals.count;
                    
                    if (oldNumOfPortals < MAX_PORTAL_COUNT){
                        [m spawnPortals:1];
                        //find the newest two portals in the model
                        for (int i=oldNumOfPortals; i<self.m.portals.count; i++) {
                            Portal* portal = [self.m.portals objectAtIndex:i];
                            SpriteEntity *portalView = [self.gameView createPortal:portal.frame isSecond:NO andColor:NULL];
                            [self.gameView.portals addObject:portalView];
                            [self.gameView addSubview:portalView];
                        }
                    }
                    break;
                }
                case 2:
                {
                    //spawn gravity field
                    [m spawnGravityField:1 inverseForce:YES];
                    GravityField * newGravityField = [m.gravityFields objectAtIndex:[m.gravityFields count] -1];
                    CALayer *gravityFieldView = [self.gameView createGravityField:newGravityField.frame];
                    [self.gameView.gravityFields addObject:gravityFieldView];
                    [self.gameView.layer addSublayer:gravityFieldView];
                    break;
                }
                case 3:
                    
                {
                    //spawn collectable
                    int collectableType = arc4random()%5;
                    CGPoint DUMMY_POINT = {0.0f, 0.0f};
                    Collectable * collectable = [m spawnCollectable: DUMMY_POINT withType: collectableType reactivationTime:0];
                    collectable.center =  [m getRandomPositionForObject:collectable];
                    
                    UIView *collectableView = [self.gameView createCollectables:collectable];
                    [self.gameView.collectables addObject:collectableView];
                    [self.gameView addSubview:collectableView];
                    break;
                }
                default:
                {
                    //spawn obstacle
                    [m spawnObstacles:1 random:YES obstacle:CGRectMake(0,0,0,0) andIsDestructible:YES color:kColorBlack andLifes:2];
                    Obstacle  *o = [m.obstacles objectAtIndex:[m.obstacles count] -1];
                    SpriteEntity *obstacleView = [self.gameView createObstacle:o];
                    [self.gameView.obstacles addObject:obstacleView];
                    [self.gameView addSubview:obstacleView];
                    break;
                }
            }
        }
        
        
        //delete one of the existing objects
        if(arc4random()%maxObjects < objectCount  && objectCount > 0){
            
            int indexToBeDeleted = arc4random()%objectCount;
            
            for (NSString* key in self.m.physicalObjects) {
                for (PhysicalObject *oldObject in [self.m.physicalObjects objectForKey:key]){
                    if (indexToBeDeleted == 0)
                    {
                        // Delete object
                        if ([key  isEqual: @"portals"]){
                            for (int i=0; i<2; i++) {
                                [self.gameView.portals[0] removeFromSuperlayer];
                                [self.gameView.portals removeObjectAtIndex:0];
                                [self.m.portals removeObjectAtIndex:0];
                            }
                            break;
                        }else if ([key  isEqual: @"obstacles"]){
                            [self.gameView.obstacles[0] removeFromSuperview];
                            [self.gameView.obstacles removeObjectAtIndex:0];
                            [self.m.obstacles removeObjectAtIndex:0];
                            break;
                        }else if ([key isEqual:@"gravityFields"]){
                            [self.gameView.gravityFields[0] removeFromSuperlayer];
                            [self.gameView.gravityFields removeObjectAtIndex:0];
                            [self.m.gravityFields removeObjectAtIndex:0];
                            break;
                        }else if([key isEqual:@"cannons"]){
                            Cannon *bc = [self.m.cannons objectAtIndex:0];
                            
                            if(bc.isActive == YES){
                                [self.gameView.cannons[0] removeFromSuperview];
                                [self.gameView.cannons removeObjectAtIndex:0];
                                [self.m.cannons removeObjectAtIndex:0];
                            } else {
                                // If not active == contains a ball
                                indexToBeDeleted++;
                            }
                            break;
                        }
                    } else {
                        indexToBeDeleted--;
                    }
                }
            }
            
        }
        
    }
}

- (void) setDestoryObstacleInfo {
    if (m.isWintypeDestroyObstacles) {
        int count = 0;

        if (m.destroyObstacleWinType == kDestroyObstacleWinTypeAll) {
            for (Obstacle *o in m.obstacles) {
                if (o.isDestructible) {
                    count++;
                }
            }
        } else if (m.destroyObstacleWinType == kDestroyObstacleWinTypeWithColor || m.destroyObstacleWinType == kDestroyObstacleWinTypeOnlyWithColor) {
            for (Obstacle *o in m.obstacles) {
                if (o.isDestructible && o.colorType == m.destroyObsColorType) {
                    count++;
                }
            }
        }
        m.destroyObstacleNeeded = count;
    }
}

-(void) drawBackgroundLines:(Ball*)b {
    // Add new path point
    if(b.isCurving && b.isLerpHitted){
        if (m.time%(5)==0) {
            NSValue *val = [NSValue valueWithCGPoint:CGPointMake(b.center.x + b.velX*3, b.center.y+b.velY*3)];
            [b.linePoints insertObject:val atIndex:0];
            
            if (b.linePoints.count > 18) {
                [b.linePoints removeLastObject];
            }
        }
        
    } else {
        if (m.time%(15)==0) {
            NSValue *val = [NSValue valueWithCGPoint:CGPointMake(b.center.x + b.velX, b.center.y+b.velY)];
            [b.linePoints insertObject:val atIndex:0];
            if (b.linePoints.count > 18) {
                [b.linePoints removeLastObject];
            }
        }

    }

    if (m.time%4==0) {
        [self.bgView redraw];
    }
    
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (IBAction)pauseBtn:(id)sender {
    if(m.gameState == kGameStateRunning || m.gameState == kGameStateReady) {
        [self pauseGame];
        self.pauseView.hidden = NO;
        [self.view addSubview:self.pauseView];
    }
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    NSString *buttonTitle = [actionSheet buttonTitleAtIndex:buttonIndex];
    
    if  ([buttonTitle isEqualToString:QUIT_TO_MENU]) {
        [self performSegueWithIdentifier:QUIT_TO_MENU sender:self];
    }
}

- (IBAction)backToMenu:(id)sender {
    [self.menuActionSheet showInView:self.view];
}
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation {
    return ((interfaceOrientation == UIInterfaceOrientationLandscapeLeft) || (interfaceOrientation == UIInterfaceOrientationLandscapeRight));
}
@end