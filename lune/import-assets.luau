local downloadPlaceAsset = require("./lib/downloadPlaceAsset")
local roblox = require("@lune/roblox")
local Instance = roblox.Instance
local fs = require("@lune/fs")

local content = downloadPlaceAsset(96167209335520) -- your place id
local game = roblox.deserializePlace(content)

-- Ensure output dirs exist
if not fs.isDir("./map") then fs.writeDir("./map") end
if not fs.isDir("./assets") then fs.writeDir("./assets") end

-- Always wrap instances in an array for serializeModel
local Workspace = game:GetService("Workspace")
local Lighting  = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Assets = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Assets")

-- Map
local mapPack = Instance.new("Folder")
mapPack.Name = "MapPack"

for _, child in ipairs(Workspace:GetChildren()) do
  if child:IsA("Terrain") then
    -- skip terrain
  elseif child:IsA("BasePart") or child:IsA("Model") or child:IsA("Folder") then
    child:Clone().Parent = mapPack
  end
end

fs.writeFile("./map/Workspace.rbxm", roblox.serializeModel({ mapPack }))

-- Lighting
-- Build a single container
local lightingPack = Instance.new("Folder")
lightingPack.Name = "ImportedLighting"

for _, child in ipairs(Lighting:GetChildren()) do
    local copy = child:Clone()
    copy.Parent = lightingPack
end

fs.writeFile("./map/Lighting.rbxm", roblox.serializeModel({ lightingPack }))

if Assets then
    local assetsPack = Instance.new("Folder")
    assetsPack.Name = "Imported" -- must match the node name or the node will rename it anyway
    for _, child in ipairs(Assets:GetChildren()) do
        child:Clone().Parent = assetsPack
    end
    fs.writeFile("./assets/Models.rbxm", roblox.serializeModel({ assetsPack }))
end