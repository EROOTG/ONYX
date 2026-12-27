local BASE = "https://raw.githubusercontent.com/EROOTG/ONYX/main/"
local API = "https://api.github.com/repos/EROOTG/ONYX/contents/Games/BloxFruit?t="

local src = game:HttpGet(BASE .. "Core.luau?t=" .. tostring(os.time()))
local CoreChunk, compileErr = loadstring(src)
if not CoreChunk then
    error("[ONYX] Core.luau compile fail: " .. tostring(compileErr))
end
local Core = CoreChunk()

local Intro = Core.Import("UI/Intro.luau")
local WindSetup = Core.Import("UI/WindSetup.luau")

local intro = Intro.new({
    Title = "ONYX",
    Subtitle = "BLOX FRUITS",
    Version = "v1.0",
})

local function discoverFiles()
    local ok, body = pcall(function()
        return game:HttpGet(API .. tostring(os.time()))
    end)
    local list = {}
    if ok and type(body) == "string" then
        for name in string.gmatch(body, '"name"%s*:%s*"([^"]+%.luau)"') do
            if not name:match("^_") and name ~= "Data.luau" then
                table.insert(list, name)
            end
        end
    end
    return list
end

task.spawn(function()
    intro:SetProgress(0.20, "Booting core...")
    task.wait(0.2)
    intro:SetProgress(0.50, "Loading WindUI...")
    local Window, WindUI = WindSetup.CreateWindow({
        Title = "ONYX",
        Author = "EROOTG",
    })
    local files = discoverFiles()
    task.wait(0.2)
    intro:SetProgress(0.80, "Building tabs...")
    task.wait(0.2)
    intro:SetProgress(1.00, "Ready.")
    intro:Complete()

    getgenv().ONYX = {
        Core = Core,
        WindUI = WindUI,
        Window = Window,
    }

    local Shared = Core.Import("Games/BloxFruit/_Shared.luau")
    getgenv().ONYX.Shared = Shared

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
        end
    end

    table.sort(modules, function(a, b)
        if a.order == b.order then return a.name < b.name end
        return a.order < b.order
    end)

    local seen = {}
    for _, entry in ipairs(modules) do
        if not seen[entry.name] then
            seen[entry.name] = true
            local tab = Window:Tab({
                Title = entry.name,
                Icon = entry.mod.Icon or "lucide:layout-dashboard",
            })
            local okBuild, errBuild = pcall(entry.mod.Build, tab, Window, WindUI, Shared)
            if not okBuild then
                warn("[ONYX] build fail:", entry.name, errBuild)
            end
        end
    end

    print("[ONYX] Ready, tabs:", #modules)
end)