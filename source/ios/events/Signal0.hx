package ios.events;

class Signal0
{
	var listeners:Array<Void->Void> = [];

	public function new() {}

	public function add(listener:Void->Void):Void
	{
		if (listener != null && listeners.indexOf(listener) == -1)
			listeners.push(listener);
	}

	public function remove(listener:Void->Void):Void
		listeners.remove(listener);

	public function has(listener:Void->Void):Bool
		return listeners.indexOf(listener) != -1;

	public function clear():Void
		listeners = [];

	public function dispatch():Void
	{
		for (listener in listeners.copy())
			listener();
	}
}
