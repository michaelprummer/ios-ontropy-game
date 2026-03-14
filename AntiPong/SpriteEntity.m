// Copyright (c) 2013 Michael Prummer. MIT License.
//  APUIImageView.m
#import "SpriteEntity.h"
@implementation SpriteEntity

// FadeOut and remove
- (void) fadeOut:(float) fadeOutTime andRemove:(BOOL) isRemove {
    [UIView animateWithDuration:fadeOutTime animations:^{
        self.alpha = 0;
    } completion:^ (BOOL complete) {
        if(isRemove){
            [self removeFromSuperview];
        }
    }];
}

// Switch sprites
- (void) animate {
    self.currentSprite = (self.currentSprite +1)%self.sprites.count;
    self.image = self.sprites[self.currentSprite];
}

// Rotate entity
-(void)rotate:(int)speed {
    self.rotationState = (self.rotationState + speed)%360;

    if(!self.isRotateSubViewOnly) {
        self.transform = CGAffineTransformMakeRotation(self.rotationState * M_PI/180);
    } else {
        self.subView.transform = CGAffineTransformMakeRotation(self.rotationState * M_PI/180);
    }
}

-(void) setSubViewImage:(UIImageView*) uiv {
    self.subView = uiv;
    [self addSubview:self.subView];
}

@end
