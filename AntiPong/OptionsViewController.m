// Copyright (c) 2013 Michael Prummer. MIT License.
//  OptionsViewController.m
#import "OptionsViewController.h"
#import "OpenALHelper.h"

@implementation OptionsViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadSettings];
}

- (void)viewDidAppear:(BOOL)animated {
    [self loadSettings];
    self.optionsParticle.hidden = YES;
}

- (void)loadSettings{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    self.optionsMusic.on = [defaults boolForKey:OPTIONS_MUSIC];
    self.optionsSound.on = [defaults boolForKey:OPTIONS_SOUND];
    self.optionsParticle.on = [defaults boolForKey:OPTIONS_BALLPARTICE];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}


- (IBAction)back:(UIButton *)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)toggleSwitch:(UISwitch *)sender {
    [self saveOptions];
}

- (IBAction)visitDevspike:(id)sender {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"https://github.com/michaelprummer/ios-ontropy-game"]];
}

- (void)saveOptions{
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  
    BOOL oldSetting = [defaults boolForKey:OPTIONS_MUSIC];
    
    [defaults setBool:self.optionsSound.on forKey:OPTIONS_SOUND];
    [defaults setBool:self.optionsMusic.on forKey:OPTIONS_MUSIC];
    [defaults setBool:self.optionsParticle.on forKey:OPTIONS_BALLPARTICE];
    [defaults synchronize];
    
    //switch music off, if it was on
    if (oldSetting && !self.optionsMusic.on){
        [OpenALHelper stopSoundNamed:@"menuBackground"];
    }
    //start music, if it was off
    if (!oldSetting && self.optionsMusic.on){
        [OpenALHelper playMusicNamed:@"menuBackground"];
    }
}
- (BOOL)prefersStatusBarHidden {return YES;}
@end
