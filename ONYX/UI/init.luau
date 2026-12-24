local Packages = ...
local Theme = Packages.Bundles:Import("UI/Theme.luau")
local Intro = Packages.Bundles:Import("UI/Intro.luau")
local Main = Packages.Bundles:Import("UI/Main.luau")

local UI = {}
UI.Theme = Theme
UI.Intro = Intro
UI.Window = Main.Window
UI.Element = Main.Element

return UI