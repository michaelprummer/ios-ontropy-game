// Copyright (c) 2013 Michael Prummer. MIT License.
#import "MenuViewController.h"
@interface MenuViewController ()
@end

@implementation MenuViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self initializeUserDefaults];
    [self.view addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapGesture:)]];
    if ([self.title isEqualToString:@"Menu"]){[self initializeSounds];}

    self.gameOfLife = [[GameOfLife alloc] initWithCellSize:CGSizeMake(9.95, 10) andScreenSize:[self getScreenFrameForCurrentOrientation].size startSeed:6];
    self.gameOfLife.cellColorAlphaAlive = 1;
    self.gameOfLife.cellColorAlphaDead = 1;
    self.gameOfLife.backgroundRed   = 1;
    self.gameOfLife.backgroundGreen = 1;
    self.gameOfLife.backgroundBlue  = 1;
    self.gameOfLife.backgroundAlpha = 1;
    
    self.gameOfLife.cellColorRedAlive   = .85;
    self.gameOfLife.cellColorGreenAlive = .3;
    self.gameOfLife.cellColorBlueAlive  = .1;
    self.gameOfLife.cellColorAlphaAlive = .2;
    
    self.gameOfLife.cellColorRedDead    = .9;
    self.gameOfLife.cellColorGreenDead  = .9;
    self.gameOfLife.cellColorBlueDead   = .9;

    [self.gameOfLifeView addSubview:self.gameOfLife];
    
#if DEBUG
    {
        [self addBtnWithFtn:@selector(debugUnlockAll) andTitle:@"Unlock all lvls" frame:CGRectMake(5, 5, 130, 30)];
        [self addBtnWithFtn:@selector(debugResetLVL) andTitle:@"Reset lvls" frame:CGRectMake(5, 40, 130, 30)];
        [self addBtnWithFtn:@selector(debugGiveUnlockMoney) andTitle:@"Add 100 stars" frame:CGRectMake(5, 75, 130, 30)];
    }
#endif
    self.screen = [self getScreenFrameForCurrentOrientation].size;
    if (self.screen.width < 568) {
        
    }
    
}

-(void)addBtnWithFtn:(SEL) sel andTitle:(NSString*) title frame:(CGRect) frame{
    UIButton *btn1 = [[UIButton alloc] initWithFrame:frame];
    btn1.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:.5];
    [btn1 setTitle: title forState: UIControlStateNormal];
    [btn1 addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    btn1.layer.cornerRadius = 3;
    [self.view addSubview:btn1];
}


-(void)debugGiveUnlockMoney {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:[defaults integerForKey:UNLOCK_CURRENCY] + 100 forKey:UNLOCK_CURRENCY];
    [defaults synchronize];
}


-(void) debugUnlockAll {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:39 forKey:UNLOCKEDLEVELS];
    [defaults synchronize];
}

-(void) debugResetLVL {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:1 forKey:UNLOCKEDLEVELS];
    [defaults synchronize];
}

-(void) loop {
    [self.gameOfLife redrawView];
}

-(void) viewWillDisappear:(BOOL)animated {
    [self setLoop:NO];
}

- (void)viewDidAppear:(BOOL)animated {
    [self setLoop:YES];
}

- (void) initializeSounds {
    //Initializing OpenAl Soundframework
    [OpenALHelper initOpenAL];
    [OpenALHelper loadSoundNamed:@"menuBackground" withFileName:@"menuBackground" andExtension:@"caf"];
    [OpenALHelper loadSoundNamed:@"paddleHit" withFileName:@"paddleHit" andExtension:@"caf"];
    [OpenALHelper loadSoundNamed:@"menuSelect" withFileName:@"menuSelect" andExtension:@"caf"];
    [OpenALHelper loadSoundNamed:@"ballCannonSound" withFileName:@"ballCannonSound" andExtension:@"caf"];
    [OpenALHelper playMusicNamed:@"menuBackground"];

}

- (void) tapGesture:(UITapGestureRecognizer *) tap {
    [self.gameOfLife redrawView];
}


- (void) initializeUserDefaults {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if (![defaults boolForKey:USER_DEFAULTS_INITIALIZED]) {
        [defaults setBool:YES forKey:OPTIONS_SOUND];
        [defaults setBool:NO forKey:OPTIONS_MUSIC];
        [defaults setBool:YES forKey:OPTIONS_BALLPARTICE];
        [defaults setBool:YES forKey:USER_DEFAULTS_INITIALIZED];
    }
}

- (CGRect)getScreenFrameForCurrentOrientation {
    return [self getScreenFrameForOrientation:[UIApplication sharedApplication].statusBarOrientation];
}

- (CGRect)getScreenFrameForOrientation:(UIInterfaceOrientation)orientation {
    UIScreen *screen = [UIScreen mainScreen];
    CGRect fullScreenRect = screen.bounds;
    if(orientation == UIInterfaceOrientationLandscapeRight || orientation == UIInterfaceOrientationLandscapeLeft){
        CGRect temp = CGRectZero;
        temp.size.width = fullScreenRect.size.height;
        temp.size.height = fullScreenRect.size.width;
        fullScreenRect = temp;
    }
    return fullScreenRect;
}


- (IBAction)back:(UIButton *)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}


-(void) setLoop:(bool) activate {
    if(activate == YES){
        self.loopTimer = [NSTimer scheduledTimerWithTimeInterval:.1 target:self selector:@selector(loop) userInfo:nil repeats:YES];
    } else {
        [self.loopTimer invalidate];
    }
}

-(BOOL)prefersStatusBarHidden {return YES;}
@end
