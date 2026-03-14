// Copyright (c) 2013 Michael Prummer. MIT License.
#import <UIKit/UIKit.h>
@interface GameOfLife : UIView

@property NSMutableArray *cells;
@property CGSize cellSize;
@property CGSize screenSize;

@property float cellColorRedAlive;
@property float cellColorGreenAlive;
@property float cellColorBlueAlive;
@property float cellColorAlphaAlive;

@property float cellColorRedDead;
@property float cellColorGreenDead;
@property float cellColorBlueDead;
@property float cellColorAlphaDead;

@property float backgroundRed;
@property float backgroundGreen;
@property float backgroundBlue;
@property float backgroundAlpha;


- (id)initWithCellSize:(CGSize) cellSize andScreenSize:(CGSize) screenSize startSeed:(int) startSeed;
- (void) redrawView;
@end
