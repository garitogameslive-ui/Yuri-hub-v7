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
			if type(decoded.soundEnabled) == "boolean" then
