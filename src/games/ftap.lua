return function(api)
	local Players = game:GetService("Players")
	local player = Players.LocalPlayer
	api.addSection("FTAP - Resonance Preset")
	api.addButton("Dash Frente", "Dash", function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			root.AssemblyLinearVelocity = root.CFrame.LookVector * 85 + Vector3.new(0, 12, 0)
			api.notify("FTAP: Dash aplicado!")
		end
	end)
	api.addButton("Super Jump", "Pular", function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 95, root.AssemblyLinearVelocity.Z)
		end
	end)
	api.addButton("Resetar Personagem", "Reset", function()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.Health = 0 end
	end)
end
