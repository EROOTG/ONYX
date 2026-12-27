local Data = {}

Data.Remotes = {
    CommF = "CommF_",
    Commando = "Commando",
}

Data.SeaUnlock = {
    [2] = { Level = 700, Cmd = "TravelDressrosa", Pos = Vector3.new(-4620, 28, -800) },
    [3] = { Level = 1500, Cmd = "TravelZou", Pos = Vector3.new(-9500, 180, 6100) },
}

Data.Islands = {
    { name = "Bandits", sea = 1, level = 5, pos = Vector3.new(1060, 16, 1540) },
    { name = "Jungle", sea = 1, level = 20, pos = Vector3.new(-1240, 16, -200) },
    { name = "Pirate Village", sea = 1, level = 40, pos = Vector3.new(-1180, 16, 3340) },
    { name = "Desert", sea = 1, level = 60, pos = Vector3.new(-950, 16, 5550) },
    { name = "Frozen Village", sea = 1, level = 90, pos = Vector3.new(1140, 16, -780) },
    { name = "Marine Ford", sea = 1, level = 120, pos = Vector3.new(-4620, 28, -800) },
    { name = "Skyland", sea = 1, level = 160, pos = Vector3.new(-4200, 145, 730) },
    { name = "Colosseum", sea = 1, level = 220, pos = Vector3.new(-1450, 16, -3200) },
    { name = "Underwater City", sea = 1, level = 280, pos = Vector3.new(61000, 1600, 1800) },
    { name = "Great Tree", sea = 1, level = 350, pos = Vector3.new(1980, 520, -680) },
    { name = "Castle on the Sea", sea = 1, level = 450, pos = Vector3.new(-5000, 320, -3000) },
    { name = "Haunted Castle", sea = 1, level = 550, pos = Vector3.new(-9500, 180, 6100) },
    { name = "Sea of Treats", sea = 1, level = 700, pos = Vector3.new(-1800, 40, -11500) },
    { name = "Kingdom of Rose", sea = 2, level = 875, pos = Vector3.new(-100, 45, 7000) },
    { name = "Green Zone", sea = 2, level = 1000, pos = Vector3.new(-2200, 45, 4500) },
    { name = "Graveyard", sea = 2, level = 1125, pos = Vector3.new(4000, 45, 2000) },
    { name = "Snow Mountain", sea = 2, level = 1250, pos = Vector3.new(2500, 45, -2500) },
    { name = "Hot and Cold", sea = 2, level = 1375, pos = Vector3.new(-4000, 45, -3000) },
    { name = "Cursed Ship", sea = 2, level = 1500, pos = Vector3.new(9000, 45, -5000) },
    { name = "Ice Castle", sea = 2, level = 1625, pos = Vector3.new(5500, 45, -7000) },
    { name = "Port Town", sea = 3, level = 1875, pos = Vector3.new(-300, 16, 5000) },
    { name = "Hydra Island", sea = 3, level = 2100, pos = Vector3.new(5800, 620, -2500) },
    { name = "Great Tree 3rd", sea = 3, level = 2300, pos = Vector3.new(-2700, 700, -4500) },
    { name = "Tiki Outpost", sea = 3, level = 2500, pos = Vector3.new(-16500, 30, 1000) },
}

Data.Bosses = {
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
    { name = "Cake Queen", pos = Vector3.new(-1940, 250, -12340) },
    { name = "Kilo Admiral", pos = Vector3.new(9000, 45, -5000) },
    { name = "Captain Zhen", pos = Vector3.new(-2700, 700, -4500) },
    { name = "Tiki Boss", pos = Vector3.new(-16500, 30, 1000) },
}

Data.Materials = {
    { name = "Leather", pos = Vector3.new(1060, 16, 1540) },
    { name = "Iron", pos = Vector3.new(-1240, 16, -200) },
    { name = "Magic Brick", pos = Vector3.new(-4200, 145, 730) },
    { name = "Scrap Metal", pos = Vector3.new(-4620, 28, -800) },
    { name = "Bone", pos = Vector3.new(-9500, 180, 6100) },
    { name = "Candy", pos = Vector3.new(-1800, 40, -11500) },
    { name = "Ectoplasm", pos = Vector3.new(-5000, 320, -3000) },
    { name = "Bones", pos = Vector3.new(-2700, 700, -4500) },
}

Data.MasteryPos = {
    Cake = Vector3.new(-1943.68, 251.51, -12337.88),
    Bone = Vector3.new(-9495.68, 453.59, 5977.35),
}

Data.ChestTags = { "_ChestTagged" }
Data.EnemiesFolder = "Enemies"
Data.BossesFolder = "Bosses"
Data.ChestsFolder = "Chests"

function Data:IslandByName(name)
    for _, isl in ipairs(self.Islands) do
        if isl.name == name then return isl end
    end
    return nil
end

function Data:IslandForLevel(level, sea)
    local best = nil
    for _, isl in ipairs(self.Islands) do
        if (not sea or isl.sea == sea) and isl.level <= level then
            best = isl
        end
    end
    return best or self.Islands[1]
end

function Data:SeaForLevel(level)
    if level >= 1500 then return 3 end
    if level >= 700 then return 2 end
    return 1
end

return Data
