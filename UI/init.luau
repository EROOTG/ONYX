local Packages = ...
local Theme        = Packages.Bundles:Import("UI/Theme.luau")
local Effects      = Packages.Bundles:Import("UI/Effects.luau")
local Intro        = Packages.Bundles:Import("UI/Intro.luau")
local Library      = Packages.Bundles:Import("UI/Library.luau")
local Notification = Packages.Bundles:Import("UI/Notification.luau")

local UI = {}
UI.Theme        = Theme
UI.Effects      = Effects
UI.Intro        = Intro
UI.Window       = Library.Window
UI.Element      = Library.Element
UI.Notification = Notification

return UI
