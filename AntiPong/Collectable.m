// Copyright (c) 2013 Michael Prummer. MIT License.
#import "Collectable.h"
#import "Model.h"
@implementation Collectable


// @override
- (id)initCollectableWithRect:(CGRect)frame {
    self = [super initWithRect:frame];
    self.active = YES;
    self.reActivate = YES;
    [super setSeed:[Model randomNumFrom:.1 To:.4]];
    return self;
}
@end
