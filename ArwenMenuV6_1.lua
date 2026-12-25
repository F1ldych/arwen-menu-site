return function()
    --==============================================================
    -- ARWEN MENU V6.1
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
