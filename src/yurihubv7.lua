local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")
local TextChatService = game:GetService("TextChatService")
local HttpService = game:GetService("HttpService")

local VirtualInputManager = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

local ICON_ASSET_ID = "rbxassetid://81069588413317"
local HUB_VERSION = "v7"
local REPO_BASE_URL = "https://raw.githubusercontent.com/garitogameslive-ui/Yuri-hub-v7/main/src/"
local GAMES_BASE_URL = REPO_BASE_URL .. "games/"
local ANIM_BASE_URL = REPO_BASE_URL .. "anim/"
local TOOLS_BASE_URL = REPO_BASE_URL .. "tools/"
local LEGACY_V6_URLS = {
	REPO_BASE_URL .. "legacy/yurihubv6.lua",
	"https://raw.githubusercontent.com/garitogameslive-ui/murder-mystery-2/main/src/yurihubv6.lua",
}
local CONFIG_FILE_PATH = "YuriHubV7/config.json"

local GAME_MODULES = {
	{ code = "MM2", slug = "mm2", name = "Murder Mystery 2" },
	{ code = "FTAP", slug = "ftap", name = "Fling Things And People" },
	{ code = "BLD", slug = "bladeball", name = "Blade Ball" },
	{ code = "PGY", slug = "pgy", name = "Piggy" },
	{ code = "SPD", slug = "spd", name = "Spider" },
	{ code = "DRS", slug = "drs", name = "Doors" },
	{ code = "MES", slug = "mes", name = "Meme Sea" },
	{ code = "NDS", slug = "nds", name = "Natural Disaster Survival" },
}

local THEMES = {
	lilas = {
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
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then return end

for _, name in ipairs({ "YuriHubV6", "YuriHubV7", "YuriHubV7_LoadError", "YuriHub_Dbg" }) do
	local old = playerGui:FindFirstChild(name)
	if old then pcall(function() old:Destroy() end) end
end

local lGui = playerGui:FindFirstChild("LoadingScreenYuriHubV7") or playerGui:FindFirstChild("LoadingScreenYuriHubV6")
if lGui then
	local done = false
	local conn = lGui.Destroying:Connect(function() done = true end)
	local t0 = os.clock()
	while not done and lGui.Parent and (os.clock() - t0) < 3 do
		task.wait(0.05)
	end
	pcall(function() conn:Disconnect() end)
end

local savedConfig = { theme = "lilas", keybind = "F8", soundEnabled = true }
pcall(function()
	if type(isfile) == "function" and type(readfile) == "function" and isfile(CONFIG_FILE_PATH) then
		local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE_PATH))
		if type(decoded) == "table" then
			if THEMES[decoded.theme] then savedConfig.theme = decoded.theme end
			if type(decoded.keybind) == "string" and Enum.KeyCode[decoded.keybind] then savedConfig.keybind = decoded.keybind end
			if type(decoded.soundEnabled) == "boolean" then savedConfig.soundEnabled = decoded.soundEnabled end
		end
	end
end)

local function saveConfig()
	pcall(function()
		if type(writefile) == "function" then
			if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("YuriHubV7") then
				makefolder("YuriHubV7")
			end
			writefile(CONFIG_FILE_PATH, HttpService:JSONEncode(savedConfig))
		end
	end)
end

local hubToggleKey = Enum.KeyCode[savedConfig.keybind] or Enum.KeyCode.F8
local activeTheme = THEMES[savedConfig.theme] or THEMES.lilas
local soundEnabled = savedConfig.soundEnabled
local destroyed = false
local connections = {}

local function trackConn(c)
	if c then table.insert(connections, c) end
	return c
end

local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxassetid://9118823101"
clickSound.Volume = 0.25
pcall(function() clickSound.Parent = SoundService end)

local function playClick()
	if destroyed or not soundEnabled then return end
	pcall(function() clickSound:Play() end)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "YuriHubV7"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 70
screenGui.Parent = playerGui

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
				pcall(function() item.inst[item.prop] = col end)
			end
		end
	end
end

-- Toasts
local notifyHolder = Instance.new("Frame")
notifyHolder.Size = UDim2.new(0, 310, 1, -24)
notifyHolder.Position = UDim2.new(1, -324, 0, 12)
notifyHolder.BackgroundTransparency = 1
notifyHolder.Parent = screenGui
local notifyLayout = Instance.new("UIListLayout")
notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
notifyLayout.Padding = UDim.new(0, 8)
notifyLayout.Parent = notifyHolder

local function notify(msg)
	if destroyed then return end
	local toast = Instance.new("Frame")
	toast.Size = UDim2.new(1, 0, 0, 48)
	toast.BackgroundColor3 = activeTheme.top
	toast.BorderSizePixel = 0
	toast.Parent = notifyHolder
	Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 9)
	local st = Instance.new("UIStroke", toast)
	st.Color = activeTheme.accent
	st.Thickness = 1

	local ico = Instance.new("ImageLabel")
	ico.Size = UDim2.new(0, 26, 0, 26)
	ico.Position = UDim2.new(0, 10, 0.5, -13)
	ico.BackgroundColor3 = activeTheme.row
	ico.Image = ICON_ASSET_ID
	ico.ScaleType = Enum.ScaleType.Crop
	ico.Parent = toast
	Instance.new("UICorner", ico).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -48, 1, 0)
	lbl.Position = UDim2.new(0, 42, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tostring(msg)
	lbl.TextColor3 = Color3.fromRGB(247, 238, 255)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextWrapped = true
	lbl.Parent = toast

	task.delay(2.8, function()
		if toast and toast.Parent then toast:Destroy() end
	end)
end

-- Janelas flutuantes
local floatingWindows = {}
local function createFloatingWindow(name, titleText, size, pos)
	local win = Instance.new("Frame")
	win.Name = name
	win.Size = size
	win.Position = pos
	win.BackgroundColor3 = activeTheme.bg
	win.BorderSizePixel = 0
	win.Active = true
	win.Draggable = true
	win.Visible = false
	win.Parent = screenGui
	Instance.new("UICorner", win).CornerRadius = UDim.new(0, 12)
	registerTheme("bg", win, "BackgroundColor3")

	local st = Instance.new("UIStroke", win)
	st.Color = activeTheme.accent
	st.Thickness = 1.4
	registerTheme("accent", st, "Color")

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 38)
	top.BackgroundColor3 = activeTheme.top
	top.BorderSizePixel = 0
	top.Parent = win
	Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)
	registerTheme("top", top, "BackgroundColor3")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -86, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = titleText
	lbl.TextColor3 = Color3.fromRGB(247, 238, 255)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = top

	local minB = Instance.new("TextButton")
	minB.Size = UDim2.new(0, 26, 0, 26)
	minB.Position = UDim2.new(1, -62, 0.5, -13)
	minB.BackgroundColor3 = activeTheme.accentStrong
	minB.Text = "-"
	minB.TextColor3 = Color3.fromRGB(255, 255, 255)
	minB.Font = Enum.Font.GothamBold
	minB.Parent = top
	Instance.new("UICorner", minB).CornerRadius = UDim.new(0, 6)
	registerTheme("accentStrong", minB, "BackgroundColor3")

	local closeB = Instance.new("TextButton")
	closeB.Size = UDim2.new(0, 26, 0, 26)
	closeB.Position = UDim2.new(1, -32, 0.5, -13)
	closeB.BackgroundColor3 = Color3.fromRGB(139, 44, 118)
	closeB.Text = "X"
	closeB.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeB.Font = Enum.Font.GothamBold
	closeB.Parent = top
	Instance.new("UICorner", closeB).CornerRadius = UDim.new(0, 6)

	local body = Instance.new("ScrollingFrame")
	body.Size = UDim2.new(1, -16, 1, -48)
	body.Position = UDim2.new(0, 8, 0, 44)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ScrollBarThickness = 4
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.CanvasSize = UDim2.new(0, 0, 0, 0)
	body.Parent = win
	Instance.new("UIListLayout", body).Padding = UDim.new(0, 6)

	local collapsed = false
	minB.MouseButton1Click:Connect(function()
		playClick()
		collapsed = not collapsed
		body.Visible = not collapsed
		win.Size = collapsed and UDim2.new(size.X.Scale, size.X.Offset, 0, 38) or size
	end)
	closeB.MouseButton1Click:Connect(function()
		playClick()
		win.Visible = false
	end)

	table.insert(floatingWindows, win)
	return win, body
end

-- Janela principal
local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0, 610, 0, 405)
mainFrame.Position = UDim2.new(0.5, -305, 0.5, -202)
mainFrame.BackgroundColor3 = activeTheme.bg
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)
registerTheme("bg", mainFrame, "BackgroundColor3")

local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Color = activeTheme.accent
mainStroke.Thickness = 1.4
registerTheme("accent", mainStroke, "Color")

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 48)
topBar.BackgroundColor3 = activeTheme.top
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)
registerTheme("top", topBar, "BackgroundColor3")

local topIcon = Instance.new("ImageLabel")
topIcon.Size = UDim2.new(0, 30, 0, 30)
topIcon.Position = UDim2.new(0, 12, 0.5, -15)
topIcon.BackgroundColor3 = activeTheme.row
topIcon.Image = ICON_ASSET_ID
topIcon.ScaleType = Enum.ScaleType.Crop
topIcon.Parent = topBar
Instance.new("UICorner", topIcon).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 250, 1, 0)
title.Position = UDim2.new(0, 50, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Yuri Hub " .. HUB_VERSION .. "  •  giselecorreglian"
title.TextColor3 = Color3.fromRGB(247, 238, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -74, 0.5, -15)
minBtn.BackgroundColor3 = activeTheme.accentStrong
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7)
registerTheme("accentStrong", minBtn, "BackgroundColor3")

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -40, 0.5, -15)
closeBtn.BackgroundColor3 = Color3.fromRGB(139, 44, 118)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)

local miniIconBtn = Instance.new("ImageButton")
miniIconBtn.Name = "YuriMiniCircle"
miniIconBtn.Size = UDim2.new(0, 58, 0, 58)
miniIconBtn.Position = UDim2.new(0, 18, 1, -78)
miniIconBtn.BackgroundColor3 = activeTheme.bg
miniIconBtn.Image = ICON_ASSET_ID
miniIconBtn.ScaleType = Enum.ScaleType.Crop
miniIconBtn.Active = true
miniIconBtn.Draggable = true
miniIconBtn.Visible = false
miniIconBtn.Parent = screenGui
Instance.new("UICorner", miniIconBtn).CornerRadius = UDim.new(1, 0)
registerTheme("bg", miniIconBtn, "BackgroundColor3")
local miniStroke = Instance.new("UIStroke", miniIconBtn)
miniStroke.Color = activeTheme.accent
miniStroke.Thickness = 2.5
registerTheme("accent", miniStroke, "Color")

-- Fetch seguro de módulos
local function fetchModule(url)
	local ok, src = pcall(function()
		return game:HttpGet(url .. "?t=" .. tostring(os.time()))
	end)
	if not ok or type(src) ~= "string" or #src < 20 or src:find("<!DOCTYPE html>", 1, true) then
		return nil
	end
	local fn = loadstring(src)
	if type(fn) ~= "function" then return nil end
	local okMod, mod = pcall(fn)
	if okMod then return mod end
	return nil
end

-- ESP Global
local HubESP = { playersEnabled = false, namesEnabled = false, maxDistance = 600, conns = {}, highlights = {}, tags = {} }
function HubESP:clear()
	for _, c in ipairs(self.conns) do pcall(function() c:Disconnect() end) end
	table.clear(self.conns)
	for _, h in pairs(self.highlights) do pcall(function() h:Destroy() end) end
	table.clear(self.highlights)
	for _, e in pairs(self.tags) do pcall(function() e.gui:Destroy() end) end
	table.clear(self.tags)
end

local function attachPlayerVisuals(plr)
	if plr == player or not plr.Character then return end
	if HubESP.playersEnabled and not HubESP.highlights[plr] then
		local hl = Instance.new("Highlight")
		hl.Name = "YuriHub_PlayerESP"
		hl.Adornee = plr.Character
		hl.FillColor = activeTheme.accent
		hl.OutlineColor = Color3.fromRGB(233, 213, 255)
		hl.FillTransparency = 0.65
		hl.Parent = plr.Character
		HubESP.highlights[plr] = hl
	end
	local head = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
	if HubESP.namesEnabled and head and not HubESP.tags[plr] then
		local bb = Instance.new("BillboardGui")
		bb.Name = "YuriHub_NameTag"
		bb.Size = UDim2.new(0, 150, 0, 32)
		bb.StudsOffset = Vector3.new(0, 2.8, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = head
		bb.Parent = head
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.fromRGB(245, 235, 255)
		lbl.TextStrokeTransparency = 0.35
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.Parent = bb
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
	if (self.playersEnabled or self.namesEnabled) and #self.conns == 0 then
		table.insert(self.conns, RunService.RenderStepped:Connect(function()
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

-- Animações R6 (Cartoon Fall + Headbop + TweenSlop)
local cartoonCtrl, headbopCtrl, tweenslopCtrl = nil, nil, nil
local function triggerEmote(name)
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = TextChatService:FindFirstChild("TextChannels")
			local gen = ch and ch:FindFirstChild("RBXGeneral")
			if gen and gen.SendAsync then gen:SendAsync("/e " .. name); return end
		end
		player:Chat("/e " .. name)
	end)
end

local function ensureCartoon()
	if cartoonCtrl then return cartoonCtrl end
	local mod = fetchModule(ANIM_BASE_URL .. "R6CartoonFall.lua")
	if mod and mod.createController then
		cartoonCtrl = mod.createController({ floorSpan = 2048, floorThickness = 0.8 })
		return cartoonCtrl
	end
	local floorPart, animConn, animOn = nil, nil, false
	local function clearFloor() if floorPart and floorPart.Parent then floorPart:Destroy() end; floorPart = nil end
	cartoonCtrl = {
		setWalkOnAir = function(on)
			clearFloor()
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if on and root then
				local p = Instance.new("Part")
				p.Name = "YuriHub_CartoonAirFloor"
				p.Size = Vector3.new(2048, 0.8, 2048)
				p.Anchored = true
				p.Transparency = 1
				p.CFrame = CFrame.new(root.Position.X, root.Position.Y - 3.3, root.Position.Z)
				p.Parent = workspace
				floorPart = p
			end
		end,
		setAnimEnabled = function(on)
			animOn = on
			if animConn then animConn:Disconnect(); animConn = nil end
			if not on then return end
			local t = 0
			animConn = RunService.RenderStepped:Connect(function(dt)
				if not animOn then return end
				local torso = player.Character and player.Character:FindFirstChild("Torso")
				if not torso then return end
				t += dt * 10
				local rSh, lSh = torso:FindFirstChild("Right Shoulder"), torso:FindFirstChild("Left Shoulder")
				if rSh then rSh.Transform = CFrame.Angles(math.rad(-20 + math.sin(t) * 22), 0, math.rad(15)) end
				if lSh then lSh.Transform = CFrame.Angles(math.rad(-20 + math.cos(t) * 22), 0, math.rad(-15)) end
			end)
		end,
		wave = function() triggerEmote("wave") end,
		destroy = function() if animConn then animConn:Disconnect() end; clearFloor() end,
	}
	return cartoonCtrl
end

local function ensureHeadbop()
	if headbopCtrl then return headbopCtrl end
	local mod = fetchModule(ANIM_BASE_URL .. "R6Headbop.lua")
	if mod and mod.createController then headbopCtrl = mod.createController({ speed = 7.5, angle = 18 }); return headbopCtrl end
	local conn, origC0, neckRef = nil, nil, nil
	local function stop()
		if conn then conn:Disconnect(); conn = nil end
		if neckRef and neckRef.Parent and origC0 then neckRef.C0 = origC0 end
		neckRef, origC0 = nil, nil
	end
	headbopCtrl = {
		setEnabled = function(on)
			stop()
			if not on then return end
			local neck = player.Character and player.Character:FindFirstChild("Torso") and player.Character.Torso:FindFirstChild("Neck")
			if not neck then return end
			neckRef, origC0 = neck, neck.C0
			local t = 0
			conn = RunService.RenderStepped:Connect(function(dt)
				if not neckRef or not neckRef.Parent then stop(); return end
				t += dt * 7.5
				neckRef.C0 = origC0 * CFrame.Angles(math.rad(18 * math.sin(t)), 0, math.rad(4.5 * math.cos(t * 0.5)))
			end)
		end,
		destroy = stop,
	}
	return headbopCtrl
end

local function ensureTweenSlop()
	if tweenslopCtrl then return tweenslopCtrl end
	local mod = fetchModule(ANIM_BASE_URL .. "R6TweenSlop.lua")
	if mod and mod.createController then tweenslopCtrl = mod.createController({ speed = 5.0 }); return tweenslopCtrl end
	local conn, joints = nil, {}
	local function stop()
		if conn then conn:Disconnect(); conn = nil end
		for _, d in pairs(joints) do if d.joint and d.joint.Parent then d.joint.C0 = d.base end end
		joints = {}
	end
	tweenslopCtrl = {
		setEnabled = function(on)
			stop()
			if not on then return end
			local torso = player.Character and player.Character:FindFirstChild("Torso")
			if not torso then return end
			for _, name in ipairs({ "Neck", "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip" }) do
				local j = torso:FindFirstChild(name)
				if j then joints[name] = { joint = j, base = j.C0 } end
			end
			local t = 0
			conn = RunService.RenderStepped:Connect(function(dt)
				t += dt * 5.0
				local s, c = math.sin(t), math.cos(t)
				if joints["Neck"] and joints["Neck"].joint.Parent then joints["Neck"].joint.C0 = joints["Neck"].base * CFrame.Angles(math.rad(10 * s), math.rad(12 * c), 0) end
				if joints["Right Shoulder"] and joints["Right Shoulder"].joint.Parent then joints["Right Shoulder"].joint.C0 = joints["Right Shoulder"].base * CFrame.Angles(math.rad(-25 * s), 0, math.rad(15 * c)) end
				if joints["Left Shoulder"] and joints["Left Shoulder"].joint.Parent then joints["Left Shoulder"].joint.C0 = joints["Left Shoulder"].base * CFrame.Angles(math.rad(25 * s), 0, math.rad(-15 * c)) end
			end)
		end,
		destroy = stop,
	}
	return tweenslopCtrl
end

-- Auto Piano
local pianoMod, pianoPlaying = nil, false
local PIANO_PRESETS = {
	["Escala Do Maior"] = "t y u i o p a s",
	["Brilha Brilha"] = "t t o o p p o i i u u y y t",
	["Alegria Simples"] = "u u i o o i u y t t y u u y y",
}
local PIANO_KEYS = { t = Enum.KeyCode.T, y = Enum.KeyCode.Y, u = Enum.KeyCode.U, i = Enum.KeyCode.I, o = Enum.KeyCode.O, p = Enum.KeyCode.P, a = Enum.KeyCode.A, s = Enum.KeyCode.S }

local function playPianoPreset(name, bpm, onStatus)
	if not pianoMod then pianoMod = fetchModule(TOOLS_BASE_URL .. "AutoPiano.lua") end
	if pianoMod and pianoMod.playPreset then pianoMod.playPreset(name, bpm, onStatus); return end
	local seq = PIANO_PRESETS[name]
	if not seq or not VirtualInputManager then return end
	pianoPlaying = false; task.wait(0.05); pianoPlaying = true
	local delaySec = math.clamp(60 / math.max(tonumber(bpm) or 120, 40), 0.12, 1.2)
	if onStatus then onStatus("Tocando: " .. name) end
	task.spawn(function()
		for tok in string.gmatch(seq, "%S+") do
			if not pianoPlaying then break end
			local kc = PIANO_KEYS[string.lower(tok)]
			if kc then
				pcall(function()
					VirtualInputManager:SendKeyEvent(true, kc, false, game)
					task.wait(0.06)
					VirtualInputManager:SendKeyEvent(false, kc, false, game)
				end)
			end
			task.wait(delaySec)
		end
		pianoPlaying = false
		if onStatus then onStatus("Pronto") end
	end)
end

-- Movimento & Cleanup
local noclipConn, infJumpConn, antiAfkConn = nil, nil, nil
local savedCheckpoints = {}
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
local function setAntiAfk(on)
	if antiAfkConn then antiAfkConn:Disconnect(); antiAfkConn = nil end
	if not on then return end
	antiAfkConn = player.Idled:Connect(function()
		pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	end)
end

local function selfDestroyHub()
	if destroyed then return end
	destroyed = true
	pianoPlaying = false
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	if noclipConn then noclipConn:Disconnect() end
	if infJumpConn then infJumpConn:Disconnect() end
	if antiAfkConn then antiAfkConn:Disconnect() end
	if cartoonCtrl and cartoonCtrl.destroy then pcall(cartoonCtrl.destroy) end
	if headbopCtrl and headbopCtrl.destroy then pcall(headbopCtrl.destroy) end
	if tweenslopCtrl and tweenslopCtrl.destroy then pcall(tweenslopCtrl.destroy) end
	HubESP.playersEnabled = false; HubESP.namesEnabled = false; HubESP:clear()
	for _, w in ipairs(floatingWindows) do pcall(function() w:Destroy() end) end
	pcall(function() clickSound:Destroy() end)
	pcall(function() screenGui:Destroy() end)
end

minBtn.MouseButton1Click:Connect(function() playClick(); mainFrame.Visible = false; miniIconBtn.Visible = true; notify("Minimizado para o circulo da Yuri") end)
miniIconBtn.MouseButton1Click:Connect(function() playClick(); mainFrame.Visible = true; miniIconBtn.Visible = false end)
closeBtn.MouseButton1Click:Connect(function() playClick(); selfDestroyHub() end)

local listeningKeybind = false
local keybindBtnRef = nil
trackConn(UserInputService.InputBegan:Connect(function(input, gp)
	if destroyed then return end
	if listeningKeybind and input.UserInputType == Enum.UserInputType.Keyboard then
		hubToggleKey = input.KeyCode
		savedConfig.keybind = input.KeyCode.Name
		saveConfig()
		listeningKeybind = false
		if keybindBtnRef then keybindBtnRef.Text = input.KeyCode.Name end
		notify("Nova tecla: " .. input.KeyCode.Name)
		return
	end
	if not gp and input.KeyCode == hubToggleKey then
		mainFrame.Visible = not mainFrame.Visible
		miniIconBtn.Visible = not mainFrame.Visible
	end
end))

-- Layout da Hub
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 152, 1, -62)
sidebar.Position = UDim2.new(0, 10, 0, 54)
sidebar.BackgroundColor3 = activeTheme.side
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 9)
registerTheme("side", sidebar, "BackgroundColor3")

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -14, 0, 30)
searchBox.Position = UDim2.new(0, 7, 0, 8)
searchBox.BackgroundColor3 = activeTheme.row
searchBox.PlaceholderText = "Buscar..."
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(245, 235, 255)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.ClearTextOnFocus = false
searchBox.Parent = sidebar
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)
registerTheme("row", searchBox, "BackgroundColor3")

local tabList = Instance.new("Frame")
tabList.Size = UDim2.new(1, -14, 1, -48)
tabList.Position = UDim2.new(0, 7, 0, 44)
tabList.BackgroundTransparency = 1
tabList.Parent = sidebar
Instance.new("UIListLayout", tabList).Padding = UDim.new(0, 5)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -178, 1, -62)
content.Position = UDim2.new(0, 170, 0, 54)
content.BackgroundColor3 = activeTheme.content
content.BorderSizePixel = 0
content.Parent = mainFrame
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 9)
registerTheme("content", content, "BackgroundColor3")

local pages, tabButtons, searchableRows = {}, {}, {}

local function createPage(name)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = name
	scroll.Size = UDim2.new(1, -16, 1, -16)
	scroll.Position = UDim2.new(0, 8, 0, 8)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Visible = false
	scroll.Parent = content
	Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 8)
	pages[name] = scroll
	return scroll
end

local function addSection(parent, text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -6, 0, 22)
	lbl.BackgroundTransparency = 1
	lbl.Text = string.upper(text)
	lbl.TextColor3 = activeTheme.textSoft
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = parent
	registerTheme("textSoft", lbl, "TextColor3")
end

local function addToggle(parent, labelText, defaultState, callback)
	local currentState = defaultState or false
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 42)
	row.BackgroundColor3 = activeTheme.row
	row.BorderSizePixel = 0
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	registerTheme("row", row, "BackgroundColor3")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -92, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(242, 233, 255)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 62, 0, 26)
	btn.Position = UDim2.new(1, -72, 0.5, -13)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local function refresh()
		btn.Text = currentState and "ON" or "OFF"
		btn.BackgroundColor3 = currentState and activeTheme.accent or Color3.fromRGB(68, 46, 96)
	end
	refresh()
	btn.MouseButton1Click:Connect(function()
		playClick()
		currentState = not currentState
		refresh()
		notify(labelText .. (currentState and " ON" or " OFF"))
		if callback then pcall(callback, currentState) end
	end)
	table.insert(searchableRows, { frame = row, name = string.lower(labelText) })
end

local function addButton(parent, labelText, btnText, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 42)
	row.BackgroundColor3 = activeTheme.row
	row.BorderSizePixel = 0
	row.Parent = parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	registerTheme("row", row, "BackgroundColor3")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -124, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(242, 233, 255)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 96, 0, 28)
	btn.Position = UDim2.new(1, -106, 0.5, -14)
	btn.BackgroundColor3 = activeTheme.accentStrong
	btn.Text = btnText
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	registerTheme("accentStrong", btn, "BackgroundColor3")

	btn.MouseButton1Click:Connect(function() playClick(); if callback then pcall(callback) end end)
	table.insert(searchableRows, { frame = row, name = string.lower(labelText) })
	return btn
end

-- Janelas dedicadas por jogo
local gameWindows = {}
local function openGameWindow(g)
	if not gameWindows[g.slug] then
		local win, body = createFloatingWindow("YuriHub_Game_" .. g.slug, g.code .. " • " .. g.name, UDim2.new(0, 320, 0, 250), UDim2.new(0.5, 190, 0.5, -125))
		local api = {
			addSection = function(t) addSection(body, t) end,
			addToggle = function(t, d, cb) addToggle(body, t, d, cb) end,
			addButton = function(t, b, cb) addButton(body, t, b, cb) end,
			notify = notify,
		}
		local mod = fetchModule(GAMES_BASE_URL .. g.slug .. ".lua")
		if type(mod) == "function" then
			pcall(function() mod(api) end)
		elseif g.slug == "mm2" then
			local autoCoins = false
			addSection(body, "MM2 - Auto Farm & TP")
			addToggle(body, "Auto Farm Coins", false, function(on)
				autoCoins = on
				task.spawn(function()
					while autoCoins do
						local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
						if root then
							for _, obj in ipairs(workspace:GetDescendants()) do
								if not autoCoins then break end
								if obj.Name == "Coin_Server" and obj:IsA("BasePart") then root.CFrame = obj.CFrame + Vector3.new(0, 2, 0); task.wait(0.28) end
							end
						end
						task.wait(0.35)
					end
				end)
			end)
			addButton(body, "TP GunDrop", "Ir", function()
				local gun = workspace:FindFirstChild("GunDrop", true)
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if gun and gun:IsA("BasePart") and root then root.CFrame = gun.CFrame + Vector3.new(0, 3, 0); notify("MM2: GunDrop!") else notify("GunDrop nao encontrada.") end
			end)
		elseif g.slug == "ftap" then
			addSection(body, "FTAP - Resonance Preset")
			addButton(body, "Dash Frente", "Dash", function()
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then root.AssemblyLinearVelocity = root.CFrame.LookVector * 85 + Vector3.new(0, 12, 0) end
			end)
			addButton(body, "Super Jump", "Pular", function()
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 95, root.AssemblyLinearVelocity.Z) end
			end)
		elseif g.slug == "bladeball" then
			addSection(body, "Blade Ball")
			addButton(body, "Speed Boost (42)", "Ativar", function()
				local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				if h then h.WalkSpeed = 42 end
			end)
		else
			addButton(body, "Suba src/games/" .. g.slug .. ".lua", "OK", function() notify("Modulo pendente no repo") end)
		end
		gameWindows[g.slug] = win
	end
	gameWindows[g.slug].Visible = true
end

-- Janelas Auto Piano & Animações R6
local pianoWin, pianoBody = createFloatingWindow("YuriHub_PianoWin", "Auto Piano v7", UDim2.new(0, 310, 0, 240), UDim2.new(0.5, -510, 0.5, -120))
local pianoStatus = Instance.new("TextLabel")
pianoStatus.Size = UDim2.new(1, -6, 0, 28)
pianoStatus.BackgroundColor3 = activeTheme.row
pianoStatus.TextColor3 = activeTheme.textSoft
pianoStatus.Font = Enum.Font.GothamBold
pianoStatus.TextSize = 12
pianoStatus.Text = "Status: Pronto"
pianoStatus.Parent = pianoBody
Instance.new("UICorner", pianoStatus).CornerRadius = UDim.new(0, 7)
for _, preset in ipairs({ "Escala Do Maior", "Brilha Brilha", "Alegria Simples" }) do
	addButton(pianoBody, preset, "Tocar", function()
		playPianoPreset(preset, 120, function(st) pianoStatus.Text = "Status: " .. st end)
	end)
end
addButton(pianoBody, "Parar Piano", "Stop", function()
	pianoPlaying = false
	if pianoMod and pianoMod.stop then pcall(pianoMod.stop) end
	pianoStatus.Text = "Status: Parado"
end)

local animWin, animBody = createFloatingWindow("YuriHub_AnimWin", "Animacoes R6", UDim2.new(0, 315, 0, 255), UDim2.new(0.5, 190, 0.5, 135))
addToggle(animBody, "Cartoon Fall: Andar no ar (2048)", false, function(on) ensureCartoon().setWalkOnAir(on) end)
addToggle(animBody, "Cartoon Fall: Animacao", false, function(on) ensureCartoon().setAnimEnabled(on) end)
addButton(animBody, "Cartoon Fall: /e wave", "Tchau", function() ensureCartoon().wave() end)
addToggle(animBody, "R6 Headbop", false, function(on) ensureHeadbop().setEnabled(on) end)
addToggle(animBody, "R6 TweenSlop", false, function(on) ensureTweenSlop().setEnabled(on) end)

-- Páginas
local inicio = createPage("Inicio")
addSection(inicio, "Acoes Rapidas")
local statsRow = Instance.new("TextLabel")
statsRow.Size = UDim2.new(1, -6, 0, 36)
statsRow.BackgroundColor3 = activeTheme.row
statsRow.TextColor3 = Color3.fromRGB(245, 235, 255)
statsRow.Font = Enum.Font.GothamBold
statsRow.TextSize = 12
statsRow.Text = "FPS: -- | Ping: -- ms | Players: --"
statsRow.Parent = inicio
Instance.new("UICorner", statsRow).CornerRadius = UDim.new(0, 7)
addButton(inicio, "Rejoin Servidor", "Rejoin", function() pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end) end)
addButton(inicio, "Abrir Janela: Animacoes R6", "Abrir", function() animWin.Visible = true end)
addButton(inicio, "Abrir Janela: Auto Piano", "Abrir", function() pianoWin.Visible = true end)

local gamesPage = createPage("Games")
addSection(gamesPage, "Janelas Dedicadas por Jogo")
for _, g in ipairs(GAME_MODULES) do
	addButton(gamesPage, g.code .. " • " .. g.name, "Janela", function() openGameWindow(g) end)
end

local movPage = createPage("Movimento")
addSection(movPage, "Fisica & Checkpoints")
addToggle(movPage, "Noclip", false, setNoclip)
addToggle(movPage, "Infinite Jump", false, setInfJump)
addButton(movPage, "Salvar Checkpoint A", "Salvar A", function() local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if r then savedCheckpoints.A = r.CFrame; notify("Checkpoint A salvo!") end end)
addButton(movPage, "TP Checkpoint A", "Ir A", function() local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if r and savedCheckpoints.A then r.CFrame = savedCheckpoints.A end end)

local visPage = createPage("Visual")
addSection(visPage, "Temas & ESP")
addButton(visPage, "Tema: Lilas Neon", "Aplicar", function() applyTheme("lilas") end)
addButton(visPage, "Tema: Cyber Roxo", "Aplicar", function() applyTheme("cyber") end)
addButton(visPage, "Tema: Dark Contraste", "Aplicar", function() applyTheme("dark") end)
addToggle(visPage, "ESP Players", false, function(on) HubESP.playersEnabled = on; HubESP:refresh() end)
addToggle(visPage, "ESP Nomes", false, function(on) HubESP.namesEnabled = on; HubESP:refresh() end)

local cfgPage = createPage("Config")
addSection(cfgPage, "Sistema & Legado")
keybindBtnRef = addButton(cfgPage, "Tecla da Hub (PC)", hubToggleKey.Name, function() listeningKeybind = true; keybindBtnRef.Text = "..." end)
addToggle(cfgPage, "Som de clique", soundEnabled, function(on) soundEnabled = on; savedConfig.soundEnabled = on; saveConfig() end)
addToggle(cfgPage, "Anti-AFK", false, setAntiAfk)
addButton(cfgPage, "Carregar Yuri Hub v6 (Legacy)", "Abrir v6", function()
	for _, url in ipairs(LEGACY_V6_URLS) do
		local ok, src = pcall(function() return game:HttpGet(url .. "?t=" .. tostring(os.time())) end)
		if ok and type(src) == "string" and #src > 20 and not src:find("<!DOCTYPE html>", 1, true) then
			local fn = loadstring(src)
			if fn then selfDestroyHub(); task.spawn(fn); return end
		end
	end
	notify("v6 nao encontrada")
end)
addButton(cfgPage, "Self-Destroy (remover v7)", "Destruir", selfDestroyHub)

-- Abas & Busca
local tabNames = { "Inicio", "Games", "Movimento", "Visual", "Config" }
local activePage = "Inicio"
local function selectTab(name)
	activePage = name
	for k, p in pairs(pages) do p.Visible = (k == name) end
	for k, b in pairs(tabButtons) do
		local act = (k == name)
		b.BackgroundColor3 = act and activeTheme.accentStrong or activeTheme.row
		b.TextColor3 = act and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(192, 170, 220)
	end
end
for _, name in ipairs(tabNames) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 34)
	b.Text = name
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.BorderSizePixel = 0
	b.Parent = tabList
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	tabButtons[name] = b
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
			local pingMs = 0
			pcall(function() pingMs = math.floor(player:GetNetworkPing() * 1000) end)
			statsRow.Text = string.format("FPS: %d | Ping: %d ms | Players: %d | %s", frames, pingMs, #Players:GetPlayers(), GuiService:IsTenFootInterface() and "Console" or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "Mobile" or "PC"))
			frames = 0; last = now
		end
	end))
end)

applyTheme(savedConfig.theme)
selectTab("Inicio")
notify("Yuri Hub v7 carregado!")
