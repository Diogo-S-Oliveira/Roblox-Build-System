local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Models = ReplicatedStorage:WaitForChild("Models")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Divisions = ReplicatedStorage:WaitForChild("Divisions")
local CollectionService = game:GetService("CollectionService")

local BuildService = require(Shared:WaitForChild("BuildService"))

local EditService = {}
local Prompts = {}

local function Find(tb, obj)
	if tb and obj then
		return table.find(tb, obj)
	end
end

local function Algoritim(selections, divisionsFolder)
	local numberOfSelections = #selections
	
	if Find(selections, 1) and Find(selections, 2) and Find(selections, 3) and numberOfSelections == 3 then
		return divisionsFolder:WaitForChild("HalfDown")
	end
	
	if Find(selections, 7) and Find(selections, 8) and Find(selections, 9) and numberOfSelections == 3 then
		return divisionsFolder:WaitForChild("HalfUpper")
	end
	
	if Find(selections, 1) and Find(selections, 4) and Find(selections, 7) and numberOfSelections == 3 then
		return divisionsFolder:WaitForChild("HalfLeft")
	end
	
	if Find(selections, 3) and Find(selections, 6) and Find(selections, 9) and numberOfSelections == 3 then
		return divisionsFolder:WaitForChild("HalfRight")
	end
	
	if Find(selections, 5) and Find(selections, 8) and numberOfSelections == 2 then
		return divisionsFolder:WaitForChild("WallDoor")
	end
	
	return divisionsFolder:WaitForChild("Default")
	
end

local function Change(model : Model, newPart : BasePart)
	if not model or not newPart then return end
	
	local position = model:WaitForChild("OriginalCFrame").Value.Position
	local rotation = model:WaitForChild("OriginalCFrame").Value.Rotation
	local newCFrame = CFrame.new(position) * rotation
	
	newPart:PivotTo(newCFrame)
	model.PrimaryPart:Destroy()
	newPart.Parent = model
	model.PrimaryPart = newPart
end

local function CheckIfIsOfPlayer(player : Player, model : Model)
	local isOfPlayer = BuildService:Get(player, model)
	return isOfPlayer
end

local function SelectionBox(player : Player, model : Model)
	Remotes:WaitForChild("SelectionBox"):InvokeClient(player, model)
end

Remotes:WaitForChild("SelectionBox").OnServerInvoke = function(player : Player, model : Model, selections)
	if not player or not model or not selections then return end
	
	local divisionsFolder = model:FindFirstChild("DivisionsFolder")
	
	if divisionsFolder then
		local newPart = Algoritim(selections, divisionsFolder.Value)
		
		if newPart then
			Change(model, newPart:Clone())
		end
	end
	
end

local function PromptTrigger(prompt : ProximityPrompt)
	if Prompts[prompt] == true then return end
	Prompts[prompt] = true
	
	local model = prompt:FindFirstAncestorOfClass("Model")
	
	prompt.Triggered:Connect(function(player)
		if not CheckIfIsOfPlayer(player, model) then return end
		SelectionBox(player, model)
	end)
end

CollectionService:GetInstanceAddedSignal("EditPrompt"):Connect(function()
	for _, prompt in pairs(CollectionService:GetTagged("EditPrompt")) do
		PromptTrigger(prompt)
	end
end)
for _, prompt in pairs(CollectionService:GetTagged("EditPrompt")) do
	PromptTrigger(prompt)
end

return EditService