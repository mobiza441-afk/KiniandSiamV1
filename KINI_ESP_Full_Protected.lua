--==================================================
-- KINI ESP FULL VERSION
-- Roblox Studio LocalScript
-- PART 1/2 + PART 2/2 COMBINED
-- Player ESP + Item ESP
-- ไม่มี Zombie ESP
--==================================================

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--==================================================
-- CONFIG
--==================================================

local CONFIG = {
    PlayerDistance = 3000,
    ItemDistance = 500,
    UpdateRate = 0.15,
}

local State = {
    Closed = false,
    Minimized = false,
    BoxESP = true,
    HighlightESP = true,
    HealthESP = true,
    DistanceESP = true,
    ItemESP = true,
    ItemHighlight = false,
}

--==================================================
-- STORAGE / CLEANUP
--==================================================

local Connections = {}
local PlayerObjects = {}
local ItemObjects = {}
local cleanup

local function trackConnection(connection)
    table.insert(Connections, connection)
    return connection
end

local function disconnectAll()
    for _, connection in ipairs(Connections) do
        if connection and connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(Connections)
end

local function safeDestroy(object)
    if object then
        pcall(function()
            object:Destroy()
        end)
    end
end

--==================================================
-- GUI ROOT (Protected)
--==================================================

local function getProtectedParent()
    -- ลองใช้ gethui() ก่อน (รองรับหลาย executor)
    local success, hui = pcall(function()
        return gethui()
    end)
    if success and hui then
        return hui
    end

    -- ลองใช้ syn.protectgui (Synapse X)
    local success2, synProtect = pcall(function()
        return syn and syn.protectgui
    end)

    local ScreenGuiTemp = Instance.new("ScreenGui")
    ScreenGuiTemp.Name = "KINI_ESP"

    if success2 and synProtect then
        pcall(function()
            syn.protectgui(ScreenGuiTemp)
        end)
    end

    return ScreenGuiTemp, true
end

local ScreenGui, preCreated = getProtectedParent()
ScreenGui.Name = "KINI_ESP"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if not preCreated then
    ScreenGui.Parent = PlayerGui
end

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(300, 390)
Main.Position = UDim2.new(0.5, -150, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(20, 22, 29)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(65, 125, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(30, 34, 45)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.fromOffset(12, 0)
Title.BackgroundTransparency = 1
Title.Text = "KINI ESP"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 17
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local MinButton = Instance.new("TextButton")
MinButton.Size = UDim2.fromOffset(35, 30)
MinButton.Position = UDim2.new(1, -78, 0, 7)
MinButton.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
MinButton.Text = "—"
MinButton.TextColor3 = Color3.new(1, 1, 1)
MinButton.TextSize = 18
MinButton.Font = Enum.Font.GothamBold
MinButton.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 7)
MinCorner.Parent = MinButton

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.fromOffset(35, 30)
CloseButton.Position = UDim2.new(1, -39, 0, 7)
CloseButton.BackgroundColor3 = Color3.fromRGB(190, 55, 65)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.new(1, 1, 1)
CloseButton.TextSize = 15
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 7)
CloseCorner.Parent = CloseButton

-- CONTENT
local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Position = UDim2.fromOffset(0, 50)
Content.Size = UDim2.new(1, 0, 1, -55)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = Color3.fromRGB(80, 130, 255)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.fromOffset(0, 0)
Content.Parent = Main

local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 5)
Padding.PaddingBottom = UDim.new(0, 10)
Padding.PaddingLeft = UDim.new(0, 10)
Padding.PaddingRight = UDim.new(0, 10)
Padding.Parent = Content

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 7)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = Content

-- UI HELPERS
local function createSection(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 28)
    label.BackgroundColor3 = Color3.fromRGB(35, 42, 58)
    label.Text = "  " .. text
    label.TextColor3 = Color3.fromRGB(120, 165, 255)
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = Content

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = label
    return label
end

local function createToggle(text, stateName)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 35)
    button.BackgroundColor3 = Color3.fromRGB(38, 42, 53)
    button.Text = ""
    button.AutoButtonColor = false
    button.Parent = Content

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -65, 1, 0)
    label.Position = UDim2.fromOffset(10, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(235, 235, 240)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = button

    local switch = Instance.new("Frame")
    switch.Size = UDim2.fromOffset(43, 22)
    switch.Position = UDim2.new(1, -52, 0.5, -11)
    switch.BackgroundColor3 = Color3.fromRGB(75, 80, 90)
    switch.Parent = button

    local switchCorner = Instance.new("UICorner")
    switchCorner.CornerRadius = UDim.new(1, 0)
    switchCorner.Parent = switch

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(16, 16)
    dot.Position = UDim2.fromOffset(3, 3)
    dot.BackgroundColor3 = Color3.new(1, 1, 1)
    dot.Parent = switch

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    local function refresh()
        if State[stateName] then
            switch.BackgroundColor3 = Color3.fromRGB(55, 140, 255)
            dot.Position = UDim2.new(1, -19, 0, 3)
        else
            switch.BackgroundColor3 = Color3.fromRGB(75, 80, 90)
            dot.Position = UDim2.fromOffset(3, 3)
        end
    end

    button.Activated:Connect(function()
        State[stateName] = not State[stateName]
        refresh()
    end)

    refresh()
    return button
end

local function createSlider(text, configName, minValue, maxValue)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 55)
    holder.BackgroundColor3 = Color3.fromRGB(38, 42, 53)
    holder.Parent = Content

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = holder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 25)
    label.Position = UDim2.fromOffset(10, 2)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.fromOffset(10, 37)
    bar.BackgroundColor3 = Color3.fromRGB(70, 75, 90)
    bar.Parent = holder

    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = bar

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(70, 135, 255)
    fill.Parent = bar

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local dragging = false

    local function refresh()
        local value = CONFIG[configName]
        local percent = (value - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(percent, 0, 1, 0)
        label.Text = text .. " : " .. value .. " M"
    end

    local function update(x)
        local width = bar.AbsoluteSize.X
        if width <= 0 then return end

        local percent = math.clamp(
            (x - bar.AbsolutePosition.X) / width,
            0,
            1
        )

        CONFIG[configName] = math.floor(
            minValue + (maxValue - minValue) * percent
        )
        refresh()
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            update(input.Position.X)
        end
    end))

    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    refresh()
    return holder
end

-- SETTINGS
createSection("ระบบผู้เล่น")
createToggle("กรอบสี่เหลี่ยมผู้เล่น", "BoxESP")
createToggle("Highlight ผู้เล่น", "HighlightESP")
createToggle("หลอดเลือดข้างตัว", "HealthESP")
createToggle("แสดงระยะใต้เท้า", "DistanceESP")
createSlider("ระยะมองผู้เล่น", "PlayerDistance", 0, 3000)

createSection("ระบบไอเท็ม")
createToggle("แสดงชื่อไอเท็ม", "ItemESP")
createToggle("Highlight ไอเท็ม", "ItemHighlight")
createSlider("ระยะมองไอเท็ม", "ItemDistance", 0, 500)

-- DRAG MAIN WINDOW
local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

trackConnection(UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

-- MINIMIZE CIRCLE
local MiniCircle = Instance.new("TextButton")
MiniCircle.Name = "KINI_Mini"
MiniCircle.Size = UDim2.fromOffset(55, 55)
MiniCircle.Position = UDim2.new(0, 20, 0.5, 0)
MiniCircle.AnchorPoint = Vector2.new(0, 0.5)
MiniCircle.BackgroundColor3 = Color3.fromRGB(35, 95, 210)
MiniCircle.Text = "K"
MiniCircle.TextColor3 = Color3.new(1, 1, 1)
MiniCircle.TextSize = 22
MiniCircle.Font = Enum.Font.GothamBold
MiniCircle.Visible = false
MiniCircle.Parent = ScreenGui

local MiniCorner = Instance.new("UICorner")
MiniCorner.CornerRadius = UDim.new(1, 0)
MiniCorner.Parent = MiniCircle

local MiniStroke = Instance.new("UIStroke")
MiniStroke.Color = Color3.fromRGB(120, 175, 255)
MiniStroke.Thickness = 2
MiniStroke.Parent = MiniCircle

MinButton.Activated:Connect(function()
    State.Minimized = true
    Main.Visible = false
    MiniCircle.Visible = true
end)

MiniCircle.Activated:Connect(function()
    State.Minimized = false
    MiniCircle.Visible = false
    Main.Visible = true
end)

-- DRAG MINI CIRCLE
local miniDragging = false
local miniStart
local miniPosition

MiniCircle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        miniDragging = true
        miniStart = input.Position
        miniPosition = MiniCircle.Position
    end
end)

trackConnection(UserInputService.InputChanged:Connect(function(input)
    if miniDragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - miniStart
        MiniCircle.Position = UDim2.new(
            miniPosition.X.Scale,
            miniPosition.X.Offset + delta.X,
            miniPosition.Y.Scale,
            miniPosition.Y.Offset + delta.Y
        )
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        miniDragging = false
    end
end))

--==================================================
-- PART 2/2: PLAYER ESP + ITEM ESP
--==================================================

local function getDistance(position)
    local character = LocalPlayer.Character
    if not character then return math.huge end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return math.huge end

    return (root.Position - position).Magnitude
end

local function getCharacterRoot(character)
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart")
end

local function getCharacterHumanoid(character)
    if not character then return nil end
    return character:FindFirstChildOfClass("Humanoid")
end

-- ESP UI objects are children of ScreenGui and use viewport coordinates.
local function createPlayerObject(player, character)
    if not player or player == LocalPlayer or not character then return end

    if PlayerObjects[player] then
        safeDestroy(PlayerObjects[player].Container)
        safeDestroy(PlayerObjects[player].Highlight)
    end

    local container = Instance.new("Frame")
    container.Name = "PlayerESP_" .. player.Name
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.Visible = false
    container.Parent = ScreenGui

    local box = Instance.new("Frame")
    box.Name = "Box"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = container

    local boxStroke = Instance.new("UIStroke")
    boxStroke.Color = Color3.fromRGB(50, 230, 120)
    boxStroke.Thickness = 1.5
    boxStroke.Parent = box

    local healthBackground = Instance.new("Frame")
    healthBackground.Name = "HealthBackground"
    healthBackground.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    healthBackground.BorderSizePixel = 0
    healthBackground.Parent = container

    local healthFill = Instance.new("Frame")
    healthFill.Name = "HealthFill"
    healthFill.AnchorPoint = Vector2.new(0, 1)
    healthFill.Position = UDim2.fromScale(0, 1)
    healthFill.Size = UDim2.fromScale(1, 1)
    healthFill.BackgroundColor3 = Color3.fromRGB(50, 230, 90)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthBackground

    local distanceText = Instance.new("TextLabel")
    distanceText.Name = "Distance"
    distanceText.Size = UDim2.fromOffset(100, 18)
    distanceText.BackgroundTransparency = 1
    distanceText.TextColor3 = Color3.new(1, 1, 1)
    distanceText.TextStrokeTransparency = 0
    distanceText.TextSize = 12
    distanceText.Font = Enum.Font.GothamBold
    distanceText.Parent = container

    local highlight = Instance.new("Highlight")
    highlight.Name = "PlayerHighlight"
    highlight.Adornee = character
    highlight.FillColor = Color3.fromRGB(40, 140, 255)
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.FillTransparency = 0.65
    highlight.OutlineTransparency = 0
    highlight.Enabled = false
    highlight.Parent = Workspace

    PlayerObjects[player] = {
        Character = character,
        Container = container,
        Box = box,
        HealthBackground = healthBackground,
        HealthFill = healthFill,
        DistanceText = distanceText,
        Highlight = highlight,
    }
end

local function removeCharacter(character)
    for player, object in pairs(PlayerObjects) do
        if object.Character == character then
            safeDestroy(object.Container)
            safeDestroy(object.Highlight)
            PlayerObjects[player] = nil
        end
    end
end

-- Calculate a tight screen rectangle from the character model's 3D bounds.
local function getScreenBounds(character)
    local success, cframe, size = pcall(function()
        return character:GetBoundingBox()
    end)
    if not success then return nil end

    local camera = Workspace.CurrentCamera
    if not camera then return nil end

    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge

    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local worldPoint = cframe:PointToWorldSpace(Vector3.new(
                    size.X * x / 2,
                    size.Y * y / 2,
                    size.Z * z / 2
                ))

                local screenPoint = camera:WorldToViewportPoint(worldPoint)
                if screenPoint.Z <= 0 then return nil end

                minX = math.min(minX, screenPoint.X)
                minY = math.min(minY, screenPoint.Y)
                maxX = math.max(maxX, screenPoint.X)
                maxY = math.max(maxY, screenPoint.Y)
            end
        end
    end

    return minX, minY, maxX, maxY
end

local function updatePlayerESP()
    for player, object in pairs(PlayerObjects) do
        local character = object.Character
        local humanoid = getCharacterHumanoid(character)
        local root = getCharacterRoot(character)

        if not character or not character.Parent
        or not humanoid or not root or humanoid.Health <= 0 then
            object.Container.Visible = false
            object.Highlight.Enabled = false
            continue
        end

        local distance = getDistance(root.Position)
        local inRange = distance <= CONFIG.PlayerDistance

        if not inRange then
            object.Container.Visible = false
            object.Highlight.Enabled = false
            continue
        end

        local minX, minY, maxX, maxY = getScreenBounds(character)
        if not minX then
            object.Container.Visible = false
            object.Highlight.Enabled = false
            continue
        end

        local width = maxX - minX
        local height = maxY - minY
        if width <= 0 or height <= 0 then
            object.Container.Visible = false
            object.Highlight.Enabled = false
            continue
        end

        object.Container.Visible =
            State.BoxESP or State.HealthESP or State.DistanceESP

        object.Container.Position = UDim2.fromOffset(minX, minY)
        object.Container.Size = UDim2.fromOffset(width, height)

        object.Box.Visible = State.BoxESP
        object.Box.Position = UDim2.fromOffset(0, 0)
        object.Box.Size = UDim2.fromOffset(width, height)

        object.HealthBackground.Visible = State.HealthESP
        object.HealthBackground.Position = UDim2.fromOffset(-5, 0)
        object.HealthBackground.Size = UDim2.fromOffset(3, height)

        local percent = math.clamp(
            humanoid.Health / math.max(humanoid.MaxHealth, 1),
            0,
            1
        )
        object.HealthFill.Size = UDim2.fromScale(1, percent)

        if percent > 0.6 then
            object.HealthFill.BackgroundColor3 = Color3.fromRGB(50, 230, 90)
        elseif percent > 0.3 then
            object.HealthFill.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
        else
            object.HealthFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        end

        object.DistanceText.Visible = State.DistanceESP
        object.DistanceText.Position = UDim2.fromOffset(width / 2 - 50, height + 2)
        object.DistanceText.Text = math.floor(distance + 0.5) .. " M"

        object.Highlight.Enabled = State.HighlightESP and inRange
        object.Highlight.Adornee = character
    end
end

-- PLAYER CONNECTIONS: Players service only; no NPC or zombie discovery.
local function addCharacter(character)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character == character then
            createPlayerObject(player, character)
            return
        end
    end
end

local function hookPlayer(player)
    if player == LocalPlayer then return end

    trackConnection(player.CharacterAdded:Connect(function(character)
        task.wait(0.1)
        if not State.Closed then addCharacter(character) end
    end))

    trackConnection(player.CharacterRemoving:Connect(function(character)
        removeCharacter(character)
    end))

    if player.Character then
        addCharacter(player.Character)
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    hookPlayer(player)
end

trackConnection(Players.PlayerAdded:Connect(hookPlayer))

trackConnection(Players.PlayerRemoving:Connect(function(player)
    local object = PlayerObjects[player]
    if object then
        safeDestroy(object.Container)
        safeDestroy(object.Highlight)
        PlayerObjects[player] = nil
    end
end))

-- ITEM HELPERS
local function getItemName(item)
    local displayName = item:FindFirstChild("DisplayName")
    if displayName and displayName:IsA("StringValue") then
        return displayName.Value
    end
    return item.Name
end

local function getItemPart(item)
    if item:IsA("BasePart") then return item end

    if item:IsA("Model") then
        return item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
    end

    if item:IsA("Tool") then
        return item:FindFirstChildWhichIsA("BasePart")
    end

    return item:FindFirstChildWhichIsA("BasePart", true)
end

local function createItemObject(item)
    if ItemObjects[item] then return end

    local part = getItemPart(item)
    if not part then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ItemESP"
    billboard.Adornee = part
    billboard.Size = UDim2.fromOffset(150, 25)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = false
    billboard.Parent = ScreenGui

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 220, 80)
    label.TextStrokeTransparency = 0
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.Text = getItemName(item)
    label.Parent = billboard

    local highlight = Instance.new("Highlight")
    highlight.Name = "ItemHighlight"
    highlight.Adornee = item
    highlight.FillColor = Color3.fromRGB(255, 190, 40)
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.FillTransparency = 0.7
    highlight.Enabled = false
    highlight.Parent = Workspace

    ItemObjects[item] = {
        Billboard = billboard,
        Label = label,
        Highlight = highlight,
    }
end

local function removeItemObject(item)
    local object = ItemObjects[item]
    if not object then return end

    safeDestroy(object.Billboard)
    safeDestroy(object.Highlight)
    ItemObjects[item] = nil
end

-- ITEM DISCOVERY: Workspace.DroppedItems direct children only.
local DroppedItems
local function scanItems()
    if not DroppedItems or not DroppedItems.Parent then
        DroppedItems = Workspace:FindFirstChild("DroppedItems")
    end
    if not DroppedItems then return end

    for _, item in ipairs(DroppedItems:GetChildren()) do
        if not ItemObjects[item] then
            createItemObject(item)
        end
    end

    for item in pairs(ItemObjects) do
        if not item.Parent then
            removeItemObject(item)
        end
    end
end

local function updateItemESP()
    for item, object in pairs(ItemObjects) do
        local part = getItemPart(item)
        if not part or not item.Parent then
            object.Billboard.Enabled = false
            object.Highlight.Enabled = false
            continue
        end

        local distance = getDistance(part.Position)
        local inRange = distance <= CONFIG.ItemDistance

        object.Billboard.Enabled = State.ItemESP and inRange
        object.Highlight.Enabled = State.ItemHighlight and inRange
        object.Label.Text = getItemName(item)
            .. " [" .. math.floor(distance + 0.5) .. " M]"

        if object.Billboard.Adornee ~= part then
            object.Billboard.Adornee = part
        end
        if object.Highlight.Adornee ~= item then
            object.Highlight.Adornee = item
        end
    end
end

-- MAIN LOOP
local scanTimer = 0
trackConnection(RunService.RenderStepped:Connect(function(deltaTime)
    if State.Closed then return end

    updatePlayerESP()
    updateItemESP()

    scanTimer += deltaTime
    if scanTimer >= CONFIG.UpdateRate then
        scanTimer = 0
        scanItems()
    end
end))

-- FINAL CLEANUP
cleanup = function()
    if State.Closed then return end
    State.Closed = true
    disconnectAll()

    for player, object in pairs(PlayerObjects) do
        safeDestroy(object.Container)
        safeDestroy(object.Highlight)
        PlayerObjects[player] = nil
    end

    for item, object in pairs(ItemObjects) do
        safeDestroy(object.Billboard)
        safeDestroy(object.Highlight)
        ItemObjects[item] = nil
    end

    safeDestroy(ScreenGui)
end

CloseButton.Activated:Connect(function()
    if cleanup then
        cleanup()
    else
        State.Closed = true
        disconnectAll()
        safeDestroy(ScreenGui)
    end
end)

trackConnection(ScreenGui.Destroying:Connect(function()
    if not State.Closed and cleanup then
        cleanup()
    end
end))

print("[KINI ESP] Loaded successfully")
print("[KINI ESP] Player ESP + Item ESP")
print("[KINI ESP] Zombie ESP disabled")
