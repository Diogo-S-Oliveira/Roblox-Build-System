local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local BuildControllers = Shared:WaitForChild("BuildConttrolers")
require(BuildControllers)

local EditControllers = Shared:WaitForChild("EditConttrolers")
require(EditControllers)
