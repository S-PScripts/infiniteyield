-- sprint.iy
-- https://github.com/EdgeIY/infiniteyield/pull/512/changes

local sprintBeganConn = nil
local sprintEndedConn = nil
local default_sp = nil

addcmd('sprint', {'shiftsprint'}, function(args, speaker)
    execCmd("unsprint")

    local character = speaker.Character
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    default_sp = humanoid.WalkSpeed

    local sprints = tonumber(args[1]) or (default_sp * 2)

    sprintBeganConn = UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end

        if input.KeyCode == Enum.KeyCode.LeftShift then
            local char = speaker.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if hum then
                hum.WalkSpeed = sprints
            end
        end
    end)

    sprintEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.LeftShift then
            local char = speaker.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if hum and hum.WalkSpeed ~= default_sp then
                hum.WalkSpeed = default_sp
            end
        end
    end)
end, nil, 'Hold Left Shift to sprint; optionally specify a speed')

addcmd('unsprint', {'unshiftsprint'}, function(args, speaker)
    if sprintBeganConn then
        sprintBeganConn:Disconnect()
        sprintBeganConn = nil
    end

    if sprintEndedConn then
        sprintEndedConn:Disconnect()
        sprintEndedConn = nil
    end

    local hum = speaker.Character and speaker.Character:FindFirstChildOfClass("Humanoid")

    if hum and default_sp and default_sp ~= hum.WalkSpeed then
        hum.WalkSpeed = default_sp
    end

    default_sp = nil
end, nil, 'Remove the ability to sprint')

overridecmd("lay", function(args, speaker)
  local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
	humanoid.Sit = true
	task.wait(0.1)
	getRoot(speaker.Character).CFrame = getRoot(speaker.Character).CFrame * CFrame.Angles(math.pi * 0.5, 0, 0)
	for _, v in ipairs(humanoid:GetPlayingAnimationTracks()) do
		v:Stop()
	end
end) 

overridecmd("laydown", function(args, speaker)
	local humanoid = speaker.Character:FindFirstChildWhichIsA("Humanoid")
	humanoid.Sit = true
	task.wait(0.1)
	getRoot(speaker.Character).CFrame = getRoot(speaker.Character).CFrame * CFrame.Angles(math.pi * 0.5, 0, 0)
	for _, v in ipairs(humanoid:GetPlayingAnimationTracks()) do
		v:Stop()
	end
end)
