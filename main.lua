--[[
    King Legacy Advanced Auto Fish Script (Internal Version)
    Description: Optimized for Update 9+ Fishing System.
    Logic: Based on external macro analysis, converted to internal Luau for precision.
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Configuration
local Settings = {
    Enabled = true,
    AutoSell = true, -- Automatically sell fish if needed
    CastDelay = 1.5,
    CatchPrecision = 0.1, -- Timing for catching
    AutoEquip = false -- As requested: Off by default
}

-- References (Based on common King Legacy structures)
local RemoteEvents = {
    FishEvent = ReplicatedStorage:WaitForChild("Events"):FindFirstChild("FishEvent") or ReplicatedStorage:FindFirstChild("FishEvent"),
    CastEvent = ReplicatedStorage:WaitForChild("Events"):FindFirstChild("CastEvent") or ReplicatedStorage:FindFirstChild("CastEvent")
}

-- Function to handle the fishing mini-game
local function handleMiniGame()
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
    local FishingUI = PlayerGui:FindFirstChild("FishingUI") -- This name may vary per update
    
    if FishingUI and FishingUI.Enabled then
        -- The external macro analyzed 'fish_x' and 'cursor_x'.
        -- In Luau, we can directly read the position of UI elements.
        local FishIcon = FishingUI:FindFirstChild("Fish", true)
        local Cursor = FishingUI:FindFirstChild("Cursor", true)
        
        if FishIcon and Cursor then
            -- Logic: If cursor overlaps fish, trigger catch
            -- This is much more accurate than image searching!
            local dist = math.abs(Cursor.AbsolutePosition.X - FishIcon.AbsolutePosition.X)
            if dist < 20 then -- Threshold for "Perfect" catch
                -- Trigger the catch event
                if RemoteEvents.FishEvent then
                    RemoteEvents.FishEvent:FireServer("Catch")
                end
            end
        end
    end
end

-- Function to Cast the Rod
local function castRod()
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("Fishing Rod") then
        if RemoteEvents.CastEvent then
            RemoteEvents.CastEvent:FireServer("Cast")
        else
            -- Fallback: Simulate click if remote is unknown
            local VirtualInputManager = game:GetService("VirtualInputManager")
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            task.wait(0.1)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        end
    end
end

-- Main Loop
task.spawn(function()
    print("Advanced King Legacy Auto Fish Started")
    while true do
        task.wait(Settings.CastDelay)
        if not Settings.Enabled then continue end
        
        -- Check if we are currently in a mini-game
        local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
        local isFishing = PlayerGui:FindFirstChild("FishingUI") and PlayerGui.FishingUI.Enabled
        
        if not isFishing then
            castRod()
        else
            -- While fishing, monitor the UI
            repeat
                handleMiniGame()
                task.wait(Settings.CatchPrecision)
                isFishing = PlayerGui:FindFirstChild("FishingUI") and PlayerGui.FishingUI.Enabled
            until not isFishing or not Settings.Enabled
        end
    end
end)

-- Anti-AFK to prevent disconnection
local VirtualUser = game:GetService("VirtualUser")
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

print("Script Loaded: Advanced Auto Fish for King Legacy")
