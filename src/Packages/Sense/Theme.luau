-- Theme
-- Every colour, font and size the library uses. Edit values here to restyle everything.
-- Container: ReplicatedStorage.Sense

local Theme = {
	-- Accent (toggles, slider fill, selected dropdown entries). Change at runtime with Sense:SetAccent().
	Accent = Color3.fromRGB(150, 200, 60),

	-- Surfaces
	Background = Color3.fromRGB(17, 17, 17),
	TabBackground = Color3.fromRGB(12, 12, 12),
	Groupbox = Color3.fromRGB(23, 23, 23),
	Popup = Color3.fromRGB(35, 35, 35),
	PopupHover = Color3.fromRGB(26, 26, 26),

	-- Borders
	Outline = Color3.fromRGB(0, 0, 0),
	BorderDark = Color3.fromRGB(12, 12, 12),
	BorderLight = Color3.fromRGB(48, 48, 48),
	WindowBorderLight = Color3.fromRGB(60, 60, 60),
	WindowBorderMid = Color3.fromRGB(40, 40, 40),

	-- Controls
	ControlOff = Color3.fromRGB(77, 77, 77),
	ControlTop = Color3.fromRGB(31, 31, 31),
	ControlBottom = Color3.fromRGB(36, 36, 36),
	SliderTop = Color3.fromRGB(52, 52, 52),
	SliderBottom = Color3.fromRGB(68, 68, 68),
	ButtonTop = Color3.fromRGB(36, 36, 36),
	ButtonBottom = Color3.fromRGB(26, 26, 26),

	-- Scrollbars
	ScrollTrack = Color3.fromRGB(45, 45, 45),
	ScrollThumb = Color3.fromRGB(65, 65, 65),

	-- Text
	Text = Color3.fromRGB(205, 205, 205),
	TextDim = Color3.fromRGB(144, 144, 144),
	TextDark = Color3.fromRGB(90, 90, 90),

	-- Top strip gradient (left, middle, right)
	StripLeft = Color3.fromRGB(55, 177, 218),
	StripMiddle = Color3.fromRGB(204, 70, 205),
	StripRight = Color3.fromRGB(204, 227, 53),

	-- Typography
	Font = Font.fromEnum(Enum.Font.Arimo),
	FontBold = Font.fromName("Arimo", Enum.FontWeight.Bold),
	TextSize = 12,
}

return Theme
