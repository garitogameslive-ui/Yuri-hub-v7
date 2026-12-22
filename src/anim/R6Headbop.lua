local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local M = {}

function M.createController(opts)
	opts = opts or {}
	local speed = opts.speed or 7.5
	local amp = math.rad(opts.angle or 18)
	local player = Players.LocalPlayer
	local active = false
	local conn = nil
	local origC0 = nil
	local neckRef = nil

	local function getNeck()
		local char = player and player.Character
		local torso = char and char:FindFirstChild("Torso")
		return torso and torso:FindFirstChild("Neck")
	end

	local function stop()
		active = false
		if conn then conn:Disconnect(); conn = nil end
		if neckRef and neckRef.Parent and origC0 then
			neckRef.C0 = origC0
		end
		neckRef, origC0 = nil, nil
	end

	local function start()
		stop()
		local neck = getNeck()
		if not neck then return false end
		neckRef = neck
		origC0 = neck.C0
		active = true
		local t = 0
		conn = RunService.RenderStepped:Connect(function(dt)
			if not active or not neckRef or not neckRef.Parent then
				stop()
				return
			end
			t += dt * speed
			local nod = math.sin(t) * amp
			neckRef.C0 = origC0 * CFrame.Angles(nod, 0, math.cos(t * 0.5) * (amp * 0.25))
		end)
		return true
	end

	return {
		setEnabled = function(on)
			if on then return start() else stop(); return true end
		end,
		setSpeed = function(v) speed = math.max(1, tonumber(v) or 7.5) end,
		destroy = stop,
	}
end

return M
