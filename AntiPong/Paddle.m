// Copyright (c) 2013 Michael Prummer. MIT License.
//  Paddle.m
#import "Paddle.h"
@implementation Paddle
- (void)scalePaddle:(float)scale {
    self.frame = CGRectMake(self.frame.origin.x, self.frame.origin.y-(self.frame.size.height-(self.frame.size.height*scale)), self.frame.size.width, self.frame.size.height*scale);
}
@end
