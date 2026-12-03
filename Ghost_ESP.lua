--═══════════════════════════════════════════════════════════════
--  GHOST ESP  ·  วิเคราะห์จากโครงสร้างแมพ (Players + workspace.Zombies)
--  มองกรอบ / หลอดเลือดข้างตัว / ระยะห่าง / สูงสุด 3000M ปรับได้
--  Drawing API ลื่น · GUI protect (gethui / syn.protectgui)
--  Insert = เปิด/ปิด GUI  ·  "—" = พับเป็นวงกลม  ·  คลิกขวาวงกลม = ซ่อน
--═══════════════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local LocalPlayer      = Players.LocalPlayer
local Camera           = workspace.CurrentCamera

local Config = {
    Enabled      = true,
    ShowBox      = true,
    ShowHealth   = true,
    ShowName     = false,
    ShowDistance = true,
    TeamCheck    = true,
    ZombieESP    = false,     -- อิงจาก workspace.Zombies ในแมพนี้
    MaxDistance  = 3000,
    TextSize     = 13,
    ToggleKey    = Enum.KeyCode.Insert,
}

--───────────────────────── PROTECT GUI ─────────────────────────
local function protectGui(gui)
    if syn and syn.protectgui then
        pcall(function() syn.protectgui(gui) end)
        gui.Parent = game:GetService("CoreGui")
    elseif gethui then
        gui.Parent = gethui()
    else
        pcall(function() gui.Parent = game:GetService("CoreGui") end)
        if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
    end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GhostESP"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
protectGui(ScreenGui)

--───────────────────────── THEME ──────────────────────────
local C = {
    Bg        = Color3.fromRGB(12, 13, 12),
    Bg2       = Color3.fromRGB(17, 18, 17),
    Bg3       = Color3.fromRGB(25, 23, 24),
    Stroke    = Color3.fromRGB(58, 55, 56),
    Red       = Color3.fromRGB(176, 22, 22),
    RedBright = Color3.fromRGB(232, 38, 58),
    Text      = Color3.fromRGB(241, 241, 245),
    TextDim   = Color3.fromRGB(150, 150, 156),
    Gold      = Color3.fromRGB(192, 155, 112),
    Green     = Color3.fromRGB(120, 206, 128),
}

local function Round(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 5)
    c.Parent = parent
    return c
end
local function Stroke(parent, col, th, tr)
    local s = Instance.new("UIStroke")
    s.Color = col or C.Stroke
    s.Thickness = th or 1
    s.Transparency = tr or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

--───────────────────────── MAIN WINDOW (เล็ก) ──────────────────────────
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 430, 0, 250)
Main.Position = UDim2.new(0.5, -215, 0.5, -125)
Main.BackgroundColor3 = C.Bg
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Round(Main, 8)
Stroke(Main, C.Stroke, 1)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 26)
TopBar.BackgroundColor3 = C.Bg2
TopBar.BorderSizePixel = 0
TopBar.Parent = Main
Round(TopBar, 8)

local Accent = Instance.new("Frame")
Accent.Size = UDim2.new(1, 0, 0, 2)
Accent.BackgroundColor3 = C.Red
Accent.BorderSizePixel = 0
Accent.Parent = TopBar

local LogoDot = Instance.new("Frame")
LogoDot.Size = UDim2.new(0, 5, 0, 5)
LogoDot.Position = UDim2.new(0, 8, 0.5, -2)
LogoDot.BackgroundColor3 = C.RedBright
LogoDot.BorderSizePixel = 0
LogoDot.Parent = TopBar
Round(LogoDot, 3)

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(0, 200, 1, 0)
Logo.Position = UDim2.new(0, 20, 0, 0)
Logo.BackgroundTransparency = 1
Logo.Text = "GHOST  ESP"
Logo.TextColor3 = C.Text
Logo.TextSize = 14
Logo.Font = Enum.Font.Oswald
Logo.TextXAlignment = Enum.TextXAlignment.Left
Logo.Parent = TopBar

local function TitleBtn(text, xOffset)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 26, 0, 16)
    b.Position = UDim2.new(1, xOffset, 0.5, -8)
    b.BackgroundColor3 = C.Bg3
    b.Text = text
    b.TextColor3 = C.TextDim
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.BorderSizePixel = 0
    b.Parent = TopBar
    Round(b, 4)
    Stroke(b, C.Stroke, 1)
    return b
end
local MinBtn   = TitleBtn("—", -36)
local CloseBtn = TitleBtn("×", -6)

CloseBtn.MouseButton1Click:Connect(function()
    TweenService:Create(Main, TweenInfo.new(0.18), {Size = UDim2.new(0, 430, 0, 0)}):Play()
    task.delay(0.2, function()
        Main.Visible = false
        Main.Size = UDim2.new(0, 430, 0, 250)
    end)
end)

--───────────────────────── CONTENT ──────────────────────────
local Page = Instance.new("ScrollingFrame")
Page.Size = UDim2.new(1, -16, 1, -42)
Page.Position = UDim2.new(0, 8, 0, 34)
Page.BackgroundTransparency = 1
Page.BorderSizePixel = 0
Page.ScrollBarThickness = 2
Page.ScrollBarImageColor3 = C.Red
Page.CanvasSize = UDim2.new(0, 0, 0, 0)
Page.Parent = Main

local PageLayout = Instance.new("UIListLayout")
PageLayout.Padding = UDim.new(0, 4)
PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
PageLayout.Parent = Page
PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Page.CanvasSize = UDim2.new(0, 0, 0, PageLayout.AbsoluteContentSize.Y + 6)
end)

local function Section(title, order)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 15)
    l.BackgroundTransparency = 1
    l.Text = string.upper(title)
    l.TextColor3 = C.Gold
    l.TextSize = 11
    l.Font = Enum.Font.Oswald
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.LayoutOrder = order
    l.Parent = Page
end

local function Toggle(label, order, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 23)
    f.BackgroundColor3 = C.Bg2
    f.BorderSizePixel = 0
    f.LayoutOrder = order
    f.Parent = Page
    Round(f, 4)
    Stroke(f, C.Stroke, 1, 0.4)

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -58, 1, 0)
    t.Position = UDim2.new(0, 8, 0, 0)
    t.BackgroundTransparency = 1
    t.Text = label
    t.TextColor3 = C.Text
    t.TextSize = 12
    t.Font = Enum.Font.SourceSans
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = f

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 32, 0, 15)
    sw.Position = UDim2.new(1, -40, 0.5, -7)
    sw.BackgroundColor3 = default and C.Red or C.Bg3
    sw.Text = ""
    sw.BorderSizePixel = 0
    sw.AutoButtonColor = false
    sw.Parent = f
    Round(sw, 8)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 11, 0, 11)
    knob.Position = default and UDim2.new(1, -13, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    Round(knob, 6)

    local state = default
    local function set(v, silent)
        state = v
        TweenService:Create(sw, TweenInfo.new(0.1), {BackgroundColor3 = v and C.Red or C.Bg3}):Play()
        TweenService:Create(knob, TweenInfo.new(0.1), {Position = v and UDim2.new(1,-13,0.5,-5) or UDim2.new(0,2,0.5,-5)}):Play()
        if not silent then pcall(callback, v) end
    end
    sw.MouseButton1Click:Connect(function() set(not state) end)
    set(default, true)
    return set
end

local function Slider(label, order, min, max, default, callback, fmt)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 36)
    f.BackgroundColor3 = C.Bg2
    f.BorderSizePixel = 0
    f.LayoutOrder = order
    f.Parent = Page
    Round(f, 4)
    Stroke(f, C.Stroke, 1, 0.4)

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -14, 0, 17)
    t.Position = UDim2.new(0, 8, 0, 2)
    t.BackgroundTransparency = 1
    t.Text = label
    t.TextColor3 = C.Text
    t.TextSize = 12
    t.Font = Enum.Font.SourceSans
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = f

    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0, 60, 0, 17)
    val.Position = UDim2.new(1, -68, 0, 2)
    val.BackgroundTransparency = 1
    val.Text = tostring(default)
    val.TextColor3 = C.Gold
    val.TextSize = 12
    val.Font = Enum.Font.Oswald
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = f

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -16, 0, 4)
    bar.Position = UDim2.new(0, 8, 1, -11)
    bar.BackgroundColor3 = C.Bg3
    bar.BorderSizePixel = 0
    bar.Parent = f
    Round(bar, 2)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = C.RedBright
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Round(fill, 2)

    local dragging = false
    local function update(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max - min) * rel + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        val.Text = fmt and string.format(fmt, v) or tostring(v)
        pcall(callback, v)
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; update(i.Position.X) end
    end)
    bar.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then update(i.Position.X) end
    end)
end

local function Keybind(label, order, defaultKey, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 23)
    f.BackgroundColor3 = C.Bg2
    f.BorderSizePixel = 0
    f.LayoutOrder = order
    f.Parent = Page
    Round(f, 4)
    Stroke(f, C.Stroke, 1, 0.4)

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -84, 1, 0)
    t.Position = UDim2.new(0, 8, 0, 0)
    t.BackgroundTransparency = 1
    t.Text = label
    t.TextColor3 = C.Text
    t.TextSize = 12
    t.Font = Enum.Font.SourceSans
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = f

    local keyBtn = Instance.new("TextButton")
    keyBtn.Size = UDim2.new(0, 66, 0, 17)
    keyBtn.Position = UDim2.new(1, -74, 0.5, -8)
    keyBtn.BackgroundColor3 = C.Bg3
    keyBtn.Text = defaultKey.Name
    keyBtn.TextColor3 = C.Gold
    keyBtn.TextSize = 11
    keyBtn.Font = Enum.Font.Oswald
    keyBtn.BorderSizePixel = 0
    keyBtn.Parent = f
    Round(keyBtn, 4)
    Stroke(keyBtn, C.Stroke, 1)

    local listening = false
    keyBtn.MouseButton1Click:Connect(function()
        listening = true
        keyBtn.Text = "..."
        keyBtn.TextColor3 = C.RedBright
    end)
    UserInputService.InputBegan:Connect(function(i)
        if listening and i.UserInputType == Enum.UserInputType.Keyboard then
            listening = false
            keyBtn.Text = i.KeyCode.Name
            keyBtn.TextColor3 = C.Gold
            pcall(callback, i.KeyCode)
        end
    end)
end

local function Note(text, order)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 14)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = C.TextDim
    l.TextSize = 11
    l.Font = Enum.Font.SourceSans
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.LayoutOrder = order
    l.Parent = Page
end

--───────────── สร้างเมนู ─────────────
Section("มองคน (Players)", 1)
Toggle("เปิด ESP ทั้งหมด", 2, true, function(v) Config.Enabled = v end)
Toggle("กรอบตัวละคร (Box)", 3, true, function(v) Config.ShowBox = v end)
Toggle("หลอดเลือดข้างตัว", 4, true, function(v) Config.ShowHealth = v end)
Toggle("ระยะห่าง (Distance)", 5, true, function(v) Config.ShowDistance = v end)
Toggle("ชื่อผู้เล่น", 6, false, function(v) Config.ShowName = v end)
Toggle("เช็คทีม", 7, true, function(v) Config.TeamCheck = v end)

Section("มองตัวละครอื่น (จากแมพนี้)", 8)
Toggle("มองซอมบี้ (workspace.Zombies)", 9, false, function(v) Config.ZombieESP = v end)

Section("ระยะมอง + ปุ่มลัด", 10)
Slider("ระยะสูงสุด (m)", 11, 100, 5000, 3000, function(v) Config.MaxDistance = v end, "%d m")
Slider("ขนาดตัวอักษร", 12, 8, 22, 13, function(v) Config.TextSize = v end, "%d")
Keybind("ปุ่มเปิด/ปิด GUI", 13, Enum.KeyCode.Insert, function(k) Config.ToggleKey = k end)
Note("“—” พับเป็นวงกลม · ลากวงกลมขยับได้ · คลิกขวาวงกลม = ซ่อน", 14)

--═════════════════════════ วงกลมลอย (CIRCLE) ═════════════════════════
local Circle = Instance.new("TextButton")
Circle.Name = "Circle"
Circle.Size = UDim2.new(0, 42, 0, 42)
Circle.Position = UDim2.new(0.5, -21, 0.35, 0)
Circle.BackgroundColor3 = C.Bg2
Circle.BackgroundTransparency = 0.08
Circle.Text = ""
Circle.BorderSizePixel = 0
Circle.AutoButtonColor = false
Circle.Visible = false
Circle.Active = true
Circle.Parent = ScreenGui
Round(Circle, 21)
Stroke(Circle, C.Red, 1.5)

local CircleInner = Instance.new("Frame")
CircleInner.Size = UDim2.new(0, 13, 0, 13)
CircleInner.Position = UDim2.new(0.5, -6, 0.5, -6)
CircleInner.BackgroundColor3 = C.RedBright
CircleInner.BorderSizePixel = 0
CircleInner.Parent = Circle
Round(CircleInner, 7)

TweenService:Create(CircleInner, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {Size = UDim2.new(0, 9, 0, 9), Position = UDim2.new(0.5, -4, 0.5, -4)}):Play()

local function expandFromCircle()
    local cx = Circle.AbsolutePosition.X + 21
    local cy = Circle.AbsolutePosition.Y + 21
    local sw = math.max(Camera.ViewportSize.X, 700)
    local sh = math.max(Camera.ViewportSize.Y, 500)
    Main.Position = UDim2.new(0, math.clamp(cx - 215, 4, sw - 434), 0, math.clamp(cy - 15, 4, sh - 254))
    Circle.Visible = false
    Main.Visible = true
    Main.Size = UDim2.new(0, 430, 0, 0)
    TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 430, 0, 250)}):Play()
end

local circleDrag, circleMoved = false, false
local cDragStart, cStartPos

Circle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        circleDrag = true
        circleMoved = false
        cDragStart = input.Position
        cStartPos = Circle.Position
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
        Circle.Visible = false
        Main.Visible = false
    end
end)
Circle.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        circleDrag = false
        if not circleMoved then expandFromCircle() end
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if circleDrag and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - cDragStart
        if delta.Magnitude > 5 then circleMoved = true end
        Circle.Position = UDim2.new(cStartPos.X.Scale, cStartPos.X.Offset + delta.X,
                                    cStartPos.Y.Scale, cStartPos.Y.Offset + delta.Y)
    end
end)

MinBtn.MouseButton1Click:Connect(function()
    local mx = Main.AbsolutePosition.X + 26
    local my = Main.AbsolutePosition.Y + 8
    TweenService:Create(Main, TweenInfo.new(0.16, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 430, 0, 0)}):Play()
    task.delay(0.18, function()
        Main.Visible = false
        Main.Size = UDim2.new(0, 430, 0, 250)
        Circle.Position = UDim2.new(0, mx, 0, my)
        Circle.Visible = true
    end)
end)

UserInputService.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.KeyCode == Config.ToggleKey then
        if Circle.Visible and not Main.Visible then
            expandFromCircle()
        else
            Main.Visible = not Main.Visible
        end
    end
end)

--═══════════════════════════ ESP CORE (Drawing API) ═══════════════════════════
local ESP = {}          -- [player/model] = data
local ZombieList = {}   -- รายการ model ซอมบี้ปัจจุบัน

local function make(class, props)
    local d = Drawing.new(class)
    for k, v in pairs(props) do pcall(function() d[k] = v end) end
    return d
end

local function newDrawings()
    return {
        box       = make("Square", {Visible=false, Thickness=1.5, Filled=false, Transparency=1, Color=Color3.new(1,1,1)}),
        healthBg  = make("Square", {Visible=false, Filled=true, Transparency=0.6, Color=Color3.new(0,0,0)}),
        healthBar = make("Square", {Visible=false, Filled=true, Transparency=0.1,  Color=Color3.new(0,1,0)}),
        name      = make("Text",   {Visible=false, Center=true, Outline=true, OutlineColor=Color3.new(0,0,0),
                                    Color=Color3.new(1,1,1), Font=Drawing.Fonts.UI, Text=""}),
        dist      = make("Text",   {Visible=false, Center=true, Outline=true, OutlineColor=Color3.new(0,0,0),
                                    Color=Color3.fromRGB(255,217,204), Font=Drawing.Fonts.UI, Text=""}),
    }
end

local function hideAll(d)
    d.box.Visible = false
    d.healthBg.Visible = false
    d.healthBar.Visible = false
    d.name.Visible = false
    d.dist.Visible = false
end

local function removeESP(key)
    local d = ESP[key]
    if not d then return end
    for _, obj in pairs(d) do pcall(function() obj:Remove() end) end
    ESP[key] = nil
end

local function lerpColor(a, b, t)
    return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

--───────────────── PLAYERS ─────────────────
local function createPlayerESP(plr)
    if plr == LocalPlayer or ESP[plr] then return end
    ESP[plr] = newDrawings()
end

for _, plr in ipairs(Players:GetPlayers()) do createPlayerESP(plr) end
Players.PlayerAdded:Connect(createPlayerESP)
Players.PlayerRemoving:Connect(removeESP)

--───────────────── ZOMBIES (จากโครงสร้างแมพ) ─────────────────
local function scanZombies()
    table.clear(ZombieList)
    local folder = workspace:FindFirstChild("Zombies")
    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("Model") then
                ZombieList[child] = true
                if not ESP[child] then ESP[child] = newDrawings() end
            end
        end
    end
    -- เคลียร์ drawing ของซอมบี้ที่หายไป
    for key, _ in pairs(ESP) do
        if typeof(key) == "Instance" and not ZombieList[key] then
            removeESP(key)
        end
    end
end

task.spawn(function()
    while true do
        scanZombies()
        task.wait(1.5)
    end
end)

--───────────────── RENDER LOOP ─────────────────
local vpSize = Vector2.new(Camera.ViewportSize.X, Camera.ViewportSize.Y)
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    vpSize = Vector2.new(Camera.ViewportSize.X, Camera.ViewportSize.Y)
end)

local GREEN = Color3.fromRGB(120, 206, 128)
local REDHP = Color3.fromRGB(190, 30, 24)

local function drawTarget(d, x, y, w, h, screenX, color, hpFrac, nameText, distText, fade)
    -- กรอบ
    if Config.ShowBox then
        d.box.Visible = true
        d.box.Color = color
        d.box.Transparency = fade
        d.box.Size = Vector2.new(w, h)
        d.box.Position = Vector2.new(x, y)
    else
        d.box.Visible = false
    end

    -- หลอดเลือดข้างตัว (แนวตั้ง ซ้ายของกรอบ)
    if Config.ShowHealth and hpFrac then
        local barW = 4
        local barX = x - barW - 3
        d.healthBg.Visible = true
        d.healthBg.Size = Vector2.new(barW, h)
        d.healthBg.Position = Vector2.new(barX, y)
        d.healthBar.Visible = true
        d.healthBar.Color = lerpColor(REDHP, GREEN, hpFrac)
        d.healthBar.Size = Vector2.new(barW, h * hpFrac)
        d.healthBar.Position = Vector2.new(barX, y + h * (1 - hpFrac))
    else
        d.healthBg.Visible = false
        d.healthBar.Visible = false
    end

    -- ชื่อ
    if Config.ShowName and nameText then
        d.name.Visible = true
        d.name.Text = nameText
        d.name.Size = Config.TextSize
        d.name.Color = color
        d.name.Transparency = fade
        d.name.Position = Vector2.new(screenX, y - Config.TextSize - 4)
    else
        d.name.Visible = false
    end

    -- ระยะห่าง
    if Config.ShowDistance and distText then
        d.dist.Visible = true
        d.dist.Text = distText
        d.dist.Size = Config.TextSize - 1
        d.dist.Transparency = fade
        d.dist.Position = Vector2.new(screenX, y + h + 3)
    else
        d.dist.Visible = false
    end
end

local function updatePlayer(plr, d)
    local char = plr.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local head = char and char:FindFirstChild("Head")

    if not Config.Enabled or not char or not hum or not root or not head
        or hum.Health <= 0 then
        hideAll(d)
        return
    end
    if Config.TeamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team then
        hideAll(d)
        return
    end

    local rootPos, onScreen = Camera:WorldToViewportPoint(root.Position)
    if not onScreen or rootPos.Z <= 0 then hideAll(d) return end

    local distance = (Camera.CFrame.Position - root.Position).Magnitude
    if distance > Config.MaxDistance then hideAll(d) return end

    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
    local legPos  = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
    local h = math.abs(headPos.Y - legPos.Y)
    if h < 6 then h = 6 end
    local w = h / 1.9

    local color = (plr.TeamColor and plr.TeamColor.Color) or C.RedBright
    if not Config.TeamCheck then color = C.RedBright end
    local fade = math.clamp(1 - (distance / Config.MaxDistance), 0.2, 1)
    local hpFrac = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
    local nameText = (plr.DisplayName ~= plr.Name) and (plr.DisplayName .. " [" .. plr.Name .. "]") or plr.Name
    local distText = string.format("[%.0f m]", distance)

    drawTarget(d, rootPos.X - w / 2, headPos.Y, w, h, rootPos.X, color, hpFrac, nameText, distText, fade)
end

local function updateZombie(model, d)
    if not Config.Enabled or not Config.ZombieESP then hideAll(d) return end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then hideAll(d) return end

    -- หา root: HumanoidRootPart / PrimaryPart / Part แรก
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not root then
        for _, p in ipairs(model:GetChildren()) do
            if p:IsA("BasePart") then root = p break end
        end
    end
    if not root then hideAll(d) return end

    local center, size
    pcall(function()
        local cf, sz = model:GetBoundingBox()
        center, size = cf, sz
    end)
    if not center or not size then hideAll(d) return end

    local dist = (Camera.CFrame.Position - center.Position).Magnitude
    if dist > Config.MaxDistance then hideAll(d) return end

    local topPos, onTop = Camera:WorldToViewportPoint(center.Position + Vector3.new(0, size.Y / 2, 0))
    local botPos, onBot = Camera:WorldToViewportPoint(center.Position - Vector3.new(0, size.Y / 2, 0))
    if (not onTop and not onBot) then hideAll(d) return end

    local h = math.abs(topPos.Y - botPos.Y)
    if h < 6 then h = 6 end
    local ratio = (size.X > 0 and size.Y > 0) and (size.X / size.Y) or 0.5
    local w = h * math.clamp(ratio, 0.3, 1.4)
    local sx = (topPos.X + botPos.X) / 2

    local fade = math.clamp(1 - (dist / Config.MaxDistance), 0.2, 1)
    local hpFrac = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
    local distText = string.format("[%.0f m]", dist)

    drawTarget(d, sx - w / 2, math.min(topPos.Y, botPos.Y), w, h, sx,
               Color3.fromRGB(160, 220, 120), hpFrac, model.Name, distText, fade)
end

RunService.RenderStepped:Connect(function()
    for key, d in pairs(ESP) do
        if typeof(key) == "Instance" then
            if key.Parent then
                updateZombie(key, d)
            end
        else
            updatePlayer(key, d)
        end
    end
end)

-- watermark เล็กมุมจอ
local wm = Instance.new("TextLabel")
wm.Size = UDim2.new(0, 150, 0, 18)
wm.Position = UDim2.new(0, 10, 0, 10)
wm.BackgroundColor3 = C.Bg2
wm.BackgroundTransparency = 0.25
wm.Text = " GHOST ESP"
wm.TextColor3 = C.Gold
wm.TextSize = 11
wm.Font = Enum.Font.Oswald
wm.TextXAlignment = Enum.TextXAlignment.Left
wm.Parent = ScreenGui
Round(wm, 4)
Stroke(wm, C.Stroke, 1, 0.3)

local wmDot = Instance.new("Frame")
wmDot.Size = UDim2.new(0, 5, 0, 5)
wmDot.Position = UDim2.new(0, -9, 0.5, -2)
wmDot.BackgroundColor3 = C.RedBright
wmDot.BorderSizePixel = 0
wmDot.Parent = wm
Round(wmDot, 3)

RunService.Heartbeat:Connect(function()
    local n, z = 0, 0
    for key, d in pairs(ESP) do
        if d.box.Visible then
            if typeof(key) == "Instance" then z = z + 1 else n = n + 1 end
        end
    end
    wm.Text = string.format(" GHOST ESP  ·  คน %d · ซอมบี้ %d", n, z)
end)

print("[GHOST ESP] โหลดสำเร็จ — ระยะสูงสุด:", Config.MaxDistance, "m · กด", Config.ToggleKey.Name, "เปิด/ปิด GUI")
