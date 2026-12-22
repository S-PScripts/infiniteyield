-- plrhealth.iy
-- https://github.com/EdgeIY/infiniteyield/pull/549

addcmd('plrhealth', {'phealth', 'health'}, function(args, speaker)
	local players = getPlayer(args[1], speaker)
	for _, v in pairs(players) do
		local plr = Players:FindFirstChild(v)
		local human = plr and plr.Character and plr.Character:FindFirstChildWhichIsA("Humanoid")
		notify(plr.Name .. "'s Health", math.floor(human.Health) .. " / " .. math.floor(human.MaxHealth))
	end
end, nil, 'Notifies a players Health')
