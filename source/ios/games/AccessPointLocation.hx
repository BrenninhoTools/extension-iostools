package ios.games;

enum abstract AccessPointLocation(Int) from Int to Int
{
	var TOP_LEADING = 0;
	var TOP_TRAILING = 1;
	var BOTTOM_LEADING = 2;
	var BOTTOM_TRAILING = 3;
}
