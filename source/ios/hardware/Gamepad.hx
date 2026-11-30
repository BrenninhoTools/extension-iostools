package ios.hardware;

#if ios
import haxe.Json;
import ios.events.Callback;
import ios.events.Signal;
import ios.hardware.GamepadInfo;
import ios.internal.Native;
import ios.internal.Util;

class Gamepad
{
	public static var onConnect(default, null):Signal<GamepadInfo> = new Signal<GamepadInfo>();
	public static var onDisconnect(default, null):Signal<String> = new Signal<String>();

	public static var count(get, never):Int;
	public static var connected(get, never):Bool;
	public static var monitoring(default, null):Bool = false;

	static var listening:Bool = false;

	public static function list():Array<GamepadInfo>
	{
		var result:Null<Array<GamepadInfo>> = parse(Util.str(Native.gamepadList()));
		return result == null ? [] : result;
	}

	public static function get(index:Int):Null<GamepadInfo>
		return parse(Util.str(Native.gamepadGet(index)));

	public static function startMonitoring():Void
	{
		if (!listening)
		{
			listening = true;
			Callback.addListener(onEvent);
		}

		monitoring = true;
		Native.gamepadStartMonitoring();
	}

	public static function stopMonitoring():Void
	{
		monitoring = false;
		Native.gamepadStopMonitoring();
	}

	public static function setPlayerIndex(index:Int, player:Int):Bool
		return Native.gamepadSetPlayerIndex(index, player);

	public static function setLightColor(index:Int, color:Int):Bool
		return Native.gamepadSetLight(index, ((color >> 16) & 0xFF) / 255, ((color >> 8) & 0xFF) / 255, (color & 0xFF) / 255);

	public static function vibrate(index:Int, duration:Float = 0.2, intensity:Float = 1, sharpness:Float = 0.5):Bool
		return Native.gamepadVibrate(index, intensity, sharpness, duration);

	public static function stopVibration(index:Int):Void
		Native.gamepadStopVibration(index);

	static function onEvent(event:String, data:Dynamic):Void
	{
		switch (event)
		{
			case "gamepad_connected":
				onConnect.dispatch(cast data);
			case "gamepad_disconnected":
				onDisconnect.dispatch(Util.field(data, "name", ""));
			default:
		}
	}

	static function parse(content:String):Dynamic
	{
		if (content == null || content.length == 0)
			return null;

		try
		{
			return Json.parse(content);
		}
		catch (e:Dynamic)
		{
			return null;
		}
	}

	static function get_count():Int
		return Native.gamepadCount();

	static function get_connected():Bool
		return Native.gamepadCount() > 0;
}
#end
