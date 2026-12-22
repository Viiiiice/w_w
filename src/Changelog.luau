return {
	{
		Version = "2.6.0",
		Date = "2026-12-21",
		Changes = {
			"New Players tab: pick anyone in the server to see their name, display name, user ID and distance",
			"Mark players as allies, copy their name or user ID, or add an ally by username even when they are not in the server. Allies are remembered across servers",
			"Allies get their own ESP color, and can be hidden from ESP",
			"Auto react skips attacks from allies",
			"Optional notification when an ally joins or leaves"
		}
	},
	{
		Version = "2.5.0",
		Date = "2026-12-21",
		Changes = {
			"New Auto farm tab: auto train and auto fish",
			"Auto train: plays the bar minigame, and Keep training starts, pays for and plays the next set at the station you stand next to",
			"Auto train picks the difficulty and rounds you set, and never goes below the yen you want to keep",
			"Auto fish: casts at the perfect spot, clicks the shakes, reels in and casts again",
			"Markers fix themselves: when hits get through, the marker moves to when they really land, even one you set by hand. Undo it under Saved reactions",
			"Motion guesses are corrected per weapon from real hits, so two hits from one weapon fix the guesses for all its swings",
			"Attacks it already learned from matching hits keep working when their group isn't ticked in React to",
			"Moves that go through parries are learned as a dash"
		}
	},
	{
		Version = "2.4.0",
		Date = "2026-12-21",
		Changes = {
			"Hitbox view draws see-through boxes with an outline, and gets brighter when the hit lands",
			"Hitbox view can show your own moves, show through walls, and switch between a box and the ball the game really checks",
			"Preview: drag a hitbox to move it, drag its handles to move or resize it, or type exact numbers",
			"Preview: + Parry, + Dash and + Hitbox buttons add one at the playhead, and double-clicking the timeline adds one there",
			"Preview: drag markers and hitboxes along the timeline, nudge them with the arrow keys, Delete removes them",
			"Preview: hitbox presets, and right-click a hitbox for its menu",
			"Every combat swing and component is in the animation lists from the start, with filters for combat, components and NPCs",
			"React to: only checks combat swings, components and NPC attacks unless you tick more. Markers you set by hand always work",
			"Say why it failed: a notification tells you why a parry or dash didn't stop a hit",
			"Charged Strike goes through parries, so it dashes instead",
			"Block input says what it does"
		}
	},
	{
		Version = "2.3.0",
		Date = "2026-12-21",
		Changes = {
			"New Reactions tab: Learn from damage, Guess from motion and Saved reactions, with a search and a filter by where the timing came from",
			"Auto react is grouped into When to react, Timing, Attack blocking, Keys, Hitboxes and Hitbox view",
			"Animations: the list and its search sit together, with Logging and Export on their own",
			"Home shows a live status, the game's name and the menu key you actually use",
			"New tab icons: house, shield, stopwatch, film strip and an eye for Visuals",
			"Reactions, logged animations and NPC names are saved right away when you teleport or unload",
			"Parry and Dash keys accept lowercase and numbers, and a typo keeps the old key",
			"The menu key can't be cleared anymore, so you can't lock yourself out",
			"Configs remember where you dragged the watermark, and autoload only takes a config that exists",
			"Dropdowns open upwards near the bottom of the screen and say when they're empty",
			"Unloading stops an animation you were playing on yourself"
		}
	},
	{
		Version = "2.2.5",
		Date = "2026-12-20",
		Changes = {
			"ESP: pick which NPCs show (Which NPCs: All, Only picked, Hide picked)",
			"The NPC list fills with every NPC name you come across and is remembered between sessions"
		}
	},
	{
		Version = "2.2.4",
		Date = "2026-12-20",
		Changes = {
			"Animations tab: Guess markers from motion reads each logged attack's swing and adds a parry marker (dodge for heavy and grab moves)",
			"Guesses never touch animations that already have markers, and matching hits from Learn replace them",
			"Preview: right-click the timeline to guess one animation, a Guess filter, and a band showing the swing",
			"Auto react: React to motion guesses setting",
			"Preview markers now show up when an animation loads slowly"
		}
	},
	{
		Version = "2.2.3",
		Date = "2026-12-20",
		Changes = {
			"Auto react: new setting blocks your M1 and right click while a parry is about to go out (skill keys 1-0 optional)",
			"Learn only counts a hit from an attacker facing you whose animation is still playing, and skips it when two attackers are equally close",
			"Learned timings use the hits that agree and wait for 2 matching hits before reacting (setting)",
			"Preview shows where hits landed on the timeline and warns when a parry marker sits after them",
			"Default window is taller so the new Auto react settings fit without scrolling"
		}
	},
	{
		Version = "2.2.2",
		Date = "2026-12-20",
		Changes = {
			"ESP: Limb health shows a demon's four limb health bars (arms on top, legs below)",
			"Removed the limb break numbers it showed before"
		}
	},
	{
		Version = "2.2.1",
		Date = "2026-12-20",
		Changes = {
			"ESP: limb break option shows each player's limb break meter",
			"Tab icons are drawn at their real size again, so they stay sharp",
			"Taller default window and groupboxes squeeze less, so Auto react boxes start bigger",
			"Removed the Combat events log and hitbox recording (game move data covers hitboxes)"
		}
	},
	{
		Version = "2.2.0",
		Date = "2026-12-20",
		Changes = {
			"ESP boxes (full or corners), box fill, box health bar and tracers",
			"Players and NPCs have separate ESP settings and show toggles",
			"ESP preview of how a player or NPC will look",
			"Search under the tabs: jumps to a setting and flashes it",
			"Tabs fill the column, icons scale with the tab count",
			"Gamesense scrollbars inside groupboxes with clickable arrows"
		}
	},
	{
		Version = "2.1.1",
		Date = "2026-12-20",
		Changes = {
			"Gamesense texture behind the pages and on the selected tab"
		}
	},
	{
		Version = "2.1.0",
		Date = "2026-12-20",
		Changes = {
			"Visuals tab: ESP for players and NPCs",
			"Build id in the watermark and Home tab",
			"Changelog on the Home tab",
			"Preview list filters: Parry, Dash, None, Game"
		}
	},
	{
		Version = "2.0.3",
		Date = "2026-12-20",
		Changes = {
			"Watermark can be dragged",
			"Game hitboxes in the preview, edit to copy",
			"Hitboxes can be a ball or a box"
		}
	},
	{
		Version = "2.0.2",
		Date = "2026-12-20",
		Changes = {
			"Auto react uses the game's move data",
			"Live hitbox view, red when you're inside"
		}
	},
	{
		Version = "2.0.1",
		Date = "2026-12-20",
		Changes = {
			"Fixed animation detection in the live game",
			"Menu cursor when the game hides the mouse"
		}
	},
	{
		Version = "2.0.0",
		Date = "2026-12-20",
		Changes = {
			"First v2 build on the Sense UI",
			"Block removed, F is parry only"
		}
	}
}
