local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Models = ReplicatedStorage:WaitForChild("Models")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Player = game:GetService("Players").LocalPlayer

local character = Player.Character or Player.CharacterAdded:Wait()
local camera = workspace.CurrentCamera

local BuildConttrolers = {}
BuildConttrolers.__index = BuildConttrolers

BuildConttrolers.Model = nil :: BasePart
BuildConttrolers.ModelName = nil :: string
BuildConttrolers.NewCFrame = nil :: CFrame
BuildConttrolers.Detector = nil :: BasePart

function BuildConttrolers.SetNewCFrame (modelName, detectorName, height, yOffsetOrientation, excludeRays)
	if not BuildConttrolers.Model then
		BuildConttrolers.Model = Models:WaitForChild(tostring(modelName)).PrimaryPart:Clone()
		BuildConttrolers.Model.CanCollide = false
		BuildConttrolers.Model.Transparency = 0.8
		BuildConttrolers.Model.Parent = workspace
		BuildConttrolers.ModelName = modelName
	end

	local viewportSize = camera.ViewportSize
	local screenCenter = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)

	local ray = camera:ScreenPointToRay(screenCenter.X, screenCenter.Y)
	local RayParams = RaycastParams.new()
	RayParams.FilterType = Enum.RaycastFilterType.Exclude

	RayParams.FilterDescendantsInstances = {
		character,
		camera,
		BuildConttrolers.Model,
	}

	local RayCast = workspace:Raycast(ray.Origin, ray.Direction * 1000, RayParams)

	if not RayCast then return end
	
	local NewPosition = RayCast.Position
	local NewCFrame = CFrame.new(NewPosition) * CFrame.Angles(math.rad(BuildConttrolers.Model.Orientation.X), math.rad(character.PrimaryPart.Orientation.Y + (yOffsetOrientation or 0)), math.rad(BuildConttrolers.Model.Orientation.Z))

	BuildConttrolers.NewCFrame = NewCFrame

	BuildConttrolers.Model.CFrame = BuildConttrolers.NewCFrame - (BuildConttrolers.Model.PivotOffset.Position)
end

function BuildConttrolers.StartPreview(modelName, detectorName, height, yOffsetOrientation, excludeRays)
	RunService:BindToRenderStep("Preview", Enum.RenderPriority.Camera.Value, function()
		BuildConttrolers.SetNewCFrame(modelName, detectorName, height, yOffsetOrientation, excludeRays)
	end)
end

function BuildConttrolers.StopPreview()
	RunService:UnbindFromRenderStep("Preview")

	if BuildConttrolers.Model then
		BuildConttrolers.Model:Destroy()
	end

	BuildConttrolers.Model = nil
	BuildConttrolers.NewCFrame = nil
	BuildConttrolers.Detector = nil
	BuildConttrolers.ModelName = nil
end

function BuildConttrolers.Place()
	Remotes:WaitForChild("Place"):FireServer(BuildConttrolers.NewCFrame, BuildConttrolers.ModelName)
end

character.ChildAdded:Connect(function(child : Tool)
	if not child:IsA("Tool") then return end

	if child:GetAttribute("WallTool") then
		BuildConttrolers.StartPreview("WallModel", "IsWallDetector", nil, nil, "WallRayDetector")
		return
	end

	if child:GetAttribute("FloorTool") then
		BuildConttrolers.StartPreview("FloorModel", "IsFloorDetector", nil, nil, "FloorRayDetector")
		return
	end

	if child:GetAttribute("RampTool") then
		BuildConttrolers.StartPreview("RampModel", "IsRampDetector", 5, 90, "RampRayDetector")
		return
	end
end)

character.ChildRemoved:Connect(function(child : Tool)
	if child:GetAttribute("WallTool") or child:GetAttribute("FloorTool") or child:GetAttribute("RampTool") then
		BuildConttrolers.StopPreview()
	end
end)

UIS.InputBegan:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not BuildConttrolers.Model then return end
		BuildConttrolers.Place()
	end
end)

return BuildConttrolers