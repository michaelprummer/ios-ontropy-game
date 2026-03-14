// Copyright (c) 2013 Michael Prummer. MIT License.
#import <UIKit/UIKit.h>
#import "Constants.h"
#import "Model.h"

@interface LevelPathView : UIView
@property NSMutableArray *points;
@property UIColor *lineColor;
@property float lineWidth;
@property int unlockedLevels;
@property NSMutableArray *levelStars;
- (id) initWithFrame:(CGRect) frame andPoints:(NSMutableArray*) points andColor:(UIColor*) color lineWidth:(float) lineWidth;
-(void)redraw;
@end
