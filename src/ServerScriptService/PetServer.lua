local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Pets = require(ReplicatedStorage:WaitForChild("Pets"))

local currentPets = {}
local petCollection = {}

local function pickPet()
    local totalWeight = 0

    for _, pet in Pets do
        totalWeight += pet.Weight
    end

    local roll = math.random(totalWeight)

    for _, pet in Pets do
        roll -= pet.Weight
        if roll <= 0 then
            return pet
        end
    end

    return Pets[#Pets]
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

    local label = Instance.new("BillboardGui")
    label.Name = "PetLabel"
    label.Size = UDim2.fromOffset(180, 50)
    label.StudsOffset = Vector3.new(0, 2, 0)
    label.Parent = body

    local text = Instance.new("TextLabel")
    text.BackgroundTransparency = 1
    text.Size = UDim2.fromScale(1, 1)
    text.Font = Enum.Font.GothamBold
    text.TextScaled = true
    text.Text = pet.Name .. "\n" .. pet.Rarity
    text.TextColor3 = Color3.fromRGB(255, 255, 255)
    text.Parent = label

    model.PrimaryPart = body
    model.Parent = workspace
    return model
end

local function givePet(player)
    local pet = pickPet()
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

    print(string.format("%s got %s (%s)", player.Name, pet.Name, pet.Rarity))
end

local function createStation()
    local station = Instance.new("Part")
    station.Name = "PetStation"
    station.Size = Vector3.new(4, 1, 4)
    station.Position = Vector3.new(0, 3, 0)
    station.Color = Color3.fromRGB(70, 70, 70)
    station.Anchored = true
    station.Parent = workspace

    local prompt = Instance.new("ProximityPrompt")
    prompt.ObjectText = "Pet Station"
    prompt.ActionText = "Получить питомца"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 12
    prompt.Parent = station
    prompt.Triggered:Connect(givePet)
end

createStation()

RunService.Heartbeat:Connect(function()
    for player, data in pairs(currentPets) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root and data.Model and data.Model.PrimaryPart then
            data.Model.PrimaryPart.Position = root.Position + Vector3.new(3, 1, 0)
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    local data = currentPets[player]

    if data and data.Model then
        data.Model:Destroy()
    end

    currentPets[player] = nil
    petCollection[player] = nil
end)
