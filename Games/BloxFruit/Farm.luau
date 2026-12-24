local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
local CommF = Remotes and Remotes:FindFirstChild("CommF_")
local Commando = Remotes and Remotes:FindFirstChild("Commando")

local State = {
    FastAttack = false,
    KillAura = false,
    BringEnemies = false,
    AutoBuso = false,
    AutoKen = false,
    AutoLevel = false,
    AutoChest = false,
    Range = 120,
    Delay = 0.12,
    TweenSpeed = 180,
    Island = "Bandits",
    Boss = "None",
}

local ISLANDS = {
    { name = "Bandits", level = 5, pos = Vector3.new(1060, 16, 1540) },
    { name = "Jungle", level = 20, pos = Vector3.new(-1240, 16, -200) },
    { name = "Pirate Village", level = 40, pos = Vector3.new(-1180, 16, 3340) },
    { name = "Desert", level = 60, pos = Vector3.new(-950, 16, 5550) },
    { name = "Frozen Village", level = 90, pos = Vector3.new(1140, 16, -780) },
    { name = "Marine Ford", level = 120, pos = Vector3.new(-4620, 28, -800) },
    { name = "Skyland", level = 160, pos = Vector3.new(-4200, 145, 730) },
    { name = "Colosseum", level = 220, pos = Vector3.new(-1450, 16, -3200) },
    { name = "Underwater City", level = 280, pos = Vector3.new(61000, 1600, 1800) },
    { name = "Great Tree", level = 350, pos = Vector3.new(1980, 520, -680) },
    { name = "Castle on the Sea", level = 450, pos = Vector3.new(-5000, 320, -3000) },
    { name = "Haunted Castle", level = 550, pos = Vector3.new(-9500, 180, 6100) },
    { name = "Sea of Treats", level = 700, pos = Vector3.new(-1800, 40, -11500) },
    { name = "Hydra Island", level = 900, pos = Vector3.new(5800, 620, -2500) },
    { name = "Great Tree 3rd", level = 1100, pos = Vector3.new(-2700, 700, -4500) },
    { name = "Tiki Outpost", level = 1500, pos = Vector3.new(-16500, 30, 1000) },
}

local BOSSES = {
    { name = "Gorilla King", pos = Vector3.new(-1260, 16, -140) },
    { name = "Bobby", pos = Vector3.new(-1120, 16, 3400) },
    { name = "Dr. Boron", pos = Vector3.new(-980, 16, 5600) },
    { name = "The Mayor", pos = Vector3.new(1150, 16, -760) },
    { name = "Magma Admiral", pos = Vector3.new(-4550, 28, -820) },
    { name = "Warden", pos = Vector3.new(-4900, 28, -750) },
    { name = "Cyborg", pos = Vector3.new(-4300, 145, 700) },
    { name = "Ice Admiral", pos = Vector3.new(-1400, 16, -3250) },
    { name = "Diamond", pos = Vector3.new(61000, 1600, 1800) },
    { name = "Thunder God", pos = Vector3.new(1980, 520, -680) },
    { name = "Soul Reaper", pos = Vector3.new(-9500, 180, 6100) },
}

local islandLookup = {}
local islandNames = {}
for _, isl in ipairs(ISLANDS) do
    islandLookup[isl.name] = isl
    table.insert(islandNames, isl.name)
end

local bossLookup = {}
local bossNames = { "None" }
for _, b in ipairs(BOSSES) do
    bossLookup[b.name] = b
    table.insert(bossNames, b.name)
end

local function fireCommando(cmd, ...)
    if not Commando then return end
    local args = { ... }
    pcall(function()
        Commando:FireServer(cmd, table.unpack(args))
    end)
end

local function invokeCommF(cmd, ...)
    if not CommF then return nil end
    local args = { ... }
    local ok, res = pcall(function()
        return CommF_:InvokeServer(cmd, table.unpack(args))
    end)
    if ok then return res end
    return nil
end

local function getCharacter()
    local char = player.Character
    if not char then return nil, nil, nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    return char, hrp, hum
end

local function teleportTo(pos, speed)
    local char, hrp, hum = getCharacter()
    if not char or not hrp then return end
    if hum then hum.Health = hum.MaxHealth end
    local target = CFrame.new(pos)
    if not speed or speed <= 0 then
        char:PivotTo(target)
        return
    end
    local dist = (hrp.Position - pos).Magnitude
    local duration = math.clamp(dist / speed, 0.05, 1.5)
    local startCF = hrp.CFrame
    local t0 = os.clock()
    task.spawn(function()
        while os.clock() - t0 < duration do
            if not hrp.Parent then break end
            local alpha = math.clamp((os.clock() - t0) / duration, 0, 1)
            hrp.CFrame = startCF:Lerp(target, alpha)
            RunService.RenderStepped:Wait()
        end
        if hrp.Parent then
            hrp.CFrame = target
        end
    end)
end

local function getEnemies()
    local list = {}
    local enemiesFolder = workspace:FindFirstChild("Enemies")
    if not enemiesFolder then return list end
    local char, hrp = getCharacter()
    if not hrp then return list end
    local origin = hrp.Position
    for _, model in ipairs(enemiesFolder:GetChildren()) do
        if model:IsA("Model") then
            local root = model:FindFirstChild("HumanoidRootPart")
            local hum = model:FindFirstChildOfClass("Humanoid")
            if root and hum and hum.Health > 0 then
                local dist = (root.Position - origin).Magnitude
                local lvlVal = model:FindFirstChild("Level")
                local lvl = lvlVal and lvlVal:IsA("ValueBase") and lvlVal.Value or 0
                table.insert(list, {
                    model = model,
                    root = root,
                    hum = hum,
                    dist = dist,
                    level = lvl,
                })
            end
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

local function getPlayerLevel()
    local data = player:FindFirstChild("Data")
    if data then
        local lv = data:FindFirstChild("Level")
        if lv and lv:IsA("ValueBase") then return lv.Value end
    end
    return 1
end

local function attackEnemy(enemy)
    local char, hrp = getCharacter()
    if not char or not hrp or not enemy.root.Parent then return end
    local targetPos = enemy.root.Position + enemy.root.CFrame.LookVector * 2.5
    hrp.CFrame = CFrame.new(targetPos, enemy.root.Position)
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            if tool:FindFirstChild("MouseDown") then
                tool:FindFirstChild("MouseDown"):Fire()
            end
        end)
    end
    fireCommando("Attack", enemy.model)
end

local function checkAuras()
    local data = player:FindFirstChild("Data")
    local hasBuso = data and data:FindFirstChild("Buso") and data.Buso.Value
    local hasKen = data and data:FindFirstChild("Ken") and data.Ken.Value
    if State.AutoBuso and not hasBuso then
        invokeCommF("Buso")
    end
    if State.AutoKen and not hasKen then
        invokeCommF("Ken")
    end
end

local function findQuestTargetPos()
    local myLv = getPlayerLevel()
    local best = ISLANDS[1]
    for _, isl in ipairs(ISLANDS) do
        if isl.level <= myLv + 15 then
            best = isl
        end
    end
    return best
end

local started = false

local function startLoops(tab)
    if started then return end
    started = true

    if getgenv().ONYX_FarmToken then
        getgenv().ONYX_FarmToken.alive = false
    end
    local token = { alive = true }
    getgenv().ONYX_FarmToken = token

    task.spawn(function()
        while token.alive do
            task.wait(State.Delay)

            if not tab.Page or not tab.Page.Parent then
                token.alive = false
                break
            end

            if not State.FastAttack and not State.KillAura and not State.BringEnemies and not State.AutoLevel and not State.AutoChest then
                task.wait(0.15)
                continue
            end

            local char, hrp, hum = getCharacter()
            if not char or not hrp or not hum then
                task.wait(0.2)
                continue
            end

            if hum.Health <= 0 then
                task.wait(0.3)
                continue
            end

            checkAuras()

            if State.BringEnemies then
                local enemies = getEnemies()
                for i = 1, math.min(#enemies, 12) do
                    local e = enemies[i]
                    if e.root and e.root.Parent then
                        e.root.CFrame = hrp.CFrame * CFrame.new(0, 0, -3 - i * 1.5)
                    end
                end
            end

            if State.KillAura then
                local enemies = getEnemies()
                for _, e in ipairs(enemies) do
                    if e.dist <= State.Range then
                        attackEnemy(e)
                    end
                end
            end

            if State.FastAttack then
                fireCommando("FastAttack")
                local tool = char:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("MouseDown") then
                    pcall(function() tool.MouseDown:Fire() end)
                end
            end

            if State.AutoChest then
                local chests = workspace:FindFirstChild("Chests") or workspace:FindFirstChild("Chest")
                if chests then
                    for _, c in ipairs(chests:GetChildren()) do
                        if c:IsA("Model") or c:IsA("BasePart") then
                            local pos = c:IsA("Model") and c:FindFirstChild("HumanoidRootPart") or c
                            if pos then
                                teleportTo(pos.Position, State.TweenSpeed)
                                if CommF then
                                    pcall(function() CommF_:InvokeServer("CollectChest") end)
                                end
                                task.wait(0.25)
                                break
                            end
                        end
                    end
                end
            end

            if State.AutoLevel then
                local enemies = getEnemies()
                local target = nil
                if #enemies > 0 then
                    for _, e in ipairs(enemies) do
                        if e.level <= getPlayerLevel() + 25 then
                            target = e
                            break
                        end
                    end
                    target = target or enemies[1]
                end

                if target and target.root and target.root.Parent then
                    if target.dist > 15 then
                        teleportTo(target.root.Position + Vector3.new(0, 3, 6), State.TweenSpeed)
                    else
                        attackEnemy(target)
                    end
                else
                    local isl = findQuestTargetPos()
                    if isl then
                        teleportTo(isl.pos, State.TweenSpeed)
                    end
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

        UI.Element.Toggle.new(combat, {
            Name = "Fast Attack",
            Default = false,
            Callback = function(v) State.FastAttack = v end,
        })
        UI.Element.Toggle.new(combat, {
            Name = "Kill Aura",
            Default = false,
            Callback = function(v) State.KillAura = v end,
        })
        UI.Element.Toggle.new(combat, {
            Name = "Bring Enemies",
            Default = false,
            Callback = function(v) State.BringEnemies = v end,
        })
        UI.Element.Divider.new(combat)
        UI.Element.Toggle.new(combat, {
            Name = "Auto Buso (Haki)",
            Default = false,
            Callback = function(v) State.AutoBuso = v end,
        })
        UI.Element.Toggle.new(combat, {
            Name = "Auto Ken (Observation)",
            Default = false,
            Callback = function(v) State.AutoKen = v end,
        })
        UI.Element.Slider.new(combat, {
            Name = "Attack Range",
            Min = 20, Max = 500, Step = 10, Default = 120,
            Callback = function(v) State.Range = v end,
        })
        UI.Element.Slider.new(combat, {
            Name = "Attack Delay",
            Min = 0.05, Max = 0.5, Step = 0.01, Default = 0.12,
            Callback = function(v) State.Delay = v end,
        })

        local farm = tab:Section("Auto Farm")

        UI.Element.Toggle.new(farm, {
            Name = "Auto Farm Level",
            Default = false,
            Callback = function(v) State.AutoLevel = v end,
        })
        UI.Element.Toggle.new(farm, {
            Name = "Auto Collect Chest",
            Default = false,
            Callback = function(v) State.AutoChest = v end,
        })
        UI.Element.Slider.new(farm, {
            Name = "Teleport Speed",
            Min = 40, Max = 350, Step = 10, Default = 180,
            Callback = function(v) State.TweenSpeed = v end,
        })
        UI.Element.Button.new(farm, {
            Name = "Accept Current Quest",
            Callback = function()
                invokeCommF("GetQuest")
            end,
        })

        local tp = tab:Section("Teleport")

        UI.Element.Dropdown.new(tp, {
            Name = "Island",
            Options = islandNames,
            Default = "Bandits",
            Callback = function(v) State.Island = v end,
        })
        UI.Element.Button.new(tp, {
            Name = "Teleport To Island",
            Callback = function()
                local isl = islandLookup[State.Island]
                if isl then
                    teleportTo(isl.pos, State.TweenSpeed)
                end
            end,
        })

        UI.Element.Divider.new(tp)

        UI.Element.Dropdown.new(tp, {
            Name = "Boss",
            Options = bossNames,
            Default = "None",
            Callback = function(v) State.Boss = v end,
        })
        UI.Element.Button.new(tp, {
            Name = "Teleport To Boss",
            Callback = function()
                local b = bossLookup[State.Boss]
                if b then
                    teleportTo(b.pos, State.TweenSpeed)
                end
            end,
        })
        UI.Element.Button.new(tp, {
            Name = "Bring Boss",
            Callback = function()
                local b = bossLookup[State.Boss]
                local _, hrp = getCharacter()
                if b and hrp then
                    local bossesFolder = workspace:FindFirstChild("Bosses")
                    if bossesFolder then
                        for _, m in ipairs(bossesFolder:GetChildren()) do
                            if string.find(string.lower(m.Name), string.lower(State.Boss), 1, true) then
                                local root = m:FindFirstChild("HumanoidRootPart")
                                if root then
                                    root.CFrame = hrp.CFrame * CFrame.new(0, 0, -6)
                                end
                            end
                        end
                    end
                end
            end,
        })

        startLoops(tab)
    end,
}
