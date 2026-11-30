package ios.device;

#if ios
import ios.events.Callback;
import ios.events.Signal;
import ios.internal.Native;
import ios.internal.Util;

class Accessibility
{
	public static var onChange(default, null):Signal<String> = new Signal<String>();

	public static var voiceOver(get, never):Bool;
	public static var switchControl(get, never):Bool;
	public static var reduceMotion(get, never):Bool;
	public static var reduceTransparency(get, never):Bool;
	public static var boldText(get, never):Bool;
	public static var darkerColors(get, never):Bool;
	public static var invertColors(get, never):Bool;
	public static var grayscale(get, never):Bool;
	public static var monoAudio(get, never):Bool;
	public static var closedCaptions(get, never):Bool;
	public static var differentiateWithoutColor(get, never):Bool;
	public static var preferCrossFade(get, never):Bool;
	public static var fontScale(get, never):Float;
	public static var contentSize(get, never):String;
	public static var darkMode(get, never):Bool;

	static var listening:Bool = false;

	public static function announce(text:String):Void
		Native.accessibilityAnnounce(Util.safe(text));

	public static function startMonitoring():Void
	{
		if (!listening)
		{
			listening = true;
			Callback.addListener(function(event:String, data:Dynamic):Void
			{
				if (event == "accessibility")
					onChange.dispatch(Util.field(data, "name", ""));
			});
		}

		Native.accessibilityStartMonitoring();
	}

	public static function stopMonitoring():Void
		Native.accessibilityStopMonitoring();

	static function get_voiceOver():Bool
		return Native.accessibilityVoiceOver();

	static function get_switchControl():Bool
		return Native.accessibilitySwitchControl();

	static function get_reduceMotion():Bool
		return Native.accessibilityReduceMotion();

	static function get_reduceTransparency():Bool
		return Native.accessibilityReduceTransparency();

	static function get_boldText():Bool
		return Native.accessibilityBoldText();

	static function get_darkerColors():Bool
		return Native.accessibilityDarkerColors();

	static function get_invertColors():Bool
		return Native.accessibilityInvertColors();

	static function get_grayscale():Bool
		return Native.accessibilityGrayscale();

	static function get_monoAudio():Bool
		return Native.accessibilityMonoAudio();

	static function get_closedCaptions():Bool
		return Native.accessibilityClosedCaptions();

	static function get_differentiateWithoutColor():Bool
		return Native.accessibilityDifferentiateWithoutColor();

	static function get_preferCrossFade():Bool
		return Native.accessibilityPreferCrossFade();

	static function get_fontScale():Float
		return Native.accessibilityFontScale();

	static function get_contentSize():String
		return Util.str(Native.accessibilityContentSize());

	static function get_darkMode():Bool
		return Native.accessibilityDarkMode();
}
#end
