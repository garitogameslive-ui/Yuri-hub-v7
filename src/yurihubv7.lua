local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")
local TextChatService = game:GetService("TextChatService")
local HttpService = game:GetService("HttpService")

local ICON_ASSET_ID = "rbxassetid://81069588413317"
local HUB_VERSION = "v7"
local REPO_BASE_URL = "https://raw.githubusercontent.com/garitogameslive-ui/Yuri-Hub-v7/main/src/"
local GAMES_BASE_URL = REPO_BASE_URL .. "games/"
local CARTOON_FALL_URL = REPO_BASE_URL .. "anim/R6CartoonFall.lua"
local CONFIG_FILE_PATH = "YuriHubV7/config.json"

local GAME_MODULES = {
	{ code = "MM2", slug = "mm2", name = "Murder Mystery 2", desc = "Auto Farm Coins, GunDrop e TP" },
	{ code = "PGY", slug = "pgy", name = "Piggy", desc = "Modulo src/games/pgy.lua" },
	{ code = "SPD", slug = "spd", name = "Spider", desc = "Modulo src/games/spd.lua" },
	{ code = "DRS", slug = "drs", name = "Doors", desc = "Modulo src/games/drs.lua" },
	{ code = "MES", slug = "mes", name = "Meme Sea", desc = "Modulo src/games/mes.lua" },
	{ code = "FTAP", slug = "ftap", name = "Fling Things And People", desc = "Resonance preset: Dash e Jump" },
	{ code = "NDS", slug = "nds", name = "Natural Disaster Survival", desc = "Modulo src/games/nds.lua" },
}

local THEMES = {
	lilas = {
		label = "Lilas Neon",
		bg = Color3.fromRGB(26, 16, 39),
		top = Color3.fromRGB(17, 10, 27),
		side = Color3.fromRGB(20, 12, 31),
		content = Color3.fromRGB(33, 21, 49),
		row = Color3.fromRGB(45, 28, 66),
		accent = Color3.fromRGB(168, 85, 247),
		accentStrong = Color3.fromRGB(124, 58, 237),
		textSoft = Color3.fromRGB(216, 180, 254),
	},
	cyber = {
		label = "Cyber Roxo",
		bg = Color3.fromRGB(18, 13, 36),
		top = Color3.fromRGB(11, 8, 24),
		side = Color3.fromRGB(15, 11, 30),
		content = Color3.fromRGB(25, 19, 48),
		row = Color3.fromRGB(37, 28, 68),
		accent = Color3.fromRGB(217, 70, 239),
		accentStrong = Color3.fromRGB(147, 51, 234),
		textSoft = Color3.fromRGB(245, 208, 254),
	},
	dark = {
		label = "Dark Contraste",
		bg = Color3.fromRGB(16, 16, 22),
		top = Color3.fromRGB(10, 10, 14),
		side = Color3.fromRGB(13, 13, 18),
		content = Color3.fromRGB(22, 22, 30),
		row = Color3.fromRGB(32, 32, 43),
		accent = Color3.fromRGB(139, 92, 246),
		accentStrong = Color3.fromRGB(91, 33, 182),
		textSoft = Color3.fromRGB(196, 181, 253),
	},
}

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")

for _, name in ipairs({ "YuriHubV6", "YuriHubV7" }) do
	local old = playerGui:FindFirstChild(name)
	if old then old:Destroy() end
end

for _, name in ipairs({ "LoadingScreenYuriHubV6", "LoadingScreenYuriHubV7" }) do
	local lGui = playerGui:FindFirstChild(name)
	if lGui then lGui.Destroying:Wait() end
end

local savedConfig = { theme = "lilas", keybind = "F8", soundEnabled = true }
local function loadConfig()
	if type(isfile) == "function" and type(readfile) == "function" then
		pcall(function()
			if isfile(CONFIG_FILE_PATH) then
				local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE_PATH))
				if type(decoded) == "table" then
					if THEMES[decoded.theme] then savedConfig.theme = decoded.theme end
					if type(decoded.keybind) == "string" then savedConfig.keybind = decoded.keybind end
					if type(decoded.soundEnabled) == "boolean" then savedConfig.soundEnabled = decoded.soundEnabled end
				end
			end
		end)
	end
end

local function saveConfig()
	if type(writefile) == "function" then
		pcall(function()
			if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("YuriHubV7") then
				makefolder("YuriHubV7")
			end
			writefile(CONFIG_FILE_PATH, HttpService:JSONEncode(savedConfig))
		end)
	end
end
loadConfig()

local hubToggleKey = Enum.KeyCode[savedConfig.keybind] or Enum.KeyCode.F8

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "YuriHubV7"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 50
screenGui.Parent = playerGui

local destroyed = false
local connections = {}
local function trackConn(conn)
	if conn then table.insert(connections, conn) end
	return conn
end

local soundEnabled = savedConfig.soundEnabled
local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxassetid://9118823101"
clickSound.Volume = 0.25
clickSound.Parent = SoundService

local function playClick()
	if destroyed or not soundEnabled then return end
	pcall(function() clickSound:Play() end)
end

local logHistory, logLabels = {}, {}
local function pushLog(msg)
	local stamp = os.date("%H:%M:%S")
	table.insert(logHistory, 1, "[" .. stamp .. "] " .. tostring(msg))
	if #logHistory > 24 then table.remove(logHistory) end
	for i, lbl in ipairs(logLabels) do
		if lbl and lbl.Parent then lbl.Text = logHistory[i] or "" end
	end
end

local activeTheme = THEMES[savedConfig.theme] or THEMES.lilas
local themeTargets = { bg = {}, top = {}, side = {}, content = {}, row = {}, accent = {}, accentStrong = {}, textSoft = {} }
local function registerTheme(bucket, inst, prop)
	table.insert(themeTargets[bucket], { inst = inst, prop = prop })
end
local function applyTheme(key)
	if destroyed then return end
	local t = THEMES[key] or THEMES.lilas
	activeTheme = t
	savedConfig.theme = key
	saveConfig()
	for bucket, list in pairs(themeTargets) do
		local col = t[bucket]
		for _, item in ipairs(list) do
			if item.inst and item.inst.Parent then
				TweenService:Create(item.inst, TweenInfo.new(0.2), { [item.prop] = col }):Play()
			end
		end
	end
end

-- Toasts v7 com icone da Yuri e barra de tempo
local notifyHolder = Instance.new("Frame")
notifyHolder.Size = UDim2.new(0, 320, 1, -24)
notifyHolder.Position = UDim2.new(1, -334, 0, 12)
notifyHolder.BackgroundTransparency = 1
notifyHolder.Parent = screenGui
local notifyLayout = Instance.new("UIListLayout")
notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
notifyLayout.Padding = UDim.new(0, 8)
notifyLayout.Parent = notifyHolder

local function notify(msg)
	if destroyed then return end
	pushLog(msg)
	local toast = Instance.new("Frame")
	toast.Size = UDim2.new(1, 0, 0, 50)
	toast.BackgroundColor3 = activeTheme.top
	toast.BorderSizePixel = 0
	toast.ClipsDescendants = true
	toast.Parent = notifyHolder
	Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 9)
	local stroke = Instance.new("UIStroke", toast)
	stroke.Color = activeTheme.accent
	stroke.Thickness = 1

	local ico = Instance.new("ImageLabel")
	ico.Size = UDim2.new(0, 28, 0, 28)
	ico.Position = UDim2.new(0, 10, 0.5, -14)
	ico.BackgroundColor3 = activeTheme.row
	ico.Image = ICON_ASSET_ID
	ico.ScaleType = Enum.ScaleType.Crop
	ico.Parent = toast
	Instance.new("UICorner", ico).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -50, 1, -6)
	lbl.Position = UDim2.new(0, 44, 0, 2)
	lbl.BackgroundTransparency = 1
	lbl.Text = msg
	lbl.TextColor3 = Color3.fromRGB(247, 238, 255)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextWrapped = true
	lbl.Parent = toast

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 3)
	bar.Position = UDim2.new(0, 0, 1, -3)
	bar.BackgroundColor3 = activeTheme.accent
	bar.BorderSizePixel = 0
	bar.Parent = toast
	TweenService:Create(bar, TweenInfo.new(2.8, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 3) }):Play()

	task.delay(2.85, function()
		if destroyed or not toast or not toast.Parent then return end
		toast:Destroy()
	end)
end

-- Janela principal
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 600, 0, 396)
mainFrame.Position = UDim2.new(0.5, -300, 0.5, -198)
mainFrame.BackgroundColor3 = activeTheme.bg
mainFrame.BorderSizePixel = 0; mainFrame.Active = true; mainFrame.Draggable = true; mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12); registerTheme("bg", mainFrame, "BackgroundColor3")

local uiScale = Instance.new("UIScale"); uiScale.Scale = 1; uiScale.Parent = mainFrame
local mainStroke = Instance.new("UIStroke", mainFrame); mainStroke.Color = activeTheme.accent; mainStroke.Thickness = 1.4; mainStroke.Transparency = 0.2; registerTheme("accent", mainStroke, "Color")

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 48); topBar.BackgroundColor3 = activeTheme.top; topBar.BorderSizePixel = 0; topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12); registerTheme("top", topBar, "BackgroundColor3")

local topIcon = Instance.new("ImageLabel")
topIcon.Size = UDim2.new(0, 30, 0, 30); topIcon.Position = UDim2.new(0, 12, 0.5, -15); topIcon.BackgroundColor3 = activeTheme.row
topIcon.Image = ICON_ASSET_ID; topIcon.ScaleType = Enum.ScaleType.Crop; topIcon.Parent = topBar
Instance.new("UICorner", topIcon).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 175, 1, 0); title.Position = UDim2.new(0, 50, 0, 0); title.BackgroundTransparency = 1
title.Text = "Yuri Hub " .. HUB_VERSION; title.TextColor3 = Color3.fromRGB(247, 238, 255); title.Font = Enum.Font.GothamBold; title.TextSize = 15; title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = topBar

local badge = Instance.new("TextLabel")
badge.Size = UDim2.new(0, 74, 0, 22); badge.Position = UDim2.new(0, 168, 0.5, -11); badge.BackgroundColor3 = activeTheme.accentStrong
badge.Text = "v7 PRO"; badge.TextColor3 = Color3.fromRGB(245, 235, 255); badge.Font = Enum.Font.GothamBold; badge.TextSize = 10; badge.Parent = topBar
Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0); registerTheme("accentStrong", badge, "BackgroundColor3")

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 30, 0, 30); minBtn.Position = UDim2.new(1, -74, 0.5, -15); minBtn.BackgroundColor3 = activeTheme.accentStrong
minBtn.Text = "-"; minBtn.TextColor3 = Color3.fromRGB(255, 255, 255); minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 16; minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7); registerTheme("accentStrong", minBtn, "BackgroundColor3")

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30); closeBtn.Position = UDim2.new(1, -40, 0.5, -15); closeBtn.BackgroundColor3 = Color3.fromRGB(139, 44, 118)
closeBtn.Text = "X"; closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255); closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 13; closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)

-- Circulo flutuante da Yuri
local miniIconBtn = Instance.new("ImageButton")
miniIconBtn.Name = "YuriMiniCircle"; miniIconBtn.Size = UDim2.new(0, 58, 0, 58); miniIconBtn.Position = UDim2.new(0, 18, 1, -78)
miniIconBtn.BackgroundColor3 = activeTheme.bg; miniIconBtn.Image = ICON_ASSET_ID; miniIconBtn.ScaleType = Enum.ScaleType.Crop
miniIconBtn.Active = true; miniIconBtn.Draggable = true; miniIconBtn.Visible = false; miniIconBtn.Parent = screenGui
Instance.new("UICorner", miniIconBtn).CornerRadius = UDim.new(1, 0); registerTheme("bg", miniIconBtn, "BackgroundColor3")
local miniStroke = Instance.new("UIStroke", miniIconBtn); miniStroke.Color = activeTheme.accent; miniStroke.Thickness = 2.5; registerTheme("accent", miniStroke, "Color")

local defaultDeviceScale = 1.0
local isAnimatingHub = false

local function clampMainFrame()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local s = uiScale.Scale
	local w, h = mainFrame.AbsoluteSize.X * s, mainFrame.AbsoluteSize.Y * s
	local x = math.clamp(mainFrame.Position.X.Offset, 12, math.max(12, vp.X - math.min(w, vp.X - 24)))
	local y = math.clamp(mainFrame.Position.Y.Offset, 12, math.max(12, vp.Y - math.min(h, vp.Y - 24)))
	mainFrame.Position = UDim2.new(0, x, 0, y)
end

local function setHubVisible(vis)
	if destroyed or isAnimatingHub then return end
	isAnimatingHub = true
	playClick()
	if vis then
		clampMainFrame()
		mainFrame.Visible = true; miniIconBtn.Visible = false
		uiScale.Scale = defaultDeviceScale * 0.85; mainFrame.BackgroundTransparency = 0.25
		local tS = TweenService:Create(uiScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = defaultDeviceScale })
		local tB = TweenService:Create(mainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 })
		tS:Play(); tB:Play(); tS.Completed:Wait()
	else
		local tS = TweenService:Create(uiScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = defaultDeviceScale * 0.82 })
		local tB = TweenService:Create(mainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 0.35 })
		tS:Play(); tB:Play(); tS.Completed:Wait()
		mainFrame.Visible = false; mainFrame.BackgroundTransparency = 0; uiScale.Scale = defaultDeviceScale
		miniIconBtn.Visible = true; miniIconBtn.ImageTransparency = 0.3
		local orig = miniIconBtn.Size
		miniIconBtn.Size = UDim2.new(0, math.floor(orig.X.Offset * 0.72), 0, math.floor(orig.Y.Offset * 0.72))
		TweenService:Create(miniIconBtn, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = orig, ImageTransparency = 0 }):Play()
	end
	isAnimatingHub = false
end

-- ESP Global
local espColor = activeTheme.accent
local HubESP = { playersEnabled = false, namesEnabled = false, maxDistance = 600, connections = {}, highlights = {}, tags = {} }
function HubESP:clear()
	for _, c in ipairs(self.connections) do if c and c.Connected then c:Disconnect() end end
	table.clear(self.connections)
	for _, h in pairs(self.highlights) do if h and h.Parent then h:Destroy() end end
	table.clear(self.highlights)
	for _, e in pairs(self.tags) do if e and e.gui and e.gui.Parent then e.gui:Destroy() end end
	table.clear(self.tags)
end
local function attachPlayerVisuals(plr)
	if plr == player or not plr.Character then return end
	if HubESP.playersEnabled and not HubESP.highlights[plr] then
		local hl = Instance.new("Highlight")
		hl.Name = "YuriHub_PlayerESP"; hl.Adornee = plr.Character; hl.FillColor = espColor
		hl.OutlineColor = Color3.fromRGB(233, 213, 255); hl.FillTransparency = 0.65; hl.Parent = plr.Character
		HubESP.highlights[plr] = hl
	end
	local head = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
	if HubESP.namesEnabled and head and not HubESP.tags[plr] then
		local bb = Instance.new("BillboardGui")
		bb.Name = "YuriHub_NameTag"; bb.Size = UDim2.new(0, 150, 0, 34); bb.StudsOffset = Vector3.new(0, 2.8, 0)
		bb.AlwaysOnTop = true; bb.Adornee = head; bb.Parent = head
		local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.fromRGB(245, 235, 255); lbl.TextStrokeTransparency = 0.35; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.Parent = bb
		HubESP.tags[plr] = { gui = bb, label = lbl }
	end
end
function HubESP:refresh()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			if not self.playersEnabled and self.highlights[plr] then self.highlights[plr]:Destroy(); self.highlights[plr] = nil end
			if not self.namesEnabled and self.tags[plr] then self.tags[plr].gui:Destroy(); self.tags[plr] = nil end
			attachPlayerVisuals(plr)
		end
	end
	if (self.playersEnabled or self.namesEnabled) and #self.connections == 0 then
		local function hook(plr)
			table.insert(self.connections, plr.CharacterAdded:Connect(function() task.wait(0.25); attachPlayerVisuals(plr) end))
		end
		table.insert(self.connections, Players.PlayerAdded:Connect(hook))
		for _, plr in ipairs(Players:GetPlayers()) do if plr ~= player then hook(plr) end end
		table.insert(self.connections, RunService.RenderStepped:Connect(function()
			local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			for plr, entry in pairs(self.tags) do
				local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if myRoot and root and entry.gui and entry.label then
					local d = math.floor((myRoot.Position - root.Position).Magnitude)
					entry.gui.Enabled = d <= self.maxDistance
					if entry.gui.Enabled then entry.label.Text = string.format("%s [%dm]", plr.DisplayName, d) end
				end
			end
		end))
	elseif not self.playersEnabled and not self.namesEnabled then
		self:clear()
	end
end

-- Movimento, Camera, Checkpoints & Emotes R6
local noclipConn, infJumpConn, antiAfkConn, freeCamConn = nil, nil, nil, nil
local freeCamOn, freeCamSpeed = false, 48
local savedCheckpoints = {}
local origLighting = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, GlobalShadows = Lighting.GlobalShadows, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart }
local cartoonCtrl, cartoonWindow, explorerWindow, toolboxWindow = nil, nil, nil, nil

local function setNoclip(on)
	if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
	if not on then return end
	noclipConn = RunService.Stepped:Connect(function()
		local c = player.Character
		if not c then return end
		for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
	end)
end
local function setInfJump(on)
	if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
	if not on then return end
	infJumpConn = UserInputService.JumpRequest:Connect(function()
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end)
end
local function setFreeCam(on)
	freeCamOn = on
	if freeCamConn then freeCamConn:Disconnect(); freeCamConn = nil end
	local cam = workspace.CurrentCamera
	if not on or not cam then if cam then cam.CameraType = Enum.CameraType.Custom end; return end
	cam.CameraType = Enum.CameraType.Scriptable
	freeCamConn = RunService.RenderStepped:Connect(function(dt)
		if not freeCamOn or not workspace.CurrentCamera then return end
		local move = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end
		cam.CFrame = cam.CFrame + move * freeCamSpeed * dt
	end)
end
local function setAntiAfk(on)
	if antiAfkConn then antiAfkConn:Disconnect(); antiAfkConn = nil end
	if not on then return end
	antiAfkConn = player.Idled:Connect(function()
		pcall(function() local vu = game:GetService("VirtualUser"); vu:CaptureController(); vu:ClickButton2(Vector2.new()) end)
	end)
end
local function clearHubWorkspaceVisuals()
	local names = { YuriHub_ESP = true, YuriHub_MM2 = true, YuriHub_GunTag = true, YuriHub_SPD = true, YuriHub_DRS = true, YuriHub_MES = true, YuriHub_FTAP = true, YuriHub_CartoonAirFloor = true }
	for _, obj in ipairs(workspace:GetDescendants()) do if names[obj.Name] then obj:Destroy() end end
end

local function triggerR6Emote(emoteName)
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = TextChatService:FindFirstChild("TextChannels")
			local gen = ch and ch:FindFirstChild("RBXGeneral")
			if gen and gen.SendAsync then gen:SendAsync("/e " .. emoteName); return end
		end
		player:Chat("/e " .. emoteName)
	end)
	local torso = player.Character and player.Character:FindFirstChild("Torso")
	local rSh = torso and torso:FindFirstChild("Right Shoulder")
	if rSh and emoteName == "wave" then
		local b = rSh.C0
		task.spawn(function()
			local up = b * CFrame.Angles(math.rad(-145), 0, math.rad(18))
			local t = TweenService:Create(rSh, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { C0 = up })
			t:Play(); t.Completed:Wait()
			for i = 1, 3 do
				local s = (i % 2 == 0) and 1 or -1
				local tw = TweenService:Create(rSh, TweenInfo.new(0.15), { C0 = up * CFrame.Angles(0, 0, math.rad(28 * s)) })
				tw:Play(); tw.Completed:Wait()
			end
			if rSh.Parent then TweenService:Create(rSh, TweenInfo.new(0.2), { C0 = b }):Play() end
		end)
	end
end

local function selfDestroyHub()
	if destroyed then return end
	destroyed = true
	for _, c in ipairs(connections) do if c and c.Connected then c:Disconnect() end end
	table.clear(connections)
	if noclipConn then noclipConn:Disconnect() end
	if infJumpConn then infJumpConn:Disconnect() end
	if antiAfkConn then antiAfkConn:Disconnect() end
	if freeCamConn then freeCamConn:Disconnect() end
	if cartoonCtrl and cartoonCtrl.destroy then pcall(cartoonCtrl.destroy) end
	for _, w in ipairs({ cartoonWindow, explorerWindow, toolboxWindow }) do
		if w and w.Parent then w:Destroy() end
	end
	HubESP.playersEnabled = false; HubESP.namesEnabled = false; HubESP:clear()
	clearHubWorkspaceVisuals()
	Lighting.Ambient = origLighting.Ambient; Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
	Lighting.GlobalShadows = origLighting.GlobalShadows; Lighting.ClockTime = origLighting.ClockTime
	Lighting.FogEnd = origLighting.FogEnd; Lighting.FogStart = origLighting.FogStart
	if workspace.CurrentCamera then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom; workspace.CurrentCamera.FieldOfView = 70 end
	if clickSound and clickSound.Parent then clickSound:Destroy() end
	if screenGui and screenGui.Parent then screenGui:Destroy() end
end

minBtn.MouseButton1Click:Connect(function() setHubVisible(false); notify("Minimizado para o circulo da Yuri") end)
miniIconBtn.MouseButton1Click:Connect(function() setHubVisible(true) end)
closeBtn.MouseButton1Click:Connect(function() playClick(); selfDestroyHub() end)

-- Dispositivo + Keybind
local function detectDevice()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	if GuiService:IsTenFootInterface() then return "Console" end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled then
		if math.min(vp.X, vp.Y) >= 700 or (vp.X >= 900 and vp.Y >= 600) then return "Tablet" end
		return "Mobile"
	end
	if UserInputService.KeyboardEnabled or UserInputService.MouseEnabled then return "PC" end
	return "Outro"
end
local detectedDevice = detectDevice()
local pcShortcutEnabled = false
local listeningKeybind = false
local keybindBtnRef = nil

local function applyDevicePreset()
	if detectedDevice == "PC" then
		defaultDeviceScale = 1.0; uiScale.Scale = 1.0; miniIconBtn.Size = UDim2.new(0, 58, 0, 58); pcShortcutEnabled = true
		notify("PC Detectado: use " .. hubToggleKey.Name .. " para abrir/fechar")
	elseif detectedDevice == "Tablet" then
		defaultDeviceScale = 1.22; uiScale.Scale = 1.22; miniIconBtn.Size = UDim2.new(0, 72, 0, 72); pcShortcutEnabled = false
		notify("Tablet Detectado: hub e icone ampliados")
	elseif detectedDevice == "Mobile" then
		defaultDeviceScale = 1.0; uiScale.Scale = 1.0; miniIconBtn.Size = UDim2.new(0, 58, 0, 58); pcShortcutEnabled = false
		notify("Mobile Detectado: modo padrao")
	else
		defaultDeviceScale = 1.0; uiScale.Scale = 1.0; miniIconBtn.Size = UDim2.new(0, 58, 0, 58); pcShortcutEnabled = false
	end
end

trackConn(UserInputService.InputBegan:Connect(function(input, gp)
	if destroyed then return end
	if listeningKeybind and input.UserInputType == Enum.UserInputType.Keyboard then
		hubToggleKey = input.KeyCode
		savedConfig.keybind = input.KeyCode.Name
		saveConfig()
		listeningKeybind = false
		if keybindBtnRef then keybindBtnRef.Text = input.KeyCode.Name end
		notify("Nova tecla da hub: " .. input.KeyCode.Name)
		return
	end
	if gp then return end
	if pcShortcutEnabled and input.KeyCode == hubToggleKey then
		setHubVisible(not mainFrame.Visible)
	end
end))

-- Sidebar + Indicador ativo
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 152, 1, -62); sidebar.Position = UDim2.new(0, 10, 0, 54)
sidebar.BackgroundColor3 = activeTheme.side; sidebar.BorderSizePixel = 0; sidebar.Parent = mainFrame
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 9); registerTheme("side", sidebar, "BackgroundColor3")

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -14, 0, 30); searchBox.Position = UDim2.new(0, 7, 0, 8)
searchBox.BackgroundColor3 = activeTheme.row; searchBox.PlaceholderText = "Buscar..."; searchBox.PlaceholderColor3 = Color3.fromRGB(160, 138, 188)
searchBox.Text = ""; searchBox.TextColor3 = Color3.fromRGB(245, 235, 255); searchBox.Font = Enum.Font.Gotham; searchBox.TextSize = 12
searchBox.ClearTextOnFocus = false; searchBox.Parent = sidebar
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6); registerTheme("row", searchBox, "BackgroundColor3")

local tabList = Instance.new("Frame")
tabList.Size = UDim2.new(1, -14, 1, -48); tabList.Position = UDim2.new(0, 7, 0, 44); tabList.BackgroundTransparency = 1; tabList.Parent = sidebar
Instance.new("UIListLayout", tabList).Padding = UDim.new(0, 5)

local activeIndicator = Instance.new("Frame")
activeIndicator.Size = UDim2.new(0, 4, 0, 26); activeIndicator.Position = UDim2.new(0, 0, 0, 4)
activeIndicator.BackgroundColor3 = activeTheme.accent; activeIndicator.BorderSizePixel = 0; activeIndicator.ZIndex = 5; activeIndicator.Parent = tabList
Instance.new("UICorner", activeIndicator).CornerRadius = UDim.new(1, 0); registerTheme("accent", activeIndicator, "BackgroundColor3")

-- Conteudo
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -178, 1, -62); content.Position = UDim2.new(0, 170, 0, 54)
content.BackgroundColor3 = activeTheme.content; content.BorderSizePixel = 0; content.Parent = mainFrame
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 9); registerTheme("content", content, "BackgroundColor3")

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -20, 0, 24); footer.Position = UDim2.new(0, 10, 1, -28); footer.BackgroundTransparency = 1
footer.Text = "v7 • " .. player.DisplayName; footer.TextColor3 = activeTheme.textSoft; footer.Font = Enum.Font.Gotham; footer.TextSize = 12; footer.TextXAlignment = Enum.TextXAlignment.Left; footer.Parent = content
registerTheme("textSoft", footer, "TextColor3")

-- Construtor de paginas + Componentes v7
local pages, tabButtons, searchableRows = {}, {}, {}
local pinnedPage, pinnedRows = nil, {}

local function createPage(name)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = name; scroll.Size = UDim2.new(1, -16, 1, -44); scroll.Position = UDim2.new(0, 8, 0, 8)
	scroll.BackgroundTransparency = 1; scroll.BorderSizePixel = 0; scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = activeTheme.accent; scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; scroll.Visible = false; scroll.Parent = content
	Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 8); registerTheme("accent", scroll, "ScrollBarImageColor3")
	pages[name] = scroll; return scroll
end

local function addSection(page, text)
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, 0, 0, 22); lbl.BackgroundTransparency = 1; lbl.Text = string.upper(text)
	lbl.TextColor3 = activeTheme.textSoft; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = page
	registerTheme("textSoft", lbl, "TextColor3")
end

local function attachPin(row, labelText)
	if not pinnedPage then return end
	local pin = Instance.new("TextButton"); pin.Size = UDim2.new(0, 24, 0, 24); pin.Position = UDim2.new(0, 6, 0.5, -12)
	pin.BackgroundColor3 = activeTheme.top; pin.Text = "*"; pin.TextColor3 = Color3.fromRGB(250, 204, 21); pin.Font = Enum.Font.GothamBold; pin.TextSize = 14; pin.Parent = row
	Instance.new("UICorner", pin).CornerRadius = UDim.new(0, 6)
	pin.MouseButton1Click:Connect(function()
		playClick()
		if pinnedRows[labelText] then pinnedRows[labelText]:Destroy(); pinnedRows[labelText] = nil; notify("Removido: " .. labelText); return end
		local clone = row:Clone(); clone.Parent = pinnedPage; pinnedRows[labelText] = clone; notify("Fixado: " .. labelText)
	end)
end

local function addToggle(page, labelText, defaultState, callback)
	local state = defaultState or false
	local row = Instance.new("Frame"); row.Size = UDim2.new(1, 0, 0, 44); row.BackgroundColor3 = activeTheme.row; row.BorderSizePixel = 0; row.Parent = page
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7); registerTheme("row", row, "BackgroundColor3")
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -118, 1, 0); lbl.Position = UDim2.new(0, 36, 0, 0); lbl.BackgroundTransparency = 1
	lbl.Text = labelText; lbl.TextColor3 = Color3.fromRGB(242, 233, 255); lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 13; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = row
	local btn = Instance.new("TextButton"); btn.Size = UDim2.new(0, 62, 0, 26); btn.Position = UDim2.new(1, -72, 0.5, -13); btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local function refresh() btn.Text = state and "ON" or "OFF"; TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = state and activeTheme.accent or Color3.fromRGB(68, 46, 96) }):Play() end
	refresh()
	btn.MouseButton1Click:Connect(function() playClick(); state = not state; refresh(); notify(labelText .. (state and " ON" or " OFF")); if callback then callback(state) end end)
	attachPin(row, labelText); table.insert(searchableRows, { frame = row, page = page, name = string.lower(labelText) })
end

local function addButton(page, labelText, btnText, callback)
	local row = Instance.new("Frame"); row.Size = UDim2.new(1, 0, 0, 44); row.BackgroundColor3 = activeTheme.row; row.BorderSizePixel = 0; row.Parent = page
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7); registerTheme("row", row, "BackgroundColor3")
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -150, 1, 0); lbl.Position = UDim2.new(0, 36, 0, 0); lbl.BackgroundTransparency = 1
	lbl.Text = labelText; lbl.TextColor3 = Color3.fromRGB(242, 233, 255); lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 13; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = row
	local btn = Instance.new("TextButton"); btn.Size = UDim2.new(0, 96, 0, 28); btn.Position = UDim2.new(1, -106, 0.5, -14); btn.BackgroundColor3 = activeTheme.accentStrong; btn.Text = btnText; btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6); registerTheme("accentStrong", btn, "BackgroundColor3")
	btn.MouseButton1Click:Connect(function() playClick(); if callback then callback() end end)
	attachPin(row, labelText); table.insert(searchableRows, { frame = row, page = page, name = string.lower(labelText) })
	return btn
end

local function addSlider(page, labelText, minVal, maxVal, defaultVal, callback)
	local val = defaultVal
	local row = Instance.new("Frame"); row.Size = UDim2.new(1, 0, 0, 56); row.BackgroundColor3 = activeTheme.row; row.BorderSizePixel = 0; row.Parent = page
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7); registerTheme("row", row, "BackgroundColor3")
	local top = Instance.new("TextLabel"); top.Size = UDim2.new(1, -24, 0, 22); top.Position = UDim2.new(0, 12, 0, 4); top.BackgroundTransparency = 1
	top.Text = labelText .. ": " .. tostring(val); top.TextColor3 = Color3.fromRGB(242, 233, 255); top.Font = Enum.Font.GothamSemibold; top.TextSize = 13; top.TextXAlignment = Enum.TextXAlignment.Left; top.Parent = row
	local track = Instance.new("Frame"); track.Size = UDim2.new(1, -24, 0, 8); track.Position = UDim2.new(0, 12, 0, 36); track.BackgroundColor3 = activeTheme.top; track.BorderSizePixel = 0; track.Parent = row
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame"); fill.Size = UDim2.new(math.clamp((val - minVal) / (maxVal - minVal), 0, 1), 0, 1, 0); fill.BackgroundColor3 = activeTheme.textSoft; fill.BorderSizePixel = 0; fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0); registerTheme("textSoft", fill, "BackgroundColor3")
	local dragging = false
	local function updateFromX(x)
		local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		val = math.floor(minVal + (maxVal - minVal) * alpha + 0.5)
		fill.Size = UDim2.new((val - minVal) / (maxVal - minVal), 0, 1, 0)
		top.Text = labelText .. ": " .. tostring(val)
		if callback then callback(val) end
	end
	track.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; updateFromX(input.Position.X) end end)
	trackConn(UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then updateFromX(input.Position.X) end end))
	trackConn(UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end))
	table.insert(searchableRows, { frame = row, page = page, name = string.lower(labelText) })
end

local function addDropdown(page, labelText, options, callback)
	local idx = 1
	addButton(page, labelText .. ": " .. tostring(options[idx]), "Trocar", function()
		idx = (idx % #options) + 1
		if callback then callback(options[idx]) end
		notify(labelText .. " -> " .. tostring(options[idx]))
	end)
end

local function addColorPicker(page, labelText, palette, callback)
	local idx = 1
	local btn = addButton(page, labelText, "Cor", function()
		idx = (idx % #palette) + 1
		local c = palette[idx]
		if callback then callback(c) end
		notify(labelText .. " atualizado")
	end)
	btn.BackgroundColor3 = palette[idx]
end

-- Subpainel dinamico de jogo
local gameSubPage = createPage("GameSub")
local loadedGameModules = {}
local function openGameModule(code, slug, gameName)
	for _, c in ipairs(gameSubPage:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
	addButton(gameSubPage, "Voltar para Games", "<- Voltar", function() for k, p in pairs(pages) do p.Visible = (k == "Games") end end)
	addSection(gameSubPage, code .. " • " .. gameName)
	local api = {
		addSection = function(t) addSection(gameSubPage, t) end,
		addToggle = function(t, d, cb) addToggle(gameSubPage, t, d, cb) end,
		addButton = function(t, b, cb) addButton(gameSubPage, t, b, cb) end,
		addSlider = function(t, mn, mx, d, cb) addSlider(gameSubPage, t, mn, mx, d, cb) end,
		addDropdown = function(t, opts, cb) addDropdown(gameSubPage, t, opts, cb) end,
		addColorPicker = function(t, pal, cb) addColorPicker(gameSubPage, t, pal, cb) end,
		notify = notify, clearVisuals = clearHubWorkspaceVisuals,
	}
	local mod = loadedGameModules[slug]
	if not mod then
		local okHttp, src = pcall(function() return game:HttpGet(GAMES_BASE_URL .. slug .. ".lua?t=" .. tostring(os.time())) end)
		if okHttp and type(src) == "string" and #src > 0 then
			local okFn, compiled = pcall(function() return loadstring(src)() end)
			if okFn and type(compiled) == "function" then mod = compiled; loadedGameModules[slug] = mod end
		end
	end
	if type(mod) == "function" then pcall(function() mod(api) end)
	else addButton(gameSubPage, "Modulo pendente no GitHub", "OK", function() notify("Suba src/games/" .. slug .. ".lua") end) end
	for k, p in pairs(pages) do p.Visible = (k == "GameSub") end
end

-- Paginas
local inicio = createPage("Inicio")
addSection(inicio, "Status & Telemetria")
local statsRow = Instance.new("TextLabel"); statsRow.Size = UDim2.new(1, 0, 0, 38); statsRow.BackgroundColor3 = activeTheme.row; statsRow.TextColor3 = Color3.fromRGB(245, 235, 255)
statsRow.Font = Enum.Font.GothamBold; statsRow.TextSize = 12; statsRow.Text = "FPS: -- | Ping: -- ms | Players: --"; statsRow.Parent = inicio
Instance.new("UICorner", statsRow).CornerRadius = UDim.new(0, 7); registerTheme("row", statsRow, "BackgroundColor3")
addButton(inicio, "Rejoin no servidor atual", "Rejoin", function() pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end) end)
addButton(inicio, "Server Hop (outro servidor)", "Hop", function()
	pcall(function()
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=25", game.PlaceId)
		local data = HttpService:JSONDecode(game:HttpGet(url))
		for _, srv in ipairs(data.data or {}) do
			if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, player)
				return
			end
		end
		notify("Nenhum servidor alternativo encontrado.")
	end)
end)
addButton(inicio, "Copiar PlaceId", "Copiar", function() if type(setclipboard) == "function" then pcall(setclipboard, tostring(game.PlaceId)) end; notify("PlaceId copiado") end)
addSection(inicio, "Favoritos Fixados (*)")
local favHolder = Instance.new("Frame"); favHolder.Size = UDim2.new(1, 0, 0, 120); favHolder.BackgroundTransparency = 1; favHolder.Parent = inicio
Instance.new("UIListLayout", favHolder).Padding = UDim.new(0, 6); pinnedPage = favHolder

local games = createPage("Games")
addSection(games, "Modulos Dinamicos")
for _, g in ipairs(GAME_MODULES) do addButton(games, g.code .. " • " .. g.name, "Carregar", function() openGameModule(g.code, g.slug, g.name) end) end

local movimento = createPage("Movimento")
addSection(movimento, "Fisica & Escape")
addSlider(movimento, "WalkSpeed", 16, 80, 16, function(v) local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed = v end end)
addSlider(movimento, "JumpPower", 50, 140, 50, function(v) local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then h.UseJumpPower = true; h.JumpPower = v end end)
addToggle(movimento, "Noclip", false, setNoclip)
addToggle(movimento, "Infinite Jump", false, setInfJump)
addSection(movimento, "Checkpoints A / B")
addButton(movimento, "Salvar Checkpoint A", "Salvar A", function() local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if r then savedCheckpoints.A = r.CFrame; notify("Checkpoint A salvo!") end end)
addButton(movimento, "TP Checkpoint A", "Ir A", function() local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if r and savedCheckpoints.A then r.CFrame = savedCheckpoints.A end end)
addButton(movimento, "Salvar Checkpoint B", "Salvar B", function() local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if r then savedCheckpoints.B = r.CFrame; notify("Checkpoint B salvo!") end end)
addButton(movimento, "TP Checkpoint B", "Ir B", function() local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if r and savedCheckpoints.B then r.CFrame = savedCheckpoints.B end end)

-- Janela flutuante: Cartoon Fall R6
cartoonWindow = Instance.new("Frame"); cartoonWindow.Name = "YuriHub_CartoonWindow"; cartoonWindow.Size = UDim2.new(0, 310, 0, 236); cartoonWindow.Position = UDim2.new(0.5, 175, 0.5, -118)
cartoonWindow.BackgroundColor3 = activeTheme.bg; cartoonWindow.BorderSizePixel = 0; cartoonWindow.Active = true; cartoonWindow.Draggable = true; cartoonWindow.Visible = false; cartoonWindow.Parent = screenGui
Instance.new("UICorner", cartoonWindow).CornerRadius = UDim.new(0, 12); registerTheme("bg", cartoonWindow, "BackgroundColor3")
local cwStroke = Instance.new("UIStroke", cartoonWindow); cwStroke.Color = activeTheme.accent; cwStroke.Thickness = 1.4; registerTheme("accent", cwStroke, "Color")
local cwTop = Instance.new("Frame"); cwTop.Size = UDim2.new(1, 0, 0, 38); cwTop.BackgroundColor3 = activeTheme.top; cwTop.Parent = cartoonWindow; Instance.new("UICorner", cwTop).CornerRadius = UDim.new(0, 12)
local cwTitle = Instance.new("TextLabel"); cwTitle.Size = UDim2.new(1, -84, 1, 0); cwTitle.Position = UDim2.new(0, 12, 0, 0); cwTitle.BackgroundTransparency = 1; cwTitle.Text = "Cartoon Fall R6"; cwTitle.TextColor3 = Color3.fromRGB(247, 238, 255); cwTitle.Font = Enum.Font.GothamBold; cwTitle.TextSize = 13; cwTitle.TextXAlignment = Enum.TextXAlignment.Left; cwTitle.Parent = cwTop
local cwMin = Instance.new("TextButton"); cwMin.Size = UDim2.new(0, 26, 0, 26); cwMin.Position = UDim2.new(1, -62, 0.5, -13); cwMin.BackgroundColor3 = activeTheme.accentStrong; cwMin.Text = "-"; cwMin.TextColor3 = Color3.fromRGB(255, 255, 255); cwMin.Font = Enum.Font.GothamBold; cwMin.Parent = cwTop; Instance.new("UICorner", cwMin).CornerRadius = UDim.new(0, 6)
local cwClose = Instance.new("TextButton"); cwClose.Size = UDim2.new(0, 26, 0, 26); cwClose.Position = UDim2.new(1, -32, 0.5, -13); cwClose.BackgroundColor3 = Color3.fromRGB(139, 44, 118); cwClose.Text = "X"; cwClose.TextColor3 = Color3.fromRGB(255, 255, 255); cwClose.Font = Enum.Font.GothamBold; cwClose.Parent = cwTop; Instance.new("UICorner", cwClose).CornerRadius = UDim.new(0, 6)
local cwBody = Instance.new("Frame"); cwBody.Size = UDim2.new(1, -16, 1, -50); cwBody.Position = UDim2.new(0, 8, 0, 44); cwBody.BackgroundTransparency = 1; cwBody.Parent = cartoonWindow; Instance.new("UIListLayout", cwBody).Padding = UDim.new(0, 7)

local function ensureCartoonController()
	if cartoonCtrl then return cartoonCtrl end
	local ok, mod = pcall(function() return loadstring(game:HttpGet(CARTOON_FALL_URL .. "?t=" .. tostring(os.time())))() end)
	if ok and type(mod) == "table" and mod.createController then
		cartoonCtrl = mod.createController({ intensity = 1.15, floorSpan = 2048, floorThickness = 0.8 })
	else
		local airFloor = nil
		local function clearFloor() if airFloor and airFloor.Parent then airFloor:Destroy() end; airFloor = nil end
		cartoonCtrl = {
			setWalkOnAir = function(on)
				clearFloor()
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if on and root then
					local p = Instance.new("Part"); p.Name = "YuriHub_CartoonAirFloor"; p.Size = Vector3.new(2048, 0.8, 2048); p.Anchored = true; p.Transparency = 1
					p.CFrame = CFrame.new(root.Position.X, root.Position.Y - 3.3, root.Position.Z); p.Parent = workspace; airFloor = p
				end
			end,
			setAnimEnabled = function() end, wave = function() triggerR6Emote("wave") end, destroy = function() clearFloor() end,
		}
	end
	return cartoonCtrl
end

local airOn, animOn = false, false
local function makeCwBtn(text, cb)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 0, 36); b.BackgroundColor3 = activeTheme.row; b.Text = text; b.TextColor3 = Color3.fromRGB(245, 235, 255); b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.Parent = cwBody
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7); b.MouseButton1Click:Connect(function() playClick(); cb(b) end); return b
end
local airBtn = makeCwBtn("Andar no ar (2048x2048): OFF", function(b) airOn = not airOn; ensureCartoonController().setWalkOnAir(airOn); b.Text = airOn and "Andar no ar (2048x2048): ON" or "Andar no ar (2048x2048): OFF" end)
local animBtn = makeCwBtn("Animacao Cartoon Fall: OFF", function(b) animOn = not animOn; ensureCartoonController().setAnimEnabled(animOn); b.Text = animOn and "Animacao Cartoon Fall: ON" or "Animacao Cartoon Fall: OFF" end)
makeCwBtn("Tchau classico R6 (/e wave)", function() ensureCartoonController().wave() end)
makeCwBtn("Resetar tudo", function() airOn = false; animOn = false; airBtn.Text = "Andar no ar (2048x2048): OFF"; animBtn.Text = "Animacao Cartoon Fall: OFF"; if cartoonCtrl then cartoonCtrl.setWalkOnAir(false); cartoonCtrl.setAnimEnabled(false) end end)
cwMin.MouseButton1Click:Connect(function() playClick(); local c = cwBody.Visible; cwBody.Visible = not c; cartoonWindow.Size = c and UDim2.new(0, 310, 0, 38) or UDim2.new(0, 310, 0, 236) end)
cwClose.MouseButton1Click:Connect(function() playClick(); cartoonWindow.Visible = false end)

-- Janela flutuante: Explorer
explorerWindow = Instance.new("Frame"); explorerWindow.Name = "YuriHub_ExplorerWindow"; explorerWindow.Size = UDim2.new(0, 340, 0, 360); explorerWindow.Position = UDim2.new(0.5, -490, 0.5, -180)
explorerWindow.BackgroundColor3 = activeTheme.bg; explorerWindow.BorderSizePixel = 0; explorerWindow.Active = true; explorerWindow.Draggable = true; explorerWindow.Visible = false; explorerWindow.Parent = screenGui
Instance.new("UICorner", explorerWindow).CornerRadius = UDim.new(0, 12); registerTheme("bg", explorerWindow, "BackgroundColor3")
local exTop = Instance.new("Frame"); exTop.Size = UDim2.new(1, 0, 0, 38); exTop.BackgroundColor3 = activeTheme.top; exTop.Parent = explorerWindow; Instance.new("UICorner", exTop).CornerRadius = UDim.new(0, 12)
local exTitle = Instance.new("TextLabel"); exTitle.Size = UDim2.new(1, -90, 1, 0); exTitle.Position = UDim2.new(0, 12, 0, 0); exTitle.BackgroundTransparency = 1; exTitle.Text = "Explorer v7"; exTitle.TextColor3 = Color3.fromRGB(247, 238, 255); exTitle.Font = Enum.Font.GothamBold; exTitle.TextSize = 13; exTitle.TextXAlignment = Enum.TextXAlignment.Left; exTitle.Parent = exTop
local exMin = Instance.new("TextButton"); exMin.Size = UDim2.new(0, 26, 0, 26); exMin.Position = UDim2.new(1, -62, 0.5, -13); exMin.BackgroundColor3 = activeTheme.accentStrong; exMin.Text = "-"; exMin.TextColor3 = Color3.fromRGB(255, 255, 255); exMin.Font = Enum.Font.GothamBold; exMin.Parent = exTop; Instance.new("UICorner", exMin).CornerRadius = UDim.new(0, 6)
local exClose = Instance.new("TextButton"); exClose.Size = UDim2.new(0, 26, 0, 26); exClose.Position = UDim2.new(1, -32, 0.5, -13); exClose.BackgroundColor3 = Color3.fromRGB(139, 44, 118); exClose.Text = "X"; exClose.TextColor3 = Color3.fromRGB(255, 255, 255); exClose.Font = Enum.Font.GothamBold; exClose.Parent = exTop; Instance.new("UICorner", exClose).CornerRadius = UDim.new(0, 6)
local exPath = Instance.new("TextLabel"); exPath.Size = UDim2.new(1, -96, 0, 24); exPath.Position = UDim2.new(0, 10, 0, 44); exPath.BackgroundColor3 = activeTheme.content; exPath.Text = "  Raiz"; exPath.TextColor3 = activeTheme.textSoft; exPath.Font = Enum.Font.Code; exPath.TextSize = 11; exPath.TextXAlignment = Enum.TextXAlignment.Left; exPath.Parent = explorerWindow; Instance.new("UICorner", exPath).CornerRadius = UDim.new(0, 6)
local exBack = Instance.new("TextButton"); exBack.Size = UDim2.new(0, 74, 0, 24); exBack.Position = UDim2.new(1, -82, 0, 44); exBack.BackgroundColor3 = activeTheme.accentStrong; exBack.Text = "<- Voltar"; exBack.TextColor3 = Color3.fromRGB(255, 255, 255); exBack.Font = Enum.Font.GothamBold; exBack.TextSize = 11; exBack.Parent = explorerWindow; Instance.new("UICorner", exBack).CornerRadius = UDim.new(0, 6)
local exScroll = Instance.new("ScrollingFrame"); exScroll.Size = UDim2.new(1, -16, 1, -84); exScroll.Position = UDim2.new(0, 8, 0, 74); exScroll.BackgroundTransparency = 1; exScroll.ScrollBarThickness = 4; exScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; exScroll.CanvasSize = UDim2.new(0, 0, 0, 0); exScroll.Parent = explorerWindow; Instance.new("UIListLayout", exScroll).Padding = UDim.new(0, 5)
local ROOT_SERVICES = { workspace, game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("Lighting"), game:GetService("StarterGui"), game:GetService("StarterPack"), game:GetService("SoundService"), game:GetService("Teams") }
local curNode = nil
local function renderExplorer(node)
	curNode = node
	for _, c in ipairs(exScroll:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
	exPath.Text = node and ("  " .. node:GetFullName()) or "  Raiz"
	for i, inst in ipairs(node and node:GetChildren() or ROOT_SERVICES) do
		if i > 120 then break end
		local row = Instance.new("TextButton"); row.Size = UDim2.new(1, -4, 0, 28); row.BackgroundColor3 = activeTheme.row; row.TextColor3 = Color3.fromRGB(242, 233, 255); row.Font = Enum.Font.GothamSemibold; row.TextSize = 11; row.TextXAlignment = Enum.TextXAlignment.Left; row.Parent = exScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
		local cnt = 0; pcall(function() cnt = #inst:GetChildren() end)
		row.Text = string.format("  [%s] %s (%d)", inst.ClassName, inst.Name, cnt)
		row.MouseButton1Click:Connect(function() playClick(); if cnt > 0 then renderExplorer(inst) else if type(setclipboard) == "function" then pcall(setclipboard, inst:GetFullName()) end; notify("Copiado: " .. inst:GetFullName()) end end)
	end
end
exBack.MouseButton1Click:Connect(function() playClick(); if curNode then renderExplorer((curNode.Parent == game or curNode.Parent == nil) and nil or curNode.Parent) end end)
exMin.MouseButton1Click:Connect(function() playClick(); local c = exScroll.Visible; exScroll.Visible = not c; exPath.Visible = not c; exBack.Visible = not c; explorerWindow.Size = c and UDim2.new(0, 340, 0, 38) or UDim2.new(0, 340, 0, 360) end)
exClose.MouseButton1Click:Connect(function() playClick(); explorerWindow.Visible = false end)

-- Janela flutuante: Caixa de Ferramentas
toolboxWindow = Instance.new("Frame"); toolboxWindow.Name = "YuriHub_ToolboxWindow"; toolboxWindow.Size = UDim2.new(0, 290, 0, 260); toolboxWindow.Position = UDim2.new(0.5, 175, 0.5, 130)
toolboxWindow.BackgroundColor3 = activeTheme.bg; toolboxWindow.BorderSizePixel = 0; toolboxWindow.Active = true; toolboxWindow.Draggable = true; toolboxWindow.Visible = false; toolboxWindow.Parent = screenGui
Instance.new("UICorner", toolboxWindow).CornerRadius = UDim.new(0, 12); registerTheme("bg", toolboxWindow, "BackgroundColor3")
local tbTop = Instance.new("Frame"); tbTop.Size = UDim2.new(1, 0, 0, 38); tbTop.BackgroundColor3 = activeTheme.top; tbTop.Parent = toolboxWindow; Instance.new("UICorner", tbTop).CornerRadius = UDim.new(0, 12)
local tbTitle = Instance.new("TextLabel"); tbTitle.Size = UDim2.new(1, -84, 1, 0); tbTitle.Position = UDim2.new(0, 12, 0, 0); tbTitle.BackgroundTransparency = 1; tbTitle.Text = "Caixa de Ferramentas"; tbTitle.TextColor3 = Color3.fromRGB(247, 238, 255); tbTitle.Font = Enum.Font.GothamBold; tbTitle.TextSize = 13; tbTitle.TextXAlignment = Enum.TextXAlignment.Left; tbTitle.Parent = tbTop
local tbMin = Instance.new("TextButton"); tbMin.Size = UDim2.new(0, 26, 0, 26); tbMin.Position = UDim2.new(1, -62, 0.5, -13); tbMin.BackgroundColor3 = activeTheme.accentStrong; tbMin.Text = "-"; tbMin.TextColor3 = Color3.fromRGB(255, 255, 255); tbMin.Font = Enum.Font.GothamBold; tbMin.Parent = tbTop; Instance.new("UICorner", tbMin).CornerRadius = UDim.new(0, 6)
local tbClose = Instance.new("TextButton"); tbClose.Size = UDim2.new(0, 26, 0, 26); tbClose.Position = UDim2.new(1, -32, 0.5, -13); tbClose.BackgroundColor3 = Color3.fromRGB(139, 44, 118); tbClose.Text = "X"; tbClose.TextColor3 = Color3.fromRGB(255, 255, 255); tbClose.Font = Enum.Font.GothamBold; tbClose.Parent = tbTop; Instance.new("UICorner", tbClose).CornerRadius = UDim.new(0, 6)
local tbBody = Instance.new("Frame"); tbBody.Size = UDim2.new(1, -16, 1, -50); tbBody.Position = UDim2.new(0, 8, 0, 44); tbBody.BackgroundTransparency = 1; tbBody.Parent = toolboxWindow; Instance.new("UIListLayout", tbBody).Padding = UDim.new(0, 6)
local function addToolBtn(text, cb)
	local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 0, 34); b.BackgroundColor3 = activeTheme.row; b.Text = text; b.TextColor3 = Color3.fromRGB(245, 235, 255); b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.Parent = tbBody
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7); b.MouseButton1Click:Connect(function() playClick(); cb() end)
end
addToolBtn("Abrir Explorer", function() renderExplorer(nil); explorerWindow.Visible = true end)
addToolBtn("Copiar Posicao", function() local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if r then local t = string.format("%.2f, %.2f, %.2f", r.Position.X, r.Position.Y, r.Position.Z); if type(setclipboard) == "function" then pcall(setclipboard, t) end; notify(t) end end)
addToolBtn("Remover Neblina", function() Lighting.FogEnd = 1000000; Lighting.FogStart = 999999; notify("Sem neblina") end)
addToolBtn("Limpar Visuais", function() clearHubWorkspaceVisuals(); notify("Visuais limpos") end)
addToolBtn("Resetar Personagem", function() local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then h.Health = 0 end end)
tbMin.MouseButton1Click:Connect(function() playClick(); local c = tbBody.Visible; tbBody.Visible = not c; toolboxWindow.Size = c and UDim2.new(0, 290, 0, 38) or UDim2.new(0, 290, 0, 260) end)
tbClose.MouseButton1Click:Connect(function() playClick(); toolboxWindow.Visible = false end)

local visual = createPage("Visual")
addSection(visual, "Temas")
addButton(visual, "Tema: Lilas Neon", "Aplicar", function() applyTheme("lilas") end)
addButton(visual, "Tema: Cyber Roxo", "Aplicar", function() applyTheme("cyber") end)
addButton(visual, "Tema: Dark Contraste", "Aplicar", function() applyTheme("dark") end)
addSection(visual, "Janelas & Emotes R6")
addButton(visual, "Janela: Cartoon Fall", "Abrir", function() ensureCartoonController(); cartoonWindow.Visible = true end)
addButton(visual, "Janela: Explorer", "Abrir", function() renderExplorer(nil); explorerWindow.Visible = true end)
for _, em in ipairs({ "wave", "dance", "dance2", "dance3", "cheer", "laugh", "point" }) do
	addButton(visual, "Emote R6: /e " .. em, "Ativar", function() triggerR6Emote(em) end)
end
addSection(visual, "ESP")
addColorPicker(visual, "Cor do ESP", { Color3.fromRGB(168, 85, 247), Color3.fromRGB(236, 72, 153), Color3.fromRGB(56, 189, 248), Color3.fromRGB(34, 197, 94) }, function(c) espColor = c; HubESP:clear(); HubESP:refresh() end)
addToggle(visual, "ESP Players", false, function(on) HubESP.playersEnabled = on; HubESP:refresh() end)
addToggle(visual, "ESP Nomes", false, function(on) HubESP.namesEnabled = on; HubESP:refresh() end)

local config = createPage("Config")
addSection(config, "Atalho & Ferramentas")
keybindBtnRef = addButton(config, "Tecla da Hub (PC)", hubToggleKey.Name, function()
	listeningKeybind = true
	keybindBtnRef.Text = "..."
	notify("Aperte uma tecla no teclado...")
end)
addButton(config, "Janela: Caixa de Ferramentas", "Abrir", function() toolboxWindow.Visible = true end)
addToggle(config, "Som de clique", soundEnabled, function(on) soundEnabled = on; savedConfig.soundEnabled = on; saveConfig() end)
addToggle(config, "Anti-AFK", false, setAntiAfk)
addButton(config, "Self-Destroy (remover v7)", "Destruir", selfDestroyHub)
addSection(config, "Logs")
for i = 1, 8 do
	local row = Instance.new("TextLabel"); row.Size = UDim2.new(1, 0, 0, 22); row.BackgroundColor3 = activeTheme.top; row.TextColor3 = activeTheme.textSoft
	row.Font = Enum.Font.Code; row.TextSize = 10; row.TextXAlignment = Enum.TextXAlignment.Left; row.Text = logHistory[i] or ""; row.Parent = config
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5); table.insert(logLabels, row)
end

-- Abas + Busca
local tabNames = { "Inicio", "Games", "Movimento", "Visual", "Config" }
local activePage = "Inicio"
local function selectTab(name)
	activePage = name
	for k, p in pairs(pages) do p.Visible = (k == name) end
	for i, k in ipairs(tabNames) do
		local b = tabButtons[k]
		local act = (k == name)
		b.BackgroundColor3 = act and activeTheme.accentStrong or activeTheme.row
		b.TextColor3 = act and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(192, 170, 220)
		if act then
			TweenService:Create(activeIndicator, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0, 0, 0, (i - 1) * 39 + 4),
			}):Play()
		end
	end
end
for _, name in ipairs(tabNames) do
	local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 0, 34); b.Text = name; b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.BorderSizePixel = 0; b.Parent = tabList
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6); tabButtons[name] = b
	b.MouseButton1Click:Connect(function() playClick(); selectTab(name) end)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(searchBox.Text)
	if q == "" then selectTab(activePage); for _, item in ipairs(searchableRows) do item.frame.Visible = true end; return end
	for _, p in pairs(pages) do p.Visible = true end
	for _, item in ipairs(searchableRows) do item.frame.Visible = string.find(item.name, q, 1, true) ~= nil end
end)

task.spawn(function()
	local frames, last = 0, os.clock()
	trackConn(RunService.RenderStepped:Connect(function()
		if destroyed then return end
		frames += 1
		local now = os.clock()
		if now - last >= 1 then
			local pingMs = math.floor(player:GetNetworkPing() * 1000)
			statsRow.Text = string.format("FPS: %d | Ping: %d ms | Players: %d | %s", frames, pingMs, #Players:GetPlayers(), detectedDevice)
			frames = 0; last = now
		end
	end))
end)

applyTheme(savedConfig.theme)
applyDevicePreset()
selectTab("Inicio")
notify("Yuri Hub v7 carregado!")
