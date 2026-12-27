local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local WindSetup = {}

local WIND_URL = "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"

function WindSetup.Load()
    if getgenv().ONYX_WindUI then
        return getgenv().ONYX_WindUI
    end
    local src = game:HttpGet(WIND_URL .. "?t=" .. tostring(os.time()))
    local chunk, err = loadstring(src)
    if not chunk then
        error("[ONYX] WindUI compile fail: " .. tostring(err))
    end
    local WindUI = chunk()
    if not WindUI then
        error("[ONYX] WindUI load failed")
    end
    getgenv().ONYX_WindUI = WindUI
    return WindUI
end

function WindSetup.CreateWindow(opts)
    opts = opts or {}
    local WindUI = WindSetup.Load()

    local Window = WindUI:CreateWindow({
        Title = opts.Title or "ONYX",
        Author = opts.Author or "EROOTG",
        Icon = "solar:folder-2-bold-duotone",
        Theme = "Mellowsi",
        Size = UDim2.fromOffset(720, 520),
        HideSearchBar = false,
        Topbar = {
            Height = 44,
            ButtonsType = "Mac",
        },
        OpenButton = {
            Title = "ONYX",
            Enabled = true,
            Draggable = true,
            Scale = 0.5,
            Color = ColorSequence.new(Color3.fromHex("#0ea5e9"), Color3.fromHex("#67e8f9")),
        },
    })

    local visible = true
    local toggleKey = Enum.KeyCode.RightShift

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == toggleKey then
            visible = not visible
            if visible then
                pcall(function() Window:Open() end)
            else
                pcall(function() Window:Close() end)
            end
        end
    end)

    return Window, WindUI
end

return WindSetup
