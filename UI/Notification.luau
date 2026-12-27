local Packages = ...
local Theme = Packages.Bundles:Import("UI/Theme.luau")
local Effects = Packages.Bundles:Import("UI/Effects.luau")

local Players = game:GetService("Players")

local Notification = {}
local queue = {}
local active = false

local function getParent()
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

local function processQueue()
    if active then return end
    active = true
    task.spawn(function()
        while #queue > 0 do
            local item = table.remove(queue, 1)
            local parent = getParent()
            if not parent then continue end

            local gui = Instance.new("ScreenGui")
            gui.Name = "ONYX_Notify"
            gui.IgnoreGuiInset = true
            gui.DisplayOrder = 1001
            gui.ResetOnSpawn = false
            gui.Parent = parent

            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(0, 240, 0, 58)
            frame.Position = UDim2.new(1, -260, 0, 80)
            frame.BackgroundColor3 = Theme.Colors.Glass
            frame.BackgroundTransparency = 0.15
            frame.BorderSizePixel = 0
            frame.ZIndex = 5
            frame.Parent = gui

            Effects.corner(frame, 10)
            Effects.applyShadow(frame, 10, 0.45)
            local strokeColor = item.kind == "danger" and Theme.Colors.Danger
                or item.kind == "success" and Theme.Colors.Success
                or Theme.Colors.Accent
            Effects.stroke(frame, strokeColor, 1.5, 0.25)

            local accent = Instance.new("Frame")
            accent.Size = UDim2.new(0, 3, 0.65, 0)
            accent.Position = UDim2.new(0, 0, 0.175, 0)
            accent.BackgroundColor3 = strokeColor
            accent.BorderSizePixel = 0
            accent.ZIndex = 6
            accent.Parent = frame
            Effects.corner(accent, 2)

            local title = Instance.new("TextLabel")
            title.BackgroundTransparency = 1
            title.Text = item.title or "ONYX"
            title.Size = UDim2.new(1, -22, 0, 18)
            title.Position = UDim2.new(0, 14, 0, 8)
            title.Font = Theme.Font.Bold
            title.TextSize = 12
            title.TextColor3 = strokeColor
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.ZIndex = 6
            title.Parent = frame

            local body = Instance.new("TextLabel")
            body.BackgroundTransparency = 1
            body.Text = item.text or ""
            body.Size = UDim2.new(1, -22, 0, 24)
            body.Position = UDim2.new(0, 14, 0, 26)
            body.Font = Theme.Font.Medium
            body.TextSize = 11
            body.TextColor3 = Theme.Colors.TextDim
            body.TextXAlignment = Enum.TextXAlignment.Left
            body.TextWrapped = true
            body.ZIndex = 6
            body.Parent = frame

            Effects.tween(frame, { Position = UDim2.new(1, -260, 0, 80) }, 0.2)
            task.wait(2.5)
            Effects.tween(frame, { Position = UDim2.new(1, 40, 0, 80) }, 0.25)
            task.wait(0.28)
            gui:Destroy()
        end
        active = false
    end)
end

function Notification.show(text, kind, title)
    table.insert(queue, {
        text = text or "",
        kind = kind or "info",
        title = title or "ONYX",
    })
    processQueue()
end

return Notification