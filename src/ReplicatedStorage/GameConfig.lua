return {
    StartingCoins = 1000,
    Locations = {
        {
            Name = "Spawn",
            PartName = "Spawn",
            Position = Vector3.new(0, 3, 0),
        },
        {
            Name = "Pet Station",
            PartName = "PetStation",
            Position = Vector3.new(12, 3, 0),
        },
        {
            Name = "Shop",
            PartName = "Shop",
            Position = Vector3.new(30, 3, 0),
        },
        {
            Name = "Donate",
            PartName = "Donate",
            Position = Vector3.new(-30, 3, 0),
        },
    },
    Shop = {
        { Pet = "Mango", Price = 100 },
        { Pet = "Bonk", Price = 250 },
        { Pet = "Zibby", Price = 500 },
        { Pet = "Galaxy", Price = 1000 },
    },
    DonationProducts = {
        {
            Key = "coins500",
            Name = "500 coins",
            ProductId = 0,
            Coins = 500,
        },
        {
            Key = "galaxy",
            Name = "Galaxy pet",
            ProductId = 0,
            Pet = "Galaxy",
        },
    },
}
