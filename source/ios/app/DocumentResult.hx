package ios.app;

typedef DocumentResult =
{
	var cancelled:Bool;
	var files:Array<PickedFile>;
	var error:String;
}
