// Copyright (c) 2013 Michael Prummer. MIT License.
#import "LevelPathView.h"


@implementation LevelPathView

- (id) initWithFrame:(CGRect) frame andPoints:(NSMutableArray*) points andColor:(UIColor*) color lineWidth:(float) lineWidth {
    self = [super initWithFrame:frame];
    if (self) {
        self.points = points;
        self.lineColor = color;
        self.lineWidth = lineWidth;
        self.backgroundColor = [UIColor clearColor];
        
        // Load User data
        self.unlockedLevels = [[NSUserDefaults standardUserDefaults] integerForKey:UNLOCKEDLEVELS];
        self.levelStars = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] objectForKey:LEVELSTARS]];
        
        if(self.levelStars.count == 0){
            // App starts first time
            for (int k = 0; k < kNumberOfLevels; k++) {
                [self.levelStars addObject:@0];
            }
        }
        
    }
    return self;
}

// Override
- (void)drawRect:(CGRect)rect {
    if (self.levelStars.count > 0) {
        self.unlockedLevels = [[NSUserDefaults standardUserDefaults] integerForKey:UNLOCKEDLEVELS];
        self.levelStars = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] objectForKey:LEVELSTARS]];
    }
    [super drawRect:rect];
    CGContextRef c = UIGraphicsGetCurrentContext();
    CGContextSetStrokeColorWithColor(c, self.lineColor.CGColor);

    UIColor *color = [UIColor orangeColor];
    int innerCirleRadius;
    int outerCirleRadius;
    
    for (int i=0;i<self.points.count-1;i++) {
        CGContextSetLineWidth(c, self.lineWidth);
        CGContextMoveToPoint(c, [self.points[i] CGPointValue].x, [self.points[i] CGPointValue].y);
        CGContextAddLineToPoint(c, [self.points[i+1] CGPointValue].x, [self.points[i+1] CGPointValue].y);
        CGContextStrokePath(c);
    }
    
    for (int i=0;i<self.points.count;i++) {
        CGPoint point = [self.points[i] CGPointValue];
 
        if (i < self.unlockedLevels) {
            innerCirleRadius = 60;
            
            if (i<9) {
                color = [UIColor orangeColor];
            } else if (i<19){
                color = [UIColor purpleColor];
            } else if (i<29){
                color = [UIColor blueColor];
            } else if (i<39){
                color = [UIColor greenColor];
            } else if (i<49){
                color = [UIColor redColor];
            }
            
            // Stars
            int stars = 0;
            if (self.levelStars.count > i + 1) {
                stars = [[self.levelStars objectAtIndex:i+1] integerValue];
            } else {
                break;
            }

            for (int k=2; k >= 0; k--) {
                    if (k < stars) {
                        CGContextSetFillColorWithColor(c, [[color colorWithAlphaComponent:.5] CGColor]);
                    } else {
                        CGContextSetFillColorWithColor(c, [[[UIColor lightGrayColor] colorWithAlphaComponent:.5] CGColor]);
                    }
                    
                    switch (k) {
                        case 0: outerCirleRadius = 70; break;
                        case 1: outerCirleRadius = 80; break;
                        case 2: outerCirleRadius = 90; break;
                    }
                    CGContextFillEllipseInRect(c, CGRectMake(point.x- outerCirleRadius/2, point.y - outerCirleRadius/2, outerCirleRadius, outerCirleRadius));
            }
            
            
            
        } else {
            innerCirleRadius = 30;
            outerCirleRadius = 30;
            color = [UIColor lightGrayColor];
        }
        
        CGContextSetFillColorWithColor(c, [[color colorWithAlphaComponent:1] CGColor]);
        CGContextFillEllipseInRect(c, CGRectMake(point.x-innerCirleRadius/2, point.y-innerCirleRadius/2, innerCirleRadius, innerCirleRadius));
    }
}

-(void)drawTriangle:(int)i num:(int)k point:(CGPoint)point size:(int)size color:(UIColor*) subCircleColor{
    CGContextRef c = UIGraphicsGetCurrentContext();
    float paddX = 2.25;
    int paddY = 15;
    float centerPadd = -(size*3)/2 + paddX*2.5;
    

    if ([self.levelStars[i+1] integerValue] > k) {
        CGContextSetFillColorWithColor(c, [[UIColor yellowColor] colorWithAlphaComponent:.99].CGColor);
    } else {
        CGContextSetFillColorWithColor(c, [UIColor grayColor].CGColor);
    }
  
    CGContextFillEllipseInRect(c, CGRectMake(centerPadd + point.x - size/2 + (size/2*paddX * k), point.y+paddY, size, size));
}

-(void) redraw {
    [self performSelectorOnMainThread:@selector(setNeedsDisplay) withObject:nil waitUntilDone:NO];
}

@end
