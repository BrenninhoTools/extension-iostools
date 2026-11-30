#import "IOSToolsInternal.h"
#import <CoreHaptics/CoreHaptics.h>

static id iostools_haptic_engine = nil;

static id iostools_haptic_player = nil;

API_AVAILABLE(ios(13.0))
static CHHapticEngine *iostools_engine(void)
{
	if (iostools_haptic_engine != nil)
		return (CHHapticEngine *)iostools_haptic_engine;

	if (![CHHapticEngine capabilitiesForHardware].supportsHaptics)
		return nil;

	NSError *error = nil;
	CHHapticEngine *engine = [[CHHapticEngine alloc] initAndReturnError:&error];

	if (engine == nil)
		return nil;

	engine.playsHapticsOnly = YES;
	engine.autoShutdownEnabled = YES;
	engine.resetHandler = ^{
		[(CHHapticEngine *)iostools_haptic_engine startAndReturnError:nil];
	};
	engine.stoppedHandler = ^(CHHapticEngineStoppedReason reason) {
	};

	if (![engine startAndReturnError:&error])
		return nil;

	iostools_haptic_engine = engine;
	return engine;
}

static float iostools_unit(double value)
{
	return (float)(value < 0.0 ? 0.0 : (value > 1.0 ? 1.0 : value));
}

API_AVAILABLE(ios(13.0))
static CHHapticEvent *iostools_haptic_event(bool continuous, double time, double intensity, double sharpness, double duration)
{
	NSArray<CHHapticEventParameter *> *parameters = @[
		[[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticIntensity value:iostools_unit(intensity)],
		[[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticSharpness value:iostools_unit(sharpness)]
	];

	if (continuous)
		return [[CHHapticEvent alloc] initWithEventType:CHHapticEventTypeHapticContinuous parameters:parameters relativeTime:fmax(0, time) duration:fmax(0.01, duration)];

	return [[CHHapticEvent alloc] initWithEventType:CHHapticEventTypeHapticTransient parameters:parameters relativeTime:fmax(0, time)];
}

API_AVAILABLE(ios(13.0))
static bool iostools_haptic_play_events(NSArray<CHHapticEvent *> *events)
{
	if (events.count == 0)
		return false;

	CHHapticEngine *engine = iostools_engine();

	if (engine == nil)
		return false;

	NSError *error = nil;
	CHHapticPattern *pattern = [[CHHapticPattern alloc] initWithEvents:events parameters:@[] error:&error];

	if (pattern == nil)
		return false;

	id<CHHapticPatternPlayer> player = [engine createPlayerWithPattern:pattern error:&error];

	if (player == nil)
		return false;

	if (iostools_haptic_player != nil)
		[(id<CHHapticPatternPlayer>)iostools_haptic_player stopAtTime:CHHapticTimeImmediate error:nil];

	iostools_haptic_player = player;
	[engine startAndReturnError:nil];
	return [player startAtTime:CHHapticTimeImmediate error:&error];
}

bool iostools_haptic_advanced_supported(void)
{
	if (@available(iOS 13.0, *))
		return [CHHapticEngine capabilitiesForHardware].supportsHaptics;

	return false;
}

bool iostools_haptic_transient(double intensity, double sharpness)
{
	if (@available(iOS 13.0, *))
		return iostools_haptic_play_events(@[iostools_haptic_event(false, 0, intensity, sharpness, 0)]);

	return false;
}

bool iostools_haptic_continuous(double intensity, double sharpness, double duration)
{
	if (@available(iOS 13.0, *))
		return iostools_haptic_play_events(@[iostools_haptic_event(true, 0, intensity, sharpness, duration)]);

	return false;
}

bool iostools_haptic_pattern(const char *json)
{
	if (@available(iOS 13.0, *))
	{
		NSData *data = [iostools_ns(json) dataUsingEncoding:NSUTF8StringEncoding];
		id parsed = data == nil ? nil : [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];

		if (![parsed isKindOfClass:[NSArray class]])
			return false;

		NSMutableArray<CHHapticEvent *> *events = [NSMutableArray array];

		for (id item in (NSArray *)parsed)
		{
			if (![item isKindOfClass:[NSDictionary class]])
				continue;

			NSDictionary *entry = (NSDictionary *)item;
			bool continuous = [entry[@"continuous"] boolValue];
			double time = [entry[@"time"] doubleValue];
			double intensity = entry[@"intensity"] != nil ? [entry[@"intensity"] doubleValue] : 1.0;
			double sharpness = entry[@"sharpness"] != nil ? [entry[@"sharpness"] doubleValue] : 0.5;
			double duration = entry[@"duration"] != nil ? [entry[@"duration"] doubleValue] : 0.1;
			[events addObject:iostools_haptic_event(continuous, time, intensity, sharpness, duration)];
		}

		return iostools_haptic_play_events(events);
	}

	return false;
}

void iostools_haptic_stop(void)
{
	if (@available(iOS 13.0, *))
	{
		if (iostools_haptic_player != nil)
			[(id<CHHapticPatternPlayer>)iostools_haptic_player stopAtTime:CHHapticTimeImmediate error:nil];

		iostools_haptic_player = nil;
	}
}
