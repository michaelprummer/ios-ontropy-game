// Copyright (c) 2013 Michael Prummer. MIT License.
//  LevelMenuViewController.m
#import "LevelMenuViewController.h"


@implementation LevelMenuViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.screen = [Model getScreenFrameForOrientation].size;
    self.levels = [[NSMutableArray alloc] init];

    self.gameOfLife = [[GameOfLife alloc] initWithCellSize:CGSizeMake(12, 12) andScreenSize:self.screen startSeed:5];
    [self setGameOfLifeColor:self.world.frame.origin.x];
    self.gameOfLife.cellColorAlphaAlive = 1;
    self.gameOfLife.cellColorAlphaDead = 1;
    self.gameOfLife.cellColorRedDead = .9;
    self.gameOfLife.cellColorGreenDead = .9;
    self.gameOfLife.cellColorBlueDead = .9;
    [self.gol addSubview:self.gameOfLife];

    [self generateLevelView];
    
    // LevelStar Images from UIView
    self.grayStar = [UIImage imageNamed:@"level_star_deactivated.png"];
    self.normalStar = self.levelStar01.image;
    
    // Add star currency label and icon
    self.starCurrencyIcon = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"collectableStar.png"]];
    self.starCurrencyIcon.frame = CGRectMake(self.screen.width - 50 , 10, self.starCurrencyIcon.frame.size.width, self.starCurrencyIcon.frame.size.height);
    [self.view addSubview:self.starCurrencyIcon];
    self.star_label = [[UILabel alloc] initWithFrame:CGRectMake(self.screen.width + self.starCurrencyIcon.frame.size.width-45, 10, 32, self.starCurrencyIcon.frame.size.height)];
    self.star_label.text = [[NSString alloc] initWithFormat:@"%d", self.starCurrency];
    self.star_label.textColor = [UIColor orangeColor];
    [self.view addSubview:self.star_label];
    
    UISwipeGestureRecognizer *gestureSwipeRight = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swipeHandlerRight:)];
    [gestureSwipeRight setDirection:(UISwipeGestureRecognizerDirectionRight)];
    [self.view addGestureRecognizer:gestureSwipeRight];
    
    
    UISwipeGestureRecognizer *gestureSwipLeft = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swipeHandlerLeft:)];
    [gestureSwipLeft setDirection:(UISwipeGestureRecognizerDirectionLeft)];
    [self.view addGestureRecognizer:gestureSwipLeft];
    
    self.levelInfoView.layer.cornerRadius = 8;
    self.levelInfoView.layer.masksToBounds = NO;
    self.levelInfoView.layer.shadowOpacity = .25;
    self.levelInfoView.layer.shadowRadius = 8;
    
}

-(void) viewWillDisappear:(BOOL)animated {
    [self setLoop:NO];
}

- (void)viewDidAppear:(BOOL)animated {
    [self setLoop:YES];
}

-(void)swipeHandlerRight:(UISwipeGestureRecognizer *)recognizer {
    if(self.levelInfoView.hidden == YES && self.world.frame.origin.x < 0) {
        [UIView animateWithDuration:0.5 animations:^{
            self.world.frame = CGRectMake(self.world.frame.origin.x + 568, self.world.frame.origin.y, self.world.frame.size.width, self.world.frame.size.height);
        }];
        [self setGameOfLifeColor:self.world.frame.origin.x];
    }
}

-(void)swipeHandlerLeft:(UISwipeGestureRecognizer *)recognizer {
    if(self.levelInfoView.hidden == YES && self.world.frame.origin.x > -self.world.frame.size.width + self.screen.width){
        [UIView animateWithDuration:0.5 animations:^{
            self.world.frame = CGRectMake(self.world.frame.origin.x - 568, self.world.frame.origin.y, self.world.frame.size.width, self.world.frame.size.height);
        }];
        [self setGameOfLifeColor:self.world.frame.origin.x];
    }
}

- (void) viewDidLayoutSubviews {
    [self loadWorldXPos];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    // Load User data
    self.currentWorld = [defaults integerForKey:CURRENTWORLD];
    self.unlockedWorlds = [defaults integerForKey:UNLOCKEDWORLDS];
    self.unlockedLevels = CLAMP([defaults integerForKey:UNLOCKEDLEVELS], 1, 50);
    self.levelStars = [NSMutableArray arrayWithArray:[defaults objectForKey:LEVELSTARS]];
    if(self.levelStars.count == 0){
        // App starts first time
        for (int k = 0; k < kNumberOfLevels; k++) {
            [self.levelStars addObject:@0];
        }
    }
    
    self.starCurrency = [defaults integerForKey:UNLOCK_CURRENCY];
    
    // Enable all unlocked worlds
    for(int i=0; i< self.levels.count; i++) {
        if(i < self.unlockedLevels) {
            [self.levels[i] setEnabled: YES];
            int clevelStars = [self.levelStars[i+1] integerValue];
            [self addStarsToWorldMap:clevelStars forLevel:i+1 onPos:((UIButton*)self.levels[i]).frame.origin];

        } else if ([defaults boolForKey:LAST_LEVEL_IS_FINISHED] && i == self.unlockedLevels) {
            [self.levels[i] setEnabled: YES];
            self.lastLevelFinished = i + 1;
        } else {
            [self.levels[i] setEnabled: NO];
        }
    }
    self.star_label.text = [[NSString alloc] initWithFormat:@"%d", self.starCurrency];

    [self.levelPathView redraw];
}

// Load Level or tutorial view
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    NSNumber *num = sender;
    if ([segue.identifier isEqualToString:@"TutorialView"]) {
        [segue.destinationViewController performSelector:@selector(setTutorialImage:andLabel:)
            withObject: [NSNumber numberWithInt: self.currentLevel]
            withObject: [Levels getTutorialText:self.currentLevel]];
        
    } else  {
        [segue.destinationViewController performSelector:@selector(setModel:) withObject: [NSNumber numberWithInt: [num integerValue]]];
    }
}

- (id) getLevelSetting:(int) level {
    return [Levels getLevelSettings:level];
}

- (IBAction)back:(UIButton *)sender {
    [self.view.window.rootViewController dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)levelInfoBackBtn:(id)sender {
    [self blockViews:NO];
    self.levelInfoView.hidden = YES;
}

- (IBAction)levelInfoStartBtn:(id)sender {
    self.levelInfoView.hidden = YES;
    [self blockViews:NO];
    [self performSegueWithIdentifier: @"sendLevel" sender: [NSNumber numberWithInt: self.currentLevel]];
}

- (void) loadLevel:(int) level {
    self.currentLevel = level;
    [self blockViews:YES];
    
    NSDictionary *settings = [self getLevelSetting:level];
    [[NSUserDefaults standardUserDefaults] setValue: [NSNumber numberWithFloat: self.world.frame.origin.x] forKey:WORLDVIEWPOSITION];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    self.levelInfoLevelNumber.text = [[NSString alloc] initWithFormat:@"Level %d", level];
    
    if ([[Levels getTutorialText:self.currentLevel]  isEqual: @""]) {
        self.tutorialBtn.hidden = YES;
    } else {
        self.tutorialBtn.hidden = NO;
    }
    
    
    // Display Level Stars
    int currentLevelStars = 0;
    if(self.levelStars.count != 0) {
       currentLevelStars = [[self.levelStars objectAtIndex:level] integerValue];
    }
    
    if(currentLevelStars < 3)
        self.levelStar03.image = self.grayStar;
    else
        self.levelStar03.image = self.normalStar;
    if(currentLevelStars < 2)
        self.levelStar02.image = self.grayStar;
    else
        self.levelStar02.image = self.normalStar;
    if(currentLevelStars < 1)
        self.levelStar01.image = self.grayStar;
    else
        self.levelStar01.image = self.normalStar;
    
    // Display Level Informations, what needs to be done to win
    NSMutableArray *goals = [[NSMutableArray alloc] init];
    
    // Data
    int scoreForLevel = [[settings objectForKey:SCORE] intValue];
    int stars = [[settings objectForKey: WINTYPE_STARS] intValue];
    int pingpongs = [[settings objectForKey:LEVELPINGPONGS] integerValue];
    int time = [[settings objectForKey:LEVELTIME] integerValue];
    int obstacles = [[settings objectForKey:WINTYPE_DESTROY_OBSTACLES] integerValue];

    
    if (scoreForLevel > 0) {
        [goals addObject: [[NSString alloc] initWithFormat:@"Achieve %d points", scoreForLevel]];
    }
    
    if(stars > 0) {
        [goals addObject: [[NSString alloc] initWithFormat:@"Collect %d Stars", stars]];
    }
    
    if(pingpongs > 0) {
        [goals addObject: [[NSString alloc] initWithFormat:@"Complete under %d touches.", pingpongs]];
    }

    if(time > 0) {
        [goals addObject: [[NSString alloc] initWithFormat:@"Complete under %d seconds", time]];
    }
    
    if(obstacles > 0) {
        [goals addObject: [[NSString alloc] initWithFormat:@"Collect %d obstacles", obstacles]];
    }

    // Concatinate string
    self.levelInfoRequirements.text = [goals componentsJoinedByString:@", "];

    self.levelInfoDescription.text = [settings objectForKey:LEVELDESC];
    self.levelInfoView.hidden = NO;
}

- (IBAction)tutorialBtnAction:(id)sender {
    [self performSegueWithIdentifier: @"TutorialView" sender: self];
}

-(void) blockViews:(bool) t {
    self.isWorldViewBlocked =t;
    [self.subMenuControlls setUserInteractionEnabled:!t];
    
    if(t == YES){
        self.world.alpha = .4;
        self.subMenuControlls.alpha = .4;
    } else {
        self.world.alpha = 1;
        self.subMenuControlls.alpha = 1;
    }
    
}


-(void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if(!self.isWorldViewBlocked){
        // Do touchy stuff here
    }
}

/**
 * Generates all buttons in the world view
 * and a level array
 */
-(void) generateLevelView {
    int btnWidth = 50;
    int btnHeight = 50;
    int btnPadX = 10;
    int btnTobtnDist = 81*2;

    float amp = self.screen.height/3;
    float radian = -45 * (M_PI/180.0);
    NSMutableArray *points = [[NSMutableArray alloc] init];
    
    for (int i=0; i<kNumberOfLevels; i++) {
        UIButton *level;
        float x = btnTobtnDist*i + btnPadX;
        float y = sin(radian*i)*amp + amp + 20;
        
        level = [[UIButton alloc] initWithFrame:CGRectMake(x, y, btnWidth, btnHeight)];
        [level setTitle: [[NSString alloc] initWithFormat:@"%d", i+1] forState: UIControlStateNormal];
        [level addTarget:self action:@selector(loadLevelFromBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self.levels addObject:level];
        [points addObject:[NSValue valueWithCGPoint:CGPointMake(x+btnWidth/2, y+btnHeight/2)]];
    }
    
    // Add lines to the view
    [self drawLines:points];

    // Add level btns to the view
    for (UIButton*btn in self.levels){
        [self.world addSubview:btn];
    }
}

// Draws the lines of an NSValue CGPoint array
-(void) drawLines:(NSMutableArray*) points {
    self.levelPathView = [[LevelPathView alloc] initWithFrame:self.world.frame andPoints:points andColor:[UIColor darkGrayColor]lineWidth:2];
    self.levelPathView.backgroundColor = [UIColor clearColor];
    [self.world addSubview:self.levelPathView];
}

- (IBAction)loadLevelFromBtn:(id)sender {
    int level = [Model getNumberFromString:((UIButton *)sender).currentTitle];
    self.currentLevel = level;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    bool noNeedToUnlock = [Levels getWorldNumberForLevel:level] <= [defaults integerForKey:CURRENTWORLD];
    
    if(noNeedToUnlock == YES && [defaults boolForKey:LAST_LEVEL_IS_FINISHED] == NO){
       [self loadLevel: level];
        
    } else if([defaults boolForKey:LAST_LEVEL_IS_FINISHED] == YES){
        if(level == self.lastLevelFinished){
            [self showUnlockDialog];
        } else {
            [self loadLevel: level];
        }
    } else {
        [self showUnlockDialog];
    }
}

// Draws the star state to the worldmap
- (void) addStarsToWorldMap:(int) starsNum forLevel:(int) levelNum onPos:(CGPoint) pos {
    UIImage *stars = [UIImage imageNamed:@"star_spritemap.png"];
    stars = [Model crop:CGRectMake(starsNum*(stars.size.width/4), 0, stars.size.width/4, stars.size.height) andImage:stars withScale:1];
    UIImageView *uiv = [[UIImageView alloc] initWithImage:stars];
    uiv.frame = CGRectMake(pos.x+2, pos.y+36, stars.size.width*.9, stars.size.height*.9);
    
    [self.world addSubview:uiv];
}

- (void) loadWorldXPos {
    CGRect frame = self.world.frame;
    frame.origin.x = [[[NSUserDefaults standardUserDefaults] valueForKey:WORLDVIEWPOSITION] floatValue];
    self.world.frame = frame;
}

-(void) setLoop:(bool) activate {
    if(activate == YES){
        self.loopTimer = [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(loop) userInfo:nil repeats:YES];
    } else {
        [self.loopTimer invalidate];
    }
}

-(void) showUnlockDialog {
    self.UnlockView.hidden = NO;
    int currentStars = [[NSUserDefaults standardUserDefaults] integerForKey:UNLOCK_CURRENCY];
    int neededStars = [Levels getWorldCostsFor:[Levels getWorldNumberForLevel:self.currentLevel]];
    self.unlockLabel.text = [[NSString alloc] initWithFormat:@"%d / %d", currentStars, neededStars];
    self.unlockBtn.enabled = (currentStars > neededStars) ? (YES) : (NO);
}

-(void) loop {
    [self.gameOfLife redrawView];
}

- (BOOL)prefersStatusBarHidden {return YES;}
- (void)didReceiveMemoryWarning {[super didReceiveMemoryWarning];}

- (IBAction)unlockBack:(id)sender {
    self.UnlockView.hidden = YES;
}

- (IBAction)unlockWorld:(id)sender {
    [Levels unlockWorld:self.currentLevel];
    [self.view setUserInteractionEnabled:YES];
    [self.view setAlpha:1];
    self.UnlockView.hidden = YES;
}

-(void) setGameOfLifeColor:(float) posX {
    posX = fabsf(posX/self.world.frame.size.width);

    if (posX < .2) {
        // Orange
        self.gameOfLife.cellColorRedAlive = 255/255.0;
        self.gameOfLife.cellColorGreenAlive = 200/255.0;
        self.gameOfLife.cellColorBlueAlive = 50/255.0;
    
    } else if(posX < .5){
        //Purple
        self.gameOfLife.cellColorRedAlive = 102/255.0;
        self.gameOfLife.cellColorGreenAlive = 0;
        self.gameOfLife.cellColorBlueAlive = 53/255.0;
        
    } else if(posX < .8){
        // blue
        self.gameOfLife.cellColorRedAlive = 51/255.0;
        self.gameOfLife.cellColorGreenAlive = 51/255.0;
        self.gameOfLife.cellColorBlueAlive = 204/255.0;
        
    } else {
        // green
        self.gameOfLife.cellColorRedAlive = 51/255.0;
        self.gameOfLife.cellColorGreenAlive = 204/255.0;
        self.gameOfLife.cellColorBlueAlive = 51/255.0;
        
    }
}

@end
