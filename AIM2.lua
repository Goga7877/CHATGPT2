--[[
    Mobile Training System
    LocalScript
    StarterPlayer > StarterPlayerScripts

    Создай в Workspace папку:
    TrainingTargets

    Внутри неё модели NPC/манекенов с:
    - Humanoid
    - HumanoidRootPart
    - Head
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local AIM = false
local ESP = true
local FOV = 90
local SMOOTH = 0.15

local targetsFolder = workspace:WaitForChild("TrainingTargets")

------------------------------------------------
-- GUI
------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "MobileTrainingMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")


local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(70,70)
open.Position = UDim2.fromOffset(20,20)
open.Text = "☰"
open.TextScaled = true
open.Parent = gui


local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(260,250)
menu.Position = UDim2.fromOffset(20,110)
menu.BackgroundColor3 = Color3.fromRGB(35,35,35)
menu.Visible = false
menu.Parent = gui


open.Activated:Connect(function()
	menu.Visible = not menu.Visible
end)


local function button(text,pos)

	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(220,60)
	b.Position = UDim2.fromOffset(20,pos)
	b.Text = text
	b.TextScaled = true
	b.Parent = menu

	return b
end


local aimButton = button("AIM: OFF",20)
local espButton = button("ESP: ON",90)


aimButton.Activated:Connect(function()

	AIM = not AIM

	if AIM then
		aimButton.Text="AIM: ON"
	else
		aimButton.Text="AIM: OFF"
	end
end)


espButton.Activated:Connect(function()

	ESP = not ESP

	if ESP then
		espButton.Text="ESP: ON"
	else
		espButton.Text="ESP: OFF"
	end
end)



------------------------------------------------
-- FOV круг
------------------------------------------------

local circle = Instance.new("Frame")
circle.Size = UDim2.fromOffset(FOV*2,FOV*2)
circle.Position = UDim2.fromScale(.5,.5)
circle.AnchorPoint = Vector2.new(.5,.5)
circle.BackgroundTransparency = 1
circle.Parent = gui


local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1,0)
corner.Parent = circle


local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Color = Color3.new(1,1,1)
stroke.Parent = circle



------------------------------------------------
-- ESP
------------------------------------------------

local espData = {}


local function createESP(model)

	if espData[model] then return end

	local head = model:FindFirstChild("Head")
	if not head then return end


	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(170,80)
	bill.Adornee=head
	bill.AlwaysOnTop=true
	bill.Parent=head


	local label = Instance.new("TextLabel")

	label.Size=UDim2.fromScale(1,1)
	label.BackgroundTransparency=1
	label.TextColor3=Color3.new(1,0,0)
	label.TextScaled=true
	label.Parent=bill


	local highlight = Instance.new("Highlight")
	highlight.Adornee=model
	highlight.FillTransparency=.7
	highlight.Parent=model


	espData[model]={
		label=label,
		bill=bill,
		highlight=highlight
	}

end



------------------------------------------------
-- ближайшая цель
------------------------------------------------

local function nearestTarget()

	local char=player.Character
	if not char then return end

	local root=char:FindFirstChild("HumanoidRootPart")
	if not root then return end


	local best=nil
	local dist=math.huge


	for _,npc in pairs(targetsFolder:GetChildren()) do

		local npcRoot=npc:FindFirstChild("HumanoidRootPart")
		local hum=npc:FindFirstChild("Humanoid")


		if npcRoot and hum and hum.Health>0 then

			local d=(npcRoot.Position-root.Position).Magnitude

			if d<dist then
				dist=d
				best=npc
			end
		end
	end


	return best
end



------------------------------------------------
-- обновление
------------------------------------------------

RunService.Heartbeat:Connect(function()


	local char=player.Character

	if not char then return end


	local root=char:FindFirstChild("HumanoidRootPart")

	if not root then return end



	for _,npc in pairs(targetsFolder:GetChildren()) do


		local hum=npc:FindFirstChild("Humanoid")
		local npcRoot=npc:FindFirstChild("HumanoidRootPart")


		if hum and npcRoot then

			createESP(npc)


			local data=espData[npc]


			if data then

				data.bill.Enabled=ESP
				data.highlight.Enabled=ESP


				local distance =
					(npcRoot.Position-root.Position).Magnitude


				data.label.Text =
					npc.Name..
					"\n"..math.floor(distance).." studs\nHP: "
					..math.floor(hum.Health)


			end
		end
	end



	-- тренировочное наведение

	if AIM then

		local target=nearestTarget()

		if target then

			local tr=target:FindFirstChild("HumanoidRootPart")

			if tr then

				local cf=CFrame.lookAt(
					root.Position,
					tr.Position
				)

				root.CFrame =
					root.CFrame:Lerp(
						cf,
						SMOOTH
					)

			end
		end
	end

end)
