local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Models = ReplicatedStorage:WaitForChild("Models")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Player = game:GetService("Players").LocalPlayer
local UIS = game:GetService("UserInputService")
local character = Player.Character or Player.CharacterAdded:Wait()
local camera = workspace.CurrentCamera

local EditConttrolers = {}
EditConttrolers.Selecteds = {}
EditConttrolers.Selections = {}
EditConttrolers.Build = nil

function EditConttrolers.Init(model : Model, selections : Model)
	model.PrimaryPart.Transparency = 1
	model.PrimaryPart.CanQuery = false
	
	model:FindFirstChildOfClass("ProximityPrompt").Enabled = false
	EditConttrolers.Build = model
	
	for _, selection in pairs(selections:GetChildren()) do
		selection.Transparency = 0.5
		table.insert(EditConttrolers.Selections, selection)
	end
end

Remotes:WaitForChild("SelectionBox").OnClientInvoke = function(build : Model)
	if EditConttrolers.Build then return end
	EditConttrolers.Init(build, build:FindFirstChild("Selections"))
end

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	
	if input and input.UserInputType == Enum.UserInputType.MouseButton1 then
		
		local viewportSize = camera.ViewportSize
		local screenCenter = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)

		local ray = camera:ScreenPointToRay(screenCenter.X, screenCenter.Y)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterDescendantsInstances = {character}

		local rayCast = workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
		
		if not rayCast then return end
		if not rayCast.Instance then return end
		if not EditConttrolers.Build then return end
		if not rayCast.Instance:IsDescendantOf(EditConttrolers.Build) then return end
		
		if rayCast.Instance:GetAttribute("SelectionPart") then
			if rayCast.Instance:GetAttribute("IsSelected") then
				rayCast.Instance:SetAttribute("IsSelected", false)
				rayCast.Instance.Color = Color3.fromRGB(255, 0, 0)
			else
				rayCast.Instance:SetAttribute("IsSelected", true)
				rayCast.Instance.Color = Color3.fromRGB(0, 0, 250)
			end
		end
	end
	
	if input and input.UserInputType == Enum.UserInputType.MouseButton2 then
		if not EditConttrolers.Build then return end
		
		EditConttrolers.Selecteds = {}
		
		EditConttrolers.Build:FindFirstChildOfClass("ProximityPrompt").Enabled = true
		EditConttrolers.Build.PrimaryPart.Transparency = 0
		
		for _, obj in pairs(EditConttrolers.Selections) do
			
			obj.Transparency = 1
			
			if obj:GetAttribute("IsSelected") then
				if table.find(EditConttrolers.Selecteds, obj:GetAttribute("SelectionPart")) then continue end
				table.insert(EditConttrolers.Selecteds, obj:GetAttribute("SelectionPart"))
			end
		end
		
		Remotes:WaitForChild("SelectionBox"):InvokeServer(EditConttrolers.Build, EditConttrolers.Selecteds)
		EditConttrolers.Build = nil
		EditConttrolers.Selecteds = {}
		EditConttrolers.Selections = {}
	end
end)

return EditConttrolers