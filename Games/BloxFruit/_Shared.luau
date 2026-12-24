local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
local CommF = Remotes and Remotes:FindFirstChild("CommF_")
local Commando = Remotes and Remotes:FindFirstChild("Commando")

local Shared = {}

Shared.ISLANDS = {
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

Shared.BOSSES = {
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

Shared.MATERIALS = {
    { name = "Leather", pos = Vector3.new(1060, 16, 1540) },
    { name = "Iron", pos = Vector3.new(-1240, 16, -200) },
    { name = "Magic Brick", pos = Vector3.new(-4200, 145, 730) },
    { name = "Scrap Metal", pos = Vector3.new(-4620, 28, -800) },
    { name = "Bone", pos = Vector3.new(-9500, 180, 6100) },
    { name = "Candy", pos = Vector3.new(-1800, 40, -11500) },
    { name = "Ectoplasm", pos = Vector3.new(-5000, 320, -3000) },
    { name = "Bones", pos = Vector3.new(-2700, 700, -4500) },
}

Shared.MASTERY_POS = {
    Cake = Vector3.new(-1943.68, 251.51, -12337.88),
    Bone = Vector3.new(-9495.68, 453.59, 5977.35),
}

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
    local enemiesFolder = workspace:FindFirstChild("Enemies")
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
        if (weaponType == "Melee" and (tip == "Melee" or tip == "Sword" or tip == ""))
            or (weaponType == "Sword" and tip == "Sword")
            or (weaponType == "Gun" and tip == "Gun")
            or (weaponType == "Fruit" and tip == "Blox Fruit") then
            return current
        end
    end
    local bp = player:FindFirstChild("Backpack")
    if not bp then return nil end
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") then
            local tip = string.lower(tostring(tool.ToolTip or ""))
            if (weaponType == "Melee" and (tip == "Melee" or tip == "Sword" or tip == ""))
                or (weaponType == "Sword" and tip == "Sword")
                or (weaponType == "Gun" and tip == "Gun")
                or (weaponType == "Fruit" and tip == "Blox Fruit") then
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

function Shared.useSkills()
    local keys = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }
    for _, key in ipairs(keys) do
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
            game:GetService("VirtualInputManager"):SendKeyEvent(true, key, false, game)
            task.wait(0.05)
            game:GetService("VirtualInputManager"):SendKeyEvent(false, key, false, game)
        end)
    end
end

function Shared.checkAuras(autoBuso, autoKen)
    local data = player:FindFirstChild("Data")
    local hasBuso = data and data:FindFirstChild("Buso") and data.Buso.Value
    local hasKen = data and data:FindFirstChild("Ken") and data.Ken.Value
    if autoBuso and not hasBuso then Shared.invokeCommF("Buso") end
    if autoKen and not hasKen then Shared.invokeCommF("Ken") end
end

function Shared.antiAFK()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

return Shared