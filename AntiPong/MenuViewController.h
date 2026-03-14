// Copyright (c) 2013 Michael Prummer. MIT License.
//  MenuViewController.h
#import "Constants.h"
#import "OpenALHelper.h"
#import "GameOfLife.h"

@interface MenuViewController : UIViewController

@property (weak, nonatomic) IBOutlet UIView *gameOfLifeView;
@property (nonatomic) GameOfLife *gameOfLife;
@property NSTimer *loopTimer;
@property CGSize screen;
@end
