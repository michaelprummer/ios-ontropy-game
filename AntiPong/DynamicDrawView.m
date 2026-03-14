// Copyright (c) 2013 Michael Prummer. MIT License.
#import "DynamicDrawView.h"
@implementation DynamicDrawView
@synthesize m;

// @Override
- (void)drawRect:(CGRect)rect {
    //[super drawRect:rect];
    CGContextRef c = UIGraphicsGetCurrentContext();
    
   
    for (int i=0;i<m.balls.count; i++) {
        Ball *b = [m.balls objectAtIndex:i];
        
        // Gravity fields
        if (b.affectedByGravityField != -1) {
            GravityField *g = [m.gravityFields objectAtIndex:b.affectedByGravityField];
            
            CGContextSetLineWidth(c, .8);
            CGContextMoveToPoint(c, b.center.x, b.center.y);
            CGContextAddLineToPoint(c, g.center.x, g.center.y);
            CGContextStrokePath(c);
            
            // Distance
            float w = sqrt((b.center.x-g.center.x)*(b.center.x-g.center.x) + (b.center.y-g.center.y)*(b.center.y-g.center.y));
            
            [[NSString stringWithFormat:@"%.f", w] drawAtPoint:CGPointMake(b.center.x, b.center.y+12) withAttributes:@{
                    NSFontAttributeName:[UIFont fontWithName:FONT_HEITI_SC size:12]
            }];

            [self drawBallVelocityVecs:c withBall:b];
        }
        
        // Ball lines
        CGContextSetStrokeColorWithColor(c, [[m.colors objectAtIndex:b.emitterColorType] CGColor]);
        //CGContextSetRGBFillColor(c, .2, .1, 1.0,.9);
        
        if (b.linePoints.count > 1) {
    
            int ballPoints = b.linePoints.count - 1;
            
            for (int k = 0; k < ballPoints; k++) {
                CGPoint point = [[b.linePoints objectAtIndex:k] CGPointValue];
                CGPoint pointNext = [[b.linePoints objectAtIndex:k+1] CGPointValue];

                float lineWidth = 1 - ((float)k/(ballPoints+1));
                
                CGContextSetLineWidth(c, lineWidth); // fadeOut line
                
                // Start line at ball center
                if (k==0) {
                    CGContextMoveToPoint(c, b.center.x, b.center.y);
                    CGContextAddLineToPoint(c, point.x, point.y);
                }
                
                // Ball Lines
                CGContextMoveToPoint(c, point.x, point.y);
                CGContextAddLineToPoint(c, pointNext.x, pointNext.y);
                CGContextStrokePath(c);
                
            }
        }

        
        

        // Black holes
        if (b.affectedByBlackhole != -1 && m.blackholes.count > 0) {
            Blackhole *g = [m.blackholes objectAtIndex:b.affectedByBlackhole];
            
            CGContextSetLineWidth(c, .8);
            CGContextMoveToPoint(c, b.center.x, b.center.y);
            CGContextAddLineToPoint(c, g.center.x, g.center.y);
            CGContextStrokePath(c);
            
            // Distance
            float w = sqrtf((b.center.x-g.center.x)*(b.center.x-g.center.x) + (b.center.y-g.center.y)*(b.center.y-g.center.y));
            
            [[NSString stringWithFormat:@"%.f", w] drawAtPoint:CGPointMake(b.center.x, b.center.y+12) withAttributes:@{
                    NSFontAttributeName:[UIFont fontWithName:FONT_HEITI_SC size:12]
            }];
            
            [self drawBallVelocityVecs:c withBall:b];
        }
        
        if (b.isLerpHitted && b.isCurving) {
            [self drawBallVelocityVecs:c withBall:b];
        }
        
    }
}

-(void) drawBallVelocityVecs:(CGContextRef)c withBall:(Ball*)b {
    float arrowWidth = 3;
    float arrowLength = 3;
    int velMul = 20;
    float lineWidth = 1.0;
    
    CGContextSetStrokeColorWithColor(c, [[UIColor colorWithRed:0.2 green:0.2 blue:0.2 alpha:.85] CGColor]);
    
    CGContextSetLineWidth(c, lineWidth);
    CGContextMoveToPoint(c, b.center.x,b.center.y);
    CGContextAddLineToPoint(c, b.center.x, b.center.y + b.velY*velMul);
    CGContextStrokePath(c);
    
    CGContextMoveToPoint(c, b.center.x,b.center.y);
    CGContextAddLineToPoint(c, b.center.x + b.velX*velMul, b.center.y);
    CGContextStrokePath(c);
    
    int arrowDirectionX = (b.velX>0) ? (arrowLength) : (-arrowLength);
    CGContextMoveToPoint(c, b.center.x + b.velX*velMul - arrowDirectionX, b.center.y + arrowWidth);
    CGContextAddLineToPoint(c, b.center.x + b.velX*velMul, b.center.y);
    CGContextAddLineToPoint(c, b.center.x + b.velX*velMul - arrowDirectionX, b.center.y - arrowWidth);
    CGContextStrokePath(c);
    
    int arrowDirectionY = (b.velY>0)?(arrowLength):(-arrowLength);
    CGContextMoveToPoint(c, b.center.x + arrowWidth, b.center.y + b.velY*velMul-arrowDirectionY);
    CGContextAddLineToPoint(c, b.center.x,  b.center.y + b.velY*velMul);
    CGContextAddLineToPoint(c, b.center.x - arrowWidth, b.center.y + b.velY*velMul - arrowDirectionY);
    CGContextStrokePath(c);
    
    
}

// Force redraw
-(void) redraw {
    [self performSelectorOnMainThread:@selector(setNeedsDisplay) withObject:nil waitUntilDone:NO];
}
@end
