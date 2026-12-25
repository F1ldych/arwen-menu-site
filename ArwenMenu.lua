return function()
    --==============================================================
    -- ARWEN MENU V6.0
    -- Own Roblox experience / LocalScript ModuleScript
    -- Put this ModuleScript in ReplicatedStorage as "ArwenMenu".
    -- Keep the existing ArwenLoader LocalScript:
    -- require(ReplicatedStorage:WaitForChild("ArwenMenu"))()
    --==============================================================

    local Players = game:GetService("Players")
    local UIS = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local CollectionService = game:GetService("CollectionService")
    local TextChatService = game:GetService("TextChatService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    -- A previous run is cleaned up before this one starts.
    local oldGui = playerGui:FindFirstChild("ArwenMenuV6")
    if oldGui then oldGui:Destroy() end
    pcall(function() RunService:UnbindFromRenderStep("ArwenMenuV6_Update") end)

    local S = {
        MenuKey = Enum.KeyCode.RightAlt,
        AimEnabled = false,
        AimHeld = false,
        AimKey = Enum.UserInputType.MouseButton2,
        AimMode = "Camera Aim",
        TargetPart = "Head",
        FOVEnabled = false,
        FOVLimit = true,
        FOVSize = 150,
        Smoothness = 8,
        MaxDistance = 500,
        VisibleCheck = true,
        WallCheck = true,
        TeamCheck = true,
        Triggerbot = false,
        TriggerDelay = 0.15,
        TargetLine = false,
        PlayerESP = false,
        Chams = false,
        ChamsThroughWalls = false,
        ESPNames = true,
        ESPHealth = true,
        ESPDistance = true,
        ChamsFillTransparency = 0.82,
        ESPColor = Color3.fromRGB(167, 112, 255),
        LootESP = false,
        VehicleESP = false,
        RadarEnabled = false,
        RadarRange = 300,
        CrosshairEnabled = false,
        SpeedEnabled = false,
        WalkSpeed = 24,
        JumpEnabled = false,
        JumpPower = 50,
        CameraFOVEnabled = false,
        CameraFOV = 80,
        RecoilMultiplier = 1,
        SpreadMultiplier = 1,
        FireRateMultiplier = 1,
        MenuTransparency = 5,
        MenuScale = 1,
    }

    local accent = Color3.fromRGB(152, 108, 255)
    local colors = {
        Purple = Color3.fromRGB(152, 108, 255),
        Blue = Color3.fromRGB(83, 151, 255),
        Red = Color3.fromRGB(255, 91, 112),
        Green = Color3.fromRGB(91, 221, 154),
    }

    local running = true
    local connections = {}
    local playerObjects = {}
    local lootObjects = {}
    local vehicleObjects = {}
    local radarDots = {}
    local waitingBind = nil
    local dragging = false
    local dragStart, dragOrigin
    local lastVisualUpdate = 0
    local lastTriggerTime = 0
    local currentHumanoid
    local originalWalkSpeed, originalJumpPower, originalJumpHeight
    local speedApplied, jumpApplied = false, false
    local currentCamera, originalCameraFOV, cameraFOVApplied
    local shotLogLines = {}
    local cleanup

    local function connect(signal, callback)
        local c = signal:Connect(callback)
        table.insert(connections, c)
        return c
    end

    local function make(className, props, parent)
        local obj = Instance.new(className)
        for k, v in pairs(props or {}) do obj[k] = v end
        obj.Parent = parent
        return obj
    end

    local function corner(obj, radius)
        make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, obj)
    end

    local function outline(obj, color, thickness, transparency)
        return make("UIStroke", {
            Color = color or Color3.fromRGB(54, 60, 78),
            Thickness = thickness or 1,
            Transparency = transparency or 0,
        }, obj)
    end

    local gui = make("ScreenGui", {
        Name = "ArwenMenuV6",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 50,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, playerGui)

    local scale = make("UIScale", {Scale = S.MenuScale}, nil)

    local window = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(930, 610),
        BackgroundColor3 = Color3.fromRGB(14, 17, 26),
        BackgroundTransparency = S.MenuTransparency / 100,
        BorderSizePixel = 0,
    }, gui)
    corner(window, 12)
    outline(window, Color3.fromRGB(54, 61, 83), 1)
    scale.Parent = window

    local sidebar = make("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 190, 1, 0),
        BackgroundColor3 = Color3.fromRGB(17, 21, 32),
        BorderSizePixel = 0,
    }, window)
    corner(sidebar, 12)

    local divider = make("Frame", {
        Position = UDim2.new(0, 189, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Color3.fromRGB(43, 49, 65),
        BorderSizePixel = 0,
    }, window)

    local brandMark = make("Frame", {
        Position = UDim2.fromOffset(18, 18),
        Size = UDim2.fromOffset(38, 38),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
    }, sidebar)
    corner(brandMark, 10)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "A",
        Font = Enum.Font.GothamBlack,
        TextSize = 23,
        TextColor3 = Color3.new(1, 1, 1),
    }, brandMark)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(66, 17),
        Size = UDim2.fromOffset(110, 22),
        Text = "ARWEN",
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.fromRGB(245, 242, 255),
    }, sidebar)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(66, 38),
        Size = UDim2.fromOffset(110, 15),
        Text = "MENU  /  V6.0",
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.fromRGB(133, 142, 163),
    }, sidebar)

    local navHolder = make("Frame", {
        Position = UDim2.fromOffset(10, 78),
        Size = UDim2.new(1, -20, 1, -95),
        BackgroundTransparency = 1,
    }, sidebar)
    local navLayout = make("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, navHolder)

    local mainArea = make("Frame", {
        Position = UDim2.fromOffset(190, 0),
        Size = UDim2.new(1, -190, 1, 0),
        BackgroundTransparency = 1,
    }, window)

    local topbar = make("Frame", {
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = Color3.fromRGB(17, 21, 32),
        BorderSizePixel = 0,
    }, mainArea)

    local pageTitle = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(25, 12),
        Size = UDim2.new(1, -120, 0, 25),
        Text = "AIMBOT",
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.fromRGB(245, 242, 255),
    }, topbar)

    local pageSubtitle = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(25, 37),
        Size = UDim2.new(1, -120, 0, 17),
        Text = "Targeting and aim assistance controls",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.fromRGB(136, 145, 165),
    }, topbar)

    local hideButton = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -20, 0.5, 0),
        Size = UDim2.fromOffset(32, 30),
        BackgroundColor3 = Color3.fromRGB(35, 41, 56),
        Text = "–",
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextColor3 = Color3.fromRGB(230, 230, 240),
        BorderSizePixel = 0,
    }, topbar)
    corner(hideButton, 6)

    local pageContainer = make("Frame", {
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(1, 0, 1, -66),
        BackgroundTransparency = 1,
    }, mainArea)

    local pageNames = {
        "AIMBOT", "VISUALS", "PLAYER", "VEHICLE",
        "WEAPON", "DIAGNOSTICS", "CHAT", "THEME", "SETTINGS"
    }
    local pageDescriptions = {
        AIMBOT = "Targeting, visibility checks and aim assistance",
        VISUALS = "Player highlights, chams, loot and radar",
        PLAYER = "Player list and local player information",
        VEHICLE = "Tagged vehicle discovery and visual controls",
        WEAPON = "Client-side development parameters for your weapon scripts",
        DIAGNOSTICS = "Runtime status, shot log and game diagnostics",
        CHAT = "Send a message through the experience chat",
        THEME = "Customize the ARWEN interface appearance",
        SETTINGS = "Menu keybind, window size and unload controls",
    }

    local pages, navButtons, accentObjects = {}, {}, {}

    local function addAccent(obj, property)
        table.insert(accentObjects, {Object = obj, Property = property or "BackgroundColor3"})
    end

    local function applyAccent(color)
        accent = color
        brandMark.BackgroundColor3 = accent
        for _, item in ipairs(accentObjects) do
            if item.Object and item.Object.Parent then
                pcall(function() item.Object[item.Property] = accent end)
            end
        end
    end

    local function makePage(name)
        local page = make("ScrollingFrame", {
            Name = name,
            Position = UDim2.fromOffset(18, 16),
            Size = UDim2.new(1, -36, 1, -30),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        }, pageContainer)
        make("UIPadding", {
            PaddingTop = UDim.new(0, 2),
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 8),
        }, page)
        make("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, page)
        pages[name] = page
        return page
    end

    -- Sidebar group labels and navigation buttons.
    local navOrder = 0
    local function navLabel(text)
        navOrder += 1
        make("TextLabel", {
            LayoutOrder = navOrder,
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(112, 122, 145),
        }, navHolder)
    end

    local function showPage(name)
        for pageName, page in pairs(pages) do
            page.Visible = pageName == name
        end
        for pageName, button in pairs(navButtons) do
            button.BackgroundColor3 = pageName == name
                and Color3.fromRGB(49, 42, 70)
                or Color3.fromRGB(17, 21, 32)
            button.TextColor3 = pageName == name
                and Color3.fromRGB(245, 239, 255)
                or Color3.fromRGB(158, 166, 184)
        end
        pageTitle.Text = name
        pageSubtitle.Text = pageDescriptions[name] or "ARWEN controls"
    end

    local function navButton(name)
        navOrder += 1
        local b = make("TextButton", {
            LayoutOrder = navOrder,
            Size = UDim2.new(1, 0, 0, 33),
            BackgroundColor3 = Color3.fromRGB(17, 21, 32),
            BorderSizePixel = 0,
            Text = "   " .. name,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(158, 166, 184),
            AutoButtonColor = false,
        }, navHolder)
        corner(b, 6)
        navButtons[name] = b
        connect(b.Activated, function() showPage(name) end)
    end

    navLabel("CRIME")
    for _, name in ipairs({"AIMBOT", "VISUALS", "PLAYER", "VEHICLE", "WEAPON", "DIAGNOSTICS"}) do
        navButton(name)
    end
    navLabel("APP")
    for _, name in ipairs({"CHAT", "THEME", "SETTINGS"}) do
        navButton(name)
    end

    for _, name in ipairs(pageNames) do makePage(name) end

    -- Reusable controls.
    local pageOrder = {}
    local function row(page, height)
        pageOrder[page] = (pageOrder[page] or 0) + 1
        local r = make("Frame", {
            LayoutOrder = pageOrder[page],
            Size = UDim2.new(1, -4, 0, height),
            BackgroundColor3 = Color3.fromRGB(21, 26, 39),
            BorderSizePixel = 0,
        }, page)
        corner(r, 7)
        outline(r, Color3.fromRGB(42, 49, 66), 1, 0.35)
        return r
    end

    local function section(page, text, subtitle)
        local r = make("Frame", {
            LayoutOrder = (pageOrder[page] or 0) + 1,
            Size = UDim2.new(1, -4, 0, subtitle and 48 or 30),
            BackgroundTransparency = 1,
        }, page)
        pageOrder[page] = (pageOrder[page] or 0) + 1
        make("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = accent,
        }, r)
        if subtitle then
            make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 21),
                Size = UDim2.new(1, 0, 0, 20),
                Text = subtitle,
                Font = Enum.Font.Gotham,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.fromRGB(130, 140, 160),
            }, r)
        end
    end

    local function addInfo(page, text, height)
        local r = row(page, height or 48)
        local t = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 5),
            Size = UDim2.new(1, -24, 1, -10),
            Text = text,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextColor3 = Color3.fromRGB(147, 156, 176),
        }, r)
        return t
    end

    local function addToggle(page, title, initial, callback, description)
        local r = row(page, description and 54 or 43)
        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 4),
            Size = UDim2.new(1, -145, 0, 20),
            Text = title,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(225, 228, 238),
        }, r)
        if description then
            make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(12, 25),
                Size = UDim2.new(1, -145, 0, 18),
                Text = description,
                Font = Enum.Font.Gotham,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.fromRGB(125, 136, 156),
            }, r)
        end
        local enabled = initial
        local b = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(74, 25),
            BackgroundColor3 = enabled and accent or Color3.fromRGB(46, 52, 68),
            BorderSizePixel = 0,
            Text = enabled and "ON" or "OFF",
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = Color3.new(1, 1, 1),
        }, r)
        corner(b, 6)
        connect(b.Activated, function()
            enabled = not enabled
            b.Text = enabled and "ON" or "OFF"
            b.BackgroundColor3 = enabled and accent or Color3.fromRGB(46, 52, 68)
            callback(enabled)
        end)
        return b
    end

    local function addCycle(page, title, values, initial, callback)
        local r = row(page, 43)
        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -170, 1, 0),
            Text = title,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(225, 228, 238),
        }, r)
        local index = table.find(values, initial) or 1
        local b = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(145, 27),
            BackgroundColor3 = Color3.fromRGB(39, 45, 61),
            BorderSizePixel = 0,
            Text = tostring(values[index]) .. "  ▾",
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextColor3 = Color3.fromRGB(221, 225, 237),
        }, r)
        corner(b, 6)
        connect(b.Activated, function()
            index = index % #values + 1
            b.Text = tostring(values[index]) .. "  ▾"
            callback(values[index])
        end)
        return b
    end

    local function addSlider(page, title, minValue, maxValue, initial, callback, decimals)
        local r = row(page, 61)
        local valueLabel = make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 5),
            Size = UDim2.new(1, -24, 0, 18),
            Text = title .. "  —  " .. tostring(initial),
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(225, 228, 238),
        }, r)
        local bar = make("Frame", {
            Position = UDim2.fromOffset(12, 37),
            Size = UDim2.new(1, -24, 0, 7),
            BackgroundColor3 = Color3.fromRGB(49, 55, 72),
            BorderSizePixel = 0,
            Active = true,
        }, r)
        corner(bar, 5)
        local percent = (initial - minValue) / (maxValue - minValue)
        local fill = make("Frame", {
            Size = UDim2.new(math.clamp(percent, 0, 1), 0, 1, 0),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
        }, bar)
        corner(fill, 5)
        addAccent(fill)
        local knob = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(math.clamp(percent, 0, 1), 0, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = Color3.fromRGB(245, 240, 255),
            BorderSizePixel = 0,
        }, bar)
        corner(knob, 20)
        local draggingSlider = false
        local function setValue(x)
            local p = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local raw = minValue + p * (maxValue - minValue)
            local value
            if decimals and decimals > 0 then
                local mult = 10 ^ decimals
                value = math.floor(raw * mult + 0.5) / mult
            else
                value = math.floor(raw + 0.5)
            end
            fill.Size = UDim2.new(p, 0, 1, 0)
            knob.Position = UDim2.new(p, 0, 0.5, 0)
            valueLabel.Text = title .. "  —  " .. tostring(value)
            callback(value)
        end
        connect(bar.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = true
                setValue(input.Position.X)
            end
        end)
        connect(UIS.InputChanged, function(input)
            if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                setValue(input.Position.X)
            end
        end)
        connect(UIS.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = false
            end
        end)
    end

    local function addBind(page, title, initial, callback, keyboardOnly)
        local r = row(page, 43)
        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -180, 1, 0),
            Text = title,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.fromRGB(225, 228, 238),
        }, r)
        local b = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(155, 27),
            BackgroundColor3 = Color3.fromRGB(39, 45, 61),
            BorderSizePixel = 0,
            Text = initial.Name,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextColor3 = Color3.fromRGB(221, 225, 237),
        }, r)
        corner(b, 6)
        connect(b.Activated, function()
            waitingBind = {Button = b, Callback = callback, KeyboardOnly = keyboardOnly, Previous = initial}
            b.Text = "PRESS KEY..."
        end)
        return b
    end

    local function addAction(page, title, callback)
        local r = row(page, 43)
        local b = make("TextButton", {
            Position = UDim2.fromOffset(12, 7),
            Size = UDim2.new(1, -24, 0, 29),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
            Text = title,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = Color3.new(1, 1, 1),
        }, r)
        corner(b, 6)
        addAccent(b)
        connect(b.Activated, callback)
        return b
    end

    -- Client API for the weapon LocalScripts in THIS experience.
    -- The server must still validate every shot, target, distance and line of sight.
    local api = playerGui:FindFirstChild("ArwenClientAPI")
    if api then api:Destroy() end
    api = make("Folder", {Name = "ArwenClientAPI"}, playerGui)
    local getAimTarget = make("BindableFunction", {Name = "GetAimTarget"}, api)
    local triggerRequested = make("BindableEvent", {Name = "TriggerRequested"}, api)
    local shotLogged = make("BindableEvent", {Name = "ShotLogged"}, api)
    local weaponConfig = make("Folder", {Name = "WeaponConfig"}, api)
    local function configValue(name, value)
        local v = make("NumberValue", {Name = name, Value = value}, weaponConfig)
        return v
    end
    local recoilValue = configValue("RecoilMultiplier", S.RecoilMultiplier)
    local spreadValue = configValue("SpreadMultiplier", S.SpreadMultiplier)
    local fireRateValue = configValue("FireRateMultiplier", S.FireRateMultiplier)

    -- AIMBOT page
    local aimPage = pages.AIMBOT
    section(aimPage, "TARGETING", "Aim controls for your own game's player characters")
    addToggle(aimPage, "Enable aim assistance", false, function(v)
        S.AimEnabled = v
        if not v then S.AimHeld = false end
    end, "Master switch for all aim assistance modes")
    addBind(aimPage, "Hold-to-aim key", S.AimKey, function(v) S.AimKey = v end, false)
    addCycle(aimPage, "Aim mode", {"Camera Aim", "Silent Aim API"}, S.AimMode, function(v) S.AimMode = v end)
    addCycle(aimPage, "Target part", {"Head", "Chest", "Legs"}, S.TargetPart, function(v) S.TargetPart = v end)
    addToggle(aimPage, "Visible Check", true, function(v) S.VisibleCheck = v end, "Target must be on screen and in front of the camera")
    addToggle(aimPage, "Wall Check", true, function(v) S.WallCheck = v end, "Raycast rejects targets blocked by map geometry")
    addToggle(aimPage, "Team Check", true, function(v) S.TeamCheck = v end, "Ignore players on the same team")
    addToggle(aimPage, "FOV circle", false, function(v) S.FOVEnabled = v end, "The circle is hidden automatically when the menu starts")
    addToggle(aimPage, "Limit target to FOV", true, function(v) S.FOVLimit = v end)
    addSlider(aimPage, "FOV size", 40, 450, S.FOVSize, function(v) S.FOVSize = v end)
    addSlider(aimPage, "Aim smoothness", 1, 20, S.Smoothness, function(v) S.Smoothness = v end)
    addSlider(aimPage, "Maximum target distance", 50, 1500, S.MaxDistance, function(v) S.MaxDistance = v end)
    addToggle(aimPage, "Triggerbot event", false, function(v) S.Triggerbot = v end, "Signals your weapon LocalScript; it does not fire by itself")
    addSlider(aimPage, "Trigger delay", 0.05, 1, S.TriggerDelay, function(v) S.TriggerDelay = v end, 2)
    addToggle(aimPage, "Target line", false, function(v) S.TargetLine = v end, "Draws a local line to the selected target")
    addInfo(aimPage, "Silent Aim API: your own weapon LocalScript can call PlayerGui.ArwenClientAPI.GetAimTarget:Invoke() while aim is held. The server must independently raycast and validate the shot.", 58)

    -- VISUALS page
    local visualPage = pages.VISUALS
    section(visualPage, "PLAYER VISUALS", "Local-only highlights and player information")
    addToggle(visualPage, "Player ESP outline", false, function(v) S.PlayerESP = v end)
    addToggle(visualPage, "Chams", false, function(v) S.Chams = v end, "Colored character fill and outline")
    addToggle(visualPage, "Chams through walls", false, function(v) S.ChamsThroughWalls = v end, "OFF means occluded highlights; ON means always-on-top")
    addToggle(visualPage, "Player names", true, function(v) S.ESPNames = v end)
    addToggle(visualPage, "Health text", true, function(v) S.ESPHealth = v end)
    addToggle(visualPage, "Distance text", true, function(v) S.ESPDistance = v end)
    addCycle(visualPage, "Highlight color", {"Purple", "Blue", "Red", "Green"}, "Purple", function(v) S.ESPColor = colors[v] end)
    addSlider(visualPage, "Chams fill transparency", 0, 100, 82, function(v) S.ChamsFillTransparency = v / 100 end)
    section(visualPage, "WORLD VISUALS")
    addToggle(visualPage, "Loot ESP", false, function(v) S.LootESP = v end, "Tag your loot models or parts with CollectionService tag ArwenLoot")
    addToggle(visualPage, "Vehicle ESP", false, function(v) S.VehicleESP = v end, "Tag your vehicle models with CollectionService tag ArwenVehicle")
    addToggle(visualPage, "Player radar", false, function(v) S.RadarEnabled = v end)
    addSlider(visualPage, "Radar range", 50, 1500, S.RadarRange, function(v) S.RadarRange = v end)
    addToggle(visualPage, "Custom crosshair", false, function(v) S.CrosshairEnabled = v end)

    -- PLAYER page
    local playerPage = pages.PLAYER
    section(playerPage, "PLAYER OVERVIEW", "Live information for players in this server")
    local playerListText = addInfo(playerPage, "Loading player list...", 170)
    local refreshPlayersButton = addAction(playerPage, "REFRESH PLAYER LIST", function() end)

    -- VEHICLE page
    local vehiclePage = pages.VEHICLE
    section(vehiclePage, "VEHICLE TOOLS", "Vehicle discovery uses the ArwenVehicle CollectionService tag")
    addToggle(vehiclePage, "Vehicle highlight", false, function(v) S.VehicleESP = v end)
    local vehicleListText = addInfo(vehiclePage, "No vehicle scan performed yet.", 150)
    addAction(vehiclePage, "SCAN TAGGED VEHICLES", function()
        local names = {}
        for _, item in ipairs(CollectionService:GetTagged("ArwenVehicle")) do
            table.insert(names, item.Name .. " (" .. item.ClassName .. ")")
        end
        vehicleListText.Text = #names > 0 and table.concat(names, "\n") or "No objects tagged ArwenVehicle were found."
    end)
    addInfo(vehiclePage, "Vehicle driving, handling and ownership are controlled by your game's vehicle scripts. This menu only discovers and highlights tagged vehicles.", 58)

    -- WEAPON page
    local weaponPage = pages.WEAPON
    section(weaponPage, "WEAPON DEVELOPMENT CONFIG", "Local config values exposed to your own weapon LocalScripts")
    addSlider(weaponPage, "Recoil multiplier", 0, 2, 1, function(v)
        S.RecoilMultiplier = v
        recoilValue.Value = v
    end, 2)
    addSlider(weaponPage, "Spread multiplier", 0, 2, 1, function(v)
        S.SpreadMultiplier = v
        spreadValue.Value = v
    end, 2)
    addSlider(weaponPage, "Fire rate multiplier", 0.25, 2, 1, function(v)
        S.FireRateMultiplier = v
        fireRateValue.Value = v
    end, 2)
    addInfo(weaponPage, "These are development settings, not automatic weapon modifications. Your weapon LocalScripts can read PlayerGui.ArwenClientAPI.WeaponConfig values. Server-side weapon rules must remain authoritative.", 64)

    -- DIAGNOSTICS page
    local diagnosticsPage = pages.DIAGNOSTICS
    section(diagnosticsPage, "RUNTIME STATUS", "Local client diagnostics")
    local diagnosticText = addInfo(diagnosticsPage, "ARWEN V6.0 starting...", 95)
    section(diagnosticsPage, "SHOT LOG", "Your weapon LocalScript can fire ArwenClientAPI.ShotLogged")
    local shotLogText = addInfo(diagnosticsPage, "No shots logged yet.", 150)
    addAction(diagnosticsPage, "CLEAR SHOT LOG", function()
        table.clear(shotLogLines)
        shotLogText.Text = "No shots logged yet."
    end)

    -- CHAT page
    local chatPage = pages.CHAT
    section(chatPage, "EXPERIENCE CHAT", "Send a message using Roblox TextChatService")
    local chatRow = row(chatPage, 92)
    local chatInput = make("TextBox", {
        Position = UDim2.fromOffset(12, 10),
        Size = UDim2.new(1, -24, 0, 34),
        BackgroundColor3 = Color3.fromRGB(35, 41, 56),
        BorderSizePixel = 0,
        PlaceholderText = "Write a message...",
        PlaceholderColor3 = Color3.fromRGB(130, 140, 160),
        Text = "",
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(240, 240, 245),
    }, chatRow)
    corner(chatInput, 6)
    local chatStatus = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 51),
        Size = UDim2.new(1, -24, 0, 25),
        Text = "Messages are sent only when you press Send.",
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.fromRGB(130, 140, 160),
    }, chatRow)
    addAction(chatPage, "SEND MESSAGE", function()
        local message = chatInput.Text
        if message == "" then
            chatStatus.Text = "Enter a message first."
            return
        end
        local ok, err = pcall(function()
            local channels = TextChatService:FindFirstChild("TextChannels")
            local general = channels and channels:FindFirstChild("RBXGeneral")
            if not general then error("RBXGeneral channel not found") end
            general:SendAsync(message)
        end)
        chatStatus.Text = ok and "Message sent." or ("Could not send: " .. tostring(err))
        if ok then chatInput.Text = "" end
    end)

    -- THEME page
    local themePage = pages.THEME
    section(themePage, "INTERFACE THEME", "Choose an accent color for the ARWEN interface")
    addCycle(themePage, "Accent color", {"Purple", "Blue", "Red", "Green"}, "Purple", function(v)
        applyAccent(colors[v])
    end)
    addSlider(themePage, "Window transparency", 0, 35, S.MenuTransparency, function(v)
        S.MenuTransparency = v
        window.BackgroundTransparency = v / 100
    end)
    addSlider(themePage, "Interface scale", 80, 115, 100, function(v)
        S.MenuScale = v / 100
        scale.Scale = S.MenuScale
    end)

    -- SETTINGS page
    local settingsPage = pages.SETTINGS
    section(settingsPage, "MENU SETTINGS", "Controls for the ARWEN interface")
    addBind(settingsPage, "Toggle menu key", S.MenuKey, function(v) S.MenuKey = v end, true)
    addInfo(settingsPage, "Default key is RightAlt. Click the keybind button to choose another keyboard key.", 45)
    addAction(settingsPage, "UNLOAD ARWEN MENU", function()
        if cleanup then cleanup() end
    end)

    -- Navigation initial page.
    showPage("AIMBOT")

    -- FOV ring, target line, crosshair and radar widgets.
    local fovCircle = make("Frame", {
        Name = "FOVCircle",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(S.FOVSize * 2, S.FOVSize * 2),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 5,
    }, gui)
    corner(fovCircle, 1000)
    local fovStroke = outline(fovCircle, accent, 1.5)
    local crosshair = make("Frame", {
        Name = "Crosshair",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(28, 28),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 6,
    }, gui)
    local function crossLine(size, pos)
        make("Frame", {
            Size = size,
            Position = pos,
            BackgroundColor3 = Color3.fromRGB(245, 245, 255),
            BorderSizePixel = 0,
            ZIndex = 6,
        }, crosshair)
    end
    crossLine(UDim2.fromOffset(2, 8), UDim2.new(0.5, -1, 0, 0))
    crossLine(UDim2.fromOffset(2, 8), UDim2.new(0.5, -1, 1, -8))
    crossLine(UDim2.fromOffset(8, 2), UDim2.new(0, 0, 0.5, -1))
    crossLine(UDim2.fromOffset(8, 2), UDim2.new(1, -8, 0.5, -1))

    local targetLine = make("Frame", {
        Name = "TargetLine",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(0, 1),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 4,
    }, gui)
    addAccent(targetLine)

    local radar = make("Frame", {
        Name = "Radar",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -24, 0, 25),
        Size = UDim2.fromOffset(150, 150),
        BackgroundColor3 = Color3.fromRGB(18, 22, 33),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 8,
    }, gui)
    corner(radar, 9)
    outline(radar, Color3.fromRGB(65, 73, 94), 1)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 5),
        Size = UDim2.new(1, -16, 0, 16),
        Text = "PLAYER RADAR",
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = accent,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 9,
    }, radar)
    local radarCenter = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.56),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        ZIndex = 9,
    }, radar)
    corner(radarCenter, 10)

    local function makeRadarDot()
        local d = make("Frame", {
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Color3.fromRGB(255, 90, 110),
            BorderSizePixel = 0,
            ZIndex = 9,
        }, radar)
        corner(d, 10)
        return d
    end

    -- Character part selection and line-of-sight checks.
    local function getTargetPart(character)
        if S.TargetPart == "Head" then
            return character:FindFirstChild("Head")
        elseif S.TargetPart == "Chest" then
            return character:FindFirstChild("UpperTorso")
                or character:FindFirstChild("Torso")
                or character:FindFirstChild("HumanoidRootPart")
        else
            return character:FindFirstChild("LeftLowerLeg")
                or character:FindFirstChild("RightLowerLeg")
                or character:FindFirstChild("Left Leg")
                or character:FindFirstChild("HumanoidRootPart")
        end
    end

    local function hasLineOfSight(part, character, camera)
        if not S.WallCheck then return true end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {player.Character}
        params.IgnoreWater = true
        local origin = camera.CFrame.Position
        local direction = part.Position - origin
        local result = workspace:Raycast(origin, direction, params)
        return result ~= nil and result.Instance:IsDescendantOf(character)
    end

    local function getClosestTarget(camera)
        local myCharacter = player.Character
        local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local viewport = camera.ViewportSize
        local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
        local bestPart, bestScreenDistance = nil, math.huge

        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player and other.Character then
                local char = other.Character
                local hum = char:FindFirstChildOfClass("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                local part = getTargetPart(char)
                local sameTeam = S.TeamCheck and player.Team ~= nil and other.Team == player.Team
                if hum and hum.Health > 0 and root and part and not sameTeam then
                    local worldDistance = (root.Position - myRoot.Position).Magnitude
                    if worldDistance <= S.MaxDistance then
                        local screenPoint, onScreen = camera:WorldToViewportPoint(part.Position)
                        local inFront = screenPoint.Z > 0
                        if (not S.VisibleCheck or (onScreen and inFront)) and hasLineOfSight(part, char, camera) then
                            local screenDistance = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
                            local allowed = (not S.FOVLimit) or (screenDistance <= S.FOVSize)
                            if allowed and screenDistance < bestScreenDistance then
                                bestScreenDistance = screenDistance
                                bestPart = part
                            end
                        end
                    end
                end
            end
        end
        return bestPart
    end

    getAimTarget.OnInvoke = function()
        if not S.AimEnabled or not S.AimHeld then return nil end
        local camera = workspace.CurrentCamera
        if not camera then return nil end
        return getClosestTarget(camera)
    end

    -- Player and chams visuals.
    local function removePlayerVisual(other)
        local data = playerObjects[other]
        if data then
            if data.Highlight then data.Highlight:Destroy() end
            if data.Billboard then data.Billboard:Destroy() end
            playerObjects[other] = nil
        end
    end

    local function createPlayerVisual(other, character)
        local h = make("Highlight", {
            Name = "ArwenChams",
            Adornee = character,
            FillColor = S.ESPColor,
            OutlineColor = S.ESPColor,
            FillTransparency = S.Chams and S.ChamsFillTransparency or 1,
            OutlineTransparency = 0.05,
            DepthMode = S.ChamsThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded,
            Enabled = true,
        }, workspace)
        local bb = make("BillboardGui", {
            Name = "ArwenPlayerLabel",
            Size = UDim2.fromOffset(190, 38),
            StudsOffset = Vector3.new(0, 2.8, 0),
            AlwaysOnTop = true,
            Enabled = true,
        }, gui)
        local txt = make("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = S.ESPColor,
            TextStrokeTransparency = 0.25,
            TextWrapped = true,
        }, bb)
        playerObjects[other] = {Character = character, Highlight = h, Billboard = bb, Text = txt}
    end

    local function updatePlayerVisuals()
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player then
                local wantVisual = S.PlayerESP or S.Chams
                if not wantVisual or not other.Character then
                    removePlayerVisual(other)
                else
                    local char = other.Character
                    local data = playerObjects[other]
                    if data and data.Character ~= char then
                        removePlayerVisual(other)
                        data = nil
                    end
                    if not data then
                        createPlayerVisual(other, char)
                        data = playerObjects[other]
                    end
                    local head = char:FindFirstChild("Head")
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    local root = char:FindFirstChild("HumanoidRootPart")
                    local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                    if data and head and hum and root then
                        local h = data.Highlight
                        h.Enabled = true
                        h.Adornee = char
                        h.FillColor = S.ESPColor
                        h.OutlineColor = S.ESPColor
                        h.FillTransparency = S.Chams and S.ChamsFillTransparency or 1
                        h.OutlineTransparency = ((S.PlayerESP or S.Chams) and 0.05 or 1)
                        h.DepthMode = S.ChamsThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
                        data.Billboard.Adornee = head
                        data.Billboard.Enabled = S.PlayerESP
                        local parts = {}
                        if S.ESPNames then table.insert(parts, other.DisplayName) end
                        if S.ESPHealth then table.insert(parts, "HP " .. math.floor(hum.Health)) end
                        if S.ESPDistance and myRoot then
                            table.insert(parts, math.floor((myRoot.Position - root.Position).Magnitude) .. "m")
                        end
                        data.Text.Text = table.concat(parts, "  |  ")
                        data.Text.TextColor3 = S.ESPColor
                    else
                        data.Highlight.Enabled = false
                        data.Billboard.Enabled = false
                    end
                end
            end
        end
    end

    local function removeTaggedVisual(map, obj)
        local data = map[obj]
        if data then
            if data.Highlight then data.Highlight:Destroy() end
            if data.Label then data.Label:Destroy() end
            map[obj] = nil
        end
    end

    local function createTaggedVisual(map, obj, color, name)
        local h = make("Highlight", {
            Name = name,
            Adornee = obj,
            FillTransparency = 1,
            OutlineColor = color,
            OutlineTransparency = 0,
            DepthMode = Enum.HighlightDepthMode.Occluded,
        }, workspace)
        map[obj] = {Highlight = h}
    end

    local function updateTaggedVisuals(tag, enabled, map, color, name)
        if not enabled then
            for obj in pairs(map) do removeTaggedVisual(map, obj) end
            return
        end
        local present = {}
        for _, obj in ipairs(CollectionService:GetTagged(tag)) do
            present[obj] = true
            if not map[obj] then createTaggedVisual(map, obj, color, name) end
            local data = map[obj]
            if data and data.Highlight then
                data.Highlight.Adornee = obj
                data.Highlight.OutlineColor = color
                data.Highlight.Enabled = true
            end
        end
        for obj in pairs(map) do
            if not present[obj] then removeTaggedVisual(map, obj) end
        end
    end

    local function updateRadar()
        radar.Visible = S.RadarEnabled
        if not S.RadarEnabled then
            for _, dot in pairs(radarDots) do dot.Visible = false end
            return
        end
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player then
                local otherRoot = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
                if otherRoot then
                    local dot = radarDots[other]
                    if not dot then dot = makeRadarDot(); radarDots[other] = dot end
                    local rel = root.CFrame:PointToObjectSpace(otherRoot.Position)
                    local range = S.RadarRange
                    dot.Position = UDim2.new(0.5, math.clamp(rel.X / range, -1, 1) * 62 - 3, 0.56, math.clamp(-rel.Z / range, -1, 1) * 62 - 3)
                    dot.Visible = Vector2.new(rel.X, rel.Z).Magnitude <= range
                elseif radarDots[other] then
                    radarDots[other].Visible = false
                end
            end
        end
    end

    local function refreshPlayerList()
        local lines = {}
        local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        for _, other in ipairs(Players:GetPlayers()) do
            local char = other.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local distance = myRoot and root and math.floor((myRoot.Position - root.Position).Magnitude) or "?"
            local team = other.Team and other.Team.Name or "No team"
            table.insert(lines, string.format("%s  |  %s  |  HP %s  |  %sm", other.DisplayName, team, hum and math.floor(hum.Health) or "?", tostring(distance)))
        end
        playerListText.Text = #lines > 0 and table.concat(lines, "\n") or "No players found."
    end

    local function refreshVehicleList()
        local lines = {}
        for _, item in ipairs(CollectionService:GetTagged("ArwenVehicle")) do
            table.insert(lines, item.Name .. "  |  " .. item.ClassName)
        end
        vehicleListText.Text = #lines > 0 and table.concat(lines, "\n") or "No objects tagged ArwenVehicle were found."
    end

    -- Buttons which were created before the refresh functions existed.
    connect(refreshPlayersButton.Activated, refreshPlayerList)
    refreshPlayerList()

    -- Input: rebinding, menu visibility and hold-to-aim.
    local function matchesAimKey(input)
        if S.AimKey.EnumType == Enum.UserInputType then
            return input.UserInputType == S.AimKey
        end
        return input.KeyCode == S.AimKey
    end

    connect(UIS.InputBegan, function(input)
        if waitingBind then
            if input.KeyCode == Enum.KeyCode.Escape then
                waitingBind.Button.Text = waitingBind.Previous.Name
                waitingBind = nil
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseMovement then return end
            local newValue
            if input.UserInputType == Enum.UserInputType.Keyboard then
                newValue = input.KeyCode
            elseif not waitingBind.KeyboardOnly and input.UserInputType.Name:find("MouseButton") then
                newValue = input.UserInputType
            end
            if newValue then
                waitingBind.Callback(newValue)
                waitingBind.Button.Text = newValue.Name
                waitingBind = nil
            end
            return
        end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == S.MenuKey then
            window.Visible = not window.Visible
        end
        if S.AimEnabled and matchesAimKey(input) then S.AimHeld = true end
    end)

    connect(UIS.InputEnded, function(input)
        if matchesAimKey(input) then S.AimHeld = false end
    end)

    connect(hideButton.Activated, function() window.Visible = false end)

    -- Drag window from the top bar.
    topbar.Active = true
    connect(topbar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            dragOrigin = window.Position
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            window.Position = UDim2.new(dragOrigin.X.Scale, dragOrigin.X.Offset + delta.X, dragOrigin.Y.Scale, dragOrigin.Y.Offset + delta.Y)
        end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)

    -- Triggerbot is a bridge event. Your own weapon LocalScript should listen and request a server-validated shot.
    local function updateTriggerbot(targetPart)
        if not S.Triggerbot or not S.AimEnabled or not targetPart then return end
        if os.clock() - lastTriggerTime < S.TriggerDelay then return end
        lastTriggerTime = os.clock()
        triggerRequested:Fire(targetPart)
    end

    connect(shotLogged.Event, function(data)
        local line
        if typeof(data) == "table" then
            line = string.format("%s | %s", tostring(data.Weapon or "Weapon"), tostring(data.Result or data.Target or "Shot"))
        else
            line = tostring(data)
        end
        table.insert(shotLogLines, 1, os.date("%H:%M:%S") .. "  " .. line)
        while #shotLogLines > 12 do table.remove(shotLogLines) end
        shotLogText.Text = table.concat(shotLogLines, "\n")
    end)

    local function updateMovement()
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum ~= currentHumanoid then
            currentHumanoid = hum
            speedApplied, jumpApplied = false, false
            if hum then
                originalWalkSpeed = hum.WalkSpeed
                originalJumpPower = hum.JumpPower
                originalJumpHeight = hum.JumpHeight
            end
        end
        if not hum then return end
        if S.SpeedEnabled then
            hum.WalkSpeed = S.WalkSpeed
            speedApplied = true
        elseif speedApplied then
            hum.WalkSpeed = originalWalkSpeed
            speedApplied = false
        end
        if S.JumpEnabled then
            if hum.UseJumpPower then hum.JumpPower = S.JumpPower else hum.JumpHeight = math.max(1, S.JumpPower / 7) end
            jumpApplied = true
        elseif jumpApplied then
            hum.JumpPower = originalJumpPower
            hum.JumpHeight = originalJumpHeight
            jumpApplied = false
        end
    end

    local function updateCamera()
        local camera = workspace.CurrentCamera
        if not camera then return nil end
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
        local targetPart
        if (S.AimEnabled and S.AimHeld) or S.Triggerbot then
            targetPart = getClosestTarget(camera)
            if targetPart and S.AimEnabled and S.AimHeld and S.AimMode == "Camera Aim" then
                local desired = CFrame.lookAt(camera.CFrame.Position, targetPart.Position)
                local alpha = math.clamp(1 / math.max(S.Smoothness, 1), 0.05, 1)
                camera.CFrame = camera.CFrame:Lerp(desired, alpha)
            end
        end
        updateTriggerbot(targetPart)
        return targetPart
    end

    cleanup = function()
        if not running then return end
        running = false
        pcall(function() RunService:UnbindFromRenderStep("ArwenMenuV6_Update") end)
        for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
        for other in pairs(playerObjects) do removePlayerVisual(other) end
        for obj in pairs(lootObjects) do removeTaggedVisual(lootObjects, obj) end
        for obj in pairs(vehicleObjects) do removeTaggedVisual(vehicleObjects, obj) end
        for _, dot in pairs(radarDots) do if dot then dot:Destroy() end end
        if currentHumanoid and currentHumanoid.Parent then
            if speedApplied then currentHumanoid.WalkSpeed = originalWalkSpeed end
            if jumpApplied then
                currentHumanoid.JumpPower = originalJumpPower
                currentHumanoid.JumpHeight = originalJumpHeight
            end
        end
        if currentCamera and currentCamera.Parent and cameraFOVApplied then
            currentCamera.FieldOfView = originalCameraFOV
        end
        if api and api.Parent then api:Destroy() end
        gui:Destroy()
    end

    connect(Players.PlayerRemoving, function(other)
        removePlayerVisual(other)
        if radarDots[other] then
            radarDots[other]:Destroy()
            radarDots[other] = nil
        end
    end)

    -- Cleanup connection must be added after cleanup exists.
    connect(gui.Destroying, function()
        if running then
            running = false
            pcall(function() RunService:UnbindFromRenderStep("ArwenMenuV6_Update") end)
            for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
        end
    end)

    -- Main render/update loop.
    RunService:BindToRenderStep("ArwenMenuV6_Update", Enum.RenderPriority.Camera.Value + 1, function()
        if not running then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        fovCircle.Visible = S.FOVEnabled
        fovCircle.Size = UDim2.fromOffset(S.FOVSize * 2, S.FOVSize * 2)
        fovCircle.Position = UDim2.fromOffset(viewport.X / 2, viewport.Y / 2)
        fovStroke.Color = accent
        crosshair.Visible = S.CrosshairEnabled
        crosshair.Position = UDim2.fromOffset(viewport.X / 2, viewport.Y / 2)
        radarCenter.BackgroundColor3 = accent
        updateMovement()
        local targetPart = updateCamera()
        targetLine.Visible = S.TargetLine and targetPart ~= nil
        if targetPart then
            local p, ok = camera:WorldToViewportPoint(targetPart.Position)
            if ok then
                local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
                local delta = Vector2.new(p.X, p.Y) - center
                local length = delta.Magnitude
                targetLine.Position = UDim2.fromOffset(center.X, center.Y)
                targetLine.Size = UDim2.fromOffset(length, 1)
                targetLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))
            else
                targetLine.Visible = false
            end
        end
        if os.clock() - lastVisualUpdate > 0.15 then
            lastVisualUpdate = os.clock()
            updatePlayerVisuals()
            updateTaggedVisuals("ArwenLoot", S.LootESP, lootObjects, Color3.fromRGB(255, 205, 86), "ArwenLootHighlight")
            updateTaggedVisuals("ArwenVehicle", S.VehicleESP, vehicleObjects, Color3.fromRGB(85, 190, 255), "ArwenVehicleHighlight")
            updateRadar()
            refreshPlayerList()
            if diagnosticText and diagnosticText.Parent then
                diagnosticText.Text = string.format(
                    "ARWEN V6.0: RUNNING\nPlayers in server: %d\nAim enabled: %s\nAim key held: %s\nVisible check: %s | Wall check: %s\nClient API: READY",
                    #Players:GetPlayers(), tostring(S.AimEnabled), tostring(S.AimHeld), tostring(S.VisibleCheck), tostring(S.WallCheck)
                )
            end
        end
    end)

    print("ARWEN MENU V6.0 loaded. Client API is available under PlayerGui.ArwenClientAPI.")
end
