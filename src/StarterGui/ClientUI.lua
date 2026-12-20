local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local UIAction = ReplicatedStorage:WaitForChild("UIAction")
local UIOpen = ReplicatedStorage:WaitForChild("UIOpen")
local UIUpdate = ReplicatedStorage:WaitForChild("UIUpdate")
local UINotify = ReplicatedStorage:WaitForChild("UINotify")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PetGameUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local panels = {}

local function openPanel(name)
    for _, panel in pairs(panels) do
        panel.Visible = false
    end

    if panels[name] then
        panels[name].Visible = true
    end
end

local function newFrame(name, parent)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    return frame
end

local function newText(parent, text, size, position)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = size
    label.Position = position
    label.Font = Enum.Font.Gotham
    label.TextScaled = true
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Parent = parent
    return label
end

local function newButton(parent, text, size, position, callback)
    local button = Instance.new("TextButton")
    button.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    button.BorderSizePixel = 0
    button.Size = size
    button.Position = position
    button.Font = Enum.Font.GothamBold
    button.TextScaled = true
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Parent = parent
    button.MouseButton1Click:Connect(callback)
    return button
end

local hud = newFrame("HUD", screenGui)
hud.Position = UDim2.fromOffset(10, 10)
hud.Size = UDim2.fromOffset(250, 250)

local hudText = newText(hud, "Coins: 0\nPet: None", UDim2.new(1, -20, 0.28, 0), UDim2.new(0, 10, 0, 5))
newButton(hud, "Shop", UDim2.new(0.8, 0, 0.13, 0), UDim2.new(0.1, 0, 0.32, 0), function()
    openPanel("Shop")
end)
newButton(hud, "Locations", UDim2.new(0.8, 0, 0.13, 0), UDim2.new(0.1, 0, 0.48, 0), function()
    openPanel("Locations")
end)
newButton(hud, "Rebirth", UDim2.new(0.8, 0, 0.13, 0), UDim2.new(0.1, 0, 0.64, 0), function()
    UIAction:FireServer("Rebirth")
end)
newButton(hud, "Donate", UDim2.new(0.8, 0, 0.13, 0), UDim2.new(0.1, 0, 0.8, 0), function()
    openPanel("Donate")
end)

local function createPanel(name, title)
    local frame = newFrame(name, screenGui)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.Size = UDim2.fromOffset(420, 480)
    frame.Visible = false

    newText(frame, title, UDim2.new(1, -80, 0.1, 0), UDim2.new(0, 10, 0, 5))
    newButton(frame, "X", UDim2.fromOffset(40, 30), UDim2.new(1, -50, 0, 5), function()
        frame.Visible = false
    end)

    panels[name] = frame
    return frame
end

local function addPanelButton(panel, text, index, callback)
    newButton(
        panel,
        text,
        UDim2.new(0.8, 0, 0.06, 0),
        UDim2.new(0.1, 0, 0.18 + (index - 1) * 0.075, 0),
        callback
    )
end

local shopPanel = createPanel("Shop", "Pet Shop")
for index, item in ipairs(GameConfig.Shop) do
    local rarity = item.Rarity
    local price = item.Price
    addPanelButton(shopPanel, string.format("%s — %d coins", rarity, price), index, function()
        UIAction:FireServer("BuyPet", rarity)
    end)
end

local locationsPanel = createPanel("Locations", "Locations")
for index, location in ipairs(GameConfig.Locations) do
    local partName = location.PartName
    local locationName = location.Name
    addPanelButton(locationsPanel, "Teleport to " .. locationName, index, function()
        UIAction:FireServer("Teleport", partName)
    end)
end

local donatePanel = createPanel("Donate", "Donation Shop")
for index, product in ipairs(GameConfig.DonationProducts) do
    local key = product.Key
    local productName = product.Name
    addPanelButton(donatePanel, productName, index, function()
        UIAction:FireServer("BuyDonation", key)
    end)
end

local notification = Instance.new("TextLabel")
notification.Name = "Notification"
notification.AnchorPoint = Vector2.new(0.5, 0)
notification.Position = UDim2.fromScale(0.5, 0.05)
notification.Size = UDim2.fromOffset(400, 50)
notification.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
notification.BorderSizePixel = 0
notification.Font = Enum.Font.GothamBold
notification.TextScaled = true
notification.TextColor3 = Color3.fromRGB(255, 255, 255)
notification.Visible = false
notification.Parent = screenGui

UIOpen.OnClientEvent:Connect(function(screen)
    openPanel(screen)
end)

UIUpdate.OnClientEvent:Connect(function(data)
    hudText.Text = string.format(
        "Coins: %d (x%.1f)\nPet: %s\nSouls: %d | Rebirths: %d\nPets: %d",
        data.Coins or 0,
        data.Multiplier or 1,
        data.CurrentPet or "None",
        data.Souls or 0,
        data.Rebirths or 0,
        data.CollectionCount or 0
    )
end)

UINotify.OnClientEvent:Connect(function(text)
    notification.Text = text
    notification.Visible = true
    task.delay(3, function()
        if notification.Text == text then
            notification.Visible = false
        end
    end)
end)

UIAction:FireServer("Ready")
