local BaseNames = {
    "Mango",
    "Bonk",
    "Zibby",
    "Galaxy",
    "Noodle",
    "Biscuit",
    "Pixel",
    "Mochi",
    "Taco",
    "Waffle",
    "Pickle",
    "Donut",
    "Cactus",
    "Pudding",
    "Nugget",
    "Sprout",
    "Bubble",
    "Comet",
    "Dusty",
    "Fizzy",
    "Gizmo",
    "Honey",
    "Inky",
    "Jelly",
    "Kooki",
}

local Buffs = {
    { Name = "Golden", Color = Color3.fromRGB(255, 210, 60), Size = 1, CoinMultiplier = 2 },
    { Name = "Diamond", Color = Color3.fromRGB(120, 220, 255), Size = 1, CoinMultiplier = 3 },
    { Name = "Big", Color = Color3.fromRGB(120, 200, 120), Size = 1.5, CoinMultiplier = 1 },
    { Name = "Huge", Color = Color3.fromRGB(180, 90, 255), Size = 2, CoinMultiplier = 1 },
    { Name = "Tiny", Color = Color3.fromRGB(255, 150, 180), Size = 0.7, CoinMultiplier = 1 },
    { Name = "Fast", Color = Color3.fromRGB(255, 130, 70), Size = 1.1, CoinMultiplier = 1.5 },
    { Name = "Lucky", Color = Color3.fromRGB(80, 255, 160), Size = 1, CoinMultiplier = 1.5 },
    { Name = "Shadow", Color = Color3.fromRGB(70, 70, 90), Size = 1, CoinMultiplier = 1.25 },
    { Name = "Fire", Color = Color3.fromRGB(255, 80, 40), Size = 1.2, CoinMultiplier = 1.25 },
    { Name = "Ice", Color = Color3.fromRGB(140, 180, 255), Size = 1.1, CoinMultiplier = 1.25 },
}

local RarityData = {
    { Name = "Common", Weight = 1000, Coins = 10, Color = Color3.fromRGB(180, 180, 180) },
    { Name = "Uncommon", Weight = 500, Coins = 25, Color = Color3.fromRGB(90, 210, 130) },
    { Name = "Epic", Weight = 200, Coins = 50, Color = Color3.fromRGB(80, 150, 255) },
    { Name = "Mythic", Weight = 80, Coins = 100, Color = Color3.fromRGB(180, 90, 255) },
    { Name = "Legendary", Weight = 30, Coins = 250, Color = Color3.fromRGB(255, 190, 60) },
    { Name = "Heavenly", Weight = 10, Coins = 500, Color = Color3.fromRGB(255, 240, 150) },
    { Name = "Celestial", Weight = 2, Coins = 1000, Color = Color3.fromRGB(255, 120, 220) },
}

local Sources = { "Grandma", "God", "Robber", "Mummy", "Cop", "Alien" }

local Pets = {}

local PetCount = 500

for i = 1, PetCount do
    local baseName = BaseNames[((i - 1) % #BaseNames) + 1]
    local buff = Buffs[math.floor((i - 1) / #BaseNames) % #Buffs + 1]
    local rarity = RarityData[((i - 1) % #RarityData) + 1]
    local source = Sources[((i - 1) % #Sources) + 1]
    local cycle = math.floor((i - 1) / (#BaseNames * #Buffs))
    local suffix = cycle > 0 and (" " .. (cycle + 1)) or ""

    table.insert(Pets, {
        Name = baseName .. " " .. buff.Name .. suffix,
        Rarity = rarity.Name,
        Color = buff.Color,
        Size = buff.Size,
        CoinMultiplier = buff.CoinMultiplier,
        Weight = rarity.Weight,
        Source = source,
    })
end

Pets.RarityData = RarityData
Pets.Sources = Sources

return Pets
