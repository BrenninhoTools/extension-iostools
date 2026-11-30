package ios.hardware;

typedef GamepadBattery =
{
	var present:Bool;
	var level:Int;
	var status:String;
}

typedef GamepadInfo =
{
	var index:Int;
	var name:String;
	var category:String;
	var profile:String;
	var playerIndex:Int;
	var attached:Bool;
	var haptics:Bool;
	var light:Bool;
	var battery:GamepadBattery;
}
