package substates;

import games.backend.MultiplayerCharacters;
import games.backend.MultiplayerCharacters.MultiplayerCharacterEntry;
import games.objects.HealthIcon;
import states.freeplayState.FreeplayState;

class MultiplayerCharacterSubstate extends MusicBeatSubstate
{
	private var curSelected:Int = 0;
	private var grpOptions:FlxTypedGroup<Alphabet>;
	private var names:Array<String> = [];
	private var icons:Array<HealthIcon> = [];

	public function new()
	{
		super();

		var bg:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		bg.alpha = 0.6;
		add(bg);

		var title:FlxText = new FlxText(0, 60, FlxG.width, Language.getPhrase('multiplayerPickerTitle', 'Choose your Player Character'), 32);
		title.setFormat(Paths.font(Language.get('fontName', 'main') + '.ttf'), 32, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		title.borderSize = 2;
		title.antialiasing = ClientPrefs.data.antialiasing;
		add(title);

		grpOptions = new FlxTypedGroup<Alphabet>();
		add(grpOptions);

		MultiplayerCharacters.loadSaved();
		names.push('');
		var entries:Array<MultiplayerCharacterEntry> = [];
		for (entry in MultiplayerCharacters.getList(true))
		{
			names.push(entry.name);
			entries.push(entry);
		}

		var selectedLower:String = MultiplayerCharacters.selected == null ? '' : MultiplayerCharacters.selected.toLowerCase();
		for (i in 0...names.length)
		{
			if (names[i].toLowerCase() == selectedLower)
			{
				curSelected = i;
				break;
			}
		}

		for (i in 0...names.length)
		{
			var optionText:Alphabet = new Alphabet(200, 360, names[i].length > 0 ? names[i] : 'Default', true);
			optionText.isMenuItem = true;
			optionText.setScale(0.8);
			optionText.targetY = i - curSelected;
			grpOptions.add(optionText);

			var icon:HealthIcon = null;
			if (i == 0)
				icon = new HealthIcon('bf');
			else
			{
				var entry:MultiplayerCharacterEntry = entries[i - 1];
				var data:Dynamic = MultiplayerCharacters.getEntryData(entry, false);
				var iconName:String = (data != null && data.healthicon != null) ? '' + data.healthicon : 'face';
				icon = new HealthIcon(iconName);
				if (entry.iconPath != null)
					icon.setCustomIcon(entry.iconPath, iconName);
			}
			if (icon != null)
			{
				icon.setGraphicSize(0, 64);
				icon.updateHitbox();
				icons.push(icon);
				add(icon);
			}
		}

		if (names.length <= 1)
		{
			var hint:FlxText = new FlxText(0, 560, FlxG.width, Language.getPhrase('multiplayerPickerEmpty',
				'No characters found. Put folders in mods/multiplayer/characters/<name>/ (character.png, character.xml, healthicon.png, left.json, right.json).'), 18);
			hint.setFormat(Paths.font(Language.get('fontName', 'main') + '.ttf'), 18, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
			hint.borderSize = 2;
			hint.antialiasing = ClientPrefs.data.antialiasing;
			add(hint);
		}

		var controlsHint:FlxText = new FlxText(0, FlxG.height - 60, FlxG.width,
			Language.getPhrase('multiplayerPickerHint', 'UP/DOWN: select   ACCEPT: choose   BACK: close'), 18);
		controlsHint.setFormat(Paths.font(Language.get('fontName', 'main') + '.ttf'), 18, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		controlsHint.borderSize = 2;
		controlsHint.antialiasing = ClientPrefs.data.antialiasing;
		add(controlsHint);

		addVirtualPad(UP_DOWN, A_B);
		addVirtualPadCamera(false);
		virtualPad.y -= FlxG.height * 0.1;

		changeSelection(0);
		cameras = [FlxG.cameras.list[FlxG.cameras.list.length - 1]];
	}

	var nextAccept:Int = 5;

	override function update(elapsed:Float)
	{
		if (controls.BACK)
		{
			FlxG.sound.play(Paths.sound('cancelMenu'));
			close();
			return;
		}

		if (nextAccept > 0)
			nextAccept -= 1;
		else
		{
			if (controls.UI_UP_P)
				changeSelection(-1);
			if (controls.UI_DOWN_P)
				changeSelection(1);

			if (controls.ACCEPT)
			{
				applySelection();
				return;
			}
		}
		super.update(elapsed);
		updateIcons();
	}

	function updateIcons():Void
	{
		for (i in 0...icons.length)
		{
			if (i >= grpOptions.members.length)
				break;
			final item:Alphabet = grpOptions.members[i];
			final icon:HealthIcon = icons[i];
			icon.setPosition(item.x - icon.width - 16, item.y + 4);
			icon.alpha = item.alpha;
		}
	}

	function changeSelection(change:Int = 0):Void
	{
		if (names.length > 1)
		{
			curSelected = FlxMath.wrap(curSelected + change, 0, names.length - 1);
			FlxG.sound.play(Paths.sound('scrollMenu'));
		}

		var bullShit:Int = 0;
		for (item in grpOptions.members)
		{
			item.targetY = bullShit - curSelected;
			bullShit++;
			item.alpha = item.targetY == 0 ? 1 : 0.6;
		}
		updateIcons();
	}

	function applySelection():Void
	{
		if (names.length == 0)
			return;

		MultiplayerCharacters.setSelected(names[curSelected]);
		FlxG.sound.play(Paths.sound('confirmMenu'));
		if (FreeplayState.instance != null)
			FreeplayState.instance.refreshMultiplayerText();
		close();
	}
}
