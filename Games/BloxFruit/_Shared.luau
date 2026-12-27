local Packages = ...
local Data = Packages.Bundles:Import("Games/BloxFruit/Data.luau")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
local CommF = Remotes and Remotes:FindFirstChild(Data.Remotes.CommF)
local Commando = Remotes and Remotes:FindFirstChild(Data.Remotes.Commando)

local Shared = {}
Shared.Data = Data
Shared.ISLANDS = Data.Islands
Shared.BOSSES = Data.Bosses
Shared.MATERIALS = Data.Materials
Shared.MASTERY_POS = Data.MasteryPos
Shared.SEA_UNLOCK = Data.SeaUnlock

local Net = nil
task.spawn(function()
    local mods = ReplicatedStorage:WaitForChild("Modules", 10)
    if mods then
        Net = mods:WaitForChild("Net", 10)
    end
end)

function Shared.getCharacter()
    local char = player.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

function Shared.getPlayerLevel()
    local data = player:FindFirstChild("Data")
    if data then
        local lv = data:FindFirstChild("Level")
        if lv and lv:IsA("ValueBase") then return lv.Value end
    end
    return 1
end

function Shared.getPoints()
    local data = player:FindFirstChild("Data")
    if data then
        local p = data:FindFirstChild("Points")
        if p and p:IsA("ValueBase") then return p.Value end
    end
    return 0
end

function Shared.fireCommando(cmd, a, b)
    if not Commando then return end
    pcall(function() Commando:FireServer(cmd, a, b) end)
end

function Shared.invokeCommF(cmd, a, b)
    if not CommF then return nil end
    local ok, res = pcall(function() return CommF_:InvokeServer(cmd, a, b) end)
    if ok then return res end
    return nil
end

function Shared.teleportTo(pos, speed)
    local char, hrp, hum = Shared.getCharacter()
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
        if hrp.Parent then hrp.CFrame = target end
    end)
end

function Shared.getEnemies(centerPos, radius)
    local list = {}
    local enemiesFolder = workspace:FindFirstChild(Data.EnemiesFolder)
    if not enemiesFolder then return list end
    local _, hrp = Shared.getCharacter()
    local origin = centerPos or (hrp and hrp.Position) or Vector3.zero
    radius = radius or 5000
    for _, model in ipairs(enemiesFolder:GetChildren()) do
        if model:IsA("Model") then
            local root = model:FindFirstChild("HumanoidRootPart")
            local hum = model:FindFirstChildOfClass("Humanoid")
            if root and hum and hum.Health > 0 then
                local dist = (root.Position - origin).Magnitude
                if dist <= radius then
                    local lvlVal = model:FindFirstChild("Level")
                    local lvl = lvlVal and lvlVal:IsA("ValueBase") and lvlVal.Value or 0
                    table.insert(list, { model = model, root = root, hum = hum, dist = dist, level = lvl })
                end
            end
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

function Shared.equipWeapon(weaponType)
    local char = player.Character
    if not char then return nil end
    local current = char:FindFirstChildOfClass("Tool")
    if current then
        local tip = string.lower(tostring(current.ToolTip or ""))
        if (weaponType == "Melee" and (tip == "melee" or tip == "sword" or tip == ""))
            or (weaponType == "Sword" and tip == "sword")
            or (weaponType == "Gun" and tip == "gun")
            or (weaponType == "Fruit" and tip == "blox fruit") then
            return current
        end
    end
    local bp = player:FindFirstChild("Backpack")
    if not bp then return nil end
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") then
            local tip = string.lower(tostring(tool.ToolTip or ""))
            if (weaponType == "Melee" and (tip == "melee" or tip == "sword" or tip == ""))
                or (weaponType == "Sword" and tip == "sword")
                or (weaponType == "Gun" and tip == "gun")
                or (weaponType == "Fruit" and tip == "blox fruit") then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    pcall(function() hum:EquipTool(tool) end)
                    return tool
                end
            end
        end
    end
    return nil
end

function Shared.attackEnemy(enemy)
    local char, hrp = Shared.getCharacter()
    if not char or not hrp or not enemy.root or not enemy.root.Parent then return end
    local targetPos = enemy.root.Position + enemy.root.CFrame.LookVector * 2.5
    hrp.CFrame = CFrame.new(targetPos, enemy.root.Position)
    Shared.fireCommando("Attack", enemy.root)
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            local mouse = tool:FindFirstChild("MouseDown")
            if mouse then mouse:Fire() end
        end)
    end
end

function Shared.fastAttack()
    local char, hrp = Shared.getCharacter()
    if not char or not hrp then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end
    local tip = string.lower(tostring(tool.ToolTip or ""))
    if tip ~= "melee" and tip ~= "sword" and tip ~= "blox fruit" then return end

    local enemies = Shared.getEnemies(hrp.Position, 1000)
    local targetPart = enemies[1] and enemies[1].root or nil

    if Net then
        local attackRemote = Net:FindFirstChild("RE/RegisterAttack")
        local hitRemote = Net:FindFirstChild("RE/RegisterHit")
        if attackRemote then
            pcall(function() attackRemote:FireServer(0.01) end)
        end
        if hitRemote and targetPart then
            local hitList = {}
            for i = 1, math.min(#enemies, 2) do
                table.insert(hitList, enemies[i].root)
            end
            pcall(function() hitRemote:FireServer(targetPart, hitList) end)
        end
    end

    if tool:FindFirstChild("LeftClickRemote") then
        local direction = targetPart and (targetPart.Position - hrp.Position).Unit or hrp.CFrame.LookVector
        pcall(function() tool.LeftClickRemote:FireServer(direction, 1) end)
    end
end

function Shared.autoStats(statNames, amount)
    if not CommF then return end
    local map = {
        Melee = "Melee",
        Defense = "Defense",
        Sword = "Sword",
        Gun = "Gun",
        Fruit = "Demon Fruit",
    }
    for _, name in ipairs(statNames) do
        local apiName = map[name]
        if apiName then
            pcall(function() CommF_:InvokeServer("AddPoint", apiName, amount or 1) end)
        end
    end
end

function Shared.useSkills()
    local keys = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }
    for _, key in ipairs(keys) do
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
            VirtualInputManager:SendKeyEvent(true, key, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, key, false, game)
        end)
    end
end

function Shared.checkAuras(autoBuso, autoKen)
    local char = player.Character
    if not char then return end
    if autoBuso and not char:FindFirstChild("HasBuso") then
        pcall(function() CommF_:InvokeServer("Buso") end)
    end
    if autoKen and not char:FindFirstChild("HasKen") then
        pcall(function() CommF_:InvokeServer("Ken") end)
    end
end

function Shared.antiAFK()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

return Shared
