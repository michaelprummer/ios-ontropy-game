// Copyright (c) 2013 Michael Prummer. MIT License.
//  LevelMenuViewController.h
#import <UIKit/UIKit.h>
#import <CoreData/CoreData.h>
#import "Constants.h"
#import "Model.h"
#import "Levels.h"
#import "LevelPathView.h"
#import "GameOfLife.h"

@interface LevelMenuViewController : UIViewController
// Views
@property (weak, nonatomic) IBOutlet UIView *world;
@property (weak, nonatomic) IBOutlet UIView *UnlockView;
@property (weak, nonatomic) IBOutlet UIView *subMenuControlls;
@property (weak, nonatomic) IBOutlet UIView *levelInfoView;
@property LevelPathView *levelPathView;

// Images
@property (weak, nonatomic) IBOutlet UIImageView *levelStar01;
@property (weak, nonatomic) IBOutlet UIImageView *levelStar02;
@property (weak, nonatomic) IBOutlet UIImageView *levelStar03;
@property UIImageView *starCurrencyIcon;
@property (weak, nonatomic) IBOutlet UIView *gol;
@property (nonatomic) GameOfLife *gameOfLife;
// Labels
@property (weak, nonatomic) IBOutlet UILabel *levelInfoLevelNumber;
@property (weak, nonatomic) IBOutlet UILabel *levelInfoRequirements;
@property (weak, nonatomic) IBOutlet UILabel *levelInfoDescription;
@property (weak, nonatomic) IBOutlet UILabel *unlockLabel;
@property UILabel *star_label;

// Buttons
@property (weak, nonatomic) IBOutlet UIButton *unlockBtn;
@property (weak, nonatomic) IBOutlet UIButton *tutorialBtn;
- (IBAction)unlockBack:(id)sender;
- (IBAction)unlockWorld:(id)sender;
@property (weak, nonatomic) IBOutlet UIButton *levelInfoStartBtn;

@property CGSize screen;
@property NSMutableArray * levels;
@property int lastLevelFinished; // Spieler hat letztes Level abgeschlssen aber noch nicht genug Sterne zum freischalten

// Stars and next world
@property UIImage * grayStar;
@property UIImage * normalStar;

@property NSMutableArray * levelStars;
@property NSInteger starCurrency;
@property int unlockedWorlds;
@property int unlockedLevels;
@property int currentWorld;
@property int currentLevel;
@property int time;
@property NSTimer *loopTimer;
@property NSMutableArray *levelBtnImages;
@property bool starImgAnimation;
- (IBAction)levelInfoBackBtn:(id)sender;
- (IBAction)levelInfoStartBtn:(id)sender;

// Scrollable world
@property float touchBeganX;
@property float touchEndX;
@property bool isWorldViewBlocked;

#define CLAMP(x, low, high) ({\
__typeof__(x) __x = (x); \
__typeof__(low) __low = (low);\
__typeof__(high) __high = (high);\
__x > __high ? __high : (__x < __low ? __low : __x);\
})

inline double lerp(double a, double b, double t) {
    return a + (b - a) * t;
}

inline float lerpf(float a, float b, float t) {
    return a + (b - a) * t;
}

@end
