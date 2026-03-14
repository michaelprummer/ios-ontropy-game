// Copyright (c) 2013 Michael Prummer. MIT License.

#import <OpenAl/al.h>
#import <OpenAl/alc.h>
#include <AudioToolbox/AudioToolbox.h>

@interface OpenALHelper : NSObject

+ (void)initOpenAL;
+ (void)cleanUpOpenAL;

+ (void)playMusicNamed:(NSString *)name;
+ (void)playEffectNamed:(NSString *)name;

+ (void)stopSoundNamed:(NSString *)name;

+ (void)loadSoundNamed:(NSString *)name withFileName:(NSString *)fileName andExtension:(NSString *)extension;
@end
