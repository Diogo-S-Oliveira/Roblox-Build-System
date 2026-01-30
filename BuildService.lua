local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Models = ReplicatedStorage:WaitForChild("Models")

local BuildService = {}
local Builds = {}

function BuildService:Create(player : Player, model : Model)
	if not model or not player then return end
	if Builds[player.UserId] then
		table.insert(Builds[player.UserId], model)
	else
		Builds[player.UserId] = {model}
	end
end

function BuildService:Get(player : Player, model : Model)
	if not model or not player then return end
	if not Builds[player.UserId] then return end
	if table.find(Builds[player.UserId], model) then
		return true
	end
end

function BuildService.Place(player : Player, model : Model, cframe : CFrame)
	model:PivotTo(cframe)
	model:WaitForChild("OriginalCFrame").Value = cframe
	model.Parent = workspace
end

Remotes:WaitForChild("Place").OnServerEvent:Connect(function(player, cframe, modelName)
	local model = Models:FindFirstChild(modelName):Clone()
	
	if not model then return end
	if not cframe then return end
	
	BuildService.Place(player, model, cframe)
	BuildService:Create(player, model)
end)

return BuildService