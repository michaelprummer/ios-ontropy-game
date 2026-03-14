// Copyright (c) 2013 Michael Prummer. MIT License.
//  AIControllerViewController.m

#import "AIControllerViewController.h"

@interface AIControllerViewController ()
@end

@implementation AIControllerViewController
@synthesize m;

- (void)viewDidLoad {
    [super viewDidLoad];
}


- (id)initWithModel:(Model *) model {
    self = [super init];
    if (self) {
        self.m = model;
    }
    return self;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end
