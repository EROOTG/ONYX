local Packages = ...
local Theme = Packages.Bundles:Import("UI/Theme.luau")

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Effects = {}

function Effects.tween(inst, props, dur, style, dir)
    local info = TweenInfo.new(
        dur or Theme.Anim.Fast,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(inst, info, props)
    t:Play()
    return t
end

function Effects.corner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or Theme.Radius.Row)
    c.Parent = inst
    return c
end

function Effects.stroke(inst, color, thickness, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Colors.Stroke
    s.Thickness = thickness or 1
    s.Transparency = trans or Theme.Transparency.Stroke
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

function Effects.applyShadow(parent, inset, transparency)
    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://6014261993"
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceCenter = Rect.new(49, 49, 450, 450)
    shadow.ImageColor3 = Theme.Colors.Shadow
    shadow.ImageTransparency = transparency or 0.45
    local s = inset or 18
    shadow.Size = UDim2.new(1, s * 2, 1, s * 2)
    shadow.Position = UDim2.new(0, -s, 0, -s)
    shadow.ZIndex = parent.ZIndex - 1
    shadow.Parent = parent
    return shadow
end

function Effects.applyGlass(frame, transparency)
    frame.BackgroundColor3 = Theme.Colors.Glass
    frame.BackgroundTransparency = transparency or Theme.Transparency.Glass
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 38, 62)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(13, 19, 31)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 13, 22)),
    })
    g.Rotation = 135
    g.Parent = frame
    return g
end

function Effects.applyAnimatedBorder(frame, speed, thickness, withInner)
    local strokeObj = Effects.stroke(frame, Color3.fromRGB(255, 255, 255), thickness or 1.5, 0.15)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Colors.AccentLight),
        ColorSequenceKeypoint.new(0.5, Theme.Colors.Accent),
        ColorSequenceKeypoint.new(1, Theme.Colors.AccentViolet),
    })
    grad.Rotation = 0
    grad.Parent = strokeObj

    local inner = nil
    if withInner then
        inner = Instance.new("UIStroke")
        inner.Thickness = 1
        inner.Color = Color3.fromRGB(255, 255, 255)
        inner.Transparency = 0.84
        inner.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        inner.Parent = frame
    end

    local conn = RunService.Heartbeat:Connect(function(dt)
        if not grad.Parent then return end
        grad.Rotation = (grad.Rotation + (speed or 90) * dt) % 360
    end)

    local handle = {
        Stroke = strokeObj,
        Gradient = grad,
        Inner = inner,
        Connection = conn,
    }

    function handle:Destroy()
        if self.Connection then
            pcall(function() self.Connection:Disconnect() end)
            self.Connection = nil
        end
        if self.Stroke then
            pcall(function() self.Stroke:Destroy() end)
            self.Stroke = nil
        end
        if self.Inner then
            pcall(function() self.Inner:Destroy() end)
            self.Inner = nil
        end
    end

    return handle
end

function Effects.createBlur(size)
    local b = Lighting:FindFirstChild("ONYX_Blur")
    if not b then
        b = Instance.new("BlurEffect")
        b.Name = "ONYX_Blur"
        b.Size = 0
        b.Parent = Lighting
    end
    if size then
        Effects.tween(b, { Size = size }, 0.30)
    end
    return b
end

function Effects.destroyBlur(blur)
    if blur and blur.Parent then
        Effects.tween(blur, { Size = 0 }, 0.30)
        task.delay(0.34, function()
            if blur and blur.Parent then
                blur:Destroy()
            end
        end)
    end
end

function Effects.buildDiamondLogo(parent, size, zIndex)
    local z = zIndex or 4
    local box = Instance.new("Frame")
    box.Name = "OnyxLogo"
    box.Size = UDim2.new(0, size, 0, size)
    box.BackgroundColor3 = Color3.fromRGB(12, 20, 34)
    box.BackgroundTransparency = 0.15
    box.BorderSizePixel = 0
    box.ZIndex = z
    box.Parent = parent
    Effects.corner(box, math.floor(size * 0.28))

    local outerStroke = Effects.stroke(box, Color3.fromRGB(255, 255, 255), 1.5, 0.15)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Colors.AccentLight),
        ColorSequenceKeypoint.new(0.5, Theme.Colors.Accent),
        ColorSequenceKeypoint.new(1, Theme.Colors.AccentViolet),
    })
    grad.Rotation = 35
    grad.Parent = outerStroke

    local diamondOuter = Instance.new("Frame")
    diamondOuter.Size = UDim2.new(0.56, 0, 0.56, 0)
    diamondOuter.AnchorPoint = Vector2.new(0.5, 0.5)
    diamondOuter.Position = UDim2.new(0.5, 0, 0.5, 0)
    diamondOuter.BackgroundColor3 = Theme.Colors.Accent
    diamondOuter.BackgroundTransparency = 0.72
    diamondOuter.Rotation = 45
    diamondOuter.BorderSizePixel = 0
    diamondOuter.ZIndex = z + 1
    diamondOuter.Parent = box
    Effects.corner(diamondOuter, 3)
    Effects.stroke(diamondOuter, Theme.Colors.AccentLight, 1.2, 0.25)

    local diamondCore = Instance.new("Frame")
    diamondCore.Size = UDim2.new(0.24, 0, 0.24, 0)
    diamondCore.AnchorPoint = Vector2.new(0.5, 0.5)
    diamondCore.Position = UDim2.new(0.5, 0, 0.5, 0)
    diamondCore.BackgroundColor3 = Theme.Colors.AccentLight
    diamondCore.Rotation = 45
    diamondCore.BorderSizePixel = 0
    diamondCore.ZIndex = z + 2
    diamondCore.Parent = box
    Effects.corner(diamondCore, 2)

    return box, grad
end

function Effects.drawMinus(parent, color)
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0, 11, 0, 2)
    line.Position = UDim2.new(0.5, -5.5, 0.5, -1)
    line.BackgroundColor3 = color or Theme.Colors.Text
    line.BorderSizePixel = 0
    line.ZIndex = 5
    line.Parent = parent
    Effects.corner(line, 1)
    return line
end

function Effects.drawClose(parent, color)
    local c = color or Theme.Colors.Text
    local a = Instance.new("Frame")
    a.Size = UDim2.new(0, 11, 0, 2)
    a.AnchorPoint = Vector2.new(0.5, 0.5)
    a.Position = UDim2.new(0.5, 0, 0.5, 0)
    a.BackgroundColor3 = c
    a.BorderSizePixel = 0
    a.Rotation = 45
    a.ZIndex = 5
    a.Parent = parent
    Effects.corner(a, 1)

    local b = Instance.new("Frame")
    b.Size = UDim2.new(0, 11, 0, 2)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.Position = UDim2.new(0.5, 0, 0.5, 0)
    b.BackgroundColor3 = c
    b.BorderSizePixel = 0
    b.Rotation = -45
    b.ZIndex = 5
    b.Parent = parent
    Effects.corner(b, 1)
    return a, b
end

function Effects.drawChevron(parent, color)
    local c = color or Theme.Colors.TextDim
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 14, 0, 14)
    box.Position = UDim2.new(1, -24, 0.5, -7)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.ZIndex = 6
    box.Parent = parent

    local left = Instance.new("Frame")
    left.Size = UDim2.new(0, 6, 0, 1.5)
    left.AnchorPoint = Vector2.new(0.5, 0.5)
    left.Position = UDim2.new(0.3, 0, 0.45, 0)
    left.BackgroundColor3 = c
    left.BorderSizePixel = 0
    left.Rotation = 42
    left.ZIndex = 6
    left.Parent = box
    Effects.corner(left, 1)

    local right = Instance.new("Frame")
    right.Size = UDim2.new(0, 6, 0, 1.5)
    right.AnchorPoint = Vector2.new(0.5, 0.5)
    right.Position = UDim2.new(0.7, 0, 0.45, 0)
    right.BackgroundColor3 = c
    right.BorderSizePixel = 0
    right.Rotation = -42
    right.ZIndex = 6
    right.Parent = box
    Effects.corner(right, 1)

    return box
end

return Effects