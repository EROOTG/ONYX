local Data = {}

Data.Remotes = {
    CommF = "CommF_",
    Commando = "Commando",
}

Data.PlaceIds = {
    Sea1 = { 2753915549, 85211729168715 },
    Sea2 = { 4442272183, 79091703265657 },
    Sea3 = { 7449423635, 100117331123089 },
}

Data.SeaUnlock = {
    [2] = { Level = 700, Cmd = "TravelDressrosa", Pos = Vector3.new(-4620, 28, -800) },
    [3] = { Level = 1500, Cmd = "TravelZou", Pos = Vector3.new(-9500, 180, 6100) },
}

Data.MeleeStyles = {
    "combat", "dark step", "black leg", "electric", "water kung fu",
    "dragon breath", "superhuman", "death step", "sharkman karate",
    "electric claw", "dragon talon", "godhuman", "sanguine art",
}

Data.Islands = {
    { name = "Starter Island", sea = 1, level = 1, mob = "Bandit", pos = Vector3.new(1071, 16, 1426), npc = Vector3.new(1060, 16, 1547) },
    { name = "Marine Start", sea = 1, level = 1, mob = "Marine", pos = Vector3.new(-2573, 7, 2046), npc = nil },
    { name = "Middle Town", sea = 1, level = 1, mob = "Bandit", pos = Vector3.new(-655, 8, 1436), npc = nil },
    { name = "Jungle", sea = 1, level = 15, mob = "Monkey", pos = Vector3.new(-1249, 12, 341), npc = Vector3.new(-1249, 16, -363) },
    { name = "Pirate Village", sea = 1, level = 30, mob = "Pirate", pos = Vector3.new(-1122, 5, 3855), npc = Vector3.new(-1126, 16, 3354) },
    { name = "Desert", sea = 1, level = 60, mob = "Desert Bandit", pos = Vector3.new(1094, 6, 4192), npc = Vector3.new(-630, 16, 5588) },
    { name = "Frozen Village", sea = 1, level = 90, mob = "Snow Bandit", pos = Vector3.new(1198, 27, -1211), npc = Vector3.new(1195, 16, -561) },
    { name = "MarineFord", sea = 1, level = 120, mob = "Marine", pos = Vector3.new(-4505, 20, 4260), npc = Vector3.new(-4548, 28, -750) },
    { name = "Sky Islands", sea = 1, level = 150, mob = "God's Guard", pos = Vector3.new(-4970, 717, -2622), npc = Vector3.new(-4694, 145, 650) },
    { name = "Prison", sea = 1, level = 190, mob = "Prisoner", pos = Vector3.new(4854, 5, 740), npc = nil },
    { name = "Colosseum", sea = 1, level = 225, mob = "Gladiator", pos = Vector3.new(-1428, 7, -3014), npc = Vector3.new(-1417, 16, -3189) },
    { name = "Magma Village", sea = 1, level = 300, mob = "Magma Ninja", pos = Vector3.new(-5231, 8, 8504), npc = Vector3.new(-5247, 12, 8504) },
    { name = "Underwater City", sea = 1, level = 375, mob = "Fishman", pos = Vector3.new(61150, 20, 1550), npc = Vector3.new(61107, 1600, 1812) },
    { name = "Fountain City", sea = 1, level = 625, mob = "Raider", pos = Vector3.new(5127, 59, 4105), npc = Vector3.new(-113, 45, 6920) },

    { name = "Kingdom of Rose", sea = 2, level = 875, mob = "Raider", pos = Vector3.new(-100, 45, 7000), npc = Vector3.new(-113, 45, 6920) },
    { name = "Green Zone", sea = 2, level = 1000, mob = "Mercenary", pos = Vector3.new(-2448, 73, -3210), npc = Vector3.new(-2200, 45, 4420) },
    { name = "Graveyard", sea = 2, level = 1125, mob = "Zombie", pos = Vector3.new(4000, 45, 2000), npc = nil },
    { name = "Snow Mountain", sea = 2, level = 1250, mob = "Snow Trooper", pos = Vector3.new(753, 408, -5274), npc = nil },
    { name = "Hot and Cold", sea = 2, level = 1375, mob = "Magma Ninja", pos = Vector3.new(-6127, 15, -5040), npc = nil },
    { name = "Cursed Ship", sea = 2, level = 1500, mob = "Ghost", pos = Vector3.new(923, 125, 32885), npc = nil },
    { name = "Ice Castle", sea = 2, level = 1625, mob = "Frost", pos = Vector3.new(6148, 294, -6741), npc = nil },
    { name = "Forgotten Island", sea = 2, level = 1750, mob = "Pirate", pos = Vector3.new(-3032, 317, -10075), npc = nil },

    { name = "Port Town", sea = 3, level = 1875, mob = "Pirate", pos = Vector3.new(-12463, 331, -7552), npc = nil },
    { name = "Hydra Island", sea = 3, level = 2100, mob = "Raider", pos = Vector3.new(5800, 620, -2500), npc = Vector3.new(5750, 620, -2550) },
    { name = "Great Tree 3rd", sea = 3, level = 2300, mob = "Guardian", pos = Vector3.new(-2700, 700, -4500), npc = Vector3.new(-2750, 700, -4550) },
    { name = "Tiki Outpost", sea = 3, level = 2500, mob = "Tiki", pos = Vector3.new(-16500, 30, 1000), npc = Vector3.new(-16550, 30, 950) },
}

Data.Bosses = {
    { name = "The Gorilla King", sea = 1, pos = Vector3.new(-1260, 16, -140) },
    { name = "Bobby", sea = 1, pos = Vector3.new(-1120, 16, 3400) },
    { name = "The Saw", sea = 1, pos = Vector3.new(-1120, 16, 3400) },
    { name = "Mob Leader", sea = 1, pos = Vector3.new(4854, 5, 740) },
    { name = "Vice Admiral", sea = 1, pos = Vector3.new(-4505, 20, 4260) },
    { name = "Saber Expert", sea = 1, pos = Vector3.new(-1428, 7, -3014) },
    { name = "Warden", sea = 1, pos = Vector3.new(-4900, 28, -750) },
    { name = "Chief Warden", sea = 1, pos = Vector3.new(-4900, 28, -750) },
    { name = "Swan", sea = 1, pos = Vector3.new(-5231, 8, 8504) },
    { name = "Magma Admiral", sea = 1, pos = Vector3.new(-4550, 28, -820) },
    { name = "Fishman Lord", sea = 1, pos = Vector3.new(61150, 20, 1550) },
    { name = "Wysper", sea = 1, pos = Vector3.new(-4970, 717, -2622) },
    { name = "Thunder God", sea = 1, pos = Vector3.new(1980, 520, -680) },
    { name = "Cyborg", sea = 1, pos = Vector3.new(-4300, 145, 700) },
    { name = "Ice Admiral", sea = 1, pos = Vector3.new(-1400, 16, -3250) },
    { name = "Greybeard", sea = 1, pos = Vector3.new(5127, 59, 4105) },
    { name = "Diamond", sea = 1, pos = Vector3.new(61000, 1600, 1800) },
    { name = "Jeremy", sea = 1, pos = Vector3.new(-3032, 317, -10075) },
    { name = "Fajita", sea = 2, pos = Vector3.new(-100, 45, 7000) },
    { name = "Don Swan", sea = 2, pos = Vector3.new(-2448, 73, -3210) },
    { name = "Smoke Admiral", sea = 2, pos = Vector3.new(-6127, 15, -5040) },
    { name = "Order", sea = 2, pos = Vector3.new(923, 125, 32885) },
    { name = "Longma", sea = 2, pos = Vector3.new(6148, 294, -6741) },
    { name = "Cake Queen", sea = 3, pos = Vector3.new(-1940, 250, -12340) },
    { name = "Kilo Admiral", sea = 3, pos = Vector3.new(9000, 45, -5000) },
    { name = "Captain Zhen", sea = 3, pos = Vector3.new(-2700, 700, -4500) },
    { name = "Tiki Boss", sea = 3, pos = Vector3.new(-16500, 30, 1000) },
}

Data.Materials = {
    { name = "Leather", sea = 1, pos = Vector3.new(1071, 16, 1426) },
    { name = "Scrap Metal", sea = 1, pos = Vector3.new(-1122, 5, 3855) },
    { name = "Angel Wings", sea = 1, pos = Vector3.new(-4970, 717, -2622) },
    { name = "Magma Ore", sea = 1, pos = Vector3.new(-5231, 8, 8504) },
    { name = "Fish Tail", sea = 1, pos = Vector3.new(61150, 20, 1550) },
    { name = "Bone", sea = 3, pos = Vector3.new(-9500, 180, 6100) },
    { name = "Candy", sea = 3, pos = Vector3.new(-1800, 40, -11500) },
    { name = "Ectoplasm", sea = 2, pos = Vector3.new(-5000, 320, -3000) },
}

Data.Mastery = {
    Cake = {
        pos = Vector3.new(-1943.68, 251.51, -12337.88),
        mobs = { "Cookie Crafter", "Head Baker", "Cake Guard", "Baking Staff" },
    },
    Bone = {
        pos = Vector3.new(-9495.68, 453.59, 5977.35),
        mobs = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Possessed Mummy" },
    },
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