package ios.security;

#if ios
import ios.events.Callback;
import ios.internal.Native;
import ios.internal.Util;

class Biometrics
{
	public static var type(get, never):BiometryType;
	public static var available(get, never):Bool;
	public static var deviceSecure(get, never):Bool;

	public static function authenticate(reason:String, onResult:BiometricResult->Void, allowPasscode:Bool = true, ?fallbackTitle:String):Void
	{
		var id:Int = Callback.register(function(data:Dynamic):Void
		{
			if (onResult == null)
				return;

			onResult({
				success: Util.field(data, "success", false),
				error: Util.field(data, "error", ""),
				message: Util.field(data, "message", "")
			});
		});

		Native.biometricsAuthenticate(id, Util.safe(reason), Util.safe(fallbackTitle), allowPasscode);
	}

	static function get_type():BiometryType
		return Native.biometricsType();

	static function get_available():Bool
		return Native.biometricsAvailable();

	static function get_deviceSecure():Bool
		return Native.biometricsDeviceSecure();
}
#end
