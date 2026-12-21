return {
	Title = "w_w",
	ToggleKey = Enum.KeyCode.RightControl,
	WindowSize = Vector2.new(720, 680),

	RootFolder = "w_w",
	ConfigFolder = "w_w/v2/configs",

	AnimationLogger = {
		SaveFolder = "w_w/animations",
		ScanFolder = "Auto",
		SkipLooped = true,
		MaxDropdownItems = 60,
		RefreshInterval = 0.5,
	},

	Visuals = {
		Characters = "Workspace.Live",
		Range = 500,
		MaxOutlines = 20,
	},

	AutoReact = {
		Folder = "w_w/reactions",
		Range = 18,
		Lead = 0.08,
		LearnWindow = 1.5,
		Cooldown = 0.08,
		MaxSamples = 8,
		HitboxPadding = 2,
		HitboxViewRange = 250,
		GameHitboxForward = 0.5,
		MoveData = "ReplicatedStorage.Info.Components",
		WeaponData = "ReplicatedStorage.Info.Weapons",
		MoveAnimations = "ReplicatedStorage.Assets.Animations",
		IgnoreIds = {
			"121635483511257",
			"119078964753417",
			"71635041974259",
			"108388916729796",
			"106901274547867",
			"88279299074329",
			"127260149238995",
			"77236094669435",
			"79146253676747",
			"88465360825835",
			"80398103029770",
			"95234356640418",
			"82078928670832",
			"124737217888258",
			"102975623657051",
			"106234045227968",
			"78215777712681",
			"99671354490461",
			"92634681743287",
			"94645292822450",
			"82308589095236",
		},
		Keys = { 
			Parry = "F", 
			Dash = "Q" 
		},
	},
}
