// Copyright (c) 2013 Michael Prummer. MIT License.
//  PhysicalObject.m
#import "PhysicalObject.h"

@implementation PhysicalObject

- (id)initWithRect:(CGRect)frame {
    self = [super init];
    if (self) {
        self.frame = frame;
        self.initalSpawnPoint = frame.origin;
    }
    return self;
}

- (id)initWithCenter:(CGPoint)center andSize:(CGSize)size {
    self = [super init];
    if (self) {
        self.frame = CGRectMake(0, 0, size.width, size.height);
        self.center = center;
        self.initalSpawnPoint = self.frame.origin;
    }
    return self;
}

- (void)setFrame:(CGRect)frame {
    _frame = frame;
    CGPoint center = CGPointMake(frame.origin.x+(frame.size.width/2), frame.origin.y+(frame.size.height/2));
    _center  = center;
}

- (void)setCenter:(CGPoint)center {
    _center = center;
    CGRect frame = CGRectMake(center.x-(self.frame.size.width/2), center.y-(self.frame.size.height/2), self.frame.size.width, self.frame.size.height);
    _frame = frame;
}

@end
