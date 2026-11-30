package ios.hardware;

#if ios
import haxe.Json;
import ios.internal.Native;

class Haptic
{
	public static var supported(get, never):Bool;
	public static var advancedSupported(get, never):Bool;

	public static function tap(intensity:Float = 1.0, sharpness:Float = 0.5):Bool
		return Native.hapticTransient(intensity, sharpness);

	public static function rumble(duration:Float = 0.3, intensity:Float = 1.0, sharpness:Float = 0.5):Bool
		return Native.hapticContinuous(intensity, sharpness, duration);

	public static function pattern(events:Array<HapticEvent>):Bool
		return Native.hapticPattern(Json.stringify(events == null ? [] : events));

	public static function heartbeat(beats:Int = 2, interval:Float = 0.8):Bool
	{
		var events:Array<HapticEvent> = [];

		for (i in 0...beats)
		{
			events.push({time: i * interval, intensity: 1.0, sharpness: 0.3});
			events.push({time: i * interval + 0.15, intensity: 0.6, sharpness: 0.2});
		}

		return pattern(events);
	}

	public static function stop():Void
		Native.hapticStop();

	public static function impact(style:ImpactStyle = MEDIUM, intensity:Float = 1.0):Void
		Native.hapticImpact(style, intensity);

	public static function notification(type:NotificationFeedback = SUCCESS):Void
		Native.hapticNotification(type);

	public static function selection():Void
		Native.hapticSelection();

	public static function vibrate():Void
		Native.hapticVibrate();

	static function get_supported():Bool
		return Native.hapticSupported();

	static function get_advancedSupported():Bool
		return Native.hapticAdvancedSupported();
}
#end
