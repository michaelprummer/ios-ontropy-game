// Copyright (c) 2013 Michael Prummer. MIT License.
//  TutorialViewController.m
#import "TutorialViewController.h"

@implementation TutorialViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    
    NSString* imageName = [[NSString alloc] initWithFormat: @"tutorial-level-%d.jpg", self.level];
    self.tutImageView.image = [UIImage imageNamed:imageName];
    self.info.text = self.labelInfo;
    
}

- (IBAction)back:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void) setTutorialImage:(NSNumber*)level andLabel:(NSString *) info {
    self.level = [level integerValue];
    self.labelInfo = info;
}


- (void)didReceiveMemoryWarning {[super didReceiveMemoryWarning];}
- (BOOL)prefersStatusBarHidden {return YES;}
@end
