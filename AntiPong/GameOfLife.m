// Copyright (c) 2013 Michael Prummer. MIT License.
#import "GameOfLife.h"

@implementation GameOfLife

- (id)initWithCellSize:(CGSize) cellSize andScreenSize:(CGSize) screenSize startSeed:(int) startSeed{
    self = [super initWithFrame:CGRectMake(0, 0, screenSize.width, screenSize.height)];

    if (self) {
        self.screenSize = screenSize;
        self.cellSize = cellSize;
        
        self.backgroundRed = 1;
        self.backgroundGreen = 1;
        self.backgroundBlue = 1;
        self.backgroundAlpha = 1;
        
        self.cells = [[NSMutableArray alloc] init];
        
        int cellCols = self.screenSize.width / self.cellSize.width;
        int cellRows = self.screenSize.height / self.cellSize.height;
        
        for (int y=0; y<cellCols; y++) {
            NSMutableArray *currentRow = [[NSMutableArray alloc] init];
            [self.cells addObject: currentRow];
            
            for (int x=0; x<cellRows; x++) {
                // Load specific game of life setting here
                bool isAlive = (arc4random()%startSeed==0)?(YES):(NO);
                [currentRow addObject: [NSNumber numberWithBool: isAlive]];
            }
        }
    }
    return self;
}

// Override
- (void)drawRect:(CGRect)rect {
    //[super drawRect:rect];
    
    int cellCols = self.cells.count;
    int cellRows = [[self.cells objectAtIndex:0] count];
    int col = cellCols - 1;
    int row = cellRows - 1;
    
   

    CGContextRef c = UIGraphicsGetCurrentContext();
    CGContextSetRGBFillColor(c, self.backgroundRed, self.backgroundGreen, self.backgroundBlue, self.backgroundAlpha);
    CGContextFillRect(c, rect);

    for (int y = 0; y < cellCols; y++) {
        NSMutableArray *cellsY0 = [self.cells objectAtIndex:y];
        NSMutableArray *cellsYPlus;
        
        if(y < col){
            cellsYPlus = [self.cells objectAtIndex:y+1];
        }
        
        NSMutableArray *cellsYMinus;
        if(y > 0){
            cellsYMinus = [self.cells objectAtIndex:y-1];
        }
        
        for (int x = 0; x < cellRows; x++) {
            bool currentCell = [[cellsY0 objectAtIndex:x] boolValue];
            int neighbours=0;
            
            if (x < row) {
                if([[cellsY0 objectAtIndex:x+1] boolValue]) // R
                    neighbours++;
                if(y < col && [[cellsYPlus objectAtIndex:x+1] boolValue]) // O R
                    neighbours++;
                if(y > 0 && [[cellsYMinus objectAtIndex:x+1] boolValue]) // U R
                    neighbours++;
            }

            
            if ( x > 0) {
                if([[cellsY0 objectAtIndex:x-1] boolValue]) // L
                    neighbours++;
                if(y < col && [[cellsYPlus objectAtIndex:x-1] boolValue]) // L O
                    neighbours++;
                if(y > 0 && [[cellsYMinus objectAtIndex:x-1] boolValue]) // L U
                    neighbours++;
            }
            

            if(y < col && [[cellsYPlus objectAtIndex:x] boolValue]) // O
                neighbours++;
            if(y > 0 && [[cellsYMinus objectAtIndex:x] boolValue]) // U
                neighbours++;
            
            if (currentCell == YES) {
                if (neighbours < 2 || neighbours > 3) {
                    currentCell = NO;
                }
                
            } else {
                if (neighbours == 3) {
                    currentCell = YES;
                }
            }
            
            [[self.cells objectAtIndex:y] setObject:[NSNumber numberWithBool:currentCell] atIndex:x];
            (currentCell) ? (CGContextSetRGBFillColor(c, self.cellColorRedAlive, self.cellColorGreenAlive, self.cellColorBlueAlive, self.cellColorAlphaAlive)) : (CGContextSetRGBFillColor(c, self.cellColorRedDead , self.cellColorGreenDead, self.cellColorBlueDead, self.cellColorAlphaDead));

            //            CGContextFillRect(c, CGRectMake(self.cellSize.width*y + 1, self.cellSize.height*x + 1, self.cellSize.width -1, self.cellSize.height -1));
            CGContextFillRect(c, CGRectMake(self.cellSize.width*y + .3, self.cellSize.height*x + .3, self.cellSize.width -.3, self.cellSize.height -.3));
//            CGContextFillRect(c, CGRectMake(self.cellSize.width*y, self.cellSize.height*x, self.cellSize.width, self.cellSize.height));
        }
    }
}

- (void) redrawView {
    [self performSelectorOnMainThread:@selector(setNeedsDisplay) withObject:nil waitUntilDone:YES];
}

@end














