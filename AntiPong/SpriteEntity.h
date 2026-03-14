// Copyright (c) 2013 Michael Prummer. MIT License.
@interface SpriteEntity : UIImageView

// Sprite Images
@property NSMutableArray* sprites;

// rotation state
@property int rotationState;

// Displayed sprite image
@property int currentSprite;

// Change sprites
@property bool isAnimated;

// Rotate sprite
@property bool isRotateAnimition;

// Rotate only subView
@property bool isRotateSubViewOnly;

// Sub View
@property UIImageView *subView;

-(void)animate;
-(void)fadeOut:(float) fadeOutTime andRemove:(BOOL)isRemove;
-(void)rotate:(int)speed;
-(void)setSubViewImage:(UIImageView*)uiv;
@end
