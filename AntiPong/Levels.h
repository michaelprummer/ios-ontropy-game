// Copyright (c) 2013 Michael Prummer. MIT License.
//  Levels.h
#import "Model.h"
#import "Constants.h"

@interface Levels : NSObject

+(NSMutableDictionary *) getLevelSettings:(int)level;
+(NSMutableDictionary *) getRandomLevel;
+(int) getWorldCostsFor:(int) world;
+(void) getLevel:(int) level withModel:(Model*) m;
+ (int)getWorldNumberForLevel:(int) levelNumber;
+ (void)unlockWorld:(int) currentlevel;
+(NSString*) getTutorialText:(int)level;
@end
