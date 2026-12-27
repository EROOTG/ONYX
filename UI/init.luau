local Packages = ...
local Theme   = Packages.Bundles:Import("UI/Theme.luau")
local Effects = Packages.Bundles:Import("UI/Effects.luau")
local Intro   = Packages.Bundles:Import("UI/Intro.luau")
local Main    = Packages.Bundles:Import("UI/Main.luau")

local UI = {}
UI.Theme   = Theme
UI.Effects = Effects
UI.Intro   = Intro
UI.Window  = Main.Window
UI.Element = Main.Element

return UI
