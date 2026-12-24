local Players = game:GetService("Players")
local player = Players.LocalPlayer

local function formatNum(n)
    n = tonumber(n) or 0
    local s = tostring(math.floor(n))
    local result = ""
    while #s > 3 do
        result = "," .. s:sub(-3) .. result
        s = s:sub(1, -4)
    end
    return s .. result
end

local function getStatValue(name)
    local data = player:FindFirstChild("Data")
    if data then
        local v = data:FindFirstChild(name)
        if v and v:IsA("ValueBase") then
            return v.Value
        end
    end
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        local v = ls:FindFirstChild(name)
        if v and v:IsA("ValueBase") then
            return v.Value
        end
    end
    return nil
end

local GUN_KEYWORDS = {
    gun = true, pistol = true, slingshot = true, musket = true, flintlock = true,
    cannon = true, bazooka = true, rifle = true, revolver = true, bow = true,
    kabucha = true, acidum = true, serpent = true, guitar = true, skull = true,
    bizarre = true, soul = true, shotgun = true,
}

local SWORD_KEYWORDS = {
    sword = true, katana = true, cutlass = true, mace = true, saber = true,
    cane = true, trident = true, axe = true, blade = true, staff = true,
    spear = true, dagger = true, scythe = true, anchor = true, glaive = true,
    pole = true, bisent = true, rapier = true, shark = true, shisui = true,
    yoru = true, dark = true, buddy = true, hallow = true, tushita = true,
    cursed = true, koko = true,
}

local FRUIT_KEYWORDS = {
    fruit = true, dragon = true, flame = true, ice = true, quake = true,
    buddha = true, venom = true, shadow = true, control = true, dough = true,
    leopard = true, kitsune = true, portal = true, rumble = true, light = true,
    magma = true, barrier = true, spider = true, sound = true, phoenix = true,
    paw = true, gravity = true, blizzard = true, pain = true, love = true,
    creation = true, gas = true, rubber = true, spring = true, bomb = true,
    smoke = true, spike = true, falcon = true, rocket = true, spin = true,
    chop = true, sand = true,
}

local function classifyTool(tool)
    local tip = string.lower(tostring(tool.ToolTip or ""))
    local name = string.lower(tool.Name or "")
    local attrType = string.lower(tostring(tool:GetAttribute("ItemType") or ""))
    local attrName = tostring(tool:GetAttribute("ItemName") or "")
    local fruitChild = tool:FindFirstChild("Fruit")
    local gunChild = tool:FindFirstChild("Gun")
    local bladeChild = tool:FindFirstChild("Blade") or tool:FindFirstChild("Sword")

    if fruitChild or attrType == "fruit" or tip == "blox fruit" or string.find(tip, "fruit") or string.find(name, "fruit") or tool:GetAttribute("IsFruit") then
        local display = attrName
        if display == "" then
            local fn = tool:FindFirstChild("FruitName")
            if fn and fn:IsA("StringValue") then display = fn.Value end
        end
        if display == "" and fruitChild and fruitChild:IsA("StringValue") then
            display = fruitChild.Value
        end
        if display == "" or string.lower(display) == "blox fruit" then
            if tip ~= "" and tip ~= "blox fruit" then
                display = tool.ToolTip
            else
                display = tool.Name
            end
        end
        return "Fruit", display
    end

    if gunChild or tip == "gun" or string.find(tip, "gun") then
        local display = attrName
        if display == "" then display = tool.Name end
        return "Gun", display
    end

    if bladeChild or tip == "sword" or string.find(tip, "sword") then
        local display = attrName
        if display == "" then display = tool.Name end
        return "Sword", display
    end

    for kw in pairs(GUN_KEYWORDS) do
        if string.find(name, kw) or string.find(tip, kw) then
            local display = attrName
            if display == "" then display = tool.Name end
            return "Gun", display
        end
    end

    for kw in pairs(SWORD_KEYWORDS) do
        if string.find(name, kw) or string.find(tip, kw) then
            local display = attrName
            if display == "" then display = tool.Name end
            return "Sword", display
        end
    end

    for kw in pairs(FRUIT_KEYWORDS) do
        if string.find(name, kw) or string.find(tip, kw) then
            local display = attrName
            if display == "" then display = tool.Name end
            return "Fruit", display
        end
    end

    return nil, nil
end

local function getEquippedTool()
    local char = player.Character
    if char then
        local t = char:FindFirstChildOfClass("Tool")
        if t then return t end
    end
    return nil
end

local function scanInventory()
    local guns, swords, fruits = {}, {}, {}
    local seen = {}
    local containers = {}
    local bp = player:FindFirstChild("Backpack")
    if bp then table.insert(containers, bp) end
    if player.Character then table.insert(containers, player.Character) end
    for _, cont in ipairs(containers) do
        for _, obj in ipairs(cont:GetChildren()) do
            if obj:IsA("Tool") and not seen[obj] then
                seen[obj] = true
                local kind, name = classifyTool(obj)
                if kind == "Gun" then
                    table.insert(guns, name)
                elseif kind == "Sword" then
                    table.insert(swords, name)
                elseif kind == "Fruit" then
                    table.insert(fruits, name)
                end
            end
        end
    end
    table.sort(guns)
    table.sort(swords)
    table.sort(fruits)
    return guns, swords, fruits
end

local function getAvatarImage()
    local ok, content = pcall(function()
        return Players:GetUserThumbnailAsync(
            player.UserId,
            Enum.ThumbnailType.AvatarThumbnail,
            Enum.ThumbnailSize.Size150x150
        )
    end)
    if ok and content then return content end
    return "rbxthumb://type=Avatar&id=" .. tostring(player.UserId) .. "&w=150&h=150"
end

return {
    Name = "Home",
    Order = 1,
    Build = function(tab, UI)
        local Theme = UI.Theme

        local function makeFrame(parent, props)
            local f = Instance.new("Frame")
            f.BackgroundColor3 = Theme.Colors.Surface
            f.BorderSizePixel = 0
            for k, v in pairs(props or {}) do
                if k ~= "Parent" then f[k] = v end
            end
            f.Parent = parent
            return f
        end

        local function makeLabel(parent, props)
            local t = Instance.new("TextLabel")
            t.BackgroundTransparency = 1
            t.TextColor3 = Theme.Colors.Text
            t.Font = Theme.Font.Medium
            t.TextSize = Theme.FontSize.Row
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.TextYAlignment = Enum.TextYAlignment.Center
            t.Text = ""
            for k, v in pairs(props or {}) do
                if k ~= "Parent" then t[k] = v end
            end
            t.Parent = parent
            return t
        end

        local function makeBtn(parent, props)
            local b = Instance.new("TextButton")
            b.BackgroundColor3 = Theme.Colors.Surface2
            b.BorderSizePixel = 0
            b.AutoButtonColor = false
            b.Text = ""
            b.Font = Theme.Font.Medium
            b.TextColor3 = Theme.Colors.Text
            b.TextSize = Theme.FontSize.Row
            for k, v in pairs(props or {}) do
                if k ~= "Parent" then b[k] = v end
            end
            b.Parent = parent
            return b
        end

        local function round(inst, r)
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, r or Theme.Radius.Row)
            c.Parent = inst
            return c
        end

        local function addStroke(inst, color, thickness, trans)
            local s = Instance.new("UIStroke")
            s.Color = color or Theme.Colors.Stroke
            s.Thickness = thickness or 1
            s.Transparency = trans or 0
            s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            s.Parent = inst
            return s
        end

        local profileSec = tab:Section("Profile")
        local profileCard = makeFrame(profileSec.Container, {
            Name = "ProfileCard",
            Size = UDim2.new(1, 0, 0, 126),
            BackgroundColor3 = Theme.Colors.Surface2,
            ZIndex = 4,
        })
        round(profileCard, 10)
        addStroke(profileCard, Theme.Colors.Accent, 1.5, 0.25)

        local cardGrad = Instance.new("UIGradient")
        cardGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 243, 255)),
            ColorSequenceKeypoint.new(1, Theme.Colors.Surface2),
        })
        cardGrad.Rotation = 45
        cardGrad.Parent = profileCard

        local avatarHolder = makeFrame(profileCard, {
            Name = "AvatarHolder",
            Size = UDim2.new(0, 84, 0, 84),
            Position = UDim2.new(0, 16, 0, 21),
            BackgroundColor3 = Theme.Colors.Surface3,
            ClipsDescendants = true,
            ZIndex = 5,
        })
        round(avatarHolder, 42)
        addStroke(avatarHolder, Theme.Colors.Accent, 2, 0)

        local avatarImg = Instance.new("ImageLabel")
        avatarImg.Name = "Avatar"
        avatarImg.Size = UDim2.new(1, 0, 1, 0)
        avatarImg.BackgroundTransparency = 1
        avatarImg.Image = getAvatarImage()
        avatarImg.ScaleType = Enum.ScaleType.Crop
        avatarImg.ZIndex = 6
        avatarImg.Parent = avatarHolder

        local nameLabel = makeLabel(profileCard, {
            Name = "DisplayName",
            Text = player.DisplayName,
            Size = UDim2.new(1, -140, 0, 24),
            Position = UDim2.new(0, 114, 0, 14),
            Font = Theme.Font.Bold,
            TextSize = 18,
            TextColor3 = Theme.Colors.Text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 5,
        })

        local userLabel = makeLabel(profileCard, {
            Name = "Username",
            Text = "@" .. player.Name .. "  |  ID: " .. tostring(player.UserId),
            Size = UDim2.new(1, -140, 0, 16),
            Position = UDim2.new(0, 114, 0, 40),
            TextSize = 12,
            TextColor3 = Theme.Colors.TextDim,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 5,
        })

        local badgeRow = makeFrame(profileCard, {
            Name = "Badges",
            Size = UDim2.new(1, -130, 0, 24),
            Position = UDim2.new(0, 114, 0, 66),
            BackgroundTransparency = 1,
            ZIndex = 5,
        })

        local badgeLayout = Instance.new("UIListLayout")
        badgeLayout.FillDirection = Enum.FillDirection.Horizontal
        badgeLayout.SortOrder = Enum.SortOrder.LayoutOrder
        badgeLayout.Padding = UDim.new(0, 6)
        badgeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        badgeLayout.Parent = badgeRow

        local function makeBadge(order, text, bg, fg)
            local pill = makeFrame(badgeRow, {
                Size = UDim2.new(0, 0, 0, 22),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = bg,
                ZIndex = 6,
                LayoutOrder = order,
            })
            round(pill, 11)
            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 8)
            pad.PaddingRight = UDim.new(0, 8)
            pad.Parent = pill
            local l = makeLabel(pill, {
                Text = text,
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 11,
                Font = Theme.Font.Bold,
                TextColor3 = fg,
                ZIndex = 7,
            })
            return l
        end

        local lvBadge = makeBadge(1, "LV: ...", Theme.Colors.Accent, Theme.Colors.Surface)
        local ageBadge = makeBadge(2, "AGE: " .. tostring(player.AccountAge) .. "d", Theme.Colors.Surface3, Theme.Colors.TextDim)
        local fruitBadge = makeBadge(3, "FRUIT: None", Theme.Colors.Surface, Theme.Colors.Accent)

        local syncBtn = makeBtn(profileCard, {
            Name = "Sync",
            Size = UDim2.new(0, 50, 0, 22),
            Position = UDim2.new(1, -60, 0, 14),
            BackgroundColor3 = Theme.Colors.Surface,
            ZIndex = 7,
        })
        round(syncBtn, 6)
        addStroke(syncBtn, Theme.Colors.Stroke, 1, 0.3)
        makeLabel(syncBtn, {
            Text = "Sync",
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 11,
            Font = Theme.Font.Bold,
            TextColor3 = Theme.Colors.Accent,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 8,
        })

        profileSec:AddRow({ Instance = profileCard })

        local statsSec = tab:Section("Stats")
        local statsRow = makeFrame(statsSec.Container, {
            Name = "StatsRow",
            Size = UDim2.new(1, 0, 0, 74),
            BackgroundTransparency = 1,
            ZIndex = 4,
        })
        local statsLayout = Instance.new("UIListLayout")
        statsLayout.FillDirection = Enum.FillDirection.Horizontal
        statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
        statsLayout.Padding = UDim.new(0, 8)
        statsLayout.Parent = statsRow

        local function makeStatCard(order, title, accent)
            local card = makeFrame(statsRow, {
                Size = UDim2.new(0.25, -6, 1, 0),
                BackgroundColor3 = Theme.Colors.Surface,
                ZIndex = 5,
                LayoutOrder = order,
            })
            round(card, 8)
            addStroke(card, Theme.Colors.Stroke, 1, 0.3)

            makeLabel(card, {
                Text = title,
                Size = UDim2.new(1, -12, 0, 16),
                Position = UDim2.new(0, 8, 0, 8),
                TextSize = 10,
                Font = Theme.Font.Bold,
                TextColor3 = Theme.Colors.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 6,
            })

            local val = makeLabel(card, {
                Text = "...",
                Size = UDim2.new(1, -12, 0, 24),
                Position = UDim2.new(0, 8, 0, 28),
                TextSize = 14,
                Font = Theme.Font.Bold,
                TextColor3 = accent or Theme.Colors.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 6,
            })

            return val
        end

        local beliVal = makeStatCard(1, "BELI", Theme.Colors.Success)
        local fragVal = makeStatCard(2, "FRAGMENTS", Theme.Colors.Accent)
        local lvVal = makeStatCard(3, "LEVEL", Theme.Colors.Text)
        local ageVal = makeStatCard(4, "ACCOUNT AGE", Theme.Colors.TextDim)

        statsSec:AddRow({ Instance = statsRow })

        local invSec = tab:Section("Inventory & Fruit")

        local function makeWrappedRow(order, title)
            local row = makeFrame(invSec.Container, {
                Name = "Row_" .. title,
                Size = UDim2.new(1, 0, 0, 30),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Colors.Surface2,
                ZIndex = 4,
                LayoutOrder = order,
            })
            round(row, 6)
            local pad = Instance.new("UIPadding")
            pad.PaddingTop = UDim.new(0, 7)
            pad.PaddingBottom = UDim.new(0, 7)
            pad.PaddingLeft = UDim.new(0, 10)
            pad.PaddingRight = UDim.new(0, 10)
            pad.Parent = row

            local rowLayout = Instance.new("UIListLayout")
            rowLayout.FillDirection = Enum.FillDirection.Horizontal
            rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
            rowLayout.Padding = UDim.new(0, 8)
            rowLayout.Parent = row

            makeLabel(row, {
                Text = title,
                Size = UDim2.new(0, 96, 0, 16),
                TextSize = 12,
                Font = Theme.Font.Bold,
                TextColor3 = Theme.Colors.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5,
                LayoutOrder = 1,
            })

            local val = makeLabel(row, {
                Text = "...",
                Size = UDim2.new(1, -108, 0, 16),
                AutomaticSize = Enum.AutomaticSize.Y,
                TextSize = 12,
                Font = Theme.Font.Medium,
                TextColor3 = Theme.Colors.TextDim,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                ZIndex = 5,
                LayoutOrder = 2,
            })

            return val
        end

        local equippedVal = makeWrappedRow(1, "Equipped Fruit")
        equippedVal.TextColor3 = Theme.Colors.Accent
        equippedVal.Font = Theme.Font.Bold

        local gunsVal = makeWrappedRow(2, "Guns")
        local swordsVal = makeWrappedRow(3, "Swords")
        local fruitsVal = makeWrappedRow(4, "Fruits")

        local aboutSec = tab:Section("About ONYX")
        local aboutCard = makeFrame(aboutSec.Container, {
            Name = "AboutCard",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Colors.Surface2,
            ZIndex = 4,
        })
        round(aboutCard, 8)
        addStroke(aboutCard, Theme.Colors.Stroke, 1, 0.3)

        local aboutPad = Instance.new("UIPadding")
        aboutPad.PaddingTop = UDim.new(0, 10)
        aboutPad.PaddingBottom = UDim.new(0, 10)
        aboutPad.PaddingLeft = UDim.new(0, 12)
        aboutPad.PaddingRight = UDim.new(0, 12)
        aboutPad.Parent = aboutCard

        local aboutLayout = Instance.new("UIListLayout")
        aboutLayout.SortOrder = Enum.SortOrder.LayoutOrder
        aboutLayout.Padding = UDim.new(0, 6)
        aboutLayout.Parent = aboutCard

        makeLabel(aboutCard, {
            Text = "ONYX Hub for Blox Fruits",
            Size = UDim2.new(1, 0, 0, 22),
            Font = Theme.Font.Bold,
            TextSize = 15,
            TextColor3 = Theme.Colors.Accent,
            ZIndex = 5,
            LayoutOrder = 1,
        })

        makeLabel(aboutCard, {
            Text = "Modular script framework with auto-tab discovery, light animated UI, blur loading intro, draggable floating toggle and clean element library.",
            Size = UDim2.new(1, 0, 0, 32),
            AutomaticSize = Enum.AutomaticSize.Y,
            TextSize = 12,
            TextColor3 = Theme.Colors.TextDim,
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 5,
            LayoutOrder = 2,
        })

        local features = {
            "- Auto-discovers tabs from Games/BloxFruit/*.luau",
            "- Animated blue border sweep and blur Intro",
            "- RightShift hotkey and draggable floating button",
            "- Elements: Button, Toggle, Slider, Dropdown, Input, Keybind, Label",
            "- Modules: Home, Farm, Raid, Fruit, ESP, Config",
        }

        for i, feat in ipairs(features) do
            makeLabel(aboutCard, {
                Text = feat,
                Size = UDim2.new(1, 0, 0, 16),
                TextSize = 12,
                TextColor3 = Theme.Colors.Text,
                TextWrapped = true,
                ZIndex = 5,
                LayoutOrder = 2 + i,
            })
        end

        makeLabel(aboutCard, {
            Text = "Version 1.0  |  github.com/EROOTG/ONYX",
            Size = UDim2.new(1, 0, 0, 16),
            TextSize = 11,
            Font = Theme.Font.Bold,
            TextColor3 = Theme.Colors.TextMuted,
            ZIndex = 5,
            LayoutOrder = 10,
        })

        aboutSec:AddRow({ Instance = aboutCard })

        local function refresh()
            local lv = getStatValue("Level") or 1
            local beli = getStatValue("Beli") or 0
            local frag = getStatValue("Fragments") or 0

            lvBadge.Text = "LV: " .. tostring(lv)
            ageBadge.Text = "AGE: " .. tostring(player.AccountAge) .. "d"
            beliVal.Text = "$" .. formatNum(beli)
            fragVal.Text = formatNum(frag)
            lvVal.Text = tostring(lv)
            ageVal.Text = tostring(player.AccountAge) .. " days"

            local eq = getEquippedTool()
            local eqFruit = "None"
            if eq then
                local kind, display = classifyTool(eq)
                if kind == "Fruit" then
                    eqFruit = display
                end
            end
            equippedVal.Text = eqFruit
            fruitBadge.Text = "FRUIT: " .. eqFruit

            local guns, swords, fruits = scanInventory()
            gunsVal.Text = #guns > 0 and (#guns .. ": " .. table.concat(guns, ", ")) or "None"
            swordsVal.Text = #swords > 0 and (#swords .. ": " .. table.concat(swords, ", ")) or "None"
            fruitsVal.Text = #fruits > 0 and (#fruits .. ": " .. table.concat(fruits, ", ")) or "None"
        end

        syncBtn.MouseButton1Click:Connect(function()
            avatarImg.Image = getAvatarImage()
            refresh()
        end)

        refresh()

        task.spawn(function()
            while tab.Page and tab.Page.Parent do
                task.wait(2)
                if not tab.Page or not tab.Page.Parent then break end
                refresh()
            end
        end)
    end,
}