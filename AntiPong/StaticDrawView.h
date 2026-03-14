// Copyright (c) 2013 Michael Prummer. MIT License.
#import <UIKit/UIKit.h>
#import "Model.h"
@interface StaticDrawView : UIView

@property NSMutableArray *circles;
@property Model *m;

-(void)drawCircle:(Portal*) point;
-(void) redraw;

@property NSArray *arrowStraight;
@property NSArray *arrowLeftUP;
@property NSArray *arrowRightDown;
@property NSArray *arrowRightUp;
@property NSArray *arrowLeftDown;


@end
