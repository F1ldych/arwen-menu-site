
return function()

	--====================================================
	--                  ARWEN MENU V5.0
	--                  MODULE SCRIPT
	--====================================================

	local Players = game:GetService("Players")
	local UIS = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")
	local CollectionService = game:GetService("CollectionService")

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	-- Prevent duplicate menu instances
	pcall(function()
		RunService:UnbindFromRenderStep("ArwenMenuUpdate")
	end)

	local oldGui = playerGui:FindFirstChild("ArwenMenu")
	if oldGui then
		oldGui:Destroy()
	end

	--====================================================
	-- SETTINGS
	--====================================================

	local S = {
		MenuKey = Enum.KeyCode.RightAlt,

		AimEnabled = false,
		AimHeld = false,
		AimKey = Enum.UserInputType.MouseButton2,
		TargetPart = "Head",
		FOVEnabled = false,
		FOVSize = 150,
		Smoothness = 8,
		MaxDistance = 500,
		TeamCheck = true,
		WallCheck = false,

		PlayerESP = false,
		ESPNames = true,
		ESPHealth = true,
		ESPDistance = true,
		ESPColor = Color3.fromRGB(170, 90, 255),

		LootESP = false,
		RadarEnabled = false,
		RadarRange = 300,
		CrosshairEnabled = false,

		SpeedEnabled = false,
		WalkSpeed = 32,
		JumpEnabled = false,
		JumpPower = 70,

		CameraFOVEnabled = false,
		CameraFOV = 90,

		Transparency = 8,
		MenuScale = 1
	}

	local waitingBind = nil
	local playerESP = {}
	local lootESP = {}
	local radarDots = {}

	local currentHumanoid = nil
	local originalWalkSpeed = 16
	local originalJumpPower = 50
	local originalJumpHeight = 7.2
	local speedApplied = false
	local jumpApplied = false

	local currentCamera = nil
	local originalCameraFOV = 70
	local cameraFOVApplied = false

	local running = true
	local lastVisualUpdate = 0

	--====================================================
	-- GUI ROOT
	--====================================================

	local gui = Instance.new("ScreenGui")
	gui.Name = "ArwenMenu"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.Parent = playerGui

	local function corner(object, radius)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius or 7)
		c.Parent = object
		return c
	end

	local function stroke(object, color, thickness)
		local s = Instance.new("UIStroke")
		s.Color = color or Color3.fromRGB(145, 75, 220)
		s.Thickness = thickness or 1
		s.Parent = object
		return s
	end

	local function label(parent, text, size, position, fontSize)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Text = text
		l.Size = size
		l.Position = position
		l.Font = Enum.Font.Gotham
		l.TextSize = fontSize or 13
		l.TextColor3 = Color3.fromRGB(235, 230, 245)
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Parent = parent
		return l
	end

	local function button(parent, text, size, position)
		local b = Instance.new("TextButton")
		b.Size = size
		b.Position = position
		b.BackgroundColor3 = Color3.fromRGB(39, 34, 51)
		b.BorderSizePixel = 0
		b.Text = text
		b.TextColor3 = Color3.fromRGB(235, 230, 245)
		b.Font = Enum.Font.Gotham
		b.TextSize = 12
		b.AutoButtonColor = true
		b.Parent = parent
		corner(b, 5)
		return b
	end

	--====================================================
	-- MAIN WINDOW
	--====================================================

	local main = Instance.new("Frame")
	main.Name = "Main"
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.Size = UDim2.fromOffset(520, 475)
	main.BackgroundColor3 = Color3.fromRGB(18, 17, 25)
	main.BackgroundTransparency = S.Transparency / 100
	main.BorderSizePixel = 0
	main.Parent = gui

	corner(main, 10)
	stroke(main)

	local scale = Instance.new("UIScale")
	scale.Scale = S.MenuScale
	scale.Parent = main

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 49)
	header.BackgroundColor3 = Color3.fromRGB(29, 24, 40)
	header.BorderSizePixel = 0
	header.Active = true
	header.Parent = main

	corner(header, 10)

	local title = label(
		header,
		"A R W E N   /   M E N U",
		UDim2.new(1, -25, 1, 0),
		UDim2.fromOffset(17, 0),
		17
	)
	title.Font = Enum.Font.GothamBold

	label(
		main,
		"V5.0  |  DEVELOPER TEST MENU",
		UDim2.new(1, -25, 0, 19),
		UDim2.fromOffset(16, 51),
		10
	).TextColor3 = Color3.fromRGB(140, 125, 160)

	--====================================================
	-- TAB BAR
	--====================================================

	local tabBar = Instance.new("Frame")
	tabBar.Position = UDim2.fromOffset(12, 77)
	tabBar.Size = UDim2.new(1, -24, 0, 36)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = main

	local content = Instance.new("Frame")
	content.Position = UDim2.fromOffset(12, 123)
	content.Size = UDim2.new(1, -24, 1, -135)
	content.BackgroundColor3 = Color3.fromRGB(24, 21, 32)
	content.BorderSizePixel = 0
	content.Parent = main
	corner(content, 7)

	local tabNames = {"AIMBOT", "VISUAL", "MODS", "SETTING"}
	local pages = {}
	local tabButtons = {}

	for i, tabName in ipairs(tabNames) do
		local name = tabName

		local tab = button(
			tabBar,
			name,
			UDim2.new(0.25, -5, 1, 0),
			UDim2.new((i - 1) * 0.25, 3, 0, 0)
		)

		tabButtons[name] = tab

		local page = Instance.new("ScrollingFrame")
		page.Name = name
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 4
		page.ScrollBarImageColor3 = Color3.fromRGB(150, 90, 220)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.CanvasSize = UDim2.new(0, 0, 0, 10)
		page.Visible = false
		page.Parent = content

		local padding = Instance.new("UIPadding")
		padding.PaddingTop = UDim.new(0, 10)
		padding.PaddingBottom = UDim.new(0, 10)
		padding.PaddingLeft = UDim.new(0, 9)
		padding.PaddingRight = UDim.new(0, 9)
		padding.Parent = page

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 5)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		pages[name] = page

		tab.Activated:Connect(function()
			for otherName, otherPage in pairs(pages) do
				otherPage.Visible = otherName == name
				tabButtons[otherName].BackgroundColor3 =
					otherName == name
					and Color3.fromRGB(105, 52, 155)
					or Color3.fromRGB(39, 34, 51)
			end
		end)
	end

	pages.AIMBOT.Visible = true
	tabButtons.AIMBOT.BackgroundColor3 = Color3.fromRGB(105, 52, 155)

	--====================================================
	-- PAGE HELPERS
	--====================================================

	local order = {}

	local function newRow(page, height)
		order[page] = (order[page] or 0) + 1

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -4, 0, height)
		row.BackgroundTransparency = 1
		row.LayoutOrder = order[page]
		row.Parent = page
		return row
	end

	local function section(page, text)
		local row = newRow(page, 26)
		local t = label(
			row,
			text,
			UDim2.new(1, 0, 1, 0),
			UDim2.fromOffset(5, 0),
			13
		)
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = Color3.fromRGB(190, 130, 255)
	end

	local function info(page, text)
		local row = newRow(page, 39)
		local t = label(
			row,
			text,
			UDim2.new(1, -12, 1, 0),
			UDim2.fromOffset(5, 0),
			11
		)
		t.TextWrapped = true
		t.TextColor3 = Color3.fromRGB(155, 145, 170)
	end

	local function addToggle(page, name, initial, callback)
		local row = newRow(page, 34)

		label(
			row,
			name,
			UDim2.new(1, -130, 1, 0),
			UDim2.fromOffset(6, 0),
			12
		)

		local enabled = initial

		local b = button(
			row,
			enabled and "ON" or "OFF",
			UDim2.fromOffset(105, 27),
			UDim2.new(1, -110, 0, 3)
		)

		local function refresh()
			b.Text = enabled and "ON" or "OFF"
			b.BackgroundColor3 = enabled
				and Color3.fromRGB(100, 52, 150)
				or Color3.fromRGB(39, 34, 51)
		end

		refresh()

		b.Activated:Connect(function()
			enabled = not enabled
			refresh()
			callback(enabled)
		end)

		return b
	end

	local function addCycle(page, name, values, callback)
		local row = newRow(page, 36)

		label(
			row,
			name,
			UDim2.new(1, -130, 1, 0),
			UDim2.fromOffset(6, 0),
			12
		)

		local index = 1

		local b = button(
			row,
			tostring(values[index]),
			UDim2.fromOffset(125, 27),
			UDim2.new(1, -130, 0, 3)
		)

		b.Activated:Connect(function()
			index = index % #values + 1
			b.Text = tostring(values[index])
			callback(values[index])
		end)

		return b
	end

	local function addSlider(page, name, minValue, maxValue, initial, callback)
		local row = newRow(page, 55)

		local valueLabel = label(
			row,
			name .. " : " .. tostring(initial),
			UDim2.new(1, -10, 0, 20),
			UDim2.fromOffset(6, 0),
			12
		)

		local bar = Instance.new("Frame")
		bar.Position = UDim2.fromOffset(6, 31)
		bar.Size = UDim2.new(1, -15, 0, 8)
		bar.BackgroundColor3 = Color3.fromRGB(57, 48, 69)
		bar.BorderSizePixel = 0
		bar.Active = true
		bar.Parent = row
		corner(bar, 5)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(
			(initial - minValue) / (maxValue - minValue),
			0, 1, 0
		)
		fill.BackgroundColor3 = Color3.fromRGB(165, 90, 240)
		fill.BorderSizePixel = 0
		fill.Parent = bar
		corner(fill, 5)

		local dragging = false

		local function update(x)
			local percent = math.clamp(
				(x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
				0, 1
			)

			local value = math.floor(
				minValue + percent * (maxValue - minValue)
			)

			fill.Size = UDim2.new(percent, 0, 1, 0)
			valueLabel.Text = name .. " : " .. tostring(value)
			callback(value)
		end

		bar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then

				dragging = true
				update(input.Position.X)
			end
		end)

		UIS.InputChanged:Connect(function(input)
			if dragging and (
				input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch
				) then
				update(input.Position.X)
			end
		end)

		UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
	end

	local function addBind(page, name, currentValue, callback, keyboardOnly)
		local row = newRow(page, 36)

		label(
			row,
			name,
			UDim2.new(1, -155, 1, 0),
			UDim2.fromOffset(6, 0),
			12
		)

		local b = button(
			row,
			currentValue.Name,
			UDim2.fromOffset(150, 27),
			UDim2.new(1, -155, 0, 3)
		)

		b.Activated:Connect(function()
			waitingBind = {
				Button = b,
				Callback = callback,
				KeyboardOnly = keyboardOnly,
				OldValue = currentValue
			}
			b.Text = "PRESS A KEY..."
		end)

		return b
	end

	--====================================================
	-- AIMBOT PAGE
	--====================================================

	local aimPage = pages.AIMBOT

	section(aimPage, "AIM ASSIST")

	addToggle(aimPage, "Enable Aim Assist", false, function(value)
		S.AimEnabled = value
		if not value then
			S.AimHeld = false
		end
	end)

	addBind(
		aimPage,
		"Aim Hold Key",
		S.AimKey,
		function(value)
			S.AimKey = value
		end,
		false
	)

	addCycle(
		aimPage,
		"Target Part",
		{"Head", "Face", "Chest", "Legs"},
		function(value)
			S.TargetPart = value
		end
	)

	addToggle(aimPage, "FOV Circle", false, function(value)
		S.FOVEnabled = value
	end)

	addSlider(aimPage, "FOV Size", 50, 400, S.FOVSize, function(value)
		S.FOVSize = value
	end)

	addSlider(aimPage, "Smoothness", 1, 20, S.Smoothness, function(value)
		S.Smoothness = value
	end)

	addSlider(aimPage, "Max Distance", 50, 1000, S.MaxDistance, function(value)
		S.MaxDistance = value
	end)

	addToggle(aimPage, "Team Check", true, function(value)
		S.TeamCheck = value
	end)

	addToggle(aimPage, "Wall Check", false, function(value)
		S.WallCheck = value
	end)

	info(
		aimPage,
		"Aim Assist works locally on player characters in your own test game."
	)

	--====================================================
	-- VISUAL PAGE
	--====================================================

	local visualPage = pages.VISUAL

	section(visualPage, "PLAYER ESP")

	addToggle(visualPage, "Player ESP", false, function(value)
		S.PlayerESP = value
	end)

	addToggle(visualPage, "Player Names", true, function(value)
		S.ESPNames = value
	end)

	addToggle(visualPage, "Health Text", true, function(value)
		S.ESPHealth = value
	end)

	addToggle(visualPage, "Distance Text", true, function(value)
		S.ESPDistance = value
	end)

	addCycle(
		visualPage,
		"ESP Color",
		{"Purple", "Red", "Green", "Blue"},
		function(value)
			local colors = {
				Purple = Color3.fromRGB(170, 90, 255),
				Red = Color3.fromRGB(255, 65, 65),
				Green = Color3.fromRGB(70, 255, 120),
				Blue = Color3.fromRGB(65, 145, 255)
			}

			S.ESPColor = colors[value]
		end
	)

	section(visualPage, "WORLD VISUALS")

	addToggle(visualPage, "Loot ESP", false, function(value)
		S.LootESP = value
	end)

	info(
		visualPage,
		"Loot ESP uses the CollectionService tag: ArwenLoot."
	)

	addToggle(visualPage, "Player Radar", false, function(value)
		S.RadarEnabled = value
	end)

	addSlider(visualPage, "Radar Range", 50, 1000, S.RadarRange, function(value)
		S.RadarRange = value
	end)

	addToggle(visualPage, "Custom Crosshair", false, function(value)
		S.CrosshairEnabled = value
	end)

	--====================================================
	-- MODS PAGE
	--====================================================

	local modsPage = pages.MODS

	section(modsPage, "MOVEMENT")

	addToggle(modsPage, "WalkSpeed Modifier", false, function(value)
		S.SpeedEnabled = value
	end)

	addSlider(modsPage, "WalkSpeed", 16, 100, S.WalkSpeed, function(value)
		S.WalkSpeed = value
	end)

	addToggle(modsPage, "Jump Modifier", false, function(value)
		S.JumpEnabled = value
	end)

	addSlider(modsPage, "Jump Power", 30, 150, S.JumpPower, function(value)
		S.JumpPower = value
	end)

	section(modsPage, "CAMERA")

	addToggle(modsPage, "Custom Camera FOV", false, function(value)
		S.CameraFOVEnabled = value
	end)

	addSlider(modsPage, "Camera FOV", 70, 120, S.CameraFOV, function(value)
		S.CameraFOV = value
	end)

	section(modsPage, "WEAPONS AND VEHICLES")

	info(
		modsPage,
		"Weapon and vehicle controls will be connected to your game's actual systems."
	)

	--====================================================
	-- SETTING PAGE
	--====================================================

	local settingPage = pages.SETTING

	section(settingPage, "MENU SETTINGS")

	addBind(
		settingPage,
		"Menu Toggle Key",
		S.MenuKey,
		function(value)
			S.MenuKey = value
		end,
		true
	)

	addSlider(
		settingPage,
		"Menu Transparency",
		0, 80, S.Transparency,
		function(value)
			S.Transparency = value
			main.BackgroundTransparency = value / 100
		end
	)

	addCycle(
		settingPage,
		"Menu Size",
		{"Small", "Normal", "Large"},
		function(value)
			local sizes = {
				Small = 0.85,
				Normal = 1,
				Large = 1.12
			}

			S.MenuScale = sizes[value]
			scale.Scale = S.MenuScale
		end
	)

	info(
		settingPage,
		"Default menu key: RightAlt. Press the selected key to hide or show the menu."
	)

	local unloadButton = button(
		settingPage,
		"UNLOAD ARWEN MENU",
		UDim2.new(1, -10, 0, 34),
		UDim2.fromOffset(5, 0)
	)
	unloadButton.LayoutOrder = 999

	--====================================================
	-- FOV CIRCLE - OFF BY DEFAULT
	--====================================================

	local fovCircle = Instance.new("Frame")
	fovCircle.Name = "FOVCircle"
	fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	fovCircle.Size = UDim2.fromOffset(S.FOVSize * 2, S.FOVSize * 2)
	fovCircle.BackgroundTransparency = 1
	fovCircle.BorderSizePixel = 0
	fovCircle.Visible = false
	fovCircle.ZIndex = 2
	fovCircle.Parent = gui

	corner(fovCircle, 1000)
	stroke(fovCircle, Color3.fromRGB(175, 95, 255), 1.5)

	--====================================================
	-- CROSSHAIR
	--====================================================

	local crosshair = Instance.new("Frame")
	crosshair.Name = "Crosshair"
	crosshair.Size = UDim2.fromOffset(30, 30)
	crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
	crosshair.BackgroundTransparency = 1
	crosshair.Visible = false
	crosshair.ZIndex = 3
	crosshair.Parent = gui

	local function crossLine(size, position)
		local line = Instance.new("Frame")
		line.Size = size
		line.Position = position
		line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		line.BorderSizePixel = 0
		line.ZIndex = 3
		line.Parent = crosshair
	end

	crossLine(UDim2.fromOffset(2, 8), UDim2.new(0.5, -1, 0, 0))
	crossLine(UDim2.fromOffset(2, 8), UDim2.new(0.5, -1, 1, -8))
	crossLine(UDim2.fromOffset(8, 2), UDim2.new(0, 0, 0.5, -1))
	crossLine(UDim2.fromOffset(8, 2), UDim2.new(1, -8, 0.5, -1))

	--====================================================
	-- RADAR
	--====================================================

	local radar = Instance.new("Frame")
	radar.Name = "Radar"
	radar.Size = UDim2.fromOffset(150, 150)
	radar.Position = UDim2.new(1, -170, 0, 75)
	radar.BackgroundColor3 = Color3.fromRGB(20, 18, 28)
	radar.BackgroundTransparency = 0.08
	radar.BorderSizePixel = 0
	radar.Visible = false
	radar.Parent = gui
	corner(radar, 9)
	stroke(radar)

	label(
		radar,
		"RADAR",
		UDim2.new(1, -10, 0, 20),
		UDim2.fromOffset(8, 3),
		10
	).Font = Enum.Font.GothamBold

	local radarCenter = Instance.new("Frame")
	radarCenter.Size = UDim2.fromOffset(8, 8)
	radarCenter.Position = UDim2.new(0.5, -4, 0.5, -4)
	radarCenter.BackgroundColor3 = Color3.fromRGB(180, 110, 255)
	radarCenter.BorderSizePixel = 0
	radarCenter.Parent = radar
	corner(radarCenter, 100)

	local function makeRadarDot()
		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(6, 6)
		dot.BackgroundColor3 = Color3.fromRGB(255, 75, 75)
		dot.BorderSizePixel = 0
		dot.Parent = radar
		corner(dot, 100)
		return dot
	end

	--====================================================
	-- INPUT
	--====================================================

	local function matchesAimKey(input)
		if S.AimKey.EnumType == Enum.UserInputType then
			return input.UserInputType == S.AimKey
		end

		return input.KeyCode == S.AimKey
	end

	UIS.InputBegan:Connect(function(input)
		if waitingBind then
			if input.KeyCode == Enum.KeyCode.Escape then
				waitingBind.Button.Text = waitingBind.OldValue.Name
				waitingBind = nil
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.MouseButton1 then
				return
			end

			local newValue = nil

			if input.UserInputType == Enum.UserInputType.Keyboard then
				newValue = input.KeyCode
			elseif not waitingBind.KeyboardOnly
				and input.UserInputType.Name:find("MouseButton") then
				newValue = input.UserInputType
			end

			if newValue then
				waitingBind.Callback(newValue)
				waitingBind.Button.Text = newValue.Name
				waitingBind = nil
			end

			return
		end

		if input.UserInputType == Enum.UserInputType.Keyboard
			and input.KeyCode == S.MenuKey then
			main.Visible = not main.Visible
		end

		if S.AimEnabled and matchesAimKey(input) then
			S.AimHeld = true
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if matchesAimKey(input) then
			S.AimHeld = false
		end
	end)

	--====================================================
	-- TARGET SELECTION
	--====================================================

	local function getTargetPosition(character)
		local part

		if S.TargetPart == "Head" or S.TargetPart == "Face" then
			part = character:FindFirstChild("Head")

			if part and S.TargetPart == "Face" then
				return part.Position + part.CFrame.LookVector * 0.4
			end

		elseif S.TargetPart == "Chest" then
			part = character:FindFirstChild("UpperTorso")
				or character:FindFirstChild("Torso")
				or character:FindFirstChild("HumanoidRootPart")

		elseif S.TargetPart == "Legs" then
			part = character:FindFirstChild("LeftLowerLeg")
				or character:FindFirstChild("RightLowerLeg")
				or character:FindFirstChild("Left Leg")
				or character:FindFirstChild("HumanoidRootPart")
		end

		if part then
			return part.Position
		end

		return nil
	end

	local function canSeeTarget(position, character, camera)
		if not S.WallCheck then
			return true
		end

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {
			player.Character
		}
		params.IgnoreWater = true

		local direction = position - camera.CFrame.Position
		local result = workspace:Raycast(
			camera.CFrame.Position,
			direction,
			params
		)

		return result ~= nil
			and result.Instance:IsDescendantOf(character)
	end

	local function getClosestTarget(camera)
		local bestPosition = nil
		local bestScore = S.FOVSize
		local viewport = camera.ViewportSize
		local center = Vector2.new(viewport.X / 2, viewport.Y / 2)

		local myCharacter = player.Character
		local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")

		if not myRoot then
			return nil
		end

		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and other.Character then
				local character = other.Character
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local root = character:FindFirstChild("HumanoidRootPart")

				local sameTeam = S.TeamCheck
					and player.Team ~= nil
					and other.Team == player.Team

				if humanoid and humanoid.Health > 0
					and root and not sameTeam then

					local worldPosition = getTargetPosition(character)

					if worldPosition then
						local distance = (root.Position - myRoot.Position).Magnitude

						if distance <= S.MaxDistance
							and canSeeTarget(worldPosition, character, camera) then

							local point, visible = camera:WorldToViewportPoint(worldPosition)

							if visible and point.Z > 0 then
								local screenDistance = (
									Vector2.new(point.X, point.Y) - center
								).Magnitude

								if screenDistance < bestScore then
									bestScore = screenDistance
									bestPosition = worldPosition
								end
							end
						end
					end
				end
			end
		end

		return bestPosition
	end

	--====================================================
	-- PLAYER ESP
	--====================================================

	local function removePlayerESP(other)
		local data = playerESP[other]

		if data then
			if data.Highlight then
				data.Highlight:Destroy()
			end

			if data.Billboard then
				data.Billboard:Destroy()
			end

			playerESP[other] = nil
		end
	end

	local function createPlayerESP(other, character)
		local highlight = Instance.new("Highlight")
		highlight.Name = "ArwenPlayerHighlight"
		highlight.Adornee = character
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = 0.1
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Parent = workspace

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "ArwenPlayerInfo"
		billboard.Size = UDim2.fromOffset(200, 42)
		billboard.StudsOffset = Vector3.new(0, 2.8, 0)
		billboard.AlwaysOnTop = true
		billboard.Parent = gui

		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Font = Enum.Font.GothamBold
		text.TextSize = 11
		text.TextColor3 = S.ESPColor
		text.TextStrokeTransparency = 0.25
		text.TextWrapped = true
		text.Parent = billboard

		playerESP[other] = {
			Character = character,
			Highlight = highlight,
			Billboard = billboard,
			Text = text
		}
	end

	local function updatePlayerESP()
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				if not S.PlayerESP then
					removePlayerESP(other)
				elseif other.Character then
					local character = other.Character
					local data = playerESP[other]

					if data and data.Character ~= character then
						removePlayerESP(other)
						data = nil
					end

					if not data then
						createPlayerESP(other, character)
						data = playerESP[other]
					end

					local head = character:FindFirstChild("Head")
					local humanoid = character:FindFirstChildOfClass("Humanoid")
					local root = character:FindFirstChild("HumanoidRootPart")
					local myRoot = player.Character
						and player.Character:FindFirstChild("HumanoidRootPart")

					if data and head and humanoid and root then
						data.Highlight.OutlineColor = S.ESPColor
						data.Highlight.Enabled = true
						data.Billboard.Adornee = head
						data.Billboard.Enabled = true

						local textParts = {}

						if S.ESPNames then
							table.insert(textParts, other.DisplayName)
						end

						if S.ESPHealth then
							table.insert(
								textParts,
								"HP " .. tostring(math.floor(humanoid.Health))
							)
						end

						if S.ESPDistance and myRoot then
							local distance = math.floor(
								(myRoot.Position - root.Position).Magnitude
							)
							table.insert(textParts, tostring(distance) .. "m")
						end

						data.Text.Text = table.concat(textParts, " | ")
						data.Text.TextColor3 = S.ESPColor
					elseif data then
						data.Highlight.Enabled = false
						data.Billboard.Enabled = false
					end
				else
					removePlayerESP(other)
				end
			end
		end
	end

	Players.PlayerRemoving:Connect(function(other)
		removePlayerESP(other)

		if radarDots[other] then
			radarDots[other]:Destroy()
			radarDots[other] = nil
		end
	end)

	--====================================================
	-- LOOT ESP
	--====================================================

	local function getLootPart(object)
		if object:IsA("BasePart") then
			return object
		end

		if object:IsA("Model") then
			return object.PrimaryPart
				or object:FindFirstChildWhichIsA("BasePart", true)
		end

		return nil
	end

	local function removeLootESP(object)
		local data = lootESP[object]

		if data then
			data.Highlight:Destroy()
			data.Billboard:Destroy()
			lootESP[object] = nil
		end
	end

	local function createLootESP(object, part)
		local highlight = Instance.new("Highlight")
		highlight.Name = "ArwenLootHighlight"
		highlight.Adornee = object
		highlight.FillTransparency = 1
		highlight.OutlineColor = Color3.fromRGB(255, 210, 80)
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Parent = workspace

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "ArwenLootInfo"
		billboard.Size = UDim2.fromOffset(160, 25)
		billboard.StudsOffset = Vector3.new(0, 2, 0)
		billboard.AlwaysOnTop = true
		billboard.Adornee = part
		billboard.Parent = gui

		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Font = Enum.Font.GothamBold
		text.TextSize = 11
		text.TextColor3 = Color3.fromRGB(255, 210, 80)
		text.TextStrokeTransparency = 0.3
		text.Parent = billboard

		lootESP[object] = {
			Highlight = highlight,
			Billboard = billboard,
			Text = text
		}
	end

	local function updateLootESP()
		if not S.LootESP then
			for object in pairs(lootESP) do
				removeLootESP(object)
			end
			return
		end

		local myRoot = player.Character
			and player.Character:FindFirstChild("HumanoidRootPart")

		if not myRoot then return end

		local tagged = CollectionService:GetTagged("ArwenLoot")
		local present = {}

		for _, object in ipairs(tagged) do
			present[object] = true

			local part = getLootPart(object)

			if part then
				if not lootESP[object] then
					createLootESP(object, part)
				end

				local data = lootESP[object]

				if data then
					local distance = math.floor(
						(myRoot.Position - part.Position).Magnitude
					)

					data.Billboard.Adornee = part
					data.Billboard.Enabled = distance <= S.RadarRange * 2
					data.Text.Text = object.Name .. " | " .. distance .. "m"
				end
			end
		end

		for object in pairs(lootESP) do
			if not present[object] then
				removeLootESP(object)
			end
		end
	end

	--====================================================
	-- RADAR UPDATE
	--====================================================

	local function updateRadar()
		radar.Visible = S.RadarEnabled

		if not S.RadarEnabled then
			for _, dot in pairs(radarDots) do
				dot.Visible = false
			end
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")

		if not root then return end

		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				local otherRoot = other.Character
					and other.Character:FindFirstChild("HumanoidRootPart")

				if otherRoot then
					local dot = radarDots[other]

					if not dot then
						dot = makeRadarDot()
						radarDots[other] = dot
					end

					local relative = root.CFrame:PointToObjectSpace(
						otherRoot.Position
					)

					local range = S.RadarRange
					local x = math.clamp(relative.X / range, -1, 1)
					local y = math.clamp(-relative.Z / range, -1, 1)

					dot.Position = UDim2.new(
						0.5, x * 62 - 3,
						0.5, y * 62 - 3
					)

					dot.Visible = Vector2.new(
						relative.X, relative.Z
					).Magnitude <= range
				elseif radarDots[other] then
					radarDots[other].Visible = false
				end
			end
		end
	end

	--====================================================
	-- MOVEMENT AND CAMERA
	--====================================================

	local function updateMovement()
		local character = player.Character
		local humanoid = character
			and character:FindFirstChildOfClass("Humanoid")

		if humanoid ~= currentHumanoid then
			currentHumanoid = humanoid
			speedApplied = false
			jumpApplied = false

			if humanoid then
				originalWalkSpeed = humanoid.WalkSpeed
				originalJumpPower = humanoid.JumpPower
				originalJumpHeight = humanoid.JumpHeight
			end
		end

		if not humanoid then return end

		if S.SpeedEnabled then
			humanoid.WalkSpeed = S.WalkSpeed
			speedApplied = true
		elseif speedApplied then
			humanoid.WalkSpeed = originalWalkSpeed
			speedApplied = false
		end

		if S.JumpEnabled then
			if humanoid.UseJumpPower then
				humanoid.JumpPower = S.JumpPower
			else
				humanoid.JumpHeight = math.max(1, S.JumpPower / 7)
			end

			jumpApplied = true
		elseif jumpApplied then
			humanoid.JumpPower = originalJumpPower
			humanoid.JumpHeight = originalJumpHeight
			jumpApplied = false
		end
	end

	local function updateCamera()
		local camera = workspace.CurrentCamera
		if not camera then return end

		if camera ~= currentCamera then
			currentCamera = camera
			originalCameraFOV = camera.FieldOfView
			cameraFOVApplied = false
		end

		if S.CameraFOVEnabled then
			camera.FieldOfView = S.CameraFOV
			cameraFOVApplied = true
		elseif cameraFOVApplied then
			camera.FieldOfView = originalCameraFOV
			cameraFOVApplied = false
		end

		if S.AimEnabled and S.AimHeld then
			local targetPosition = getClosestTarget(camera)

			if targetPosition then
				local current = camera.CFrame
				local destination = CFrame.lookAt(
					current.Position,
					targetPosition
				)

				local alpha = math.clamp(1 / S.Smoothness, 0.05, 1)
				camera.CFrame = current:Lerp(destination, alpha)
			end
		end
	end

	--====================================================
	-- DRAG WINDOW
	--====================================================

	local dragging = false
	local dragStart = nil
	local startPosition = nil

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			dragging = true
			dragStart = input.Position
			startPosition = main.Position
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if dragging and (
			input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			) then
			local delta = input.Position - dragStart

			main.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	--====================================================
	-- CLEANUP / UNLOAD
	--====================================================

	local function cleanup()
		if not running then return end
		running = false

		RunService:UnbindFromRenderStep("ArwenMenuUpdate")

		for other in pairs(playerESP) do
			removePlayerESP(other)
		end

		for object in pairs(lootESP) do
			removeLootESP(object)
		end

		for _, dot in pairs(radarDots) do
			dot:Destroy()
		end

		if currentHumanoid and currentHumanoid.Parent then
			if speedApplied then
				currentHumanoid.WalkSpeed = originalWalkSpeed
			end

			if jumpApplied then
				currentHumanoid.JumpPower = originalJumpPower
				currentHumanoid.JumpHeight = originalJumpHeight
			end
		end

		if currentCamera and currentCamera.Parent
			and cameraFOVApplied then
			currentCamera.FieldOfView = originalCameraFOV
		end

		gui:Destroy()
	end

	unloadButton.Activated:Connect(cleanup)

	--====================================================
	-- MAIN LOOP
	--====================================================

	RunService:BindToRenderStep(
		"ArwenMenuUpdate",
		Enum.RenderPriority.Camera.Value + 1,
		function()
			if not running then return end

			local camera = workspace.CurrentCamera
			if not camera then return end

			local viewport = camera.ViewportSize

			-- FOV circle starts hidden.
			fovCircle.Visible = S.FOVEnabled
			fovCircle.Size = UDim2.fromOffset(
				S.FOVSize * 2,
				S.FOVSize * 2
			)
			fovCircle.Position = UDim2.fromOffset(
				viewport.X / 2,
				viewport.Y / 2
			)

			crosshair.Visible = S.CrosshairEnabled
			crosshair.Position = UDim2.fromOffset(
				viewport.X / 2,
				viewport.Y / 2
			)

			updateMovement()
			updateCamera()

			if os.clock() - lastVisualUpdate >= 0.12 then
				lastVisualUpdate = os.clock()
				updatePlayerESP()
				updateLootESP()
				updateRadar()
			end
		end
	)

	print("ARWEN MENU V5.0 LOADED SUCCESSFULLY!")

end
