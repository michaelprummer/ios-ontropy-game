// Copyright (c) 2013 Michael Prummer. MIT License.
#import "PhysicalObject.h"

@interface Spawnables : PhysicalObject

@property int moveCounter;
@property int rotationState;

@property bool isRotating;
@property bool isMoving;
@property bool isActive;

// Zusammenfassen:
@property BOOL moveState;
@property float randomNum;
@property float seed;
@property int toggleXmovement;
// ----------------------------

@property NSMutableArray* path;
@property int pathCurrentPos;
@property float pathSpeed;
@property CGPoint pathTempPoint;

-(void) moveAlongPath;
-(void) setPath:(NSMutableArray*) path withSpeed:(float) time;

-(id)initWithCenter:(CGPoint)center andSize:(CGSize)size;
-(CGAffineTransform)rotate:(int)speed;
@end
