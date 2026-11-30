package ios.games;

#if ios
import ios.events.Callback;
import ios.events.RequestResult;
import ios.events.Signal0;
import ios.internal.Native;
import ios.internal.Util;

class GameCenter
{
	public static var onClose(default, null):Signal0 = new Signal0();

	public static var authenticated(get, never):Bool;
	public static var underage(get, never):Bool;
	public static var playerName(get, never):String;
	public static var playerAlias(get, never):String;
	public static var playerId(get, never):String;
	public static var teamPlayerId(get, never):String;

	static var listening:Bool = false;

	public static function authenticate(?onResult:RequestResult->Void):Void
	{
		listen();
		Native.gameCenterAuthenticate(request(onResult));
	}

	public static function submitScore(leaderboard:String, score:Float, ?onResult:RequestResult->Void, context:Float = 0):Void
		Native.gameCenterSubmitScore(request(onResult), Util.safe(leaderboard), score, context);

	public static function reportAchievement(identifier:String, percent:Float = 100, ?onResult:RequestResult->Void, showBanner:Bool = true):Void
		Native.gameCenterReportAchievement(request(onResult), Util.safe(identifier), percent, showBanner);

	public static function unlockAchievement(identifier:String, ?onResult:RequestResult->Void):Void
		reportAchievement(identifier, 100, onResult, true);

	public static function resetAchievements(?onResult:RequestResult->Void):Void
		Native.gameCenterResetAchievements(request(onResult));

	public static function show(view:GameCenterView = DASHBOARD, ?leaderboard:String):Void
	{
		listen();
		Native.gameCenterShow(view, Util.safe(leaderboard));
	}

	public static function showLeaderboard(?leaderboard:String):Void
		show(LEADERBOARDS, leaderboard);

	public static function showAchievements():Void
		show(ACHIEVEMENTS);

	public static function setAccessPoint(visible:Bool, location:AccessPointLocation = TOP_LEADING):Void
		Native.gameCenterSetAccessPoint(visible, location);

	static function request(onResult:Null<RequestResult->Void>):Int
	{
		return Callback.register(onResult == null ? null : function(data:Dynamic):Void
		{
			onResult({
				success: Util.field(data, "success", false),
				error: Util.field(data, "error", "")
			});
		});
	}

	static function listen():Void
	{
		if (listening)
			return;

		listening = true;
		Callback.addListener(function(event:String, data:Dynamic):Void
		{
			if (event == "game_center_closed")
				onClose.dispatch();
		});
	}

	static function get_authenticated():Bool
		return Native.gameCenterIsAuthenticated();

	static function get_underage():Bool
		return Native.gameCenterIsUnderage();

	static function get_playerName():String
		return Util.str(Native.gameCenterPlayerName());

	static function get_playerAlias():String
		return Util.str(Native.gameCenterPlayerAlias());

	static function get_playerId():String
		return Util.str(Native.gameCenterPlayerId());

	static function get_teamPlayerId():String
		return Util.str(Native.gameCenterTeamPlayerId());
}
#end
