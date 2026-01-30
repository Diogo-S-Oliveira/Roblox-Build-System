local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local BuildService = Shared:WaitForChild("BuildService")
require(BuildService)

local EditService = Shared:WaitForChild("EditService")
require(EditService)