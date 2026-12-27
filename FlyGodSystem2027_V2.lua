local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local GUI_NAME = "FlyGodSystem2027"
local OLD_GUI_NAMES = {
	GUI_NAME,
	"ChristmasFlyUI",
	"FlyGodSystem",
	"FlySystemUI"
}

for _, gui in ipairs(playerGui:GetChildren()) do
	if gui:IsA("ScreenGui") then
		for _, oldName in ipairs(OLD_GUI_NAMES) do
			if gui.Name == oldName then
				gui:Destroy()
				break
			end
		end
	end
end

local CONFIG = {
	BoostMultiplier = 2.4,
	BoostKey = Enum.KeyCode.LeftShift,
	MaxSpeed = 20,
	MaxLinearVelocity = 420,
	MaxAngularVelocity = 25,
	AntiFlingLinearLimit = 140,
	AntiFlingAngularLimit = 12,
	DragLerpSpeed = 14,
	BaseFOV = 70,
	FlyFOV = 78,
	BoostFOV = 96,

	FreecamBaseSpeed = 38,
	FreecamBoostMultiplier = 2.5,
	FreecamSensitivityPC = 0.0035,
	FreecamSensitivityTouch = 0.0055,
	FreecamSmoothness = 16,

	AnimIdle = "rbxassetid://77529400769588",
	AnimFly = "rbxassetid://132105268936736",
	AnimBoost = "",

	R6Anims = {
		forward = "90872539",
		up = "90872539",
		right1 = "136801964",
		right2 = "142495255",
		left1 = "136801964",
		left2 = "142495255",
		flyLow1 = "97169019",
		flyLow2 = "282574440",
		flyFast = "282574440",
		back1 = "136801964",
		back2 = "106772613",
		back3 = "42070810",
		back4 = "214744412",
		down = "233322916",
		idle1 = "97171309"
	}
}

local THEME = {
	Bg = Color3.fromRGB(11, 15, 25),
	Surface = Color3.fromRGB(20, 27, 43),
	SurfaceHover = Color3.fromRGB(28, 38, 60),
	InputBg = Color3.fromRGB(12, 17, 29),
	Border = Color3.fromRGB(52, 68, 102),
	Gold = Color3.fromRGB(255, 210, 95),
	Ice = Color3.fromRGB(95, 205, 255),
	Green = Color3.fromRGB(52, 211, 153),
	Red = Color3.fromRGB(244, 63, 94),
	Purple = Color3.fromRGB(168, 85, 247),
	Cyan = Color3.fromRGB(34, 211, 238),
	Text = Color3.fromRGB(241, 245, 249),
	Muted = Color3.fromRGB(148, 163, 184),
	ToggleOff = Color3.fromRGB(42, 52, 74)
}

local function normalizeAnimId(raw)
	if type(raw) ~= "string" then return "" end
	local trimmed = raw:match("^%s*(.-)%s*$") or ""
	if trimmed == "" or trimmed == "rbxassetid://" then return "" end
	local digits = trimmed:match("(%d+)")
	if not digits then return "" end
	return "rbxassetid://" .. digits
end

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local main = Instance.new("ScreenGui")
main.Name = GUI_NAME
main.ResetOnSpawn = false
main.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
main.Parent = playerGui

local boostVignette = Instance.new("ImageLabel")
boostVignette.Name = "BoostVignette"
boostVignette.Size = UDim2.new(1, 0, 1, 0)
boostVignette.BackgroundTransparency = 1
boostVignette.Image = "rbxassetid://1316045217"
boostVignette.ImageColor3 = THEME.Ice
boostVignette.ImageTransparency = 1
boostVignette.ZIndex = 0
boostVignette.Parent = main

local FULL_SIZE = UDim2.new(0, 292, 0, 691)
local MINI_SIZE = UDim2.new(0, 292, 0, 48)

local Frame = Instance.new("Frame")
Frame.Name = "MainFrame"
Frame.Parent = main
Frame.BackgroundColor3 = THEME.Bg
Frame.BackgroundTransparency = 0.06
Frame.Position = UDim2.new(0.3, 0, 0.1, 0)
Frame.Size = FULL_SIZE
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.ClipsDescendants = true

Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 18)

local frameGradient = Instance.new("UIGradient", Frame)
frameGradient.Rotation = 135
frameGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 29, 48)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(11, 15, 25)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(19, 24, 38))
})

local frameStroke = Instance.new("UIStroke", Frame)
frameStroke.Thickness = 1.6
frameStroke.Transparency = 0.2
frameStroke.Color = Color3.new(1, 1, 1)

local strokeGrad = Instance.new("UIGradient", frameStroke)
strokeGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, THEME.Gold),
	ColorSequenceKeypoint.new(0.5, THEME.Ice),
	ColorSequenceKeypoint.new(1, THEME.Red)
})

task.spawn(function()
	while main.Parent do
		strokeGrad.Rotation = (strokeGrad.Rotation + 0.8) % 360
		RunService.RenderStepped:Wait()
	end
end)

local snowLayer = Instance.new("Frame")
snowLayer.Size = UDim2.new(1, 0, 1, 0)
snowLayer.BackgroundTransparency = 1
snowLayer.ZIndex = 1
snowLayer.Parent = Frame

task.spawn(function()
	while main.Parent do
		task.wait(0.42)
		local flake = Instance.new("TextLabel")
		flake.Text = "❄"
		flake.TextColor3 = Color3.fromRGB(225, 242, 255)
		flake.TextTransparency = math.random(50, 80) / 100
		flake.TextSize = math.random(9, 14)
		flake.BackgroundTransparency = 1
		flake.Size = UDim2.new(0, 15, 0, 15)
		flake.Position = UDim2.new(math.random(), 0, -0.06, 0)
		flake.ZIndex = 1
		flake.Parent = snowLayer

		local duration = math.random(28, 42) / 10
		local t = tween(flake, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
			Position = UDim2.new(flake.Position.X.Scale + (math.random(-12, 12) / 100), 0, 1.06, 0),
			Rotation = math.random(-180, 180)
		})
		t.Completed:Connect(function()
			flake:Destroy()
		end)
	end
end)

local header = Instance.new("Frame", Frame)
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.new(1, 1, 1)
header.BackgroundTransparency = 0.96
header.BorderSizePixel = 0
header.ZIndex = 3

local headerLine = Instance.new("Frame", header)
headerLine.Size = UDim2.new(1, -28, 0, 1)
headerLine.Position = UDim2.new(0, 14, 1, -1)
headerLine.BackgroundColor3 = THEME.Border
headerLine.BackgroundTransparency = 0.5
headerLine.BorderSizePixel = 0
headerLine.ZIndex = 4

local dragHandle = Instance.new("TextButton", header)
dragHandle.Name = "DragHandle"
dragHandle.BackgroundTransparency = 1
dragHandle.Size = UDim2.new(1, -76, 1, 0)
dragHandle.Position = UDim2.new(0, 14, 0, 0)
dragHandle.Text = ""
dragHandle.AutoButtonColor = false
dragHandle.ZIndex = 4

local badge = Instance.new("TextLabel", dragHandle)
badge.Size = UDim2.new(0, 40, 0, 20)
badge.Position = UDim2.new(0, 0, 0.5, -10)
badge.BackgroundColor3 = THEME.Gold
badge.BackgroundTransparency = 0.86
badge.Text = "2027"
badge.Font = Enum.Font.GothamBold
badge.TextColor3 = THEME.Gold
badge.TextSize = 10
badge.ZIndex = 5
Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
local badgeStroke = Instance.new("UIStroke", badge)
badgeStroke.Color = THEME.Gold
badgeStroke.Transparency = 0.55

local titleLabel = Instance.new("TextLabel", dragHandle)
titleLabel.Size = UDim2.new(1, -48, 1, 0)
titleLabel.Position = UDim2.new(0, 48, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Arrito Fly V1"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextColor3 = THEME.Text
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.ZIndex = 5

local function makeHeaderBtn(text, xOffset, hoverColor)
	local btn = Instance.new("TextButton", header)
	btn.Size = UDim2.new(0, 26, 0, 26)
	btn.Position = UDim2.new(1, xOffset, 0.5, -13)
	btn.BackgroundColor3 = THEME.Surface
	btn.BackgroundTransparency = 0.35
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextColor3 = THEME.Muted
	btn.TextSize = 14
	btn.AutoButtonColor = false
	btn.ZIndex = 5
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	btn.MouseEnter:Connect(function()
		tween(btn, TweenInfo.new(0.15), { BackgroundColor3 = hoverColor, TextColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0 })
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.Surface, TextColor3 = THEME.Muted, BackgroundTransparency = 0.35 })
	end)
	return btn
end

local minBtn = makeHeaderBtn("−", -64, THEME.Ice)
local closeBtn = makeHeaderBtn("×", -34, THEME.Red)

local content = Instance.new("Frame", Frame)
content.Name = "Content"
content.Size = UDim2.new(1, -28, 1, -60)
content.Position = UDim2.new(0, 14, 0, 56)
content.BackgroundTransparency = 1
content.ZIndex = 2

local listLayout = Instance.new("UIListLayout", content)
listLayout.Padding = UDim.new(0, 9)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function makeToggleCard(order, title, subtitle, accentColor)
	local card = Instance.new("TextButton", content)
	card.LayoutOrder = order
	card.Size = UDim2.new(1, 0, 0, 50)
	card.BackgroundColor3 = THEME.Surface
	card.BackgroundTransparency = 0.18
	card.Text = ""
	card.AutoButtonColor = false
	card.ZIndex = 2
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = THEME.Border
	stroke.Thickness = 1
	stroke.Transparency = 0.45

	local titleLbl = Instance.new("TextLabel", card)
	titleLbl.Size = UDim2.new(1, -78, 0, 20)
	titleLbl.Position = UDim2.new(0, 14, 0, 8)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextColor3 = THEME.Text
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 3

	local subLbl = Instance.new("TextLabel", card)
	subLbl.Size = UDim2.new(1, -78, 0, 16)
	subLbl.Position = UDim2.new(0, 14, 0, 27)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subtitle
	subLbl.Font = Enum.Font.GothamMedium
	subLbl.TextColor3 = THEME.Muted
	subLbl.TextSize = 10
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.ZIndex = 3

	local pill = Instance.new("Frame", card)
	pill.Size = UDim2.new(0, 44, 0, 24)
	pill.Position = UDim2.new(1, -56, 0.5, -12)
	pill.BackgroundColor3 = THEME.ToggleOff
	pill.BorderSizePixel = 0
	pill.ZIndex = 3
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame", pill)
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 3, 0.5, -9)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.ZIndex = 4
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	card.MouseEnter:Connect(function()
		tween(card, TweenInfo.new(0.15), { BackgroundColor3 = THEME.SurfaceHover })
	end)
	card.MouseLeave:Connect(function()
		tween(card, TweenInfo.new(0.15), { BackgroundColor3 = THEME.Surface })
	end)

	local function setVisual(active)
		tween(pill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = active and accentColor or THEME.ToggleOff
		})
		tween(knob, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = active and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
		})
		tween(stroke, TweenInfo.new(0.18), {
			Color = active and accentColor or THEME.Border,
			Transparency = active and 0.25 or 0.45
		})
	end

	return card, setVisual, subLbl
end

local flyBtn, setFlyVisual, flySub = makeToggleCard(1, "Fly Mode", "Status: Deactive", THEME.Green)
local boostBtn, setBoostVisual, boostSub = makeToggleCard(2, "Turbo Boost", "Hold Left Shift", THEME.Gold)
local godBtn, setGodVisual, godSub = makeToggleCard(3, "God Mode", "Damage Protection: OFF", THEME.Red)
local noclipBtn, setNoclipVisual, noclipSub = makeToggleCard(4, "Noclip", "Pass Through Walls: OFF", THEME.Ice)
local freecamBtn, setFreecamVisual, freecamSub = makeToggleCard(5, "Freecam", "Detached Camera: OFF", THEME.Purple)
local antiFlingBtn, setAntiFlingVisual, antiFlingSub = makeToggleCard(6, "Anti-Fling", "Fling Protection: OFF", THEME.Cyan)

local function bindPressAnimation(btn)
	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = btn

	btn.MouseButton1Down:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.96 }):Play()
	end)

	local function release()
		TweenService:Create(scale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end

	btn.MouseButton1Up:Connect(release)
	btn.MouseLeave:Connect(release)
end

local speedCard = Instance.new("Frame", content)
speedCard.LayoutOrder = 7
speedCard.Size = UDim2.new(1, 0, 0, 80)
speedCard.BackgroundColor3 = THEME.Surface
speedCard.BackgroundTransparency = 0.18
speedCard.ZIndex = 2
Instance.new("UICorner", speedCard).CornerRadius = UDim.new(0, 12)
local speedStroke = Instance.new("UIStroke", speedCard)
speedStroke.Color = THEME.Border
speedStroke.Transparency = 0.45

local speedTitle = Instance.new("TextLabel", speedCard)
speedTitle.Size = UDim2.new(0.5, 0, 0, 20)
speedTitle.Position = UDim2.new(0, 14, 0, 10)
speedTitle.BackgroundTransparency = 1
speedTitle.Text = "Fly & Cam Speed"
speedTitle.Font = Enum.Font.GothamBold
speedTitle.TextColor3 = THEME.Text
speedTitle.TextSize = 12
speedTitle.TextXAlignment = Enum.TextXAlignment.Left
speedTitle.ZIndex = 3

local minusBtn = Instance.new("TextButton", speedCard)
minusBtn.Size = UDim2.new(0, 26, 0, 24)
minusBtn.Position = UDim2.new(1, -108, 0, 8)
minusBtn.BackgroundColor3 = THEME.InputBg
minusBtn.Text = "−"
minusBtn.TextColor3 = THEME.Text
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 16
minusBtn.AutoButtonColor = false
minusBtn.ZIndex = 3
Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 6)

local speedInput = Instance.new("TextBox", speedCard)
speedInput.Size = UDim2.new(0, 42, 0, 24)
speedInput.Position = UDim2.new(1, -78, 0, 8)
speedInput.BackgroundColor3 = THEME.InputBg
speedInput.Text = "1"
speedInput.Font = Enum.Font.GothamBold
speedInput.TextColor3 = THEME.Gold
speedInput.TextSize = 13
speedInput.ClearTextOnFocus = false
speedInput.ZIndex = 3
Instance.new("UICorner", speedInput).CornerRadius = UDim.new(0, 6)
local siStroke = Instance.new("UIStroke", speedInput)
siStroke.Color = THEME.Gold
siStroke.Transparency = 0.65

local plusBtn = Instance.new("TextButton", speedCard)
plusBtn.Size = UDim2.new(0, 26, 0, 24)
plusBtn.Position = UDim2.new(1, -32, 0, 8)
plusBtn.BackgroundColor3 = THEME.InputBg
plusBtn.Text = "+"
plusBtn.TextColor3 = THEME.Text
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 16
plusBtn.AutoButtonColor = false
plusBtn.ZIndex = 3
Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 6)

local sliderTrack = Instance.new("Frame", speedCard)
sliderTrack.Size = UDim2.new(1, -28, 0, 6)
sliderTrack.Position = UDim2.new(0, 14, 0, 52)
sliderTrack.BackgroundColor3 = THEME.InputBg
sliderTrack.BorderSizePixel = 0
sliderTrack.ZIndex = 3
Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)

local sliderFill = Instance.new("Frame", sliderTrack)
sliderFill.Size = UDim2.new(0, 0, 1, 0)
sliderFill.BackgroundColor3 = THEME.Gold
sliderFill.BorderSizePixel = 0
sliderFill.ZIndex = 4
Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

local sliderKnob = Instance.new("TextButton", sliderTrack)
sliderKnob.Size = UDim2.new(0, 16, 0, 16)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(0, 0, 0.5, 0)
sliderKnob.BackgroundColor3 = Color3.new(1, 1, 1)
sliderKnob.Text = ""
sliderKnob.AutoButtonColor = false
sliderKnob.ZIndex = 5
Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(1, 0)
local skStroke = Instance.new("UIStroke", sliderKnob)
skStroke.Color = THEME.Gold
skStroke.Thickness = 2

local animCard = Instance.new("Frame", content)
animCard.LayoutOrder = 8
animCard.Size = UDim2.new(1, 0, 0, 134)
animCard.BackgroundColor3 = THEME.Surface
animCard.BackgroundTransparency = 0.18
animCard.ZIndex = 2
Instance.new("UICorner", animCard).CornerRadius = UDim.new(0, 12)
local animStroke = Instance.new("UIStroke", animCard)
animStroke.Color = THEME.Border
animStroke.Transparency = 0.45

local animHeader = Instance.new("TextLabel", animCard)
animHeader.Size = UDim2.new(1, -28, 0, 18)
animHeader.Position = UDim2.new(0, 14, 0, 8)
animHeader.BackgroundTransparency = 1
animHeader.Text = "R15 Anim ID (R6 Auto)"
animHeader.Font = Enum.Font.GothamBold
animHeader.TextColor3 = THEME.Muted
animHeader.TextSize = 10
animHeader.TextXAlignment = Enum.TextXAlignment.Left
animHeader.ZIndex = 3

local function makeAnimRow(labelText, yPos, placeholder, initialValue)
	local row = Instance.new("Frame", animCard)
	row.Size = UDim2.new(1, -20, 0, 30)
	row.Position = UDim2.new(0, 10, 0, yPos)
	row.BackgroundColor3 = THEME.InputBg
	row.BorderSizePixel = 0
	row.ZIndex = 3
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local rowStroke = Instance.new("UIStroke", row)
	rowStroke.Color = THEME.Border
	rowStroke.Transparency = 0.65

	local lbl = Instance.new("TextLabel", row)
	lbl.Size = UDim2.new(0, 52, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.Font = Enum.Font.GothamBold
	lbl.TextColor3 = THEME.Gold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 4

	local box = Instance.new("TextBox", row)
	box.Size = UDim2.new(1, -66, 1, 0)
	box.Position = UDim2.new(0, 60, 0, 0)
	box.BackgroundTransparency = 1
	box.Text = initialValue
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = THEME.Muted
	box.TextColor3 = THEME.Text
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 10
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ClearTextOnFocus = false
	box.ClipsDescendants = true
	box.ZIndex = 4

	box.Focused:Connect(function()
		tween(rowStroke, TweenInfo.new(0.15), { Color = THEME.Ice, Transparency = 0.1 })
	end)
	box.FocusLost:Connect(function()
		tween(rowStroke, TweenInfo.new(0.15), { Color = THEME.Border, Transparency = 0.65 })
	end)

	return box
end

local idleAnimBox = makeAnimRow("Idle", 28, "Anim ID or rbxassetid://", CONFIG.AnimIdle)
local flyAnimBox = makeAnimRow("Fly", 62, "Anim ID or rbxassetid://", CONFIG.AnimFly)
local boostAnimBox = makeAnimRow("Boost", 96, "Anim ID or rbxassetid://", CONFIG.AnimBoost)

local statusPill = Instance.new("Frame", content)
statusPill.LayoutOrder = 9
statusPill.Size = UDim2.new(1, 0, 0, 32)
statusPill.BackgroundColor3 = THEME.Green
statusPill.BackgroundTransparency = 0.9
statusPill.ZIndex = 2
Instance.new("UICorner", statusPill).CornerRadius = UDim.new(0, 10)
local stStroke = Instance.new("UIStroke", statusPill)
stStroke.Color = THEME.Green
stStroke.Transparency = 0.6

local statusDot = Instance.new("Frame", statusPill)
statusDot.Size = UDim2.new(0, 8, 0, 8)
statusDot.Position = UDim2.new(0, 14, 0.5, -4)
statusDot.BackgroundColor3 = THEME.Green
statusDot.BorderSizePixel = 0
statusDot.ZIndex = 3
Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

local statusLabel = Instance.new("TextLabel", statusPill)
statusLabel.Size = UDim2.new(1, -32, 1, 0)
statusLabel.Position = UDim2.new(0, 28, 0, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.ZIndex = 3
statusLabel.Text = "NDS Anti-Fall & Anti-Fling: ACTIVE"
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextColor3 = THEME.Green
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd

bindPressAnimation(flyBtn)
bindPressAnimation(boostBtn)
bindPressAnimation(godBtn)
bindPressAnimation(noclipBtn)
bindPressAnimation(freecamBtn)
bindPressAnimation(antiFlingBtn)
bindPressAnimation(minusBtn)
bindPressAnimation(plusBtn)

local mobileCamPad = Instance.new("Frame")
mobileCamPad.Name = "FreecamMobilePad"
mobileCamPad.Size = UDim2.new(0, 112, 0, 52)
mobileCamPad.Position = UDim2.new(1, -128, 0.68, 0)
mobileCamPad.BackgroundTransparency = 1
mobileCamPad.Visible = false
mobileCamPad.ZIndex = 10
mobileCamPad.Parent = main

local function makePadBtn(text, xPos, color)
	local b = Instance.new("TextButton", mobileCamPad)
	b.Size = UDim2.new(0, 52, 0, 52)
	b.Position = UDim2.new(0, xPos, 0, 0)
	b.BackgroundColor3 = THEME.Surface
	b.BackgroundTransparency = 0.2
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = color
	b.TextSize = 18
	b.ZIndex = 11
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 14)
	local s = Instance.new("UIStroke", b)
	s.Color = color
	s.Transparency = 0.45
	return b
end

local camDownBtn = makePadBtn("DN", 0, THEME.Ice)
local camUpBtn = makePadBtn("UP", 60, THEME.Purple)

local mobileUpHeld = false
local mobileDownHeld = false

camUpBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		mobileUpHeld = true
	end
end)
camUpBtn.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		mobileUpHeld = false
	end
end)
camDownBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		mobileDownHeld = true
	end
end)
camDownBtn.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		mobileDownHeld = false
	end
end)

local isFlying = false
local isBoosting = false
local noclipEnabled = false
local freecamEnabled = false
local antiFlingEnabled = false
local flySpeed = 1
local lerpWeight = 0.12
local godEnabled = false
local hbConnection = nil
local noclipConnection = nil
local freecamConnection = nil
local antiFlingConnection = nil
local INF = math.huge

local savedCameraType = nil
local savedCameraSubject = nil
local savedMouseBehavior = nil
local savedRootAnchored = nil
local savedPlatformStand = nil
local camPos = Vector3.zero
local camYaw = 0
local camPitch = 0
local rightMouseLooking = false
local activeTouchLookId = nil
local lastTouchPos = nil
local heldKeys = {}

local function setCharacterCollisions(char, canCollide)
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if canCollide then
				if part.Name ~= "HumanoidRootPart" then
					part.CanCollide = true
				end
			else
				part.CanCollide = false
			end
		end
	end
end

local function updateNoclipVisual()
	setNoclipVisual(noclipEnabled)
	noclipSub.Text = noclipEnabled and "Pass Through Walls: ON" or "Pass Through Walls: OFF"
end

local function setNoclip(state)
	noclipEnabled = state
	updateNoclipVisual()

	if noclipEnabled then
		if not noclipConnection then
			noclipConnection = RunService.Stepped:Connect(function()
				if not noclipEnabled then return end
				setCharacterCollisions(player.Character, false)
			end)
		end
		setCharacterCollisions(player.Character, false)
	else
		if noclipConnection then
			noclipConnection:Disconnect()
			noclipConnection = nil
		end
		setCharacterCollisions(player.Character, true)
	end
end

noclipBtn.MouseButton1Click:Connect(function()
	setNoclip(not noclipEnabled)
end)

local function applyAntiFling(char)
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")

	if hum then
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if part.AssemblyAngularVelocity.Magnitude > CONFIG.AntiFlingAngularLimit then
				part.AssemblyAngularVelocity = Vector3.zero
			end
			if not isFlying and part.AssemblyLinearVelocity.Magnitude > CONFIG.AntiFlingLinearLimit then
				part.AssemblyLinearVelocity = part.AssemblyLinearVelocity.Unit * CONFIG.AntiFlingLinearLimit
			end
		end
	end

	if root then
		if root.AssemblyAngularVelocity.Magnitude > CONFIG.AntiFlingAngularLimit then
			root.AssemblyAngularVelocity = Vector3.zero
		end
		if not isFlying and root.AssemblyLinearVelocity.Magnitude > CONFIG.AntiFlingLinearLimit then
			root.AssemblyLinearVelocity = root.AssemblyLinearVelocity.Unit * CONFIG.AntiFlingLinearLimit
		end
	end
end

local function setAntiFling(state)
	antiFlingEnabled = state
	setAntiFlingVisual(antiFlingEnabled)
	antiFlingSub.Text = antiFlingEnabled and "Fling Protection: ON" or "Fling Protection: OFF"

	if antiFlingEnabled then
		if player.Character then applyAntiFling(player.Character) end
		if not antiFlingConnection then
			antiFlingConnection = RunService.Heartbeat:Connect(function()
				if not antiFlingEnabled then return end
				applyAntiFling(player.Character)
			end)
		end
	else
		if antiFlingConnection then
			antiFlingConnection:Disconnect()
			antiFlingConnection = nil
		end
	end
end

antiFlingBtn.MouseButton1Click:Connect(function()
	setAntiFling(not antiFlingEnabled)
end)

local function stopFreecam()
	if not freecamEnabled then return end
	freecamEnabled = false
	setFreecamVisual(false)
	freecamSub.Text = "Detached Camera: OFF"
	mobileCamPad.Visible = false
	rightMouseLooking = false
	activeTouchLookId = nil
	lastTouchPos = nil

	if freecamConnection then
		freecamConnection:Disconnect()
		freecamConnection = nil
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if root then
		root.Anchored = (savedRootAnchored == true)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
	if hum then
		if savedPlatformStand ~= nil then
			hum.PlatformStand = savedPlatformStand
		else
			hum.PlatformStand = false
		end
	end

	camera.CameraType = savedCameraType or Enum.CameraType.Custom
	if hum then
		camera.CameraSubject = savedCameraSubject or hum
	elseif savedCameraSubject then
		camera.CameraSubject = savedCameraSubject
	end

	if savedMouseBehavior then
		UserInputService.MouseBehavior = savedMouseBehavior
	end

	savedCameraType = nil
	savedCameraSubject = nil
	savedMouseBehavior = nil
	savedRootAnchored = nil
	savedPlatformStand = nil
end

local function startFreecam()
	if freecamEnabled then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	savedCameraType = camera.CameraType
	savedCameraSubject = camera.CameraSubject
	savedMouseBehavior = UserInputService.MouseBehavior
	savedRootAnchored = root and root.Anchored or false
	savedPlatformStand = hum and hum.PlatformStand or false

	if root then
		root.Anchored = true
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
	if hum then
		hum.PlatformStand = true
	end

	local startCF = camera.CFrame
	camPos = startCF.Position
	local rx, ry = startCF:ToEulerAnglesYXZ()
	camPitch = rx
	camYaw = ry

	camera.CameraType = Enum.CameraType.Scriptable
	freecamEnabled = true
	setFreecamVisual(true)
	freecamSub.Text = "Detached Camera: ON"
	mobileCamPad.Visible = UserInputService.TouchEnabled

	freecamConnection = RunService.RenderStepped:Connect(function(dt)
		if not freecamEnabled then return end

		local rotCF = CFrame.fromEulerAnglesYXZ(camPitch, camYaw, 0)
		local moveVec = Vector3.zero

		if heldKeys[Enum.KeyCode.W] then moveVec += rotCF.LookVector end
		if heldKeys[Enum.KeyCode.S] then moveVec -= rotCF.LookVector end
		if heldKeys[Enum.KeyCode.D] then moveVec += rotCF.RightVector end
		if heldKeys[Enum.KeyCode.A] then moveVec -= rotCF.RightVector end
		if heldKeys[Enum.KeyCode.E] or heldKeys[Enum.KeyCode.Space] then moveVec += Vector3.yAxis end
		if heldKeys[Enum.KeyCode.Q] or heldKeys[Enum.KeyCode.LeftControl] then moveVec -= Vector3.yAxis end

		local charNow = player.Character
		local humNow = charNow and charNow:FindFirstChildOfClass("Humanoid")
		if humNow and humNow.MoveDirection.Magnitude > 0.05 then
			local localMove = rotCF:VectorToObjectSpace(humNow.MoveDirection)
			moveVec += (rotCF.LookVector * -localMove.Z) + (rotCF.RightVector * localMove.X)
		end

		if mobileUpHeld then moveVec += Vector3.yAxis end
		if mobileDownHeld then moveVec -= Vector3.yAxis end

		if moveVec.Magnitude > 0 then
			moveVec = moveVec.Unit
		end

		local speed = CONFIG.FreecamBaseSpeed * flySpeed
		if isBoosting or heldKeys[CONFIG.BoostKey] then
			speed *= CONFIG.FreecamBoostMultiplier
		end

		camPos += moveVec * speed * dt
		local targetCF = CFrame.new(camPos) * rotCF
		local alpha = 1 - math.exp(-CONFIG.FreecamSmoothness * dt)
		camera.CFrame = camera.CFrame:Lerp(targetCF, alpha)
	end)
end

freecamBtn.MouseButton1Click:Connect(function()
	if freecamEnabled then
		stopFreecam()
	else
		startFreecam()
	end
end)

local visualInstances = {}

local function clearVisuals()
	for _, obj in ipairs(visualInstances) do
		if obj and obj.Parent then
			obj:Destroy()
		end
	end
	table.clear(visualInstances)
	TweenService:Create(camera, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FieldOfView = CONFIG.BaseFOV
	}):Play()
	TweenService:Create(boostVignette, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		ImageTransparency = 1
	}):Play()
end

local function ensureVisuals(char)
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or #visualInstances > 0 then return end

	local highlight = Instance.new("Highlight")
	highlight.Name = "ChristmasFlyHighlight"
	highlight.Adornee = char
	highlight.FillColor = Color3.fromRGB(255, 215, 105)
	highlight.OutlineColor = Color3.fromRGB(235, 65, 75)
	highlight.FillTransparency = 0.88
	highlight.OutlineTransparency = 0.25
	highlight.Parent = char
	table.insert(visualInstances, highlight)

	local light = Instance.new("PointLight")
	light.Name = "ChristmasFlyLight"
	light.Color = Color3.fromRGB(255, 225, 140)
	light.Range = 14
	light.Brightness = 2
	light.Parent = root
	table.insert(visualInstances, light)

	local snowEmitter = Instance.new("ParticleEmitter")
	snowEmitter.Name = "ChristmasSnowTrail"
	snowEmitter.Color = ColorSequence.new(Color3.fromRGB(245, 252, 255))
	snowEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 0.05)
	})
	snowEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1)
	})
	snowEmitter.Lifetime = NumberRange.new(0.7, 1.4)
	snowEmitter.Rate = 28
	snowEmitter.Speed = NumberRange.new(2, 6)
	snowEmitter.SpreadAngle = Vector2.new(180, 180)
	snowEmitter.RotSpeed = NumberRange.new(-120, 120)
	snowEmitter.Parent = root
	table.insert(visualInstances, snowEmitter)
end

local function updateVisualState(moving)
	if not isFlying then
		clearVisuals()
		return
	end

	local char = player.Character
	if char then ensureVisuals(char) end

	local highlight = char and char:FindFirstChild("ChristmasFlyHighlight")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local light = root and root:FindFirstChild("ChristmasFlyLight")
	local emitter = root and root:FindFirstChild("ChristmasSnowTrail")

	local targetFOV = moving and (isBoosting and CONFIG.BoostFOV or CONFIG.FlyFOV) or CONFIG.BaseFOV
	TweenService:Create(camera, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FieldOfView = targetFOV
	}):Play()

	if isBoosting then
		if highlight then
			highlight.FillColor = Color3.fromRGB(115, 225, 255)
			highlight.OutlineColor = Color3.fromRGB(255, 215, 105)
			highlight.FillTransparency = 0.72
		end
		if light then
			light.Color = Color3.fromRGB(130, 230, 255)
			light.Brightness = 4.2
			light.Range = 20
		end
		if emitter then
			emitter.Rate = 65
			emitter.Speed = NumberRange.new(10, 22)
		end
		TweenService:Create(boostVignette, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ImageTransparency = moving and 0.58 or 0.82
		}):Play()
	else
		if highlight then
			highlight.FillColor = Color3.fromRGB(255, 215, 105)
			highlight.OutlineColor = Color3.fromRGB(235, 65, 75)
			highlight.FillTransparency = 0.88
		end
		if light then
			light.Color = Color3.fromRGB(255, 225, 140)
			light.Brightness = 2
			light.Range = 14
		end
		if emitter then
			emitter.Rate = 28
			emitter.Speed = NumberRange.new(2, 6)
		end
		TweenService:Create(boostVignette, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ImageTransparency = 1
		}):Play()
	end
end

local updatingSpeedUI = false
local function setFlySpeed(newSpeed, fromInput)
	newSpeed = math.clamp(math.floor(tonumber(newSpeed) or 1), 1, CONFIG.MaxSpeed)
	flySpeed = newSpeed

	updatingSpeedUI = true
	if not fromInput then speedInput.Text = tostring(flySpeed) end
	local ratio = (flySpeed - 1) / (CONFIG.MaxSpeed - 1)
	sliderFill.Size = UDim2.new(ratio, 0, 1, 0)
	sliderKnob.Position = UDim2.new(ratio, 0, 0.5, 0)
	updatingSpeedUI = false
end

local slidingSpeed = false
local function updateSliderFromX(xPos)
	local absPos = sliderTrack.AbsolutePosition.X
	local absSize = math.max(sliderTrack.AbsoluteSize.X, 1)
	local ratio = math.clamp((xPos - absPos) / absSize, 0, 1)
	setFlySpeed(1 + ratio * (CONFIG.MaxSpeed - 1), false)
end

sliderTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		slidingSpeed = true
		updateSliderFromX(input.Position.X)
	end
end)

sliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		slidingSpeed = true
	end
end)

local loadedTracks = {}
local r6Tracks = {}
local activeRigType = nil
local currentAnimState = nil
local r6ForwardHold = 0

local function ensureAnimator(hum)
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end
	return animator
end

local function loadSingleTrack(animator, key, rawId)
	if loadedTracks[key] then
		pcall(function() loadedTracks[key]:Stop(0.1) end)
		loadedTracks[key] = nil
	end
	local normalized = normalizeAnimId(rawId)
	if not animator or normalized == "" then return end

	local anim = Instance.new("Animation")
	anim.AnimationId = normalized
	local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
	if ok and track then
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = true
		loadedTracks[key] = track
	end
end

local function stopAllR6Tracks()
	for _, track in pairs(r6Tracks) do
		pcall(function()
			if track.IsPlaying then
				track:Stop(0.12)
			end
			track:AdjustSpeed(1)
		end)
	end
end

local function loadR6Animations(hum)
	stopAllR6Tracks()
	table.clear(r6Tracks)
	local animator = ensureAnimator(hum)

	for key, rawId in pairs(CONFIG.R6Anims) do
		local normalized = normalizeAnimId(rawId)
		if normalized ~= "" then
			local anim = Instance.new("Animation")
			anim.AnimationId = normalized
			local ok, track = pcall(function()
				if animator then
					return animator:LoadAnimation(anim)
				end
				return hum:LoadAnimation(anim)
			end)
			if ok and track then
				track.Priority = Enum.AnimationPriority.Action
				track.Looped = true
				r6Tracks[key] = track
			end
		end
	end
end

local function loadFlyAnimations(hum)
	for _, track in pairs(loadedTracks) do
		pcall(function() track:Stop(0.1) end)
	end
	table.clear(loadedTracks)
	stopAllR6Tracks()
	table.clear(r6Tracks)
	currentAnimState = nil
	r6ForwardHold = 0

	if hum.RigType == Enum.HumanoidRigType.R6 then
		activeRigType = Enum.HumanoidRigType.R6
		loadR6Animations(hum)
		return
	end

	activeRigType = Enum.HumanoidRigType.R15
	local animator = ensureAnimator(hum)
	loadSingleTrack(animator, "Idle", idleAnimBox.Text)
	loadSingleTrack(animator, "Fly", flyAnimBox.Text)
	loadSingleTrack(animator, "Boost", boostAnimBox.Text)
end

local function refreshAnimFromBoxes()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	if hum.RigType == Enum.HumanoidRigType.R6 then
		loadFlyAnimations(hum)
		return
	end

	local animator = ensureAnimator(hum)
	loadSingleTrack(animator, "Idle", idleAnimBox.Text)
	loadSingleTrack(animator, "Fly", flyAnimBox.Text)
	loadSingleTrack(animator, "Boost", boostAnimBox.Text)
	currentAnimState = nil
end

local function setFlyAnim(state)
	if activeRigType == Enum.HumanoidRigType.R6 then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not hum or not root then return end

		local localMove = root.CFrame:VectorToObjectSpace(hum.MoveDirection)
		local moving = hum.MoveDirection.Magnitude > 0.05

		if state == "Boost" or (moving and localMove.Z < -0.55 and isBoosting) then
			if r6Tracks.flyFast and not r6Tracks.flyFast.IsPlaying then
				stopAllR6Tracks()
				r6Tracks.flyFast:Play()
				r6Tracks.flyFast:AdjustSpeed(0.05)
			end
		elseif moving then
			if math.abs(localMove.X) > 0.65 and math.abs(localMove.Z) < 0.45 then
				if localMove.X < 0 then
					if r6Tracks.left1 and not r6Tracks.left1.IsPlaying then
						stopAllR6Tracks()
						r6Tracks.left1:Play(); r6Tracks.left1.TimePosition = 2.0; r6Tracks.left1:AdjustSpeed(0)
						if r6Tracks.left2 then r6Tracks.left2:Play(); r6Tracks.left2.TimePosition = 0.5; r6Tracks.left2:AdjustSpeed(0) end
					end
				else
					if r6Tracks.right1 and not r6Tracks.right1.IsPlaying then
						stopAllR6Tracks()
						r6Tracks.right1:Play(); r6Tracks.right1.TimePosition = 1.1; r6Tracks.right1:AdjustSpeed(0)
						if r6Tracks.right2 then r6Tracks.right2:Play(); r6Tracks.right2.TimePosition = 0.5; r6Tracks.right2:AdjustSpeed(0) end
					end
				end
			elseif localMove.Z > 0.55 then
				if r6Tracks.back1 and not r6Tracks.back1.IsPlaying then
					stopAllR6Tracks()
					r6Tracks.back1:Play(); r6Tracks.back1.TimePosition = 5.3; r6Tracks.back1:AdjustSpeed(0)
					if r6Tracks.back2 then r6Tracks.back2:Play(); r6Tracks.back2:AdjustSpeed(0) end
					if r6Tracks.back3 then r6Tracks.back3:Play(); r6Tracks.back3.TimePosition = 0.8; r6Tracks.back3:AdjustSpeed(0) end
					if r6Tracks.back4 then r6Tracks.back4:Play(); r6Tracks.back4.TimePosition = 1; r6Tracks.back4:AdjustSpeed(0) end
				end
			else
				r6ForwardHold += RunService.RenderStepped:Wait()
				if r6ForwardHold >= 3 then
					if r6Tracks.flyFast and not r6Tracks.flyFast.IsPlaying then
						stopAllR6Tracks()
						r6Tracks.flyFast:Play()
						r6Tracks.flyFast:AdjustSpeed(0.05)
					end
				else
					if r6Tracks.flyLow1 and not r6Tracks.flyLow1.IsPlaying then
						stopAllR6Tracks()
						r6Tracks.flyLow1:Play()
						if r6Tracks.flyLow2 then r6Tracks.flyLow2:Play() end
					end
				end
			end
		else
			r6ForwardHold = 0
			if r6Tracks.idle1 and not r6Tracks.idle1.IsPlaying then
				stopAllR6Tracks()
				r6Tracks.idle1:Play()
				r6Tracks.idle1:AdjustSpeed(0)
			end
		end
		return
	end

	if currentAnimState == state then return end
	if currentAnimState and loadedTracks[currentAnimState] then
		loadedTracks[currentAnimState]:Stop(0.18)
	end
	if state and loadedTracks[state] then
		loadedTracks[state]:Play(0.18)
	end
	currentAnimState = state
end

local function stopFlyAnimations()
	for _, track in pairs(loadedTracks) do
		pcall(function() track:Stop(0.18) end)
	end
	stopAllR6Tracks()
	currentAnimState = nil
	activeRigType = nil
	r6ForwardHold = 0
end

idleAnimBox.FocusLost:Connect(refreshAnimFromBoxes)
flyAnimBox.FocusLost:Connect(refreshAnimFromBoxes)
boostAnimBox.FocusLost:Connect(refreshAnimFromBoxes)

local function updateBoostVisual()
	local active = isBoosting and isFlying
	setBoostVisual(active)
	boostSub.Text = active and "Turbo Active!" or "Hold Left Shift"
	updateVisualState(false)
end

local function applyNDSProtection(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if hum then
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		if godEnabled then
			hum.MaxHealth = INF
			hum.Health = INF
			hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		end
	end
	if root then
		local vel = root.AssemblyLinearVelocity
		if vel.Magnitude > CONFIG.MaxLinearVelocity then
			root.AssemblyLinearVelocity = vel.Unit * CONFIG.MaxLinearVelocity
		end
		local ang = root.AssemblyAngularVelocity
		if ang.Magnitude > CONFIG.MaxAngularVelocity then
			root.AssemblyAngularVelocity = ang.Unit * CONFIG.MaxAngularVelocity
		end
	end
end

godBtn.MouseButton1Click:Connect(function()
	godEnabled = not godEnabled
	setGodVisual(godEnabled)
	godSub.Text = godEnabled and "Damage Protection: ON" or "Damage Protection: OFF"

	if godEnabled then
		if player.Character then applyNDSProtection(player.Character) end
		if not hbConnection then
			hbConnection = RunService.Heartbeat:Connect(function()
				if player.Character then applyNDSProtection(player.Character) end
			end)
		end
	else
		if hbConnection then hbConnection:Disconnect() hbConnection = nil end
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.MaxHealth = 100
			hum.Health = 100
			hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
		end
	end
end)

boostBtn.MouseButton1Click:Connect(function()
	isBoosting = not isBoosting
	updateBoostVisual()
end)

flyBtn.MouseButton1Click:Connect(function()
	isFlying = not isFlying
	setFlyVisual(isFlying)
	flySub.Text = isFlying and "Status: Active" or "Status: Deactive"
	updateBoostVisual()

	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end

	if isFlying then
		loadFlyAnimations(hum)
		setFlyAnim("Idle")
		ensureVisuals(char)

		local bg = Instance.new("BodyGyro", root)
		bg.Name = "FlyGyro"
		bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.P = 5000
		local bv = Instance.new("BodyVelocity", root)
		bv.Name = "FlyVelocity"
		bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		if not freecamEnabled then
			hum.PlatformStand = true
		end

		task.spawn(function()
			while isFlying and root and root.Parent do
				if root.AssemblyAngularVelocity.Magnitude > CONFIG.MaxAngularVelocity then
					root.AssemblyAngularVelocity = Vector3.zero
				end
				bg.CFrame = bg.CFrame:Lerp(camera.CFrame, lerpWeight)
				local moveDir = freecamEnabled and Vector3.zero or hum.MoveDirection
				local activeSpeed = flySpeed * (isBoosting and CONFIG.BoostMultiplier or 1)

				if moveDir.Magnitude > 0 then
					local fwd = camera.CFrame.LookVector
					local rgt = camera.CFrame.RightVector
					local localMove = camera.CFrame:VectorToObjectSpace(moveDir)
					local target = ((fwd * -localMove.Z) + (rgt * localMove.X)).Unit * math.min(activeSpeed * 50, CONFIG.MaxLinearVelocity)
					bv.Velocity = bv.Velocity:Lerp(target, lerpWeight)
					if isBoosting and (loadedTracks["Boost"] or activeRigType == Enum.HumanoidRigType.R6) then
						setFlyAnim("Boost")
					else
						setFlyAnim("Fly")
					end
					updateVisualState(true)
				else
					bv.Velocity = bv.Velocity:Lerp(Vector3.zero, lerpWeight)
					setFlyAnim("Idle")
					updateVisualState(false)
				end
				RunService.RenderStepped:Wait()
			end
			if bg then bg:Destroy() end
			if bv then bv:Destroy() end
			stopFlyAnimations()
			clearVisuals()
			if not freecamEnabled then
				hum.PlatformStand = false
			end
			if root and root.Parent then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
		end)
	else
		stopFlyAnimations()
		clearVisuals()
	end
end)

speedInput:GetPropertyChangedSignal("Text"):Connect(function()
	if updatingSpeedUI then return end
	local clean = speedInput.Text:gsub("%D", "")
	if clean ~= speedInput.Text then speedInput.Text = clean end
	if clean ~= "" then setFlySpeed(tonumber(clean), true) end
end)

speedInput.FocusLost:Connect(function()
	setFlySpeed(tonumber(speedInput.Text) or 1, false)
end)

plusBtn.MouseButton1Click:Connect(function() setFlySpeed(flySpeed + 1, false) end)
minusBtn.MouseButton1Click:Connect(function() setFlySpeed(flySpeed - 1, false) end)

local isMinimized = false
minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	minBtn.Text = isMinimized and "+" or "−"
	content.Visible = not isMinimized
	tween(Frame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = isMinimized and MINI_SIZE or FULL_SIZE
	})
end)

closeBtn.MouseButton1Click:Connect(function()
	stopFreecam()
	isFlying = false
	stopFlyAnimations()
	clearVisuals()
	tween(Frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 292, 0, 0),
		BackgroundTransparency = 1
	}).Completed:Connect(function()
		main:Destroy()
	end)
end)

player.CharacterAdded:Connect(function(char)
	stopFreecam()
	isFlying = false
	isBoosting = false
	stopFlyAnimations()
	clearVisuals()
	setFlyVisual(false)
	flySub.Text = "Status: Deactive"
	updateBoostVisual()
	if noclipEnabled then
		setNoclip(true)
	end
	if antiFlingEnabled then
		setAntiFling(true)
	end
	task.wait(0.5)
	applyNDSProtection(char)
end)

local dragging = false
local dragInput = nil
local dragStart = Vector2.zero
local startTargetPos = Frame.Position
local targetFramePos = Frame.Position

local function beginDrag(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragInput = input
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		startTargetPos = targetFramePos
	end
end

dragHandle.InputBegan:Connect(beginDrag)
Frame.InputBegan:Connect(function(input)
	if slidingSpeed then return end
	beginDrag(input)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode ~= Enum.KeyCode.Unknown then
		heldKeys[input.KeyCode] = true
	end

	if not gameProcessed and input.KeyCode == CONFIG.BoostKey then
		isBoosting = true
		updateBoostVisual()
	end

	if freecamEnabled and not gameProcessed then
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			rightMouseLooking = true
		elseif input.UserInputType == Enum.UserInputType.Touch and activeTouchLookId == nil then
			if input.Position.X > camera.ViewportSize.X * 0.35 then
				activeTouchLookId = input
				lastTouchPos = Vector2.new(input.Position.X, input.Position.Y)
			end
		end
	end
end)

UserInputService.InputChanged:Connect(function(input, gameProcessed)
	if slidingSpeed and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		updateSliderFromX(input.Position.X)
		return
	end
	if dragging and input == dragInput then
		local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
		targetFramePos = UDim2.new(
			startTargetPos.X.Scale,
			startTargetPos.X.Offset + delta.X,
			startTargetPos.Y.Scale,
			startTargetPos.Y.Offset + delta.Y
		)
	end

	if freecamEnabled then
		if input.UserInputType == Enum.UserInputType.MouseMovement and (rightMouseLooking or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter) then
			local delta = input.Delta
			camYaw -= delta.X * CONFIG.FreecamSensitivityPC
			camPitch = math.clamp(camPitch - delta.Y * CONFIG.FreecamSensitivityPC, math.rad(-89), math.rad(89))
		elseif input.UserInputType == Enum.UserInputType.Touch and input == activeTouchLookId then
			local cur = Vector2.new(input.Position.X, input.Position.Y)
			if lastTouchPos then
				local delta = cur - lastTouchPos
				camYaw -= delta.X * CONFIG.FreecamSensitivityTouch
				camPitch = math.clamp(camPitch - delta.Y * CONFIG.FreecamSensitivityTouch, math.rad(-89), math.rad(89))
			end
			lastTouchPos = cur
		end
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if input.KeyCode ~= Enum.KeyCode.Unknown then
		heldKeys[input.KeyCode] = nil
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		slidingSpeed = false
	end
	if input == dragInput then
		dragging = false
		dragInput = nil
	end
	if not gameProcessed and input.KeyCode == CONFIG.BoostKey then
		isBoosting = false
		updateBoostVisual()
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		rightMouseLooking = false
	end
	if input == activeTouchLookId then
		activeTouchLookId = nil
		lastTouchPos = nil
	end
end)

local dragConn = RunService.RenderStepped:Connect(function(dt)
	if not Frame or not Frame.Parent then return end
	local alpha = 1 - math.exp(-CONFIG.DragLerpSpeed * dt)
	local cur = Frame.Position
	Frame.Position = UDim2.new(
		cur.X.Scale + (targetFramePos.X.Scale - cur.X.Scale) * alpha,
		cur.X.Offset + (targetFramePos.X.Offset - cur.X.Offset) * alpha,
		cur.Y.Scale + (targetFramePos.Y.Scale - cur.Y.Scale) * alpha,
		cur.Y.Offset + (targetFramePos.Y.Offset - cur.Y.Offset) * alpha
	)
end)

main.Destroying:Connect(function()
	stopFreecam()
	clearVisuals()
	if hbConnection then hbConnection:Disconnect() end
	if noclipConnection then noclipConnection:Disconnect() end
	if antiFlingConnection then antiFlingConnection:Disconnect() end
	if dragConn then dragConn:Disconnect() end
end)
