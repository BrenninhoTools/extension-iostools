package ios.app;

#if ios
import ios.events.Callback;
import ios.events.RequestResult;
import ios.internal.Native;
import ios.internal.Util;

class App
{
	public static var bundleId(get, never):String;
	public static var version(get, never):String;
	public static var build(get, never):String;
	public static var displayName(get, never):String;
	public static var state(get, never):AppState;
	public static var badge(get, set):Int;
	public static var supportsAlternateIcons(get, never):Bool;
	public static var alternateIcon(get, never):String;
	public static var isTestFlight(get, never):Bool;

	public static function setAlternateIcon(?name:String, ?onResult:RequestResult->Void):Void
	{
		var id:Int = Callback.register(onResult == null ? null : function(data:Dynamic):Void
		{
			onResult({
				success: Util.field(data, "success", false),
				error: Util.field(data, "error", "")
			});
		});

		Native.appSetAlternateIcon(id, Util.safe(name));
	}

	public static function openAppStore(appId:String):Bool
		return Native.appOpenAppStore(Util.safe(appId));

	public static function openURL(url:String):Bool
		return Native.appOpenURL(Util.safe(url));

	public static function canOpenURL(url:String):Bool
		return Native.appCanOpenURL(Util.safe(url));

	public static function openSettings():Bool
		return Native.appOpenSettings();

	public static function requestReview():Void
		Native.appRequestReview();

	public static var backgroundTimeRemaining(get, never):Float;

	public static function beginBackgroundTask(name:String = "iostools"):Int
		return Native.appBeginBackgroundTask(Util.safe(name));

	public static function endBackgroundTask(taskId:Int):Void
	{
		if (taskId > 0)
			Native.appEndBackgroundTask(taskId);
	}

	public static function runInBackground(name:String, work:Void->Void):Void
	{
		var taskId:Int = beginBackgroundTask(name);

		try
		{
			work();
		}
		catch (e:Dynamic)
		{
			endBackgroundTask(taskId);
			throw e;
		}

		endBackgroundTask(taskId);
	}

	static function get_backgroundTimeRemaining():Float
		return Native.appBackgroundTimeRemaining();

	static function get_bundleId():String
		return Util.str(Native.appBundleId());

	static function get_version():String
		return Util.str(Native.appVersion());

	static function get_build():String
		return Util.str(Native.appBuild());

	static function get_displayName():String
		return Util.str(Native.appDisplayName());

	static function get_state():AppState
		return Native.appState();

	static function get_supportsAlternateIcons():Bool
		return Native.appSupportsAlternateIcons();

	static function get_alternateIcon():String
		return Util.str(Native.appAlternateIcon());

	static function get_isTestFlight():Bool
		return Native.appIsTestFlight();

	static function get_badge():Int
		return Native.appGetBadge();

	static function set_badge(value:Int):Int
	{
		Native.appSetBadge(value);
		return value;
	}
}
#end
