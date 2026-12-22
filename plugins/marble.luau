-- marble.iy
-- https://github.com/EdgeIY/infiniteyield/pull/561/

marbleConnection = nil
marbvis = true
marbColor = nil

function updateMarbleVisuals(ball)
	if not ball then return end
	if marbvis then
		ball.Transparency = 0.5
		ball.Material = Enum.Material.ForceField
		if marbColor then
			ball.Color = marbColor
		elseif marble_OriginalColor then
			ball.Color = marble_OriginalColor
		end
	else
		ball.Transparency = marble_OriginalTransparency or 1
		ball.Material = marble_OriginalMaterial or Enum.Material.Plastic
		if marble_OriginalColor then
			ball.Color = marble_OriginalColor
		end
	end
end

addcmd('marble', {'ball'}, function(args, speaker)
	execCmd("unmarble")
	local character = speaker.Character
	local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
	local ball = character and getRoot(character)
	if not humanoid or not ball then return end

	local size = tonumber(args[1]) or 5
	local SPEED_MULTIPLIER = tonumber(args[2]) or 30
	local JUMP_POWER = tonumber(args[3]) or 60
	local JUMP_GAP = tonumber(args[4]) or 0.3

	marble_OriginalSize = ball.Size
	marble_OriginalShape = ball.Shape
	marble_OriginalTransparency = ball.Transparency
	marble_OriginalMaterial = ball.Material
	marble_OriginalColor = ball.Color

	for _, v in ipairs(character:GetDescendants()) do
		if v:IsA("BasePart") then
			v.CanCollide = false
		end
	end

	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(size, size, size)
	updateMarbleVisuals(ball)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }

	marbleConnection = RunService.RenderStepped:Connect(function(delta)
		ball.CanCollide = true
		humanoid.PlatformStand = true
		if UserInputService:GetFocusedTextBox() then
			return
		end

		if IsOnMobile then
			local moveDir = humanoid.MoveDirection
			if moveDir.Magnitude > 0 then
				local rollAxis = Vector3.new(moveDir.Z, 0, -moveDir.X).Unit
				ball.AssemblyAngularVelocity += rollAxis * delta * SPEED_MULTIPLIER
			end
			return
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			ball.AssemblyAngularVelocity -= Camera.CFrame.RightVector * delta * SPEED_MULTIPLIER
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			ball.AssemblyAngularVelocity -= Camera.CFrame.LookVector * delta * SPEED_MULTIPLIER
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			ball.AssemblyAngularVelocity += Camera.CFrame.RightVector * delta * SPEED_MULTIPLIER
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			ball.AssemblyAngularVelocity += Camera.CFrame.LookVector * delta * SPEED_MULTIPLIER
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Backspace) then
			execCmd("unmarble")
		end
	end)

	marbleJPReq = UserInputService.JumpRequest:Connect(function()
		local result = workspace:Raycast(ball.Position, Vector3.new(0, -((ball.Size.Y / 2) + JUMP_GAP), 0), params)
		if result then
			ball.AssemblyLinearVelocity = ball.AssemblyLinearVelocity + Vector3.new(0, JUMP_POWER, 0)
		end
	end)

	Camera.CameraSubject = ball

	marbleDied = humanoid.Died:Connect(function()
		execCmd("unmarble")
	end)
end, nil, 'Turns your character into a rollable marble (backspace to stop)')

addcmd('unmarble', {'unball'}, function(args, speaker)
	if marbleConnection then
		marbleConnection:Disconnect()
		marbleConnection = nil
	end

	if marbleDied then
		marbleDied:Disconnect()
		marbleDied = nil
	end

	if marbleJPReq then
		marbleJPReq:Disconnect()
		marbleJPReq = nil
	end

	local character = speaker.Character
	local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
	local ball = character and getRoot(character)

	if ball and marble_OriginalSize and marble_OriginalShape then
		ball.Size = marble_OriginalSize
		ball.Shape = marble_OriginalShape
		ball.Transparency = marble_OriginalTransparency or 1
		ball.Material = marble_OriginalMaterial or Enum.Material.Plastic
		if marble_OriginalColor then
			ball.Color = marble_OriginalColor
		end
		marble_OriginalSize = nil
		marble_OriginalShape = nil
		marble_OriginalTransparency = nil
		marble_OriginalMaterial = nil
		marble_OriginalColor = nil
	end

	if humanoid then
		humanoid.PlatformStand = false
		Camera.CameraSubject = humanoid
	end
end, nil, 'Reverts your character back from a marble')

addcmd('marblecolor', {'colormarble'}, function(args, speaker)
	if args[1] then
		if args[1]:lower() == "default" or args[1]:lower() == "reset" then
			marbColor = nil
			notify("Marble Visuals", "Color reset to default")
		elseif tonumber(args[1]) and tonumber(args[2]) and tonumber(args[3]) then
			marbColor = Color3.fromRGB(tonumber(args[1]), tonumber(args[2]), tonumber(args[3]))
			notify("Marble Visuals", "Color set to RGB(" .. args[1] .. ", " .. args[2] .. ", " .. args[3] .. ")")
		else
			local colorName = table.concat(args, " ")
			marbColor = BrickColor.new(colorName).Color
			notify("Marble Visuals", "Color set to " .. colorName)
		end

		if marbleConnection then
			local character = speaker.Character
			local ball = character and getRoot(character)
			updateMarbleVisuals(ball)
		end
	else
		if marbColor then
			local r = math.round(marbColor.R * 255)
			local g = math.round(marbColor.G * 255)
			local b = math.round(marbColor.B * 255)
			notify("Marble Visuals", string.format("Color is currently RGB(%d, %d, %d)", r, g, b))
		else
			notify("Marble Visuals", "Color is currently set to default")
		end
	end
end, nil, 'Sets color of marble')

addcmd('marblevis', {'vismarble'}, function(args, speaker)
	marbvis = not marbvis
	if marbleConnection then
		local character = speaker.Character
		local ball = character and getRoot(character)
		updateMarbleVisuals(ball)
	end
	notify("Marble Visuals", "Visibility: " .. tostring(marbvis))
end, nil, 'Toggles whether marble should be visible')
