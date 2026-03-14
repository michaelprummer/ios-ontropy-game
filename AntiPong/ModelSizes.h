// Copyright (c) 2013 Michael Prummer. MIT License.
@interface ModelSizes : NSObject

@property CGPoint defaultScreenSize;
@property CGRect screenSize;
@property float scale;

@property int fieldWidth;
@property int fieldHeight;
@property int leftOutline;
@property int rightOutline;
@property int initPaddleHeight;
@property int paddleWidth;

@property CGSize portalDefaultSize;
@property CGSize blackholeDefaultSize;
@property CGSize gravityFieldDefaultSize;
@property CGSize canonDefaultSize;
@property CGSize collectableDefaultSize;
@property CGSize collectableStar;
@end
