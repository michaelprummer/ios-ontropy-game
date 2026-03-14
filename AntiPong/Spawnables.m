// Copyright (c) 2013 Michael Prummer. MIT License.
#import "Spawnables.h"
#import "Model.h"
@implementation Spawnables

- (id)initWithCenter:(CGPoint)center andSize:(CGSize)size {
    self = [super initWithCenter:center andSize:size];
    
    //self.initalSpawnPoint = center;
    self.seed =  [Model randomNumFrom:.1 To:.4];
    self.isActive = YES;
    
    return self;
}

-(CGAffineTransform)rotate:(int)speed {
    self.rotationState = (self.rotationState + speed)%360;
    return CGAffineTransformMakeRotation(self.rotationState * M_PI/180);
}

- (void) moveAlongPath {
        if(_pathCurrentPos < _path.count){
            CGPoint pathPoint = [(NSValue*)(_path[_pathCurrentPos]) CGPointValue];
            CGPoint obstacle = self.frame.origin;

            BOOL cx = NO;
            BOOL cy = NO;
            
            if(self.pathTempPoint.x < fabsf(pathPoint.x)) {
                if(pathPoint.x > 0)
                    obstacle.x += self.pathSpeed;
                else
                    obstacle.x -= self.pathSpeed;
                
                self.pathTempPoint = CGPointMake(self.pathTempPoint.x + self.pathSpeed, self.pathTempPoint.y);
            } else {
                cx = YES;
            }
            
            if(self.pathTempPoint.y < fabsf(pathPoint.y)) {
                if(pathPoint.y > 0)
                    obstacle.y += self.pathSpeed;
                else
                    obstacle.y -= self.pathSpeed;
                
                self.pathTempPoint = CGPointMake(self.pathTempPoint.x, self.pathTempPoint.y + self.pathSpeed);
            } else {
                cy = YES;
            }
            
            if(cx && cy) {
                self.pathCurrentPos++;
                self.pathTempPoint = CGPointMake(0, 0);
                cx=NO;
                cy=NO;
            }
            
            self.frame = CGRectMake(obstacle.x, obstacle.y, self.frame.size.width, self.frame.size.height);
            
        } else {
            // Reverse path
            self.path = (NSMutableArray*)[[self.path reverseObjectEnumerator] allObjects];
            for (int i=0; i < self.path.count; i++) {
                CGPoint p = [(NSValue*)self.path[i] CGPointValue];
                p.x = p.x*-1;
                p.y = p.y*-1;
                self.path[i] = [NSValue valueWithCGPoint:p];
            }
            self.pathCurrentPos = 0;
        }
}

-(void) setPath:(NSMutableArray*) path withSpeed:(float) time {
    self.path = path;
    self.pathSpeed = time;
    self.isMoving = YES;
}

@end
