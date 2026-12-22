return function(api)
	local Players = game:GetService("Players")
	local player = Players.LocalPlayer
	local autoCoins = false

	api.addSection("MM2 - Auto Farm & TP")
	api.addToggle("Auto Farm Coins", false, function(on)
		autoCoins = on
		task.spawn(function()
			while autoCoins do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root then
					for _, obj in ipairs(workspace:GetDescendants()) do
						if not autoCoins then break end
						if obj.Name == "Coin_Server" and obj:IsA("BasePart") then
							root.CFrame = obj.CFrame + Vector3.new(0, 2, 0)
							task.wait(0.28)
						end
					end
				end
				task.wait(0.35)
			end
		end)
	end)

	api.addButton("TP GunDrop", "Ir", function()
		local gun = workspace:FindFirstChild("GunDrop", true)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if gun and gun:IsA("BasePart") and root then
			root.CFrame = gun.CFrame + Vector3.new(0, 3, 0)
			api.notify("MM2: Teleportado para GunDrop!")
		else
			api.notify("MM2: GunDrop nao encontrada.")
		end
	end)

	api.addButton("TP Lobby", "Ir", function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local spawn = workspace:FindFirstChild("SpawnLocation", true)
		if root and spawn and spawn:IsA("BasePart") then
			root.CFrame = spawn.CFrame + Vector3.new(0, 4, 0)
			api.notify("MM2: Lobby!")
		end
	end)
end
