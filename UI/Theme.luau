local Packages = ...
local Theme = Packages.Bundles:Import("UI/Theme.luau")

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Main = {}
local Window = {}
local Element = {}
local Tab = {}
local Section = {}

Main.Window = Window
Main.Element = Element

Window.__index = Window
Tab.__index = Tab
Section.__index = Section

local DEFAULT_ICONS = {
    Home = "🏠",
    ["Farm Level"] = "⚔️",
    Farm = "⚔️",
    ["Farm Mastery"] = "✦",
    ["Farm Bone"] = "🦴",
    ["Farm Fragment"] = "💎",
    ["Farm Chest"] = "🎁",
    Teleport = "🧭",
    ["Boss Farm"] = "👑",
    ["Material Farm"] = "📦",
    ["Sea Events"] = "🌊",
    Raid = "🔥",
    Fruit = "🍇",
    ESP = "👁️",
    Misc = "⚙️",
    Config = "⚙️",
}

local function getGuiParent()
    if gethui then
        local ok, ui = pcall(gethui)
        if ok and ui then return ui end
    end
    local env = (getgenv and getgenv()) or _G
    if env and env.gethui then
        local ok, ui = pcall(env.gethui)
        if ok and ui then return ui end
    end
    local plr = Players.LocalPlayer
    if plr then
        local pg = plr:FindFirstChild("PlayerGui")
        if pg then return pg end
    end
    return game:GetService("CoreGui")
end

local function tween(inst, props, dur, style, dir)
    local info = TweenInfo.new(
        dur or Theme.Anim.Fast,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(inst, info, props)
    t:Play()
    return t
end

local function frame(parent, props)
    local f = Instance.new("Frame")
    f.BackgroundColor3 = Theme.Colors.Surface
    f.BorderSizePixel = 0
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then f[k] = v end
    end
    f.Parent = parent
    return f
end

local function lbl(parent, props)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.TextColor3 = Theme.Colors.Text
    t.Font = Theme.Font.Medium
    t.TextSize = Theme.FontSize.Row
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextYAlignment = Enum.TextYAlignment.Center
    t.Text = ""
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then t[k] = v end
    end
    t.Parent = parent
    return t
end

local function btn(parent, props)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = Theme.Colors.Surface2
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Text = ""
    b.Font = Theme.Font.Medium
    b.TextColor3 = Theme.Colors.Text
    b.TextSize = Theme.FontSize.Row
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then b[k] = v end
    end
    b.Parent = parent
    return b
end

local function corner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or Theme.Radius.Row)
    c.Parent = inst
    return c
end

local function stroke(inst, c, t, tr)
    local s = Instance.new("UIStroke")
    s.Color = c or Theme.Colors.Stroke
    s.Thickness = t or 1
    s.Transparency = tr or Theme.Transparency.Stroke
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

-- Logo hình học ONYX (không phụ thuộc asset ngoài)
local function buildOnyxLogo(parent, size, zIndex)
    local z = zIndex or 4
    local box = frame(parent, {
        Name = "OnyxLogo",
        Size = UDim2.new(0, size, 0, size),
        BackgroundColor3 = Color3.fromRGB(12, 20, 34),
        BackgroundTransparency = 0.15,
        ZIndex = z,
    })
    corner(box, math.floor(size * 0.28))

    local outerStroke = stroke(box, Color3.fromRGB(255, 255, 255), 1.5, 0.15)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Colors.AccentLight),
        ColorSequenceKeypoint.new(0.5, Theme.Colors.Accent),
        ColorSequenceKeypoint.new(1, Theme.Colors.AccentViolet),
    })
    grad.Rotation = 35
    grad.Parent = outerStroke

    local diamondOuter = frame(box, {
        Size = UDim2.new(0.56, 0, 0.56, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = Theme.Colors.Accent,
        BackgroundTransparency = 0.72,
        Rotation = 45,
        ZIndex = z + 1,
    })
    corner(diamondOuter, 3)
    local dStroke = stroke(diamondOuter, Theme.Colors.AccentLight, 1.2, 0.25)

    local diamondCore = frame(box, {
        Size = UDim2.new(0.24, 0, 0.24, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = Theme.Colors.AccentLight,
        Rotation = 45,
        ZIndex = z + 2,
    })
    corner(diamondCore, 2)

    return box, grad, dStroke
end

local function drawMinusIcon(parent, color)
    local line = frame(parent, {
        Size = UDim2.new(0, 11, 0, 2),
        Position = UDim2.new(0.5, -5.5, 0.5, -1),
        BackgroundColor3 = color or Theme.Colors.Text,
        ZIndex = 5,
    })
    corner(line, 1)
    return line
end

local function drawCloseIcon(parent, color)
    local c = color or Theme.Colors.Text
    local a = frame(parent, {
        Size = UDim2.new(0, 11, 0, 2),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = c,
        Rotation = 45,
        ZIndex = 5,
    })
    corner(a, 1)
    local b = frame(parent, {
        Size = UDim2.new(0, 11, 0, 2),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = c,
        Rotation = -45,
        ZIndex = 5,
    })
    corner(b, 1)
    return a, b
end

local function drawChevron(parent, color)
    local c = color or Theme.Colors.TextDim
    local box = frame(parent, {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(1, -24, 0.5, -7),
        BackgroundTransparency = 1,
        ZIndex = 6,
    })
    local left = frame(box, {
        Size = UDim2.new(0, 6, 0, 1.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.3, 0, 0.45, 0),
        BackgroundColor3 = c,
        Rotation = 42,
        ZIndex = 6,
    })
    corner(left, 1)
    local right = frame(box, {
        Size = UDim2.new(0, 6, 0, 1.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.7, 0, 0.45, 0),
        BackgroundColor3 = c,
        Rotation = -42,
        ZIndex = 6,
    })
    corner(right, 1)
    return box
end

function Window.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Window)
    self._tabs = {}
    self._activeTab = nil
    self._connections = {}
    self._visible = true
    self._destroyed = false
    self._heartbeat = nil

    local W = opts.Size and opts.Size.X or Theme.Size.WindowWidth
    local H = opts.Size and opts.Size.Y or Theme.Size.WindowHeight
    self._W = W
    self._H = H

    local gui = Instance.new("ScreenGui")
    gui.Name = "ONYX_Main"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = opts.Parent or getGuiParent()
    self.Gui = gui

    local root = frame(gui, {
        Name = "Root",
        Size = UDim2.new(0, W * 0.96, 0, H * 0.96),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.Colors.Glass,
        BackgroundTransparency = Theme.Transparency.Glass,
        ClipsDescendants = false,
        ZIndex = 1,
    })
    corner(root, Theme.Radius.Window)

    local glassGrad = Instance.new("UIGradient")
    glassGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 34, 54)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(13, 19, 31)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 13, 22)),
    })
    glassGrad.Rotation = 135
    glassGrad.Parent = root

    local rootShadow = Instance.new("ImageLabel")
    rootShadow.Name = "Shadow"
    rootShadow.BackgroundTransparency = 1
    rootShadow.Image = "rbxassetid://6014261993"
    rootShadow.ScaleType = Enum.ScaleType.Slice
    rootShadow.SliceCenter = Rect.new(49, 49, 450, 450)
    rootShadow.ImageColor3 = Theme.Colors.Shadow
    rootShadow.ImageTransparency = 0.35
    rootShadow.Size = UDim2.new(1, 44, 1, 44)
    rootShadow.Position = UDim2.new(0, -22, 0, -22)
    rootShadow.ZIndex = 0
    rootShadow.Parent = root

    local rootStroke = stroke(root, Color3.fromRGB(255, 255, 255), 1.5, 0.15)
    local rootStrokeGrad = Instance.new("UIGradient")
    rootStrokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Colors.AccentLight),
        ColorSequenceKeypoint.new(0.5, Theme.Colors.Accent),
        ColorSequenceKeypoint.new(1, Theme.Colors.AccentViolet),
    })
    rootStrokeGrad.Rotation = 0
    rootStrokeGrad.Parent = rootStroke

    local rootInnerStroke = Instance.new("UIStroke")
    rootInnerStroke.Thickness = 1
    rootInnerStroke.Color = Color3.fromRGB(255, 255, 255)
    rootInnerStroke.Transparency = 0.84
    rootInnerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rootInnerStroke.Parent = root

    self.Root = root
    self.RootStroke = rootStroke
    self.RootStrokeGrad = rootStrokeGrad

    tween(root, { Size = UDim2.new(0, W, 0, H) }, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local titleBar = frame(root, {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, Theme.Size.HeaderHeight),
        BackgroundTransparency = 1,
        ZIndex = 2,
    })
    self.TitleBar = titleBar

    local logoBox, logoGrad = buildOnyxLogo(titleBar, 32, 3)
    logoBox.Position = UDim2.new(0, 14, 0.5, -16)
    self.LogoGrad = logoGrad

    lbl(titleBar, {
        Name = "Title",
        Text = opts.Title or "ONYX",
        Size = UDim2.new(1, -140, 0, 20),
        Position = UDim2.new(0, 54, 0, 7),
        Font = Theme.Font.Bold,
        TextSize = 16,
        TextColor3 = Theme.Colors.Text,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    })

    lbl(titleBar, {
        Name = "Subtitle",
        Text = opts.Subtitle or "Blox Fruits",
        Size = UDim2.new(1, -140, 0, 14),
        Position = UDim2.new(0, 54, 0, 27),
        TextSize = 11,
        TextColor3 = Theme.Colors.AccentLight,
        TextTransparency = 0.25,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    })

    -- Đường phân cách mảnh dưới header
    local headerLine = frame(root, {
        Name = "HeaderDivider",
        Size = UDim2.new(1, -24, 0, 1),
        Position = UDim2.new(0, 12, 0, Theme.Size.HeaderHeight),
        BackgroundColor3 = Theme.Colors.StrokeLight,
        BackgroundTransparency = 0.78,
        ZIndex = 3,
    })
    local hGrad = Instance.new("UIGradient")
    hGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.2, 0.2),
        NumberSequenceKeypoint.new(0.8, 0.2),
        NumberSequenceKeypoint.new(1, 1),
    })
    hGrad.Parent = headerLine

    local closeBtn = btn(titleBar, {
        Name = "Close",
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(1, -42, 0.5, -15),
        BackgroundColor3 = Theme.Colors.Surface2,
        BackgroundTransparency = 0.35,
        ZIndex = 3,
    })
    corner(closeBtn, Theme.Radius.Small)
    stroke(closeBtn, Theme.Colors.Stroke, 1, 0.55)
    drawCloseIcon(closeBtn, Theme.Colors.Text)
    closeBtn.MouseEnter:Connect(function()
        tween(closeBtn, { BackgroundColor3 = Theme.Colors.Danger, BackgroundTransparency = 0.15 }, Theme.Anim.Fast)
    end)
    closeBtn.MouseLeave:Connect(function()
        tween(closeBtn, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.35 }, Theme.Anim.Fast)
    end)
    table.insert(self._connections, closeBtn.MouseButton1Click:Connect(function()
        self:Destroy()
    end))

    local minBtn = btn(titleBar, {
        Name = "Minimize",
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(1, -78, 0.5, -15),
        BackgroundColor3 = Theme.Colors.Surface2,
        BackgroundTransparency = 0.35,
        ZIndex = 3,
    })
    corner(minBtn, Theme.Radius.Small)
    stroke(minBtn, Theme.Colors.Stroke, 1, 0.55)
    drawMinusIcon(minBtn, Theme.Colors.Text)
    minBtn.MouseEnter:Connect(function()
        tween(minBtn, { BackgroundColor3 = Theme.Colors.Surface3, BackgroundTransparency = 0.2 }, Theme.Anim.Fast)
    end)
    minBtn.MouseLeave:Connect(function()
        tween(minBtn, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.35 }, Theme.Anim.Fast)
    end)
    table.insert(self._connections, minBtn.MouseButton1Click:Connect(function()
        self:SetVisible(false)
    end))

    local bodyTop = Theme.Size.HeaderHeight + 1
    local footerH = 28

    local sidebar = frame(root, {
        Name = "Sidebar",
        Size = UDim2.new(0, Theme.Size.SidebarWidth, 1, -bodyTop - footerH),
        Position = UDim2.new(0, 0, 0, bodyTop),
        BackgroundColor3 = Theme.Colors.Background,
        BackgroundTransparency = 0.62,
        ZIndex = 2,
    })
    self.Sidebar = sidebar

    -- Vách ngăn dọc giữa sidebar và content
    frame(sidebar, {
        Name = "Divider",
        Size = UDim2.new(0, 1, 1, -16),
        Position = UDim2.new(1, -1, 0, 8),
        BackgroundColor3 = Theme.Colors.Stroke,
        BackgroundTransparency = 0.72,
        ZIndex = 3,
    })

    local tabScroll = Instance.new("ScrollingFrame")
    tabScroll.Name = "TabScroll"
    tabScroll.Size = UDim2.new(1, -14, 1, -14)
    tabScroll.Position = UDim2.new(0, 7, 0, 7)
    tabScroll.BackgroundTransparency = 1
    tabScroll.BorderSizePixel = 0
    tabScroll.ScrollBarThickness = 2
    tabScroll.ScrollBarImageColor3 = Theme.Colors.AccentLight
    tabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabScroll.ZIndex = 3
    tabScroll.Parent = sidebar
    self.TabScroll = tabScroll

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.Parent = tabScroll
    self.TabLayout = tabLayout

    local content = frame(root, {
        Name = "Content",
        Size = UDim2.new(1, -Theme.Size.SidebarWidth, 1, -bodyTop - footerH),
        Position = UDim2.new(0, Theme.Size.SidebarWidth, 0, bodyTop),
        BackgroundTransparency = 1,
        ZIndex = 2,
    })
    self.Content = content

    local statusBar = frame(root, {
        Name = "StatusBar",
        Size = UDim2.new(1, 0, 0, footerH),
        Position = UDim2.new(0, 0, 1, -footerH),
        BackgroundColor3 = Theme.Colors.Background,
        BackgroundTransparency = 0.52,
        ZIndex = 2,
    })
    self.StatusBar = statusBar

    frame(statusBar, {
        Name = "TopLine",
        Size = UDim2.new(1, -24, 0, 1),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundColor3 = Theme.Colors.Stroke,
        BackgroundTransparency = 0.72,
        ZIndex = 3,
    })

    lbl(statusBar, {
        Name = "Version",
        Text = opts.Version or "v1.0",
        Size = UDim2.new(0, 120, 1, 0),
        Position = UDim2.new(0, 16, 0, 0),
        TextSize = Theme.FontSize.Dim,
        TextColor3 = Theme.Colors.TextMuted,
        ZIndex = 3,
    })

    -- Dùng UIListLayout ở giữa để dot và text không bao giờ đè nhau
    local statusCenter = frame(statusBar, {
        Name = "StatusCenter",
        Size = UDim2.new(0, 220, 1, 0),
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 3,
    })
    local scLayout = Instance.new("UIListLayout")
    scLayout.FillDirection = Enum.FillDirection.Horizontal
    scLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    scLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    scLayout.Padding = UDim.new(0, 7)
    scLayout.Parent = statusCenter

    local statusDot = frame(statusCenter, {
        Name = "StatusDot",
        Size = UDim2.new(0, 7, 0, 7),
        BackgroundColor3 = Theme.Colors.Success,
        LayoutOrder = 1,
        ZIndex = 4,
    })
    corner(statusDot, 4)

    local statusText = lbl(statusCenter, {
        Name = "Status",
        Text = "Ready",
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        TextSize = Theme.FontSize.Dim,
        TextColor3 = Theme.Colors.TextDim,
        LayoutOrder = 2,
        ZIndex = 4,
    })
    self.StatusDot = statusDot
    self.StatusLabel = statusText

    self:_setupDrag(titleBar)
    self:_setupFab(gui)
    self:_startBorderSweep()
    self:_startDotPulse()

    return self
end

function Window:_startBorderSweep()
    local conn = RunService.Heartbeat:Connect(function(dt)
        if self._destroyed or not self.RootStrokeGrad then return end
        self.RootStrokeGrad.Rotation = (self.RootStrokeGrad.Rotation + 90 * dt) % 360
        if self.LogoGrad then
            self.LogoGrad.Rotation = (self.LogoGrad.Rotation + 65 * dt) % 360
        end
    end)
    self._heartbeat = conn
end

function Window:_startDotPulse()
    task.spawn(function()
        local t = 0
        while not self._destroyed do
            t = t + 0.08
            if self.StatusDot and self.StatusDot.Parent then
                local scale = 0.9 + 0.2 * (0.5 + 0.5 * math.sin(t * 3))
                self.StatusDot.Size = UDim2.new(0, 7 * scale, 0, 7 * scale)
            end
            task.wait(0.08)
        end
    end)
end

function Window:_setupFab(gui)
    local fab = btn(gui, {
        Name = "FloatingToggle",
        Size = UDim2.new(0, 48, 0, 48),
        Position = UDim2.new(0, 20, 0, 20),
        BackgroundColor3 = Theme.Colors.Glass,
        BackgroundTransparency = 0.16,
        ZIndex = 10,
    })
    fab.Text = ""
    corner(fab, 14)

    local _, oGrad = buildOnyxLogo(fab, 48, 10)
    fab.BackgroundTransparency = 1
    self.Fab = fab
    self.FabGrad = oGrad

    local fabDragging = false
    local fabStartPos = nil
    local fabStartInput = nil
    local moved = false

    table.insert(self._connections, fab.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            fabDragging = true
            moved = false
            fabStartPos = fab.Position
            fabStartInput = input
        end
    end))

    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if fabDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - fabStartInput.Position
            if delta.Magnitude > 5 then moved = true end
            if moved then
                fab.Position = UDim2.new(
                    fabStartPos.X.Scale, fabStartPos.X.Offset + delta.X,
                    fabStartPos.Y.Scale, fabStartPos.Y.Offset + delta.Y
                )
            end
        end
    end))

    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if fabDragging and not moved then
                self:SetVisible(not self._visible)
            end
            fabDragging = false
        end
    end))
end

function Window:_setupDrag(handle)
    local dragging, startPos, startInput = false, nil, nil
    local root = self.Root

    table.insert(self._connections, handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = root.Position
            startInput = input
            local c
            c = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if c then
                        c:Disconnect()
                        c = nil
                    end
                end
            end)
        end
    end))

    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput.Position
            root.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))
end

function Window:SetVisible(v)
    self._visible = v
    self.Root.Visible = v
end

function Window:SetStatus(text, kind)
    self.StatusLabel.Text = text or ""
    if kind == "success" then
        self.StatusLabel.TextColor3 = Theme.Colors.Success
        self.StatusDot.BackgroundColor3 = Theme.Colors.Success
    elseif kind == "danger" then
        self.StatusLabel.TextColor3 = Theme.Colors.Danger
        self.StatusDot.BackgroundColor3 = Theme.Colors.Danger
    else
        self.StatusLabel.TextColor3 = Theme.Colors.TextDim
        self.StatusDot.BackgroundColor3 = Theme.Colors.AccentLight
    end
end

function Window:MakeTab(name, icon)
    local tab = Tab._new(self, name, icon)
    table.insert(self._tabs, tab)
    if #self._tabs == 1 then
        self:_selectTab(tab)
    end
    return tab
end

function Window:_selectTab(tab)
    if self._activeTab == tab then return end
    if self._activeTab then
        self._activeTab:_setActive(false)
    end
    self._activeTab = tab
    tab:_setActive(true)
end

function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    if self._heartbeat then
        pcall(function() self._heartbeat:Disconnect() end)
        self._heartbeat = nil
    end
    for _, c in ipairs(self._connections) do
        pcall(function() c:Disconnect() end)
    end
    self._connections = {}
    for _, tab in ipairs(self._tabs) do
        pcall(function() tab:Destroy() end)
    end
    self._tabs = {}
    if self.Gui then
        self.Gui:Destroy()
        self.Gui = nil
    end
end

function Tab._new(window, name, icon)
    local self = setmetatable({}, Tab)
    self.Window = window
    self.Name = name
    self._sections = {}
    self._connections = {}

    local resolvedIcon = icon or DEFAULT_ICONS[name] or "•"

    local b = btn(window.TabScroll, {
        Name = "Tab_" .. name,
        Size = UDim2.new(1, 0, 0, Theme.Size.TabHeight),
        BackgroundColor3 = Theme.Colors.Surface,
        BackgroundTransparency = 0.9,
        ZIndex = 4,
    })
    corner(b, Theme.Radius.Tab)
    local tabStroke = stroke(b, Theme.Colors.AccentLight, 1, 1)

    local activeBar = frame(b, {
        Name = "ActiveBar",
        Size = UDim2.new(0, 3, 0, 18),
        Position = UDim2.new(0, 4, 0.5, -9),
        BackgroundColor3 = Theme.Colors.AccentLight,
        BackgroundTransparency = 1,
        ZIndex = 6,
    })
    corner(activeBar, 2)

    local iconLabel = lbl(b, {
        Name = "Icon",
        Text = resolvedIcon,
        Size = UDim2.new(0, 22, 1, 0),
        Position = UDim2.new(0, 11, 0, 0),
        TextSize = 14,
        TextColor3 = Theme.Colors.TextDim,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 5,
    })

    local l = lbl(b, {
        Name = "Label",
        Text = name,
        Size = UDim2.new(1, -42, 1, 0),
        Position = UDim2.new(0, 37, 0, 0),
        TextSize = Theme.FontSize.Tab,
        TextColor3 = Theme.Colors.TextDim,
        ZIndex = 5,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    self.Button = b
    self.Stroke = tabStroke
    self.ActiveBar = activeBar
    self.Icon = iconLabel
    self.Label = l

    table.insert(self._connections, b.MouseEnter:Connect(function()
        if window._activeTab ~= self then
            tween(b, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.55 }, Theme.Anim.Fast)
            tween(l, { TextColor3 = Theme.Colors.Text }, Theme.Anim.Fast)
            tween(iconLabel, { TextColor3 = Theme.Colors.Text }, Theme.Anim.Fast)
        end
    end))
    table.insert(self._connections, b.MouseLeave:Connect(function()
        if window._activeTab ~= self then
            tween(b, { BackgroundColor3 = Theme.Colors.Surface, BackgroundTransparency = 0.9 }, Theme.Anim.Fast)
            tween(l, { TextColor3 = Theme.Colors.TextDim }, Theme.Anim.Fast)
            tween(iconLabel, { TextColor3 = Theme.Colors.TextDim }, Theme.Anim.Fast)
        end
    end))
    table.insert(self._connections, b.MouseButton1Click:Connect(function()
        window:_selectTab(self)
    end))

    local page = Instance.new("ScrollingFrame")
    page.Name = "Page_" .. name
    page.Size = UDim2.new(1, -20, 1, -20)
    page.Position = UDim2.new(0, 10, 0, 10)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.Colors.AccentLight
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.Visible = false
    page.ZIndex = 3
    page.Parent = window.Content
    self.Page = page

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 10)
    layout.Parent = page
    self.PageLayout = layout

    return self
end

function Tab:_setActive(active)
    if active then
        self.Page.Visible = true
        tween(self.Button, { BackgroundColor3 = Theme.Colors.AccentDim, BackgroundTransparency = 0.45 }, Theme.Anim.Fast)
        tween(self.Stroke, { Transparency = 0.35 }, Theme.Anim.Fast)
        tween(self.ActiveBar, { BackgroundTransparency = 0 }, Theme.Anim.Fast)
        tween(self.Label, { TextColor3 = Theme.Colors.Text }, Theme.Anim.Fast)
        tween(self.Icon, { TextColor3 = Theme.Colors.AccentLight }, Theme.Anim.Fast)
    else
        self.Page.Visible = false
        tween(self.Button, { BackgroundColor3 = Theme.Colors.Surface, BackgroundTransparency = 0.9 }, Theme.Anim.Fast)
        tween(self.Stroke, { Transparency = 1 }, Theme.Anim.Fast)
        tween(self.ActiveBar, { BackgroundTransparency = 1 }, Theme.Anim.Fast)
        tween(self.Label, { TextColor3 = Theme.Colors.TextDim }, Theme.Anim.Fast)
        tween(self.Icon, { TextColor3 = Theme.Colors.TextDim }, Theme.Anim.Fast)
    end
end

function Tab:Section(name)
    local s = Section._new(self, name)
    table.insert(self._sections, s)
    return s
end

function Tab:Destroy()
    for _, c in ipairs(self._connections) do
        pcall(function() c:Disconnect() end)
    end
    self._connections = {}
    for _, s in ipairs(self._sections) do
        pcall(function() s:Destroy() end)
    end
    self._sections = {}
    if self.Button then self.Button:Destroy() end
    if self.Page then self.Page:Destroy() end
end

function Section._new(tab, name)
    local self = setmetatable({}, Section)
    self.Tab = tab
    self.Name = name
    self._rows = {}
    self._nextOrder = 1

    local container = frame(tab.Page, {
        Name = "Section_" .. name,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Colors.Surface,
        BackgroundTransparency = Theme.Transparency.Card,
        ZIndex = 3,
    })
    corner(container, Theme.Radius.Card)
    stroke(container, Theme.Colors.Stroke, 1, Theme.Transparency.Stroke)

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, Theme.Size.SectionPad)
    padding.PaddingBottom = UDim.new(0, Theme.Size.SectionPad)
    padding.PaddingLeft = UDim.new(0, Theme.Size.SectionPad)
    padding.PaddingRight = UDim.new(0, Theme.Size.SectionPad)
    padding.Parent = container

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.Parent = container

    lbl(container, {
        Name = "Header",
        Text = name,
        Size = UDim2.new(1, 0, 0, 20),
        Font = Theme.Font.Bold,
        TextSize = Theme.FontSize.Section,
        TextColor3 = Theme.Colors.Text,
        ZIndex = 4,
        LayoutOrder = 0,
    })

    self.Container = container
    self.Layout = layout
    return self
end

function Section:AddRow(el)
    local inst = el.Instance or el
    inst.LayoutOrder = self._nextOrder
    self._nextOrder = self._nextOrder + 1
    table.insert(self._rows, el)
    return el
end

function Section:Destroy()
    for _, row in ipairs(self._rows) do
        if type(row) == "table" and row.Destroy then
            pcall(function() row:Destroy() end)
        end
    end
    self._rows = {}
    if self.Container then
        self.Container:Destroy()
    end
end

-- Giữ nguyên các Element bên dưới + tinh chỉnh độ mờ kính
Element.Button = {}
Element.Button.__index = Element.Button

function Element.Button.new(section, opts)
    opts = opts or {}
    local self = setmetatable({}, Element.Button)
    self.Callback = opts.Callback or function() end

    local row = frame(section.Container, {
        Name = "Row_" .. (opts.Name or "Button"),
        Size = UDim2.new(1, 0, 0, Theme.Size.RowHeight),
        BackgroundTransparency = 1,
        ZIndex = 4,
    })

    local b = btn(row, {
        Name = "Button",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.Colors.Surface2,
        BackgroundTransparency = 0.25,
        ZIndex = 5,
    })
    corner(b, Theme.Radius.Row)
    stroke(b, Theme.Colors.Stroke, 1, 0.55)

    lbl(b, {
        Text = opts.Name or "Button",
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })

    b.MouseEnter:Connect(function()
        tween(b, { BackgroundColor3 = Theme.Colors.Surface3, BackgroundTransparency = 0.12 }, Theme.Anim.Fast)
    end)
    b.MouseLeave:Connect(function()
        tween(b, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.25 }, Theme.Anim.Fast)
    end)
    b.MouseButton1Click:Connect(function()
        task.spawn(self.Callback)
    end)

    self.Instance = row
    self.Row = row
    self.Button = b
    section:AddRow(self)
    return self
end

Element.Toggle = {}
Element.Toggle.__index = Element.Toggle

function Element.Toggle.new(section, opts)
    opts = opts or {}
    local self = setmetatable({}, Element.Toggle)
    self.Name = opts.Name or "Toggle"
    self.Value = opts.Default or false
    self.Callback = opts.Callback or function() end

    local row = frame(section.Container, {
        Name = "Row_" .. self.Name,
        Size = UDim2.new(1, 0, 0, Theme.Size.RowHeight),
        BackgroundTransparency = 1,
        ZIndex = 4,
    })

    lbl(row, {
        Name = "Label",
        Text = self.Name,
        Size = UDim2.new(1, -56, 1, 0),
        Position = UDim2.new(0, 4, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        ZIndex = 5,
    })

    local track = btn(row, {
        Name = "Track",
        Size = UDim2.new(0, 38, 0, 21),
        Position = UDim2.new(1, -42, 0.5, -10.5),
        BackgroundColor3 = Theme.Colors.Surface3,
        BackgroundTransparency = 0.2,
        ZIndex = 5,
    })
    corner(track, 11)
    local tStroke = stroke(track, Theme.Colors.Stroke, 1, 0.6)

    local knob = frame(track, {
        Name = "Knob",
        Size = UDim2.new(0, 17, 0, 17),
        Position = UDim2.new(0, 2, 0.5, -8.5),
        BackgroundColor3 = Theme.Colors.Text,
        ZIndex = 6,
    })
    corner(knob, 9)

    self.Row = row
    self.Track = track
    self.Knob = knob
    self.Instance = row

    local function refresh()
        if self.Value then
            tween(track, { BackgroundColor3 = Theme.Colors.Accent, BackgroundTransparency = 0.05 }, Theme.Anim.Fast)
            tween(tStroke, { Color = Theme.Colors.AccentLight, Transparency = 0.35 }, Theme.Anim.Fast)
            tween(knob, { Position = UDim2.new(1, -19, 0.5, -8.5) }, Theme.Anim.Fast)
        else
            tween(track, { BackgroundColor3 = Theme.Colors.Surface3, BackgroundTransparency = 0.2 }, Theme.Anim.Fast)
            tween(tStroke, { Color = Theme.Colors.Stroke, Transparency = 0.6 }, Theme.Anim.Fast)
            tween(knob, { Position = UDim2.new(0, 2, 0.5, -8.5) }, Theme.Anim.Fast)
        end
    end

    track.MouseButton1Click:Connect(function()
        self.Value = not self.Value
        refresh()
        task.spawn(self.Callback, self.Value)
    end)

    function self:Set(v)
        if self.Value ~= v then
            self.Value = v
            refresh()
            task.spawn(self.Callback, v)
        end
    end

    function self:Get()
        return self.Value
    end

    refresh()
    section:AddRow(self)
    return self
end

Element.Slider = {}
Element.Slider.__index = Element.Slider

function Element.Slider.new(section, opts)
    opts = opts or {}
    local self = setmetatable({}, Element.Slider)
    self.Name = opts.Name or "Slider"
    self.Min = opts.Min or 0
    self.Max = opts.Max or 100
    self.Step = opts.Step or 1
    self.Value = opts.Default or self.Min
    self.Callback = opts.Callback or function() end

    local row = frame(section.Container, {
        Name = "Row_" .. self.Name,
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
        ZIndex = 4,
    })

    lbl(row, {
        Name = "Label",
        Text = self.Name,
        Size = UDim2.new(1, -60, 0, 16),
        Position = UDim2.new(0, 4, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        ZIndex = 5,
    })

    local valLabel = lbl(row, {
        Name = "Value",
        Text = tostring(self.Value),
        Size = UDim2.new(0, 56, 0, 16),
        Position = UDim2.new(1, -56, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.AccentLight,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 5,
    })

    local track = frame(row, {
        Name = "Track",
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0, 28),
        BackgroundColor3 = Theme.Colors.Surface3,
        ZIndex = 5,
    })
    corner(track, 3)

    local fill = frame(track, {
        Name = "Fill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Colors.Accent,
        ZIndex = 6,
    })
    corner(fill, 3)

    local knob = frame(track, {
        Name = "Knob",
        Size = UDim2.new(0, 13, 0, 13),
        Position = UDim2.new(0, -6.5, 0.5, -6.5),
        BackgroundColor3 = Theme.Colors.AccentLight,
        ZIndex = 7,
    })
    corner(knob, 7)

    self.Row = row
    self.Track = track
    self.Fill = fill
    self.Knob = knob
    self.ValueLabel = valLabel
    self.Instance = row

    local function refresh()
        local p = (self.Value - self.Min) / (self.Max - self.Min)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, -6.5, 0.5, -6.5)
        valLabel.Text = tostring(self.Value)
    end

    local dragging = false

    local function setFromMouse(mouseX)
        local absX = track.AbsolutePosition.X
        local absW = track.AbsoluteSize.X
        if absW <= 0 then return end
        local p = math.clamp((mouseX - absX) / absW, 0, 1)
        local raw = self.Min + (self.Max - self.Min) * p
        local stepped = math.floor(raw / self.Step + 0.5) * self.Step
        stepped = math.clamp(stepped, self.Min, self.Max)
        self.Value = stepped
        refresh()
        task.spawn(self.Callback, stepped)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromMouse(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromMouse(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    function self:Set(v)
        v = math.clamp(v, self.Min, self.Max)
        v = math.floor(v / self.Step + 0.5) * self.Step
        self.Value = v
        refresh()
        task.spawn(self.Callback, v)
    end

    function self:Get()
        return self.Value
    end

    refresh()
    section:AddRow(self)
    return self
end

Element.Dropdown = {}
Element.Dropdown.__index = Element.Dropdown

function Element.Dropdown.new(section, opts)
    opts = opts or {}
    local self = setmetatable({}, Element.Dropdown)
    self.Name = opts.Name or "Dropdown"
    self.Options = opts.Options or {}
    self.Value = opts.Default or self.Options[1]
    self.Callback = opts.Callback or function() end
    self._open = false

    local row = frame(section.Container, {
        Name = "Row_" .. self.Name,
        Size = UDim2.new(1, 0, 0, Theme.Size.RowHeight),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 4,
    })

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 4)
    layout.Parent = row

    local header = btn(row, {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, Theme.Size.RowHeight),
        BackgroundColor3 = Theme.Colors.Surface2,
        BackgroundTransparency = 0.25,
        ZIndex = 5,
        LayoutOrder = 1,
    })
    corner(header, Theme.Radius.Row)
    stroke(header, Theme.Colors.Stroke, 1, 0.55)

    lbl(header, {
        Name = "Label",
        Text = self.Name,
        Size = UDim2.new(1, -115, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        ZIndex = 6,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local valLabel = lbl(header, {
        Name = "Value",
        Text = tostring(self.Value),
        Size = UDim2.new(0, 80, 1, 0),
        Position = UDim2.new(1, -98, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.AccentLight,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 6,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local arrowBox = drawChevron(header, Theme.Colors.TextDim)

    local optionsContainer = frame(row, {
        Name = "Options",
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = Theme.Colors.Surface,
        BackgroundTransparency = 0.2,
        ZIndex = 5,
        ClipsDescendants = true,
        LayoutOrder = 2,
    })
    corner(optionsContainer, Theme.Radius.Row)

    local optLayout = Instance.new("UIListLayout")
    optLayout.SortOrder = Enum.SortOrder.LayoutOrder
    optLayout.Padding = UDim.new(0, 2)
    optLayout.Parent = optionsContainer

    local optPad = Instance.new("UIPadding")
    optPad.PaddingTop = UDim.new(0, 4)
    optPad.PaddingBottom = UDim.new(0, 4)
    optPad.PaddingLeft = UDim.new(0, 4)
    optPad.PaddingRight = UDim.new(0, 4)
    optPad.Parent = optionsContainer

    local optionHeight = 26
    local optionsHeight = #self.Options * optionHeight + 8 + (#self.Options - 1) * 2

    for i, opt in ipairs(self.Options) do
        local ob = btn(optionsContainer, {
            Name = "Opt_" .. tostring(opt),
            Size = UDim2.new(1, 0, 0, optionHeight),
            BackgroundColor3 = Theme.Colors.Surface,
            BackgroundTransparency = 0.35,
            ZIndex = 6,
            LayoutOrder = i,
        })
        corner(ob, Theme.Radius.Small)

        lbl(ob, {
            Text = tostring(opt),
            Size = UDim2.new(1, -16, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            TextSize = Theme.FontSize.Row,
            TextColor3 = Theme.Colors.Text,
            ZIndex = 7,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

        ob.MouseEnter:Connect(function()
            tween(ob, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.15 }, Theme.Anim.Fast)
        end)
        ob.MouseLeave:Connect(function()
            tween(ob, { BackgroundColor3 = Theme.Colors.Surface, BackgroundTransparency = 0.35 }, Theme.Anim.Fast)
        end)
        ob.MouseButton1Click:Connect(function()
            self.Value = opt
            valLabel.Text = tostring(opt)
            self:_close()
            task.spawn(self.Callback, opt)
        end)
    end

    self.Row = row
    self.Header = header
    self.ValueLabel = valLabel
    self.ArrowBox = arrowBox
    self.OptionsContainer = optionsContainer
    self.Instance = row
    self._optionsHeight = optionsHeight

    header.MouseButton1Click:Connect(function()
        if self._open then
            self:_close()
        else
            self:_openDropdown()
        end
    end)

    section:AddRow(self)
    return self
end

function Element.Dropdown:_openDropdown()
    if self._open then return end
    self._open = true
    tween(self.OptionsContainer, { Size = UDim2.new(1, 0, 0, self._optionsHeight) }, Theme.Anim.Fast)
    tween(self.ArrowBox, { Rotation = 180 }, Theme.Anim.Fast)
end

function Element.Dropdown:_close()
    if not self._open then return end
    self._open = false
    tween(self.OptionsContainer, { Size = UDim2.new(1, 0, 0, 0) }, Theme.Anim.Fast)
    tween(self.ArrowBox, { Rotation = 0 }, Theme.Anim.Fast)
end

function Element.Dropdown:Set(v)
    self.Value = v
    self.ValueLabel.Text = tostring(v)
    task.spawn(self.Callback, v)
end

function Element.Dropdown:Get()
    return self.Value
end

Element.Input = {}
Element.Input.__index = Element.Input

function Element.Input.new(section, opts)
    opts = opts or {}
    local self = setmetatable({}, Element.Input)
    self.Name = opts.Name or "Input"
    self.Placeholder = opts.Placeholder or ""
    self.Value = opts.Default or ""
    self.Callback = opts.Callback or function() end

    local row = frame(section.Container, {
        Name = "Row_" .. self.Name,
        Size = UDim2.new(1, 0, 0, Theme.Size.RowHeight),
        BackgroundTransparency = 1,
        ZIndex = 4,
    })

    lbl(row, {
        Name = "Label",
        Text = self.Name,
        Size = UDim2.new(0, 140, 1, 0),
        Position = UDim2.new(0, 4, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        ZIndex = 5,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local box = Instance.new("TextBox")
    box.Name = "Box"
    box.Size = UDim2.new(1, -160, 1, 0)
    box.Position = UDim2.new(0, 150, 0, 0)
    box.BackgroundColor3 = Theme.Colors.Surface2
    box.BackgroundTransparency = 0.25
    box.BorderSizePixel = 0
    box.Text = self.Value
    box.PlaceholderText = self.Placeholder
    box.PlaceholderColor3 = Theme.Colors.TextMuted
    box.TextColor3 = Theme.Colors.Text
    box.Font = Theme.Font.Medium
    box.TextSize = Theme.FontSize.Row
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ZIndex = 5
    box.Parent = row
    corner(box, Theme.Radius.Row)
    stroke(box, Theme.Colors.Stroke, 1, 0.55)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = box

    box.FocusLost:Connect(function(enterPressed)
        self.Value = box.Text
        task.spawn(self.Callback, box.Text, enterPressed)
    end)

    self.Row = row
    self.Box = box
    self.Instance = row

    function self:Set(text)
        self.Value = text
        box.Text = text
    end

    function self:Get()
        return self.Value
    end

    section:AddRow(self)
    return self
end

Element.Label = {}
Element.Label.__index = Element.Label

function Element.Label.new(section, opts)
    opts = opts or {}
    local self = setmetatable({}, Element.Label)
    self.Name = opts.Name or ""
    self.Value = opts.Value or ""

    local row = frame(section.Container, {
        Name = "Row_" .. self.Name,
        Size = UDim2.new(1, 0, 0, Theme.Size.RowHeight),
        BackgroundTransparency = 1,
        ZIndex = 4,
    })

    lbl(row, {
        Name = "Label",
        Text = self.Name,
        Size = UDim2.new(1, -100, 1, 0),
        Position = UDim2.new(0, 4, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        ZIndex = 5,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local val = lbl(row, {
        Name = "Value",
        Text = tostring(self.Value),
        Size = UDim2.new(0, 96, 1, 0),
        Position = UDim2.new(1, -96, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.TextDim,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 5,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    self.Row = row
    self.ValueLabel = val
    self.Instance = row

    function self:Set(text)
        self.Value = text
        val.Text = tostring(text)
    end

    function self:Get()
        return self.Value
    end

    section:AddRow(self)
    return self
end

Element.Keybind = {}
Element.Keybind.__index = Element.Keybind

function Element.Keybind.new(section, opts)
    opts = opts or {}
    local self = setmetatable({}, Element.Keybind)
    self.Name = opts.Name or "Keybind"
    self.Key = opts.Default or Enum.KeyCode.RightShift
    self.Callback = opts.Callback or function() end
    self._listening = false

    local row = frame(section.Container, {
        Name = "Row_" .. self.Name,
        Size = UDim2.new(1, 0, 0, Theme.Size.RowHeight),
        BackgroundTransparency = 1,
        ZIndex = 4,
    })

    lbl(row, {
        Name = "Label",
        Text = self.Name,
        Size = UDim2.new(1, -110, 1, 0),
        Position = UDim2.new(0, 4, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        ZIndex = 5,
    })

    local keyBtn = btn(row, {
        Name = "Key",
        Size = UDim2.new(0, 96, 0, 26),
        Position = UDim2.new(1, -100, 0.5, -13),
        BackgroundColor3 = Theme.Colors.Surface2,
        BackgroundTransparency = 0.25,
        ZIndex = 5,
    })
    corner(keyBtn, Theme.Radius.Row)
    stroke(keyBtn, Theme.Colors.Stroke, 1, 0.55)

    local keyLabel = lbl(keyBtn, {
        Text = self.Key.Name,
        Size = UDim2.new(1, 0, 1, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 6,
    })

    keyBtn.MouseButton1Click:Connect(function()
        self._listening = true
        keyLabel.Text = "..."
        keyLabel.TextColor3 = Theme.Colors.AccentLight
    end)

    local conn = UserInputService.InputBegan:Connect(function(input, gp)
        if not self._listening then return end
        if gp then return end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            self._listening = false
            self.Key = input.KeyCode
            keyLabel.Text = input.KeyCode.Name
            keyLabel.TextColor3 = Theme.Colors.Text
            task.spawn(self.Callback, input.KeyCode)
        end
    end)

    self.Row = row
    self.KeyButton = keyBtn
    self.KeyLabel = keyLabel
    self.Instance = row

    function self:Set(keycode)
        self.Key = keycode
        keyLabel.Text = keycode.Name
    end

    function self:Get()
        return self.Key
    end

    function self:Destroy()
        pcall(function() conn:Disconnect() end)
        row:Destroy()
    end

    section:AddRow(self)
    return self
end

Element.Divider = {}
Element.Divider.__index = Element.Divider

function Element.Divider.new(section, opts)
    opts = opts or {}
    local self = setmetatable({}, Element.Divider)

    local row = frame(section.Container, {
        Name = "Divider",
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundTransparency = 1,
        ZIndex = 4,
    })

    local line = frame(row, {
        Name = "Line",
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0.5, -0.5),
        BackgroundColor3 = Theme.Colors.Stroke,
        BackgroundTransparency = 0.55,
        ZIndex = 5,
    })

    self.Row = row
    self.Line = line
    self.Instance = row

    section:AddRow(self)
    return self
end

return Main
