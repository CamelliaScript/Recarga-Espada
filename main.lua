-- LocalScript (StarterPlayerScripts)
-- Cooldown Bar para Emerald Greatsword

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

----------------------------------------------------
-- CONFIG
----------------------------------------------------
local TOOL_NAME = "Emerald Greatsword"
local COOLDOWN_TIME = 1.90

----------------------------------------------------
-- COLORES
----------------------------------------------------
local COLOR_EMERALD = Color3.fromRGB(80, 220, 150)
local OUTLINE_WHITE = Color3.fromRGB(255, 255, 255)

----------------------------------------------------
-- GUI
----------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "EmeraldCooldownBar"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0, 44, 0, 9) 
barBg.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
barBg.BorderSizePixel = 2
barBg.Visible = false
barBg.Parent = gui

local bgCorner = Instance.new("UICorner", barBg)
bgCorner.CornerRadius = UDim.new(1, 0)

local bgStroke = Instance.new("UIStroke")
bgStroke.Color = OUTLINE_WHITE
bgStroke.Thickness = 2
bgStroke.Parent = barBg

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = COLOR_EMERALD
barFill.BorderSizePixel = 0
barFill.Parent = barBg

local fillCorner = Instance.new("UICorner", barFill)
fillCorner.CornerRadius = UDim.new(1, 0)

----------------------------------------------------
-- LÓGICA
----------------------------------------------------
local lastUse = 0
local inCooldown = false
local toolConnection

local function startCooldown()
	if inCooldown then return end
	inCooldown = true
	lastUse = tick()

	barFill.Size = UDim2.new(0, 0, 1, 0)
	barBg.Visible = true
end

RunService.RenderStepped:Connect(function()
	-- seguir al cursor
	barBg.Position = UDim2.new(
		0, Mouse.X - barBg.Size.X.Offset / 2,
		0, Mouse.Y + 18
	)

	if not inCooldown then return end

	local elapsed = tick() - lastUse
	local progress = math.clamp(elapsed / COOLDOWN_TIME, 0, 1)

	barFill.Size = UDim2.new(progress, 0, 1, 0)

	if progress >= 1 then
		inCooldown = false
		barBg.Visible = false
	end
end)

----------------------------------------------------
-- TOOL HOOK
----------------------------------------------------
local function hookTool(tool)
	if tool:IsA("Tool") and tool.Name == TOOL_NAME then
		if toolConnection then
			toolConnection:Disconnect()
		end

		toolConnection = tool.Activated:Connect(function()
			startCooldown()
		end)
	end
end

local function onCharacter(char)
	if toolConnection then
		toolConnection:Disconnect()
		toolConnection = nil
	end

	char.ChildAdded:Connect(hookTool)

	for _, v in ipairs(char:GetChildren()) do
		hookTool(v)
	end
end

LP.CharacterAdded:Connect(onCharacter)
if LP.Character then
	onCharacter(LP.Character)
end
