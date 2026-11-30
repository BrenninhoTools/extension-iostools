package ios.events;

class Signal<T>
{
	var listeners:Array<T->Void> = [];

	public function new() {}

	public function add(listener:T->Void):Void
	{
		if (listener != null && listeners.indexOf(listener) == -1)
			listeners.push(listener);
	}

	public function remove(listener:T->Void):Void
		listeners.remove(listener);

	public function has(listener:T->Void):Bool
		return listeners.indexOf(listener) != -1;

	public function clear():Void
		listeners = [];

	public function dispatch(value:T):Void
	{
		for (listener in listeners.copy())
			listener(value);
	}
}
