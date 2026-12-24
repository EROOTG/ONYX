local BASE = "https://raw.githubusercontent.com/EROOTG/ONYX/main/"

local src, fetchErr = game:HttpGet(BASE .. "Core.luau?t=" .. tostring(os.time()))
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

task.spawn(function()
    task.wait(0.3)
    intro:SetProgress(0.20, "Booting core...")
    task.wait(0.3)
    intro:SetProgress(0.50, "Loading UI...")
    task.wait(0.3)
    intro:SetProgress(0.80, "Building interface...")
    task.wait(0.3)
    intro:SetProgress(1.00, "Ready.")
    task.wait(0.2)
    intro:Complete()

    local win = UI.Window.new({
        Title = "ONYX",
        Subtitle = "Blox Fruits",
        Version = "v1.0",
        ToggleKey = Enum.KeyCode.RightShift,
    })
    getgenv().ONYX.Window = win

    local main = win:MakeTab("Main")
    local quick = main:Section("Quick Actions")
    UI.Element.Input.new(quick, { Name = "Redeem Code", Placeholder = "code..." })
    UI.Element.Button.new(quick, { Name = "Teleport Home" })
    UI.Element.Button.new(quick, { Name = "Rejoin" })

    local account = main:Section("Account")
    UI.Element.Label.new(account, { Name = "Level", Value = "1500" })
    UI.Element.Label.new(account, { Name = "Beli", Value = "$1,200,000" })
    UI.Element.Label.new(account, { Name = "Fragments", Value = "250" })

    local farm = win:MakeTab("Farm")
    local combat = farm:Section("Combat")
    UI.Element.Toggle.new(combat, { Name = "Fast Attack" })
    UI.Element.Toggle.new(combat, { Name = "Kill Aura" })
    UI.Element.Toggle.new(combat, { Name = "Bring Enemies" })
    UI.Element.Divider.new(combat)
    UI.Element.Slider.new(combat, { Name = "Range", Min = 10, Max = 500, Step = 5, Default = 100 })

    local config = win:MakeTab("Config")
    local settings = config:Section("Settings")
    UI.Element.Keybind.new(settings, { Name = "Toggle Key", Default = Enum.KeyCode.RightShift })
    UI.Element.Dropdown.new(settings, { Name = "Theme", Options = { "Light", "Dark" }, Default = "Light" })
    UI.Element.Button.new(settings, { Name = "Save Config" })
    UI.Element.Button.new(settings, { Name = "Reset Config" })

    win:SetStatus("Connected", "success")
    print("[ONYX] UI ready")
end)
