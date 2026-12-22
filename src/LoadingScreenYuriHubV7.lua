local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local ICON_ASSET_ID = "rbxassetid://81069588413317"
local HUB_URL = "https://raw.githubusercontent.com/garitogameslive-ui/Yuri-Hub-v7/main/src/yurihubv7.lua"
local LOAD_DURATION = 2.0

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")

local oldLoading = playerGui:FindFirstChild("LoadingScreenYuriHubV7")
if oldLoading then oldLoading:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "LoadingScreenYuriHubV7"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local bg = Instance.new("Frame")
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.fromRGB(17, 10, 27)
bg.BorderSizePixel = 0
bg.Parent = gui

-- Intro: "made by" -> "giselecorreglian"
local introFrame = Instance.new("Frame")
introFrame.Size = UDim2.fromScale(1, 1)
introFrame.BackgroundTransparency = 1
introFrame.Parent = bg

local madeByLbl = Instance.new("TextLabel")
madeByLbl.AnchorPoint = Vector2.new(0.5, 0.5)
madeByLbl.Size = UDim2.new(0, 380, 0, 36)
madeByLbl.Position = UDim2.new(0.5, 0, 0.5, -18)
madeByLbl.BackgroundTransparency = 1
madeByLbl.Text = "made by"
madeByLbl.TextColor3 = Color3.fromRGB(216, 180, 254)
madeByLbl.Font = Enum.Font.GothamMedium
madeByLbl.TextSize = 20
madeByLbl.TextTransparency = 1
madeByLbl.Parent = introFrame

local authorLbl = Instance.new("TextLabel")
authorLbl.AnchorPoint = Vector2.new(0.5, 0.5)
authorLbl.Size = UDim2.new(0, 420, 0, 46)
authorLbl.Position = UDim2.new(0.5, 0, 0.5, 18)
authorLbl.BackgroundTransparency = 1
authorLbl.Text = "giselecorreglian"
authorLbl.TextColor3 = Color3.fromRGB(245, 235, 255)
authorLbl.Font = Enum.Font.GothamBold
authorLbl.TextSize = 30
authorLbl.TextTransparency = 1
authorLbl.Parent = introFrame

local t1 = TweenService:Create(madeByLbl, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 })
t1:Play(); t1.Completed:Wait()
task.wait(0.35)

local t2 = TweenService:Create(authorLbl, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { TextTransparency = 0 })
t2:Play(); t2.Completed:Wait()
task.wait(1.0)

local tOut1 = TweenService:Create(madeByLbl, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 })
local tOut2 = TweenService:Create(authorLbl, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 })
tOut1:Play(); tOut2:Play()
tOut2.Completed:Wait()
introFrame:Destroy()

-- Tela de loading da Yuri Hub v7
local icon = Instance.new("ImageLabel")
icon.AnchorPoint = Vector2.new(0.5, 0.5)
icon.Size = UDim2.new(0, 108, 0, 108)
icon.Position = UDim2.new(0.5, 0, 0.5, -24)
icon.BackgroundColor3 = Color3.fromRGB(45, 28, 66)
icon.Image = ICON_ASSET_ID
icon.ScaleType = Enum.ScaleType.Crop
icon.ImageTransparency = 1
icon.Parent = bg
Instance.new("UICorner", icon).CornerRadius = UDim.new(1, 0)

local stroke = Instance.new("UIStroke", icon)
stroke.Color = Color3.fromRGB(168, 85, 247)
stroke.Thickness = 2.5

local status = Instance.new("TextLabel")
status.Size = UDim2.new(0, 340, 0, 30)
status.Position = UDim2.new(0.5, -170, 0.5, 48)
status.BackgroundTransparency = 1
status.Text = "Carregando Yuri Hub v7..."
status.TextColor3 = Color3.fromRGB(245, 235, 255)
status.Font = Enum.Font.GothamBold
status.TextSize = 14
status.TextTransparency = 1
status.Parent = bg

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0, 260, 0, 8)
barBg.Position = UDim2.new(0.5, -130, 0.5, 86)
barBg.BackgroundColor3 = Color3.fromRGB(33, 21, 49)
barBg.BorderSizePixel = 0
barBg.Parent = bg
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

TweenService:Create(icon, TweenInfo.new(0.35), { ImageTransparency = 0 }):Play()
TweenService:Create(status, TweenInfo.new(0.35), { TextTransparency = 0 }):Play()

local running = true
task.spawn(function()
	while running and icon.Parent do
		local r1 = TweenService:Create(icon, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Rotation = -10 })
		r1:Play(); r1.Completed:Wait()
		if not running then break end
		local r2 = TweenService:Create(icon, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Rotation = 10 })
		r2:Play(); r2.Completed:Wait()
	end
end)

local tw = TweenService:Create(barFill, TweenInfo.new(LOAD_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 1) })
tw:Play()
tw.Completed:Wait()
running = false

local okSrc, src = pcall(function()
	return game:HttpGet(HUB_URL .. "?t=" .. tostring(os.time()))
end)

gui:Destroy()

if okSrc and type(src) == "string" and #src > 20 and not src:find("<!DOCTYPE html>", 1, true) then
	local fn, err = loadstring(src)
	if fn then
		task.spawn(fn)
	else
		warn("[YuriHubV7] Erro de sintaxe: " .. tostring(err))
	end
else
	warn("[YuriHubV7] Falha ao baixar yurihubv7.lua: " .. tostring(src))
end
