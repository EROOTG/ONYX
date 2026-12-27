local Packages = ...
local Theme = Packages.Bundles:Import("UI/Theme.luau")
local Effects = Packages.Bundles:Import("UI/Effects.luau")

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

local DEFAULT_ICON_KIND = {
    Home = "home",
    ["Farm Level"] = "farm",
    Farm = "farm",
    ["Farm Mastery"] = "farm",
    ["Farm Bone"] = "farm",
    ["Farm Fragment"] = "farm",
    ["Farm Chest"] = "farm",
    Teleport = "teleport",
    ["Boss Farm"] = "boss",
    ["Material Farm"] = "material",
    ["Sea Events"] = "sea",
    Raid = "raid",
    Fruit = "fruit",
    ESP = "esp",
    Misc = "config",
    Config = "config",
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
    Effects.corner(root, Theme.Radius.Window)
    Effects.applyGlass(root, Theme.Transparency.Glass)
    Effects.applyShadow(root, 22, 0.38)
    local borderHandle = Effects.applyAnimatedBorder(root, 90, 1.5, true)
    self.BorderHandle = borderHandle
    self.Root = root

    Effects.tween(root, { Size = UDim2.new(0, W, 0, H) }, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local titleBar = frame(root, {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, Theme.Size.HeaderHeight),
        BackgroundTransparency = 1,
        ZIndex = 2,
    })
    self.TitleBar = titleBar

    local logoHolder, logoImg, logoDiamondGrad = Effects.buildLogo(titleBar, 34, 3)
    logoHolder.Position = UDim2.new(0, 14, 0.5, -17)
    self.LogoImg = logoImg
    self.LogoGrad = logoDiamondGrad

    lbl(titleBar, {
        Name = "Title",
        Text = opts.Title or "ONYX",
        Size = UDim2.new(1, -140, 0, 20),
        Position = UDim2.new(0, 56, 0, 7),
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
        Position = UDim2.new(0, 56, 0, 27),
        TextSize = 11,
        TextColor3 = Theme.Colors.AccentLight,
        TextTransparency = 0.25,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    })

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
    Effects.corner(closeBtn, Theme.Radius.Small)
    Effects.stroke(closeBtn, Theme.Colors.Stroke, 1, 0.55)
    Effects.drawClose(closeBtn, Theme.Colors.Text)
    closeBtn.MouseEnter:Connect(function()
        Effects.tween(closeBtn, { BackgroundColor3 = Theme.Colors.Danger, BackgroundTransparency = 0.15 }, Theme.Anim.Fast)
    end)
    closeBtn.MouseLeave:Connect(function()
        Effects.tween(closeBtn, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.35 }, Theme.Anim.Fast)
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
    Effects.corner(minBtn, Theme.Radius.Small)
    Effects.stroke(minBtn, Theme.Colors.Stroke, 1, 0.55)
    Effects.drawMinus(minBtn, Theme.Colors.Text)
    minBtn.MouseEnter:Connect(function()
        Effects.tween(minBtn, { BackgroundColor3 = Theme.Colors.Surface3, BackgroundTransparency = 0.2 }, Theme.Anim.Fast)
    end)
    minBtn.MouseLeave:Connect(function()
        Effects.tween(minBtn, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.35 }, Theme.Anim.Fast)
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
    Effects.corner(statusDot, 4)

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
        if self._destroyed or not self.LogoGrad then return end
        self.LogoGrad.Rotation = (self.LogoGrad.Rotation + 65 * dt) % 360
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
    Effects.corner(fab, 14)
    Effects.stroke(fab, Theme.Colors.Accent, 1.5, 0.35)

    local holder, img, grad = Effects.buildLogo(fab, 42, 11)
    holder.AnchorPoint = Vector2.new(0.5, 0.5)
    holder.Position = UDim2.new(0.5, 0, 0.5, 0)
    self.Fab = fab
    self.FabGrad = grad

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

function Window:MakeTab(name, iconKind)
    local tab = Tab._new(self, name, iconKind)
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
    if self.BorderHandle then
        self.BorderHandle:Destroy()
        self.BorderHandle = nil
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

function Tab._new(window, name, iconKind)
    local self = setmetatable({}, Tab)
    self.Window = window
    self.Name = name
    self._sections = {}
    self._connections = {}

    local kind = iconKind or DEFAULT_ICON_KIND[name] or "config"

    local b = btn(window.TabScroll, {
        Name = "Tab_" .. name,
        Size = UDim2.new(1, 0, 0, Theme.Size.TabHeight),
        BackgroundColor3 = Theme.Colors.Surface,
        BackgroundTransparency = 0.85,
        ZIndex = 4,
    })
    Effects.corner(b, Theme.Radius.Tab)
    local tabStroke = Effects.stroke(b, Theme.Colors.AccentLight, 1, 1)

    local iconHolder = frame(b, {
        Name = "IconHolder",
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 11, 0.5, -8),
        BackgroundTransparency = 1,
        ZIndex = 5,
    })
    local icon = Effects.drawIcon(iconHolder, kind, Theme.Colors.TextDim)

    local l = lbl(b, {
        Name = "Label",
        Text = name,
        Size = UDim2.new(1, -42, 1, 0),
        Position = UDim2.new(0, 36, 0, 0),
        TextSize = Theme.FontSize.Tab,
        TextColor3 = Theme.Colors.TextDim,
        ZIndex = 5,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    self.Button = b
    self.Stroke = tabStroke
    self.Icon = icon
    self.Label = l

    table.insert(self._connections, b.MouseEnter:Connect(function()
        if window._activeTab ~= self then
            Effects.tween(b, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.55 }, Theme.Anim.Fast)
            Effects.tween(l, { TextColor3 = Theme.Colors.Text }, Theme.Anim.Fast)
        end
    end))
    table.insert(self._connections, b.MouseLeave:Connect(function()
        if window._activeTab ~= self then
            Effects.tween(b, { BackgroundColor3 = Theme.Colors.Surface, BackgroundTransparency = 0.85 }, Theme.Anim.Fast)
            Effects.tween(l, { TextColor3 = Theme.Colors.TextDim }, Theme.Anim.Fast)
        end
    end))
    table.insert(self._connections, b.MouseButton1Click:Connect(function()
        window:_selectTab(self)
    end))

    local page = Instance.new("ScrollingFrame")
    page.Name = "Page_" .. name
    page.Size = UDim2.new(1, -18, 1, -18)
    page.Position = UDim2.new(0, 9, 0, 9)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.Colors.Accent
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
        Effects.tween(self.Button, { BackgroundColor3 = Theme.Colors.AccentDim, BackgroundTransparency = 0.58 }, Theme.Anim.Fast)
        Effects.tween(self.Stroke, { Transparency = 0.25 }, Theme.Anim.Fast)
        Effects.tween(self.Label, { TextColor3 = Theme.Colors.Text }, Theme.Anim.Fast)
        if self.Icon then
            for _, d in ipairs(self.Icon:GetChildren()) do
                if d:IsA("Frame") then
                    Effects.tween(d, { BackgroundColor3 = Theme.Colors.AccentLight }, Theme.Anim.Fast)
                end
            end
        end
    else
        self.Page.Visible = false
        Effects.tween(self.Button, { BackgroundColor3 = Theme.Colors.Surface, BackgroundTransparency = 0.85 }, Theme.Anim.Fast)
        Effects.tween(self.Stroke, { Transparency = 1 }, Theme.Anim.Fast)
        Effects.tween(self.Label, { TextColor3 = Theme.Colors.TextDim }, Theme.Anim.Fast)
        if self.Icon then
            for _, d in ipairs(self.Icon:GetChildren()) do
                if d:IsA("Frame") then
                    Effects.tween(d, { BackgroundColor3 = Theme.Colors.TextDim }, Theme.Anim.Fast)
                end
            end
        end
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
    Effects.corner(container, Theme.Radius.Card)
    Effects.stroke(container, Theme.Colors.Stroke, 1, Theme.Transparency.Stroke)

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, Theme.Size.SectionPad)
    padding.PaddingBottom = UDim.new(0, Theme.Size.SectionPad)
    padding.PaddingLeft = UDim.new(0, Theme.Size.SectionPad)
    padding.PaddingRight = UDim.new(0, Theme.Size.SectionPad)
    padding.Parent = container

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 7)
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
        BackgroundTransparency = 0.15,
        ZIndex = 5,
    })
    Effects.corner(b, Theme.Radius.Row)
    Effects.stroke(b, Theme.Colors.Stroke, 1, 0.45)

    lbl(b, {
        Text = opts.Name or "Button",
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })

    b.MouseEnter:Connect(function()
        Effects.tween(b, { BackgroundColor3 = Theme.Colors.Surface3, BackgroundTransparency = 0.08 }, Theme.Anim.Fast)
    end)
    b.MouseLeave:Connect(function()
        Effects.tween(b, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.15 }, Theme.Anim.Fast)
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
        Size = UDim2.new(1, -54, 1, 0),
        Position = UDim2.new(0, 4, 0, 0),
        TextSize = Theme.FontSize.Row,
        TextColor3 = Theme.Colors.Text,
        ZIndex = 5,
    })

    local track = btn(row, {
        Name = "Track",
        Size = UDim2.new(0, 36, 0, 20),
        Position = UDim2.new(1, -40, 0.5, -10),
        BackgroundColor3 = Theme.Colors.Surface3,
        BackgroundTransparency = 0.1,
        ZIndex = 5,
    })
    Effects.corner(track, 10)

    local knob = frame(track, {
        Name = "Knob",
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = Theme.Colors.Text,
        ZIndex = 6,
    })
    Effects.corner(knob, 8)

    self.Row = row
    self.Track = track
    self.Knob = knob
    self.Instance = row

    local function refresh()
        if self.Value then
            Effects.tween(track, { BackgroundColor3 = Theme.Colors.Accent, BackgroundTransparency = 0 }, Theme.Anim.Fast)
            Effects.tween(knob, { Position = UDim2.new(1, -18, 0.5, -8) }, Theme.Anim.Fast)
        else
            Effects.tween(track, { BackgroundColor3 = Theme.Colors.Surface3, BackgroundTransparency = 0.1 }, Theme.Anim.Fast)
            Effects.tween(knob, { Position = UDim2.new(0, 2, 0.5, -8) }, Theme.Anim.Fast)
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
        Size = UDim2.new(1, 0, 0, 5),
        Position = UDim2.new(0, 0, 0, 28),
        BackgroundColor3 = Theme.Colors.Surface3,
        ZIndex = 5,
    })
    Effects.corner(track, 3)

    local fill = frame(track, {
        Name = "Fill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Colors.Accent,
        ZIndex = 6,
    })
    Effects.corner(fill, 3)

    local knob = frame(track, {
        Name = "Knob",
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, -6, 0.5, -6),
        BackgroundColor3 = Theme.Colors.Text,
        ZIndex = 7,
    })
    Effects.corner(knob, 6)

    self.Row = row
    self.Track = track
    self.Fill = fill
    self.Knob = knob
    self.ValueLabel = valLabel
    self.Instance = row

    local function refresh()
        local p = (self.Value - self.Min) / (self.Max - self.Min)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, -6, 0.5, -6)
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
    layout.Padding = UDim.new(0, 0)
    layout.Parent = row

    local header = btn(row, {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, Theme.Size.RowHeight),
        BackgroundColor3 = Theme.Colors.Surface2,
        BackgroundTransparency = 0.15,
        ZIndex = 5,
        LayoutOrder = 1,
    })
    Effects.corner(header, Theme.Radius.Row)
    Effects.stroke(header, Theme.Colors.Stroke, 1, 0.45)

    lbl(header, {
        Name = "Label",
        Text = self.Name,
        Size = UDim2.new(1, -115, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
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

    local arrowBox = Effects.drawChevron(header, Theme.Colors.TextDim)

    local optionsContainer = frame(row, {
        Name = "Options",
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = Theme.Colors.Surface,
        BackgroundTransparency = 0.1,
        ZIndex = 5,
        ClipsDescendants = true,
        LayoutOrder = 2,
    })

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
        Effects.corner(ob, Theme.Radius.Small)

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
            Effects.tween(ob, { BackgroundColor3 = Theme.Colors.Surface2, BackgroundTransparency = 0.15 }, Theme.Anim.Fast)
        end)
        ob.MouseLeave:Connect(function()
            Effects.tween(ob, { BackgroundColor3 = Theme.Colors.Surface, BackgroundTransparency = 0.35 }, Theme.Anim.Fast)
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
    Effects.tween(self.OptionsContainer, { Size = UDim2.new(1, 0, 0, self._optionsHeight) }, Theme.Anim.Fast)
    Effects.tween(self.ArrowBox, { Rotation = 180 }, Theme.Anim.Fast)
end

function Element.Dropdown:_close()
    if not self._open then return end
    self._open = false
    Effects.tween(self.OptionsContainer, { Size = UDim2.new(1, 0, 0, 0) }, Theme.Anim.Fast)
    Effects.tween(self.ArrowBox, { Rotation = 0 }, Theme.Anim.Fast)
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
    box.BackgroundTransparency = 0.15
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
    Effects.corner(box, Theme.Radius.Row)
    Effects.stroke(box, Theme.Colors.Stroke, 1, 0.45)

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
        BackgroundTransparency = 0.15,
        ZIndex = 5,
    })
    Effects.corner(keyBtn, Theme.Radius.Row)
    Effects.stroke(keyBtn, Theme.Colors.Stroke, 1, 0.45)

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

    UserInputService.InputBegan:Connect(function(input, gp)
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
