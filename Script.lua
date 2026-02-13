local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = Workspace.CurrentCamera

local espEnabled = false
local espTeamCheck = false
local espColor = Color3.fromRGB(255, 200, 50)
local espFillTransparency = 0.5
local espOutlineTransparency = 0.3
local espObjects = {}

local TeamColors = {}
local function getTeamColor(team)
    if not team then return espColor end
    
    if not TeamColors[team] then
        local hash = 0
        for i = 1, #team.Name do
            hash = (hash * 31 + string.byte(team.Name, i)) % 360
        end
        
        local hue = hash
        local saturation = 0.9
        local value = 0.9
        
        TeamColors[team] = Color3.fromHSV(hue/360, saturation, value)
    end
    
    return TeamColors[team]
end

local function updateESPForPlayer(targetPlayer, highlight)
    if not highlight or not highlight:IsDescendantOf(game) then
        return
    end
    
    highlight.Enabled = espEnabled
    
    if not espEnabled then
        return
    end
    
    if espTeamCheck then
        local playerTeam = targetPlayer.Team
        if playerTeam then
            local teamColor = getTeamColor(playerTeam)
            highlight.FillColor = teamColor
            highlight.OutlineColor = teamColor
        else
            highlight.FillColor = espColor
            highlight.OutlineColor = espColor
        end
    else
        highlight.FillColor = espColor
        highlight.OutlineColor = espColor
    end
    
    highlight.FillTransparency = espFillTransparency
    highlight.OutlineTransparency = espOutlineTransparency
end

local function updateAllESP()
    for playerName, hl in pairs(espObjects) do
        local targetPlayer = Players:FindFirstChild(playerName)
        if targetPlayer and hl and hl:IsDescendantOf(game) then
            updateESPForPlayer(targetPlayer, hl)
        else
            if hl and hl:IsDescendantOf(game) then
                hl:Destroy()
            end
            espObjects[playerName] = nil
        end
    end
end

local function addESP(targetPlayer)
    if targetPlayer == player then return end

    local function onChar(char)
        if not char or espObjects[targetPlayer.Name] then return end

        local hl = Instance.new("Highlight")
        hl.Name = "ESP_" .. targetPlayer.Name
        hl.FillTransparency = espFillTransparency
        hl.OutlineTransparency = espOutlineTransparency
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = espEnabled
        hl.Parent = char
        
        espObjects[targetPlayer.Name] = hl
        
        updateESPForPlayer(targetPlayer, hl)
        
        local function onTeamChange()
            updateESPForPlayer(targetPlayer, hl)
        end
        
        targetPlayer:GetPropertyChangedSignal("Team"):Connect(onTeamChange)
    end

    if targetPlayer.Character then 
        task.spawn(onChar, targetPlayer.Character) 
    end
    targetPlayer.CharacterAdded:Connect(onChar)
    
    targetPlayer.CharacterRemoving:Connect(function()
        if espObjects[targetPlayer.Name] then
            espObjects[targetPlayer.Name]:Destroy()
            espObjects[targetPlayer.Name] = nil
        end
    end)
end

Players.PlayerRemoving:Connect(function(targetPlayer)
    if espObjects[targetPlayer.Name] then
        espObjects[targetPlayer.Name]:Destroy()
        espObjects[targetPlayer.Name] = nil
    end
end)

for _, p in pairs(Players:GetPlayers()) do 
    if p ~= player then
        addESP(p) 
    end
end
Players.PlayerAdded:Connect(addESP)

local function CreateGUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AimTestGUI"
    ScreenGui.ResetOnSpawn = false
    
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "Main"
    MainFrame.Size = UDim2.new(0, 300, 0, 620)
    MainFrame.Position = UDim2.new(0, 10, 0, 10)
    MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    MainFrame.BorderSizePixel = 0
    
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 8)
    UICorner.Parent = MainFrame
    
    local UIStroke = Instance.new("UIStroke")
    UIStroke.Color = Color3.fromRGB(255, 200, 50)
    UIStroke.Thickness = 2
    UIStroke.Parent = MainFrame
    
    local Title = Instance.new("TextLabel")
    Title.Name = "TitleBar"
    Title.Size = UDim2.new(1, 0, 0, 60)
    Title.Text = "AIMBOT + ESP v3.0\nby jjjonathan50"
    Title.TextColor3 = Color3.fromRGB(255, 200, 50)
    Title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 16
    Title.BorderSizePixel = 0
    
    local TitleCorner = Instance.new("UICorner")
    TitleCorner.CornerRadius = UDim.new(0, 8)
    TitleCorner.Parent = Title
    
    local HideButton = Instance.new("TextButton")
    HideButton.Name = "HideButton"
    HideButton.Size = UDim2.new(0, 30, 0, 20)
    HideButton.Position = UDim2.new(1, -35, 0.5, -10)
    HideButton.Text = "×"
    HideButton.TextColor3 = Color3.fromRGB(255, 80, 80)
    HideButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    HideButton.Font = Enum.Font.GothamBold
    HideButton.TextSize = 16
    HideButton.AutoButtonColor = false
    
    local HideButtonCorner = Instance.new("UICorner")
    HideButtonCorner.CornerRadius = UDim.new(0, 4)
    HideButtonCorner.Parent = HideButton
    
    local ContentFrame = Instance.new("Frame")
    ContentFrame.Name = "ContentFrame"
    ContentFrame.Size = UDim2.new(1, 0, 1, -60)
    ContentFrame.Position = UDim2.new(0, 0, 0, 60)
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.ClipsDescendants = true
    
    local MainTab = Instance.new("Frame")
    MainTab.Name = "MainTab"
    MainTab.Size = UDim2.new(1, 0, 1, 0)
    MainTab.BackgroundTransparency = 1
    MainTab.Visible = true
    
    local CreditsLabel = Instance.new("TextLabel")
    CreditsLabel.Size = UDim2.new(1, -20, 0, 20)
    CreditsLabel.Position = UDim2.new(0, 10, 0, 480)
    CreditsLabel.Text = "Created by: jjjonathan50"
    CreditsLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
    CreditsLabel.BackgroundTransparency = 1
    CreditsLabel.Font = Enum.Font.Gotham
    CreditsLabel.TextSize = 10
    CreditsLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local StatusLabel = Instance.new("TextLabel")
    StatusLabel.Size = UDim2.new(1, -20, 0, 40)
    StatusLabel.Position = UDim2.new(0, 10, 0, 10)
    StatusLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    StatusLabel.Text = "● DISABLED"
    StatusLabel.Font = Enum.Font.Gotham
    StatusLabel.TextSize = 14
    StatusLabel.BorderSizePixel = 0
    
    local StatusCorner = Instance.new("UICorner")
    StatusCorner.CornerRadius = UDim.new(0, 6)
    StatusCorner.Parent = StatusLabel
    
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Size = UDim2.new(1, -20, 0, 35)
    ToggleButton.Position = UDim2.new(0, 10, 0, 60)
    ToggleButton.Text = "TOGGLE AIMBOT [Q]"
    ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    ToggleButton.Font = Enum.Font.Gotham
    ToggleButton.TextSize = 14
    ToggleButton.AutoButtonColor = false
    
    local ButtonCorner = Instance.new("UICorner")
    ButtonCorner.CornerRadius = UDim.new(0, 6)
    ButtonCorner.Parent = ToggleButton
    
    local ChangeAimKeyButton = Instance.new("TextButton")
    ChangeAimKeyButton.Name = "ChangeAimKeyButton"
    ChangeAimKeyButton.Size = UDim2.new(1, -20, 0, 25)
    ChangeAimKeyButton.Position = UDim2.new(0, 10, 0, 105)
    ChangeAimKeyButton.Text = "CHANGE AIM KEY"
    ChangeAimKeyButton.TextColor3 = Color3.fromRGB(255, 200, 50)
    ChangeAimKeyButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ChangeAimKeyButton.Font = Enum.Font.Gotham
    ChangeAimKeyButton.TextSize = 12
    ChangeAimKeyButton.AutoButtonColor = false
    
    local ChangeAimKeyCorner = Instance.new("UICorner")
    ChangeAimKeyCorner.CornerRadius = UDim.new(0, 6)
    ChangeAimKeyCorner.Parent = ChangeAimKeyButton
    
    local CurrentAimKeyLabel = Instance.new("TextLabel")
    CurrentAimKeyLabel.Name = "CurrentAimKeyLabel"
    CurrentAimKeyLabel.Size = UDim2.new(1, -20, 0, 20)
    CurrentAimKeyLabel.Position = UDim2.new(0, 10, 0, 135)
    CurrentAimKeyLabel.Text = "AIM KEY: Q (PRESS)"
    CurrentAimKeyLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    CurrentAimKeyLabel.BackgroundTransparency = 1
    CurrentAimKeyLabel.Font = Enum.Font.Gotham
    CurrentAimKeyLabel.TextSize = 12
    CurrentAimKeyLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local AimModeButton = Instance.new("TextButton")
    AimModeButton.Name = "AimModeButton"
    AimModeButton.Size = UDim2.new(1, -20, 0, 25)
    AimModeButton.Position = UDim2.new(0, 10, 0, 160)
    AimModeButton.Text = "MODE: TOGGLE (PRESS)"
    AimModeButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    AimModeButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    AimModeButton.Font = Enum.Font.Gotham
    AimModeButton.TextSize = 12
    AimModeButton.AutoButtonColor = false
    
    local AimModeCorner = Instance.new("UICorner")
    AimModeCorner.CornerRadius = UDim.new(0, 6)
    AimModeCorner.Parent = AimModeButton
    
    local Separator1 = Instance.new("Frame")
    Separator1.Size = UDim2.new(1, -20, 0, 1)
    Separator1.Position = UDim2.new(0, 10, 0, 190)
    Separator1.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    Separator1.BorderSizePixel = 0
    
    local AimPartLabel = Instance.new("TextLabel")
    AimPartLabel.Size = UDim2.new(1, -20, 0, 20)
    AimPartLabel.Position = UDim2.new(0, 10, 0, 200)
    AimPartLabel.Text = "AIM PART:"
    AimPartLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    AimPartLabel.BackgroundTransparency = 1
    AimPartLabel.Font = Enum.Font.Gotham
    AimPartLabel.TextSize = 13
    AimPartLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local AimPartButtonsFrame = Instance.new("Frame")
    AimPartButtonsFrame.Size = UDim2.new(1, -20, 0, 30)
    AimPartButtonsFrame.Position = UDim2.new(0, 10, 0, 225)
    AimPartButtonsFrame.BackgroundTransparency = 1
    
    local HeadButton = Instance.new("TextButton")
    HeadButton.Name = "HeadButton"
    HeadButton.Size = UDim2.new(0.32, 0, 1, 0)
    HeadButton.Text = "HEAD"
    HeadButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    HeadButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    HeadButton.Font = Enum.Font.Gotham
    HeadButton.TextSize = 13
    HeadButton.AutoButtonColor = false
    
    local BodyButton = Instance.new("TextButton")
    BodyButton.Name = "BodyButton"
    BodyButton.Size = UDim2.new(0.32, 0, 1, 0)
    BodyButton.Position = UDim2.new(0.34, 0, 0, 0)
    BodyButton.Text = "BODY"
    BodyButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    BodyButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    BodyButton.Font = Enum.Font.Gotham
    BodyButton.TextSize = 13
    BodyButton.AutoButtonColor = false
    
    local RandomButton = Instance.new("TextButton")
    RandomButton.Name = "RandomButton"
    RandomButton.Size = UDim2.new(0.32, 0, 1, 0)
    RandomButton.Position = UDim2.new(0.68, 0, 0, 0)
    RandomButton.Text = "RANDOM"
    RandomButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    RandomButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    RandomButton.Font = Enum.Font.Gotham
    RandomButton.TextSize = 13
    RandomButton.AutoButtonColor = false
    
    local PartButtonCorner = Instance.new("UICorner")
    PartButtonCorner.CornerRadius = UDim.new(0, 6)
    PartButtonCorner.Parent = HeadButton
    PartButtonCorner:Clone().Parent = BodyButton
    PartButtonCorner:Clone().Parent = RandomButton
    
    local Separator2 = Instance.new("Frame")
    Separator2.Size = UDim2.new(1, -20, 0, 1)
    Separator2.Position = UDim2.new(0, 10, 0, 265)
    Separator2.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    Separator2.BorderSizePixel = 0
    
    local TeamCheckButton = Instance.new("TextButton")
    TeamCheckButton.Name = "TeamCheckButton"
    TeamCheckButton.Size = UDim2.new(1, -20, 0, 25)
    TeamCheckButton.Position = UDim2.new(0, 10, 0, 275)
    TeamCheckButton.Text = "TEAM CHECK: ● DISABLED"
    TeamCheckButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TeamCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    TeamCheckButton.Font = Enum.Font.Gotham
    TeamCheckButton.TextSize = 12
    TeamCheckButton.AutoButtonColor = false
    
    local TeamCheckCorner = Instance.new("UICorner")
    TeamCheckCorner.CornerRadius = UDim.new(0, 6)
    TeamCheckCorner.Parent = TeamCheckButton
    
    local WallCheckButton = Instance.new("TextButton")
    WallCheckButton.Name = "WallCheckButton"
    WallCheckButton.Size = UDim2.new(1, -20, 0, 25)
    WallCheckButton.Position = UDim2.new(0, 10, 0, 305)
    WallCheckButton.Text = "WALL CHECK: ● DISABLED"
    WallCheckButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    WallCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    WallCheckButton.Font = Enum.Font.Gotham
    WallCheckButton.TextSize = 12
    WallCheckButton.AutoButtonColor = false
    
    local WallCheckCorner = Instance.new("UICorner")
    WallCheckCorner.CornerRadius = UDim.new(0, 6)
    WallCheckCorner.Parent = WallCheckButton
    
    local SmoothnessButton = Instance.new("TextButton")
    SmoothnessButton.Name = "SmoothnessButton"
    SmoothnessButton.Size = UDim2.new(1, -20, 0, 25)
    SmoothnessButton.Position = UDim2.new(0, 10, 0, 335)
    SmoothnessButton.Text = "SMOOTHNESS: ● DISABLED"
    SmoothnessButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    SmoothnessButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    SmoothnessButton.Font = Enum.Font.Gotham
    SmoothnessButton.TextSize = 12
    SmoothnessButton.AutoButtonColor = false
    
    local SmoothnessCorner = Instance.new("UICorner")
    SmoothnessCorner.CornerRadius = UDim.new(0, 6)
    SmoothnessCorner.Parent = SmoothnessButton
    
    local SmoothnessSliderFrame = Instance.new("Frame")
    SmoothnessSliderFrame.Name = "SmoothnessSliderFrame"
    SmoothnessSliderFrame.Size = UDim2.new(1, -20, 0, 50)
    SmoothnessSliderFrame.Position = UDim2.new(0, 10, 0, 370)
    SmoothnessSliderFrame.BackgroundTransparency = 1
    SmoothnessSliderFrame.Visible = false
    
    local SmoothnessLabel = Instance.new("TextLabel")
    SmoothnessLabel.Size = UDim2.new(0.6, 0, 0.4, 0)
    SmoothnessLabel.Text = "Smoothness Value:"
    SmoothnessLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    SmoothnessLabel.BackgroundTransparency = 1
    SmoothnessLabel.Font = Enum.Font.Gotham
    SmoothnessLabel.TextSize = 12
    SmoothnessLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local SmoothnessValueLabel = Instance.new("TextLabel")
    SmoothnessValueLabel.Name = "SmoothnessValueLabel"
    SmoothnessValueLabel.Size = UDim2.new(0.35, 0, 0.4, 0)
    SmoothnessValueLabel.Position = UDim2.new(0.65, 0, 0, 0)
    SmoothnessValueLabel.Text = "0.30"
    SmoothnessValueLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    SmoothnessValueLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    SmoothnessValueLabel.Font = Enum.Font.GothamBold
    SmoothnessValueLabel.TextSize = 12
    
    local SmoothnessValueCorner = Instance.new("UICorner")
    SmoothnessValueCorner.CornerRadius = UDim.new(0, 4)
    SmoothnessValueCorner.Parent = SmoothnessValueLabel
    
    local SmoothnessSlider = Instance.new("Frame")
    SmoothnessSlider.Name = "SmoothnessSlider"
    SmoothnessSlider.Size = UDim2.new(1, 0, 0, 10)
    SmoothnessSlider.Position = UDim2.new(0, 0, 0.6, 0)
    SmoothnessSlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    SmoothnessSlider.BorderSizePixel = 0
    
    local SmoothnessSliderCorner = Instance.new("UICorner")
    SmoothnessSliderCorner.CornerRadius = UDim.new(0, 5)
    SmoothnessSliderCorner.Parent = SmoothnessSlider
    
    local SmoothnessFill = Instance.new("Frame")
    SmoothnessFill.Name = "SmoothnessFill"
    SmoothnessFill.Size = UDim2.new(0.3, 0, 1, 0)
    SmoothnessFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    SmoothnessFill.BorderSizePixel = 0
    
    local SmoothnessFillCorner = Instance.new("UICorner")
    SmoothnessFillCorner.CornerRadius = UDim.new(0, 5)
    SmoothnessFillCorner.Parent = SmoothnessFill
    
    SmoothnessFill.Parent = SmoothnessSlider
    
    local SmoothnessButtonsFrame = Instance.new("Frame")
    SmoothnessButtonsFrame.Name = "SmoothnessButtonsFrame"
    SmoothnessButtonsFrame.Size = UDim2.new(1, -20, 0, 30)
    SmoothnessButtonsFrame.Position = UDim2.new(0, 10, 0, 430)
    SmoothnessButtonsFrame.BackgroundTransparency = 1
    SmoothnessButtonsFrame.Visible = false
    
    local SlowButton = Instance.new("TextButton")
    SlowButton.Name = "SlowButton"
    SlowButton.Size = UDim2.new(0.32, 0, 1, 0)
    SlowButton.Text = "SLOW"
    SlowButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    SlowButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    SlowButton.Font = Enum.Font.Gotham
    SlowButton.TextSize = 12
    SlowButton.AutoButtonColor = false
    
    local MediumButton = Instance.new("TextButton")
    MediumButton.Name = "MediumButton"
    MediumButton.Size = UDim2.new(0.32, 0, 1, 0)
    MediumButton.Position = UDim2.new(0.34, 0, 0, 0)
    MediumButton.Text = "MEDIUM"
    MediumButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    MediumButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    MediumButton.Font = Enum.Font.Gotham
    MediumButton.TextSize = 12
    MediumButton.AutoButtonColor = false
    
    local FastButton = Instance.new("TextButton")
    FastButton.Name = "FastButton"
    FastButton.Size = UDim2.new(0.32, 0, 1, 0)
    FastButton.Position = UDim2.new(0.68, 0, 0, 0)
    FastButton.Text = "FAST"
    FastButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    FastButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    FastButton.Font = Enum.Font.Gotham
    FastButton.TextSize = 12
    FastButton.AutoButtonColor = false
    
    local SmoothnessButtonCorner = Instance.new("UICorner")
    SmoothnessButtonCorner.CornerRadius = UDim.new(0, 6)
    SmoothnessButtonCorner.Parent = SlowButton
    SmoothnessButtonCorner:Clone().Parent = MediumButton
    SmoothnessButtonCorner:Clone().Parent = FastButton
    
    local Separator3 = Instance.new("Frame")
    Separator3.Size = UDim2.new(1, -20, 0, 1)
    Separator3.Position = UDim2.new(0, 10, 0, 470)
    Separator3.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    Separator3.BorderSizePixel = 0
    
    local FOVTab = Instance.new("Frame")
    FOVTab.Name = "FOVTab"
    FOVTab.Size = UDim2.new(1, 0, 1, 0)
    FOVTab.BackgroundTransparency = 1
    FOVTab.Visible = false
    
    local CreditsLabel2 = Instance.new("TextLabel")
    CreditsLabel2.Size = UDim2.new(1, -20, 0, 20)
    CreditsLabel2.Position = UDim2.new(0, 10, 0, 400)
    CreditsLabel2.Text = "Script by: jjjonathan50"
    CreditsLabel2.TextColor3 = Color3.fromRGB(150, 150, 150)
    CreditsLabel2.BackgroundTransparency = 1
    CreditsLabel2.Font = Enum.Font.Gotham
    CreditsLabel2.TextSize = 10
    CreditsLabel2.TextXAlignment = Enum.TextXAlignment.Left
    
    local ToggleFOVButton = Instance.new("TextButton")
    ToggleFOVButton.Name = "ToggleFOVButton"
    ToggleFOVButton.Size = UDim2.new(1, -20, 0, 35)
    ToggleFOVButton.Position = UDim2.new(0, 10, 0, 10)
    ToggleFOVButton.Text = "FOV: ● DISABLED"
    ToggleFOVButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    ToggleFOVButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ToggleFOVButton.Font = Enum.Font.Gotham
    ToggleFOVButton.TextSize = 14
    ToggleFOVButton.AutoButtonColor = false
    
    local ToggleFOVCorner = Instance.new("UICorner")
    ToggleFOVCorner.CornerRadius = UDim.new(0, 6)
    ToggleFOVCorner.Parent = ToggleFOVButton
    
    local SizeButtonsFrame = Instance.new("Frame")
    SizeButtonsFrame.Size = UDim2.new(1, -20, 0, 35)
    SizeButtonsFrame.Position = UDim2.new(0, 10, 0, 55)
    SizeButtonsFrame.BackgroundTransparency = 1
    
    local IncreaseFOVButton = Instance.new("TextButton")
    IncreaseFOVButton.Size = UDim2.new(0.48, 0, 1, 0)
    IncreaseFOVButton.Text = "FOV +"
    IncreaseFOVButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    IncreaseFOVButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    IncreaseFOVButton.Font = Enum.Font.Gotham
    IncreaseFOVButton.TextSize = 14
    IncreaseFOVButton.AutoButtonColor = false
    
    local DecreaseFOVButton = Instance.new("TextButton")
    DecreaseFOVButton.Size = UDim2.new(0.48, 0, 1, 0)
    DecreaseFOVButton.Position = UDim2.new(0.52, 0, 0, 0)
    DecreaseFOVButton.Text = "FOV -"
    DecreaseFOVButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    DecreaseFOVButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    DecreaseFOVButton.Font = Enum.Font.Gotham
    DecreaseFOVButton.TextSize = 14
    DecreaseFOVButton.AutoButtonColor = false
    
    local ButtonCornerSmall = Instance.new("UICorner")
    ButtonCornerSmall.CornerRadius = UDim.new(0, 6)
    ButtonCornerSmall.Parent = IncreaseFOVButton
    ButtonCornerSmall:Clone().Parent = DecreaseFOVButton
    
    local FOVSizeLabel = Instance.new("TextLabel")
    FOVSizeLabel.Size = UDim2.new(1, -20, 0, 30)
    FOVSizeLabel.Position = UDim2.new(0, 10, 0, 100)
    FOVSizeLabel.Text = "FOV Size: 100"
    FOVSizeLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    FOVSizeLabel.BackgroundTransparency = 1
    FOVSizeLabel.Font = Enum.Font.Gotham
    FOVSizeLabel.TextSize = 14
    FOVSizeLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local SeparatorFOV = Instance.new("Frame")
    SeparatorFOV.Size = UDim2.new(1, -20, 0, 1)
    SeparatorFOV.Position = UDim2.new(0, 10, 0, 140)
    SeparatorFOV.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    SeparatorFOV.BorderSizePixel = 0
    
    local RGBLabel = Instance.new("TextLabel")
    RGBLabel.Size = UDim2.new(1, -20, 0, 30)
    RGBLabel.Position = UDim2.new(0, 10, 0, 150)
    RGBLabel.Text = "FOV COLOR (RGB):"
    RGBLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    RGBLabel.BackgroundTransparency = 1
    RGBLabel.Font = Enum.Font.GothamBold
    RGBLabel.TextSize = 14
    RGBLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local function CreateRGBLine(colorName, defaultValue, yPos)
        local lineFrame = Instance.new("Frame")
        lineFrame.Size = UDim2.new(1, -20, 0, 30)
        lineFrame.Position = UDim2.new(0, 10, 0, yPos)
        lineFrame.BackgroundTransparency = 1
        
        local colorLetter = Instance.new("TextLabel")
        colorLetter.Size = UDim2.new(0, 20, 1, 0)
        colorLetter.Text = colorName .. ":"
        colorLetter.TextColor3 = Color3.fromRGB(255, 255, 255)
        colorLetter.BackgroundTransparency = 1
        colorLetter.Font = Enum.Font.GothamBold
        colorLetter.TextSize = 14
        colorLetter.TextXAlignment = Enum.TextXAlignment.Left
        
        local valueBox = Instance.new("TextBox")
        valueBox.Name = colorName .. "Value"
        valueBox.Size = UDim2.new(0, 45, 1, 0)
        valueBox.Position = UDim2.new(1, -45, 0, 0)
        valueBox.Text = tostring(defaultValue)
        valueBox.TextColor3 = Color3.fromRGB(255, 200, 50)
        valueBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        valueBox.Font = Enum.Font.Gotham
        valueBox.TextSize = 13
        valueBox.ClearTextOnFocus = false
        
        local valueBoxCorner = Instance.new("UICorner")
        valueBoxCorner.CornerRadius = UDim.new(0, 4)
        valueBoxCorner.Parent = valueBox
        
        local slider = Instance.new("Frame")
        slider.Name = colorName .. "Slider"
        slider.Size = UDim2.new(1, -80, 0, 8)
        slider.Position = UDim2.new(0, 30, 0.5, -4)
        slider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        slider.BorderSizePixel = 0
        
        local sliderCorner = Instance.new("UICorner")
        sliderCorner.CornerRadius = UDim.new(0, 4)
        sliderCorner.Parent = slider
        
        local fill = Instance.new("Frame")
        fill.Name = "SliderFill"
        fill.Size = UDim2.new(defaultValue/255, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(
            colorName == "R" and 255 or 0,
            colorName == "G" and 255 or 0,
            colorName == "B" and 255 or 0
        )
        fill.BorderSizePixel = 0
        
        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(0, 4)
        fillCorner.Parent = fill
        
        fill.Parent = slider
        
        colorLetter.Parent = lineFrame
        slider.Parent = lineFrame
        valueBox.Parent = lineFrame
        
        return lineFrame, slider, fill, valueBox
    end
    
    local RLine, RSlider, RFill, RValue = CreateRGBLine("R", 255, 190)
    local GLine, GSlider, GFill, GValue = CreateRGBLine("G", 200, 230)
    local BLine, BSlider, BFill, BValue = CreateRGBLine("B", 50, 270)
    
    local OthersTab = Instance.new("Frame")
    OthersTab.Name = "OthersTab"
    OthersTab.Size = UDim2.new(1, 0, 1, 0)
    OthersTab.BackgroundTransparency = 1
    OthersTab.Visible = false
    
    local CreditsLabel3 = Instance.new("TextLabel")
    CreditsLabel3.Size = UDim2.new(1, -20, 0, 20)
    CreditsLabel3.Position = UDim2.new(0, 10, 0, 480)
    CreditsLabel3.Text = "Creator: jjjonathan50"
    CreditsLabel3.TextColor3 = Color3.fromRGB(150, 150, 150)
    CreditsLabel3.BackgroundTransparency = 1
    CreditsLabel3.Font = Enum.Font.Gotham
    CreditsLabel3.TextSize = 10
    CreditsLabel3.TextXAlignment = Enum.TextXAlignment.Left
    
    local ToggleHumanizerButton = Instance.new("TextButton")
    ToggleHumanizerButton.Name = "ToggleHumanizerButton"
    ToggleHumanizerButton.Size = UDim2.new(1, -20, 0, 35)
    ToggleHumanizerButton.Position = UDim2.new(0, 10, 0, 10)
    ToggleHumanizerButton.Text = "HUMANIZER: ● DISABLED"
    ToggleHumanizerButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    ToggleHumanizerButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ToggleHumanizerButton.Font = Enum.Font.Gotham
    ToggleHumanizerButton.TextSize = 14
    ToggleHumanizerButton.AutoButtonColor = false
    
    local ToggleHumanizerCorner = Instance.new("UICorner")
    ToggleHumanizerCorner.CornerRadius = UDim.new(0, 6)
    ToggleHumanizerCorner.Parent = ToggleHumanizerButton
    
    local HumanizerContainer = Instance.new("Frame")
    HumanizerContainer.Name = "HumanizerContainer"
    HumanizerContainer.Size = UDim2.new(1, -20, 0, 150)
    HumanizerContainer.Position = UDim2.new(0, 10, 0, 55)
    HumanizerContainer.BackgroundTransparency = 1
    HumanizerContainer.Visible = false
    
    local HumanizerLabel = Instance.new("TextLabel")
    HumanizerLabel.Size = UDim2.new(1, 0, 0, 30)
    HumanizerLabel.Position = UDim2.new(0, 0, 0, 0)
    HumanizerLabel.Text = "HUMANIZER SETTINGS:"
    HumanizerLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    HumanizerLabel.BackgroundTransparency = 1
    HumanizerLabel.Font = Enum.Font.GothamBold
    HumanizerLabel.TextSize = 14
    HumanizerLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local ShakeFrame = Instance.new("Frame")
    ShakeFrame.Name = "ShakeFrame"
    ShakeFrame.Size = UDim2.new(1, 0, 0, 40)
    ShakeFrame.Position = UDim2.new(0, 0, 0, 40)
    ShakeFrame.BackgroundTransparency = 1
    
    local ShakeLabel = Instance.new("TextLabel")
    ShakeLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
    ShakeLabel.Text = "Random Shake:"
    ShakeLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    ShakeLabel.BackgroundTransparency = 1
    ShakeLabel.Font = Enum.Font.Gotham
    ShakeLabel.TextSize = 13
    ShakeLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local ShakeValueLabel = Instance.new("TextLabel")
    ShakeValueLabel.Name = "ShakeValueLabel"
    ShakeValueLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
    ShakeValueLabel.Position = UDim2.new(0.7, 0, 0, 0)
    ShakeValueLabel.Text = "0.5"
    ShakeValueLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    ShakeValueLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    ShakeValueLabel.Font = Enum.Font.GothamBold
    ShakeValueLabel.TextSize = 13
    
    local ShakeValueCorner = Instance.new("UICorner")
    ShakeValueCorner.CornerRadius = UDim.new(0, 6)
    ShakeValueCorner.Parent = ShakeValueLabel
    
    local ShakeSlider = Instance.new("Frame")
    ShakeSlider.Name = "ShakeSlider"
    ShakeSlider.Size = UDim2.new(1, 0, 0, 10)
    ShakeSlider.Position = UDim2.new(0, 0, 0.7, 0)
    ShakeSlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    ShakeSlider.BorderSizePixel = 0
    
    local ShakeSliderCorner = Instance.new("UICorner")
    ShakeSliderCorner.CornerRadius = UDim.new(0, 5)
    ShakeSliderCorner.Parent = ShakeSlider
    
    local ShakeFill = Instance.new("Frame")
    ShakeFill.Name = "ShakeFill"
    ShakeFill.Size = UDim2.new(0.5, 0, 1, 0)
    ShakeFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    ShakeFill.BorderSizePixel = 0
    
    local ShakeFillCorner = Instance.new("UICorner")
    ShakeFillCorner.CornerRadius = UDim.new(0, 5)
    ShakeFillCorner.Parent = ShakeFill
    
    ShakeFill.Parent = ShakeSlider
    
    local JitterFrame = Instance.new("Frame")
    JitterFrame.Name = "JitterFrame"
    JitterFrame.Size = UDim2.new(1, 0, 0, 40)
    JitterFrame.Position = UDim2.new(0, 0, 0, 90)
    JitterFrame.BackgroundTransparency = 1
    
    local JitterLabel = Instance.new("TextLabel")
    JitterLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
    JitterLabel.Text = "Smooth Jitter:"
    JitterLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    JitterLabel.BackgroundTransparency = 1
    JitterLabel.Font = Enum.Font.Gotham
    JitterLabel.TextSize = 13
    JitterLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local JitterValueLabel = Instance.new("TextLabel")
    JitterValueLabel.Name = "JitterValueLabel"
    JitterValueLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
    JitterValueLabel.Position = UDim2.new(0.7, 0, 0, 0)
    JitterValueLabel.Text = "0.3"
    JitterValueLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    JitterValueLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    JitterValueLabel.Font = Enum.Font.GothamBold
    JitterValueLabel.TextSize = 13
    
    local JitterValueCorner = Instance.new("UICorner")
    JitterValueCorner.CornerRadius = UDim.new(0, 6)
    JitterValueCorner.Parent = JitterValueLabel
    
    local JitterSlider = Instance.new("Frame")
    JitterSlider.Name = "JitterSlider"
    JitterSlider.Size = UDim2.new(1, 0, 0, 10)
    JitterSlider.Position = UDim2.new(0, 0, 0.7, 0)
    JitterSlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    JitterSlider.BorderSizePixel = 0
    
    local JitterSliderCorner = Instance.new("UICorner")
    JitterSliderCorner.CornerRadius = UDim.new(0, 5)
    JitterSliderCorner.Parent = JitterSlider
    
    local JitterFill = Instance.new("Frame")
    JitterFill.Name = "JitterFill"
    JitterFill.Size = UDim2.new(0.3, 0, 1, 0)
    JitterFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    JitterFill.BorderSizePixel = 0
    
    local JitterFillCorner = Instance.new("UICorner")
    JitterFillCorner.CornerRadius = UDim.new(0, 5)
    JitterFillCorner.Parent = JitterFill
    
    JitterFill.Parent = JitterSlider
    
    local HumanizerInfoLabel = Instance.new("TextLabel")
    HumanizerInfoLabel.Size = UDim2.new(1, 0, 0, 40)
    HumanizerInfoLabel.Position = UDim2.new(0, 0, 0, 140)
    HumanizerInfoLabel.Text = "Adds random micro-movements to simulate human aiming. Helps avoid anti-cheat detection."
    HumanizerInfoLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    HumanizerInfoLabel.BackgroundTransparency = 1
    HumanizerInfoLabel.Font = Enum.Font.Gotham
    HumanizerInfoLabel.TextSize = 10
    HumanizerInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    HumanizerInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    HumanizerInfoLabel.TextWrapped = true
    
    local SeparatorHumanizer = Instance.new("Frame")
    SeparatorHumanizer.Size = UDim2.new(1, -20, 0, 1)
    SeparatorHumanizer.Position = UDim2.new(0, 10, 0, 215)
    SeparatorHumanizer.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    SeparatorHumanizer.BorderSizePixel = 0
    
    local TogglePriorityButton = Instance.new("TextButton")
    TogglePriorityButton.Name = "TogglePriorityButton"
    TogglePriorityButton.Size = UDim2.new(1, -20, 0, 35)
    TogglePriorityButton.Position = UDim2.new(0, 10, 0, 225)
    TogglePriorityButton.Text = "TARGET PRIORITY: ● DISABLED"
    TogglePriorityButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TogglePriorityButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    TogglePriorityButton.Font = Enum.Font.Gotham
    TogglePriorityButton.TextSize = 14
    TogglePriorityButton.AutoButtonColor = false
    
    local TogglePriorityCorner = Instance.new("UICorner")
    TogglePriorityCorner.CornerRadius = UDim.new(0, 6)
    TogglePriorityCorner.Parent = TogglePriorityButton
    
    local PriorityContainer = Instance.new("Frame")
    PriorityContainer.Name = "PriorityContainer"
    PriorityContainer.Size = UDim2.new(1, -20, 0, 260)
    PriorityContainer.Position = UDim2.new(0, 10, 0, 270)
    PriorityContainer.BackgroundTransparency = 1
    PriorityContainer.Visible = false
    
    local TargetPriorityLabel = Instance.new("TextLabel")
    TargetPriorityLabel.Size = UDim2.new(1, 0, 0, 30)
    TargetPriorityLabel.Position = UDim2.new(0, 0, 0, 0)
    TargetPriorityLabel.Text = "TARGET PRIORITY SYSTEM:"
    TargetPriorityLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    TargetPriorityLabel.BackgroundTransparency = 1
    TargetPriorityLabel.Font = Enum.Font.GothamBold
    TargetPriorityLabel.TextSize = 14
    TargetPriorityLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local DistancePriorityFrame = Instance.new("Frame")
    DistancePriorityFrame.Name = "DistancePriorityFrame"
    DistancePriorityFrame.Size = UDim2.new(1, 0, 0, 40)
    DistancePriorityFrame.Position = UDim2.new(0, 0, 0, 40)
    DistancePriorityFrame.BackgroundTransparency = 1
    
    local DistancePriorityLabel = Instance.new("TextLabel")
    DistancePriorityLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
    DistancePriorityLabel.Text = "Distance Priority:"
    DistancePriorityLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    DistancePriorityLabel.BackgroundTransparency = 1
    DistancePriorityLabel.Font = Enum.Font.Gotham
    DistancePriorityLabel.TextSize = 13
    DistancePriorityLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local DistancePriorityValueLabel = Instance.new("TextLabel")
    DistancePriorityValueLabel.Name = "DistancePriorityValueLabel"
    DistancePriorityValueLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
    DistancePriorityValueLabel.Position = UDim2.new(0.7, 0, 0, 0)
    DistancePriorityValueLabel.Text = "50"
    DistancePriorityValueLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    DistancePriorityValueLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    DistancePriorityValueLabel.Font = Enum.Font.GothamBold
    DistancePriorityValueLabel.TextSize = 13
    
    local DistancePriorityValueCorner = Instance.new("UICorner")
    DistancePriorityValueCorner.CornerRadius = UDim.new(0, 6)
    DistancePriorityValueCorner.Parent = DistancePriorityValueLabel
    
    local DistancePrioritySlider = Instance.new("Frame")
    DistancePrioritySlider.Name = "DistancePrioritySlider"
    DistancePrioritySlider.Size = UDim2.new(1, 0, 0, 10)
    DistancePrioritySlider.Position = UDim2.new(0, 0, 0.7, 0)
    DistancePrioritySlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    DistancePrioritySlider.BorderSizePixel = 0
    
    local DistancePrioritySliderCorner = Instance.new("UICorner")
    DistancePrioritySliderCorner.CornerRadius = UDim.new(0, 5)
    DistancePrioritySliderCorner.Parent = DistancePrioritySlider
    
    local DistancePriorityFill = Instance.new("Frame")
    DistancePriorityFill.Name = "DistancePriorityFill"
    DistancePriorityFill.Size = UDim2.new(0.5, 0, 1, 0)
    DistancePriorityFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    DistancePriorityFill.BorderSizePixel = 0
    
    local DistancePriorityFillCorner = Instance.new("UICorner")
    DistancePriorityFillCorner.CornerRadius = UDim.new(0, 5)
    DistancePriorityFillCorner.Parent = DistancePriorityFill
    
    DistancePriorityFill.Parent = DistancePrioritySlider
    
    local HealthPriorityFrame = Instance.new("Frame")
    HealthPriorityFrame.Name = "HealthPriorityFrame"
    HealthPriorityFrame.Size = UDim2.new(1, 0, 0, 40)
    HealthPriorityFrame.Position = UDim2.new(0, 0, 0, 90)
    HealthPriorityFrame.BackgroundTransparency = 1
    
    local HealthPriorityLabel = Instance.new("TextLabel")
    HealthPriorityLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
    HealthPriorityLabel.Text = "Health Priority:"
    HealthPriorityLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    HealthPriorityLabel.BackgroundTransparency = 1
    HealthPriorityLabel.Font = Enum.Font.Gotham
    HealthPriorityLabel.TextSize = 13
    HealthPriorityLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local HealthPriorityValueLabel = Instance.new("TextLabel")
    HealthPriorityValueLabel.Name = "HealthPriorityValueLabel"
    HealthPriorityValueLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
    HealthPriorityValueLabel.Position = UDim2.new(0.7, 0, 0, 0)
    HealthPriorityValueLabel.Text = "30"
    HealthPriorityValueLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    HealthPriorityValueLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    HealthPriorityValueLabel.Font = Enum.Font.GothamBold
    HealthPriorityValueLabel.TextSize = 13
    
    local HealthPriorityValueCorner = Instance.new("UICorner")
    HealthPriorityValueCorner.CornerRadius = UDim.new(0, 6)
    HealthPriorityValueCorner.Parent = HealthPriorityValueLabel
    
    local HealthPrioritySlider = Instance.new("Frame")
    HealthPrioritySlider.Name = "HealthPrioritySlider"
    HealthPrioritySlider.Size = UDim2.new(1, 0, 0, 10)
    HealthPrioritySlider.Position = UDim2.new(0, 0, 0.7, 0)
    HealthPrioritySlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    HealthPrioritySlider.BorderSizePixel = 0
    
    local HealthPrioritySliderCorner = Instance.new("UICorner")
    HealthPrioritySliderCorner.CornerRadius = UDim.new(0, 5)
    HealthPrioritySliderCorner.Parent = HealthPrioritySlider
    
    local HealthPriorityFill = Instance.new("Frame")
    HealthPriorityFill.Name = "HealthPriorityFill"
    HealthPriorityFill.Size = UDim2.new(0.3, 0, 1, 0)
    HealthPriorityFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    HealthPriorityFill.BorderSizePixel = 0
    
    local HealthPriorityFillCorner = Instance.new("UICorner")
    HealthPriorityFillCorner.CornerRadius = UDim.new(0, 5)
    HealthPriorityFillCorner.Parent = HealthPriorityFill
    
    HealthPriorityFill.Parent = HealthPrioritySlider
    
    local AnglePriorityFrame = Instance.new("Frame")
    AnglePriorityFrame.Name = "AnglePriorityFrame"
    AnglePriorityFrame.Size = UDim2.new(1, 0, 0, 40)
    AnglePriorityFrame.Position = UDim2.new(0, 0, 0, 140)
    AnglePriorityFrame.BackgroundTransparency = 1
    
    local AnglePriorityLabel = Instance.new("TextLabel")
    AnglePriorityLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
    AnglePriorityLabel.Text = "Angle Priority:"
    AnglePriorityLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    AnglePriorityLabel.BackgroundTransparency = 1
    AnglePriorityLabel.Font = Enum.Font.Gotham
    AnglePriorityLabel.TextSize = 13
    AnglePriorityLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local AnglePriorityValueLabel = Instance.new("TextLabel")
    AnglePriorityValueLabel.Name = "AnglePriorityValueLabel"
    AnglePriorityValueLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
    AnglePriorityValueLabel.Position = UDim2.new(0.7, 0, 0, 0)
    AnglePriorityValueLabel.Text = "20"
    AnglePriorityValueLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    AnglePriorityValueLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    AnglePriorityValueLabel.Font = Enum.Font.GothamBold
    AnglePriorityValueLabel.TextSize = 13
    
    local AnglePriorityValueCorner = Instance.new("UICorner")
    AnglePriorityValueCorner.CornerRadius = UDim.new(0, 6)
    AnglePriorityValueCorner.Parent = AnglePriorityValueLabel
    
    local AnglePrioritySlider = Instance.new("Frame")
    AnglePrioritySlider.Name = "AnglePrioritySlider"
    AnglePrioritySlider.Size = UDim2.new(1, 0, 0, 10)
    AnglePrioritySlider.Position = UDim2.new(0, 0, 0.7, 0)
    AnglePrioritySlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    AnglePrioritySlider.BorderSizePixel = 0
    
    local AnglePrioritySliderCorner = Instance.new("UICorner")
    AnglePrioritySliderCorner.CornerRadius = UDim.new(0, 5)
    AnglePrioritySliderCorner.Parent = AnglePrioritySlider
    
    local AnglePriorityFill = Instance.new("Frame")
    AnglePriorityFill.Name = "AnglePriorityFill"
    AnglePriorityFill.Size = UDim2.new(0.2, 0, 1, 0)
    AnglePriorityFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    AnglePriorityFill.BorderSizePixel = 0
    
    local AnglePriorityFillCorner = Instance.new("UICorner")
    AnglePriorityFillCorner.CornerRadius = UDim.new(0, 5)
    AnglePriorityFillCorner.Parent = AnglePriorityFill
    
    AnglePriorityFill.Parent = AnglePrioritySlider
    
    local PriorityPresetsFrame = Instance.new("Frame")
    PriorityPresetsFrame.Name = "PriorityPresetsFrame"
    PriorityPresetsFrame.Size = UDim2.new(1, 0, 0, 30)
    PriorityPresetsFrame.Position = UDim2.new(0, 0, 0, 190)
    PriorityPresetsFrame.BackgroundTransparency = 1
    
    local BalancedButton = Instance.new("TextButton")
    BalancedButton.Name = "BalancedButton"
    BalancedButton.Size = UDim2.new(0.32, 0, 1, 0)
    BalancedButton.Text = "BALANCED"
    BalancedButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    BalancedButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    BalancedButton.Font = Enum.Font.Gotham
    BalancedButton.TextSize = 11
    BalancedButton.AutoButtonColor = false
    
    local AggressiveButton = Instance.new("TextButton")
    AggressiveButton.Name = "AggressiveButton"
    AggressiveButton.Size = UDim2.new(0.32, 0, 1, 0)
    AggressiveButton.Position = UDim2.new(0.34, 0, 0, 0)
    AggressiveButton.Text = "AGGRESSIVE"
    AggressiveButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    AggressiveButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    AggressiveButton.Font = Enum.Font.Gotham
    AggressiveButton.TextSize = 11
    AggressiveButton.AutoButtonColor = false
    
    local DefensiveButton = Instance.new("TextButton")
    DefensiveButton.Name = "DefensiveButton"
    DefensiveButton.Size = UDim2.new(0.32, 0, 1, 0)
    DefensiveButton.Position = UDim2.new(0.68, 0, 0, 0)
    DefensiveButton.Text = "DEFENSIVE"
    DefensiveButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    DefensiveButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    DefensiveButton.Font = Enum.Font.Gotham
    DefensiveButton.TextSize = 11
    DefensiveButton.AutoButtonColor = false
    
    local PriorityPresetCorner = Instance.new("UICorner")
    PriorityPresetCorner.CornerRadius = UDim.new(0, 6)
    PriorityPresetCorner.Parent = BalancedButton
    PriorityPresetCorner:Clone().Parent = AggressiveButton
    PriorityPresetCorner:Clone().Parent = DefensiveButton
    
    local PriorityInfoLabel = Instance.new("TextLabel")
    PriorityInfoLabel.Size = UDim2.new(1, 0, 0, 40)
    PriorityInfoLabel.Position = UDim2.new(0, 0, 0, 230)
    PriorityInfoLabel.Text = "When DISABLED: Simple distance-based targeting\nWhen ENABLED: Advanced priority-based targeting"
    PriorityInfoLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    PriorityInfoLabel.BackgroundTransparency = 1
    PriorityInfoLabel.Font = Enum.Font.Gotham
    PriorityInfoLabel.TextSize = 10
    PriorityInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    PriorityInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    PriorityInfoLabel.TextWrapped = true
    
    local SettingsTab = Instance.new("Frame")
    SettingsTab.Name = "SettingsTab"
    SettingsTab.Size = UDim2.new(1, 0, 1, 0)
    SettingsTab.BackgroundTransparency = 1
    SettingsTab.Visible = false
    
    local CreditsLabel4 = Instance.new("TextLabel")
    CreditsLabel4.Size = UDim2.new(1, -20, 0, 20)
    CreditsLabel4.Position = UDim2.new(0, 10, 0, 150)
    CreditsLabel4.Text = "Developed by: jjjonathan50"
    CreditsLabel4.TextColor3 = Color3.fromRGB(150, 150, 150)
    CreditsLabel4.BackgroundTransparency = 1
    CreditsLabel4.Font = Enum.Font.Gotham
    CreditsLabel4.TextSize = 10
    CreditsLabel4.TextXAlignment = Enum.TextXAlignment.Left
    
    local GUIKeyLabel = Instance.new("TextLabel")
    GUIKeyLabel.Size = UDim2.new(1, -20, 0, 30)
    GUIKeyLabel.Position = UDim2.new(0, 10, 0, 20)
    GUIKeyLabel.Text = "GUI KEY:"
    GUIKeyLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    GUIKeyLabel.BackgroundTransparency = 1
    GUIKeyLabel.Font = Enum.Font.Gotham
    GUIKeyLabel.TextSize = 14
    GUIKeyLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local CurrentKeyLabel = Instance.new("TextLabel")
    CurrentKeyLabel.Name = "CurrentKeyLabel"
    CurrentKeyLabel.Size = UDim2.new(0, 40, 0, 30)
    CurrentKeyLabel.Position = UDim2.new(0, 80, 0, 20)
    CurrentKeyLabel.Text = "B"
    CurrentKeyLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    CurrentKeyLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    CurrentKeyLabel.Font = Enum.Font.GothamBold
    CurrentKeyLabel.TextSize = 14
    
    local CurrentKeyCorner = Instance.new("UICorner")
    CurrentKeyCorner.CornerRadius = UDim.new(0, 6)
    CurrentKeyCorner.Parent = CurrentKeyLabel
    
    local ChangeKeyButton = Instance.new("TextButton")
    ChangeKeyButton.Name = "ChangeKeyButton"
    ChangeKeyButton.Size = UDim2.new(0, 80, 0, 30)
    ChangeKeyButton.Position = UDim2.new(1, -100, 0, 20)
    ChangeKeyButton.Text = "CHANGE"
    ChangeKeyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    ChangeKeyButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    ChangeKeyButton.Font = Enum.Font.Gotham
    ChangeKeyButton.TextSize = 12
    ChangeKeyButton.AutoButtonColor = false
    
    local KeyButtonCorner = Instance.new("UICorner")
    KeyButtonCorner.CornerRadius = UDim.new(0, 6)
    KeyButtonCorner.Parent = ChangeKeyButton
    
    local ESPTab = Instance.new("Frame")
    ESPTab.Name = "ESPTab"
    ESPTab.Size = UDim2.new(1, 0, 1, 0)
    ESPTab.BackgroundTransparency = 1
    ESPTab.Visible = false
    
    local CreditsLabel5 = Instance.new("TextLabel")
    CreditsLabel5.Size = UDim2.new(1, -20, 0, 20)
    CreditsLabel5.Position = UDim2.new(0, 10, 0, 450)
    CreditsLabel5.Text = "ESP System by jjjonathan50"
    CreditsLabel5.TextColor3 = Color3.fromRGB(150, 150, 150)
    CreditsLabel5.BackgroundTransparency = 1
    CreditsLabel5.Font = Enum.Font.Gotham
    CreditsLabel5.TextSize = 10
    CreditsLabel5.TextXAlignment = Enum.TextXAlignment.Left
    
    local ToggleESPButton = Instance.new("TextButton")
    ToggleESPButton.Name = "ToggleESPButton"
    ToggleESPButton.Size = UDim2.new(1, -20, 0, 35)
    ToggleESPButton.Position = UDim2.new(0, 10, 0, 10)
    ToggleESPButton.Text = "ESP: ● DISABLED"
    ToggleESPButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    ToggleESPButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ToggleESPButton.Font = Enum.Font.Gotham
    ToggleESPButton.TextSize = 14
    ToggleESPButton.AutoButtonColor = false
    
    local ToggleESPButtonCorner = Instance.new("UICorner")
    ToggleESPButtonCorner.CornerRadius = UDim.new(0, 6)
    ToggleESPButtonCorner.Parent = ToggleESPButton
    
    local ESPTeamCheckButton = Instance.new("TextButton")
    ESPTeamCheckButton.Name = "ESPTeamCheckButton"
    ESPTeamCheckButton.Size = UDim2.new(1, -20, 0, 35)
    ESPTeamCheckButton.Position = UDim2.new(0, 10, 0, 55)
    ESPTeamCheckButton.Text = "TEAM CHECK: ● DISABLED"
    ESPTeamCheckButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    ESPTeamCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ESPTeamCheckButton.Font = Enum.Font.Gotham
    ESPTeamCheckButton.TextSize = 14
    ESPTeamCheckButton.AutoButtonColor = false
    
    local ESPTeamCheckButtonCorner = Instance.new("UICorner")
    ESPTeamCheckButtonCorner.CornerRadius = UDim.new(0, 6)
    ESPTeamCheckButtonCorner.Parent = ESPTeamCheckButton
    
    local SeparatorESP1 = Instance.new("Frame")
    SeparatorESP1.Size = UDim2.new(1, -20, 0, 1)
    SeparatorESP1.Position = UDim2.new(0, 10, 0, 100)
    SeparatorESP1.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    SeparatorESP1.BorderSizePixel = 0
    
    local ESPColorLabel = Instance.new("TextLabel")
    ESPColorLabel.Size = UDim2.new(1, -20, 0, 30)
    ESPColorLabel.Position = UDim2.new(0, 10, 0, 110)
    ESPColorLabel.Text = "ESP COLOR (RGB):"
    ESPColorLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    ESPColorLabel.BackgroundTransparency = 1
    ESPColorLabel.Font = Enum.Font.GothamBold
    ESPColorLabel.TextSize = 14
    ESPColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local function CreateESPRGBLine(colorName, defaultValue, yPos)
        local lineFrame = Instance.new("Frame")
        lineFrame.Size = UDim2.new(1, -20, 0, 30)
        lineFrame.Position = UDim2.new(0, 10, 0, yPos)
        lineFrame.BackgroundTransparency = 1
        
        local colorLetter = Instance.new("TextLabel")
        colorLetter.Size = UDim2.new(0, 20, 1, 0)
        colorLetter.Text = colorName .. ":"
        colorLetter.TextColor3 = Color3.fromRGB(255, 255, 255)
        colorLetter.BackgroundTransparency = 1
        colorLetter.Font = Enum.Font.GothamBold
        colorLetter.TextSize = 14
        colorLetter.TextXAlignment = Enum.TextXAlignment.Left
        
        local valueBox = Instance.new("TextBox")
        valueBox.Name = "ESP" .. colorName .. "Value"
        valueBox.Size = UDim2.new(0, 45, 1, 0)
        valueBox.Position = UDim2.new(1, -45, 0, 0)
        valueBox.Text = tostring(defaultValue)
        valueBox.TextColor3 = Color3.fromRGB(255, 200, 50)
        valueBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        valueBox.Font = Enum.Font.Gotham
        valueBox.TextSize = 13
        valueBox.ClearTextOnFocus = false
        
        local valueBoxCorner = Instance.new("UICorner")
        valueBoxCorner.CornerRadius = UDim.new(0, 4)
        valueBoxCorner.Parent = valueBox
        
        local slider = Instance.new("Frame")
        slider.Name = "ESP" .. colorName .. "Slider"
        slider.Size = UDim2.new(1, -80, 0, 8)
        slider.Position = UDim2.new(0, 30, 0.5, -4)
        slider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        slider.BorderSizePixel = 0
        
        local sliderCorner = Instance.new("UICorner")
        sliderCorner.CornerRadius = UDim.new(0, 4)
        sliderCorner.Parent = slider
        
        local fill = Instance.new("Frame")
        fill.Name = "SliderFill"
        fill.Size = UDim2.new(defaultValue/255, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(
            colorName == "R" and 255 or 0,
            colorName == "G" and 255 or 0,
            colorName == "B" and 255 or 0
        )
        fill.BorderSizePixel = 0
        
        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(0, 4)
        fillCorner.Parent = fill
        
        fill.Parent = slider
        
        colorLetter.Parent = lineFrame
        slider.Parent = lineFrame
        valueBox.Parent = lineFrame
        
        return lineFrame, slider, fill, valueBox
    end
    
    local ESPRLine, ESPRSlider, ESPRFill, ESPRValue = CreateESPRGBLine("R", 255, 150)
    local ESPGLine, ESPGSlider, ESPGFill, ESPGValue = CreateESPRGBLine("G", 200, 190)
    local ESPBLine, ESPBSlider, ESPBFill, ESPBValue = CreateESPRGBLine("B", 50, 230)
    
    local SeparatorESP2 = Instance.new("Frame")
    SeparatorESP2.Size = UDim2.new(1, -20, 0, 1)
    SeparatorESP2.Position = UDim2.new(0, 10, 0, 270)
    SeparatorESP2.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    SeparatorESP2.BorderSizePixel = 0
    
    local TransparencyLabel = Instance.new("TextLabel")
    TransparencyLabel.Size = UDim2.new(1, -20, 0, 30)
    TransparencyLabel.Position = UDim2.new(0, 10, 0, 280)
    TransparencyLabel.Text = "TRANSPARENCY:"
    TransparencyLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    TransparencyLabel.BackgroundTransparency = 1
    TransparencyLabel.Font = Enum.Font.GothamBold
    TransparencyLabel.TextSize = 14
    TransparencyLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local FillTransparencyFrame = Instance.new("Frame")
    FillTransparencyFrame.Name = "FillTransparencyFrame"
    FillTransparencyFrame.Size = UDim2.new(1, -20, 0, 40)
    FillTransparencyFrame.Position = UDim2.new(0, 10, 0, 315)
    FillTransparencyFrame.BackgroundTransparency = 1
    
    local FillTransparencyLabel = Instance.new("TextLabel")
    FillTransparencyLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
    FillTransparencyLabel.Text = "Fill Transparency:"
    FillTransparencyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    FillTransparencyLabel.BackgroundTransparency = 1
    FillTransparencyLabel.Font = Enum.Font.Gotham
    FillTransparencyLabel.TextSize = 13
    FillTransparencyLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local FillTransparencyValue = Instance.new("TextLabel")
    FillTransparencyValue.Name = "FillTransparencyValue"
    FillTransparencyValue.Size = UDim2.new(0.3, 0, 0.5, 0)
    FillTransparencyValue.Position = UDim2.new(0.7, 0, 0, 0)
    FillTransparencyValue.Text = "0.5"
    FillTransparencyValue.TextColor3 = Color3.fromRGB(255, 200, 50)
    FillTransparencyValue.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    FillTransparencyValue.Font = Enum.Font.GothamBold
    FillTransparencyValue.TextSize = 13
    
    local FillTransparencyValueCorner = Instance.new("UICorner")
    FillTransparencyValueCorner.CornerRadius = UDim.new(0, 6)
    FillTransparencyValueCorner.Parent = FillTransparencyValue
    
    local FillTransparencySlider = Instance.new("Frame")
    FillTransparencySlider.Name = "FillTransparencySlider"
    FillTransparencySlider.Size = UDim2.new(1, 0, 0, 10)
    FillTransparencySlider.Position = UDim2.new(0, 0, 0.7, 0)
    FillTransparencySlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    FillTransparencySlider.BorderSizePixel = 0
    
    local FillTransparencySliderCorner = Instance.new("UICorner")
    FillTransparencySliderCorner.CornerRadius = UDim.new(0, 5)
    FillTransparencySliderCorner.Parent = FillTransparencySlider
    
    local FillTransparencyFill = Instance.new("Frame")
    FillTransparencyFill.Name = "FillTransparencyFill"
    FillTransparencyFill.Size = UDim2.new(0.5, 0, 1, 0)
    FillTransparencyFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    FillTransparencyFill.BorderSizePixel = 0
    
    local FillTransparencyFillCorner = Instance.new("UICorner")
    FillTransparencyFillCorner.CornerRadius = UDim.new(0, 5)
    FillTransparencyFillCorner.Parent = FillTransparencyFill
    
    FillTransparencyFill.Parent = FillTransparencySlider
    
    local OutlineTransparencyFrame = Instance.new("Frame")
    OutlineTransparencyFrame.Name = "OutlineTransparencyFrame"
    OutlineTransparencyFrame.Size = UDim2.new(1, -20, 0, 40)
    OutlineTransparencyFrame.Position = UDim2.new(0, 10, 0, 360)
    OutlineTransparencyFrame.BackgroundTransparency = 1
    
    local OutlineTransparencyLabel = Instance.new("TextLabel")
    OutlineTransparencyLabel.Size = UDim2.new(0.6, 0, 0.5, 0)
    OutlineTransparencyLabel.Text = "Outline Transparency:"
    OutlineTransparencyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    OutlineTransparencyLabel.BackgroundTransparency = 1
    OutlineTransparencyLabel.Font = Enum.Font.Gotham
    OutlineTransparencyLabel.TextSize = 13
    OutlineTransparencyLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local OutlineTransparencyValue = Instance.new("TextLabel")
    OutlineTransparencyValue.Name = "OutlineTransparencyValue"
    OutlineTransparencyValue.Size = UDim2.new(0.3, 0, 0.5, 0)
    OutlineTransparencyValue.Position = UDim2.new(0.7, 0, 0, 0)
    OutlineTransparencyValue.Text = "0.3"
    OutlineTransparencyValue.TextColor3 = Color3.fromRGB(255, 200, 50)
    OutlineTransparencyValue.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    OutlineTransparencyValue.Font = Enum.Font.GothamBold
    OutlineTransparencyValue.TextSize = 13
    
    local OutlineTransparencyValueCorner = Instance.new("UICorner")
    OutlineTransparencyValueCorner.CornerRadius = UDim.new(0, 6)
    OutlineTransparencyValueCorner.Parent = OutlineTransparencyValue
    
    local OutlineTransparencySlider = Instance.new("Frame")
    OutlineTransparencySlider.Name = "OutlineTransparencySlider"
    OutlineTransparencySlider.Size = UDim2.new(1, 0, 0, 10)
    OutlineTransparencySlider.Position = UDim2.new(0, 0, 0.7, 0)
    OutlineTransparencySlider.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    OutlineTransparencySlider.BorderSizePixel = 0
    
    local OutlineTransparencySliderCorner = Instance.new("UICorner")
    OutlineTransparencySliderCorner.CornerRadius = UDim.new(0, 5)
    OutlineTransparencySliderCorner.Parent = OutlineTransparencySlider
    
    local OutlineTransparencyFill = Instance.new("Frame")
    OutlineTransparencyFill.Name = "OutlineTransparencyFill"
    OutlineTransparencyFill.Size = UDim2.new(0.3, 0, 1, 0)
    OutlineTransparencyFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    OutlineTransparencyFill.BorderSizePixel = 0
    
    local OutlineTransparencyFillCorner = Instance.new("UICorner")
    OutlineTransparencyFillCorner.CornerRadius = UDim.new(0, 5)
    OutlineTransparencyFillCorner.Parent = OutlineTransparencyFill
    
    OutlineTransparencyFill.Parent = OutlineTransparencySlider
    
    local ESPInfoLabel = Instance.new("TextLabel")
    ESPInfoLabel.Size = UDim2.new(1, -20, 0, 40)
    ESPInfoLabel.Position = UDim2.new(0, 10, 0, 410)
    ESPInfoLabel.Text = "ESP shows players through walls. Team colors when Team Check is ON."
    ESPInfoLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    ESPInfoLabel.BackgroundTransparency = 1
    ESPInfoLabel.Font = Enum.Font.Gotham
    ESPInfoLabel.TextSize = 10
    ESPInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    ESPInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    ESPInfoLabel.TextWrapped = true
    
    local TabButtonsFrame = Instance.new("Frame")
    TabButtonsFrame.Size = UDim2.new(1, 0, 0, 40)
    TabButtonsFrame.Position = UDim2.new(0, 0, 1, -40)
    TabButtonsFrame.BackgroundTransparency = 1
    
    local MainTabButton = Instance.new("TextButton")
    MainTabButton.Name = "MainTabButton"
    MainTabButton.Size = UDim2.new(0.2, 0, 1, 0)
    MainTabButton.Text = "MAIN"
    MainTabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    MainTabButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    MainTabButton.Font = Enum.Font.Gotham
    MainTabButton.TextSize = 14
    MainTabButton.AutoButtonColor = false
    
    local FOVTabButton = Instance.new("TextButton")
    FOVTabButton.Name = "FOVTabButton"
    FOVTabButton.Size = UDim2.new(0.2, 0, 1, 0)
    FOVTabButton.Position = UDim2.new(0.2, 0, 0, 0)
    FOVTabButton.Text = "FOV"
    FOVTabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    FOVTabButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    FOVTabButton.Font = Enum.Font.Gotham
    FOVTabButton.TextSize = 14
    FOVTabButton.AutoButtonColor = false
    
    local OthersTabButton = Instance.new("TextButton")
    OthersTabButton.Name = "OthersTabButton"
    OthersTabButton.Size = UDim2.new(0.2, 0, 1, 0)
    OthersTabButton.Position = UDim2.new(0.4, 0, 0, 0)
    OthersTabButton.Text = "OTHERS"
    OthersTabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    OthersTabButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    OthersTabButton.Font = Enum.Font.Gotham
    OthersTabButton.TextSize = 14
    OthersTabButton.AutoButtonColor = false
    
    local ESPTabButton = Instance.new("TextButton")
    ESPTabButton.Name = "ESPTabButton"
    ESPTabButton.Size = UDim2.new(0.2, 0, 1, 0)
    ESPTabButton.Position = UDim2.new(0.6, 0, 0, 0)
    ESPTabButton.Text = "ESP"
    ESPTabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    ESPTabButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    ESPTabButton.Font = Enum.Font.Gotham
    ESPTabButton.TextSize = 14
    ESPTabButton.AutoButtonColor = false
    
    local SettingsTabButton = Instance.new("TextButton")
    SettingsTabButton.Name = "SettingsTabButton"
    SettingsTabButton.Size = UDim2.new(0.2, 0, 1, 0)
    SettingsTabButton.Position = UDim2.new(0.8, 0, 0, 0)
    SettingsTabButton.Text = "SETTINGS"
    SettingsTabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    SettingsTabButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    SettingsTabButton.Font = Enum.Font.Gotham
    SettingsTabButton.TextSize = 14
    SettingsTabButton.AutoButtonColor = false
    
    local TabButtonCorner = Instance.new("UICorner")
    TabButtonCorner.CornerRadius = UDim.new(0, 6)
    TabButtonCorner.Parent = MainTabButton
    TabButtonCorner:Clone().Parent = FOVTabButton
    TabButtonCorner:Clone().Parent = OthersTabButton
    TabButtonCorner:Clone().Parent = ESPTabButton
    TabButtonCorner:Clone().Parent = SettingsTabButton
    
    local FOVCircle = Instance.new("Frame")
    FOVCircle.Name = "FOVCircle"
    FOVCircle.BackgroundTransparency = 1
    FOVCircle.BorderSizePixel = 0
    FOVCircle.Visible = false
    
    local CircleCorner = Instance.new("UICorner")
    CircleCorner.CornerRadius = UDim.new(1, 0)
    CircleCorner.Parent = FOVCircle
    
    local CircleStroke = Instance.new("UIStroke")
    CircleStroke.Thickness = 2
    CircleStroke.Transparency = 0.7
    CircleStroke.Color = Color3.fromRGB(255, 200, 50)
    CircleStroke.Parent = FOVCircle
    
    IncreaseFOVButton.Parent = SizeButtonsFrame
    DecreaseFOVButton.Parent = SizeButtonsFrame
    
    HideButton.Parent = Title
    
    HeadButton.Parent = AimPartButtonsFrame
    BodyButton.Parent = AimPartButtonsFrame
    RandomButton.Parent = AimPartButtonsFrame
    
    StatusLabel.Parent = MainTab
    ToggleButton.Parent = MainTab
    ChangeAimKeyButton.Parent = MainTab
    CurrentAimKeyLabel.Parent = MainTab
    AimModeButton.Parent = MainTab
    Separator1.Parent = MainTab
    AimPartLabel.Parent = MainTab
    AimPartButtonsFrame.Parent = MainTab
    Separator2.Parent = MainTab
    TeamCheckButton.Parent = MainTab
    WallCheckButton.Parent = MainTab
    SmoothnessButton.Parent = MainTab
    SmoothnessLabel.Parent = SmoothnessSliderFrame
    SmoothnessSlider.Parent = SmoothnessSliderFrame
    SmoothnessValueLabel.Parent = SmoothnessSliderFrame
    SmoothnessSliderFrame.Parent = MainTab
    SlowButton.Parent = SmoothnessButtonsFrame
    MediumButton.Parent = SmoothnessButtonsFrame
    FastButton.Parent = SmoothnessButtonsFrame
    SmoothnessButtonsFrame.Parent = MainTab
    Separator3.Parent = MainTab
    CreditsLabel.Parent = MainTab
    
    ToggleFOVButton.Parent = FOVTab
    SizeButtonsFrame.Parent = FOVTab
    FOVSizeLabel.Parent = FOVTab
    SeparatorFOV.Parent = FOVTab
    RGBLabel.Parent = FOVTab
    RLine.Parent = FOVTab
    GLine.Parent = FOVTab
    BLine.Parent = FOVTab
    CreditsLabel2.Parent = FOVTab
    
    ToggleHumanizerButton.Parent = OthersTab
    ShakeLabel.Parent = ShakeFrame
    ShakeSlider.Parent = ShakeFrame
    ShakeValueLabel.Parent = ShakeFrame
    ShakeFrame.Parent = HumanizerContainer
    JitterLabel.Parent = JitterFrame
    JitterSlider.Parent = JitterFrame
    JitterValueLabel.Parent = JitterFrame
    JitterFrame.Parent = HumanizerContainer
    HumanizerLabel.Parent = HumanizerContainer
    HumanizerInfoLabel.Parent = HumanizerContainer
    HumanizerContainer.Parent = OthersTab
    SeparatorHumanizer.Parent = OthersTab
    TogglePriorityButton.Parent = OthersTab
    
    DistancePriorityLabel.Parent = DistancePriorityFrame
    DistancePrioritySlider.Parent = DistancePriorityFrame
    DistancePriorityValueLabel.Parent = DistancePriorityFrame
    DistancePriorityFrame.Parent = PriorityContainer
    HealthPriorityLabel.Parent = HealthPriorityFrame
    HealthPrioritySlider.Parent = HealthPriorityFrame
    HealthPriorityValueLabel.Parent = HealthPriorityFrame
    HealthPriorityFrame.Parent = PriorityContainer
    AnglePriorityLabel.Parent = AnglePriorityFrame
    AnglePrioritySlider.Parent = AnglePriorityFrame
    AnglePriorityValueLabel.Parent = AnglePriorityFrame
    AnglePriorityFrame.Parent = PriorityContainer
    BalancedButton.Parent = PriorityPresetsFrame
    AggressiveButton.Parent = PriorityPresetsFrame
    DefensiveButton.Parent = PriorityPresetsFrame
    PriorityPresetsFrame.Parent = PriorityContainer
    TargetPriorityLabel.Parent = PriorityContainer
    PriorityInfoLabel.Parent = PriorityContainer
    PriorityContainer.Parent = OthersTab
    CreditsLabel3.Parent = OthersTab
    
    GUIKeyLabel.Parent = SettingsTab
    CurrentKeyLabel.Parent = SettingsTab
    ChangeKeyButton.Parent = SettingsTab
    CreditsLabel4.Parent = SettingsTab
    
    ToggleESPButton.Parent = ESPTab
    ESPTeamCheckButton.Parent = ESPTab
    SeparatorESP1.Parent = ESPTab
    ESPColorLabel.Parent = ESPTab
    ESPRLine.Parent = ESPTab
    ESPGLine.Parent = ESPTab
    ESPBLine.Parent = ESPTab
    SeparatorESP2.Parent = ESPTab
    TransparencyLabel.Parent = ESPTab
    FillTransparencyLabel.Parent = FillTransparencyFrame
    FillTransparencySlider.Parent = FillTransparencyFrame
    FillTransparencyValue.Parent = FillTransparencyFrame
    FillTransparencyFrame.Parent = ESPTab
    OutlineTransparencyLabel.Parent = OutlineTransparencyFrame
    OutlineTransparencySlider.Parent = OutlineTransparencyFrame
    OutlineTransparencyValue.Parent = OutlineTransparencyFrame
    OutlineTransparencyFrame.Parent = ESPTab
    ESPInfoLabel.Parent = ESPTab
    CreditsLabel5.Parent = ESPTab
    
    MainTab.Parent = ContentFrame
    FOVTab.Parent = ContentFrame
    OthersTab.Parent = ContentFrame
    ESPTab.Parent = ContentFrame
    SettingsTab.Parent = ContentFrame
    
    MainTabButton.Parent = TabButtonsFrame
    FOVTabButton.Parent = TabButtonsFrame
    OthersTabButton.Parent = TabButtonsFrame
    ESPTabButton.Parent = TabButtonsFrame
    SettingsTabButton.Parent = TabButtonsFrame
    
    Title.Parent = MainFrame
    ContentFrame.Parent = MainFrame
    TabButtonsFrame.Parent = MainFrame
    
    FOVCircle.Parent = ScreenGui
    MainFrame.Parent = ScreenGui
    ScreenGui.Parent = game.CoreGui
    
    local UIScale = Instance.new("UIScale")
    UIScale.Parent = MainFrame
    UIScale.Scale = 0
    
    local OpenTween = TweenService:Create(UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1})
    OpenTween:Play()
    
    local function SwitchTab(tabName)
        MainTab.Visible = (tabName == "Main")
        FOVTab.Visible = (tabName == "FOV")
        OthersTab.Visible = (tabName == "Others")
        ESPTab.Visible = (tabName == "ESP")
        SettingsTab.Visible = (tabName == "Settings")
        
        MainTabButton.BackgroundColor3 = (tabName == "Main") and Color3.fromRGB(255, 200, 50) or Color3.fromRGB(30, 30, 30)
        FOVTabButton.BackgroundColor3 = (tabName == "FOV") and Color3.fromRGB(255, 200, 50) or Color3.fromRGB(30, 30, 30)
        OthersTabButton.BackgroundColor3 = (tabName == "Others") and Color3.fromRGB(255, 200, 50) or Color3.fromRGB(30, 30, 30)
        ESPTabButton.BackgroundColor3 = (tabName == "ESP") and Color3.fromRGB(255, 200, 50) or Color3.fromRGB(30, 30, 30)
        SettingsTabButton.BackgroundColor3 = (tabName == "Settings") and Color3.fromRGB(255, 200, 50) or Color3.fromRGB(30, 30, 30)
        
        MainTabButton.TextColor3 = (tabName == "Main") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        FOVTabButton.TextColor3 = (tabName == "FOV") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        OthersTabButton.TextColor3 = (tabName == "Others") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        ESPTabButton.TextColor3 = (tabName == "ESP") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        SettingsTabButton.TextColor3 = (tabName == "Settings") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
    end
    
    MainTabButton.MouseButton1Click:Connect(function() SwitchTab("Main") end)
    FOVTabButton.MouseButton1Click:Connect(function() SwitchTab("FOV") end)
    OthersTabButton.MouseButton1Click:Connect(function() SwitchTab("Others") end)
    ESPTabButton.MouseButton1Click:Connect(function() SwitchTab("ESP") end)
    SettingsTabButton.MouseButton1Click:Connect(function() SwitchTab("Settings") end)
    
    return {
        MainFrame = MainFrame,
        TitleBar = Title,
        HideButton = HideButton,
        TeamCheckButton = TeamCheckButton,
        WallCheckButton = WallCheckButton,
        SmoothnessButton = SmoothnessButton,
        SmoothnessSliderFrame = SmoothnessSliderFrame,
        SmoothnessButtonsFrame = SmoothnessButtonsFrame,
        SmoothnessSlider = SmoothnessSlider,
        SmoothnessFill = SmoothnessFill,
        SmoothnessValueLabel = SmoothnessValueLabel,
        SlowButton = SlowButton,
        MediumButton = MediumButton,
        FastButton = FastButton,
        ToggleFOVButton = ToggleFOVButton,
        HeadButton = HeadButton,
        BodyButton = BodyButton,
        RandomButton = RandomButton,
        ToggleHumanizerButton = ToggleHumanizerButton,
        HumanizerContainer = HumanizerContainer,
        TogglePriorityButton = TogglePriorityButton,
        PriorityContainer = PriorityContainer,
        ToggleESPButton = ToggleESPButton,
        ESPTeamCheckButton = ESPTeamCheckButton,
        ESPRGBControls = {
            R = {Slider = ESPRSlider, Fill = ESPRFill, Value = ESPRValue},
            G = {Slider = ESPGSlider, Fill = ESPGFill, Value = ESPGValue},
            B = {Slider = ESPBSlider, Fill = ESPBFill, Value = ESPBValue}
        },
        FillTransparencySlider = FillTransparencySlider,
        FillTransparencyFill = FillTransparencyFill,
        FillTransparencyValue = FillTransparencyValue,
        OutlineTransparencySlider = OutlineTransparencySlider,
        OutlineTransparencyFill = OutlineTransparencyFill,
        OutlineTransparencyValue = OutlineTransparencyValue,
        UpdateStatus = function(enabled, targetName, partInfo, wallBlocked)
            if enabled then
                if targetName then
                    local statusText = "● AIMING: " .. targetName .. (partInfo and " (" .. partInfo .. ")" or "")
                    
                    if wallBlocked ~= nil then
                        if wallBlocked then
                            statusText = statusText .. " [WALL BLOCKED]"
                            StatusLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
                        else
                            statusText = statusText .. " [VISIBLE]"
                            StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
                        end
                    else
                        StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
                    end
                    
                    StatusLabel.Text = statusText
                else
                    local StatusText = "● SEARCHING..."
                    if targetPriorityEnabled then
                        StatusText = StatusText .. " [PRIORITY SCANNING]"
                    end
                    if humanizerEnabled then
                        StatusText = StatusText .. " [HUMANIZED]"
                    end
                    StatusLabel.Text = StatusText
                    StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
                end
                ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                ToggleButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            else
                StatusLabel.Text = "● DISABLED"
                StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
                ToggleButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end,
        UpdateAimPart = function(selectedPart)
            HeadButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            BodyButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            RandomButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            HeadButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            BodyButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            RandomButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            
            if selectedPart == "Head" then
                HeadButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                HeadButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            elseif selectedPart == "Body" then
                BodyButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                BodyButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            elseif selectedPart == "Random" then
                RandomButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                RandomButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            end
        end,
        UpdateTeamCheckStatus = function(teamCheckEnabled)
            if teamCheckEnabled then
                TeamCheckButton.Text = "TEAM CHECK: ● ENABLED"
                TeamCheckButton.TextColor3 = Color3.fromRGB(255, 200, 50)
                TeamCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            else
                TeamCheckButton.Text = "TEAM CHECK: ● DISABLED"
                TeamCheckButton.TextColor3 = Color3.fromRGB(200, 200, 200)
                TeamCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            end
        end,
        UpdateWallCheckStatus = function(wallCheckEnabled)
            if wallCheckEnabled then
                WallCheckButton.Text = "WALL CHECK: ● ENABLED"
                WallCheckButton.TextColor3 = Color3.fromRGB(255, 200, 50)
                WallCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            else
                WallCheckButton.Text = "WALL CHECK: ● DISABLED"
                WallCheckButton.TextColor3 = Color3.fromRGB(200, 200, 200)
                WallCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            end
        end,
        UpdateSmoothnessStatus = function(smoothnessEnabled)
            if smoothnessEnabled then
                SmoothnessButton.Text = "SMOOTHNESS: ● ENABLED"
                SmoothnessButton.TextColor3 = Color3.fromRGB(255, 200, 50)
                SmoothnessButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                SmoothnessSliderFrame.Visible = true
                SmoothnessButtonsFrame.Visible = true
            else
                SmoothnessButton.Text = "SMOOTHNESS: ● DISABLED"
                SmoothnessButton.TextColor3 = Color3.fromRGB(200, 200, 200)
                SmoothnessButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                SmoothnessSliderFrame.Visible = false
                SmoothnessButtonsFrame.Visible = false
            end
        end,
        UpdateSmoothnessValue = function(value)
            SmoothnessValueLabel.Text = string.format("%.2f", value)
            SmoothnessFill.Size = UDim2.new(value, 0, 1, 0)
            
            SlowButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            MediumButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            FastButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            SlowButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            MediumButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            FastButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            
            if value <= 0.15 then
                SlowButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                SlowButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            elseif value <= 0.45 then
                MediumButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                MediumButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            else
                FastButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                FastButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            end
        end,
        UpdateFOVStatus = function(fovEnabled)
            if fovEnabled then
                FOVCircle.Visible = true
                ToggleFOVButton.Text = "FOV: ● ENABLED"
                ToggleFOVButton.TextColor3 = Color3.fromRGB(255, 200, 50)
                ToggleFOVButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            else
                FOVCircle.Visible = false
                ToggleFOVButton.Text = "FOV: ● DISABLED"
                ToggleFOVButton.TextColor3 = Color3.fromRGB(200, 200, 200)
                ToggleFOVButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            end
        end,
        UpdateAimKeyDisplay = function(keyName, holdMode)
            local modeText = holdMode and " (HOLD)" or " (PRESS)"
            CurrentAimKeyLabel.Text = "AIM KEY: " .. keyName .. modeText
            ToggleButton.Text = "TOGGLE AIMBOT [" .. keyName .. "]"
        end,
        UpdateAimMode = function(holdMode)
            if holdMode then
                AimModeButton.Text = "MODE: HOLD (WHILE PRESSED)"
                AimModeButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                AimModeButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            else
                AimModeButton.Text = "MODE: TOGGLE (PRESS)"
                AimModeButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                AimModeButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            end
        end,
        UpdateHumanizerStatus = function(humanizerEnabled)
            if humanizerEnabled then
                ToggleHumanizerButton.Text = "HUMANIZER: ● ENABLED"
                ToggleHumanizerButton.TextColor3 = Color3.fromRGB(255, 200, 50)
                ToggleHumanizerButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                HumanizerContainer.Visible = true
            else
                ToggleHumanizerButton.Text = "HUMANIZER: ● DISABLED"
                ToggleHumanizerButton.TextColor3 = Color3.fromRGB(200, 200, 200)
                ToggleHumanizerButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                HumanizerContainer.Visible = false
            end
        end,
        UpdateShakeValue = function(value)
            ShakeValueLabel.Text = string.format("%.2f", value)
            ShakeFill.Size = UDim2.new(value, 0, 1, 0)
        end,
        UpdateJitterValue = function(value)
            JitterValueLabel.Text = string.format("%.2f", value)
            JitterFill.Size = UDim2.new(value, 0, 1, 0)
        end,
        UpdatePriorityStatus = function(priorityEnabled)
            if priorityEnabled then
                TogglePriorityButton.Text = "TARGET PRIORITY: ● ENABLED"
                TogglePriorityButton.TextColor3 = Color3.fromRGB(255, 200, 50)
                TogglePriorityButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                PriorityContainer.Visible = true
            else
                TogglePriorityButton.Text = "TARGET PRIORITY: ● DISABLED"
                TogglePriorityButton.TextColor3 = Color3.fromRGB(200, 200, 200)
                TogglePriorityButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                PriorityContainer.Visible = false
            end
        end,
        UpdateDistancePriority = function(value)
            DistancePriorityValueLabel.Text = tostring(value)
            DistancePriorityFill.Size = UDim2.new(value/100, 0, 1, 0)
        end,
        UpdateHealthPriority = function(value)
            HealthPriorityValueLabel.Text = tostring(value)
            HealthPriorityFill.Size = UDim2.new(value/100, 0, 1, 0)
        end,
        UpdateAnglePriority = function(value)
            AnglePriorityValueLabel.Text = tostring(value)
            AnglePriorityFill.Size = UDim2.new(value/100, 0, 1, 0)
        end,
        UpdatePriorityPreset = function(presetName)
            BalancedButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            AggressiveButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            DefensiveButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            BalancedButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            AggressiveButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            DefensiveButton.TextColor3 = Color3.fromRGB(200, 200, 200)
            
            if presetName == "Balanced" then
                BalancedButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                BalancedButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            elseif presetName == "Aggressive" then
                AggressiveButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                AggressiveButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            elseif presetName == "Defensive" then
                DefensiveButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                DefensiveButton.TextColor3 = Color3.fromRGB(10, 10, 10)
            end
        end,
        UpdateESPStatus = function(espEnabled)
            if espEnabled then
                ToggleESPButton.Text = "ESP: ● ENABLED"
                ToggleESPButton.TextColor3 = Color3.fromRGB(255, 200, 50)
                ToggleESPButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            else
                ToggleESPButton.Text = "ESP: ● DISABLED"
                ToggleESPButton.TextColor3 = Color3.fromRGB(200, 200, 200)
                ToggleESPButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            end
        end,
        UpdateESPTeamCheckStatus = function(teamCheckEnabled)
            if teamCheckEnabled then
                ESPTeamCheckButton.Text = "TEAM CHECK: ● ENABLED"
                ESPTeamCheckButton.TextColor3 = Color3.fromRGB(255, 200, 50)
                ESPTeamCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            else
                ESPTeamCheckButton.Text = "TEAM CHECK: ● DISABLED"
                ESPTeamCheckButton.TextColor3 = Color3.fromRGB(200, 200, 200)
                ESPTeamCheckButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            end
        end,
        UpdateESPColor = function(color)
            ESPRValue.Text = tostring(math.floor(color.R * 255))
            ESPGValue.Text = tostring(math.floor(color.G * 255))
            ESPBValue.Text = tostring(math.floor(color.B * 255))
            
            ESPRFill.Size = UDim2.new(color.R, 0, 1, 0)
            ESPGFill.Size = UDim2.new(color.G, 0, 1, 0)
            ESPBFill.Size = UDim2.new(color.B, 0, 1, 0)
        end,
        UpdateFillTransparency = function(transparency)
            FillTransparencyValue.Text = string.format("%.1f", transparency)
            FillTransparencyFill.Size = UDim2.new(transparency, 0, 1, 0)
        end,
        UpdateOutlineTransparency = function(transparency)
            OutlineTransparencyValue.Text = string.format("%.1f", transparency)
            OutlineTransparencyFill.Size = UDim2.new(transparency, 0, 1, 0)
        end,
        ToggleButton = ToggleButton,
        ChangeAimKeyButton = ChangeAimKeyButton,
        CurrentAimKeyLabel = CurrentAimKeyLabel,
        AimModeButton = AimModeButton,
        FOVCircle = FOVCircle,
        CircleStroke = CircleStroke,
        IncreaseFOVButton = IncreaseFOVButton,
        DecreaseFOVButton = DecreaseFOVButton,
        FOVSizeLabel = FOVSizeLabel,
        RGBControls = {
            R = {Slider = RSlider, Fill = RFill, Value = RValue},
            G = {Slider = GSlider, Fill = GFill, Value = GValue},
            B = {Slider = BSlider, Fill = BFill, Value = BValue}
        },
        CurrentKeyLabel = CurrentKeyLabel,
        ChangeKeyButton = ChangeKeyButton,
        ToggleHumanizerButton = ToggleHumanizerButton,
        HumanizerContainer = HumanizerContainer,
        ShakeSlider = ShakeSlider,
        ShakeFill = ShakeFill,
        ShakeValueLabel = ShakeValueLabel,
        JitterSlider = JitterSlider,
        JitterFill = JitterFill,
        JitterValueLabel = JitterValueLabel,
        TogglePriorityButton = TogglePriorityButton,
        PriorityContainer = PriorityContainer,
        DistancePrioritySlider = DistancePrioritySlider,
        DistancePriorityFill = DistancePriorityFill,
        DistancePriorityValueLabel = DistancePriorityValueLabel,
        HealthPrioritySlider = HealthPrioritySlider,
        HealthPriorityFill = HealthPriorityFill,
        HealthPriorityValueLabel = HealthPriorityValueLabel,
        AnglePrioritySlider = AnglePrioritySlider,
        AnglePriorityFill = AnglePriorityFill,
        AnglePriorityValueLabel = AnglePriorityValueLabel,
        BalancedButton = BalancedButton,
        AggressiveButton = AggressiveButton,
        DefensiveButton = DefensiveButton,
        PriorityInfoLabel = PriorityInfoLabel,
        ToggleESPButton = ToggleESPButton,
        ESPTeamCheckButton = ESPTeamCheckButton,
        ESPRGBControls = {
            R = {Slider = ESPRSlider, Fill = ESPRFill, Value = ESPRValue},
            G = {Slider = ESPGSlider, Fill = ESPGFill, Value = ESPGValue},
            B = {Slider = ESPBSlider, Fill = ESPBFill, Value = ESPBValue}
        },
        FillTransparencySlider = FillTransparencySlider,
        FillTransparencyFill = FillTransparencyFill,
        FillTransparencyValue = FillTransparencyValue,
        OutlineTransparencySlider = OutlineTransparencySlider,
        OutlineTransparencyFill = OutlineTransparencyFill,
        OutlineTransparencyValue = OutlineTransparencyValue
    }
end

local GUI = CreateGUI()

local currentColor = {
    R = 255/255,
    G = 200/255,
    B = 50/255
}

local aimbotEnabled = false
local aimMode = "Head"
local teamCheckEnabled = false
local wallCheckEnabled = false
local smoothnessEnabled = false
local smoothnessValue = 0.3
local fovEnabled = false
local currentFOVSize = 100
local holdMode = false

local humanizerEnabled = false
local shakeAmount = 0.5
local jitterAmount = 0.3
local lastShakeTime = 0
local shakeInterval = 0.1
local jitterOffset = Vector3.new(0, 0, 0)
local jitterSpeed = 2.0

local targetPriorityEnabled = false
local distancePriority = 50
local healthPriority = 30
local anglePriority = 20
local currentPriorityPreset = "Balanced"

local Keybinds = {
    ToggleAimbot = Enum.KeyCode.Q,
    ToggleGUI = Enum.KeyCode.B
}

local WaitingForKey = false
local WaitingForAimKey = false

local function GetKeyName(input)
    if typeof(input) == "EnumItem" then
        local name = tostring(input):gsub("Enum.KeyCode.", "")
        
        if name == "LeftControl" then return "L-Ctrl" end
        if name == "RightControl" then return "R-Ctrl" end
        if name == "LeftShift" then return "L-Shift" end
        if name == "RightShift" then return "R-Shift" end
        if name == "LeftAlt" then return "L-Alt" end
        if name == "RightAlt" then return "R-Alt" end
        if name == "Space" then return "Space" end
        if name == "Return" then return "Enter" end
        if name == "Escape" then return "Esc" end
        if name == "Tab" then return "Tab" end
        if name == "CapsLock" then return "Caps" end
        return name
    elseif typeof(input) == "string" and string.match(input, "MouseButton") then
        local buttonNum = string.match(input, "MouseButton(%d+)")
        if buttonNum then
            return "Mouse" .. buttonNum
        end
        return input
    end
    return tostring(input)
end

local function IsSameTeam(targetPlayer)
    if not teamCheckEnabled then
        return false
    end
    
    local playerTeam = player.Team
    local targetTeam = targetPlayer.Team
    
    if playerTeam and targetTeam then
        if playerTeam == targetTeam then
            return true
        end
        return false
    end
    
    local playerTeamColor = player.TeamColor
    local targetTeamColor = targetPlayer.TeamColor
    
    if playerTeamColor and targetTeamColor then
        if playerTeamColor == targetTeamColor then
            return true
        end
        return false
    end
    
    return false
end

local function IsVisible(targetPosition, ignoreList)
    if not wallCheckEnabled then
        return true
    end
    
    local cameraPosition = camera.CFrame.Position
    local direction = (targetPosition - cameraPosition).Unit
    local distance = (targetPosition - cameraPosition).Magnitude
    
    local ray = Ray.new(cameraPosition, direction * distance)
    
    local currentIgnoreList = {}
    if player.Character then
        for _, part in pairs(player.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                table.insert(currentIgnoreList, part)
            end
        end
    end
    
    if ignoreList then
        for _, item in pairs(ignoreList) do
            table.insert(currentIgnoreList, item)
        end
    end
    
    local hit, position = Workspace:FindPartOnRayWithIgnoreList(ray, currentIgnoreList)
    
    if not hit then
        return true
    end
    
    if ignoreList then
        for _, ignoredPart in pairs(ignoreList) do
            if hit == ignoredPart or hit:IsDescendantOf(ignoredPart.Parent) then
                return true
            end
        end
    end
    
    return false
end

local randomChoices = {}
local lastTargetPlayer = nil

local function GetAimPart(character, playerName)
    if aimMode == "Head" then
        local part = character:FindFirstChild("Head")
        return part, "Head"
    elseif aimMode == "Body" then
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if humanoidRootPart then
            return humanoidRootPart, "Body"
        end
        
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        if torso then
            return torso, "Body"
        end
        
        local head = character:FindFirstChild("Head")
        return head, "Body(Head)"
    else
        if not randomChoices[playerName] then
            local randomChance = math.random(1, 100)
            
            if randomChance <= 50 then
                randomChoices[playerName] = "Head"
            else
                randomChoices[playerName] = "Body"
            end
        end
        
        local choice = randomChoices[playerName]
        
        if choice == "Head" then
            local part = character:FindFirstChild("Head")
            return part, "Head"
        else
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart then
                return humanoidRootPart, "Body"
            end
            
            local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
            if torso then
                return torso, "Body"
            end
            
            local head = character:FindFirstChild("Head")
            return head, "Body(Head)"
        end
    end
end

local function UpdateColor()
    local color = Color3.new(currentColor.R, currentColor.G, currentColor.B)
    GUI.CircleStroke.Color = color
    
    GUI.RGBControls.R.Value.Text = tostring(math.floor(currentColor.R * 255))
    GUI.RGBControls.G.Value.Text = tostring(math.floor(currentColor.G * 255))
    GUI.RGBControls.B.Value.Text = tostring(math.floor(currentColor.B * 255))
    
    GUI.RGBControls.R.Fill.Size = UDim2.new(currentColor.R, 0, 1, 0)
    GUI.RGBControls.G.Fill.Size = UDim2.new(currentColor.G, 0, 1, 0)
    GUI.RGBControls.B.Fill.Size = UDim2.new(currentColor.B, 0, 1, 0)
end

local function UpdateFOVCircle()
    GUI.FOVCircle.Size = UDim2.new(0, currentFOVSize * 2, 0, currentFOVSize * 2)
    GUI.FOVCircle.Position = UDim2.new(0.5, -currentFOVSize, 0.5, -currentFOVSize)
    GUI.FOVSizeLabel.Text = "FOV Size: " .. currentFOVSize
end

local function UpdateKeyDisplay()
    GUI.CurrentKeyLabel.Text = GetKeyName(Keybinds.ToggleGUI)
end

local function UpdateAimKeyDisplay()
    GUI.UpdateAimKeyDisplay(GetKeyName(Keybinds.ToggleAimbot), holdMode)
end

local function UpdateSmoothnessDisplay()
    GUI.UpdateSmoothnessValue(smoothnessValue)
end

local function UpdateHumanizerDisplay()
    GUI.UpdateShakeValue(shakeAmount)
    GUI.UpdateJitterValue(jitterAmount)
end

local function UpdatePriorityDisplay()
    GUI.UpdateDistancePriority(distancePriority)
    GUI.UpdateHealthPriority(healthPriority)
    GUI.UpdateAnglePriority(anglePriority)
    GUI.UpdatePriorityPreset(currentPriorityPreset)
    
    local total = distancePriority + healthPriority + anglePriority
    if total > 100 then
        local scale = 100 / total
        distancePriority = math.floor(distancePriority * scale)
        healthPriority = math.floor(healthPriority * scale)
        anglePriority = 100 - distancePriority - healthPriority
        
        GUI.UpdateDistancePriority(distancePriority)
        GUI.UpdateHealthPriority(healthPriority)
        GUI.UpdateAnglePriority(anglePriority)
    end
end

local function UpdateESPColor()
    local color = espColor
    GUI.UpdateESPColor(color)
end

local function UpdateESPTransparency()
    GUI.UpdateFillTransparency(espFillTransparency)
    GUI.UpdateOutlineTransparency(espOutlineTransparency)
end

UpdateColor()
UpdateFOVCircle()
UpdateKeyDisplay()
UpdateAimKeyDisplay()
UpdateSmoothnessDisplay()
UpdateHumanizerDisplay()
UpdatePriorityDisplay()
UpdateESPColor()
UpdateESPTransparency()
GUI.UpdateAimMode(holdMode)
GUI.UpdateFOVStatus(fovEnabled)
GUI.UpdateTeamCheckStatus(teamCheckEnabled)
GUI.UpdateWallCheckStatus(wallCheckEnabled)
GUI.UpdateSmoothnessStatus(smoothnessEnabled)
GUI.UpdateHumanizerStatus(humanizerEnabled)
GUI.UpdatePriorityStatus(targetPriorityEnabled)
GUI.UpdateESPStatus(espEnabled)
GUI.UpdateESPTeamCheckStatus(espTeamCheck)
GUI.UpdateAimPart(aimMode)
GUI.UpdateStatus(aimbotEnabled)

local function SetupRGBSlider(slider, valueBox, colorChannel)
    local dragging = false
    
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    slider.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local relativeX = (input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
            currentColor[colorChannel] = math.clamp(relativeX, 0, 1)
            UpdateColor()
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    valueBox.FocusLost:Connect(function(enterPressed)
        local num = tonumber(valueBox.Text)
        if num then
            num = math.clamp(num, 0, 255)
            currentColor[colorChannel] = num/255
            UpdateColor()
        else
            valueBox.Text = tostring(math.floor(currentColor[colorChannel] * 255))
        end
    end)
end

local function SetupESPRGBSlider(slider, valueBox, colorChannel)
    local dragging = false
    
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    slider.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local relativeX = (input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
            local colorValue = math.clamp(relativeX, 0, 1)
            
            if colorChannel == "R" then
                espColor = Color3.new(colorValue, espColor.G, espColor.B)
            elseif colorChannel == "G" then
                espColor = Color3.new(espColor.R, colorValue, espColor.B)
            elseif colorChannel == "B" then
                espColor = Color3.new(espColor.R, espColor.G, colorValue)
            end
            
            UpdateESPColor()
            updateAllESP()
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    valueBox.FocusLost:Connect(function(enterPressed)
        local num = tonumber(valueBox.Text)
        if num then
            num = math.clamp(num, 0, 255)
            local colorValue = num/255
            
            if colorChannel == "R" then
                espColor = Color3.new(colorValue, espColor.G, espColor.B)
            elseif colorChannel == "G" then
                espColor = Color3.new(espColor.R, colorValue, espColor.B)
            elseif colorChannel == "B" then
                espColor = Color3.new(espColor.R, espColor.G, colorValue)
            end
            
            UpdateESPColor()
            updateAllESP()
        else
            if colorChannel == "R" then
                valueBox.Text = tostring(math.floor(espColor.R * 255))
            elseif colorChannel == "G" then
                valueBox.Text = tostring(math.floor(espColor.G * 255))
            elseif colorChannel == "B" then
                valueBox.Text = tostring(math.floor(espColor.B * 255))
            end
        end
    end)
end

local function SetupHumanizerSlider(slider, fill, valueLabel, updateCallback, maxValue)
    local dragging = false
    
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    slider.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local relativeX = (input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
            local value = math.clamp(relativeX, 0, maxValue or 1)
            updateCallback(value)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local function SetupPrioritySlider(slider, fill, valueLabel, updateCallback)
    local dragging = false
    
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    slider.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local relativeX = (input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
            local value = math.clamp(math.floor(relativeX * 100), 0, 100)
            updateCallback(value)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local function SetupESPTransparencySlider(slider, fill, valueLabel, isFill)
    local dragging = false
    
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    slider.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local relativeX = (input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
            local value = math.clamp(relativeX, 0, 1)
            
            if isFill then
                espFillTransparency = value
                GUI.UpdateFillTransparency(value)
            else
                espOutlineTransparency = value
                GUI.UpdateOutlineTransparency(value)
            end
            
            updateAllESP()
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

SetupRGBSlider(GUI.RGBControls.R.Slider, GUI.RGBControls.R.Value, "R")
SetupRGBSlider(GUI.RGBControls.G.Slider, GUI.RGBControls.G.Value, "G")
SetupRGBSlider(GUI.RGBControls.B.Slider, GUI.RGBControls.B.Value, "B")

SetupESPRGBSlider(GUI.ESPRGBControls.R.Slider, GUI.ESPRGBControls.R.Value, "R")
SetupESPRGBSlider(GUI.ESPRGBControls.G.Slider, GUI.ESPRGBControls.G.Value, "G")
SetupESPRGBSlider(GUI.ESPRGBControls.B.Slider, GUI.ESPRGBControls.B.Value, "B")

local function SetupSmoothnessSlider()
    local dragging = false
    
    GUI.SmoothnessSlider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    GUI.SmoothnessSlider.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local relativeX = (input.Position.X - GUI.SmoothnessSlider.AbsolutePosition.X) / GUI.SmoothnessSlider.AbsoluteSize.X
            smoothnessValue = math.clamp(relativeX, 0.05, 1.0)
            UpdateSmoothnessDisplay()
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

SetupSmoothnessSlider()

SetupHumanizerSlider(GUI.ShakeSlider, GUI.ShakeFill, GUI.ShakeValueLabel,
    function(value)
        shakeAmount = value
        UpdateHumanizerDisplay()
    end)

SetupHumanizerSlider(GUI.JitterSlider, GUI.JitterFill, GUI.JitterValueLabel,
    function(value)
        jitterAmount = value
        UpdateHumanizerDisplay()
    end)

SetupPrioritySlider(GUI.DistancePrioritySlider, GUI.DistancePriorityFill, GUI.DistancePriorityValueLabel, 
    function(value)
        distancePriority = value
        UpdatePriorityDisplay()
    end)

SetupPrioritySlider(GUI.HealthPrioritySlider, GUI.HealthPriorityFill, GUI.HealthPriorityValueLabel,
    function(value)
        healthPriority = value
        UpdatePriorityDisplay()
    end)

SetupPrioritySlider(GUI.AnglePrioritySlider, GUI.AnglePriorityFill, GUI.AnglePriorityValueLabel,
    function(value)
        anglePriority = value
        UpdatePriorityDisplay()
    end)

SetupESPTransparencySlider(GUI.FillTransparencySlider, GUI.FillTransparencyFill, GUI.FillTransparencyValue, true)
SetupESPTransparencySlider(GUI.OutlineTransparencySlider, GUI.OutlineTransparencyFill, GUI.OutlineTransparencyValue, false)

GUI.HeadButton.MouseButton1Click:Connect(function()
    aimMode = "Head"
    GUI.UpdateAimPart(aimMode)
end)

GUI.BodyButton.MouseButton1Click:Connect(function()
    aimMode = "Body"
    GUI.UpdateAimPart(aimMode)
end)

GUI.RandomButton.MouseButton1Click:Connect(function()
    aimMode = "Random"
    randomChoices = {}
    GUI.UpdateAimPart(aimMode)
end)

GUI.TeamCheckButton.MouseButton1Click:Connect(function()
    teamCheckEnabled = not teamCheckEnabled
    GUI.UpdateTeamCheckStatus(teamCheckEnabled)
end)

GUI.WallCheckButton.MouseButton1Click:Connect(function()
    wallCheckEnabled = not wallCheckEnabled
    GUI.UpdateWallCheckStatus(wallCheckEnabled)
end)

GUI.SmoothnessButton.MouseButton1Click:Connect(function()
    smoothnessEnabled = not smoothnessEnabled
    GUI.UpdateSmoothnessStatus(smoothnessEnabled)
end)

GUI.SlowButton.MouseButton1Click:Connect(function()
    smoothnessValue = 0.1
    UpdateSmoothnessDisplay()
end)

GUI.MediumButton.MouseButton1Click:Connect(function()
    smoothnessValue = 0.3
    UpdateSmoothnessDisplay()
end)

GUI.FastButton.MouseButton1Click:Connect(function()
    smoothnessValue = 0.7
    UpdateSmoothnessDisplay()
end)

GUI.ToggleFOVButton.MouseButton1Click:Connect(function()
    fovEnabled = not fovEnabled
    GUI.UpdateFOVStatus(fovEnabled)
end)

GUI.IncreaseFOVButton.MouseButton1Click:Connect(function()
    currentFOVSize = math.min(250, currentFOVSize + 10)
    UpdateFOVCircle()
end)

GUI.DecreaseFOVButton.MouseButton1Click:Connect(function()
    currentFOVSize = math.max(50, currentFOVSize - 10)
    UpdateFOVCircle()
end)

GUI.HideButton.MouseButton1Click:Connect(function()
    local UIScale = GUI.MainFrame:FindFirstChildOfClass("UIScale")
    if UIScale then
        local CloseTween = TweenService:Create(UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0})
        CloseTween:Play()
        task.wait(0.3)
        GUI.MainFrame.Visible = false
        UIScale.Scale = 1
    else
        GUI.MainFrame.Visible = false
    end
end)

local function ToggleGUI()
    if GUI.MainFrame.Visible then
        local UIScale = GUI.MainFrame:FindFirstChildOfClass("UIScale")
        if UIScale then
            local CloseTween = TweenService:Create(UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0})
            CloseTween:Play()
            task.wait(0.3)
            GUI.MainFrame.Visible = false
            UIScale.Scale = 1
        else
            GUI.MainFrame.Visible = false
        end
    else
        GUI.MainFrame.Visible = true
        local UIScale = Instance.new("UIScale")
        UIScale.Parent = GUI.MainFrame
        UIScale.Scale = 0
        local OpenTween = TweenService:Create(UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1})
        OpenTween:Play()
    end
end

GUI.AimModeButton.MouseButton1Click:Connect(function()
    holdMode = not holdMode
    GUI.UpdateAimMode(holdMode)
    UpdateAimKeyDisplay()
end)

GUI.ChangeKeyButton.MouseButton1Click:Connect(function()
    if WaitingForKey then return end
    
    WaitingForKey = true
    local originalText = GUI.ChangeKeyButton.Text
    GUI.ChangeKeyButton.Text = "PRESS KEY..."
    GUI.ChangeKeyButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    GUI.ChangeKeyButton.TextColor3 = Color3.fromRGB(10, 10, 10)
    
    local connection
    connection = UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Keyboard then
            WaitingForKey = false
            Keybinds.ToggleGUI = input.KeyCode
            UpdateKeyDisplay()
            GUI.ChangeKeyButton.Text = originalText
            GUI.ChangeKeyButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            GUI.ChangeKeyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            connection:Disconnect()
        end
    end)
    
    task.delay(5, function()
        if WaitingForKey then
            WaitingForKey = false
            GUI.ChangeKeyButton.Text = originalText
            GUI.ChangeKeyButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            GUI.ChangeKeyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            if connection then
                connection:Disconnect()
            end
        end
    end)
end)

GUI.ChangeAimKeyButton.MouseButton1Click:Connect(function()
    if WaitingForAimKey then return end
    
    WaitingForAimKey = true
    local originalText = GUI.ChangeAimKeyButton.Text
    GUI.ChangeAimKeyButton.Text = "PRESS KEY/MOUSE..."
    GUI.ChangeAimKeyButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    GUI.ChangeAimKeyButton.TextColor3 = Color3.fromRGB(10, 10, 10)
    
    local connection
    connection = UserInputService.InputBegan:Connect(function(input)
        WaitingForAimKey = false
        GUI.ChangeAimKeyButton.Text = originalText
        GUI.ChangeAimKeyButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
        GUI.ChangeAimKeyButton.TextColor3 = Color3.fromRGB(255, 200, 50)
        
        if input.UserInputType == Enum.UserInputType.Keyboard then
            Keybinds.ToggleAimbot = input.KeyCode
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            Keybinds.ToggleAimbot = "MouseButton1"
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
            Keybinds.ToggleAimbot = "MouseButton2"
        elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
            Keybinds.ToggleAimbot = "MouseButton3"
        end
        
        UpdateAimKeyDisplay()
        connection:Disconnect()
    end)
    
    task.delay(5, function()
        if WaitingForAimKey then
            WaitingForAimKey = false
            GUI.ChangeAimKeyButton.Text = originalText
            GUI.ChangeAimKeyButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            GUI.ChangeAimKeyButton.TextColor3 = Color3.fromRGB(255, 200, 50)
            if connection then
                connection:Disconnect()
            end
        end
    end)
end)

GUI.ToggleHumanizerButton.MouseButton1Click:Connect(function()
    humanizerEnabled = not humanizerEnabled
    GUI.UpdateHumanizerStatus(humanizerEnabled)
end)

GUI.TogglePriorityButton.MouseButton1Click:Connect(function()
    targetPriorityEnabled = not targetPriorityEnabled
    GUI.UpdatePriorityStatus(targetPriorityEnabled)
end)

GUI.BalancedButton.MouseButton1Click:Connect(function()
    distancePriority = 50
    healthPriority = 30
    anglePriority = 20
    currentPriorityPreset = "Balanced"
    UpdatePriorityDisplay()
end)

GUI.AggressiveButton.MouseButton1Click:Connect(function()
    distancePriority = 20
    healthPriority = 70
    anglePriority = 10
    currentPriorityPreset = "Aggressive"
    UpdatePriorityDisplay()
end)

GUI.DefensiveButton.MouseButton1Click:Connect(function()
    distancePriority = 70
    healthPriority = 10
    anglePriority = 20
    currentPriorityPreset = "Defensive"
    UpdatePriorityDisplay()
end)

GUI.ToggleESPButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    GUI.UpdateESPStatus(espEnabled)
    updateAllESP()
end)

GUI.ESPTeamCheckButton.MouseButton1Click:Connect(function()
    espTeamCheck = not espTeamCheck
    GUI.UpdateESPTeamCheckStatus(espTeamCheck)
    updateAllESP()
end)

local dragging = false
local dragInput, dragStart, startPos

GUI.TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = GUI.MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

GUI.TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        GUI.MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                         startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local function CalculateTargetScore(targetData, cameraPosition)
    local totalScore = 0
    
    local distance = (targetData.AimPart.Position - cameraPosition).Magnitude
    local maxDistance = 100
    local distanceScore = math.max(0, 1 - (distance / maxDistance))
    
    local healthScore = 0
    if targetData.Player.Character then
        local humanoid = targetData.Player.Character:FindFirstChild("Humanoid")
        if humanoid then
            healthScore = 1 - (humanoid.Health / humanoid.MaxHealth)
        end
    end
    
    local mousePos = Vector2.new(mouse.X, mouse.Y)
    local screenPoint = camera:WorldToViewportPoint(targetData.AimPart.Position)
    local targetPos = Vector2.new(screenPoint.X, screenPoint.Y)
    local angleDistance = (mousePos - targetPos).Magnitude
    local angleScore = math.max(0, 1 - (angleDistance / currentFOVSize))
    
    totalScore = (distanceScore * (distancePriority / 100)) +
                 (healthScore * (healthPriority / 100)) +
                 (angleScore * (anglePriority / 100))
    
    return totalScore, distanceScore, healthScore, angleScore
end

local function ApplyHumanizer(targetPosition, deltaTime)
    if not humanizerEnabled then
        return targetPosition
    end
    
    local humanizedPosition = targetPosition
    
    local currentTime = tick()
    if currentTime - lastShakeTime > shakeInterval then
        lastShakeTime = currentTime
        
        local shakeX = (math.random() * 2 - 1) * shakeAmount * 0.5
        local shakeY = (math.random() * 2 - 1) * shakeAmount * 0.5
        local shakeZ = (math.random() * 2 - 1) * shakeAmount * 0.5
        
        humanizedPosition = humanizedPosition + Vector3.new(shakeX, shakeY, shakeZ)
    end
    
    if jitterAmount > 0 then
        local time = tick() * jitterSpeed
        jitterOffset = Vector3.new(
            math.sin(time) * jitterAmount * 0.3,
            math.cos(time * 0.7) * jitterAmount * 0.3,
            math.sin(time * 1.3) * jitterAmount * 0.3
        )
        humanizedPosition = humanizedPosition + jitterOffset
    end
    
    return humanizedPosition
end

local function getClosestPlayer()
    local bestTarget = nil
    local bestScore = -1
    local wallBlocked = false
    
    local cameraPosition = camera.CFrame.Position
    local mousePos = Vector2.new(mouse.X, mouse.Y)
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character then
            if teamCheckEnabled then
                if IsSameTeam(otherPlayer) then
                    continue
                end
            end
            
            local humanoid = otherPlayer.Character:FindFirstChild("Humanoid")
            local aimPartInstance, partType = GetAimPart(otherPlayer.Character, otherPlayer.Name)
            
            if humanoid and humanoid.Health > 0 and aimPartInstance then
                local screenPoint, onScreen = camera:WorldToViewportPoint(aimPartInstance.Position)
                
                if onScreen then
                    local targetPos = Vector2.new(screenPoint.X, screenPoint.Y)
                    local distance = (mousePos - targetPos).Magnitude
                    
                    if not fovEnabled or distance < currentFOVSize then
                        local isVisible = true
                        if wallCheckEnabled then
                            isVisible = IsVisible(aimPartInstance.Position, otherPlayer.Character:GetDescendants())
                            if not isVisible then
                                wallBlocked = true
                            else
                                wallBlocked = false
                            end
                        end
                        
                        if wallCheckEnabled and not isVisible then
                            continue
                        end
                        
                        if targetPriorityEnabled then
                            local score, distScore, healthScore, angleScore = CalculateTargetScore({
                                Player = otherPlayer,
                                AimPart = aimPartInstance,
                                PartType = partType,
                                PlayerName = otherPlayer.Name,
                                WallBlocked = wallBlocked
                            }, cameraPosition)
                            
                            if score > bestScore then
                                bestScore = score
                                bestTarget = {
                                    Player = otherPlayer,
                                    AimPart = aimPartInstance,
                                    PartType = partType,
                                    PlayerName = otherPlayer.Name,
                                    WallBlocked = wallBlocked,
                                    Score = score,
                                    DistanceScore = distScore,
                                    HealthScore = healthScore,
                                    AngleScore = angleScore
                                }
                            end
                        else
                            if distance < (bestScore == -1 and currentFOVSize or bestScore) then
                                bestScore = distance
                                bestTarget = {
                                    Player = otherPlayer,
                                    AimPart = aimPartInstance,
                                    PartType = partType,
                                    PlayerName = otherPlayer.Name,
                                    WallBlocked = wallBlocked
                                }
                            end
                        end
                    end
                end
            end
        end
    end
    
    if bestTarget then
        lastTargetPlayer = bestTarget.PlayerName
    else
        lastTargetPlayer = nil
    end
    
    return bestTarget
end

GUI.ToggleButton.MouseButton1Click:Connect(function()
    if not holdMode then
        aimbotEnabled = not aimbotEnabled
        GUI.UpdateStatus(aimbotEnabled)
    end
end)

local aimKeyPressed = false

UserInputService.InputBegan:Connect(function(input)
    if holdMode then
        if typeof(Keybinds.ToggleAimbot) == "EnumItem" then
            if input.KeyCode == Keybinds.ToggleAimbot then
                aimKeyPressed = true
                aimbotEnabled = true
                GUI.UpdateStatus(true)
            end
        else
            if Keybinds.ToggleAimbot == "MouseButton1" and input.UserInputType == Enum.UserInputType.MouseButton1 then
                aimKeyPressed = true
                aimbotEnabled = true
                GUI.UpdateStatus(true)
            elseif Keybinds.ToggleAimbot == "MouseButton2" and input.UserInputType == Enum.UserInputType.MouseButton2 then
                aimKeyPressed = true
                aimbotEnabled = true
                GUI.UpdateStatus(true)
            elseif Keybinds.ToggleAimbot == "MouseButton3" and input.UserInputType == Enum.UserInputType.MouseButton3 then
                aimKeyPressed = true
                aimbotEnabled = true
                GUI.UpdateStatus(true)
            end
        end
    else
        if typeof(Keybinds.ToggleAimbot) == "EnumItem" then
            if input.KeyCode == Keybinds.ToggleAimbot then
                aimbotEnabled = not aimbotEnabled
                GUI.UpdateStatus(aimbotEnabled)
            end
        else
            if Keybinds.ToggleAimbot == "MouseButton1" and input.UserInputType == Enum.UserInputType.MouseButton1 then
                aimbotEnabled = not aimbotEnabled
                GUI.UpdateStatus(aimbotEnabled)
            elseif Keybinds.ToggleAimbot == "MouseButton2" and input.UserInputType == Enum.UserInputType.MouseButton2 then
                aimbotEnabled = not aimbotEnabled
                GUI.UpdateStatus(aimbotEnabled)
            elseif Keybinds.ToggleAimbot == "MouseButton3" and input.UserInputType == Enum.UserInputType.MouseButton3 then
                aimbotEnabled = not aimbotEnabled
                GUI.UpdateStatus(aimbotEnabled)
            end
        end
    end
    
    if input.KeyCode == Keybinds.ToggleGUI then
        ToggleGUI()
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if holdMode and aimKeyPressed then
        if typeof(Keybinds.ToggleAimbot) == "EnumItem" then
            if input.KeyCode == Keybinds.ToggleAimbot then
                aimKeyPressed = false
                aimbotEnabled = false
                GUI.UpdateStatus(false)
            end
        else
            if Keybinds.ToggleAimbot == "MouseButton1" and input.UserInputType == Enum.UserInputType.MouseButton1 then
                aimKeyPressed = false
                aimbotEnabled = false
                GUI.UpdateStatus(false)
            elseif Keybinds.ToggleAimbot == "MouseButton2" and input.UserInputType == Enum.UserInputType.MouseButton2 then
                aimKeyPressed = false
                aimbotEnabled = false
                GUI.UpdateStatus(false)
            elseif Keybinds.ToggleAimbot == "MouseButton3" and input.UserInputType == Enum.UserInputType.MouseButton3 then
                aimKeyPressed = false
                aimbotEnabled = false
                GUI.UpdateStatus(false)
            end
        end
    end
end)

local lastTime = tick()
RunService.RenderStepped:Connect(function()
    if aimbotEnabled and player.Character then
        local targetData = getClosestPlayer()
        
        if targetData then
            local currentCFrame = camera.CFrame
            local targetPosition = targetData.AimPart.Position
            
            local deltaTime = tick() - lastTime
            lastTime = tick()
            
            if humanizerEnabled then
                targetPosition = ApplyHumanizer(targetPosition, deltaTime)
            end
            
            local direction = (targetPosition - currentCFrame.Position).Unit
            local targetCFrame = CFrame.lookAt(currentCFrame.Position, currentCFrame.Position + direction)
            
            if smoothnessEnabled then
                local smoothnessFactor = smoothnessValue
                camera.CFrame = currentCFrame:Lerp(targetCFrame, smoothnessFactor)
            else
                camera.CFrame = currentCFrame:Lerp(targetCFrame, 0.3)
            end
            
            local partInfo = targetData.PartType
            if aimMode == "Random" then
                local choice = randomChoices[targetData.PlayerName] or "Unknown"
                partInfo = "Random → " .. targetData.PartType .. " (" .. choice .. ")"
            end
            
            if targetPriorityEnabled and targetData.Score then
                partInfo = partInfo .. " | " .. string.format("Score:%.1f", targetData.Score)
            end
            
            if humanizerEnabled then
                partInfo = partInfo .. " | Humanized"
            end
            
            GUI.UpdateStatus(true, targetData.Player.Name, partInfo, targetData.WallBlocked)
        else
            GUI.UpdateStatus(aimbotEnabled)
        end
    end
end)
