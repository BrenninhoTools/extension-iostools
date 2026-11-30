package ios.hardware;

#if ios
import ios.internal.Native;

class Flashlight
{
	public static var available(get, never):Bool;
	public static var enabled(get, set):Bool;
	public static var level(get, never):Float;

	public static function turnOn(level:Float = 1.0):Bool
		return Native.flashlightSet(true, level);

	public static function turnOff():Bool
		return Native.flashlightSet(false, 0);

	public static function toggle():Bool
		return enabled ? turnOff() : turnOn();

	static function get_available():Bool
		return Native.flashlightAvailable();

	static function get_enabled():Bool
		return Native.flashlightIsOn();

	static function set_enabled(value:Bool):Bool
	{
		Native.flashlightSet(value, 1.0);
		return value;
	}

	static function get_level():Float
		return Native.flashlightLevel();
}
#end
