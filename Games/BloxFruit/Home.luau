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
        if v and v:IsA("ValueBase") then return v.Value end
    end
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        local v = ls:FindFirstChild(name)
        if v and v:IsA("ValueBase") then return v.Value end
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
            if tip ~= "" and tip ~= "blox fruit" then display = tool.ToolTip else display = tool.Name end
        end
        return "Fruit", display
    end

    if gunChild or tip == "gun" or string.find(tip, "gun") then
        return "Gun", (attrName ~= "" and attrName or tool.Name)
    end

    if bladeChild or tip == "sword" or string.find(tip, "sword") then
        return "Sword", (attrName ~= "" and attrName or tool.Name)
    end

    for kw in pairs(GUN_KEYWORDS) do
        if string.find(name, kw) or string.find(tip, kw) then
            return "Gun", (attrName ~= "" and attrName or tool.Name)
        end
    end

    for kw in pairs(SWORD_KEYWORDS) do
        if string.find(name, kw) or string.find(tip, kw) then
            return "Sword", (attrName ~= "" and attrName or tool.Name)
        end
    end

    for kw in pairs(FRUIT_KEYWORDS) do
        if string.find(name, kw) or string.find(tip, kw) then
            return "Fruit", (attrName ~= "" and attrName or tool.Name)
        end
    end

    return nil, nil
end

local function getEquippedTool()
    local char = player.Character
    if char then return char:FindFirstChildOfClass("Tool") end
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
                if kind == "Gun" then table.insert(guns, name)
                elseif kind == "Sword" then table.insert(swords, name)
                elseif kind == "Fruit" then table.insert(fruits, name) end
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
            s.Transparency = trans or Theme.Transparency.Stroke
            s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            s.Parent = inst
            return s
        end

        local profileSec = tab:Section("Profile")
        local profileCard = makeFrame(profileSec.Container, {
            Name = "ProfileCard",
            Size = UDim2.new(1, 0, 0, 128),
            BackgroundColor3 = Color3.fromRGB(26, 34, 52),
            BackgroundTransparency = 0.12,
            ClipsDescendants = false,
            ZIndex = 4,
        })
        round(profileCard, 12)
        addStroke(profileCard, Theme.Colors.Accent, 1.5, 0.4)

        local cardGrad = Instance.new("UIGradient")
        cardGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 48, 78)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(22, 29, 46)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 25, 40)),
        })
        cardGrad.Rotation = 35
        cardGrad.Parent = profileCard

        local avatarOuter = makeFrame(profileCard, {
            Name = "AvatarOuter",
            Size = UDim2.new(0, 88, 0, 88),
            Position = UDim2.new(0, 16, 0, 20),
            BackgroundColor3 = Theme.Colors.Glass,
            BackgroundTransparency = 0.1,
            ZIndex = 5,
        })
        round(avatarOuter, 44)
        local avatarRing = addStroke(avatarOuter, Theme.Colors.Accent, 2.5, 0.1)
        local avatarRingGrad = Instance.new("UIGradient")
        avatarRingGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Colors.Accent),
            ColorSequenceKeypoint.new(0.5, Theme.Colors.AccentLight),
            ColorSequenceKeypoint.new(1, Theme.Colors.AccentViolet),
        })
        avatarRingGrad.Rotation = 30
        avatarRingGrad.Parent = avatarRing

        local avatarHolder = makeFrame(avatarOuter, {
            Name = "AvatarHolder",
            Size = UDim2.new(1, -6, 1, -6),
            Position = UDim2.new(0, 3, 0, 3),
            BackgroundColor3 = Theme.Colors.Surface2,
            ClipsDescendants = true,
            ZIndex = 6,
        })
        round(avatarHolder, 41)

        local avatarImg = Instance.new("ImageLabel")
        avatarImg.Name = "Avatar"
        avatarImg.Size = UDim2.new(1, 0, 1, 0)
        avatarImg.BackgroundTransparency = 1
        avatarImg.Image = getAvatarImage()
        avatarImg.ScaleType = Enum.ScaleType.Crop
        avatarImg.ZIndex = 7
        avatarImg.Parent = avatarHolder

        makeLabel(profileCard, {
            Name = "DisplayName",
            Text = player.DisplayName,
            Size = UDim2.new(1, -180, 0, 24),
            Position = UDim2.new(0, 118, 0, 14),
            Font = Theme.Font.Bold,
            TextSize = 18,
            TextColor3 = Theme.Colors.Text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 6,
        })

        makeLabel(profileCard, {
            Name = "Username",
            Text = "@" .. player.Name .. "  |  ID: " .. tostring(player.UserId),
            Size = UDim2.new(1, -180, 0, 16),
            Position = UDim2.new(0, 118, 0, 40),
            TextSize = 12,
            TextColor3 = Theme.Colors.TextDim,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 6,
        })

        local badgeRow = makeFrame(profileCard, {
            Name = "Badges",
            Size = UDim2.new(1, -130, 0, 26),
            Position = UDim2.new(0, 118, 0, 66),
            BackgroundTransparency = 1,
            ZIndex = 6,
        })

        local badgeLayout = Instance.new("UIListLayout")
        badgeLayout.FillDirection = Enum.FillDirection.Horizontal
        badgeLayout.SortOrder = Enum.SortOrder.LayoutOrder
        badgeLayout.Padding = UDim.new(0, 6)
        badgeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        badgeLayout.Parent = badgeRow

        local function makeBadge(order, text, bg, fg, strokeColor)
            local pill = makeFrame(badgeRow, {
                Size = UDim2.new(0, 0, 0, 24),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = bg,
                BackgroundTransparency = 0,
                ZIndex = 6,
                LayoutOrder = order,
            })
            round(pill, 12)
            if strokeColor then
                addStroke(pill, strokeColor, 1, 0.35)
            end
            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 10)
            pad.PaddingRight = UDim.new(0, 10)
            pad.Parent = pill
            return makeLabel(pill, {
                Text = text,
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 11,
                Font = Theme.Font.Bold,
                TextColor3 = fg,
                ZIndex = 7,
            })
        end

        local lvBadge = makeBadge(1, "LV: ...", Theme.Colors.Accent, Theme.Colors.Text, nil)
        local ageBadge = makeBadge(2, "AGE: " .. tostring(player.AccountAge) .. "d", Color3.fromRGB(38, 48, 68), Theme.Colors.TextDim, Theme.Colors.Stroke)
        local fruitBadge = makeBadge(3, "FRUIT: None", Theme.Colors.DangerBg, Theme.Colors.Danger, Theme.Colors.Danger)

        local syncBtn = makeBtn(profileCard, {
            Name = "Sync",
            Size = UDim2.new(0, 68, 0, 26),
            Position = UDim2.new(1, -84, 0, 14),
            BackgroundColor3 = Theme.Colors.Surface2,
            BackgroundTransparency = 0.15,
            ZIndex = 7,
        })
        round(syncBtn, 8)
        addStroke(syncBtn, Theme.Colors.StrokeLight, 1, 0.4)
        makeLabel(syncBtn, {
            Text = "Sync",
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 12,
            Font = Theme.Font.Bold,
            TextColor3 = Theme.Colors.Text,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 8,
        })

        profileSec:AddRow({ Instance = profileCard })

        local statsSec = tab:Section("Stats")
        local statsRow = makeFrame(statsSec.Container, {
            Name = "StatsRow",
            Size = UDim2.new(1, 0, 0, 88),
            BackgroundTransparency = 1,
            ZIndex = 4,
        })
        local statsLayout = Instance.new("UIListLayout")
        statsLayout.FillDirection = Enum.FillDirection.Horizontal
        statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
        statsLayout.Padding = UDim.new(0, 8)
        statsLayout.Parent = statsRow

        local function makeStatCard(order, title, valueColor, subText, borderAccent)
            local card = makeFrame(statsRow, {
                Size = UDim2.new(0.25, -6, 1, 0),
                BackgroundColor3 = Theme.Colors.Surface,
                BackgroundTransparency = 0.18,
                ZIndex = 5,
                LayoutOrder = order,
            })
            round(card, 10)
            addStroke(card, borderAccent and Theme.Colors.Accent or Theme.Colors.Stroke, 1, borderAccent and 0.55 or 0.45)

            local pad = Instance.new("UIPadding")
            pad.PaddingTop = UDim.new(0, 10)
            pad.PaddingBottom = UDim.new(0, 10)
            pad.PaddingLeft = UDim.new(0, 10)
            pad.PaddingRight = UDim.new(0, 10)
            pad.Parent = card

            makeLabel(card, {
                Text = title,
                Size = UDim2.new(1, 0, 0, 14),
                TextSize = 10,
                Font = Theme.Font.Bold,
                TextColor3 = Theme.Colors.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 6,
            })

            local val = makeLabel(card, {
                Text = "...",
                Size = UDim2.new(1, 0, 0, 24),
                Position = UDim2.new(0, 0, 0, 18),
                TextSize = 15,
                Font = Theme.Font.Bold,
                TextColor3 = valueColor or Theme.Colors.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 6,
            })

            makeLabel(card, {
                Text = subText,
                Size = UDim2.new(1, 0, 0, 14),
                Position = UDim2.new(0, 0, 0, 48),
                TextSize = 10,
                TextColor3 = Theme.Colors.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 6,
            })

            return val
        end

        local beliVal = makeStatCard(1, "BELI", Theme.Colors.Success, "Currency", true)
        local fragVal = makeStatCard(2, "FRAGMENTS", Theme.Colors.AccentLight, "Currency", true)
        local lvVal = makeStatCard(3, "LEVEL", Theme.Colors.Text, "Character", false)
        local ageVal = makeStatCard(4, "ACCOUNT AGE", Theme.Colors.Text, "Days Played", false)

        statsSec:AddRow({ Instance = statsRow })

        local invSec = tab:Section("Inventory & Fruit")

        local function makeWrappedRow(order, title)
            local row = makeFrame(invSec.Container, {
                Name = "Row_" .. title,
                Size = UDim2.new(1, 0, 0, 32),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Colors.Surface2,
                BackgroundTransparency = 0.25,
                ZIndex = 4,
                LayoutOrder = order,
            })
            round(row, 8)
            local pad = Instance.new("UIPadding")
            pad.PaddingTop = UDim.new(0, 8)
            pad.PaddingBottom = UDim.new(0, 8)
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
                Size = UDim2.new(0, 106, 0, 16),
                TextSize = 12,
                Font = Theme.Font.Bold,
                TextColor3 = Theme.Colors.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5,
                LayoutOrder = 1,
            })

            return makeLabel(row, {
                Text = "...",
                Size = UDim2.new(1, -118, 0, 16),
                AutomaticSize = Enum.AutomaticSize.Y,
                TextSize = 12,
                Font = Theme.Font.Medium,
                TextColor3 = Theme.Colors.TextDim,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                ZIndex = 5,
                LayoutOrder = 2,
            })
        end

        local equippedVal = makeWrappedRow(1, "Equipped Fruit")
        equippedVal.TextColor3 = Theme.Colors.AccentLight
        equippedVal.Font = Theme.Font.Bold

        local gunsVal = makeWrappedRow(2, "Guns")
        local swordsVal = makeWrappedRow(3, "Swords")
        local fruitsVal = makeWrappedRow(4, "Fruits")

        local redeemSec = tab:Section("Redeem Code")
        local codes = {
            "JULYUPDATE_RESET", "staffbattle", "Sub2CaptainMaui",
            "SUB2GAMERROBOT_RESET1", "KittGaming", "Sub2Fer999",
            "Enyu_is_Pro", "Magicbus", "ENYU_IS_PRO", "FUDD10",
            "BIGNEWS", "THEGREATACE", "SUB2GAMERROBOT_EXP1",
            "STRAWHATMAIME", "SUB2OFFICIALNOOBIE", "SUB2NOOBMASTER123",
            "SUB2DAIGROCK", "AXIORE", "TANTAIGAMIMG", "STRAWHATMAINE",
            "JCWK", "FUDD10_V2", "MAGICBIS", "TY_FOR_WATCHING",
            "STARCODEHEO", "Chandler", "fudd10", "fudd10_V2", "KITT_RESET",
        }

        local redeemLabel = UI.Element.Label.new(redeemSec, {
            Name = "Status",
            Value = "Ready (" .. tostring(#codes) .. " codes)",
        })

        UI.Element.Button.new(redeemSec, {
            Name = "Redeem Code",
            Callback = function()
                local ReplicatedStorage = game:GetService("ReplicatedStorage")
                local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local Redeem = Remotes and Remotes:FindFirstChild("Redeem")
                local CommF = Remotes and Remotes:FindFirstChild("CommF_")
                local done = 0
                for _, code in ipairs(codes) do
                    pcall(function()
                        if Redeem then
                            Redeem:InvokeServer(code)
                        elseif CommF then
                            CommF_:InvokeServer("Redeem", code)
                        end
                    end)
                    done = done + 1
                    redeemLabel:Set("Redeeming " .. tostring(done) .. "/" .. tostring(#codes))
                    task.wait(0.15)
                end
                redeemLabel:Set("Done (" .. tostring(done) .. " codes)")
            end,
        })

        local aboutSec = tab:Section("About ONYX")
        local aboutCard = makeFrame(aboutSec.Container, {
            Name = "AboutCard",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Colors.Surface2,
            BackgroundTransparency = 0.22,
            ZIndex = 4,
        })
        round(aboutCard, 10)
        addStroke(aboutCard, Theme.Colors.Stroke, 1, 0.45)

        local aboutPad = Instance.new("UIPadding")
        aboutPad.PaddingTop = UDim.new(0, 12)
        aboutPad.PaddingBottom = UDim.new(0, 12)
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
            TextColor3 = Theme.Colors.AccentLight,
            ZIndex = 5,
            LayoutOrder = 1,
        })

        makeLabel(aboutCard, {
            Text = "Modular script framework with Dark Glass UI, auto-tab discovery, animated border, blur loading intro, draggable floating toggle and clean element library.",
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
            "- Animated border sweep and blur Intro",
            "- Draggable floating toggle and minimize button",
            "- Elements: Button, Toggle, Slider, Dropdown, Input, Keybind, Label",
            "- Modules: Home, Farm, Teleport, Boss, Material, Sea Events, Raid, Misc, Config",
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
                if kind == "Fruit" then eqFruit = display end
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
