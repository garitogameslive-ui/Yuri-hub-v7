local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")

local M = {}

function M.createController(opts)
	opts = opts or {}
	local floorSpan = opts.floorSpan or 2048
	local floorThickness = opts.floorThickness or 0.8
	local player = Players.LocalPlayer
	local airFloor = nil
	local animConn = nil
	local animOn = false

	local function clearFloor()
		if airFloor and airFloor.Parent then airFloor:Destroy() end
		airFloor = nil
	end

	local function setWalkOnAir(on)
		clearFloor()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if on and root then
			local p = Instance.new("Part")
			p.Name = "YuriHub_CartoonAirFloor"
			p.Size = Vector3.new(floorSpan, floorThickness, floorSpan)
			p.Anchored = true
			p.CanCollide = true
			p.Transparency = 1
			p.CFrame = CFrame.new(root.Position.X, root.Position.Y - 3.3, root.Position.Z)
			p.Parent = workspace
			airFloor = p
		end
	end

	local function setAnimEnabled(on)
		animOn = on
		if animConn then animConn:Disconnect(); animConn = nil end
		if not on then return end
		local t = 0
		animConn = RunService.RenderStepped:Connect(function(dt)
			if not animOn then return end
			local torso = player.Character and player.Character:FindFirstChild("Torso")
			if not torso then return end
			t += dt * 10
			local rSh = torso:FindFirstChild("Right Shoulder")
			local lSh = torso:FindFirstChild("Left Shoulder")
			if rSh then rSh.Transform = CFrame.Angles(math.rad(-20 + math.sin(t) * 22), 0, math.rad(15)) end
			if lSh then lSh.Transform = CFrame.Angles(math.rad(-20 + math.cos(t) * 22), 0, math.rad(-15)) end
		end)
	end

	local function wave()
		pcall(function()
			if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
				local ch = TextChatService:FindFirstChild("TextChannels")
				local gen = ch and ch:FindFirstChild("RBXGeneral")
				if gen and gen.SendAsync then gen:SendAsync("/e wave"); return end
			end
			player:Chat("/e wave")
		end)
		local torso = player.Character and player.Character:FindFirstChild("Torso")
		local rSh = torso and torso:FindFirstChild("Right Shoulder")
		if rSh then
			local b = rSh.C0
			task.spawn(function()
				local up = b * CFrame.Angles(math.rad(-145), 0, math.rad(18))
				local tw1 = TweenService:Create(rSh, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { C0 = up })
				tw1:Play(); tw1.Completed:Wait()
				for i = 1, 3 do
					local s = (i % 2 == 0) and 1 or -1
					local tw = TweenService:Create(rSh, TweenInfo.new(0.15), { C0 = up * CFrame.Angles(0, 0, math.rad(28 * s)) })
					tw:Play(); tw.Completed:Wait()
				end
				if rSh.Parent then TweenService:Create(rSh, TweenInfo.new(0.2), { C0 = b }):Play() end
			end)
		end
	end

	return {
		setWalkOnAir = setWalkOnAir,
		setAnimEnabled = setAnimEnabled,
		wave = wave,
		destroy = function()
			setAnimEnabled(false)
			clearFloor()
		end,
	}
end

return M
