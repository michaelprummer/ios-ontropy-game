// Copyright (c) 2013 Michael Prummer. MIT License.
#import "ModelSizes.h"
#import "Model.h"
@implementation ModelSizes

- (id)init {
    self = [super init];
    
    if (self) {
        // Default Sizes for 568 x 320 (568 x 300 without topbar)
        self.scale = 1.0;
        self.screenSize = [Model getScreenFrameForOrientation];
        float scale;
        self.fieldWidth = self.screenSize.size.width;
        self.fieldHeight = self.screenSize.size.height-20;

        if(self.fieldWidth == 568) {
            scale = 1;
        } else {
            scale = (float)self.fieldWidth / 568.0;
        }

        self.leftOutline = self.fieldWidth * 0.1 * scale;
        self.rightOutline = self.fieldWidth * 0.9 * scale;
        self.paddleWidth = 15 * scale;
        self.initPaddleHeight = 60 * scale;
        
        self.portalDefaultSize = CGSizeMake(16*scale, 16*scale);
        self.blackholeDefaultSize = CGSizeMake(128*scale, 128*scale);
        self.gravityFieldDefaultSize = CGSizeMake(128*scale, 128*scale);
        self.canonDefaultSize = CGSizeMake(32*scale, 32*scale);
        self.collectableDefaultSize = CGSizeMake(20*scale, 20*scale);
        self.collectableStar = CGSizeMake(18*scale, 18*scale);
    }
    
    return self;
}

@end
