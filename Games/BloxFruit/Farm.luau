local Packages = ...
local Shared = Packages.Bundles:Import("Games/BloxFruit/_Shared.luau")
local Data = Shared.Data
local CollectionService = game:GetService("CollectionService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Players = game:GetService("Players")

local player = Players.LocalPlayer

local State = {
    FastAttack = false,
    AutoBuso = false,
    AutoKen = false,
    SkillKeys = { "Z", "X" },
    SkillDelay = 0.35,
    AutoEquip = true,
    AutoRespawn = true,
    AntiAFK = true,

    KillAura = false,
    KillAuraRange = 120,

    AutoLevel = false,
    AutoBoss = false,

    AutoSea2 = false,
    AutoSea3 = false,

    AutoMastery = false,
    MasteryIsland = "Cake",
    MasteryWeapon = "Melee",

    AutoBone = false,
    AutoFragment = false,
    AutoChest = false,
    ChestDelay = 0.2,

    Delay = 0.12,
    TweenSpeed = 180,
}

local keyMap = {
    Z = Enum.KeyCode.Z,
    X = Enum.KeyCode.X,
    C = Enum.KeyCode.C,
    V = Enum.KeyCode.V,
    F = Enum.KeyCode.F,
}

local function findChest(origin)
    local best, bestDist = nil, math.huge
    for _, tag in ipairs(Data.ChestTags) do
        for _, c in ipairs(CollectionService:GetTagged(tag)) do
            if not c:GetAttribute("IsDisabled") then
                local dist = (c:GetPivot().Position - origin).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    best = c
                end
            end
        end
    end
    return best
end

local function equipAnyWeapon()
    if not State.AutoEquip then return end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or char:FindFirstChildOfClass("Tool") then return end
    local bp = player:FindFirstChild("Backpack")
    if not bp then return end
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") then
            local tip = string.lower(tostring(tool.ToolTip or ""))
            if tip == "melee" or tip == "sword" or tip == "blox fruit" then
                pcall(function() hum:EquipTool(tool) end)
                return
            end
        end
    end
end

local function checkBusoKen()
    if State.AutoBuso then
        pcall(function() Shared.invokeCommF("Buso") end)
    end
    if State.AutoKen then
        pcall(function() Shared.invokeCommF("Ken") end)
    end
end

local function useSelectedSkills()
    if type(State.SkillKeys) ~= "table" or #State.SkillKeys == 0 then return end
    for _, name in ipairs(State.SkillKeys) do
        local key = keyMap[name]
        if key then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, key, false, game)
                task.wait(0.04)
                VirtualInputManager:SendKeyEvent(false, key, false, game)
            end)
        end
    end
    task.wait(State.SkillDelay)
end

local function handleDeath()
    if not State.AutoRespawn then return false end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then
        task.wait(1)
        pcall(function() player:LoadCharacter() end)
        return true
    end
    return false
end

local function antiAFK()
    if not State.AntiAFK then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

local function getCurrentQuestInfo()
    local pg = player:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local quest = main and main:FindFirstChild("Quest")
    if quest and quest.Visible then
        local title = quest:FindFirstChild("TitleFrame") and quest.TitleFrame:FindFirstChild("Title")
        if title and title.Text ~= "" then
            return title.Text
        end
    end
    local ok, res = pcall(function() return Shared.invokeCommF("GetQuest") end)
    if ok and type(res) == "table" then
        return res[1] or res.Name
    end
    return nil
end

local function tryAcceptQuest(isl)
    if isl and isl.npc then
        Shared.teleportTo(isl.npc, State.TweenSpeed)
        task.wait(0.15)
    end
    pcall(function() Shared.invokeCommF("GetQuest") end)
    if isl then
        pcall(function() Shared.invokeCommF("StartQuest", isl.mob, isl.level) end)
    end
end

local function tryAcceptBossQuest()
    pcall(function() Shared.invokeCommF("GetBossQuest", true) end)
    pcall(function() Shared.invokeCommF("BossQuest", true) end)
end

local function performFastAttack(char, hrp)
    equipAnyWeapon()
    Shared.fireCommando("FastAttack")
    local enemies = Shared.getEnemies(hrp.Position, State.KillAuraRange)
    if enemies[1] then
        Shared.attackEnemy(enemies[1])
    end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            local md = tool:FindFirstChild("MouseDown")
            if md then md:Fire() end
        end)
    end
    useSelectedSkills()
end

local started = false

local function startLoop(tab)
    if started then return end
    started = true
    if getgenv().ONYX_FarmLoop then getgenv().ONYX_FarmLoop.alive = false end
    local token = { alive = true }
    getgenv().ONYX_FarmLoop = token

    task.spawn(function()
        while token.alive do
            task.wait(State.Delay)

            if not tab.Page or not tab.Page.Parent then
                token.alive = false
                break
            end

            antiAFK()
            if handleDeath() then continue end

            local anyActive = State.FastAttack or State.KillAura or State.AutoLevel
                or State.AutoBoss or State.AutoSea2 or State.AutoSea3
                or State.AutoMastery or State.AutoBone or State.AutoFragment or State.AutoChest
            if not anyActive then
                task.wait(0.15)
                continue
            end

            local char, hrp, hum = Shared.getCharacter()
            if not char or not hrp or not hum then
                task.wait(0.2)
                continue
            end

            checkBusoKen()

            if State.FastAttack then
                performFastAttack(char, hrp)
            end

            if State.KillAura then
                for _, e in ipairs(Shared.getEnemies(hrp.Position, State.KillAuraRange)) do
                    Shared.attackEnemy(e)
                    break
                end
                useSelectedSkills()
            end

            if State.AutoSea2 then
                local lv = Shared.getPlayerLevel()
                if lv >= 700 then
                    Shared.teleportTo(Data.SeaUnlock[2].Pos, State.TweenSpeed)
                    Shared.invokeCommF("TravelDressrosa")
                else
                    State.AutoSea2 = false
                end
            end

            if State.AutoSea3 then
                local lv = Shared.getPlayerLevel()
                if lv >= 1500 then
                    Shared.teleportTo(Data.SeaUnlock[3].Pos, State.TweenSpeed)
                    Shared.invokeCommF("TravelZou")
                else
                    State.AutoSea3 = false
                end
            end

            if State.AutoBoss then
                tryAcceptBossQuest()
                local bossesFolder = workspace:FindFirstChild(Data.BossesFolder)
                if bossesFolder then
                    local myLv = Shared.getPlayerLevel()
                    for _, m in ipairs(bossesFolder:GetChildren()) do
                        local root = m:FindFirstChild("HumanoidRootPart")
                        local humB = m:FindFirstChildOfClass("Humanoid")
                        if root and humB and humB.Health > 0 then
                            local lvlVal = m:FindFirstChild("Level")
                            local bl = lvlVal and lvlVal:IsA("ValueBase") and lvlVal.Value or 0
                            if bl <= myLv + 350 then
                                if (root.Position - hrp.Position).Magnitude > 15 then
                                    Shared.teleportTo(root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                                else
                                    Shared.attackEnemy({ model = m, root = root, hum = humB })
                                    useSelectedSkills()
                                end
                                break
                            end
                        end
                    end
                end
            end

            if State.AutoLevel then
                local myLv = Shared.getPlayerLevel()
                local sea = Data:SeaForLevel(myLv)
                local isl = Data:IslandForLevel(myLv, sea)
                local questText = getCurrentQuestInfo()
                if not questText then
                    tryAcceptQuest(isl)
                    task.wait(0.2)
                else
                    local enemies = Shared.getEnemies(hrp.Position, 5000)
                    local target = nil
                    local qLower = string.lower(questText)
                    for _, e in ipairs(enemies) do
                        local nLower = string.lower(e.model.Name)
                        if string.find(qLower, nLower, 1, true) or string.find(nLower, qLower, 1, true) then
                            target = e
                            break
                        end
                    end
                    if not target then
                        for _, e in ipairs(enemies) do
                            if e.level <= myLv + 30 then
                                target = e
                                break
                            end
                        end
                    end
                    if target and target.root and target.root.Parent then
                        if target.dist > 15 then
                            Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                        else
                            equipAnyWeapon()
                            Shared.attackEnemy(target)
                            if State.FastAttack then Shared.fireCommando("FastAttack") end
                            useSelectedSkills()
                        end
                    else
                        if isl then
                            Shared.teleportTo(isl.pos, State.TweenSpeed)
                        end
                    end
                end
            end

            if State.AutoMastery then
                local info = Data.Mastery[State.MasteryIsland] or Data.Mastery.Cake
                local basePos = info.pos
                local enemies = Shared.getEnemies(basePos, 500)
                local target = enemies[1]
                if target and target.root and target.root.Parent then
                    if target.dist > 15 then
                        Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                    else
                        Shared.equipWeapon(State.MasteryWeapon)
                        Shared.attackEnemy(target)
                        useSelectedSkills()
                    end
                else
                    Shared.teleportTo(basePos, State.TweenSpeed)
                end
            end

            if State.AutoBone then
                local bonePos = Data.Mastery.Bone.pos
                local enemies = Shared.getEnemies(bonePos, 500)
                local target = enemies[1]
                if target and target.root and target.root.Parent then
                    if target.dist > 15 then
                        Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                    else
                        Shared.attackEnemy(target)
                        useSelectedSkills()
                    end
                else
                    Shared.teleportTo(bonePos, State.TweenSpeed)
                end
            end

            if State.AutoFragment then
                local bosses = workspace:FindFirstChild(Data.BossesFolder)
                if bosses then
                    for _, m in ipairs(bosses:GetChildren()) do
                        local root = m:FindFirstChild("HumanoidRootPart")
                        local humB = m:FindFirstChildOfClass("Humanoid")
                        if root and humB and humB.Health > 0 then
                            Shared.teleportTo(root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                            Shared.attackEnemy({ model = m, root = root, hum = humB })
                            break
                        end
                    end
                end
            end

            if State.AutoChest then
                local chest = findChest(hrp.Position)
                if chest then
                    Shared.teleportTo(chest:GetPivot().Position, State.TweenSpeed)
                    task.wait(State.ChestDelay)
                end
            end
        end
    end)
end

return {
    Name = "Farm",
    Order = 2,
    Build = function(tab, UI)
        local combat = tab:Section("Combat (Supported)")
        UI.Element.Toggle.new(combat, { Name = "Fast Attack", Callback = function(v) State.FastAttack = v end })
        UI.Element.Toggle.new(combat, { Name = "Auto Buso (Haki)", Callback = function(v) State.AutoBuso = v end })
        UI.Element.Toggle.new(combat, { Name = "Auto Ken (Observation)", Callback = function(v) State.AutoKen = v end })
        UI.Element.Dropdown.new(combat, {
            Name = "Auto Skills",
            Options = { "Z", "X", "C", "V", "F" },
            Default = { "Z", "X" },
            Multi = true,
            Callback = function(v) State.SkillKeys = v end,
        })
        UI.Element.Slider.new(combat, { Name = "Skill Delay", Min = 0.1, Max = 1.0, Step = 0.05, Default = 0.35, Callback = function(v) State.SkillDelay = v end })
        UI.Element.Toggle.new(combat, { Name = "Auto Equip Weapon", Default = true, Callback = function(v) State.AutoEquip = v end })
        UI.Element.Toggle.new(combat, { Name = "Auto Respawn", Default = true, Callback = function(v) State.AutoRespawn = v end })
        UI.Element.Toggle.new(combat, { Name = "Anti-AFK", Default = true, Callback = function(v) State.AntiAFK = v end })
        UI.Element.Slider.new(combat, { Name = "Tick Delay", Min = 0.05, Max = 0.5, Step = 0.01, Default = 0.12, Callback = function(v) State.Delay = v end })
        UI.Element.Slider.new(combat, { Name = "Teleport Speed", Min = 40, Max = 350, Step = 10, Default = 180, Callback = function(v) State.TweenSpeed = v end })

        local risky = tab:Section("High Risk (Ban Warning)")
        UI.Element.Toggle.new(risky, { Name = "Kill Aura (Use at own risk)", Callback = function(v) State.KillAura = v end })
        UI.Element.Slider.new(risky, { Name = "Kill Aura Range", Min = 20, Max = 500, Step = 10, Default = 120, Callback = function(v) State.KillAuraRange = v end })

        local lvl = tab:Section("Farm Level")
        UI.Element.Toggle.new(lvl, { Name = "Auto Farm Level", Callback = function(v) State.AutoLevel = v end })
        UI.Element.Toggle.new(lvl, { Name = "Auto Farm Boss Quest", Callback = function(v) State.AutoBoss = v end })

        local sea = tab:Section("Auto Sea Unlock")
        UI.Element.Toggle.new(sea, { Name = "Auto Sea 2 (Lv 700+)", Callback = function(v) State.AutoSea2 = v end })
        UI.Element.Toggle.new(sea, { Name = "Auto Sea 3 (Lv 1500+)", Callback = function(v) State.AutoSea3 = v end })

        local mastery = tab:Section("Farm Mastery")
        UI.Element.Toggle.new(mastery, { Name = "Auto Farm Mastery", Callback = function(v) State.AutoMastery = v end })
        UI.Element.Dropdown.new(mastery, { Name = "Mastery Island", Options = { "Cake", "Bone" }, Default = "Cake", Callback = function(v) State.MasteryIsland = v end })
        UI.Element.Dropdown.new(mastery, { Name = "Weapon Type", Options = { "Melee", "Sword", "Fruit", "Gun" }, Default = "Melee", Callback = function(v) State.MasteryWeapon = v end })

        local extras = tab:Section("Bone, Fragment & Chest")
        UI.Element.Toggle.new(extras, { Name = "Auto Farm Bone", Callback = function(v) State.AutoBone = v end })
        UI.Element.Toggle.new(extras, { Name = "Auto Farm Fragment (Boss)", Callback = function(v) State.AutoFragment = v end })
        UI.Element.Toggle.new(extras, { Name = "Auto Collect Chest", Callback = function(v) State.AutoChest = v end })
        UI.Element.Slider.new(extras, { Name = "Chest Delay", Min = 0.05, Max = 1.0, Step = 0.05, Default = 0.2, Callback = function(v) State.ChestDelay = v end })

        startLoop(tab)
    end,
}
