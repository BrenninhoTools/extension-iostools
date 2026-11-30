package ios.games;

enum abstract GameCenterView(Int) from Int to Int
{
	var DASHBOARD = 0;
	var LEADERBOARDS = 1;
	var ACHIEVEMENTS = 2;
	var PROFILE = 3;
}
