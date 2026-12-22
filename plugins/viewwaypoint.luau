-- viewwaypoint.iy
-- https://github.com/EdgeIY/infiniteyield/pull/559

viewing = nil
overridecmd('view',{'spectate'},function(args, speaker)
	execCmd("unview nonotify")
	local viewpl = getPlayer(args[1], speaker)[1]
    local realviewpl = viewpl and Players:FindFirstChild(viewpl)
	viewing = realviewpl
	workspace.CurrentCamera.CameraSubject = viewing.Character
	notify('Spectate','Viewing ' .. realviewpl.Name)
	local function viewDiedFunc()
		realviewpl.Character:WaitForChild("HumanoidRootPart")
		workspace.CurrentCamera.CameraSubject = viewing.Character
	end
	
	viewDied = realviewpl.CharacterAdded:Connect(viewDiedFunc)
		
	local function viewChangedFunc()
		workspace.CurrentCamera.CameraSubject = viewing.Character
	end
		
	viewChanged = workspace.CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(viewChangedFunc)
end)

overridecmd('viewpart',{'viewp'},function(args, speaker)
    execCmd("unview nonotify")
	if args[1] then
        local vpname = getstring(1, args):lower() 
		for i,v in pairs(workspace:GetDescendants()) do
			if v.Name:lower() == vpname and v:IsA("BasePart") then
                viewing = true
				wait(0.1)
				workspace.CurrentCamera.CameraSubject = v
                return
			end
		end
	end
end)

wpCamAnchor = nil
addcmd('viewwaypoint', {'viewwp'}, function(args, speaker)
	execCmd("unview nonotify")
	local WPName = tostring(getstring(1, args)) or ""
	local wpname_lc = WPName:lower()
	local cam = workspace.CurrentCamera

	for _, wp in pairs(WayPoints) do
		if tostring(wp.NAME):lower() == wpname_lc then			
			local target_wp_pos = Vector3.new(wp.COORD[1], wp.COORD[2], wp.COORD[3])
			if workspace.StreamingEnabled then
				task.spawn(speaker.RequestStreamAroundAsync, speaker, target_wp_pos, 5)
			end

			wpCamAnchor = Instance.new("Part")
			wpCamAnchor.Anchored = true
			wpCamAnchor.CanCollide = false
			wpCamAnchor.Transparency = 1
			wpCamAnchor.Size = Vector3.new(1, 1, 1)
			wpCamAnchor.Position = target_wp_pos
			wpCamAnchor.Parent = workspace
			
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = wpCamAnchor
            viewing = true
			notify('Viewing Waypoint', 'Now viewing "' .. wp.NAME .. '"')
			return
		end
	end

	for _, pwp in pairs(pWayPoints) do
		if tostring(pwp.NAME):lower() == wpname_lc then
			local target_wp_part = pwp.COORD[1]
			if not target_wp_part or not target_wp_part.Parent then
				notify('Waypoint Error', 'Waypoint part no longer exists.')
				return
			end

			if workspace.StreamingEnabled then
				task.spawn(speaker.RequestStreamAroundAsync, speaker, target_wp_part.Position, 5)
			end
						
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = target_wp_part
            viewing = true
			notify('Viewing Waypoint', 'Now viewing "' .. pwp.NAME .. '"')
			return
		end
	end

	notify("Waypoint Error", "No waypoint of name: ".. WPName)
end, nil, 'View a waypoint')

overridecmd('unview', {'unspectate', 'unviewwaypoint', 'unviewwp'}, function(args, speaker)
	StopFreecam()

	local wasViewing = false

	if viewing ~= nil then
		viewing = nil
		wasViewing = true
	end

	if viewDied then
		viewDied:Disconnect()
		viewDied = nil
	end

	if viewChanged then
		viewChanged:Disconnect()
		viewChanged = nil
	end

	if wpCamAnchor then
		wpCamAnchor:Destroy()
		wpCamAnchor = nil
		wasViewing = true
	end

	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom

	local char = speaker.Character
	if char then
		cam.CameraSubject = char:FindFirstChildWhichIsA('Humanoid') or char
	end

	if wasViewing and args[1] ~= "nonotify" then
		notify('Unviewed', 'Returned camera to your character.')
	end
end)

overridecmd('freecamwaypoint',{'fcwp'},function(args, speaker)
	local WPName = tostring(getstring(1, args)) or ""
	local wpname_lc = WPName:lower()

	for i, _ in pairs(WayPoints) do
		local x = WayPoints[i].COORD[1]
		local y = WayPoints[i].COORD[2]
		local z = WayPoints[i].COORD[3]
		if tostring(WayPoints[i].NAME):lower() == wpname_lc then
			StartFreecam(CFrame.new(x,y,z))
			return
		end
	end

	for i, _ in pairs(pWayPoints) do
		if tostring(pWayPoints[i].NAME):lower() == wpname_lc then
			local pwppos = pWayPoints[i].COORD[1]
			if not pwppos or not pwppos.Parent then continue end
			StartFreecam(CFrame.new(pwppos.Position))
			return
		end
	end

	notify("Waypoint Error", "No waypoint of name: ".. WPName)
end)
