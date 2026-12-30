package general.objects;

#if (VIDEOS_ALLOWED && hxvlc)
import lime.app.Event;

/**
 * Compatibility shim for Psych 0.7.x scripts written against hxCodec's
 * `FlxVideo.onTextureSetup`. The hxvlc-backed hxCodec wrapper exposes
 * `onFormatSetup` instead, so mirror it under the old name.
 */
class HxCodecVideoCompat extends hxcodec.flixel.FlxVideo
{
	public var onTextureSetup(default, null):Event<Void->Void> = new Event<Void->Void>();

	public function new(width:Float = 320, height:Float = 240, autoScale:Bool = true)
	{
		super(width, height, autoScale);
		onFormatSetup.add(function():Void
		{
			onTextureSetup.dispatch();
		});
	}
}
#end
