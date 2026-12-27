local Packages = ...
local Theme = Packages.Bundles:Import("UI/Theme.luau")
local Effects = Packages.Bundles:Import("UI/Effects.luau")

local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")

local Intro = {}
Intro.__index = Intro

local DEFAULT_LOGO = "rbxassetid://84913670264790"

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
    self._pulseT = 0

    self.Title    = opts.Title    or "ONYX"
    self.Subtitle = opts.Subtitle or "BLOX FRUITS"
    self.Version  = opts.Version  or "v1.0"
    self.Logo     = opts.Logo     or DEFAULT_LOGO
    self.BlurSize = opts.Blur     or 22
    self.Parent   = opts.Parent   or getGuiParent()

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
    Effects.corner(card, Theme.Radius.Card)
    Effects.applyGlass(card, 1)
    local glassGrad = card:FindFirstChildOfClass("UIGradient")
    if glassGrad then glassGrad.Enabled = false end

    Effects.applyShadow(card, 18, 0.42)

    local border = Effects.applyAnimatedBorder(card, 120, 2, true)
    border.Stroke.Transparency = 1
    if border.Inner then border.Inner.Transparency = 1 end
    self.Border = border

    self.Card = card
    self._initialGlassGrad = glassGrad

    local slot = Instance.new("Frame")
    slot.Name = "LogoSlot"
    slot.Size = UDim2.new(0, 92, 0, 92)
    slot.AnchorPoint = Vector2.new(0.5, 0)
    slot.Position = UDim2.new(0.5, 0, 0, 26)
    slot.BackgroundTransparency = 1
    slot.ZIndex = 3
    slot.Parent = card
    self.LogoSlot = slot

    local logo = Instance.new("ImageLabel")
    logo.Name = "Logo"
    logo.Size = UDim2.new(1, 0, 1, 0)
    logo.BackgroundTransparency = 1
    logo.Image = self.Logo
    logo.ScaleType = Enum.ScaleType.Fit
    logo.ImageTransparency = 1
    logo.ZIndex = 4
    logo.Parent = slot
    self.LogoImage = logo

    task.spawn(function()
        pcall(function() ContentProvider:PreloadAsync({ logo }) end)
        task.wait(0.25)
        if not self._alive then return end
        local loaded = logo.IsLoaded and logo.ImageRectSize.Magnitude > 0
        if not loaded then
            pcall(function() logo:Destroy() end)
            self.LogoImage = nil
            local diamond = Effects.buildDiamondLogo(slot, 92, 4)
            diamond.BackgroundTransparency = 1
            self.DiamondLogo = diamond
            if diamond:FindFirstChild("OnyxLogo") then end
            Effects.tween(diamond, { BackgroundTransparency = 0.15 }, 0.25)
            local g = diamond:FindFirstChildOfClass("UIStroke")
            if g then Effects.tween(g, { Transparency = 0.15 }, 0.25) end
        end
    end)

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
    Effects.corner(bar, 999)

    local fill = makeFrame(bar, {
        Name = "Fill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Colors.Accent,
        ZIndex = 4,
    })
    Effects.corner(fill, 999)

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

    self.Blur = Effects.createBlur(0)
end

function Intro:_appear()
    Effects.tween(self.Blur, { Size = self.BlurSize }, 0.30)
    Effects.tween(self.Backdrop, { BackgroundTransparency = Theme.Transparency.Backdrop }, 0.30)
    Effects.tween(self.Card, {
        BackgroundTransparency = Theme.Transparency.Glass,
        Size = UDim2.new(0, Theme.Size.CardWidth, 0, Theme.Size.CardHeight),
    }, 0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    Effects.tween(self.Border.Stroke, { Transparency = 0 }, 0.30)
    if self.Border.Inner then
        Effects.tween(self.Border.Inner, { Transparency = 0.72 }, 0.30)
    end

    task.delay(0.10, function()
        if not self._alive or self._complete or self._failed then return end
        Effects.tween(self.TitleLabel,    { TextTransparency = 0 }, 0.25)
        Effects.tween(self.SubtitleLabel, { TextTransparency = 0 }, 0.25)
        Effects.tween(self.StatusLabel,   { TextTransparency = 0 }, 0.25)
        Effects.tween(self.PctLabel,      { TextTransparency = 0 }, 0.25)
        Effects.tween(self.VersionLabel,  { TextTransparency = 0 }, 0.25)
        if self.LogoImage then
            Effects.tween(self.LogoImage, { ImageTransparency = 0 }, 0.25)
        end
    end)

    self:_startPulse()
end

function Intro:_startPulse()
    if self._heartbeat then return end
    local token = {}
    self._pulseToken = token
    self._pulseT = 0
    self._heartbeat = RunService.Heartbeat:Connect(function(dt)
        if not self._alive or self._pulseToken ~= token then
            if self._heartbeat then
                pcall(function() self._heartbeat:Disconnect() end)
                self._heartbeat = nil
            end
            return
        end
        self._pulseT = self._pulseT + dt
    end)
end

function Intro:_stopPulse()
    self._pulseToken = nil
    if self._heartbeat then
        pcall(function() self._heartbeat:Disconnect() end)
        self._heartbeat = nil
    end
end

function Intro:SetProgress(pct, text)
    if not self._alive or self._complete then return end
    pct = math.clamp(pct or 0, 0, 1)
    self._pct = pct
    Effects.tween(self.Fill, { Size = UDim2.new(pct, 0, 1, 0) }, 0.25)
    self.PctLabel.Text = string.format("%d%%", math.floor(pct * 100 + 0.5))
    if text then self:_setStatus(text) end
end

function Intro:_setStatus(text)
    if not self._alive then return end
    if self.StatusLabel.Text == text then return end
    self._statusGen = self._statusGen + 1
    local gen = self._statusGen
    local label = self.StatusLabel
    Effects.tween(label, { TextTransparency = 1 }, 0.08)
    task.delay(0.08, function()
        if gen ~= self._statusGen then return end
        if not label.Parent then return end
        label.Text = text
        Effects.tween(label, { TextTransparency = 0 }, 0.12)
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
    self:_stopPulse()
    self.Border.Gradient.Color = ColorSequence.new(Theme.Colors.Danger)
    self.Border.Gradient.Rotation = 0
    Effects.tween(self.Fill, { BackgroundColor3 = Theme.Colors.Danger }, 0.15)
    Effects.tween(self.StatusLabel, { TextColor3 = Theme.Colors.Danger }, 0.15)
    self:_setStatus(msg or "Error")
end

function Intro:Complete()
    if not self._alive or self._complete then return end
    self._complete = true
    self:_stopPulse()

    Effects.tween(self.Fill, { Size = UDim2.new(1, 0, 1, 0) }, 0.15)
    self.PctLabel.Text = "100%"
    self:_setStatus("Ready.")

    task.wait(0.20)
    self._alive = false

    Effects.tween(self.Backdrop,      { BackgroundTransparency = 1 }, 0.30)
    Effects.tween(self.Card,          { BackgroundTransparency = 1 }, 0.30)
    Effects.tween(self.TitleLabel,    { TextTransparency = 1 },      0.30)
    Effects.tween(self.SubtitleLabel, { TextTransparency = 1 },      0.30)
    Effects.tween(self.Bar,           { BackgroundTransparency = 1 }, 0.30)
    Effects.tween(self.Fill,          { BackgroundTransparency = 1 }, 0.30)
    Effects.tween(self.StatusLabel,   { TextTransparency = 1 },      0.30)
    Effects.tween(self.PctLabel,      { TextTransparency = 1 },      0.30)
    Effects.tween(self.VersionLabel,  { TextTransparency = 1 },      0.30)
    Effects.tween(self.Border.Stroke, { Transparency = 1 },          0.30)
    if self.Border.Inner then
        Effects.tween(self.Border.Inner, { Transparency = 1 },       0.30)
    end
    if self.LogoImage then
        Effects.tween(self.LogoImage, { ImageTransparency = 1 },     0.30)
    end
    if self.DiamondLogo then
        Effects.tween(self.DiamondLogo, { BackgroundTransparency = 1 }, 0.30)
    end
    Effects.tween(self.Blur,          { Size = 0 },                  0.30)

    task.wait(0.35)

    self.Border:Destroy()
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
    self:_stopPulse()
    if self.Border then self.Border:Destroy() end
    if self.Gui then
        self.Gui:Destroy()
        self.Gui = nil
    end
    Effects.destroyBlur(self.Blur)
    self.Blur = nil
end

function Intro:IsVisible()
    return self._alive and self.Gui ~= nil
end

return Intro
