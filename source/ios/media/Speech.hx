package ios.media;

#if ios
import haxe.Json;
import ios.internal.Native;
import ios.internal.Util;

class Speech
{
	public static var language:String = "";
	public static var rate:Float = 1.0;
	public static var pitch:Float = 1.0;
	public static var volume:Float = 1.0;

	public static var speaking(get, never):Bool;
	public static var paused(get, never):Bool;

	public static function speak(text:String, interrupt:Bool = true):Void
		Native.speechSpeak(Util.safe(text), Util.safe(language), rate, pitch, volume, interrupt);

	public static function stop(immediate:Bool = true):Void
		Native.speechStop(immediate);

	public static function pause():Void
		Native.speechPause();

	public static function resume():Void
		Native.speechResume();

	public static function getLanguages():Array<String>
	{
		try
		{
			var parsed:Dynamic = Json.parse(Util.str(Native.speechLanguages()));
			return parsed == null ? [] : cast parsed;
		}
		catch (e:Dynamic)
		{
			return [];
		}
	}

	static function get_speaking():Bool
		return Native.speechIsSpeaking();

	static function get_paused():Bool
		return Native.speechIsPaused();
}
#end
