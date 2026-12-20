return {
    StartingCoins = 1000,
    RebirthRequirement = 10,
    Locations = {
        {
            Name = "Spawn",
            PartName = "Spawn",
            Position = Vector3.new(0, 0.5, 0),
        },
        {
            Name = "Pet Station",
            PartName = "PetStation",
            Position = Vector3.new(12, 0.5, 0),
        },
        {
            Name = "Shop",
            PartName = "Shop",
            Position = Vector3.new(30, 0.5, 0),
        },
        {
            Name = "Donate",
            PartName = "Donate",
            Position = Vector3.new(-30, 0.5, 0),
        },
        {
            Name = "Grandma House",
            PartName = "Grandma",
            Position = Vector3.new(0, 0.5, 30),
        },
        {
            Name = "God House",
            PartName = "God",
            Position = Vector3.new(30, 0.5, 30),
        },
        {
            Name = "Robber House",
            PartName = "Robber",
            Position = Vector3.new(-30, 0.5, 30),
        },
        {
            Name = "Mummy House",
            PartName = "Mummy",
            Position = Vector3.new(0, 0.5, -30),
        },
        {
            Name = "Cop House",
            PartName = "Cop",
            Position = Vector3.new(30, 0.5, -30),
        },
        {
            Name = "Alien House",
            PartName = "Alien",
            Position = Vector3.new(-30, 0.5, -30),
        },
    },
    Shop = {
        { Rarity = "Common", Price = 100 },
        { Rarity = "Uncommon", Price = 250 },
        { Rarity = "Epic", Price = 500 },
        { Rarity = "Mythic", Price = 1000 },
        { Rarity = "Legendary", Price = 2500 },
        { Rarity = "Heavenly", Price = 5000 },
        { Rarity = "Celestial", Price = 10000 },
    },
    DonationProducts = {
        {
            Key = "coins500",
            Name = "500 coins",
            ProductId = 0,
            Coins = 500,
        },
        {
            Key = "celestial",
            Name = "Celestial pet",
            ProductId = 0,
            Rarity = "Celestial",
        },
    },
}
