local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local M = {}

function M.createController(opts)
	opts = opts or {}
	local speed = opts.speed or 5.0
	local player = Players.LocalPlayer
	local active = false
	local conn = nil
	local joints = {}

	local function capture()
		joints = {}
		local char = player and player.Character
		local torso = char and char:FindFirstChild("Torso")
		if not torso then return false end
		for _, name in ipairs({ "Neck", "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip" }) do
			local j = torso:FindFirstChild(name)
			if j then
				joints[name] = { joint = j, base = j.C0 }
			end
		end
		return next(joints) ~= nil
	end

	local function stop()
		active = false
		if conn then conn:Disconnect(); conn = nil end
		for _, data in pairs(joints) do
			if data.joint and data.joint.Parent then
				data.joint.C0 = data.base
			end
		end
		joints = {}
	end

	local function start()
		stop()
		if not capture() then return false end
		active = true
		local t = 0
		conn = RunService.RenderStepped:Connect(function(dt)
			if not active then stop(); return end
			t += dt * speed
			local s = math.sin(t)
			local c = math.cos(t)
			if joints["Neck"] and joints["Neck"].joint.Parent then
				joints["Neck"].joint.C0 = joints["Neck"].base * CFrame.Angles(math.rad(10 * s), math.rad(12 * c), 0)
			end
			if joints["Right Shoulder"] and joints["Right Shoulder"].joint.Parent then
				joints["Right Shoulder"].joint.C0 = joints["Right Shoulder"].base * CFrame.Angles(math.rad(-25 * s), 0, math.rad(15 * c))
			end
			if joints["Left Shoulder"] and joints["Left Shoulder"].joint.Parent then
				joints["Left Shoulder"].joint.C0 = joints["Left Shoulder"].base * CFrame.Angles(math.rad(25 * s), 0, math.rad(-15 * c))
			end
			if joints["Right Hip"] and joints["Right Hip"].joint.Parent then
				joints["Right Hip"].joint.C0 = joints["Right Hip"].base * CFrame.Angles(math.rad(14 * c), 0, 0)
			end
			if joints["Left Hip"] and joints["Left Hip"].joint.Parent then
				joints["Left Hip"].joint.C0 = joints["Left Hip"].base * CFrame.Angles(math.rad(-14 * c), 0, 0)
			end
		end)
		return true
	end

	return {
		setEnabled = function(on)
			if on then return start() else stop(); return true end
		end,
		setSpeed = function(v) speed = math.max(1, tonumber(v) or 5.0) end,
		destroy = stop,
	}
end

return M
