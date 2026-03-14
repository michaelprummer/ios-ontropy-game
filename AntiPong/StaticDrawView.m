// Copyright (c) 2013 Michael Prummer. MIT License.
#import "StaticDrawView.h"

@implementation StaticDrawView

-(void)drawCircle:(Portal*) point {
    [self.circles addObject:point];
    [self performSelector:@selector(removeCircleCircle:) withObject: [self.circles lastObject] afterDelay:2];
    [self redraw];
}

-(void) removeCircleCircle:(Portal*) val {
    [self.circles removeObject:val];
    [self redraw];
}

static inline float radians(double degrees){return degrees*M_PI/180;}

- (void)drawRect:(CGRect)rect {
    CGContextRef c = UIGraphicsGetCurrentContext();

    // Portal Active effect
    for (int i=0; i < self.circles.count; i++) {
        Portal *portal = [self.circles objectAtIndex:i];
        UIColor *color = self.m.colors[portal.colorType];
        
        if (self.m.isPaintedPortals) {
            color = [self.m.colors objectAtIndex:self.m.currentPortalPainterColor];
        }
        
        CGContextSetRGBFillColor(c, 0,0,0,.08);
        CGRect circlePoint = (CGRectMake(portal.frame.origin.x + portal.frame.size.width/2-40, portal.frame.origin.y + portal.frame.size.height/2-40, 80, 80));
        CGContextFillEllipseInRect(c, circlePoint);
        
        // Portal
        CGContextSetFillColorWithColor(c, [color CGColor]);
        CGContextFillEllipseInRect(c, CGRectMake(portal.frame.origin.x-2, portal.frame.origin.y-2, portal.frame.size.width+4, portal.frame.size.height+4));
        
    }
    
    for (int i=0; i < (int)self.m.portals.count; i+=2) {
        if (i+1 >= (int)self.m.portals.count) break;
        Portal *portal = self.m.portals[i];
        Portal *portal2 = self.m.portals[i+1];

        [self drawInPutMarker:portal.center inSide:portal.inputSide withColor:[UIColor colorWithRed:0 green:0 blue:0 alpha:.2]];
        [self drawInPutMarker:portal2.center inSide:portal2.inputSide withColor:[UIColor colorWithRed:0 green:0 blue:0 alpha:.2]];
        
        // Connection line
        CGContextSetStrokeColorWithColor(c, [UIColor colorWithRed:0 green:0 blue:0 alpha:.1].CGColor);
        CGContextSetLineWidth(c, .8f);
        CGContextMoveToPoint(c, portal.center.x, portal.center.y);
        CGContextAddLineToPoint(c, portal2.center.x, portal2.center.y);
        CGContextStrokePath(c);
        
        // Circle
        UIColor *color1 = (portal.isActive) ? ([self.m.colors[portal.colorType] colorWithAlphaComponent:.7]) : ([UIColor lightGrayColor]);
        if (self.m.isPaintedPortals) {
            color1 = [[self.m.colors objectAtIndex:self.m.currentPortalPainterColor] colorWithAlphaComponent:.7];
        }
        
        CGContextSetFillColorWithColor(c, [color1 CGColor]);
        CGContextFillEllipseInRect(c, portal.frame);
        
        UIColor *color2 = (portal.isActive) ? ([self.m.colors[portal2.colorType] colorWithAlphaComponent:.7f]) : ([UIColor lightGrayColor]);
        if (self.m.isPaintedPortals) {
            color2 = [[self.m.colors objectAtIndex:self.m.currentPortalPainterColor] colorWithAlphaComponent:.7];
        }
        CGContextSetFillColorWithColor(c, [color2 CGColor]);
        CGContextFillEllipseInRect(c, portal2.frame);
        
        // Stroke
        CGContextSetLineWidth(c, 4);
        CGContextSetStrokeColorWithColor(c, [color1 colorWithAlphaComponent:.3f].CGColor);
        CGContextStrokeEllipseInRect(c, CGRectMake(portal.frame.origin.x-2, portal.frame.origin.y-2, portal.frame.size.width+4, portal.frame.size.height+4));
        CGContextSetStrokeColorWithColor(c, [color2 colorWithAlphaComponent:.3f].CGColor);
        CGContextStrokeEllipseInRect(c, CGRectMake(portal2.frame.origin.x-2, portal2.frame.origin.y-2, portal2.frame.size.width+4, portal2.frame.size.height+4));

        [self drawPortalArrow:portal2];
        [self drawPortalArrow:portal];
        
    }

    for (int i=0; i < self.m.cannons.count;i++) {
        Cannon* cannon = [self.m.cannons objectAtIndex:i];
        if (cannon.isActive == NO) {
            float r = atan2(cannon.shootDirection.y, cannon.shootDirection.x);
            if (r < 0) {
                r = M_PI - r;
            }
            int d = r / (M_PI/6);
            CGContextSetFillColorWithColor(c, [[UIColor colorWithRed:0 green:0 blue:.3 alpha:.3] CGColor]);
            switch (d) {
                case 0:
                case 12:
                    [self drawArrow:self.arrowStraight origin:cannon.center flip:NO];
                    break;
                    
                case 1:
                   [self drawArrow:self.arrowRightDown origin:cannon.center flip:NO];
                    break;
                    
                case 2:
                case 5:
                    [self drawArrow:self.arrowLeftDown origin:cannon.center flip:NO];
                    
                case 3:
                case 6:
                    [self drawArrow:self.arrowStraight origin:cannon.center flip:YES];
                    break;
                    
                case 4:
                     [self drawArrow:self.arrowLeftUP origin:cannon.center flip:NO];
                    break;
                    
                case 7:
                    [self drawArrow:self.arrowRightUp origin:cannon.center flip:NO];
                    break;
                    
                    default:
                    break;
                    
            }
            
        }
    }
    
}

-(void) drawPortalArrow:(Portal*)portal {
    if(portal.outputSide == portalOutBoth) {
        if (portal.outputAxis == portalAxisStraight) {
            [self drawArrow:self.arrowStraight origin:portal.center flip: YES];
            [self drawArrow:self.arrowStraight origin:portal.center flip: NO];
        
        } else if (portal.outputAxis == portalAxisRandom) {
            //[self drawHalfCircle:portal.center outSide: portal.outputSide radian:M_PI withPadd:.65f];
            [self drawHalfCircle:portal.center outSide:portalOutRight radian:M_PI_2 withPadd:.65f];
            [self drawHalfCircle:portal.center outSide:portalOutLeft radian:M_PI_2 withPadd:.65f];
        
        } else if (portal.outputAxis == portalAxisUp){
            [self drawArrow:self.arrowRightUp origin:portal.center flip: NO];
            [self drawArrow:self.arrowLeftUP origin:portal.center flip: NO];

        } else if(portal.outputAxis == portalAxisDown) {
            [self drawArrow:self.arrowRightDown origin:portal.center flip: NO];
            [self drawArrow:self.arrowLeftDown origin:portal.center flip: NO];
        
        }
        
    } else {
        if (portal.outputAxis == portalAxisStraight) {
            [self drawArrow:self.arrowStraight origin:portal.center flip: portal.outputSide == portalOutLeft];
            
        } else if (portal.outputAxis == portalAxisDown){
            if (portal.outputSide == portalOutLeft) {
                [self drawArrow:self.arrowLeftDown origin:portal.center flip: NO];
            } else {
                [self drawArrow:self.arrowRightDown origin:portal.center flip: NO];
            }
            
        } else if (portal.outputAxis == portalAxisUp) {
            if (portal.outputSide == portalOutLeft) {
                [self drawArrow:self.arrowLeftUP origin:portal.center flip: NO];
            } else {
                [self drawArrow:self.arrowRightUp origin:portal.center flip: NO];
            }
            
        } else if (portal.outputAxis == portalAxisRandom) {
            [self drawHalfCircle:portal.center outSide:portal.outputSide radian:M_PI_2 withPadd:.65f];
        }
        
    }
}

-(void) drawHalfCircle:(CGPoint) center outSide:(int) outSide radian:(double) radian withPadd:(float) padd{
    CGContextRef c = UIGraphicsGetCurrentContext();
    CGContextSetLineWidth(c, 3);
    CGContextSetStrokeColorWithColor(c, [UIColor colorWithRed:0 green:0 blue:0 alpha:.1].CGColor);
    float radius = 15;
    
    if (outSide == portalOutLeft) {
        center.x-= 8;
        CGContextAddArc(c, center.x, center.y, radius, radian+padd, -radian-padd, 0);
    } else if (outSide == portalOutRight) {
        center.x+= 8;
        CGContextAddArc(c, center.x, center.y, radius, -radian+padd, radian-padd, 0);
        
    } else if (outSide == portalOutBoth) {
        CGContextAddArc(c, center.x, center.y, radius, radian, -radian, 0);
    }

    CGContextStrokePath(c);
    
    if (outSide != portalOutBoth) {
        [self drawTriangle:center padd:radius+3 size:4.5 side:outSide];
    } else {
        [self drawTriangle:center padd:radius+3 size:4.5 side:portalOutLeft];
        [self drawTriangle:center padd:radius+3 size:4.5 side:portalOutRight];
    }

}

-(void) drawInPutMarker:(CGPoint) center inSide:(int) inSide withColor:(UIColor*) color {
    if (inSide == portalInRight || inSide == portalInLeft) {
        CGContextRef c = UIGraphicsGetCurrentContext();
        CGContextSetFillColorWithColor(c, color.CGColor);
        float radius = 7;
        
        if (inSide == portalInLeft) {
            center.x -= 7;
            CGContextMoveToPoint(c, center.x, center.y);
            CGContextAddArc(c, center.x, center.y, radius, -M_PI*.2 + M_PI, M_PI*.2 + M_PI, 0);

        } else if (portalInRight){
            center.x += 7;
            CGContextMoveToPoint(c, center.x, center.y);
            CGContextAddArc(c, center.x, center.y, radius, -M_PI*.2, M_PI*.2, 0);
        }
        CGContextFillPath(c);
    }
}

-(void) drawTriangle:(CGPoint) center padd:(float) padding size:(float)size side:(int) outSide {
    CGContextRef c = UIGraphicsGetCurrentContext();
    CGContextSetFillColorWithColor(c, [UIColor colorWithRed:0 green:0 blue:0 alpha:.1].CGColor);
    
    if (outSide == portalOutRight) {
        padding*=-1;
        size*=-1;
    }
    
    CGMutablePathRef p = CGPathCreateMutable();
    CGContextBeginPath(c);
    
    CGContextMoveToPoint(   c, center.x - padding       , center.y-size);
    CGContextAddLineToPoint(c, center.x - padding - size, center.y);
    CGContextAddLineToPoint(c, center.x - padding       , center.y+size);
    
    CGContextClosePath(c);
    CGContextAddPath(c, p);
    CGContextFillPath(c);
    CGPathRelease(p);

}

-(void) drawArrow:(NSArray*)points origin:(CGPoint) center flip:(bool) isFlip {
    CGContextRef c = UIGraphicsGetCurrentContext();
    CGContextSetFillColorWithColor(c, [[UIColor colorWithRed:0 green:0 blue:0 alpha:.1] CGColor]);
    CGMutablePathRef a_path = CGPathCreateMutable();
    CGContextBeginPath(c);
    
    int i = 0;
    for (NSValue *val in points) {
        CGPoint point = [val CGPointValue];
        
        if (isFlip == YES) {
            point.x = point.x*cosf(radians(180)) - point.y*sinf(radians(180));
            point.y = point.x*sinf(radians(180)) + point.y*cosf(radians(180));
        }
        
        point.x += center.x;
        point.y += center.y;
        
        if(i==0) {
            CGContextMoveToPoint(c, point.x, point.y);
        }
        
        CGContextAddLineToPoint(c, point.x, point.y);
        i++;
    }
    
    CGContextClosePath(c);
    CGContextAddPath(c, a_path);
    CGContextFillPath(c);
    CGPathRelease(a_path);
}

-(void) redraw {
    [self performSelectorOnMainThread:@selector(setNeedsDisplay) withObject:nil waitUntilDone:NO];
}
@end
