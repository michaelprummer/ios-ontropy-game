// Copyright (c) 2013 Michael Prummer. MIT License.
#import "Ball.h"

@interface ParticleEmitter : NSObject
- (CAEmitterLayer *)createPortalEmitter:(CGRect)rect andColor:(UIColor*) c; // Not used anymore
- (CAEmitterLayer *)createGravityEmitter:(CGRect)rect;
- (CAEmitterLayer *)firePortalEffectOn:(CGRect)rect withDirection:(double) direction andPortalID:(int) portalID withColor:(UIColor*) colorEffect;
- (CAEmitterLayer *)fireBallCannonEffectOn:(CGRect)rect withDirection:(double) direction;
- (CAEmitterLayer *)ballSparkleWith:(CGRect) rect andVelX:(float) velX andVelY:(float) velY;
- (CAEmitterLayer *)starSparkleWith:(CGRect) rect andVelX:(float) velX andVelY:(float) velY;
- (CAEmitterLayer *)explodeObstacleEffectOn:(CGRect)rect withColor:(UIColor*)c;
- (CAEmitterLayer *)obstacleCollision:(Ball*)b withColor:(UIColor *)color;
@end
