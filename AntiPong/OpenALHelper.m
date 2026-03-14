// Copyright (c) 2013 Michael Prummer. MIT License.

#import "OpenALHelper.h"

@implementation OpenALHelper

static ALCdevice *openALDevice;
static ALCcontext *openALContext;
static NSMutableArray *soundSources;
static NSMutableDictionary *soundSourcesWithName;
static bool initialized = false;
static NSMutableDictionary *soundBuffers;
static NSUserDefaults *defaults;

+ (void)initialize {
    if(!initialized){
        // we'll associate sound names to buffer ids using a dictionary
        soundBuffers = [[NSMutableDictionary alloc] init];
        soundSourcesWithName = [[NSMutableDictionary alloc] init];
        defaults = [NSUserDefaults standardUserDefaults];
        initialized = true;
    }
}

/**
 * A utility to log if there was an error with the last OpenAL operation.
 */
+ (void)checkOpenAlError:(NSString*)operation
{
    ALenum error = alGetError();
    if (AL_NO_ERROR != error) {
        NSLog(@"Error %d when attempting to %@", error, operation);
    }
}

+ (void)playSoundNamed:(NSString *)name looped:(BOOL) isLooping{
        ALuint outputBuffer = (ALuint)[[soundBuffers objectForKey:name] intValue];
        NSUInteger outputSource = [self _nextAvailableSource];

        //reset buffer
        alSourcei(outputSource, AL_BUFFER, 0);
       // attach the buffer to the source
        alSourcei(outputSource, AL_BUFFER, outputBuffer);
        //let it loop
        alSourcei(outputSource,AL_LOOPING,isLooping);
    
        [self checkOpenAlError:@"attach buffer"];

        [soundSourcesWithName setObject:[NSNumber numberWithInt: outputSource] forKey:name];
        // play the sound
        alSourcePlay(outputSource);
        [self checkOpenAlError:@"play source"];
}

+ (void)playMusicNamed:(NSString *)name {

    if ([defaults boolForKey:OPTIONS_MUSIC]){
        [self playSoundNamed:name looped:true];
    }
    
}

+ (void)playEffectNamed:(NSString *)name {
    
    if ([defaults boolForKey:OPTIONS_SOUND]){
        [self playSoundNamed:name looped:false];
    }
}

+ (void)stopSoundNamed:(NSString *)name {
    // stop the sound
    ALuint outputSource = (ALuint)[[soundSourcesWithName objectForKey:name] intValue];
    alSourceStop(outputSource);
    [self checkOpenAlError:@"stop sound"];
}


+ (void)initOpenAL {

    // devices are physical sound devices (sound cards).
    // create a device -- NULL indicates we should use the default output device,
    // which is probably what we always want
    openALDevice = alcOpenDevice(NULL);
    [self checkOpenAlError:@"open device"];
    
    // the context keeps track of current OpenAL state.
    // create one and associate it with the device.
    openALContext = alcCreateContext(openALDevice, NULL);
    [self checkOpenAlError:@"create context"];
    
    // make the context the current context and we're good to start using OpenAL.
    alcMakeContextCurrent(openALContext);
    [self checkOpenAlError:@"make context current"];
    
    //lazy soundsource preload
    if (soundSources == nil) {
        [self preloadSources];
    }
    
}

+ (void)loadSoundNamed:(NSString *)name withFileName:(NSString *)fileName andExtension:(NSString *)extension {    
        // don't load the sound if it's already been loaded
    if ([soundBuffers objectForKey:name]) return;

    //
    // open the audio file
    //
    
    // get a reference to the audio file.
    NSString* filePath = [[NSBundle mainBundle] pathForResource:fileName ofType:extension];

    NSURL* fileUrl = [NSURL fileURLWithPath:filePath];

    // the AudioFileID is an opaque identifier that Audio File Services
    // uses to refer to the audio file
    AudioFileID afid;

    // open the file and get an AudioFileID for it. 0 indicates we're not
    // providing a file type hint because the file name extension will suffice.
    OSStatus openResult = AudioFileOpenURL((__bridge CFURLRef)fileUrl, kAudioFileReadPermission, 0, &afid);
    
    if (0 != openResult) {
        NSLog(@"An error occurred when attempting to open the audio file %@: %ld", filePath, openResult);
        return;
    }
    
    //
    // determine the size of the audio file
    //
    
    // when getting properties, you provide a reference to a variable
    // containing the size of the property value. this variable is then
    // set to the actual size of the property value.
    UInt64 fileSizeInBytes = 0;
    UInt32 propSize = sizeof(fileSizeInBytes);
    OSStatus getSizeResult = AudioFileGetProperty(afid, kAudioFilePropertyAudioDataByteCount, &propSize, &fileSizeInBytes);
    
    if (0 != getSizeResult) {
        NSLog(@"An error occurred when attempting to determine the size of audio file %@: %ld", filePath, getSizeResult);
    }
    
    UInt32 bytesRead = (UInt32)fileSizeInBytes;    

    //
    // read the audio data from the file and put it into the output buffer
    //
    
    // allocate memory to hold the file
    void* audioData = malloc(bytesRead);
    
    // false means we don't want the data cached. 0 means read from the beginning.
    // bytesRead will end up containing the actual number of bytes read.
    
    OSStatus readBytesResult = AudioFileReadBytes(afid, false, 0, &bytesRead, audioData);
    
    if (0 != readBytesResult) {
        NSLog(@"An error occurred when attempting to read data from audio file %@: %ld", filePath, readBytesResult);
    }
    
    // close the file
    AudioFileClose(afid);
    
    // buffers hold the audio data.
    // generate a single output buffer and note its numeric identifier.
    // this allocates memory.
    ALuint outputBuffer;
    alGenBuffers(1, &outputBuffer);
    [self checkOpenAlError:@"gen buffer"];
    
    // copy the data into the output buffer
    alBufferData(outputBuffer, AL_FORMAT_MONO16, audioData, bytesRead, 44100);
    [self checkOpenAlError:@"buffer data"];
    
    // keep a reference to the buffer id
    [soundBuffers setObject:[NSNumber numberWithInt:outputBuffer] forKey:name];
    
    // clean up audio data
    if (audioData) {
        free(audioData);
        audioData = NULL;
    }
    
}

+ (void)preloadSources
{
    // lazy init of my data structure
	if (soundSources == nil) soundSources = [[NSMutableArray alloc] init];
	
	// we want to allocate all the sources we will need up front
	NSUInteger sourceCount = 16;
	NSInteger sourceIndex;
	NSUInteger sourceID;
	// build a bunch of sources and load them into our array.
	for (sourceIndex = 0; sourceIndex < sourceCount; sourceIndex++) {
        alGenSources(1, &sourceID);
        [self checkOpenAlError:@"gen source"];

        alSourcef(sourceID, AL_PITCH, 1.0f);
        [self checkOpenAlError:@"set pitch"];
		[soundSources addObject:[NSNumber numberWithUnsignedInt:sourceID]];
	}
}

+ (NSUInteger)_nextAvailableSource
{
	NSInteger sourceState; // a holder for the state of the current source
	
	// first check: find a source that is not being used at the moment.
	for (NSNumber * sourceNumber in soundSources) {
		alGetSourcei([sourceNumber unsignedIntValue], AL_SOURCE_STATE, &sourceState);
		// great! we found one! return it and shunt
		if (sourceState != AL_PLAYING) return [sourceNumber unsignedIntValue];
	}
	
	// in the case that all our sources are being used, we will find the first non-looping source
	// and return that.
	// first kick out an error
#ifdef DEBUG
    NSLog(@"available source overrun, increase MAX_SOURCES");
#endif
	
	NSInteger looping;
	for (NSNumber * sourceNumber in soundSources) {
		alGetSourcei([sourceNumber unsignedIntValue], AL_LOOPING, &looping);
		if (!looping) {
			// we found one that is not looping, cut it short and return it
			NSUInteger sourceID = [sourceNumber unsignedIntValue];
			alSourceStop(sourceID);
			return sourceID;
		}
	}
	
	// what if they are all loops? arbitrarily grab the first one and cut it short
#ifdef DEBUG
    NSLog(@"available source overrun, all used sources looping");
#endif
	NSUInteger sourceID = [[soundSources objectAtIndex:0] unsignedIntegerValue];
	alSourceStop(sourceID);
	return sourceID;
}


+ (void)cleanUpOpenAL {

    NSInteger sourceState;
    
    for (NSNumber * sourceNumber in soundSources) {
        ALuint soundSource = [sourceNumber unsignedIntValue];
		alGetSourcei(soundSource, AL_SOURCE_STATE, &sourceState);
		alDeleteSources(1, &soundSource);
	}
    [soundSources removeAllObjects];
    
    alcDestroyContext(openALContext);
    alcCloseDevice(openALDevice);

    for (NSString *name in soundBuffers) {
        ALuint outputBuffer = (ALuint)[soundBuffers objectForKey:name];
        alDeleteBuffers(1, &outputBuffer);
    }
    [soundBuffers removeAllObjects];
}

@end
