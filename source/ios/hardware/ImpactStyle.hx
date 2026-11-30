package ios.hardware;

enum abstract ImpactStyle(Int) from Int to Int
{
	var LIGHT = 0;
	var MEDIUM = 1;
	var HEAVY = 2;
	var SOFT = 3;
	var RIGID = 4;
}
