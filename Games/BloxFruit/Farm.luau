local Packages = ...
local Shared = Packages.Bundles:Import("Games/BloxFruit/_Shared.luau")
local Data = Shared.Data
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local State = {
    FastAttack = false,
    AutoBuso = false,
    AutoKen = false,
    SkillKeys = {},
    SkillDelay = 0.35,
    AutoEquip = false,
    EquipWeapon = "Melee",
    AutoRespawn = true,
    AntiAFK = true,

    KillAura = false,
    KillAuraRange = 120,

    AutoLevel = false,
    AutoBoss = false,
    AutoStats = false,
    StatsSelected = {},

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

local QUESTS = {
    [1] = {
        { lo = 1, hi = 9, mon = "Bandit", quest = "BanditQuest1", idx = 1, npc = Vector3.new(1060, 16, 1547), mob = Vector3.new(1085, 16, 1545) },
        { lo = 10, hi = 14, mon = "Monkey", quest = "JungleQuest", idx = 1, npc = Vector3.new(-1598, 37, 153), mob = Vector3.new(-1524, 50, 37) },
        { lo = 15, hi = 29, mon = "Gorilla", quest = "JungleQuest", idx = 2, npc = Vector3.new(-1598, 37, 153), mob = Vector3.new(-1128, 40, -451) },
        { lo = 30, hi = 39, mon = "Pirate", quest = "BuggyQuest1", idx = 1, npc = Vector3.new(-1140, 4, 3829), mob = Vector3.new(-1262, 40, 3905) },
        { lo = 40, hi = 59, mon = "Brute", quest = "BuggyQuest1", idx = 2, npc = Vector3.new(-1140, 4, 3829), mob = Vector3.new(-976, 55, 4304) },
        { lo = 60, hi = 74, mon = "Desert Bandit", quest = "DesertQuest", idx = 1, npc = Vector3.new(897, 6, 4389), mob = Vector3.new(938, 6, 4470) },
        { lo = 75, hi = 89, mon = "Desert Officer", quest = "DesertQuest", idx = 2, npc = Vector3.new(897, 6, 4389), mob = Vector3.new(1546, 14, 4384) },
        { lo = 90, hi = 99, mon = "Snow Bandit", quest = "SnowQuest", idx = 1, npc = Vector3.new(1385, 87, -1298), mob = Vector3.new(1303, 106, -1441) },
        { lo = 100, hi = 119, mon = "Snowman", quest = "SnowQuest", idx = 2, npc = Vector3.new(1385, 87, -1298), mob = Vector3.new(1180, 106, -1440) },
        { lo = 120, hi = 149, mon = "Marine", quest = "MarineQuest2", idx = 1, npc = Vector3.new(-4548, 28, -750), mob = Vector3.new(-4505, 20, 4260) },
        { lo = 150, hi = 174, mon = "Sky Bandit", quest = "SkyQuest", idx = 1, npc = Vector3.new(-4694, 145, 650), mob = Vector3.new(-4970, 145, 730) },
        { lo = 175, hi = 224, mon = "Prisoner", quest = "PrisonerQuest", idx = 1, npc = Vector3.new(4854, 5, 740), mob = Vector3.new(4854, 5, 740) },
        { lo = 225, hi = 299, mon = "Gladiator", quest = "ColosseumQuest", idx = 1, npc = Vector3.new(-1417, 16, -3189), mob = Vector3.new(-1428, 7, -3014) },
        { lo = 300, hi = 374, mon = "Magma Ninja", quest = "MagmaQuest", idx = 1, npc = Vector3.new(-5247, 12, 8504), mob = Vector3.new(-5231, 8, 8504) },
        { lo = 375, hi = 624, mon = "Fishman", quest = "FishmanQuest", idx = 1, npc = Vector3.new(61107, 1600, 1812), mob = Vector3.new(61150, 20, 1550) },
        { lo = 625, hi = 699, mon = "Raider", quest = "FountainQuest", idx = 1, npc = Vector3.new(-113, 45, 6920), mob = Vector3.new(5127, 59, 4105) },
    },
    [2] = {
        { lo = 700, hi = 874, mon = "Raider", quest = "PirateQuest2", idx = 1, npc = Vector3.new(-113, 45, 6920), mob = Vector3.new(-100, 45, 7000) },
        { lo = 875, hi = 999, mon = "Mercenary", quest = "GreenZoneQuest", idx = 1, npc = Vector3.new(-2200, 45, 4420), mob = Vector3.new(-2448, 73, -3210) },
        { lo = 1000, hi = 1124, mon = "Zombie", quest = "GraveyardQuest", idx = 1, npc = Vector3.new(4000, 45, 2000), mob = Vector3.new(4000, 45, 2000) },
        { lo = 1125, hi = 1249, mon = "Snow Trooper", quest = "SnowMountainQuest", idx = 1, npc = Vector3.new(753, 408, -5274), mob = Vector3.new(753, 408, -5274) },
        { lo = 1250, hi = 1374, mon = "Magma Ninja", quest = "HotColdQuest", idx = 1, npc = Vector3.new(-6127, 15, -5040), mob = Vector3.new(-6127, 15, -5040) },
        { lo = 1375, hi = 1499, mon = "Ghost", quest = "CursedShipQuest", idx = 1, npc = Vector3.new(923, 125, 32885), mob = Vector3.new(923, 125, 32885) },
        { lo = 1500, hi = 1624, mon = "Frost", quest = "IceCastleQuest", idx = 1, npc = Vector3.new(6148, 294, -6741), mob = Vector3.new(6148, 294, -6741) },
        { lo = 1625, hi = 1749, mon = "Pirate", quest = "ForgottenQuest", idx = 1, npc = Vector3.new(-3032, 317, -10075), mob = Vector3.new(-3032, 317, -10075) },
    },
    [3] = {
        { lo = 1750, hi = 1874, mon = "Pirate", quest = "PortTownQuest", idx = 1, npc = Vector3.new(-12463, 331, -7552), mob = Vector3.new(-12463, 331, -7552) },
        { lo = 1875, hi = 2099, mon = "Raider", quest = "HydraQuest", idx = 1, npc = Vector3.new(5750, 620, -2550), mob = Vector3.new(5800, 620, -2500) },
        { lo = 2100, hi = 2299, mon = "Guardian", quest = "GreatTreeQuest", idx = 1, npc = Vector3.new(-2750, 700, -4550), mob = Vector3.new(-2700, 700, -4500) },
        { lo = 2300, hi = 2500, mon = "Tiki", quest = "TikiQuest", idx = 1, npc = Vector3.new(-16550, 30, 950), mob = Vector3.new(-16500, 30, 1000) },
    },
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

local function getQuestData(level)
    local sea = 1
    if level >= 1500 then sea = 3
    elseif level >= 700 then sea = 2 end
    local list = QUESTS[sea] or QUESTS[1]
    for _, q in ipairs(list) do
        if level >= q.lo and level <= q.hi then
            return q
        end
    end
    return list[#list]
end

local function getCurrentQuestTitle()
    local pg = player:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local quest = main and main:FindFirstChild("Quest")
    if quest and quest.Visible then
        local tf = quest:FindFirstChild("TitleFrame")
        local t = tf and tf:FindFirstChild("Title")
        if t and t.Text ~= "" then return t.Text end
    end
    local ok, res = pcall(function() return Shared.invokeCommF("GetQuest") end)
    if ok and type(res) == "table" and res[1] then
        return tostring(res[1])
    end
    return nil
end

local function tryAcceptQuest(q)
    if not q then return end
    pcall(function() Shared.invokeCommF("StartQuest", q.quest, q.idx) end)
    task.wait(0.2)
    if getCurrentQuestTitle() then return end

    local char, hrp = Shared.getCharacter()
    if not char or not hrp or not q.npc then return end
    Shared.teleportTo(q.npc, State.TweenSpeed)

    local t0 = os.clock()
    while os.clock() - t0 < 2.0 do
        local _, curHrp = Shared.getCharacter()
        if not curHrp then break end
        if (curHrp.Position - q.npc).Magnitude <= 12 then break end
        task.wait(0.05)
    end

    pcall(function() Shared.invokeCommF("AbandonQuest") end)
    task.wait(0.1)
    pcall(function() Shared.invokeCommF("StartQuest", q.quest, q.idx) end)
    task.wait(0.25)
end

local function collectStatsList()
    local list = {}
    for name, enabled in pairs(State.StatsSelected) do
        if enabled then table.insert(list, name) end
    end
    return list
end

local started = false

local function startLoops(tab)
    if started then return end
    started = true

    task.spawn(function()
        while true do
            task.wait(0.015)
            if not tab.Container or not tab.Container.Parent then break end
            if State.FastAttack then
                pcall(Shared.fastAttack)
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(0.2)
            if not tab.Container or not tab.Container.Parent then break end
            local char, hrp, hum = Shared.getCharacter()
            if char and hrp and hum and hum.Health > 0 then
                if State.AutoBuso or State.AutoKen then
                    Shared.checkAuras(State.AutoBuso, State.AutoKen)
                end
                if State.AutoEquip then
                    Shared.equipWeapon(State.EquipWeapon)
                end
                if State.AutoStats then
                    Shared.autoStats(collectStatsList(), 1)
                end
                if State.AntiAFK then
                    Shared.antiAFK()
                end
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(State.Delay)
            if not tab.Container or not tab.Container.Parent then break end

            if State.AutoRespawn then
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health <= 0 then
                    task.wait(1)
                    pcall(function() player:LoadCharacter() end)
                    continue
                end
            end

            local char, hrp, hum = Shared.getCharacter()
            if not char or not hrp or not hum then
                task.wait(0.2)
                continue
            end

            if State.KillAura then
                for _, e in ipairs(Shared.getEnemies(hrp.Position, State.KillAuraRange)) do
                    Shared.attackEnemy(e)
                    break
                end
                Shared.useSelectedSkills(State.SkillKeys, State.SkillDelay)
            end

            if State.AutoSea2 then
                if Shared.getPlayerLevel() >= 700 then
                    Shared.teleportTo(Data.SeaUnlock[2].Pos, State.TweenSpeed)
                    Shared.invokeCommF("TravelDressrosa")
                else
                    State.AutoSea2 = false
                end
            end

            if State.AutoSea3 then
                if Shared.getPlayerLevel() >= 1500 then
                    Shared.teleportTo(Data.SeaUnlock[3].Pos, State.TweenSpeed)
                    Shared.invokeCommF("TravelZou")
                else
                    State.AutoSea3 = false
                end
            end

            if State.AutoBoss then
                pcall(function() Shared.invokeCommF("GetBossQuest", true) end)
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
                                    Shared.useSelectedSkills(State.SkillKeys, State.SkillDelay)
                                end
                                break
                            end
                        end
                    end
                end
            end

            if State.AutoLevel then
                local myLv = Shared.getPlayerLevel()
                local q = getQuestData(myLv)
                local questTitle = getCurrentQuestTitle()
                if not questTitle then
                    tryAcceptQuest(q)
                else
                    local enemies = Shared.getEnemies(hrp.Position, 5000)
                    local target = nil
                    local qLower = string.lower(questTitle)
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
                            Shared.attackEnemy(target)
                            Shared.useSelectedSkills(State.SkillKeys, State.SkillDelay)
                        end
                    elseif q then
                        Shared.teleportTo(q.mob, State.TweenSpeed)
                    end
                end
            end

            if State.AutoMastery then
                local pos = Data.MasteryPos[State.MasteryIsland] or Data.MasteryPos.Cake
                local enemies = Shared.getEnemies(pos, 500)
                local target = enemies[1]
                if target and target.root and target.root.Parent then
                    if target.dist > 15 then
                        Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                    else
                        Shared.equipWeapon(State.MasteryWeapon)
                        Shared.attackEnemy(target)
                        Shared.useSelectedSkills(State.SkillKeys, State.SkillDelay)
                    end
                else
                    Shared.teleportTo(pos, State.TweenSpeed)
                end
            end

            if State.AutoBone then
                local pos = Data.MasteryPos.Bone
                local enemies = Shared.getEnemies(pos, 500)
                local target = enemies[1]
                if target and target.root and target.root.Parent then
                    if target.dist > 15 then
                        Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                    else
                        Shared.attackEnemy(target)
                        Shared.useSelectedSkills(State.SkillKeys, State.SkillDelay)
                    end
                else
                    Shared.teleportTo(pos, State.TweenSpeed)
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
    Icon = "lucide:sword",
    Order = 2,
    Build = function(tab, Window, WindUI, Shared)
        local combat = tab:Section({ Title = "Combat" })
        combat:Toggle({
            Title = "Fast Attack",
            Desc = "Auto fire RegisterAttack + RegisterHit + LeftClick",
            Value = false,
            Callback = function(v) State.FastAttack = v end,
        })
        combat:Toggle({
            Title = "Auto Buso (Haki)",
            Value = false,
            Callback = function(v) State.AutoBuso = v end,
        })
        combat:Toggle({
            Title = "Auto Ken (Observation)",
            Value = false,
            Callback = function(v) State.AutoKen = v end,
        })
        combat:Dropdown({
            Title = "Auto Skills",
            Desc = "Default None. Select keys to cast automatically",
            Values = { "Z", "X", "C", "V", "F" },
            Value = {},
            Multi = true,
            Callback = function(v) State.SkillKeys = v or {} end,
        })
        combat:Slider({
            Title = "Skill Delay",
            Value = 0.35,
            Min = 0.1,
            Max = 1.0,
            Step = 0.05,
            Callback = function(v) State.SkillDelay = v end,
        })
        combat:Toggle({
            Title = "Auto Equip Weapon",
            Value = false,
            Callback = function(v) State.AutoEquip = v end,
        })
        combat:Dropdown({
            Title = "Weapon Type",
            Values = { "Melee", "Sword", "Gun", "Devil" },
            Value = "Melee",
            Callback = function(v) State.EquipWeapon = v end,
        })
        combat:Toggle({
            Title = "Auto Respawn",
            Value = true,
            Callback = function(v) State.AutoRespawn = v end,
        })
        combat:Toggle({
            Title = "Anti-AFK",
            Value = true,
            Callback = function(v) State.AntiAFK = v end,
        })
        combat:Slider({
            Title = "Tick Delay",
            Value = 0.12,
            Min = 0.05,
            Max = 0.5,
            Step = 0.01,
            Callback = function(v) State.Delay = v end,
        })
        combat:Slider({
            Title = "Teleport Speed",
            Value = 180,
            Min = 40,
            Max = 350,
            Step = 10,
            Callback = function(v) State.TweenSpeed = v end,
        })

        local risky = tab:Section({ Title = "High Risk (Ban Warning)" })
        risky:Toggle({
            Title = "Kill Aura (Use at own risk)",
            Value = false,
            Callback = function(v) State.KillAura = v end,
        })
        risky:Slider({
            Title = "Kill Aura Range",
            Value = 120,
            Min = 20,
            Max = 500,
            Step = 10,
            Callback = function(v) State.KillAuraRange = v end,
        })

        local lvl = tab:Section({ Title = "Farm Level" })
        lvl:Toggle({
            Title = "Auto Farm Level",
            Desc = "Auto accept quest, farm mob, switch island by level",
            Value = false,
            Callback = function(v) State.AutoLevel = v end,
        })
        lvl:Toggle({
            Title = "Auto Farm Boss Quest",
            Value = false,
            Callback = function(v) State.AutoBoss = v end,
        })
        lvl:Toggle({
            Title = "Auto Stats",
            Value = false,
            Callback = function(v) State.AutoStats = v end,
        })
        lvl:Dropdown({
            Title = "Stats",
            Values = { "Melee", "Defense", "Sword", "Gun", "Blox Fruit" },
            Value = { "Melee", "Defense", "Sword", "Blox Fruit" },
            Multi = true,
            Callback = function(v)
                State.StatsSelected = {
                    Melee = table.find(v, "Melee") ~= nil,
                    Defense = table.find(v, "Defense") ~= nil,
                    Sword = table.find(v, "Sword") ~= nil,
                    Gun = table.find(v, "Gun") ~= nil,
                    ["Blox Fruit"] = table.find(v, "Blox Fruit") ~= nil,
                }
            end,
        })

        local sea = tab:Section({ Title = "Auto Sea Unlock" })
        sea:Toggle({
            Title = "Auto Sea 2 (Lv 700+)",
            Value = false,
            Callback = function(v) State.AutoSea2 = v end,
        })
        sea:Toggle({
            Title = "Auto Sea 3 (Lv 1500+)",
            Value = false,
            Callback = function(v) State.AutoSea3 = v end,
        })

        local mastery = tab:Section({ Title = "Farm Mastery" })
        mastery:Toggle({
            Title = "Auto Farm Mastery",
            Value = false,
            Callback = function(v) State.AutoMastery = v end,
        })
        mastery:Dropdown({
            Title = "Mastery Island",
            Values = { "Cake", "Bone" },
            Value = "Cake",
            Callback = function(v) State.MasteryIsland = v end,
        })
        mastery:Dropdown({
            Title = "Weapon Type",
            Values = { "Melee", "Sword", "Devil", "Gun" },
            Value = "Melee",
            Callback = function(v) State.MasteryWeapon = v end,
        })

        local extras = tab:Section({ Title = "Bone, Fragment & Chest" })
        extras:Toggle({
            Title = "Auto Farm Bone",
            Value = false,
            Callback = function(v) State.AutoBone = v end,
        })
        extras:Toggle({
            Title = "Auto Farm Fragment (Boss)",
            Value = false,
            Callback = function(v) State.AutoFragment = v end,
        })
        extras:Toggle({
            Title = "Auto Collect Chest",
            Value = false,
            Callback = function(v) State.AutoChest = v end,
        })
        extras:Slider({
            Title = "Chest Delay",
            Value = 0.2,
            Min = 0.05,
            Max = 1.0,
            Step = 0.05,
            Callback = function(v) State.ChestDelay = v end,
        })

        startLoops(tab)
    end,
}