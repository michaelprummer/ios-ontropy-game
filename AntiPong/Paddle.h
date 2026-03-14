//
//  Paddle.h
//  Ontropy
//
//  Copyright (c) 2013 Michael Prummer. MIT License.
//

#import "PhysicalObject.h"

@interface Paddle : PhysicalObject

@property float sizeScale;
@property UIColor* colorNormal;
@property UIColor* colorHover;

- (void) scalePaddle:(float)scale;

@end
