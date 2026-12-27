local Packages = ...
local Shared = Packages.Bundles:Import("Games/BloxFruit/_Shared.luau")
local CollectionService = game:GetService("CollectionService")
local VirtualUser = game:GetService("VirtualUser")
local Players = game:GetService("Players")

local player = Players.LocalPlayer

local State = {
    FastAttack = false,
    KillAura = false,
    AutoAura = false,
    AutoSkills = false,
    AutoEquip = true,
    AutoRespawn = true,
    AntiAFK = true,
    Range = 120,
    Delay = 0.12,
    TweenSpeed = 180,

    AutoLevel = false,
    AutoQuest = true,
    LevelIsland = "Bandits",

    AutoMastery = false,
    MasteryIsland = "Cake",
    MasteryWeapon = "Melee",

    AutoBone = false,
    AutoFragment = false,
    AutoChest = false,
    ChestDelay = 0.2,
}

local islandLookup = {}
local islandNames = {}
for _, isl in ipairs(Shared.ISLANDS) do
    islandLookup[isl.name] = isl
    table.insert(islandNames, isl.name)
end

local function findChest(origin)
    local best, bestDist = nil, math.huge
    for _, c in ipairs(CollectionService:GetTagged("_ChestTagged")) do
        if not c:GetAttribute("IsDisabled") then
            local dist = (c:GetPivot().Position - origin).Magnitude
            if dist < bestDist then
                bestDist = dist
                best = c
            end
        end
    end
    return best
end

local function getQuestMobName()
    local ok, quest = pcall(function()
        return Shared.invokeCommF("GetQuest")
    end)
    if not ok or not quest then return nil end
    if type(quest) == "table" then
        return quest[1] or quest.Name or nil
    end
    return nil
end

local function equipBestWeapon()
    if not State.AutoEquip then return end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local current = char:FindFirstChildOfClass("Tool")
    if current then return end
    local bp = player:FindFirstChild("Backpack")
    if not bp then return end
    local bestTool = nil
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") then
            local tip = string.lower(tostring(tool.ToolTip or ""))
            if tip == "melee" or tip == "sword" or tip == "blox fruit" then
                bestTool = tool
                break
            end
        end
    end
    if bestTool then
        pcall(function() hum:EquipTool(bestTool) end)
    end
end

local function antiAFK()
    if not State.AntiAFK then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

local function handleDeath()
    if not State.AutoRespawn then return end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then
        task.wait(1)
        pcall(function() player:LoadCharacter() end)
        return true
    end
    return false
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

            if State.AutoAura then Shared.checkAuras(true, true) end
            equipBestWeapon()

            if State.FastAttack then
                Shared.fireCommando("FastAttack")
                local tool = char:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("MouseDown") then
                    pcall(function() tool.MouseDown:Fire() end)
                end
            end

            if State.KillAura then
                for _, e in ipairs(Shared.getEnemies(hrp.Position, State.Range)) do
                    Shared.attackEnemy(e)
                end
            end

            if State.AutoLevel then
                if State.AutoQuest then
                    local questMob = getQuestMobName()
                    if questMob then
                        local enemies = Shared.getEnemies(hrp.Position, 5000)
                        local target = nil
                        for _, e in ipairs(enemies) do
                            if string.find(string.lower(e.model.Name), string.lower(questMob), 1, true) then
                                target = e
                                break
                            end
                        end
                        if target and target.root and target.root.Parent then
                            if target.dist > 15 then
                                Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                            else
                                Shared.attackEnemy(target)
                            end
                            continue
                        end
                    else
                        Shared.invokeCommF("GetQuest")
                    end
                end

                local enemies = Shared.getEnemies(hrp.Position, 5000)
                local myLv = Shared.getPlayerLevel()
                local target = nil
                for _, e in ipairs(enemies) do
                    if e.level <= myLv + 25 then
                        target = e
                        break
                    end
                end
                target = target or enemies[1]
                if target and target.root and target.root.Parent then
                    if target.dist > 15 then
                        Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                    else
                        Shared.attackEnemy(target)
                    end
                else
                    local isl = islandLookup[State.LevelIsland] or Shared.ISLANDS[1]
                    Shared.teleportTo(isl.pos, State.TweenSpeed)
                end
            elseif State.AutoMastery then
                local basePos = Shared.MASTERY_POS[State.MasteryIsland] or Shared.MASTERY_POS.Cake
                local enemies = Shared.getEnemies(basePos, 400)
                local target = enemies[1]
                if target and target.root and target.root.Parent then
                    if target.dist > 15 then
                        Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                    else
                        Shared.equipWeapon(State.MasteryWeapon)
                        Shared.attackEnemy(target)
                        if State.AutoSkills then Shared.useSkills() end
                    end
                else
                    Shared.teleportTo(basePos, State.TweenSpeed)
                end
            elseif State.AutoBone then
                local bonePos = Vector3.new(-9500, 180, 6100)
                local enemies = Shared.getEnemies(bonePos, 500)
                local target = enemies[1]
                if target and target.root and target.root.Parent then
                    if target.dist > 15 then
                        Shared.teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                    else
                        Shared.attackEnemy(target)
                    end
                else
                    Shared.teleportTo(bonePos, State.TweenSpeed)
                end
            elseif State.AutoFragment then
                local bosses = workspace:FindFirstChild("Bosses")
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
            elseif State.AutoChest then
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
        local combat = tab:Section("Combat")
        UI.Element.Toggle.new(combat, { Name = "Fast Attack", Callback = function(v) State.FastAttack = v end })
        UI.Element.Toggle.new(combat, { Name = "Kill Aura", Callback = function(v) State.KillAura = v end })
        UI.Element.Toggle.new(combat, { Name = "Auto Buso/Ken", Callback = function(v) State.AutoAura = v end })
        UI.Element.Toggle.new(combat, { Name = "Auto Skills (Z/X/C/V/F)", Callback = function(v) State.AutoSkills = v end })
        UI.Element.Toggle.new(combat, { Name = "Auto Equip Weapon", Callback = function(v) State.AutoEquip = v end })
        UI.Element.Toggle.new(combat, { Name = "Auto Respawn", Callback = function(v) State.AutoRespawn = v end })
        UI.Element.Toggle.new(combat, { Name = "Anti-AFK", Callback = function(v) State.AntiAFK = v end })
        UI.Element.Slider.new(combat, { Name = "Attack Range", Min = 20, Max = 500, Step = 10, Default = 120, Callback = function(v) State.Range = v end })
        UI.Element.Slider.new(combat, { Name = "Tick Delay", Min = 0.05, Max = 0.5, Step = 0.01, Default = 0.12, Callback = function(v) State.Delay = v end })
        UI.Element.Slider.new(combat, { Name = "Teleport Speed", Min = 40, Max = 350, Step = 10, Default = 180, Callback = function(v) State.TweenSpeed = v end })

        local lvl = tab:Section("Farm Level")
        UI.Element.Toggle.new(lvl, { Name = "Auto Farm Level", Callback = function(v) State.AutoLevel = v end })
        UI.Element.Toggle.new(lvl, { Name = "Auto Accept Quest", Callback = function(v) State.AutoQuest = v end })
        UI.Element.Dropdown.new(lvl, { Name = "Fallback Island", Options = islandNames, Default = "Bandits", Callback = function(v) State.LevelIsland = v end })
        UI.Element.Button.new(lvl, { Name = "Accept Current Quest", Callback = function() Shared.invokeCommF("GetQuest") end })

        local mastery = tab:Section("Farm Mastery")
        UI.Element.Toggle.new(mastery, { Name = "Auto Farm Mastery", Callback = function(v) State.AutoMastery = v end })
        UI.Element.Dropdown.new(mastery, { Name = "Mastery Island", Options = { "Cake", "Bone" }, Default = "Cake", Callback = function(v) State.MasteryIsland = v end })
        UI.Element.Dropdown.new(mastery, { Name = "Weapon Type", Options = { "Melee", "Sword", "Fruit", "Gun" }, Default = "Melee", Callback = function(v) State.MasteryWeapon = v end })

        local bone = tab:Section("Farm Bone")
        UI.Element.Toggle.new(bone, { Name = "Auto Farm Bone", Callback = function(v) State.AutoBone = v end })

        local fragment = tab:Section("Farm Fragment")
        UI.Element.Toggle.new(fragment, { Name = "Auto Farm Fragment (Boss)", Callback = function(v) State.AutoFragment = v end })

        local chest = tab:Section("Farm Chest")
        UI.Element.Toggle.new(chest, { Name = "Auto Collect Chest", Callback = function(v) State.AutoChest = v end })
        UI.Element.Slider.new(chest, { Name = "Chest Delay", Min = 0.05, Max = 1.0, Step = 0.05, Default = 0.2, Callback = function(v) State.ChestDelay = v end })

        startLoop(tab)
    end,
}
