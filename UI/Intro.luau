local Packages = ...
local Theme = Packages.Bundles:Import("UI/Theme.luau")

local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local Lighting     = game:GetService("Lighting")

local Intro = {}
Intro.__index = Intro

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
    local Players = game:GetService("Players")
    local plr = Players.LocalPlayer
    if plr then
        local pg = plr:FindFirstChild("PlayerGui")
        if pg then return pg end
    end
    return game:GetService("CoreGui")
end

local function getBlur()
    local b = Lighting:FindFirstChild("ONYX_Blur")
    if not b then
        b = Instance.new("BlurEffect")
        b.Name = "ONYX_Blur"
        b.Size = 0
        b.Parent = Lighting
    end
    return b
end

local function tween(inst, props, duration, style, dir)
    local info = TweenInfo.new(
        duration or Theme.Anim.Fast,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(inst, info, props)
    t:Play()
    return t
end

local function makeFrame(parent, props)
    local f = Instance.new("Frame")
    f.BackgroundColor3 = Theme.Colors.Glass
    f.BorderSizePixel = 0
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then f[k] = v end
    end
    f.Parent = parent
    return f
end

local function makeText(parent, props)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.TextColor3 = Theme.Colors.Text
    t.Font = Theme.Font.Medium
    t.TextSize = Theme.FontSize.Row
    t.TextXAlignment = Enum.TextXAlignment.Center
    t.TextYAlignment = Enum.TextYAlignment.Center
    t.Text = ""
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then t[k] = v end
    end
    t.Parent = parent
    return t
end

function Intro.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Intro)
    self._alive = true
    self._complete = false
    self._failed = false
    self._steps = nil
    self._stepIndex = 0
    self._statusGen = 0
    self._pct = 0
    self._borderToken = nil
    self._heartbeat = nil
    self._pulseT = 0

    self.Title     = opts.Title    or "ONYX"
    self.Subtitle  = opts.Subtitle or "BLOX FRUITS"
    self.Version   = opts.Version  or "v1.0"
    self.BlurSize  = opts.Blur     or 22
    self.Parent    = opts.Parent   or getGuiParent()

    self:_build()
    self:_appear()

    return self
end

function Intro:_build()
    local gui = Instance.new("ScreenGui")
    gui.Name = "ONYX_Intro"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = self.Parent
    self.Gui = gui

    local backdrop = makeFrame(gui, {
        Name = "Backdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.Colors.Background,
        BackgroundTransparency = 1,
        ZIndex = 1,
    })
    self.Backdrop = backdrop

    local card = makeFrame(gui, {
        Name = "Card",
        Size = UDim2.new(0, Theme.Size.CardWidth * 0.94, 0, Theme.Size.CardHeight * 0.94),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.Colors.Glass,
        BackgroundTransparency = 1,
        ZIndex = 2,
    })

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, Theme.Radius.Card)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = Theme.Colors.Accent
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 1
    stroke.Parent = card

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Theme.Colors.Accent),
        ColorSequenceKeypoint.new(0.5, Theme.Colors.AccentLight),
        ColorSequenceKeypoint.new(1,   Theme.Colors.Accent),
    })
    strokeGrad.Rotation = 0
    strokeGrad.Parent = stroke

    local innerStroke = Instance.new("UIStroke")
    innerStroke.Thickness = 1
    innerStroke.Color = Color3.fromRGB(255, 255, 255)
    innerStroke.Transparency = 1
    innerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    innerStroke.Parent = card

    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://6014261993"
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceCenter = Rect.new(49, 49, 450, 450)
    shadow.ImageColor3 = Theme.Colors.Shadow
    shadow.ImageTransparency = 0.45
    shadow.Size = UDim2.new(1, 36, 1, 36)
    shadow.Position = UDim2.new(0, -18, 0, -18)
    shadow.ZIndex = 1
    shadow.Parent = card

    self.Card = card
    self.Stroke = stroke
    self.StrokeGrad = strokeGrad
    self.InnerStroke = innerStroke

    self:_buildOLogo(card)

    local title = makeText(card, {
        Name = "Title",
        Text = self.Title,
        Size = UDim2.new(1, 0, 0, 32),
        Position = UDim2.new(0, 0, 0, 126),
        Font = Theme.Font.Bold,
        TextSize = Theme.FontSize.Title,
        TextColor3 = Theme.Colors.Text,
        TextTransparency = 1,
        ZIndex = 3,
    })
    self.TitleLabel = title

    local subtitle = makeText(card, {
        Name = "Subtitle",
        Text = self.Subtitle,
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, 160),
        Font = Theme.Font.Medium,
        TextSize = Theme.FontSize.Subtitle,
        TextColor3 = Theme.Colors.TextDim,
        TextTransparency = 1,
        ZIndex = 3,
    })
    self.SubtitleLabel = subtitle

    local bar = makeFrame(card, {
        Name = "Bar",
        Size = UDim2.new(0, 360, 0, 5),
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 200),
        BackgroundColor3 = Theme.Colors.Surface2,
        ZIndex = 3,
        ClipsDescendants = true,
    })
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = bar

    local fill = makeFrame(bar, {
        Name = "Fill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Colors.Accent,
        ZIndex = 4,
    })
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Colors.Accent),
        ColorSequenceKeypoint.new(1, Theme.Colors.AccentLight),
    })
    fillGrad.Rotation = 0
    fillGrad.Parent = fill

    self.Bar = bar
    self.Fill = fill

    local status = makeText(card, {
        Name = "Status",
        Text = "Initializing...",
        Size = UDim2.new(0, 360, 0, 16),
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 214),
        TextSize = Theme.FontSize.Status,
        TextColor3 = Theme.Colors.TextDim,
        TextTransparency = 1,
        ZIndex = 3,
    })
    self.StatusLabel = status

    local pct = makeText(card, {
        Name = "Pct",
        Text = "0%",
        Size = UDim2.new(0, 360, 0, 14),
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 236),
        TextSize = Theme.FontSize.Pct,
        TextColor3 = Theme.Colors.TextMuted,
        TextTransparency = 1,
        ZIndex = 3,
    })
    self.PctLabel = pct

    local version = makeText(gui, {
        Name = "Version",
        Text = self.Version,
        Size = UDim2.new(0, 60, 0, 16),
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        TextSize = Theme.FontSize.Dim,
        TextColor3 = Theme.Colors.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTransparency = 1,
        ZIndex = 2,
    })
    self.VersionLabel = version

    self.Blur = getBlur()
end

function Intro:_buildOLogo(card)
    local container = Instance.new("Frame")
    container.Name = "OLogo"
    container.Size = UDim2.new(0, 88, 0, 88)
    container.AnchorPoint = Vector2.new(0.5, 0)
    container.Position = UDim2.new(0.5, 0, 0, 28)
    container.BackgroundTransparency = 1
    container.ZIndex = 3
    container.Parent = card
    self.OLogo = container

    local ring = Instance.new("Frame")
    ring.Name = "Ring"
    ring.Size = UDim2.new(1, 0, 1, 0)
    ring.BackgroundTransparency = 1
    ring.BorderSizePixel = 0
    ring.ZIndex = 3
    ring.Parent = container

    local ringCorner = Instance.new("UICorner")
    ringCorner.CornerRadius = UDim.new(1, 0)
    ringCorner.Parent = ring

    local ringStroke = Instance.new("UIStroke")
    ringStroke.Thickness = 4
    ringStroke.Color = Theme.Colors.Accent
    ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ringStroke.Transparency = 1
    ringStroke.Parent = ring

    local ringGrad = Instance.new("UIGradient")
    ringGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Theme.Colors.Accent),
        ColorSequenceKeypoint.new(0.5, Theme.Colors.AccentLight),
        ColorSequenceKeypoint.new(1,   Theme.Colors.Accent),
    })
    ringGrad.Rotation = 0
    ringGrad.Parent = ringStroke

    self.RingStroke = ringStroke
    self.RingStrokeGrad = ringGrad

    local inner = Instance.new("Frame")
    inner.Name = "Inner"
    inner.Size = UDim2.new(1, -22, 1, -22)
    inner.AnchorPoint = Vector2.new(0.5, 0.5)
    inner.Position = UDim2.new(0.5, 0, 0.5, 0)
    inner.BackgroundTransparency = 1
    inner.BorderSizePixel = 0
    inner.ZIndex = 3
    inner.Parent = container

    local innerCorner = Instance.new("UICorner")
    innerCorner.CornerRadius = UDim.new(1, 0)
    innerCorner.Parent = inner

    local innerRingStroke = Instance.new("UIStroke")
    innerRingStroke.Thickness = 1.5
    innerRingStroke.Color = Theme.Colors.Accent
    innerRingStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    innerRingStroke.Transparency = 1
    innerRingStroke.Parent = inner

    self.InnerRingStroke = innerRingStroke

    local core = Instance.new("Frame")
    core.Name = "Core"
    core.Size = UDim2.new(0, 16, 0, 16)
    core.AnchorPoint = Vector2.new(0.5, 0.5)
    core.Position = UDim2.new(0.5, 0, 0.5, 0)
    core.BackgroundColor3 = Theme.Colors.AccentLight
    core.BackgroundTransparency = 1
    core.BorderSizePixel = 0
    core.ZIndex = 4
    core.Parent = container

    local coreCorner = Instance.new("UICorner")
    coreCorner.CornerRadius = UDim.new(1, 0)
    coreCorner.Parent = core

    local coreScale = Instance.new("UIScale")
    coreScale.Scale = 0.9
    coreScale.Parent = core

    self.Core = core
    self.CoreScale = coreScale
end

function Intro:_appear()
    tween(self.Blur, { Size = self.BlurSize }, 0.30)
    tween(self.Backdrop, { BackgroundTransparency = Theme.Transparency.Backdrop }, 0.30)
    tween(self.Card, {
        BackgroundTransparency = Theme.Transparency.Glass,
        Size = UDim2.new(0, Theme.Size.CardWidth, 0, Theme.Size.CardHeight),
    }, 0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    tween(self.Stroke, { Transparency = 0 }, 0.30)
    tween(self.InnerStroke, { Transparency = 0.65 }, 0.30)

    task.delay(0.10, function()
        if not self._alive or self._complete or self._failed then return end
        tween(self.TitleLabel,    { TextTransparency = 0 }, 0.25)
        tween(self.SubtitleLabel, { TextTransparency = 0 }, 0.25)
        tween(self.StatusLabel,   { TextTransparency = 0 }, 0.25)
        tween(self.PctLabel,      { TextTransparency = 0 }, 0.25)
        tween(self.VersionLabel,  { TextTransparency = 0 }, 0.25)
        tween(self.RingStroke,    { Transparency = 0 }, 0.30)
        tween(self.InnerRingStroke, { Transparency = 0.45 }, 0.30)
        tween(self.Core,          { BackgroundTransparency = 0 }, 0.30)
    end)

    self:_startBorderAnim()
end

function Intro:_startBorderAnim()
    if self._heartbeat then return end
    local token = {}
    self._borderToken = token
    self._pulseT = 0
    self._heartbeat = RunService.Heartbeat:Connect(function(dt)
        if not self._alive or self._failed or self._borderToken ~= token then
            if self._heartbeat then
                pcall(function() self._heartbeat:Disconnect() end)
                self._heartbeat = nil
            end
            return
        end
        local speed = self._complete and 600 or 120
        self.StrokeGrad.Rotation = (self.StrokeGrad.Rotation + speed * dt) % 360

        local logoSpeed = self._complete and -600 or -80
        self.RingStrokeGrad.Rotation = (self.RingStrokeGrad.Rotation + logoSpeed * dt) % 360

        self._pulseT = self._pulseT + dt
        self.CoreScale.Scale = 0.9 + 0.18 * (0.5 + 0.5 * math.sin(self._pulseT * 4))
    end)
end

function Intro:_stopBorderAnim()
    self._borderToken = nil
    if self._heartbeat then
        pcall(function() self._heartbeat:Disconnect() end)
        self._heartbeat = nil
    end
end

function Intro:SetProgress(pct, text)
    if not self._alive or self._complete then return end
    pct = math.clamp(pct or 0, 0, 1)
    self._pct = pct
    tween(self.Fill, { Size = UDim2.new(pct, 0, 1, 0) }, 0.25)
    self.PctLabel.Text = string.format("%d%%", math.floor(pct * 100 + 0.5))
    if text then self:_setStatus(text) end
end

function Intro:_setStatus(text)
    if not self._alive then return end
    if self.StatusLabel.Text == text then return end
    self._statusGen = self._statusGen + 1
    local gen = self._statusGen
    local label = self.StatusLabel

    tween(label, { TextTransparency = 1 }, 0.08)
    task.delay(0.08, function()
        if gen ~= self._statusGen then return end
        if not label.Parent then return end
        label.Text = text
        tween(label, { TextTransparency = 0 }, 0.12)
    end)
end

function Intro:SetSteps(steps)
    self._steps = steps or {}
    self._stepIndex = 0
end

function Intro:NextStep(n)
    if not self._steps or #self._steps == 0 then return end
    n = n or 1
    self._stepIndex = math.clamp(self._stepIndex + n, 1, #self._steps)
    local step = self._steps[self._stepIndex]
    if step then self:SetProgress(step.pct, step.text) end
end

function Intro:Fail(msg)
    if not self._alive or self._complete then return end
    self._failed = true
    self:_stopBorderAnim()
    self.StrokeGrad.Color = ColorSequence.new(Theme.Colors.Danger)
    self.StrokeGrad.Rotation = 0
    self.RingStrokeGrad.Color = ColorSequence.new(Theme.Colors.Danger)
    self.RingStrokeGrad.Rotation = 0
    tween(self.Fill, { BackgroundColor3 = Theme.Colors.Danger }, 0.15)
    tween(self.Core, { BackgroundColor3 = Theme.Colors.Danger }, 0.15)
    tween(self.StatusLabel, { TextColor3 = Theme.Colors.Danger }, 0.15)
    self:_setStatus(msg or "Error")
end

function Intro:Complete()
    if not self._alive or self._complete then return end
    self._complete = true
    self:_stopBorderAnim()

    tween(self.Fill, { Size = UDim2.new(1, 0, 1, 0) }, 0.15)
    self.PctLabel.Text = "100%"
    self:_setStatus("Ready.")

    task.wait(0.20)
    self._alive = false

    tween(self.Backdrop,     { BackgroundTransparency = 1 }, 0.30)
    tween(self.Card,         { BackgroundTransparency = 1 }, 0.30)
    tween(self.TitleLabel,   { TextTransparency  = 1 },      0.30)
    tween(self.SubtitleLabel,{ TextTransparency  = 1 },      0.30)
    tween(self.Bar,          { BackgroundTransparency = 1 }, 0.30)
    tween(self.Fill,         { BackgroundTransparency = 1 }, 0.30)
    tween(self.StatusLabel,  { TextTransparency  = 1 },      0.30)
    tween(self.PctLabel,     { TextTransparency  = 1 },      0.30)
    tween(self.VersionLabel, { TextTransparency  = 1 },      0.30)
    tween(self.Stroke,       { Transparency = 1 },           0.30)
    tween(self.InnerStroke,  { Transparency = 1 },           0.30)
    tween(self.RingStroke,   { Transparency = 1 },           0.30)
    tween(self.InnerRingStroke, { Transparency = 1 },        0.30)
    tween(self.Core,         { BackgroundTransparency = 1 }, 0.30)
    tween(self.Blur,         { Size = 0 },                   0.30)

    task.wait(0.35)

    if self.Gui then
        self.Gui:Destroy()
        self.Gui = nil
    end
    if self.Blur and self.Blur.Parent then
        self.Blur:Destroy()
        self.Blur = nil
    end
end

function Intro:Destroy()
    self._alive = false
    self:_stopBorderAnim()
    if self.Gui then
        self.Gui:Destroy()
        self.Gui = nil
    end
    if self.Blur and self.Blur.Parent then
        tween(self.Blur, { Size = 0 }, 0.20)
        task.delay(0.25, function()
            if self.Blur and self.Blur.Parent then
                self.Blur:Destroy()
            end
            self.Blur = nil
        end)
    end
end

function Intro:IsVisible()
    return self._alive and self.Gui ~= nil
end

return Intro
