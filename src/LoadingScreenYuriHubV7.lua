local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local ICON_ASSET_ID = "rbxassetid://81069588413317"
local HUB_URLS = {
	"https://raw.githubusercontent.com/garitogameslive-ui/Yuri-hub-v7/main/src/yurihubv7.lua",
	"https://raw.githubusercontent.com/garitogameslive-ui/Yuri-Hub-v7/main/src/yurihubv7.lua",
}
local LOAD_DURATION = 1.6

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then return end

for _, name in ipairs({ "LoadingScreenYuriHubV7", "LoadingScreenYuriHubV6" }) do
	local old = playerGui:FindFirstChild(name)
	if old then pcall(function() old:Destroy() end) end
end

local gui = Instance.new("ScreenGui")
gui.Name = "LoadingScreenYuriHubV7"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = playerGui

local bg = Instance.new("Frame")
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.fromRGB(17, 10, 27)
bg.BorderSizePixel = 0
bg.Parent = gui

local icon = Instance.new("ImageLabel")
icon.AnchorPoint = Vector2.new(0.5, 0.5)
icon.Size = UDim2.new(0, 104, 0, 104)
icon.Position = UDim2.new(0.5, 0, 0.5, -26)
icon.BackgroundColor3 = Color3.fromRGB(45, 28, 66)
icon.Image = ICON_ASSET_ID
icon.ScaleType = Enum.ScaleType.Crop
icon.Parent = bg
Instance.new("UICorner", icon).CornerRadius = UDim.new(1, 0)

local stroke = Instance.new("UIStroke", icon)
stroke.Color = Color3.fromRGB(168, 85, 247)
stroke.Thickness = 2.5

local status = Instance.new("TextLabel")
status.Size = UDim2.new(0, 360, 0, 32)
status.Position = UDim2.new(0.5, -180, 0.5, 42)
status.BackgroundTransparency = 1
status.Text = "made by giselecorreglian • Yuri Hub v7"
status.TextColor3 = Color3.fromRGB(245, 235, 255)
status.Font = Enum.Font.GothamBold
status.TextSize = 14
status.Parent = bg

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0, 260, 0, 8)
barBg.Position = UDim2.new(0.5, -130, 0.5, 82)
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

local running = true
task.spawn(function()
	while running and icon.Parent do
		local t1 = TweenService:Create(icon, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Rotation = -10 })
		t1:Play(); t1.Completed:Wait()
		if not running then break end
		local t2 = TweenService:Create(icon, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Rotation = 10 })
		t2:Play(); t2.Completed:Wait()
	end
end)

local tw = TweenService:Create(barFill, TweenInfo.new(LOAD_DURATION, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 1) })
tw:Play()
tw.Completed:Wait()
running = false

local function fetchHub()
	for _, url in ipairs(HUB_URLS) do
		local ok, src = pcall(function() return game:HttpGet(url) end)
		if ok and type(src) == "string" and #src > 100 and not src:find("<!DOCTYPE html>", 1, true) then
			local fn, err = loadstring(src)
			if fn then return fn, url end
			warn("[YuriHubV7] loadstring falhou (" .. url .. "): " .. tostring(err))
		end
	end
	return nil, ""
end

local hubFn, usedUrl = fetchHub()

-- Destroi o loading ANTES de abrir a hub (nunca trava em Destroying:Wait)
if gui and gui.Parent then
	pcall(function() gui:Destroy() end)
end

if hubFn then
	local okRun, runErr = pcall(hubFn)
	if not okRun then
		warn("[YuriHubV7] Erro ao abrir hub (" .. usedUrl .. "): " .. tostring(runErr))
	end
else
	warn("[YuriHubV7] Nao achou yurihubv7.lua no GitHub; abrindo fallback local.")
	local errGui = Instance.new("ScreenGui")
	errGui.Name = "YuriHubV7_LoadError"
	errGui.ResetOnSpawn = false
	errGui.Parent = playerGui
	local box = Instance.new("TextLabel")
	box.Size = UDim2.new(0, 400, 0, 74)
	box.Position = UDim2.new(0.5, -200, 0.5, -37)
	box.BackgroundColor3 = Color3.fromRGB(33, 21, 49)
	box.TextColor3 = Color3.fromRGB(247, 238, 255)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 12
	box.TextWrapped = true
	box.Text = "404 em src/yurihubv7.lua na branch main.\nConfira o nome do arquivo no GitHub."
	box.Parent = errGui
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
	task.delay(5, function() if errGui.Parent then errGui:Destroy() end end)
end
