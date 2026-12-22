local VirtualInputManager = game:GetService("VirtualInputManager")

local M = {}

local PRESETS = {
	["Escala Do Maior"] = "t y u i o p a s",
	["Brilha Brilha"] = "t t o o p p o i i u u y y t",
	["Alegria Simples"] = "u u i o o i u y t t y u u y y",
}

local KEY_MAP = {
	t = Enum.KeyCode.T, y = Enum.KeyCode.Y, u = Enum.KeyCode.U,
	i = Enum.KeyCode.I, o = Enum.KeyCode.O, p = Enum.KeyCode.P,
	a = Enum.KeyCode.A, s = Enum.KeyCode.S, d = Enum.KeyCode.D,
	f = Enum.KeyCode.F, g = Enum.KeyCode.G, h = Enum.KeyCode.H,
	j = Enum.KeyCode.J, k = Enum.KeyCode.K, l = Enum.KeyCode.L,
}

local playing = false

function M.getPresets()
	local names = {}
	for k in pairs(PRESETS) do table.insert(names, k) end
	table.sort(names)
	return names
end

function M.stop()
	playing = false
end

function M.playPreset(presetName, bpm, onStatus)
	local seq = PRESETS[presetName]
	if not seq then return end
	playing = false
	task.wait(0.05)
	playing = true
	local delaySec = math.clamp(60 / math.max(tonumber(bpm) or 120, 40), 0.12, 1.2)
	if onStatus then onStatus("Tocando: " .. presetName) end
	task.spawn(function()
		for token in string.gmatch(seq, "%S+") do
			if not playing then break end
			local kc = KEY_MAP[string.lower(token)]
			if kc then
				pcall(function()
					VirtualInputManager:SendKeyEvent(true, kc, false, game)
					task.wait(0.06)
					VirtualInputManager:SendKeyEvent(false, kc, false, game)
				end)
			end
			task.wait(delaySec)
		end
		playing = false
		if onStatus then onStatus("Finalizado") end
	end)
end

return M
