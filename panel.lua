-- panel: fly, auto-hit nearest guardian, auto-collect ready nest eggs

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local pl = Players.LocalPlayer
local SPEED = 65

local function body()
	local char = pl.Character
	if not char then return end
	return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

-- anti idle: roblox drops the session after 20 minutes with no input
local VirtualUser = game:GetService("VirtualUser")
local antiAfk = true

local function keepAlive()
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end

pl.Idled:Connect(function()
	if antiAfk then keepAlive() end
end)

local request = RS:WaitForChild("MountSystem"):WaitForChild("Remotes"):WaitForChild("PetRequest", 30)

local charmCfg
pcall(function()
	charmCfg = require(RS:WaitForChild("Fableherd"):WaitForChild("PetCharmConfig", 10))
end)

for _, name in ipairs({ "FlyGui", "FarmPanel" }) do
	local old = pl.PlayerGui:FindFirstChild(name)
	if old then old:Destroy() end
end

local gui = Instance.new("ScreenGui")
gui.Name = "FarmPanel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = pl.PlayerGui

local C = {
	primary = Color3.fromRGB(255, 140, 36),
	active = Color3.fromRGB(255, 159, 67),
	dark = Color3.fromRGB(166, 83, 32),
	secondary = Color3.fromRGB(217, 119, 50),
	border = Color3.fromRGB(255, 181, 112),
	text = Color3.fromRGB(255, 255, 255),
	text2 = Color3.fromRGB(255, 228, 204),
	section = Color3.fromRGB(92, 46, 18),
}

local bubble = Instance.new("TextButton")
bubble.Name = "Bubble"
bubble.Size = UDim2.fromOffset(50, 50)
bubble.Position = UDim2.new(1, -76, 1, -108)
bubble.BackgroundColor3 = C.dark
bubble.TextColor3 = C.text
bubble.Font = Enum.Font.GothamBold
bubble.TextSize = 0
bubble.Text = ""
bubble.AutoButtonColor = false
bubble.BorderSizePixel = 0
bubble.ZIndex = 10
bubble.Parent = gui

local bubbleCorner = Instance.new("UICorner")
bubbleCorner.CornerRadius = UDim.new(1, 0)
bubbleCorner.Parent = bubble

local bubbleGradient = Instance.new("UIGradient")
bubbleGradient.Rotation = 90
bubbleGradient.Color = ColorSequence.new(C.secondary, C.dark)
bubbleGradient.Parent = bubble

local bubbleStroke = Instance.new("UIStroke")
bubbleStroke.Color = C.border
bubbleStroke.Thickness = 1.5
bubbleStroke.Transparency = 0.25
bubbleStroke.Parent = bubble

-- logo png is inlined: Delta and other Android executors have no getcustomasset on a local file
local LOGO_B64 = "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"
local logoImage
pcall(function()
	local path = "yx-panel-logo.png"
	if not isfile(path) then
		-- HttpService:Base64Decode is missing on some clients, the global base64 is not
		local bytes = base64 and base64.decode and base64.decode(LOGO_B64)
			or game:GetService("HttpService"):Base64Decode(LOGO_B64)
		writefile(path, bytes)
	end
	local asset = getcustomasset or getsynasset
	if asset then logoImage = asset(path) end
end)

local bubbleLogo = Instance.new("ImageLabel")
bubbleLogo.Name = "Logo"
bubbleLogo.Size = UDim2.new(1, -8, 1, -8)
bubbleLogo.Position = UDim2.fromOffset(4, 4)
bubbleLogo.BackgroundTransparency = 1
bubbleLogo.Image = logoImage or ""
bubbleLogo.ScaleType = Enum.ScaleType.Fit
bubbleLogo.ZIndex = 11
bubbleLogo.Parent = bubble

if not logoImage then
	bubble.Text = "YX"
	bubble.TextSize = 18
end

bubble.MouseEnter:Connect(function()
	TweenService:Create(bubble, TweenInfo.new(0.15), { BackgroundColor3 = C.secondary }):Play()
	TweenService:Create(bubbleStroke, TweenInfo.new(0.15), { Transparency = 0.05 }):Play()
end)

bubble.MouseLeave:Connect(function()
	TweenService:Create(bubble, TweenInfo.new(0.15), { BackgroundColor3 = C.dark }):Play()
	TweenService:Create(bubbleStroke, TweenInfo.new(0.15), { Transparency = 0.25 }):Play()
end)

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(940, 470)
panel.Position = UDim2.fromOffset(-896, -482)
panel.BackgroundColor3 = C.dark
panel.BackgroundTransparency = 0.12
panel.BorderSizePixel = 0
panel.Visible = false
panel.ZIndex = 20
panel.Parent = bubble

local panelScale = Instance.new("UIScale")
panelScale.Parent = panel

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 20)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = C.border
panelStroke.Thickness = 1.5
panelStroke.Transparency = 0.3
panelStroke.Parent = panel

local panelGradient = Instance.new("UIGradient")
panelGradient.Rotation = 90
panelGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.active),
	ColorSequenceKeypoint.new(0.55, C.secondary),
	ColorSequenceKeypoint.new(1, C.dark),
})
panelGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.18),
	NumberSequenceKeypoint.new(0.55, 0.28),
	NumberSequenceKeypoint.new(1, 0.4),
})
panelGradient.Parent = panel

local shadow = Instance.new("Frame")
shadow.Name = "Shadow"
shadow.Size = UDim2.new(1, 12, 1, 16)
shadow.Position = UDim2.fromOffset(-6, 6)
shadow.BackgroundColor3 = Color3.fromRGB(70, 28, 6)
shadow.BackgroundTransparency = 0.78
shadow.BorderSizePixel = 0
shadow.ZIndex = 19
shadow.Parent = panel

local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, 24)
shadowCorner.Parent = shadow

local header = Instance.new("TextButton")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 56)
header.BackgroundTransparency = 1
header.Text = ""
header.AutoButtonColor = false
header.ZIndex = 21
header.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -120, 1, 0)
title.Position = UDim2.fromOffset(60, 0)
title.BackgroundTransparency = 1
title.Text = "Yroici X"
title.TextColor3 = C.text
title.Font = Enum.Font.GothamBold
title.TextSize = 23
title.TextXAlignment = Enum.TextXAlignment.Center
title.ZIndex = 22
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(30, 30)
closeBtn.AnchorPoint = Vector2.new(1, 0.5)
closeBtn.Position = UDim2.new(1, -14, 0.5, 0)
closeBtn.BackgroundColor3 = C.primary
closeBtn.BackgroundTransparency = 0.05
closeBtn.Text = "×"
closeBtn.TextColor3 = C.text
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.AutoButtonColor = false
closeBtn.BorderSizePixel = 0
closeBtn.ZIndex = 23
closeBtn.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

local closeStroke = Instance.new("UIStroke")
closeStroke.Color = C.border
closeStroke.Thickness = 1
closeStroke.Transparency = 0.4
closeStroke.Parent = closeBtn

closeBtn.MouseEnter:Connect(function()
	TweenService:Create(closeBtn, TweenInfo.new(0.12), { BackgroundColor3 = C.active }):Play()
end)

closeBtn.MouseLeave:Connect(function()
	TweenService:Create(closeBtn, TweenInfo.new(0.12), { BackgroundColor3 = C.primary }):Play()
end)

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -28, 0, 1)
divider.Position = UDim2.fromOffset(14, 56)
divider.BackgroundColor3 = C.border
divider.BackgroundTransparency = 0.5
divider.BorderSizePixel = 0
divider.ZIndex = 21
divider.Parent = panel

local bodyFrame = Instance.new("Frame")
bodyFrame.Position = UDim2.fromOffset(0, 57)
bodyFrame.Size = UDim2.new(1, 0, 1, -57)
bodyFrame.BackgroundTransparency = 1
bodyFrame.ZIndex = 21
bodyFrame.Parent = panel

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0.23, 0, 1, 0)
sidebar.BackgroundTransparency = 1
sidebar.ZIndex = 22
sidebar.Parent = bodyFrame

local sidebarPad = Instance.new("UIPadding")
sidebarPad.PaddingTop = UDim.new(0, 8)
sidebarPad.PaddingBottom = UDim.new(0, 8)
sidebarPad.PaddingLeft = UDim.new(0, 12)
sidebarPad.PaddingRight = UDim.new(0, 6)
sidebarPad.Parent = sidebar

local sidebarList = Instance.new("UIListLayout")
sidebarList.Padding = UDim.new(0, 6)
sidebarList.SortOrder = Enum.SortOrder.LayoutOrder
sidebarList.Parent = sidebar

local content = Instance.new("Frame")
content.Position = UDim2.new(0.23, 0, 0, 0)
content.Size = UDim2.new(0.77, 0, 1, 0)
content.BackgroundTransparency = 1
content.ZIndex = 22
content.Parent = bodyFrame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.new(0, 6, 1, -24)
status.BackgroundTransparency = 1
status.TextColor3 = C.text2
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd
status.Text = "Ready"
status.ZIndex = 8
status.Parent = content

local statusLine = Instance.new("Frame")
statusLine.Size = UDim2.new(1, -18, 0, 1)
statusLine.Position = UDim2.new(0, 6, 1, -27)
statusLine.BackgroundColor3 = C.border
statusLine.BackgroundTransparency = 0.7
statusLine.BorderSizePixel = 0
statusLine.Parent = content

local switches = {}

local function newRow(parent, order, text, height)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, height or 42)
	row.LayoutOrder = order
	row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	row.BackgroundTransparency = 1
	row.Text = ""
	row.AutoButtonColor = false
	row.BorderSizePixel = 0
	row.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -150, 1, 0)
	label.Position = UDim2.fromOffset(4, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = C.text
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local stroke = Instance.new("UIStroke")
	stroke.Color = C.border
	stroke.Thickness = 1
	stroke.Transparency = 0.85
	stroke.Parent = row

	row.MouseEnter:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 0.92 }):Play()
	end)

	row.MouseLeave:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
	end)

	local sep = Instance.new("Frame")
	sep.Size = UDim2.new(1, 0, 0, 1)
	sep.Position = UDim2.new(0, 0, 1, -1)
	sep.BackgroundColor3 = C.border
	sep.BackgroundTransparency = 0.78
	sep.BorderSizePixel = 0
	sep.Parent = row

	return row, stroke, label
end

local function newButton(parent, order, text)
	local row, stroke = newRow(parent, order, text, 42)

	local track = Instance.new("Frame")
	track.Size = UDim2.fromOffset(42, 22)
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.Position = UDim2.new(1, -2, 0.5, 0)
	track.BackgroundColor3 = C.dark
	track.BackgroundTransparency = 0.35
	track.BorderSizePixel = 0
	track.Parent = row

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = UDim2.new(0, 2, 0.5, 0)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	switches[row] = { track = track, knob = knob }

	return row, stroke
end

local function newFieldRow(parent, order, text)
	local row, stroke, label = newRow(parent, order, text, 62)

	label.Size = UDim2.new(1, -8, 0, 18)
	label.Position = UDim2.fromOffset(4, 6)
	label.TextSize = 12

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -8, 0, 28)
	box.Position = UDim2.fromOffset(4, 27)
	box.BackgroundColor3 = C.section
	box.BackgroundTransparency = 0.25
	box.BorderSizePixel = 0
	box.Text = ""
	box.PlaceholderText = "https://discord.com/api/webhooks/..."
	box.PlaceholderColor3 = C.text2
	box.TextColor3 = C.text
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 12
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ClearTextOnFocus = false
	box.Parent = row

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = box

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = box

	return row, stroke, box
end

local function newSection(page, order, text)
	local sec = Instance.new("Frame")
	sec.Size = UDim2.new(1, 0, 0, 0)
	sec.AutomaticSize = Enum.AutomaticSize.Y
	sec.LayoutOrder = order
	sec.BackgroundColor3 = C.section
	sec.BackgroundTransparency = 0.12
	sec.BorderSizePixel = 0
	sec.Parent = page

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = sec

	local stroke = Instance.new("UIStroke")
	stroke.Color = C.border
	stroke.Thickness = 1
	stroke.Transparency = 0.6
	stroke.Parent = sec

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = sec

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 0)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = sec

	local heading = Instance.new("TextLabel")
	heading.Size = UDim2.new(1, 0, 0, 28)
	heading.LayoutOrder = 0
	heading.BackgroundTransparency = 1
	heading.Text = text
	heading.TextColor3 = C.text2
	heading.Font = Enum.Font.GothamBold
	heading.TextSize = 13
	heading.TextXAlignment = Enum.TextXAlignment.Left
	heading.Parent = sec

	return sec
end

local function newDropdownRow(parent, order, text)
	local row, stroke, label = newRow(parent, order, text, 46)
	label.Size = UDim2.new(1, -240, 1, 0)

	local pill = Instance.new("Frame")
	pill.Size = UDim2.fromOffset(220, 30)
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = UDim2.new(1, -2, 0.5, 0)
	pill.BackgroundColor3 = C.dark
	pill.BackgroundTransparency = 0.4
	pill.BorderSizePixel = 0
	pill.Parent = row

	local pillCorner = Instance.new("UICorner")
	pillCorner.CornerRadius = UDim.new(0, 8)
	pillCorner.Parent = pill

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Color = C.border
	pillStroke.Thickness = 1
	pillStroke.Transparency = 0.55
	pillStroke.Parent = pill

	local value = Instance.new("TextLabel")
	value.Size = UDim2.new(1, -34, 1, 0)
	value.Position = UDim2.fromOffset(10, 0)
	value.BackgroundTransparency = 1
	value.Text = "none"
	value.TextColor3 = C.text
	value.Font = Enum.Font.GothamMedium
	value.TextSize = 13
	value.TextXAlignment = Enum.TextXAlignment.Left
	value.TextTruncate = Enum.TextTruncate.AtEnd
	value.Parent = pill

	local chev = Instance.new("TextLabel")
	chev.Size = UDim2.fromOffset(16, 30)
	chev.AnchorPoint = Vector2.new(1, 0.5)
	chev.Position = UDim2.new(1, -8, 0.5, 0)
	chev.BackgroundTransparency = 1
	chev.Text = "▾"
	chev.TextColor3 = C.text2
	chev.Font = Enum.Font.GothamBold
	chev.TextSize = 13
	chev.Parent = pill

	return row, stroke, label, value, chev
end

local function newDropdownList(parent, order)
	local list = Instance.new("Frame")
	list.Size = UDim2.new(1, -8, 0, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.LayoutOrder = order
	list.BackgroundColor3 = C.dark
	list.BackgroundTransparency = 0.5
	list.BorderSizePixel = 0
	list.Visible = false
	list.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = list

	local stroke = Instance.new("UIStroke")
	stroke.Color = C.border
	stroke.Thickness = 1
	stroke.Transparency = 0.55
	stroke.Parent = list

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = list

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 2)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	return list
end

local function newOption(parent, order, text)
	local opt = Instance.new("TextButton")
	opt.Size = UDim2.new(1, 0, 0, 32)
	opt.LayoutOrder = order
	opt.BackgroundColor3 = C.dark
	opt.BackgroundTransparency = 0.55
	opt.Text = "  " .. text
	opt.TextColor3 = C.text2
	opt.Font = Enum.Font.GothamMedium
	opt.TextSize = 13
	opt.TextXAlignment = Enum.TextXAlignment.Left
	opt.TextTruncate = Enum.TextTruncate.AtEnd
	opt.AutoButtonColor = false
	opt.BorderSizePixel = 0
	opt.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = opt

	return opt
end

local function newSliderRow(parent, order)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 46)
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Parent = parent

	local hit = Instance.new("Frame")
	hit.Size = UDim2.new(1, -76, 0, 30)
	hit.Position = UDim2.fromOffset(2, 8)
	hit.BackgroundTransparency = 1
	hit.Parent = row

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 8)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, 0, 0.5, 0)
	track.BackgroundColor3 = C.dark
	track.BackgroundTransparency = 0.3
	track.BorderSizePixel = 0
	track.Parent = hit

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0.3, 1)
	fill.BackgroundColor3 = C.active
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromScale(0.3, 0.5)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local pill = Instance.new("Frame")
	pill.Size = UDim2.fromOffset(56, 26)
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = UDim2.new(1, -2, 0.5, 0)
	pill.BackgroundColor3 = C.dark
	pill.BackgroundTransparency = 0.4
	pill.BorderSizePixel = 0
	pill.Parent = row

	local pillCorner = Instance.new("UICorner")
	pillCorner.CornerRadius = UDim.new(0, 8)
	pillCorner.Parent = pill

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Color = C.border
	pillStroke.Thickness = 1
	pillStroke.Transparency = 0.55
	pillStroke.Parent = pill

	local value = Instance.new("TextLabel")
	value.Size = UDim2.fromScale(1, 1)
	value.BackgroundTransparency = 1
	value.Text = "60"
	value.TextColor3 = C.text
	value.Font = Enum.Font.GothamBold
	value.TextSize = 13
	value.Parent = pill

	return row, track, fill, knob, value, hit
end

local function setActive(button, stroke, active)
	local s = switches[button]
	if s then
		TweenService:Create(s.track, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = active and C.active or C.dark,
			BackgroundTransparency = active and 0.02 or 0.35,
		}):Play()
		TweenService:Create(s.knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = active and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
		}):Play()
	end
	stroke.Color = active and C.active or C.border
	stroke.Transparency = active and 0.4 or 0.85
end

local pages = {}
local activeCat
local catButtons = {}

local function newPage()
	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, 0, 1, -28)
	page.BackgroundTransparency = 1
	page.ZIndex = 3
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = C.text2
	page.ScrollBarImageTransparency = 0.45
	page.CanvasSize = UDim2.new()
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.ScrollingDirection = Enum.ScrollingDirection.Y
	page.Visible = false
	page.Parent = content

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = page

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	return page
end

local CATEGORIES = {
	{ id = "automation", name = "Automation", icon = "⚙" },
	{ id = "movement", name = "Movement", icon = "✈" },
	{ id = "charms", name = "Charms", icon = "♥" },
	{ id = "travel", name = "Travel", icon = "⚑" },
	{ id = "system", name = "System", icon = "◉" },
}

local showPage

for i, cat in ipairs(CATEGORIES) do
	local btn = Instance.new("TextButton")
	btn.Name = "Cat_" .. cat.id
	btn.Size = UDim2.new(1, 0, 0, 44)
	btn.LayoutOrder = i
	btn.BackgroundColor3 = C.dark
	btn.BackgroundTransparency = 0.72
	btn.ZIndex = 3
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.Parent = sidebar

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = btn

	local icon = Instance.new("TextLabel")
	icon.Name = "Icon"
	icon.Size = UDim2.fromOffset(24, 44)
	icon.Position = UDim2.fromOffset(10, 0)
	icon.BackgroundTransparency = 1
	icon.Text = cat.icon
	icon.TextColor3 = C.text2
	icon.Font = Enum.Font.GothamBold
	icon.TextSize = 16
	icon.Parent = btn

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, -44, 1, 0)
	label.Position = UDim2.fromOffset(40, 0)
	label.BackgroundTransparency = 1
	label.Text = cat.name
	label.TextColor3 = C.text2
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = btn

	btn.MouseEnter:Connect(function()
		if activeCat == cat.id then return end
		TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.6 }):Play()
	end)

	btn.MouseLeave:Connect(function()
		if activeCat == cat.id then return end
		TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.72 }):Play()
	end)

	btn.Activated:Connect(function()
		if showPage then showPage(cat.id) end
	end)

	catButtons[cat.id] = btn
end

pages.automation = newPage()
local secCombat = newSection(pages.automation, 1, "Combat")
local hitBtn, hitStroke = newButton(secCombat, 1, "Auto hit")
local stageBtn, stageStroke = newButton(secCombat, 2, "Auto stage")
local secFarming = newSection(pages.automation, 2, "Farming")
local eggBtn, eggStroke = newButton(secFarming, 1, "Auto egg")
local unloadBtn, unloadStroke = newButton(secFarming, 2, "Auto unload")
local secProgression = newSection(pages.automation, 3, "Progression")
local rebirthBtn, rebirthStroke = newButton(secProgression, 1, "Auto rebirth")
local secArena = newSection(pages.automation, 4, "Arena")
local arenaBtn, arenaStroke = newButton(secArena, 1, "Auto arena")

pages.movement = newPage()
local secFlight = newSection(pages.movement, 1, "Flight")
local flyBtn, flyStroke = newButton(secFlight, 1, "Fly")
local secSpeed = newSection(pages.movement, 2, "Speed")
local speedBtn, speedStroke = newButton(secSpeed, 1, "Speed")
local speedRow, speedTrack, speedFill, speedKnob, speedValue, speedHit = newSliderRow(secSpeed, 2)
local secAnim = newSection(pages.movement, 3, "Animation")
local animBtn, animStroke = newButton(secAnim, 1, "Anti animation")

pages.charms = newPage()
local secCharm = newSection(pages.charms, 1, "Charm roller")
local charmBtn, charmStroke = newButton(secCharm, 1, "Auto charm")
local secTarget = newSection(pages.charms, 2, "Target")
local petBtn, petStroke, petLabel, petValue, petChevron = newDropdownRow(secTarget, 1, "Charm pet")
local petList = newDropdownList(secTarget, 2)

pages.travel = newPage()
local secTravel = newSection(pages.travel, 1, "Teleport")
local islandBtn, islandStroke, islandLabel, islandValue, chevron = newDropdownRow(secTravel, 1, "Island")
local islandList = newDropdownList(secTravel, 2)

pages.system = newPage()
local secSession = newSection(pages.system, 1, "Session")
local antiBtn, antiStroke = newButton(secSession, 1, "Anti AFK")
local secDiscord = newSection(pages.system, 2, "Discord")
local notifyBtn, notifyStroke = newButton(secDiscord, 1, "Boss notify")
local hookRow, hookStroke, hookBox = newFieldRow(secDiscord, 2, "Webhook URL")
local testRow, _, testLabel = newRow(secDiscord, 3, "Test webhook", 34)
testLabel.Size = UDim2.new(1, -60, 1, 0)
testLabel.TextSize = 13
local testMark = Instance.new("TextLabel")
testMark.Size = UDim2.new(0, 56, 1, 0)
testMark.Position = UDim2.new(1, -60, 0, 0)
testMark.BackgroundTransparency = 1
testMark.Text = "send ›"
testMark.TextColor3 = C.text2
testMark.Font = Enum.Font.GothamMedium
testMark.TextSize = 12
testMark.TextXAlignment = Enum.TextXAlignment.Right
testMark.Parent = testRow

showPage = function(id)
	activeCat = id
	for key, page in pairs(pages) do
		page.Visible = key == id
	end
	for key, btn in pairs(catButtons) do
		local on = key == id
		TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = on and C.primary or C.dark,
			BackgroundTransparency = on and 0.02 or 0.72,
		}):Play()
		local icon = btn:FindFirstChild("Icon")
		local label = btn:FindFirstChild("Label")
		if icon then icon.TextColor3 = on and C.text or C.text2 end
		if label then label.TextColor3 = on and C.text or C.text2 end
	end
end

showPage("automation")

-- island markers move between worlds, key off the world number the server sets
local WORLD_ISLANDS = {
	[2] = {
		{ name = "Sanctuary Hub", pos = Vector3.new(-10, 84, 222) },
		{ name = "Venom Island", pos = Vector3.new(0, 30, 0) },
		{ name = "Darkness Island", pos = Vector3.new(2100, 30, 0) },
		{ name = "Nightmare Island", pos = Vector3.new(-2100, 30, 0) },
	},
}
local WORLD = workspace:GetAttribute("DuniaKe") or 1
local WORLD_HOME = { [2] = Vector3.new(-10, 84, 222) }
local ISLANDS = WORLD_ISLANDS[WORLD] or {
	{ name = "Sanctuary Hub", pos = Vector3.new(0, 75, 0) },
	{ name = "Whispering Forest", pos = Vector3.new(330, 75, 0) },
	{ name = "Sunscorch Dunes", pos = Vector3.new(2498, 120, 14) },
	{ name = "Candy Island", pos = Vector3.new(2766, 90, -4771) },
	{ name = "Volcano Island", pos = Vector3.new(3897, 190, -2250) },
	{ name = "Ice Land", pos = Vector3.new(632, 80, -3463) },
	{ name = "Sky Island", pos = Vector3.new(-1680, 510, -5718) },
	{ name = "Prehistoric Island", pos = Vector3.new(-2896, 150, -1904) },
}

-- island meshes stream in late, so drop from the marker and settle onto whatever is below
local function dropOn(cframe)
	local _, hrp = body()
	if not hrp then return end
	hrp.CFrame = cframe
	for _ = 1, 8 do
		task.wait(0.4)
		if not hrp.Parent then return end
		local params = RaycastParams.new()
		local char = pl.Character
		if char then params.FilterDescendantsInstances = { char } end
		local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -900, 0), params)
		if hit then
			hrp.CFrame = CFrame.new(hit.Position + Vector3.new(0, 6, 0))
			return
		end
	end
end

local options = {}
local selectedIsland = ISLANDS[1]

local function highlightIsland()
	for opt, isl in pairs(options) do
		local on = isl == selectedIsland
		opt.BackgroundColor3 = on and C.primary or C.dark
		opt.BackgroundTransparency = on and 0.1 or 0.55
		opt.TextColor3 = on and C.text or C.text2
	end
end

for i, island in ipairs(ISLANDS) do
	local opt = newOption(islandList, i, island.name)
	options[opt] = island

	opt.MouseEnter:Connect(function()
		if island ~= selectedIsland then
			opt.BackgroundColor3 = C.secondary
			opt.BackgroundTransparency = 0.35
		end
	end)

	opt.MouseLeave:Connect(function()
		local on = island == selectedIsland
		opt.BackgroundColor3 = on and C.primary or C.dark
		opt.BackgroundTransparency = on and 0.1 or 0.55
	end)

	opt.Activated:Connect(function()
		selectedIsland = island
		islandValue.Text = island.name
		islandList.Visible = false
		chevron.Text = "▾"
		highlightIsland()
		if body() then
			dropOn(CFrame.new(island.pos + Vector3.new(0, 8, 0)))
			status.Text = "Teleported to " .. island.name
		end
	end)
end

highlightIsland()

local PETS = {}
local petOptions = {}
local selectedPet
local charmRolls = 0
local CHARM_MAX = 200

local function shortName(name)
	name = tostring(name)
	if #name > 17 then return string.sub(name, 1, 16) .. "…" end
	return name
end

local function highlightPets()
	for opt, pet in pairs(petOptions) do
		local on = pet == selectedPet
		opt.BackgroundColor3 = on and C.primary or C.dark
		opt.BackgroundTransparency = on and 0.1 or 0.55
		opt.TextColor3 = on and C.text or C.text2
	end
end

local function buildPetList()
	for i, pet in ipairs(PETS) do
		local name = pet.DisplayName or pet.PetId
		local opt = newOption(petList, i, string.format("%s  (%s)", name, tostring(pet.PetId)))
		petOptions[opt] = pet

		opt.MouseEnter:Connect(function()
			if pet ~= selectedPet then
				opt.BackgroundColor3 = C.secondary
				opt.BackgroundTransparency = 0.35
			end
		end)

		opt.MouseLeave:Connect(function()
			local on = pet == selectedPet
			opt.BackgroundColor3 = on and C.primary or C.dark
			opt.BackgroundTransparency = on and 0.1 or 0.55
		end)

		opt.Activated:Connect(function()
			selectedPet = pet
			petValue.Text = shortName(name)
			petList.Visible = false
			petChevron.Text = "▾"
			highlightPets()
			charmRolls = 0
			status.Text = "Charm pet: " .. shortName(name)
		end)
	end
	highlightPets()
end

task.spawn(function()
	local ok, res = pcall(function() return request:InvokeServer("GetPetPen") end)
	if not ok or type(res) ~= "table" or not res.Success or type(res.Result) ~= "table" then return end
	for _, pet in ipairs(res.Result.Pets or {}) do
		if type(pet) == "table" and type(pet.PetId) == "string" then
			PETS[#PETS + 1] = pet
		end
	end
	if #PETS == 0 then return end
	selectedPet = PETS[1]
	petValue.Text = shortName(selectedPet.DisplayName or selectedPet.PetId)
	buildPetList()
end)

-- speed

local speedBase = 16
local speedNum = 60
local speedMin, speedMax = 20, 160

local function applySpeed()
	local _, _, hum = body()
	if hum then hum.WalkSpeed = speedNum end
end

local function sliderTo(v)
	speedNum = math.clamp(math.floor(v + 0.5), speedMin, speedMax)
	local t = (speedNum - speedMin) / (speedMax - speedMin)
	speedFill.Size = UDim2.fromScale(t, 1)
	speedKnob.Position = UDim2.fromScale(t, 0.5)
	speedValue.Text = tostring(speedNum)
	if speedBtn:GetAttribute("On") then applySpeed() end
end

local function beginSpeedDrag(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local function update(pos)
		sliderTo(speedMin + (pos.X - speedTrack.AbsolutePosition.X) / math.max(speedTrack.AbsoluteSize.X, 1) * (speedMax - speedMin))
	end
	update(input.Position)
	input.Changed:Connect(function()
		if input.UserInputState == Enum.UserInputState.End then return end
		update(input.Position)
	end)
end

speedHit.InputBegan:Connect(beginSpeedDrag)
speedKnob.InputBegan:Connect(beginSpeedDrag)
sliderTo(speedNum)

speedBtn.Activated:Connect(function()
	local on = not speedBtn:GetAttribute("On")
	speedBtn:SetAttribute("On", on)
	setActive(speedBtn, speedStroke, on)
	local _, _, hum = body()
	if on then
		if hum and hum.WalkSpeed > 0 then speedBase = hum.WalkSpeed end
		applySpeed()
		status.Text = "speed: " .. speedNum
	else
		if hum then hum.WalkSpeed = speedBase end
		status.Text = "speed: off"
	end
end)

local function groundDistance(a, b)
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- fly

local flying = false
local flyConn

local function faceReset()
	local _, hrp, hum = body()
	if hrp then hrp.Anchored = false end
	if hum then hum.PlatformStand = false end
end

local function flyOff()
	flying = false
	setActive(flyBtn, flyStroke, false)
	if flyConn then
		flyConn:Disconnect()
		flyConn = nil
	end
	faceReset()
end

local function flyOn()
	flying = true
	setActive(flyBtn, flyStroke, true)

	flyConn = RunService.RenderStepped:Connect(function(dt)
		local _, hrp, hum = body()
		if not hrp then return end
		if not hrp.Anchored then
			hrp.Anchored = true
			if hum then hum.PlatformStand = true end
		end

		local cam = workspace.CurrentCamera
		if not cam then return end

		local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		if look.Magnitude < 0.01 then
			look = Vector3.new(0, 0, -1)
		end
		look = look.Unit
		local right = Vector3.new(-look.Z, 0, look.X)

		local move = look * ((UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0))
			+ right * ((UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0))
			+ Vector3.yAxis * ((UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0))

		if move.Magnitude > 0 then
			hrp.CFrame = hrp.CFrame + move.Unit * SPEED * math.min(dt, 0.1)
		end
	end)
end

flyBtn.Activated:Connect(function()
	if flying then flyOff() else flyOn() end
end)

-- farm

local loopAlive = true

local function dungeonRoom()
	local rooms = workspace:FindFirstChild("DungeonRooms")
	return rooms and rooms:FindFirstChildWhichIsA("Model")
end

-- the corridor sets DungeonPlace a moment after you walk in, teleporting before that cancels the run
local function inCorridor()
	local corridor = workspace:FindFirstChild("VenomCorridor")
	local _, hrp = body()
	if not corridor or not hrp then return false end
	return groundDistance(corridor:GetPivot().Position, hrp.Position) < 120
end

local function nearestGuardian()
	local guardians = workspace:FindFirstChild("WildGuardians")
	local _, hrp = body()
	if not guardians or not hrp then return end

	-- in a dungeon only the room's own guardians count, the world ones are miles away
	local origin
	if pl:GetAttribute("DungeonPlace") == "Room" then
		local room = dungeonRoom()
		if not room then return end
		origin = room:GetPivot().Position
	end

	local best, bestDist
	for _, model in ipairs(guardians:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("Defeated") ~= true then
			local pos = model:GetPivot().Position
			if not origin or groundDistance(pos, origin) < 400 then
				local d = groundDistance(pos, hrp.Position) - (model:GetAttribute("BodyRadius") or 0)
				if not bestDist or d < bestDist then
					best, bestDist = model, d
				end
			end
		end
	end

	return best, bestDist
end

local function nearestReadyEgg()
	local nests = workspace:FindFirstChild("WildNestEggs")
	local _, hrp = body()
	if not nests or not hrp then return end

	local best, bestDist
	for _, egg in ipairs(nests:GetChildren()) do
		local prompt = egg:FindFirstChild("ClaimPrompt")
		if prompt and prompt.Enabled and egg:IsA("BasePart") then
			local d = groundDistance(egg.Position, hrp.Position)
			if not bestDist or d < bestDist then
				best, bestDist = egg, d
			end
		end
	end

	return best, bestDist
end

local function attack(quiet)
	local target, dist = nearestGuardian()
	if not target then
		if not quiet then status.Text = "hit: no animal" end
		return false
	end

	local _, hrp = body()
	if not hrp then return false end

	-- server picks the target itself, but only within PlayerAttackRange (16)
	-- use the real distance: dungeon waves spawn above the room, a flat distance says 0
	local pos = target:GetPivot().Position
	if (pos - hrp.Position).Magnitude > 8 then
		local away = (hrp.Position - pos) * Vector3.new(1, 0, 1)
		if away.Magnitude < 1 then
			hrp.CFrame = CFrame.lookAt(pos + Vector3.new(0, 5, 0), pos)
		else
			hrp.CFrame = CFrame.lookAt(pos + away.Unit * 7 + Vector3.new(0, 3, 0), pos)
		end
	end

	local ok, res = pcall(function()
		return request:InvokeServer("Attack")
	end)
	local landed = ok and type(res) == "table" and res.Success == true
	if not quiet then
		status.Text = ok and ("hit: " .. target.Name) or "hit: request failed"
	end
	return landed
end

local function claimEgg(egg)
	egg = egg or nearestReadyEgg()
	if not egg then return false end

	local _, hrp = body()
	if not hrp then return false end

	hrp.CFrame = CFrame.new(egg.Position + Vector3.new(0, 3, 6))
	task.wait(0.35)
	if not hrp.Parent or not egg.Parent then return true end

	local prompt = egg:FindFirstChild("ClaimPrompt")
	if not prompt or not prompt.Enabled then return true end

	prompt:InputHoldBegin()
	task.wait(math.max(prompt.HoldDuration, 0.05) + 0.15)
	prompt:InputHoldEnd()
	status.Text = "egg: " .. egg.Name
	return true
end

-- dungeon: the LoopGate at the room's end is a touch trigger, each touch adds one DungeonGateReady

local function dungeonGuards(room)
	local guardians = workspace:FindFirstChild("WildGuardians")
	local origin = room and room:GetPivot().Position
	local _, hrp = body()
	if not guardians or not origin or not hrp then return 0, true end
	if groundDistance(origin, hrp.Position) > 900 then return 0, true end

	local n = 0
	for _, model in ipairs(guardians:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("Defeated") ~= true
			and groundDistance(model:GetPivot().Position, origin) < 400 then
			n = n + 1
		end
	end
	return n, false
end

-- the next wave spawns a moment after a kill, so the gate is only touched once
-- the room has stayed empty and nothing is left to spawn
local stageLevel, stageSeen, stageClearAt, stageIdleAt

local function stageStep()
	if pl:GetAttribute("DungeonPlace") ~= "Room" then
		stageLevel, stageSeen = nil, false
		return false
	end
	local room = dungeonRoom()
	local gate = room and room:FindFirstChild("LoopGate", true)
	local _, hrp = body()
	if not gate or not hrp then return false end

	local guards, away = dungeonGuards(room)
	if away then return false end

	local level = pl:GetAttribute("DungeonLevel")
	local now = os.clock()
	if level ~= stageLevel then
		stageLevel, stageSeen, stageClearAt, stageIdleAt = level, false, nil, now
	end

	if guards > 0 then
		stageSeen, stageClearAt, stageIdleAt = true, nil, nil
	else
		stageIdleAt = stageIdleAt or now
		local left = pl:GetAttribute("DungeonLeft")
		if stageSeen and (left == nil or left == 0) then
			stageClearAt = stageClearAt or now
		elseif not stageSeen and now - stageIdleAt > 7 then
			-- an empty room never sends a wave, do not sit on it forever
			stageClearAt = stageClearAt or now
		end
	end

	if not stageClearAt or now - stageClearAt < 1.2 then return false end
	status.Text = "stage: gate " .. tostring(level)
	for _ = 1, math.clamp(pl:GetAttribute("DungeonGateNeeded") or 1, 1, 4) do
		local h = select(2, body())
		if not h then break end
		h.CFrame = CFrame.new(gate.Position + Vector3.new(0, 6, 0))
		task.wait(0.5)
		if pl:GetAttribute("DungeonLevel") ~= level then
			status.Text = "stage: " .. tostring(pl:GetAttribute("DungeonLevel"))
			return true
		end
		h = select(2, body())
		if not h then break end
		h.CFrame = CFrame.new(gate.Position + Vector3.new(0, 6, -6))
		task.wait(0.35)
	end
	return true
end

-- one worker for everything that moves the character, so egg and hit do not pull against each other
local unloading = false
local claiming = false
local arenaFighting = false
local HIT_GAP, HIT_RETRY, EGG_GAP, STAGE_GAP = 0.8, 0.25, 0.4, 0.6
local lastHit, lastEgg, lastStage = 0, 0, 0

task.spawn(function()
	while loopAlive do
		if not unloading and not flying and not arenaFighting then
			local now = os.clock()
			local eggged = false
			-- moving the character during a dungeon load aborts the run
			local loading = pl:GetAttribute("DungeonPlace") == "Corridor" or inCorridor()

			if eggBtn:GetAttribute("On") and not loading and now - lastEgg >= EGG_GAP then
				local egg = nearestReadyEgg()
				if egg then
					claiming = true
					eggged = claimEgg(egg)
					claiming = false
					lastEgg = os.clock()
				end
			end

			if not eggged and not loading and stageBtn:GetAttribute("On") and now - lastStage >= STAGE_GAP then
				if stageStep() then lastStage = os.clock() end
			end

			if not eggged and not loading and hitBtn:GetAttribute("On") and now - lastHit >= HIT_GAP then
				lastHit = now
				if not attack(true) then lastHit = now - (HIT_GAP - HIT_RETRY) end
			end

			if speedBtn:GetAttribute("On") then applySpeed() end
		end
		task.wait(0.1)
	end
end)

-- auto unload: standing in the Sanctuary/Base makes the game store cargo eggs in the bag

-- a visible small step every 5 minutes, so the game's own idle check sees activity too
task.spawn(function()
	while loopAlive do
		task.wait(300)
		if antiAfk and loopAlive and not unloading and not flying then
			local _, hrp = body()
			if hrp then
				keepAlive()
				local base = hrp.CFrame
				hrp.CFrame = base + Vector3.new(0.6, 0, 0)
				task.wait(0.25)
				if hrp.Parent then hrp.CFrame = base end
				status.Text = "anti afk: nudged"
			end
		end
	end
end)

task.spawn(function()
	while loopAlive do
		if unloadBtn:GetAttribute("On") and not unloading and not claiming and not flying then
			local ok, res = pcall(function() return request:InvokeServer("GetCargo") end)
			local cargo = ok and type(res) == "table" and res.Success and res.Result or nil
			if type(cargo) == "table" and (cargo.Immobile or (cargo.Percent or 0) >= 90) then
				local _, hrp = body()
				local back = hrp and hrp.CFrame
				if back then
					unloading = true
					status.Text = "unload: going home"
					-- own plot spawn (world 1) or the Sanctuary safe zone, both store cargo
					local spawns = workspace:FindFirstChild("PlotSpawns")
					local own = spawns and spawns:FindFirstChild("PlotSpawn_" .. pl.UserId)
					local safe = workspace:FindFirstChild("SafeZones")
					local sanctuary = safe and safe:FindFirstChild("Sanctuary_Spawn")
					local main = workspace:FindFirstChild("MainSpawn")
					if own and own:IsA("BasePart") then
						hrp.CFrame = CFrame.new(own.Position + Vector3.new(0, 5, 0))
					elseif sanctuary and sanctuary:IsA("BasePart") then
						hrp.CFrame = CFrame.new(sanctuary.Position + Vector3.new(0, 6, 0))
					elseif main and main:IsA("BasePart") then
						-- the safe zone unloads with the base, MainSpawn sits inside it
						hrp.CFrame = CFrame.new(main.Position + Vector3.new(0, 6, 0))
					else
						hrp.CFrame = CFrame.new(WORLD_HOME[WORLD] or Vector3.new(0, 83, 0))
					end
					local stored = false
					for _ = 1, 10 do
						task.wait(0.5)
						local ok2, res2 = pcall(function() return request:InvokeServer("GetCargo") end)
						local c = ok2 and type(res2) == "table" and res2.Success and res2.Result or nil
						if type(c) == "table" and (c.Weight or 0) <= 0.5 then
							stored = true
							break
						end
					end
					if hrp.Parent then hrp.CFrame = back end
					unloading = false
					if stored then
						status.Text = "unload: cargo stored"
					else
						unloadBtn:SetAttribute("On", false)
						setActive(unloadBtn, unloadStroke, false)
						status.Text = "unload: bag full, turned off"
					end
				end
			end
		end
		task.wait(2)
	end
end)

unloadBtn.Activated:Connect(function()
	local on = not unloadBtn:GetAttribute("On")
	unloadBtn:SetAttribute("On", on)
	setActive(unloadBtn, unloadStroke, on)
	status.Text = on and "unload: watching cargo" or "unload: off"
end)

-- auto arena: the server runs the battle, we only queue it and wait for the result
local function arenaPreview()
	local ok, res = pcall(function() return request:InvokeServer("ArenaPreview") end)
	local r = ok and type(res) == "table" and res
	if r and r.Success and type(r.Result) == "table" and r.Result.Opponent then
		return r.Result
	end
	return nil
end

-- server rejects the start with "Pick at least 1 pet" when no team is saved
local function arenaTeam()
	local ok, res = pcall(function() return request:InvokeServer("GetPetPen") end)
	local pets = ok and type(res) == "table" and res.Success and res.Result and res.Result.Pets
	if type(pets) ~= "table" then return end
	table.sort(pets, function(a, b) return (a.BattlePower or 0) > (b.BattlePower or 0) end)
	local ids = {}
	for i = 1, math.min(3, #pets) do ids[i] = pets[i].PetId end
	if #ids == 0 then return end
	pcall(function() return request:InvokeServer("ArenaSetTeam", { PetIds = ids }) end)
end

local function arenaFight()
	local match = arenaPreview()
	if not match then return end

	arenaFighting = true
	local before = match.Me and match.Me.Trophies or 0
	status.Text = "arena: vs " .. (match.Opponent.Name or "?")

	local started = false
	for _ = 1, 12 do
		if not loopAlive or not arenaBtn:GetAttribute("On") then break end
		local ok, res = pcall(function() return request:InvokeServer("ArenaStart") end)
		local r = ok and type(res) == "table" and res
		if r and r.Success then
			started = true
			break
		end
		if r and r.Error and tostring(r.Error.Message):lower():find("pick") then arenaTeam() end
		task.wait(1.5)
	end
	if not started then
		arenaFighting = false
		status.Text = "arena: start failed"
		return
	end

	task.wait(4)

	local endsAt = os.clock() + 150
	while loopAlive and os.clock() < endsAt do
		if arenaPreview() then break end
		task.wait(3)
	end
	arenaFighting = false
	if not loopAlive then return end

	local after = arenaPreview()
	if after and after.Me then
		local delta = (after.Me.Trophies or 0) - before
		if delta > 0 then
			status.Text = "arena: win +" .. delta
		elseif delta < 0 then
			status.Text = "arena: loss " .. delta
		else
			status.Text = "arena: done"
		end
	end
end

task.spawn(function()
	while loopAlive do
		if arenaBtn:GetAttribute("On") and not unloading and not flying then
			arenaFight()
		end
		task.wait(1)
	end
end)

arenaBtn.Activated:Connect(function()
	local on = not arenaBtn:GetAttribute("On")
	arenaBtn:SetAttribute("On", on)
	setActive(arenaBtn, arenaStroke, on)
	status.Text = on and "arena: on" or "arena: off"
end)

antiBtn:SetAttribute("On", true)
setActive(antiBtn, antiStroke, true)
antiAfk = true

antiBtn.Activated:Connect(function()
	local on = not antiBtn:GetAttribute("On")
	antiBtn:SetAttribute("On", on)
	setActive(antiBtn, antiStroke, on)
	antiAfk = on
	status.Text = on and "anti afk: on" or "anti afk: off"
end)

-- boss notify: the game fires Remotes.BossEvent with {Kind, BossId, Name, Biome, Late}
local DEFAULT_HOOK = "https://discord.com/api/webhooks/1579854617427050629/zPNZXSCuqohic_9v1xYBh-bj5fP8OCyXiSFaMLXSRqSwkJvLIopNGSRlzP3fBDMsb4Bt"
local HOOK_FILE = "yx-boss-webhook.txt"

local function trimUrl(text)
	return (tostring(text or ""):gsub("%s+", ""))
end

local webhookUrl = ""
pcall(function()
	if isfile(HOOK_FILE) then webhookUrl = trimUrl(readfile(HOOK_FILE)) end
end)
if webhookUrl == "" then webhookUrl = DEFAULT_HOOK end
hookBox.Text = webhookUrl

-- http_request, not request: the local `request` below is the game's PetRequest remote
local function postHook(url, payload)
	return pcall(function()
		local res = http_request({
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(payload),
		})
		local code = type(res) == "table" and (res.StatusCode or res.statusCode) or nil
		return res, not code or code < 400
	end)
end

hookBox.FocusLost:Connect(function()
	webhookUrl = trimUrl(hookBox.Text)
	hookBox.Text = webhookUrl
	pcall(writefile, HOOK_FILE, webhookUrl)
	status.Text = webhookUrl ~= "" and "webhook: saved" or "webhook: empty"
end)

testRow.Activated:Connect(function()
	if webhookUrl == "" then
		status.Text = "webhook: paste url first"
		hookBox:CaptureFocus()
		return
	end
	status.Text = "webhook: sending test"
	task.spawn(function()
		local ok, _, good = postHook(webhookUrl, {
			username = "YX Panel",
			embeds = { {
				title = "Test notification",
				description = ("Server %s"):format(game.JobId),
				color = 16747556,
				timestamp = DateTime.now():ToIsoDate(),
			} },
		})
		status.Text = ok and good and "webhook: test sent" or "webhook: test failed"
	end)
end)

-- on by default: the panel only has to be loaded, not opened
notifyBtn:SetAttribute("On", true)
setActive(notifyBtn, notifyStroke, true)

notifyBtn.Activated:Connect(function()
	local on = not notifyBtn:GetAttribute("On")
	notifyBtn:SetAttribute("On", on)
	setActive(notifyBtn, notifyStroke, on)
	if on and webhookUrl == "" then
		status.Text = "webhook: paste url first"
		hookBox:CaptureFocus()
	else
		status.Text = on and "boss notify: on" or "boss notify: off"
	end
end)

local bossSeen = {}
local bossConn

local function bossEmbed(info)
	local id = tostring(info.BossId or info.Name or "?")
	local hp, maxHp, atk = workspace:GetAttribute("BossHp_" .. id), workspace:GetAttribute("BossMaxHp_" .. id), workspace:GetAttribute("BossAtk_" .. id)
	local lines = {
		("Island: **%s**"):format(tostring(info.Biome or "?")),
		("HP: %s / %s"):format(tostring(hp or "?"), tostring(maxHp or "?")),
		("ATK: %s"):format(tostring(atk or "?")),
		("ID: `%s`"):format(id),
	}
	return {
		username = "YX Panel",
		embeds = { {
			title = ("Boss spawned: %s"):format(tostring(info.Name or id)),
			description = table.concat(lines, "\n"),
			color = 16747556,
			footer = { text = ("W%s | %s | %d players"):format(tostring(workspace:GetAttribute("DuniaKe") or 1), game.JobId, #Players:GetPlayers()) },
			timestamp = DateTime.now():ToIsoDate(),
		} },
	}
end

task.spawn(function()
	local remotes = RS:WaitForChild("Remotes", 30)
	local remote = remotes and remotes:WaitForChild("BossEvent", 30)
	if not remote then return end
	bossConn = remote.OnClientEvent:Connect(function(info)
		if not notifyBtn:GetAttribute("On") or type(info) ~= "table" then return end
		-- Late = spawned before this client joined, the join banner already covers it
		if info.Kind ~= "Spawned" or info.Late then return end
		local id = tostring(info.BossId or info.Name)
		local now = os.clock()
		if bossSeen[id] and now - bossSeen[id] < 20 then return end
		bossSeen[id] = now
		status.Text = "boss notify: " .. tostring(info.Name or id)
		task.spawn(function()
			local ok, _, good = postHook(webhookUrl, bossEmbed(info))
			if not (ok and good) then status.Text = "webhook: send failed" end
		end)
	end)
end)

hitBtn.Activated:Connect(function()
	local on = not hitBtn:GetAttribute("On")
	hitBtn:SetAttribute("On", on)
	setActive(hitBtn, hitStroke, on)
	lastHit = 0
	status.Text = on and "hit: on" or "hit: off"
end)

stageBtn.Activated:Connect(function()
	local on = not stageBtn:GetAttribute("On")
	stageBtn:SetAttribute("On", on)
	setActive(stageBtn, stageStroke, on)
	lastStage = 0
	status.Text = on and "stage: on" or "stage: off"
end)

-- anti animation: stops every playing track and keeps the default animate script off
local antiAnim = false
local animTick = 0

local function stopAnims()
	local char = pl.Character
	if not char then return end
	local animate = char:FindFirstChild("Animate")
	if animate and animate:IsA("BaseScript") then animate.Disabled = true end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("Animator") then
			for _, track in ipairs(d:GetPlayingAnimationTracks()) do
				pcall(function() track:Stop(0) end)
			end
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	if not antiAnim then return end
	animTick += dt
	if animTick < 0.1 then return end
	animTick = 0
	stopAnims()
end)

animBtn.Activated:Connect(function()
	local on = not animBtn:GetAttribute("On")
	animBtn:SetAttribute("On", on)
	setActive(animBtn, animStroke, on)
	antiAnim = on
	if on then
		stopAnims()
		status.Text = "animation: off"
	else
		local char = pl.Character
		local animate = char and char:FindFirstChild("Animate")
		if animate and animate:IsA("BaseScript") then animate.Disabled = false end
		status.Text = "animation: on"
	end
end)

eggBtn.Activated:Connect(function()
	local on = not eggBtn:GetAttribute("On")
	eggBtn:SetAttribute("On", on)
	setActive(eggBtn, eggStroke, on)
	lastEgg = 0
	status.Text = on and "egg: on" or "egg: off"
end)

-- rebirth

local rebirthBusy = false

task.spawn(function()
	while loopAlive do
		if rebirthBtn:GetAttribute("On") and not rebirthBusy then
			rebirthBusy = true
			local ok, res = pcall(function() return request:InvokeServer("GetRebirth") end)
			if ok and type(res) == "table" and res.Success and type(res.Result) == "table" then
				local d = res.Result
				if d.CoinsOk then
					local ok2, res2 = pcall(function() return request:InvokeServer("Rebirth") end)
					if ok2 and type(res2) == "table" and res2.Success then
						status.Text = "rebirth: " .. tostring(res2.Result and res2.Result.Count or d.Count + 1) .. " done"
					else
						status.Text = "rebirth: failed"
					end
				else
					status.Text = "rebirth: need $" .. tostring(d.Next and d.Next.Coins or "?")
				end
			else
				status.Text = "rebirth: no data"
			end
			rebirthBusy = false
		end
		task.wait(4)
	end
end)

rebirthBtn.Activated:Connect(function()
	local on = not rebirthBtn:GetAttribute("On")
	rebirthBtn:SetAttribute("On", on)
	setActive(rebirthBtn, rebirthStroke, on)
	status.Text = on and "rebirth: watching" or "rebirth: off"
end)

-- charm

local function valuableCharm(charms, locks)
	if type(charms) ~= "table" then return end
	for i, charm in ipairs(charms) do
		if type(charm) == "table" and not (type(locks) == "table" and locks[i] == true) then
			local tier = charm.Tier
			local canon = charmCfg and charmCfg.CanonicalTier and charmCfg.CanonicalTier(tier) or tier
			if canon == "Legendary" or canon == "Ascended" or canon == "Celestial" then
				return canon, charm.Kind
			end
		end
	end
end

local function charmOff()
	charmBtn:SetAttribute("On", false)
	setActive(charmBtn, charmStroke, false)
end

local function rollCharm()
	if not selectedPet then
		status.Text = "charm: pick a pet"
		charmOff()
		return
	end
	if charmRolls >= CHARM_MAX then
		charmOff()
		status.Text = "charm: roll limit"
		return
	end

	local ok, res = pcall(function()
		return request:InvokeServer("RollCharms", { PetId = selectedPet.PetId })
	end)
	if not ok or type(res) ~= "table" then
		status.Text = "charm: request failed"
		return
	end
	if not res.Success then
		local err = res.Error
		status.Text = "charm: " .. tostring(type(err) == "table" and err.Message or err)
		charmOff()
		return
	end

	local r = res.Result
	if type(r) ~= "table" then return end
	charmRolls = charmRolls + 1
	status.Text = "charm: roll " .. charmRolls

	local tier, kind = valuableCharm(r.Charms, r.CharmLocks)
	if tier then
		charmOff()
		status.Text = "charm: " .. tier .. " " .. tostring(kind) .. " (lock it)"
	end
end

task.spawn(function()
	while loopAlive do
		if charmBtn:GetAttribute("On") then rollCharm() end
		task.wait(0.4)
	end
end)

charmBtn.Activated:Connect(function()
	local on = not charmBtn:GetAttribute("On")
	charmBtn:SetAttribute("On", on)
	setActive(charmBtn, charmStroke, on)
	if on then charmRolls = 0 end
	status.Text = on and "charm: rolling" or "charm: off"
end)

petBtn.Activated:Connect(function()
	islandList.Visible = false
	chevron.Text = "▾"
	if #PETS == 0 then
		status.Text = "charm: loading pets"
		return
	end
	petList.Visible = not petList.Visible
	petChevron.Text = petList.Visible and "▴" or "▾"
end)

islandBtn.Activated:Connect(function()
	petList.Visible = false
	petChevron.Text = "▾"
	islandList.Visible = not islandList.Visible
	chevron.Text = islandList.Visible and "▴" or "▾"
end)

-- bubble / header drag + panel placement

local function panelSize()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local w = math.clamp(vp.X * 0.62, 620, 940)
	local maxW = vp.X - 16
	if w > maxW then w = maxW end
	local h = w * 0.5
	local maxH = vp.Y - 24
	if h > maxH then
		h = maxH
		w = h * 2
	end
	return math.floor(w), math.floor(h)
end

local function layoutPanel()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local bx, by = bubble.AbsolutePosition.X, bubble.AbsolutePosition.Y
	local bw, bh = bubble.AbsoluteSize.X, bubble.AbsoluteSize.Y

	local w, h = panelSize()
	panel.Size = UDim2.fromOffset(w, h)

	local left = bx + bw - w
	local top = by - h - 8
	if top < 8 then top = by + bh + 8 end

	left = math.clamp(left, 8, math.max(8, vp.X - w - 8))
	top = math.clamp(top, 8, math.max(8, vp.Y - h - 8))

	panel.Position = UDim2.fromOffset(left - bx, top - by)
end

local function setPanel(open)
	if open then
		layoutPanel()
		panelScale.Scale = 0.94
		panel.Visible = true
		TweenService:Create(panelScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	else
		panel.Visible = false
		islandList.Visible = false
		petList.Visible = false
		chevron.Text = "▾"
		petChevron.Text = "▾"
	end
	bubbleLogo.Visible = not open
	bubble.Text = open and "×" or (logoImage and "" or "YX")
end

closeBtn.Activated:Connect(function()
	setPanel(false)
end)

local dragging, dragStart, dragBase, dragMoved

local function beginDrag(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	dragging = true
	dragMoved = false
	dragStart = input.Position
	dragBase = bubble.Position
	input.Changed:Connect(function()
		if input.UserInputState == Enum.UserInputState.End then
			dragging = false
			if panel.Visible then layoutPanel() end
		end
	end)
end

bubble.InputBegan:Connect(beginDrag)
header.InputBegan:Connect(beginDrag)

local dragConn = UIS.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local delta = input.Position - dragStart
	if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then dragMoved = true end
	bubble.Position = UDim2.new(dragBase.X.Scale, dragBase.X.Offset + delta.X, dragBase.Y.Scale, dragBase.Y.Offset + delta.Y)
	if panel.Visible then layoutPanel() end
end)

local viewportConn
local cam = workspace.CurrentCamera
if cam then
	viewportConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if panel.Visible then layoutPanel() end
	end)
end

bubble.Activated:Connect(function()
	if dragMoved then
		dragMoved = false
		return
	end
	setPanel(not panel.Visible)
end)

local function teardown()
	loopAlive = false
	antiAnim = false
	local char = pl.Character
	local animate = char and char:FindFirstChild("Animate")
	if animate and animate:IsA("BaseScript") then animate.Disabled = false end
	if bossConn then bossConn:Disconnect() bossConn = nil end
	if dragConn then dragConn:Disconnect() dragConn = nil end
	if viewportConn then viewportConn:Disconnect() viewportConn = nil end
	flyOff()
end

pl.CharacterRemoving:Connect(function()
	if not flying then status.Text = "respawn" end
end)

if STATE then STATE.onCleanup(teardown) end
