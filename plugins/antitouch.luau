-- antitouch.iy
-- https://github.com/EdgeIY/infiniteyield/pull/542/

anti_touched = {}
addcmd('antitouch', {'notouch'}, function(args, speaker)
	execCmd("unantitouch")

	local function atbeg(char)
		if tiantiDesc then
			tiantiDesc:Disconnect()
		end

		table.clear(anti_touched)

		for _, v in ipairs(char:GetDescendants()) do
			if v:IsA("BasePart") and v.CanTouch and not v:FindFirstAncestorWhichIsA("Tool") then
				v.CanTouch = false
				table.insert(anti_touched, v)
			end
		end

		tiantiDesc = char.DescendantAdded:Connect(function(v)
			if v:IsA("BasePart") and v.CanTouch and not v:FindFirstAncestorWhichIsA("Tool") then
				v.CanTouch = false
				table.insert(anti_touched, v)
			end
		end)
	end

	atbeg(speaker.Character)

	tianti = speaker.CharacterAdded:Connect(atbeg)
end, nil, 'Stops your character from using TouchTransmitters')

addcmd('unantitouch', {'retouch'}, function(args, speaker)
	if tianti then
		tianti:Disconnect()
		tianti = nil
	end

	if tiantiDesc then
		tiantiDesc:Disconnect()
		tiantiDesc = nil
	end

	for _, v in ipairs(speaker.Character:GetDescendants()) do
		if v:IsA("BasePart") and table.find(anti_touched, v) then
			v.CanTouch = true
		end
	end

	table.clear(anti_touched)
end, nil, 'Disables antitouch')
