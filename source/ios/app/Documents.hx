package ios.app;

#if ios
import haxe.Json;
import ios.events.Callback;
import ios.internal.Native;
import ios.internal.Util;

class Documents
{
	public static function pick(?types:Array<String>, multiple:Bool = false, ?destination:String, onComplete:DocumentResult->Void):Void
	{
		var id:Int = Callback.register(function(data:Dynamic):Void
		{
			if (onComplete != null)
				onComplete(result(data));
		});

		Native.documentsPick(id, Util.list(types), multiple, Util.safe(destination));
	}

	public static inline function pickOne(?types:Array<String>, ?destination:String, onPicked:Null<PickedFile>->Void):Void
		pick(types, false, destination, result -> onPicked(result.files.length > 0 ? result.files[0] : null));

	public static function export(files:Array<String>, ?onComplete:DocumentResult->Void):Void
	{
		var id:Int = Callback.register(onComplete == null ? null : function(data:Dynamic):Void
		{
			onComplete(result(data));
		});

		Native.documentsExport(id, Util.list(files));
	}

	public static function inbox():Array<String>
	{
		var raw:String = Util.str(Native.documentsInbox());
		var parsed:Dynamic = try Json.parse(raw) catch (e:Dynamic) null;
		return parsed == null ? [] : [for (item in (parsed : Array<Dynamic>)) Std.string(item)];
	}

	public static function clearInbox():Int
	{
		var removed:Int = 0;
		for (path in inbox())
		{
			try
			{
				if (sys.FileSystem.isDirectory(path))
					continue;
				sys.FileSystem.deleteFile(path);
				removed++;
			}
			catch (e:Dynamic) {}
		}
		return removed;
	}

	static function result(data:Dynamic):DocumentResult
	{
		var raw:Array<Dynamic> = Util.field(data, "files", []);
		return {
			cancelled: Util.field(data, "cancelled", false),
			files: [
				for (file in raw)
					{
						path: Util.field(file, "path", ""),
						name: Util.field(file, "name", ""),
						extension: Util.field(file, "extension", ""),
						size: Util.field(file, "size", -1.0)
					}
			],
			error: Util.field(data, "error", "")
		};
	}
}
#end
