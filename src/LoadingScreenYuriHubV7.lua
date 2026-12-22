local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local TextChatService = game:GetService("TextChatService")

local VirtualInputManager = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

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

for _, name in ipairs({ "LoadingScreenYuriHubV7", "LoadingScreenYuriHubV6", "YuriHubV7_LoadError", "YuriHub_Dbg" }) do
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

local function openLocalFallbackHub()
	local oldHub = playerGui:FindFirstChild("YuriHubV7")
	if oldHub then pcall(function() oldHub:Destroy() end) end

	local theme = {
		bg = Color3.fromRGB(26, 16, 39),
		top = Color3.fromRGB(17, 10, 27),
		side = Color3.fromRGB(20, 12, 31),
		content = Color3.fromRGB(33, 21, 49),
		row = Color3.fromRGB(45, 28, 66),
		accent = Color3.fromRGB(168, 85, 247),
		accentStrong = Color3.fromRGB(124, 58, 237),
		soft = Color3.fromRGB(216, 180, 254),
	}

	local hGui = Instance.new("ScreenGui")
	hGui.Name = "YuriHubV7"
	hGui.ResetOnSpawn = false
	hGui.IgnoreGuiInset = true
	hGui.DisplayOrder = 70
	hGui.Parent = playerGui

	local main = Instance.new("Frame")
	main.Size = UDim2.new(0, 560, 0, 370)
	main.Position = UDim2.new(0.5, -280, 0.5, -185)
	main.BackgroundColor3 = theme.bg
	main.BorderSizePixel = 0
	main.Active = true
	main.Draggable = true
	main.Parent = hGui
	Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
	local mStroke = Instance.new("UIStroke", main); mStroke.Color = theme.accent; mStroke.Thickness = 1.4

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 46)
	top.BackgroundColor3 = theme.top
	top.BorderSizePixel = 0
	top.Parent = main
	Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)

	local ico = Instance.new("ImageLabel")
	ico.Size = UDim2.new(0, 28, 0, 28)
	ico.Position = UDim2.new(0, 12, 0.5, -14)
	ico.BackgroundColor3 = theme.row
	ico.Image = ICON_ASSET_ID
	ico.ScaleType = Enum.ScaleType.Crop
	ico.Parent = top
	Instance.new("UICorner", ico).CornerRadius = UDim.new(1, 0)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -110, 1, 0)
	title.Position = UDim2.new(0, 48, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = "Yuri Hub v7 • giselecorreglian"
	title.TextColor3 = Color3.fromRGB(247, 238, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = top

	local miniCircle = Instance.new("ImageButton")
	miniCircle.Size = UDim2.new(0, 56, 0, 56)
	miniCircle.Position = UDim2.new(0, 18, 1, -76)
	miniCircle.BackgroundColor3 = theme.bg
	miniCircle.Image = ICON_ASSET_ID
	miniCircle.ScaleType = Enum.ScaleType.Crop
	miniCircle.Active = true
	miniCircle.Draggable = true
	miniCircle.Visible = false
	miniCircle.Parent = hGui
	Instance.new("UICorner", miniCircle).CornerRadius = UDim.new(1, 0)
	local cStroke = Instance.new("UIStroke", miniCircle); cStroke.Color = theme.accent; cStroke.Thickness = 2.5

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.new(0, 28, 0, 28)
	minBtn.Position = UDim2.new(1, -68, 0.5, -14)
	minBtn.BackgroundColor3 = theme.accentStrong
	minBtn.Text = "-"
	minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	minBtn.Font = Enum.Font.GothamBold
	minBtn.Parent = top
	Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 28, 0, 28)
	closeBtn.Position = UDim2.new(1, -36, 0.5, -14)
	closeBtn.BackgroundColor3 = Color3.fromRGB(139, 44, 118)
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.Parent = top
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

	local body = Instance.new("ScrollingFrame")
	body.Size = UDim2.new(1, -20, 1, -60)
	body.Position = UDim2.new(0, 10, 0, 52)
	body.BackgroundTransparency = 1
	body.ScrollBarThickness = 4
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.CanvasSize = UDim2.new(0, 0, 0, 0)
	body.Parent = main
	Instance.new("UIListLayout", body).Padding = UDim.new(0, 7)

	local function addBtn(label, tag, cb)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 40)
		row.BackgroundColor3 = theme.row
		row.BorderSizePixel = 0
		row.Parent = body
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -110, 1, 0); l.Position = UDim2.new(0, 10, 0, 0)
		l.BackgroundTransparency = 1; l.Text = label; l.TextColor3 = Color3.fromRGB(245, 235, 255)
		l.Font = Enum.Font.GothamSemibold; l.TextSize = 12; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = row
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 88, 0, 26); b.Position = UDim2.new(1, -96, 0.5, -13)
		b.BackgroundColor3 = theme.accentStrong; b.Text = tag; b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Parent = row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
	end

	local airFloor, noclipConn, jumpConn = nil, nil, nil
	local function clearFloor() if airFloor and airFloor.Parent then airFloor:Destroy() end; airFloor = nil end

	addBtn("Cartoon Fall: Andar no ar (2048)", "Toggle", function()
		if airFloor then clearFloor(); return end
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local p = Instance.new("Part"); p.Name = "YuriHub_CartoonAirFloor"; p.Size = Vector3.new(2048, 0.8, 2048)
			p.Anchored = true; p.Transparency = 1; p.CFrame = CFrame.new(root.Position.X, root.Position.Y - 3.3, root.Position.Z); p.Parent = workspace
			airFloor = p
		end
	end)
	addBtn("Cartoon Fall: /e wave", "Tchau", function()
		pcall(function()
			if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
				local ch = TextChatService:FindFirstChild("TextChannels")
				local gen = ch and ch:FindFirstChild("RBXGeneral")
				if gen and gen.SendAsync then gen:SendAsync("/e wave"); return end
			end
			player:Chat("/e wave")
		end)
	end)
	addBtn("Noclip", "Toggle", function()
		if noclipConn then noclipConn:Disconnect(); noclipConn = nil; return end
		noclipConn = RunService.Stepped:Connect(function()
			local c = player.Character; if not c then return end
			for _, pt in ipairs(c:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide = false end end
		end)
	end)
	addBtn("Infinite Jump", "Toggle", function()
		if jumpConn then jumpConn:Disconnect(); jumpConn = nil; return end
		jumpConn = UserInputService.JumpRequest:Connect(function()
			local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end)
	addBtn("MM2: TP GunDrop", "Ir", function()
		local g = workspace:FindFirstChild("GunDrop", true)
		local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if g and g:IsA("BasePart") and r then r.CFrame = g.CFrame + Vector3.new(0, 3, 0) end
	end)
	addBtn("FTAP: Dash Frente", "Dash", function()
		local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if r then r.AssemblyLinearVelocity = r.CFrame.LookVector * 85 + Vector3.new(0, 12, 0) end
	end)
	addBtn("Blade Ball: Speed 42", "Ativar", function()
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = 42 end
	end)
	addBtn("Rejoin Servidor", "Rejoin", function()
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end)
	end)

	minBtn.MouseButton1Click:Connect(function() main.Visible = false; miniCircle.Visible = true end)
	miniCircle.MouseButton1Click:Connect(function() main.Visible = true; miniCircle.Visible = false end)
	closeBtn.MouseButton1Click:Connect(function()
		if noclipConn then noclipConn:Disconnect() end
		if jumpConn then jumpConn:Disconnect() end
		clearFloor()
		hGui:Destroy()
	end)
end

local hubFn = nil
for _, url in ipairs(HUB_URLS) do
	local ok, src = pcall(function() return game:HttpGet(url) end)
	if ok and type(src) == "string" and #src > 100 and not src:find("<!DOCTYPE html>", 1, true) then
		local fn = loadstring(src)
		if type(fn) == "function" then
			hubFn = fn
			break
		end
	end
end

if gui and gui.Parent then
	pcall(function() gui:Destroy() end)
end

if hubFn then
	local okRun = pcall(hubFn)
	if not okRun then
		openLocalFallbackHub()
	end
else
	openLocalFallbackHub()
end
