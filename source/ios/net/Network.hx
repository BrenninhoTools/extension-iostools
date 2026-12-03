package ios.net;

#if ios
import ios.events.Callback;
import ios.events.Signal;
import ios.internal.Native;
import ios.internal.Util;

class Network
{
	public static var isConnected(get, never):Bool;
	public static var type(get, never):NetworkType;
	public static var isExpensive(get, never):Bool;
	public static var isConstrained(get, never):Bool;

	public static var onChange(default, null):Signal<Bool> = new Signal<Bool>();

	static var listening:Bool = false;

	public static function start():Void
	{
		Callback.init();
		if (!listening)
		{
			listening = true;
			Callback.addListener(function(event:String, data:Dynamic):Void
			{
				if (event == "network")
					onChange.dispatch(Util.field(data, "connected", false));
			});
		}
		Native.networkStart();
	}

	public static function stop():Void
		Native.networkStop();

	static function get_isConnected():Bool
		return Native.networkIsConnected();

	static function get_type():NetworkType
		return Native.networkType();

	static function get_isExpensive():Bool
		return Native.networkIsExpensive();

	static function get_isConstrained():Bool
		return Native.networkIsConstrained();
}
#end
