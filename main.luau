local BASE = "https://raw.githubusercontent.com/EROOTG/ONYX/main/"
local API = "https://api.github.com/repos/EROOTG/ONYX/contents/Games/BloxFruit?t="

local src = game:HttpGet(BASE .. "Core.luau?t=" .. tostring(os.time()))
local CoreChunk, compileErr = loadstring(src)
if not CoreChunk then
    error("[ONYX] Core.luau compile fail: " .. tostring(compileErr))
end
local Core = CoreChunk()
local UI = Core.Import("UI/init.luau")

getgenv().ONYX = { UI = UI, Core = Core }

local intro = UI.Intro.new({
    Title = "ONYX",
    Subtitle = "BLOX FRUITS",
    Version = "v1.0",
})

local function discoverTabs()
    local ok, body = pcall(function()
        return game:HttpGet(API .. tostring(os.time()))
    end)
    local list = {}
    if ok and type(body) == "string" then
        for name in string.gmatch(body, '"name"%s*:%s*"([^"]+%.luau)"') do
            if not name:match("^_") and name ~= "init.luau" then
                table.insert(list, name)
            end
        end
    end
    return list
end

task.spawn(function()
    intro:SetProgress(0.20, "Booting core...")
    task.wait(0.3)
    intro:SetProgress(0.50, "Discovering tabs...")
    local files = discoverTabs()
    task.wait(0.2)
    intro:SetProgress(0.80, "Building interface...")
    task.wait(0.3)
    intro:SetProgress(1.00, "Ready.")
    task.wait(0.2)
    intro:Complete()

    local win = UI.Window.new({
        Title = "ONYX",
        Subtitle = "Blox Fruits",
        Version = "v1.0",
    })
    getgenv().ONYX.Window = win

    local modules = {}
    for _, filename in ipairs(files) do
        local okMod, mod = pcall(Core.Import, "Games/BloxFruit/" .. filename)
        if okMod and type(mod) == "table" then
            if type(mod.Build) == "function" then
                local tabName = mod.Name or filename:gsub("%.luau$", "")
                local order = mod.Order or 999
                table.insert(modules, {
                    name = tabName,
                    order = order,
                    mod = mod,
                    file = filename,
                })
            end
        elseif okMod and type(mod) == "function" then
            table.insert(modules, {
                name = filename:gsub("%.luau$", ""),
                order = 999,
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
            local tab = win:MakeTab(entry.name)
            local mod = entry.mod
            if type(mod.Build) == "function" then
                local okBuild, errBuild = pcall(mod.Build, tab, UI, Core, win)
                if not okBuild then
                    warn("[ONYX] build fail:", entry.name, errBuild)
                end
            elseif type(mod) == "function" then
                pcall(mod, tab, UI, Core, win)
            end
        else
            warn("[ONYX] duplicate tab skipped:", entry.name, "from", entry.file)
        end
    end

    win:SetStatus("Connected", "success")
    print("[ONYX] UI ready, tabs:", #modules)
end)
