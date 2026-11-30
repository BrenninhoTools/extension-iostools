package ios.security;

#if ios
import haxe.Json;
import ios.internal.Native;
import ios.internal.Util;

class Keychain
{
	public static function set(key:String, value:String, syncable:Bool = false):Bool
		return Native.keychainSet(Util.safe(key), Util.safe(value), syncable);

	public static function get(key:String, ?fallback:String):Null<String>
	{
		if (!has(key))
			return fallback;

		return Util.str(Native.keychainGet(Util.safe(key)));
	}

	public static function has(key:String):Bool
		return Native.keychainHas(Util.safe(key));

	public static function remove(key:String):Bool
		return Native.keychainRemove(Util.safe(key));

	public static function keys():Array<String>
	{
		try
		{
			var result:Null<Array<String>> = Json.parse(Util.str(Native.keychainKeys()));
			return result == null ? [] : result;
		}
		catch (e:Dynamic)
		{
			return [];
		}
	}

	public static function clear():Bool
		return Native.keychainClear();

	public static function setObject(key:String, value:Dynamic, syncable:Bool = false):Bool
		return set(key, Json.stringify(value), syncable);

	public static function getObject(key:String, ?fallback:Dynamic):Dynamic
	{
		var raw:Null<String> = get(key);

		if (raw == null)
			return fallback;

		try
		{
			return Json.parse(raw);
		}
		catch (e:Dynamic)
		{
			return fallback;
		}
	}
}
#end
