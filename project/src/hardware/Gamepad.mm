#import "IOSToolsInternal.h"
#import <GameController/GameController.h>
#import <CoreHaptics/CoreHaptics.h>

static NSMutableDictionary<NSNumber *, id> *iostools_gamepad_engines = nil;

@interface IOSToolsGamepadObserver : NSObject
@end

static NSDictionary *iostools_gamepad_info(GCController *controller, NSInteger index);

@implementation IOSToolsGamepadObserver

- (instancetype)init
{
	self = [super init];

	if (self)
	{
		NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
		[center addObserver:self selector:@selector(connected:) name:GCControllerDidConnectNotification object:nil];
		[center addObserver:self selector:@selector(disconnected:) name:GCControllerDidDisconnectNotification object:nil];
	}

	return self;
}

- (void)dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)connected:(NSNotification *)notification
{
	GCController *controller = notification.object;
	NSInteger index = [[GCController controllers] indexOfObject:controller];
	iostools_emit(@"gamepad_connected", iostools_gamepad_info(controller, index == NSNotFound ? -1 : index));
}

- (void)disconnected:(NSNotification *)notification
{
	GCController *controller = notification.object;
	[iostools_gamepad_engines removeAllObjects];
	iostools_emit(@"gamepad_disconnected", @{@"name": controller.vendorName ?: @"", @"playerIndex": @((int)controller.playerIndex)});
}

@end

static IOSToolsGamepadObserver *iostools_gamepad_observer = nil;

static GCController *iostools_gamepad(int index)
{
	NSArray<GCController *> *controllers = [GCController controllers];

	if (index < 0 || index >= (int)controllers.count)
		return nil;

	return controllers[index];
}

static NSString *iostools_gamepad_profile(GCController *controller)
{
	if (controller.extendedGamepad != nil)
		return @"extended";

	if (controller.microGamepad != nil)
		return @"micro";

	return @"unknown";
}

static NSDictionary *iostools_gamepad_battery(GCController *controller)
{
	if (@available(iOS 14.0, *))
	{
		GCDeviceBattery *battery = controller.battery;

		if (battery != nil)
		{
			NSString *state = @"unknown";

			switch (battery.batteryState)
			{
				case GCDeviceBatteryStateDischarging:
					state = @"discharging";
					break;
				case GCDeviceBatteryStateCharging:
					state = @"charging";
					break;
				case GCDeviceBatteryStateFull:
					state = @"full";
					break;
				default:
					break;
			}

			return @{@"present": @YES, @"level": @((int)lround(battery.batteryLevel * 100)), @"status": state};
		}
	}

	return @{@"present": @NO, @"level": @(-1), @"status": @"unknown"};
}

static NSDictionary *iostools_gamepad_info(GCController *controller, NSInteger index)
{
	NSString *category = @"";
	bool haptics = false;
	bool light = false;

	if (@available(iOS 13.0, *))
		category = controller.productCategory ?: @"";

	if (@available(iOS 14.0, *))
	{
		haptics = controller.haptics != nil;
		light = controller.light != nil;
	}

	return @{
		@"index": @(index),
		@"name": controller.vendorName ?: @"",
		@"category": category,
		@"profile": iostools_gamepad_profile(controller),
		@"playerIndex": @((int)controller.playerIndex),
		@"attached": @(controller.isAttachedToDevice),
		@"haptics": @(haptics),
		@"light": @(light),
		@"battery": iostools_gamepad_battery(controller)
	};
}

static char *iostools_json(id object)
{
	NSData *json = [NSJSONSerialization dataWithJSONObject:object options:0 error:nil];
	return iostools_copy(json == nil ? @"" : [[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding]);
}

int iostools_gamepad_count(void)
{
	return (int)[GCController controllers].count;
}

char *iostools_gamepad_list(void)
{
	NSMutableArray *list = [NSMutableArray array];
	NSArray<GCController *> *controllers = [GCController controllers];

	for (NSUInteger i = 0; i < controllers.count; i++)
		[list addObject:iostools_gamepad_info(controllers[i], (NSInteger)i)];

	return iostools_json(list);
}

char *iostools_gamepad_get(int index)
{
	GCController *controller = iostools_gamepad(index);
	return controller == nil ? iostools_copy(@"") : iostools_json(iostools_gamepad_info(controller, index));
}

void iostools_gamepad_start_monitoring(void)
{
	iostools_main(^{
		if (iostools_gamepad_observer == nil)
			iostools_gamepad_observer = [[IOSToolsGamepadObserver alloc] init];

		[GCController startWirelessControllerDiscoveryWithCompletionHandler:nil];
	});
}

void iostools_gamepad_stop_monitoring(void)
{
	iostools_main(^{
		[GCController stopWirelessControllerDiscovery];
		iostools_gamepad_observer = nil;
	});
}

bool iostools_gamepad_set_player_index(int index, int player)
{
	GCController *controller = iostools_gamepad(index);

	if (controller == nil)
		return false;

	controller.playerIndex = (player < 0 || player > 3) ? GCControllerPlayerIndexUnset : (GCControllerPlayerIndex)player;
	return true;
}

bool iostools_gamepad_set_light(int index, double red, double green, double blue)
{
	if (@available(iOS 14.0, *))
	{
		GCController *controller = iostools_gamepad(index);

		if (controller == nil || controller.light == nil)
			return false;

		controller.light.color = [[GCColor alloc] initWithRed:(float)red green:(float)green blue:(float)blue];
		return true;
	}

	return false;
}

bool iostools_gamepad_vibrate(int index, double intensity, double sharpness, double duration)
{
	if (@available(iOS 14.0, *))
	{
		GCController *controller = iostools_gamepad(index);

		if (controller == nil || controller.haptics == nil)
			return false;

		if (iostools_gamepad_engines == nil)
			iostools_gamepad_engines = [NSMutableDictionary dictionary];

		CHHapticEngine *engine = iostools_gamepad_engines[@(index)];

		if (engine == nil)
		{
			engine = [controller.haptics createEngineWithLocality:GCHapticsLocalityDefault];

			if (engine == nil)
				return false;

			engine.playsHapticsOnly = YES;
			iostools_gamepad_engines[@(index)] = engine;
		}

		NSError *error = nil;

		if (![engine startAndReturnError:&error])
			return false;

		float level = (float)fmin(fmax(intensity, 0), 1);
		float sharp = (float)fmin(fmax(sharpness, 0), 1);
		CHHapticEvent *event = [[CHHapticEvent alloc] initWithEventType:CHHapticEventTypeHapticContinuous parameters:@[
			[[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticIntensity value:level],
			[[CHHapticEventParameter alloc] initWithParameterID:CHHapticEventParameterIDHapticSharpness value:sharp]
		] relativeTime:0 duration:fmax(0.01, duration)];

		CHHapticPattern *pattern = [[CHHapticPattern alloc] initWithEvents:@[event] parameters:@[] error:&error];

		if (pattern == nil)
			return false;

		id<CHHapticPatternPlayer> player = [engine createPlayerWithPattern:pattern error:&error];
		return player != nil && [player startAtTime:CHHapticTimeImmediate error:&error];
	}

	return false;
}

void iostools_gamepad_stop_vibration(int index)
{
	if (@available(iOS 14.0, *))
	{
		CHHapticEngine *engine = iostools_gamepad_engines[@(index)];

		if (engine != nil)
		{
			[engine stopWithCompletionHandler:nil];
			[iostools_gamepad_engines removeObjectForKey:@(index)];
		}
	}
}
