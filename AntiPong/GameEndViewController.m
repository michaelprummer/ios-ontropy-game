// Copyright (c) 2013 Michael Prummer. MIT License.
//  LevelGameEndViewController.m
#import "GameEndViewController.h"
#import "GameKit/GameKit.h"
#define kBgQueue dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)



@implementation GameEndViewController
@synthesize m;

- (void)setModel:(Model *)model_ withSettings:()settings_ {
    self.m = model_;
    self.settings = settings_;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    self.grayStar = [UIImage imageNamed:@"level_star_deactivated.png"];
    self.normalStar = self.levelStar1.image;
    
    if (m.gameState == kGameStateGameOver) {
        self.labelHeadline.text = @"Gameover";
        [self.btnRight setTitle:@"Try Again" forState:UIControlStateNormal];
    } else if(m.gameState == kGameStateLevelComplete) {
        self.labelHeadline.text = @"Level Complete";
        [self.btnRight setTitle:@"Next Level" forState:UIControlStateNormal];
    }
    
    if (m.gameMode == kGameModeRandom) {
        self.requiredScoreValue.text = [NSString stringWithFormat:@"%d", m.scoreNeeded];
        self.labelRequiredScore.hidden = YES;
        self.requiredScoreValue.hidden = YES;
        self.achievedScoreValue.text = [NSString stringWithFormat:@"%d", m.scoreCurrent];
        
    } else if(m.gameMode == kGameModeLevel) {
        if (!m.isWintypeDestroyObstacles && !m.isWinTypeCollectStars) {
            self.requiredScoreValue.hidden = NO;
            self.labelRequiredScore.hidden = NO;
            self.requiredScoreValue.text = [NSString stringWithFormat:@"%d", m.scoreNeeded];
            self.achievedScoreValue.text = [NSString stringWithFormat:@"%d", m.scoreCurrent];

        } else {
            if (m.isWinTypeCollectStars) {
                self.labelRequiredScore.text = [NSString stringWithFormat:@"Collected: %d/%d", m.collectedStarsAchieved, m.collectedStarsNeeded];
                self.labelAchivedScore.text = [NSString stringWithFormat:@"Achived score: %d", m.scoreCurrent];
                
            } else {
                self.labelRequiredScore.text = [NSString stringWithFormat:@"Collected: %d/%d", m.destroyObstacleAchieved, m.destroyObstacleNeeded];
                self.labelAchivedScore.text = [NSString stringWithFormat:@"Achived score: %d", m.scoreCurrent];
            }
            
            self.requiredScoreValue.hidden = YES;
            self.achievedScoreValue.hidden = YES;
        }
        
        int currentLevel = m.currentLevel;
        
        if(m.gameState == kGameStateLevelComplete) {
            currentLevel--;
            int currentLevelStars = [[m.levelStars objectAtIndex:currentLevel] integerValue];

            int deltaStars =  m.initialLifes - m.lifes;
            
            if(deltaStars <= 0 && currentLevelStars < 3) {
                [m.levelStars replaceObjectAtIndex: currentLevel withObject: @3];
            } else if(deltaStars <= 1 && currentLevelStars < 2){
                [m.levelStars replaceObjectAtIndex: currentLevel withObject: @2];
            } else if(deltaStars <= 2 && currentLevelStars < 1){
                [m.levelStars replaceObjectAtIndex: currentLevel withObject: @1];
            }
            
            if(currentLevelStars != [[m.levelStars objectAtIndex:currentLevel] intValue]) {
                NSInteger cs = ABS(currentLevelStars - [[m.levelStars objectAtIndex:currentLevel] intValue]);
                currentLevelStars = [[m.levelStars objectAtIndex:currentLevel] intValue];
                NSInteger csSum = [defaults integerForKey:UNLOCK_CURRENCY] + cs;
                [defaults setInteger:csSum forKey:UNLOCK_CURRENCY];
                [defaults setObject:m.levelStars forKey:LEVELSTARS];
                [defaults synchronize];
            }
        }
        
        // Display Level Stars
        int currentLevelStars = [[m.levelStars objectAtIndex:currentLevel] integerValue];
        // Set the 3 star icons yellow or gray
        if(currentLevelStars < 3)
            self.levelStar3.image = self.grayStar;
        else
            self.levelStar3.image = self.normalStar;
        if(currentLevelStars < 2)
            self.levelStar2.image = self.grayStar;
        else
            self.levelStar2.image = self.normalStar;
        if(currentLevelStars < 1)
            self.levelStar1.image = self.grayStar;
        else
            self.levelStar1.image = self.normalStar;
        
    }
}

- (IBAction)back:(UIButton *)sender {
    if(m.gameMode == kGameModeLevel && m.gameState == kGameStateLevelComplete){
        [self saveFinishedLevel];
    }
    
    [self dismissViewControllerAnimated:YES completion:nil];
}


- (IBAction)btnRightAction:(UIButton *)sender {
    if (m.gameMode == kGameModeRandom) {
        if(m.gameState == kGameStateGameOver) {
            m.gameState = kGameStateRestart;
            m.savedGameState = kGameStateRestart;
            [self dismissViewControllerAnimated:YES completion:nil];
        }
        
    } else if (m.gameMode == kGameModeLevel && m.gameState == kGameStateGameOver) {
        self.m.currentLevel = [[self.settings objectForKey:CURRENTLEVEL] intValue];
        self.m.scoreNeeded = [[self.settings objectForKey:SCORE] intValue];
        self.m.lifes = [[self.settings objectForKey:LIFES] intValue];
        self.m.gameState = kGameStateRestart;
        self.m.savedGameState = kGameStateRestart;
        [self dismissViewControllerAnimated:YES completion:nil];

    } else if (m.gameMode == kGameModeLevel && m.gameState == kGameStateLevelComplete) {
        m.currentLevel = [[self.settings objectForKey:CURRENTLEVEL] intValue];
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        [self saveFinishedLevel];
        
        bool noNeedToUnlock = [Levels getWorldNumberForLevel:m.currentLevel] <= [defaults integerForKey:CURRENTWORLD];
        
        if(noNeedToUnlock) {
            m.scoreNeeded = [[self.settings objectForKey:SCORE] intValue];
            m.lifes = [[self.settings objectForKey:LIFES] intValue];
            m.initialLifes = [[self.settings objectForKey:LIFES] intValue];
            m.gameState = kGameStateRestart;
            m.savedGameState = kGameStateRestart;
            [self dismissViewControllerAnimated:YES completion:nil];
 
        } else {
            if([defaults integerForKey:UNLOCKEDWORLDS] >= [defaults integerForKey:CURRENTWORLD] + 1) {
                m.scoreNeeded = [[self.settings objectForKey:SCORE] intValue];
                m.lifes = [[self.settings objectForKey:LIFES] intValue];
                m.initialLifes = [[self.settings objectForKey:LIFES] intValue];
                m.gameState = kGameStateRestart;
                m.savedGameState = kGameStateRestart;
                [self dismissViewControllerAnimated:YES completion:nil];
            
            } else {
                // Hide main view for unlock view
                self.unlockView.hidden = NO;
                [self.mainView setUserInteractionEnabled:NO];
                [self.mainView setAlpha:.5];

                int curr = [defaults integerForKey:UNLOCK_CURRENCY];
                int starsNeeded = [Levels getWorldCostsFor:[defaults integerForKey:UNLOCKEDWORLDS] + 1];
                
                self.unlockCurrencyLabel.text = [NSString stringWithFormat:@"%d / %d", [defaults integerForKey:UNLOCK_CURRENCY], starsNeeded];
 
                if(curr - starsNeeded > 0) {
                    _unlockBtn.enabled = YES;
                    
                } else {
                    _unlockBtn.enabled = NO;
                    [defaults setBool:YES forKey: LAST_LEVEL_IS_FINISHED];
                    [defaults synchronize];
                }
            }
        }
    }
    
}

- (void)saveFinishedLevel {
    int currentWorld = [[NSUserDefaults standardUserDefaults] integerForKey:CURRENTWORLD];
    bool noNeedToUnlock = [Levels getWorldNumberForLevel:m.currentLevel] <= currentWorld;
    
    if(noNeedToUnlock && [[NSUserDefaults standardUserDefaults] integerForKey:UNLOCKEDLEVELS] < m.currentLevel){
        [[NSUserDefaults standardUserDefaults] setInteger:m.currentLevel forKey:UNLOCKEDLEVELS];
        [[NSUserDefaults standardUserDefaults] synchronize];
    } else if(!noNeedToUnlock){
        [[NSUserDefaults standardUserDefaults]  setBool:YES forKey: LAST_LEVEL_IS_FINISHED];
        [[NSUserDefaults standardUserDefaults]  synchronize];
    }
}
- (IBAction)unlockWorld:(id)sender {
    [Levels unlockWorld:m.currentLevel];
    [self.mainView setUserInteractionEnabled:YES];
    [self.mainView setAlpha:1];
    self.unlockView.hidden = YES;
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)unlockBackBtn:(id)sender {
    [self.mainView setUserInteractionEnabled:YES];
    [self.mainView setAlpha:1];
    self.unlockView.hidden = YES;
}

// Returns a grayscaled image
- (UIImage *)convertImageToGrayScale:(UIImage *)image {
    CGRect imageRect = CGRectMake(0, 0, image.size.width, image.size.height);
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceGray();
    CGContextRef context = CGBitmapContextCreate(nil, image.size.width, image.size.height, 8, 0, colorSpace, kCGImageAlphaNone);
    CGContextDrawImage(context, imageRect, [image CGImage]);
    CGImageRef imageRef = CGBitmapContextCreateImage(context);
    UIImage *newImage = [UIImage imageWithCGImage:imageRef];
    CGColorSpaceRelease(colorSpace);
    CGContextRelease(context);
    CFRelease(imageRef);
    return newImage;
}

-(BOOL)prefersStatusBarHidden {return YES;}
@end
