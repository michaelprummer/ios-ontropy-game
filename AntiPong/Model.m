// Copyright (c) 2013 Michael Prummer. MIT License.
//  Model.m
#import "Model.h"

@implementation Model
static const CGPoint DUMMY_POINT = {0.0f, 0.0f};

- (id)init {
    self = [super init];
    
    if (self) {
        
        self.sizes = [[ModelSizes alloc] init];
        self.portals = [[NSMutableArray alloc] init];
        self.obstacles = [[NSMutableArray alloc] init];
        self.gravityFields = [[NSMutableArray alloc] init];
        self.blackholes = [[NSMutableArray alloc] init];
        self.cannons = [[NSMutableArray alloc] init];
        self.collectables = [[NSMutableArray alloc] init];
        self.fallingStars = [[NSMutableArray alloc] init];
        self.bonusLevelCollectables = [[NSMutableArray alloc] init];
        self.physicalObjects =  @{ @"portals": self.portals,
                            @"obstacles": self.obstacles,
                            @"gravityFields": self.gravityFields,
                            @"blackholes" : self.blackholes,
                            @"cannons" : self.cannons,
                            @"collectables" : self.collectables,
                            @"bonusLevelCollectables" : self.bonusLevelCollectables
                            };
        
        self.colors = [[NSMutableArray alloc] init];
        /*
         * Neue Farben hier einfügen
         * Reinfolge ist wichtig, siehe model.h kObstacleGreen 0 usw.
         */
        [self.colors addObject:[UIColor colorWithRed:0 green:0 blue:0 alpha:1]];                                // Black 0
        [self.colors addObject:[UIColor colorWithRed:65.0/255.0 green:166.0/255.0 blue:42.0/255.0 alpha:1]];    // Green 1
        [self.colors addObject:[UIColor colorWithRed:0 green:111.0/255.0 blue:159.0/255.0 alpha:1]];            // Blue 2
        [self.colors addObject:[UIColor colorWithRed:237.0/255.0 green:3.0/255.0 blue:69.0/255.0 alpha:1]];     // Red 3
        [self.colors addObject:[UIColor colorWithRed:150.0/255.0 green:57.0/255.0 blue:198.0/255.0 alpha:1]];   // Purple 4
        [self.colors addObject:[UIColor colorWithRed:251.0/255.0 green:191.0/255.0 blue:69.0/255.0 alpha:1]];   // Orange 5
        
        self.minBallSpeed = 1.5f;
        
    }
    return self;
}

-(int)getNewObstacleIdentifier {
    return ++self.obstacleIdentifier;
}

-(void)spawnObstacleSolid:(CGRect) r {
    [self spawnObstacles:1 random:NO obstacle:r andIsDestructible:NO color:kColorBlack andLifes:0];
}

-(void)spawnObstacleDestructible:(CGRect) r  withColorType:(int)colorTpye andLifes:(int) lifes{
    [self spawnObstacles:1 random:NO obstacle:r andIsDestructible:YES color:colorTpye andLifes:lifes];
}
 
-(void)spawnObstacles:(int)numObstacles random:(BOOL)rnd obstacle: (CGRect)r andIsDestructible:(BOOL) isDestructible color:(int)colorType  andLifes:(int) lifes {
    Obstacle *obstacle = [[Obstacle alloc] init];
    obstacle.colorType = colorType;
    int yPadding = [self getYSpritePadding:colorType];

    if(rnd){
        for (int i=0; i<numObstacles; i++) {
            obstacle.sprites = [Model createSpritesWithWidth:150 height:150 num:1 image:[UIImage imageNamed:@"obstacles.png"] scale:1 yPad:yPadding];
            obstacle.frame = CGRectMake(DUMMY_POINT.x, DUMMY_POINT.y, 20, 20);
            obstacle.center = [self getRandomPositionForObject:obstacle];
            [self.obstacles addObject:obstacle];
        }
    } else {
        bool useSameSprites = NO;
        
        for (Obstacle *o in self.obstacles) {
            if(o.frame.size.width == r.size.width && o.frame.size.height == r.size.height && o.colorType == obstacle.colorType) {
                obstacle.sprites = o.sprites;
                useSameSprites = YES;
                break;
            }
        }
        
        if(!useSameSprites){
            float scale = (r.size.width < r.size.height)?(scale = r.size.height):(r.size.width);
            scale = 150/scale;
            obstacle.sprites = [Model createSpritesWithWidth:150 height:150 num:CLAMP(lifes, 1, 4) image:[UIImage imageNamed:@"obstacles.png"] scale:scale yPad:yPadding];
        }
        
        obstacle.isDestructible = isDestructible;
        obstacle.frame = r;
        obstacle.lifes = lifes;
        [self.obstacles addObject: obstacle];
    }
}

-(void)spawnPortals:(int)numPortals {
    for (int i=0; i<(numPortals*2); i++) {
        Portal *portal = [[Portal alloc] initWithCenter:DUMMY_POINT andSize:self.sizes.portalDefaultSize];
        portal.center = [self getRandomPositionForObject:portal];
        portal.colorType = arc4random()%self.colors.count;
        portal.outputSide = (i%2==0)?(portalOutRight):(portalOutLeft);
        portal.outputAxis = portalAxisRandom;
        portal.inputSide = portalInBoth;
        portal.isActive = YES;
        [self.portals addObject:portal];
    }
}

-(void)spawnPortalRandomColor:(CGRect) frame out:(int) outSide in:(int) inSide axis:(int) axis {
    Portal *portal = [[Portal alloc] initWithRect:frame];
    portal.outputAxis = axis;
    portal.outputSide = outSide;
    portal.inputSide = inSide;
    portal.isActive = YES;
    if(self.portals.count%2==0){
        portal.colorType = arc4random()%self.colors.count;
    } else {
        portal.colorType = [[self.portals lastObject] colorType];
    }
    [self.portals addObject:portal];
}

-(void)spawnPortal:(CGPoint) frame out:(int) outSide in:(int) inSide axis:(int) axis {
    [self spawnPortalRandomColor:CGRectMake(frame.x, frame.y, self.sizes.portalDefaultSize.width, self.sizes.portalDefaultSize.height) out:outSide in:inSide axis:axis];
}

-(void)spawnPortal:(CGPoint) point withColorType:(int) colorType out:(int) outSide in:(int) inSide axis:(int) axis {
    Portal *portal = [[Portal alloc] initWithRect:CGRectMake(point.x, point.y, self.sizes.portalDefaultSize.width, self.sizes.portalDefaultSize.height)];
    portal.colorType = colorType;
    portal.outputAxis = axis;
    portal.outputSide = outSide;
    portal.inputSide = inSide;
    portal.isActive = YES;
    [self.portals addObject:portal];
}


- (void)spawnGravityField:(int)numFields inverseForce:(BOOL)inverseForceDirection {
    for (int i=0; i<numFields; i++) {
        GravityField *gravityField = [[GravityField alloc] initWithCenter:DUMMY_POINT andSize:self.sizes.gravityFieldDefaultSize];;
        gravityField.center = [self getRandomPositionForObject:gravityField];
        [self.gravityFields addObject:gravityField];
    }
}

- (void)spawnBlackholes:(int)num {
    for (int i=0; i<num; i++) {
        Blackhole *bh = [[Blackhole alloc] initWithCenter:DUMMY_POINT andSize:self.sizes.blackholeDefaultSize];;
        bh.center = [self getRandomPositionForObject:bh];
        [self.blackholes addObject:bh];
    }
}

- (void)spawnBlackholeAtPosition:(CGPoint) frame withBonusLevel:(bool) isBonusLevel {
    Blackhole *blackhole = [[Blackhole alloc] initWithRect:CGRectMake(frame.x, frame.y, self.sizes.blackholeDefaultSize.width, self.sizes.blackholeDefaultSize.height)];
    blackhole.isBonusLevel = isBonusLevel;
    [self.blackholes addObject: blackhole];
}

- (void)spawnGravityFieldAtPosition:(CGPoint)p {
    [self.gravityFields addObject:[[GravityField alloc] initWithRect:CGRectMake(p.x, p.y, self.sizes.gravityFieldDefaultSize.width, self.sizes.gravityFieldDefaultSize.height)]];
}

- (void)spawnBallCanons:(int)numCanons random:(BOOL)rnd atPosition:(CGPoint)p {
    if(rnd){
        for (int i=0; i<numCanons; i++) {
            Cannon *ballCanon = [[Cannon alloc] initWithCenter:DUMMY_POINT andSize:self.sizes.canonDefaultSize];
            ballCanon.center = [self getRandomPositionForObject:ballCanon];
            ballCanon.isActive = YES;
            ballCanon.isRotating = YES;
            [self.cannons addObject:ballCanon];
        }
    }
    else {
        Cannon *ballCanon = [[Cannon alloc] initWithRect:CGRectMake(p.x, p.y, self.sizes.canonDefaultSize.width, self.sizes.canonDefaultSize.height)];
        ballCanon.isActive = YES;
        ballCanon.isRotating = YES;
        [self.cannons addObject:ballCanon];
    }
}

-(void)spawnBallCanon:(CGPoint) point {
    [self spawnBallCanons:1 random:NO atPosition:point];
}

- (Collectable *) spawnCollectable:(CGPoint) origin withType: (int) type reactivationTime:(int) reTime {
    Collectable *c;
    
    if (type == kCollectableStar) {
        c = [[Collectable alloc] initCollectableWithRect:CGRectMake(origin.x, origin.y, self.sizes.collectableStar.width, self.sizes.collectableStar.height)];
    } else {
        c = [[Collectable alloc] initCollectableWithRect:CGRectMake(origin.x, origin.y, self.sizes.collectableDefaultSize.width, self.sizes.collectableDefaultSize.height)];
    }
        c.type = type;
    c.creationTime = self.time;
    
    if(reTime > 0) {
        c.reActivate = YES;
        c.timeToStaydeactivated = reTime;

    } else {
        c.reActivate = NO;
    }
    
    [self.collectables addObject:c];
    return c;
}

-(void) spawnCollectable:(CGPoint) origin withType: (int) type reactivationTime:(int) reTime animationPath:(NSMutableArray*)path speed:(float) speed {
    [[self spawnCollectable:origin withType:type reactivationTime:reTime] setPath:path withSpeed:speed];
}

-(float) getScreenCenterForWidth:(float) num {
    return (self.sizes.screenSize.size.width/2-num/2);
}

-(float) getScreenCenterFor:(NSString*) gameObject mode:(bool) mode {
    float num = 0;

    if (gameObject == PORTALS) {
        if (mode == kWidth)
            num = self.sizes.portalDefaultSize.width;
        else
            num = self.sizes.portalDefaultSize.height;
   
    } else if (gameObject == GRAVITY_FIELDS) {
        if (mode == kWidth)
            num = self.sizes.gravityFieldDefaultSize.width;
        else
            num = self.sizes.gravityFieldDefaultSize.height;
    
    } else if (gameObject == BLACKHOLES) {
        if (mode == kWidth)
            num = self.sizes.blackholeDefaultSize.width;
        else
            num = self.sizes.blackholeDefaultSize.height;
    
    } else if (gameObject == CANNONS) {
        if (mode == kWidth)
            num = self.sizes.canonDefaultSize.width;
        else
            num = self.sizes.canonDefaultSize.height;
    }

    if (mode == kWidth) {
        num = self.sizes.fieldWidth/2-num/2;
    } else {
        num = self.sizes.fieldHeight/2-num/2;
    }

    return num;
}

-(float) getScreenCenterForHeight:(float) num {
    return ((self.sizes.fieldHeight/2)-(num/2));
}

-(float) getScreenBottomForHeight:(float) num {
    return (self.sizes.fieldHeight-num);
}

-(CGPoint) getScreenCenterPointForWidth:(int) w Height:(int) h {
    return CGPointMake(self.sizes.fieldWidth/2-w/2, self.sizes.fieldHeight/2-h/2);;
}

-(CGPoint) getScreenCenterPoint:(CGSize) size {
    return CGPointMake(self.sizes.fieldWidth/2-size.width/2, self.sizes.fieldHeight/2-size.height/2);
}

-(CGPoint) getScreenCenterPointSize:(CGSize)size PaddingX:(float) paddX Y:(float) paddY {
    CGPoint point = CGPointMake(self.sizes.fieldWidth/2-size.width/2, self.sizes.fieldHeight/2-size.height/2);
    point.x += paddX;
    point.y += paddY;

    return point;
}

- (CGSize) getScreenSize {
    return self.sizes.screenSize.size;
}

+ (float)randomNumFrom:(float)min To:(float) max {
    return (fmodf(arc4random() % 11 * 0.1 + arc4random() % 11,(max-min))+min);
}

- (float)randomNumFrom:(float)min To:(float) max {
    return (fmodf(arc4random() % 11 * 0.1 + arc4random() % 11,(max-min))+min);
}


- (CGPoint)getRandomPositionForObject:(PhysicalObject *) newObject{
    int xMargin = self.sizes.leftOutline * 1.5;
    int yMargin = self.sizes.fieldHeight * 0.1;
    bool isPositionFree = false;
    int maxRetries = 1000;
    CGPoint generatedPoint;
    
    while (!isPositionFree && maxRetries > 0)
    {
        float xValue = xMargin + arc4random()%(self.sizes.rightOutline - self.sizes.leftOutline - xMargin);
        float yValue = yMargin + arc4random()%(self.sizes.fieldHeight- 2 * yMargin);
        generatedPoint = CGPointMake(xValue, yValue);
        isPositionFree = [self isPositionFree:generatedPoint forObject: newObject];
        maxRetries --;
    }
    if (!isPositionFree){
        return CGPointMake(-100,-100);
    }
    return generatedPoint;
}

- (bool) isPositionFree:(CGPoint) point forObject:(PhysicalObject *) newObject {
    
    for (NSString* key in self.physicalObjects) {
        for (PhysicalObject *oldObject in [self.physicalObjects objectForKey:key]){
            
            //euclidian distance
            double dx = (point.x - oldObject.center.x);	
            double dy = (point.y - oldObject.center.y);
            double dist = sqrt(dx*dx + dy*dy);
    
            //compare distances including object frames
            if (dist < minDistanceBetweenObjects + (newObject.frame.size.width + oldObject.frame.size.width)/2
             || dist < minDistanceBetweenObjects + (newObject.frame.size.height + oldObject.frame.size.height)/2){
                return false;
            }
            // ball(0,0) == level start
            for (Ball* b in self.balls) {
                if(self.gameState == kGameStateRunning && CGRectIntersectsRect(newObject.frame, b.frame)) {
                    return false;
                }
            }
            
        }
    }
    return true;
}

/**
 *
 * Checks if position the position is safe for the ball to teleport
 */
- (bool) isTeleportPositionFree:(Ball *) b {
    for (NSString* key in self.physicalObjects)
        for (PhysicalObject *gameObject in [self.physicalObjects objectForKey:key]){
            
            if([key  isEqual: @"gravityFields"] || [key  isEqual: @"blackholes"]){
                continue;
            }
            
            if (CGRectIntersectsRect(gameObject.frame, b.frame)){
               return false;
            }
        }
    return true;
}

// Crop UIImage
+ (UIImage *)crop:(CGRect)rect andImage:(UIImage*) image withScale:(float) scale {
    if (scale > 1.0f) {
        rect = CGRectMake(rect.origin.x * scale,
                          rect.origin.y * scale,
                          rect.size.width * scale,
                          rect.size.height * scale);
    }
    
    CGImageRef imageRef = CGImageCreateWithImageInRect(image.CGImage, rect);
    UIImage *result = [UIImage imageWithCGImage:imageRef scale:scale orientation:image.imageOrientation];
    CGImageRelease(imageRef);
    return result;
}


+ (NSMutableArray*) createSpritesWithWidth:(int)width height:(int)height num:(int)num image:(UIImage*)image scale:(float)scale yPad:(int) yPad { 
    NSMutableArray* sprites = [[NSMutableArray alloc] init];
    for (int i=0; i<num; i++) {
        UIImage*img=[self crop:CGRectMake(i*(width/1), yPad, width/1, height/1) andImage:image withScale:1];
        [sprites addObject:[self scaleImage:img scale:scale]];
    }
    return sprites;
}

+ (UIImage *) scaleImage:(UIImage*) image scale:(float) scale {
    return [UIImage imageWithCGImage:[image CGImage] scale:(image.scale * scale) orientation:(image.imageOrientation)];

}

// Get ScreenSize for landscape
+(CGRect)getScreenFrameForOrientation {
    UIInterfaceOrientation orientation = [UIApplication sharedApplication].statusBarOrientation;
    UIScreen *screen = [UIScreen mainScreen];
    CGRect fullScreenRect = screen.bounds;
    if(orientation == UIInterfaceOrientationLandscapeRight || orientation == UIInterfaceOrientationLandscapeLeft){
        CGRect temp = CGRectZero;
        temp.size.width = fullScreenRect.size.height;
        temp.size.height = fullScreenRect.size.width;
        fullScreenRect = temp;
    }
    return fullScreenRect;
}

// Returns a grayscaled image
+ (UIImage *)convertImageToGrayScale:(UIImage *)image {
    CGRect imageRect = CGRectMake(0, 0, image.size.width, image.size.height);
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceGray();
    CGContextRef context = CGBitmapContextCreate(nil, image.size.width, image.size.height, 8, 0, colorSpace, kCGImageAlphaNone);
    CGContextDrawImage(context, imageRect, [image CGImage]);
    CGImageRef imageRef = CGBitmapContextCreateImage(context);
    UIImage *newImage = [UIImage imageWithCGImage:imageRef];
    CGColorSpaceRelease(colorSpace);
    CGContextRelease(context);
    CFRelease(imageRef);
    return newImage;
}

+(UIImage *) convertImageToTintedColor:(UIImage *)img withTint:(UIColor *)color {
    
    // begin a new image context, to draw our colored image onto
    UIGraphicsBeginImageContext(img.size);
    
    // get a reference to that context we created
    CGContextRef context = UIGraphicsGetCurrentContext();
    
    // set the fill color
    [color setFill];
    
    // translate/flip the graphics context (for transforming from CG* coords to UI* coords
    CGContextTranslateCTM(context, 0, img.size.height);
    CGContextScaleCTM(context, 1.0, -1.0);
    
    // set the blend mode to color burn, and the original image
    CGContextSetBlendMode(context, kCGBlendModeColorBurn);
    CGRect rect = CGRectMake(0, 0, img.size.width, img.size.height);
    CGContextDrawImage(context, rect, img.CGImage);
    
    // set a mask that matches the shape of the image, then draw (color burn) a colored rectangle
    CGContextClipToMask(context, rect, img.CGImage);
    CGContextAddRect(context, rect);
    CGContextDrawPath(context,kCGPathFill);
    
    // generate a new UIImage from the graphics context we drew onto
    UIImage *coloredImg = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    //return the color-burned image
    return coloredImg;
}

// Extracts a number out of a string bla123bla
+(int) getNumberFromString:(NSString*)str {
    NSString *numberString;
    NSScanner *scanner = [NSScanner scannerWithString: str];
    NSCharacterSet *numbers = [NSCharacterSet characterSetWithCharactersInString:@"0123456789"];
    [scanner scanUpToCharactersFromSet:numbers intoString:NULL];
    [scanner scanCharactersFromSet:numbers intoString:&numberString];
    return [numberString integerValue];
}

// Last parameter must always be nil!
// @0,@20,  @10,@5, (...), nil
+ (NSMutableArray*) generateMovementPath:(id) firstObject, ... {
    NSMutableArray *path = [[NSMutableArray alloc] init];
    id eachObject;
    va_list argumentList;
    bool t = NO;
    bool first = YES;
    int num;
    
    if (firstObject) {
        [path addObject: firstObject];
        va_start(argumentList, firstObject);
        
        while ((eachObject = va_arg(argumentList, id))) {
            if(eachObject == nil)
                break;
            
            if(t == YES) {
                [path addObject: [NSValue valueWithCGPoint:CGPointMake(num, [eachObject integerValue])]];
                t = NO;
                
            } else if(first == YES) {
                first = NO;
                [path addObject: [NSValue valueWithCGPoint:CGPointMake([firstObject integerValue], [eachObject integerValue])]];
                num = [eachObject integerValue];
                t = NO;
                
            } else {
                t = YES;
                num = [eachObject integerValue];
            }
            
        }
        
        va_end(argumentList);
    }
             
    return path;
}
-(int) getYSpritePadding:(int) colorType {
    int pad = 0;
    
    switch (colorType) {
        case kColorGreen:
            pad = 0 * 150;
            break;
        case kColorBlue:
            pad = 1 * 150;
            break;
        case kColorOrange:
            pad = 2 * 150;
            break;
        case kColorBlack:
            pad = 3 * 150;
            break;
        case kColorRed:
            pad = 4 * 150;
            break;
        case kColorPurple:
            pad = 5 * 150;
            break;
    }
    
    return pad;
}


@end
