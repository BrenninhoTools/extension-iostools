package ios.security;

enum abstract BiometryType(Int) from Int to Int
{
	var NONE = 0;
	var TOUCH_ID = 1;
	var FACE_ID = 2;
	var OPTIC_ID = 3;
}
