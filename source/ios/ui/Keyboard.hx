package ios.ui;

#if ios
import ios.events.Callback;
import ios.events.Signal;
import ios.internal.Native;
import ios.internal.Util;

class Keyboard
{
	public static var visible(get, never):Bool;
	public static var height(get, never):Float;

	public static var onChange(default, null):Signal<Bool> = new Signal<Bool>();

	static var listening:Bool = false;

	public static function startMonitoring():Void
	{
		if (!listening)
		{
			listening = true;
			Callback.addListener(function(event:String, data:Dynamic):Void
			{
				if (event == "keyboard")
					onChange.dispatch(Util.field(data, "visible", false));
			});
		}

		Native.keyboardStartMonitoring();
	}

	public static function stopMonitoring():Void
		Native.keyboardStopMonitoring();

	public static function dismiss():Void
		Native.keyboardDismiss();

	static function get_visible():Bool
		return Native.keyboardIsVisible();

	static function get_height():Float
		return Native.keyboardHeight();
}
#end
