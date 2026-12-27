local BASE = "https://raw.githubusercontent.com/EROOTG/ONYX/main/"
local API = "https://api.github.com/repos/EROOTG/ONYX/contents/Games/BloxFruit?t="
local WIND_URL = "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"

local coreSrc = game:HttpGet(BASE .. "Core.luau?t=" .. tostring(os.time()) .. math.random(1000, 9999))
local coreChunk, coreErr = loadstring(coreSrc, "Core.luau")
if not coreChunk then
    error("[ONYX] Core.luau compile fail: " .. tostring(coreErr))
end
local Core = coreChunk()

local Intro = Core.Import("UI/Intro.luau")
local intro = Intro.new({
    Title = "ONYX",
    Subtitle = "BLOX FRUITS",
    Version = "v1.0",
})

local function loadWindUI()
    if type(getgenv().ONYX_WindUI) == "table" and type(getgenv().ONYX_WindUI.CreateWindow) == "function" then
        return getgenv().ONYX_WindUI
    end
    local src = game:HttpGet(WIND_URL .. "?t=" .. tostring(os.time()) .. math.random(1000, 9999))
    local fn, err = loadstring(src, "WindUI")
    if not fn then
        error("[ONYX] WindUI compile fail: " .. tostring(err))
    end
    local lib = fn()
    if type(lib) ~= "table" or type(lib.CreateWindow) ~= "function" then
        error("[ONYX] WindUI invalid library (got demo or bad release)")
    end
    getgenv().ONYX_WindUI = lib
    return lib
end

local function discoverFiles()
    local fallback = { "Home.luau", "Farm.luau", "Teleport.luau", "Misc.luau" }
    local ok, body = pcall(function()
        return game:HttpGet(API .. tostring(os.time()))
    end)
    if not ok or type(body) ~= "string" or not string.find(body, '"name"') then
        return fallback
    end
    local list = {}
    for name in string.gmatch(body, '"name"%s*:%s*"([^"]+%.luau)"') do
        if not name:match("^_") and name ~= "Data.luau" and name ~= "init.luau" then
            table.insert(list, name)
        end
    end
    if #list == 0 then return fallback end
    return list
end

task.spawn(function()
    intro:SetProgress(0.20, "Booting core...")
    task.wait(0.2)

    intro:SetProgress(0.45, "Loading WindUI...")
    local WindUI = loadWindUI()

    intro:SetProgress(0.65, "Discovering tabs...")
    local files = discoverFiles()

    intro:SetProgress(0.80, "Building interface...")
    task.wait(0.2)
    intro:SetProgress(1.00, "Ready.")
    task.wait(0.15)
    intro:Complete()

    local Window = WindUI:CreateWindow({
        Title = "ONYX",
        Author = "EROOTG",
        Icon = "solar:folder-2-bold-duotone",
        Theme = "Dark",
        Size = UDim2.fromOffset(720, 520),
        HideSearchBar = false,
        ToggleKey = Enum.KeyCode.RightShift,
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

    local Shared = Core.Import("Games/BloxFruit/_Shared.luau")

    getgenv().ONYX = {
        Core = Core,
        WindUI = WindUI,
        Window = Window,
        Shared = Shared,
    }

    local modules = {}
    for _, filename in ipairs(files) do
        local okMod, mod = pcall(Core.Import, "Games/BloxFruit/" .. filename)
        if okMod and type(mod) == "table" and type(mod.Build) == "function" then
            table.insert(modules, {
                name = mod.Name or filename:gsub("%.luau$", ""),
                order = mod.Order or 999,
                mod = mod,
                file = filename,
            })
        elseif not okMod then
            warn("[ONYX] import fail:", filename, mod)
        end
    end

    table.sort(modules, function(a, b)
        if a.order == b.order then return a.name < b.name end
        return a.order < b.order
    end)

    local seen = {}
    local built = 0
    for _, entry in ipairs(modules) do
        if not seen[entry.name] then
            seen[entry.name] = true
            local tab = Window:Tab({
                Title = entry.name,
                Icon = entry.mod.Icon or "lucide:layout-dashboard",
            })
            local okBuild, errBuild = pcall(entry.mod.Build, tab, Window, WindUI, Shared)
            if okBuild then
                built = built + 1
            else
                warn("[ONYX] build fail:", entry.name, errBuild)
            end
        end
    end

    pcall(function()
        WindUI:Notify({
            Title = "ONYX",
            Content = "Loaded " .. tostring(built) .. " tabs",
            Duration = 3,
        })
    end)

    print("[ONYX] Ready, tabs:", built)
end)
