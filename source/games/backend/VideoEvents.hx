package games.backend;

typedef VideoEventOptions =
{
	var mode:String;
	var volume:Float;
	var loop:Bool;
	var skip:Bool;
}

/**
 * Shared parsing for chart events that play videos.
 *
 * Event names are matched loosely so charts written for different Psych forks
 * ("Play Video", "PlayVideo", "playVideo", "Bg Video", ...) behave the same.
 */
class VideoEvents
{
	public static inline var OVERLAY:String = 'overlay';
	public static inline var BACKGROUND:String = 'background';

	public static function normalizeEventName(name:String):String
	{
		if (name == null)
			return '';
		return name.toLowerCase().replace(' ', '').replace('\t', '').replace('_', '').replace('-', '');
	}

	/**
	 * Returns `overlay` for full-screen video events, `background` for videos
	 * played behind the characters, or `null` when the event is not a video event.
	 */
	public static function eventMode(eventName:String):Null<String>
	{
		return switch (normalizeEventName(eventName))
		{
			case 'playvideo', 'videoplay', 'playvideoevent', 'playfullscreenvideo', 'video', 'startvideo', 'playcutscene', 'playmovie':
				OVERLAY;
			case 'bgvideo', 'backgroundvideo', 'videobg', 'videobackground', 'playbgvideo', 'bgvideoplay':
				BACKGROUND;
			default:
				null;
		}
	}

	public static function isStopEvent(eventName:String):Bool
	{
		return switch (normalizeEventName(eventName))
		{
			case 'stopvideo', 'videostop', 'endvideo', 'hidevideo':
				true;
			default:
				false;
		}
	}

	/**
	 * Parses Value 2 of a video event.
	 *
	 * A plain number is the volume (0-1). Otherwise comma, semicolon, pipe or
	 * space separated options are accepted:
	 *   bg / background / behind / underhud  -> behind the characters
	 *   hud / overlay / front / over / cover  -> over the HUD
	 *   true / yes / on                       -> over the HUD
	 *   false / no / off                      -> behind the characters
	 *   loop / once, skip / noskip, mute, volume=0.5
	 */
	public static function parse(eventName:String, value2:String):VideoEventOptions
	{
		var options:VideoEventOptions = {
			mode: eventMode(eventName) == BACKGROUND ? BACKGROUND : OVERLAY,
			volume: 1.0,
			loop: false,
			skip: false
		};

		if (value2 == null)
			return options;

		var text:String = value2.trim();
		if (text.length == 0)
			return options;

		// Legacy scripts often store the volume directly in Value 2.
		var numeric:Float = Std.parseFloat(text);
		if (!Math.isNaN(numeric) && !text.contains(' ') && !text.contains(','))
		{
			options.volume = clamp01(numeric);
			return options;
		}

		var normalized:String = text.toLowerCase().replace(';', ',').replace('|', ',').replace('\n', ',');
		for (part in normalized.split(','))
		{
			for (token in part.trim().split(' '))
			{
				if (token.length == 0)
					continue;

				switch (token)
				{
					case 'bg', 'background', 'behind', 'behindhud', 'underhud', 'under':
						options.mode = BACKGROUND;
					case 'hud', 'front', 'over', 'overlay', 'top', 'overhud', 'cover', 'fullscreen':
						options.mode = OVERLAY;
					case 'loop', 'repeat', 'looping':
						options.loop = true;
					case 'noloop', 'once', 'norepeat':
						options.loop = false;
					case 'skip', 'skippable':
						options.skip = true;
					case 'noskip', 'unskippable':
						options.skip = false;
					case 'mute', 'muted', 'silent':
						options.volume = 0;
					case 'true', 'yes', 'on':
						options.mode = OVERLAY;
					case 'false', 'no', 'off':
						options.mode = BACKGROUND;
					default:
						if (token.startsWith('volume=') || token.startsWith('vol=') || token.startsWith('v='))
						{
							var volume:Float = Std.parseFloat(token.substr(token.indexOf('=') + 1));
							if (!Math.isNaN(volume))
								options.volume = clamp01(volume);
						}
						else
						{
							var value:Float = Std.parseFloat(token);
							if (!Math.isNaN(value))
								options.volume = clamp01(value);
						}
				}
			}
		}

		return options;
	}

	static function clamp01(value:Float):Float
	{
		if (value < 0)
			return 0;
		if (value > 1)
			return 1;
		return value;
	}
}
