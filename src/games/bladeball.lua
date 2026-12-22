return function(api)
	local Players = game:GetService("Players")
	local player = Players.LocalPlayer
	api.addSection("Blade Ball - Extras")
	api.addButton("Speed Boost (42)", "Ativar", function()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 42; api.notify("Blade Ball: Speed 42!") end
	end)
	api.addButton("Resetar Speed (16)", "Reset", function()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16; api.notify("Blade Ball: Speed normal") end
	end)
end
