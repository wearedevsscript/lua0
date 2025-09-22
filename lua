-- Visual Loader (Compact, Movable, 2-min bar, separate badge-style 7s notification)
-- Purely visual UI. Place/run as a LocalScript context (uses only standard Roblox APIs).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local TOTAL_SECONDS = 120
local NOTICE_SECONDS = 7
local NOTICE_TEXT = "If script doesn't pop up in a few seconds, please re-execute in a different server."

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Clean old UIs if present
for _, n in ipairs({"VisualLoader", "VisualNotice"}) do
	local old = playerGui:FindFirstChild(n)
	if old then old:Destroy() end
end

-- ===== Loader ScreenGui =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VisualLoader"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
screenGui.Parent = playerGui

-- Main Frame (compact)
local frame = Instance.new("Frame")
frame.Name = "LoaderFrame"
frame.Size = UDim2.new(0, 320, 0, 110)
frame.Position = UDim2.new(0.5, -160, 0.5, -55)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

-- Style
local corner = Instance.new("UICorner", frame)
corner.CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 1
stroke.Color = Color3.fromRGB(60, 60, 60)
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Make frame draggable
do
	local dragging = false
	local dragStart, startPos
	local function update(input)
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			update(input)
		end
	end)
end

-- Status texts
local status1 = Instance.new("TextLabel")
status1.Size = UDim2.new(1, -20, 0, 22)
status1.Position = UDim2.new(0, 10, 0, 12)
status1.BackgroundTransparency = 1
status1.Text = "Loading, please wait..."
status1.Font = Enum.Font.Gotham
status1.TextSize = 16
status1.TextColor3 = Color3.fromRGB(225, 225, 225)
status1.TextXAlignment = Enum.TextXAlignment.Center
status1.Parent = frame

local status2 = Instance.new("TextLabel")
status2.Size = UDim2.new(1, -20, 0, 20)
status2.Position = UDim2.new(0, 10, 0, 36)
status2.BackgroundTransparency = 1
status2.Text = "Parsing script to bypass anti cheat"
status2.Font = Enum.Font.Gotham
status2.TextSize = 14
status2.TextColor3 = Color3.fromRGB(180, 180, 180)
status2.TextXAlignment = Enum.TextXAlignment.Center
status2.Parent = frame

-- Progress bar
local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -40, 0, 12)
barBg.Position = UDim2.new(0, 20, 0, 74)
barBg.BackgroundColor3 = Color3.fromRGB(48, 48, 48)
barBg.BorderSizePixel = 0
barBg.Parent = frame
Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 6)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 6)

local fillStroke = Instance.new("UIStroke", barFill)
fillStroke.Thickness = 1
fillStroke.Color = Color3.fromRGB(200, 220, 255)

-- Animate progress (2 minutes)
task.spawn(function()
	local tween = TweenService:Create(barFill, TweenInfo.new(TOTAL_SECONDS, Enum.EasingStyle.Linear), { Size = UDim2.new(1, 0, 1, 0) })
	tween:Play()
	tween.Completed:Wait()

	-- Close loader
	screenGui:Destroy()

	-- ===== Badge-style Notification =====
	local noteGui = Instance.new("ScreenGui")
	noteGui.Name = "VisualNotice"
	noteGui.IgnoreGuiInset = true
	noteGui.ResetOnSpawn = false
	noteGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	noteGui.Parent = playerGui

	local note = Instance.new("Frame")
	note.Size = UDim2.new(0, 280, 0, 60)
	note.Position = UDim2.new(1, 300, 1, -120) -- off-screen (to the right)
	note.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	note.BorderSizePixel = 0
	note.Parent = noteGui
	Instance.new("UICorner", note).CornerRadius = UDim.new(0, 8)
	local stroke = Instance.new("UIStroke", note)
	stroke.Thickness = 1
	stroke.Color = Color3.fromRGB(60, 60, 60)

	local nText = Instance.new("TextLabel")
	nText.Size = UDim2.new(1, -20, 1, 0)
	nText.Position = UDim2.new(0, 10, 0, 0)
	nText.BackgroundTransparency = 1
	nText.TextWrapped = true
	nText.TextXAlignment = Enum.TextXAlignment.Left
	nText.Font = Enum.Font.GothamSemibold
	nText.TextSize = 15
	nText.TextColor3 = Color3.fromRGB(255, 255, 255)
	nText.Text = NOTICE_TEXT
	nText.Parent = note

	-- Slide in
	TweenService:Create(note, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = UDim2.new(1, -300, 1, -120) }):Play()

	-- Stay
	task.wait(NOTICE_SECONDS)

	-- Slide out
	local out = TweenService:Create(note, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		{ Position = UDim2.new(1, 300, 1, -120) })
	out:Play()
	out.Completed:Wait()

	noteGui:Destroy()
end)


