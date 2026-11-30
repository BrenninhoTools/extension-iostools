package ios.hardware;

typedef HapticEvent =
{
	var time:Float;
	@:optional var continuous:Bool;
	@:optional var intensity:Float;
	@:optional var sharpness:Float;
	@:optional var duration:Float;
}
