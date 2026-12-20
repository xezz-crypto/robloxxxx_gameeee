local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local Pets = require(ReplicatedStorage:WaitForChild("Pets"))
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

local currentPets = {}
local petCollection = {}
local locationParts = {}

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
    if player:GetAttribute("PetCollection") == nil then
        player:SetAttribute("PetCollection", "")
    end
    if player:GetAttribute("PetsCollected") == nil then
        player:SetAttribute("PetsCollected", 0)
    end
end

local function sendUpdate(player)
    UIUpdate:FireClient(
        player,
        player:GetAttribute("Coins") or GameConfig.StartingCoins,
        player:GetAttribute("CurrentPet") or "None"
    )
end

local function findPet(name)
    for _, pet in ipairs(Pets) do
        if pet.Name == name then
            return pet
        end
    end
    return nil
end

local function pickPet()
    local totalWeight = 0

    for _, pet in ipairs(Pets) do
        totalWeight += pet.Weight
    end

    local roll = math.random(totalWeight)

    for _, pet in ipairs(Pets) do
        roll -= pet.Weight
        if roll <= 0 then
            return pet
        end
    end

    return Pets[#Pets]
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

    local body = Instance.new("Part")
    body.Name = "Body"
    body.Size = Vector3.new(2, 2, 2)
    body.Color = pet.Color
    body.CanCollide = false
    body.Anchored = true
    body.Parent = model

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    body.Position = root and root.Position + Vector3.new(3, 1, 0) or Vector3.new(0, 5, 0)

    createBillboardLabel(body, pet.Name .. "\n" .. pet.Rarity)

    model.PrimaryPart = body
    model.Parent = workspace
    return model
end

local function grantPet(player, pet)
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

    sendUpdate(player)
    notify(player, "You got " .. pet.Name .. " (" .. pet.Rarity .. ")")
end

local function giveRandomPet(player)
    grantPet(player, pickPet())
end

local function openUI(player, screen)
    UIOpen:FireClient(player, screen)
end

local function createLocation(location)
    local part = Instance.new("Part")
    part.Name = location.PartName
    part.Size = Vector3.new(4, 1, 4)
    part.Position = location.Position
    part.Color = Color3.fromRGB(70, 70, 70)
    part.Anchored = true
    part.Parent = workspace

    if location.PartName == "PetStation" then
        part.Color = Color3.fromRGB(180, 120, 50)
    elseif location.PartName == "Shop" then
        part.Color = Color3.fromRGB(50, 100, 180)
    elseif location.PartName == "Donate" then
        part.Color = Color3.fromRGB(50, 150, 90)
    end

    createBillboardLabel(part, location.Name)
    locationParts[location.PartName] = part

    if location.PartName == "PetStation" then
        local prompt = Instance.new("ProximityPrompt")
        prompt.ObjectText = location.Name
        prompt.ActionText = "Получить питомца"
        prompt.KeyboardKeyCode = Enum.KeyCode.E
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 12
        prompt.Parent = part
        prompt.Triggered:Connect(giveRandomPet)
    elseif location.PartName == "Shop" then
        local prompt = Instance.new("ProximityPrompt")
        prompt.ObjectText = location.Name
        prompt.ActionText = "Открыть магазин"
        prompt.KeyboardKeyCode = Enum.KeyCode.E
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 12
        prompt.Parent = part
        prompt.Triggered:Connect(function(player)
            openUI(player, "Shop")
        end)
    elseif location.PartName == "Donate" then
        local prompt = Instance.new("ProximityPrompt")
        prompt.ObjectText = location.Name
        prompt.ActionText = "Открыть донат-шоп"
        prompt.KeyboardKeyCode = Enum.KeyCode.E
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 12
        prompt.Parent = part
        prompt.Triggered:Connect(function(player)
            openUI(player, "Donate")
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

local function buyPet(player, petName)
    local shopItem
    for _, item in ipairs(GameConfig.Shop) do
        if item.Pet == petName then
            shopItem = item
            break
        end
    end

    local pet = findPet(petName)
    if not shopItem or not pet then
        return
    end

    local coins = player:GetAttribute("Coins") or 0
    if coins < shopItem.Price then
        notify(player, "Not enough coins")
        return
    end

    player:SetAttribute("Coins", coins - shopItem.Price)
    grantPet(player, pet)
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
            elseif product.Pet then
                local pet = findPet(product.Pet)
                if pet then
                    grantPet(player, pet)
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

        if root and data.Model and data.Model.PrimaryPart then
            data.Model.PrimaryPart.Position = root.Position + Vector3.new(3, 1, 0)
        end
    end
end)

createLocations()
