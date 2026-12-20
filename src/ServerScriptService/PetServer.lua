local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local Pets = require(ReplicatedStorage:WaitForChild("Pets"))
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

local currentPets = {}
local petCollection = {}
local locationParts = {}

local houseColors = {
    Grandma = Color3.fromRGB(180, 120, 180),
    God = Color3.fromRGB(240, 220, 120),
    Robber = Color3.fromRGB(120, 120, 120),
    Mummy = Color3.fromRGB(200, 190, 150),
    Cop = Color3.fromRGB(60, 90, 180),
    Alien = Color3.fromRGB(90, 220, 140),
}

local function createRemote(name, className)
    local existing = ReplicatedStorage:FindFirstChild(name)
    if existing then
        return existing
    end

    local remote = Instance.new(className)
    remote.Name = name
    remote.Parent = ReplicatedStorage
    return remote
end

local UIAction = createRemote("UIAction", "RemoteEvent")
local UIOpen = createRemote("UIOpen", "RemoteEvent")
local UIUpdate = createRemote("UIUpdate", "RemoteEvent")
local UINotify = createRemote("UINotify", "RemoteEvent")

local function notify(player, text)
    UINotify:FireClient(player, text)
end

local function ensurePlayerData(player)
    if player:GetAttribute("Coins") == nil then
        player:SetAttribute("Coins", GameConfig.StartingCoins)
    end
    if player:GetAttribute("Souls") == nil then
        player:SetAttribute("Souls", 0)
    end
    if player:GetAttribute("Rebirths") == nil then
        player:SetAttribute("Rebirths", 0)
    end
    if player:GetAttribute("PetCoinMultiplier") == nil then
        player:SetAttribute("PetCoinMultiplier", 1)
    end
    if player:GetAttribute("PetCollection") == nil then
        player:SetAttribute("PetCollection", "")
    end
    if player:GetAttribute("PetsCollected") == nil then
        player:SetAttribute("PetsCollected", 0)
    end
end

local function getCoinMultiplier(player)
    local petMultiplier = player:GetAttribute("PetCoinMultiplier") or 1
    local rebirths = player:GetAttribute("Rebirths") or 0
    return petMultiplier * (1 + rebirths * 0.1)
end

local function sendUpdate(player)
    UIUpdate:FireClient(player, {
        Coins = player:GetAttribute("Coins") or GameConfig.StartingCoins,
        Souls = player:GetAttribute("Souls") or 0,
        CurrentPet = player:GetAttribute("CurrentPet") or "None",
        Rebirths = player:GetAttribute("Rebirths") or 0,
        Multiplier = getCoinMultiplier(player),
        CollectionCount = #(petCollection[player] or {}),
    })
end

local function findRarity(name)
    for _, rarity in ipairs(Pets.RarityData) do
        if rarity.Name == name then
            return rarity
        end
    end
    return nil
end

local function pickPet(source, rarity)
    local totalWeight = 0

    for _, pet in ipairs(Pets) do
        if (not source or pet.Source == source) and (not rarity or pet.Rarity == rarity) then
            totalWeight += pet.Weight
        end
    end

    if totalWeight == 0 then
        return nil
    end

    local roll = math.random(totalWeight)

    for _, pet in ipairs(Pets) do
        if (not source or pet.Source == source) and (not rarity or pet.Rarity == rarity) then
            roll -= pet.Weight
            if roll <= 0 then
                return pet
            end
        end
    end

    return nil
end

local function createBillboardLabel(parent, text)
    local label = Instance.new("BillboardGui")
    label.Name = "Label"
    label.Size = UDim2.fromOffset(180, 50)
    label.StudsOffset = Vector3.new(0, 2, 0)
    label.Parent = parent

    local textLabel = Instance.new("TextLabel")
    textLabel.BackgroundTransparency = 1
    textLabel.Size = UDim2.fromScale(1, 1)
    textLabel.Font = Enum.Font.GothamBold
    textLabel.TextScaled = true
    textLabel.Text = text
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.Parent = label
end

local function createPetModel(pet, player)
    local model = Instance.new("Model")
    model.Name = pet.Name

    local scale = pet.Size or 1
    local material = (pet.Rarity == "Celestial" or pet.Rarity == "Heavenly") and Enum.Material.Neon or Enum.Material.SmoothPlastic

    local function addPart(name, size, position, color)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Position = position
        part.Color = color
        part.Material = material
        part.CanCollide = false
        part.Anchored = true
        part.Parent = model
        return part
    end

    local body = addPart("Body", Vector3.new(2, 2, 1.5) * scale, Vector3.new(0, 0, 0), pet.Color)
    addPart("Head", Vector3.new(1.2, 1.2, 1.2) * scale, Vector3.new(0, 1.6 * scale, 0), pet.Color)
    addPart("EyeLeft", Vector3.new(0.2, 0.2, 0.2) * scale, Vector3.new(-0.3 * scale, 1.8 * scale, -0.65 * scale), Color3.fromRGB(20, 20, 20))
    addPart("EyeRight", Vector3.new(0.2, 0.2, 0.2) * scale, Vector3.new(0.3 * scale, 1.8 * scale, -0.65 * scale), Color3.fromRGB(20, 20, 20))

    model.PrimaryPart = body
    model.Parent = workspace

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local target = root and root.Position + Vector3.new(3, 1, 0) or Vector3.new(0, 5, 0)
    model:PivotTo(CFrame.new(target))

    createBillboardLabel(body, pet.Name .. "\n" .. pet.Rarity)
    return model
end

local function grantPet(player, pet, awardCoins)
    local previous = currentPets[player]

    if previous and previous.Model then
        previous.Model:Destroy()
    end

    local model = createPetModel(pet, player)
    currentPets[player] = {
        Model = model,
        Name = pet.Name,
    }

    local collection = petCollection[player] or {}
    table.insert(collection, pet.Name)
    petCollection[player] = collection

    player:SetAttribute("CurrentPet", pet.Name)
    player:SetAttribute("PetCollection", table.concat(collection, ", "))
    player:SetAttribute("PetsCollected", (player:GetAttribute("PetsCollected") or 0) + 1)
    player:SetAttribute("PetCoinMultiplier", pet.CoinMultiplier or 1)

    if awardCoins then
        local rarity = findRarity(pet.Rarity)
        local reward = math.floor((rarity and rarity.Coins or 10) * getCoinMultiplier(player))
        player:SetAttribute("Coins", (player:GetAttribute("Coins") or 0) + reward)
    end

    sendUpdate(player)
    notify(player, "You got " .. pet.Name .. " (" .. pet.Rarity .. ")")
end

local function giveRandomPet(player, source)
    local pet = pickPet(source)
    if pet then
        grantPet(player, pet, true)
    end
end

local function openUI(player, screen)
    UIOpen:FireClient(player, screen)
end

local function createLocation(location)
    local baseColor = houseColors[location.PartName] or Color3.fromRGB(70, 70, 70)

    if location.PartName == "PetStation" then
        baseColor = Color3.fromRGB(180, 120, 50)
    elseif location.PartName == "Shop" then
        baseColor = Color3.fromRGB(50, 100, 180)
    elseif location.PartName == "Donate" then
        baseColor = Color3.fromRGB(50, 150, 90)
    end

    if location.PartName == "Spawn" then
        local part = Instance.new("Part")
        part.Name = "Spawn"
        part.Size = Vector3.new(4, 1, 4)
        part.Position = location.Position
        part.Color = baseColor
        part.Anchored = true
        part.Parent = workspace
        createBillboardLabel(part, location.Name)
        locationParts["Spawn"] = part
        return
    end

    local model = Instance.new("Model")
    model.Name = location.PartName
    model.Parent = workspace

    local function addPart(name, size, offset, color)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Position = location.Position + offset
        part.Color = color
        part.Anchored = true
        part.Parent = model
        return part
    end

    local base = addPart("Base", Vector3.new(8, 1, 8), Vector3.new(0, 0, 0), baseColor)
    addPart("WallLeft", Vector3.new(0.5, 4, 8), Vector3.new(-3.75, 2.5, 0), baseColor)
    addPart("WallRight", Vector3.new(0.5, 4, 8), Vector3.new(3.75, 2.5, 0), baseColor)
    addPart("WallBack", Vector3.new(8, 4, 0.5), Vector3.new(0, 2.5, 3.75), baseColor)
    addPart("Door", Vector3.new(2, 3, 0.5), Vector3.new(0, 2, -3.75), Color3.fromRGB(60, 40, 30))
    local roof = addPart("Roof", Vector3.new(9, 1, 9), Vector3.new(0, 5, 0), Color3.fromRGB(50, 50, 60))

    if houseColors[location.PartName] then
        addPart("NpcBody", Vector3.new(2, 2, 1), Vector3.new(5, 1.75, 0), baseColor)
        addPart("NpcHead", Vector3.new(1.5, 1.5, 1.5), Vector3.new(5, 3.25, 0), Color3.fromRGB(240, 200, 160))
        addPart("NpcLegLeft", Vector3.new(0.7, 1.5, 0.7), Vector3.new(4.5, 0.25, 0), baseColor)
        addPart("NpcLegRight", Vector3.new(0.7, 1.5, 0.7), Vector3.new(5.5, 0.25, 0), baseColor)
        addPart("NpcArmLeft", Vector3.new(0.5, 1.5, 0.5), Vector3.new(3.75, 1.75, 0), baseColor)
        addPart("NpcArmRight", Vector3.new(0.5, 1.5, 0.5), Vector3.new(6.25, 1.75, 0), baseColor)
    end

    createBillboardLabel(roof, location.Name)
    locationParts[location.PartName] = base

    local actionText = "Steal pet"
    if location.PartName == "PetStation" then
        actionText = "Get pet"
    elseif location.PartName == "Shop" then
        actionText = "Open shop"
    elseif location.PartName == "Donate" then
        actionText = "Open donation shop"
    end

    local prompt = Instance.new("ProximityPrompt")
    prompt.ObjectText = location.Name
    prompt.ActionText = actionText
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = base

    if location.PartName == "PetStation" then
        prompt.Triggered:Connect(function(player)
            giveRandomPet(player)
        end)
    elseif location.PartName == "Shop" then
        prompt.Triggered:Connect(function(player)
            openUI(player, "Shop")
        end)
    elseif location.PartName == "Donate" then
        prompt.Triggered:Connect(function(player)
            openUI(player, "Donate")
        end)
    else
        prompt.Triggered:Connect(function(player)
            giveRandomPet(player, location.PartName)
        end)
    end
end

local function createLocations()
    for _, location in ipairs(GameConfig.Locations) do
        createLocation(location)
    end
end

local function teleport(player, partName)
    local part = locationParts[partName]
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not part or not root then
        return
    end

    root.CFrame = part.CFrame * CFrame.new(0, 3, 0)
    notify(player, "Teleported to " .. partName)
end

local function buyPet(player, rarity)
    local shopItem
    for _, item in ipairs(GameConfig.Shop) do
        if item.Rarity == rarity then
            shopItem = item
            break
        end
    end

    local pet = pickPet(nil, rarity)
    if not shopItem or not pet then
        return
    end

    local coins = player:GetAttribute("Coins") or 0
    if coins < shopItem.Price then
        notify(player, "Not enough coins")
        return
    end

    player:SetAttribute("Coins", coins - shopItem.Price)
    grantPet(player, pet, false)
end

local function buyDonation(player, key)
    for _, product in ipairs(GameConfig.DonationProducts) do
        if product.Key == key then
            if product.ProductId == 0 then
                notify(player, "Product ID is not configured")
                return
            end

            MarketplaceService:PromptProductPurchase(player, product.ProductId)
            return
        end
    end
end

local function rebirth(player)
    local collection = petCollection[player] or {}

    if #collection < GameConfig.RebirthRequirement then
        notify(player, "Need at least " .. GameConfig.RebirthRequirement .. " pets")
        return
    end

    local soulsGain = math.max(1, math.floor(#collection / GameConfig.RebirthRequirement))
    local previous = currentPets[player]

    if previous and previous.Model then
        previous.Model:Destroy()
    end

    currentPets[player] = nil
    petCollection[player] = {}

    player:SetAttribute("CurrentPet", "None")
    player:SetAttribute("PetCollection", "")
    player:SetAttribute("PetsCollected", 0)
    player:SetAttribute("PetCoinMultiplier", 1)
    player:SetAttribute("Coins", GameConfig.StartingCoins)
    player:SetAttribute("Souls", (player:GetAttribute("Souls") or 0) + soulsGain)
    player:SetAttribute("Rebirths", (player:GetAttribute("Rebirths") or 0) + 1)

    sendUpdate(player)
    notify(player, "Rebirth! +" .. soulsGain .. " souls")
end

local function handleAction(player, action, data)
    ensurePlayerData(player)

    if action == "Ready" then
        sendUpdate(player)
    elseif action == "BuyPet" then
        buyPet(player, data)
    elseif action == "Teleport" then
        teleport(player, data)
    elseif action == "BuyDonation" then
        buyDonation(player, data)
    elseif action == "Rebirth" then
        rebirth(player)
    end
end

UIAction.OnServerEvent:Connect(handleAction)

MarketplaceService.ProcessReceipt = function(receiptInfo)
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId or 0)
    if not player then
        return Enum.ProductReceiptDecision.NotProcessedYet
    end

    ensurePlayerData(player)

    for _, product in ipairs(GameConfig.DonationProducts) do
        if product.ProductId == receiptInfo.ProductId then
            if product.Coins then
                local coins = (player:GetAttribute("Coins") or 0) + product.Coins
                player:SetAttribute("Coins", coins)
                sendUpdate(player)
                notify(player, "Donation received: +" .. product.Coins .. " coins")
            elseif product.Rarity then
                local pet = pickPet(nil, product.Rarity)
                if pet then
                    grantPet(player, pet, false)
                end
            end

            return Enum.ProductReceiptDecision.PurchaseGranted
        end
    end

    return Enum.ProductReceiptDecision.NotProcessedYet
end

Players.PlayerAdded:Connect(function(player)
    ensurePlayerData(player)
end)

Players.PlayerRemoving:Connect(function(player)
    local data = currentPets[player]

    if data and data.Model then
        data.Model:Destroy()
    end

    currentPets[player] = nil
    petCollection[player] = nil
end)

RunService.Heartbeat:Connect(function()
    for player, data in pairs(currentPets) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root and data.Model then
            data.Model:PivotTo(CFrame.new(root.Position + Vector3.new(3, 1, 0)))
        end
    end
end)

print("Pet Heist server started")
createLocations()
