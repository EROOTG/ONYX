local Packages = ...
local Theme = Packages.Bundles:Import("UI/Theme.luau")

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ContentProvider = game:GetService("ContentProvider")

local Effects = {}

Effects.LOGO_ID = "rbxassetid://84913670264790"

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
        ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 34, 54)),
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
        ColorSequenceKeypoint.new(1, Theme.Colors.AccentViolet or Theme.Colors.AccentDim),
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
        ColorSequenceKeypoint.new(1, Theme.Colors.AccentViolet or Theme.Colors.AccentDim),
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

function Effects.buildLogo(parent, size, zIndex, imageId)
    local z = zIndex or 4
    local holder = Instance.new("Frame")
    holder.Name = "LogoHolder"
    holder.Size = UDim2.new(0, size, 0, size)
    holder.BackgroundTransparency = 1
    holder.BorderSizePixel = 0
    holder.ZIndex = z
    holder.Parent = parent

    local img = Instance.new("ImageLabel")
    img.Name = "LogoImage"
    img.Size = UDim2.new(1, 0, 1, 0)
    img.BackgroundTransparency = 1
    img.Image = imageId or Effects.LOGO_ID
    img.ScaleType = Enum.ScaleType.Fit
    img.ZIndex = z
    img.Parent = holder

    local fallback = nil
    local grad = nil

    task.spawn(function()
        pcall(function() ContentProvider:PreloadAsync({ img }) end)
        task.wait(0.20)
        local ok = img and img.Parent and img.IsLoaded and img.ImageRectSize.Magnitude > 0
        if not ok then
            if img then
                pcall(function() img:Destroy() end)
            end
            fallback, grad = Effects.buildDiamondLogo(holder, size, z)
            fallback.Size = UDim2.new(1, 0, 1, 0)
        end
    end)

    return holder, img, grad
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

function Effects.drawIcon(parent, kind, color)
    local c = color or Theme.Colors.TextDim
    local box = Instance.new("Frame")
    box.Name = "Icon_" .. tostring(kind)
    box.Size = UDim2.new(0, 16, 0, 16)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.ZIndex = 5
    box.Parent = parent

    local function part(x, y, w, h, rot, rad)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.new(0.5, x, 0.5, y)
        f.Size = UDim2.new(0, w, 0, h)
        f.BackgroundColor3 = c
        f.BorderSizePixel = 0
        f.Rotation = rot or 0
        f.ZIndex = 6
        f.Parent = box
        Effects.corner(f, rad or 1)
        return f
    end

    if kind == "home" then
        part(0, 2, 2, 2, 45, 0)
        part(-3, 3, 2, 6, 0, 1)
        part(3, 3, 2, 6, 0, 1)
        part(0, 4, 6, 5, 0, 1)
    elseif kind == "farm" then
        part(-2, 0, 3, 3, 0, 1)
        part(-2, 4, 3, 6, 0, 1)
        part(0, -3, 8, 2, 0, 1)
    elseif kind == "teleport" then
        part(0, 0, 8, 2, 0, 1)
        part(0, -3, 2, 6, 35, 1)
        part(0, 3, 2, 6, -35, 1)
    elseif kind == "boss" then
        part(0, -2, 10, 3, 0, 1)
        part(-4, 2, 3, 5, 0, 1)
        part(4, 2, 3, 5, 0, 1)
        part(0, 4, 4, 4, 0, 1)
    elseif kind == "material" then
        part(0, 0, 10, 9, 0, 2)
        part(0, -1, 7, 2, 0, 1)
    elseif kind == "sea" then
        part(-3, 0, 5, 2, 0, 1)
        part(2, 1, 5, 2, 0, 1)
        part(-2, 4, 6, 2, 0, 1)
    elseif kind == "raid" then
        part(0, 2, 7, 6, 45, 1)
        part(0, -3, 5, 4, 0, 1)
    elseif kind == "fruit" then
        part(0, 1, 9, 9, 0, 5)
        part(2, -4, 2, 4, 25, 1)
    elseif kind == "esp" then
        part(0, 0, 10, 6, 0, 3)
        part(0, 0, 3, 3, 0, 2)
    elseif kind == "config" then
        part(0, 0, 8, 8, 45, 2)
        part(0, 0, 4, 4, 45, 1)
    else
        part(0, 0, 6, 6, 0, 2)
    end

    return box
end

return Effects
