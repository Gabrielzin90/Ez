-- Botão móvel "ez" | Arceus X
-- toque: envia "ez" | arraste: move o botão
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer

local genv = (getgenv and getgenv()) or _G
if genv.EzButtonStop then pcall(genv.EzButtonStop) end

local function sendEz()
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local channels = TextChatService:FindFirstChild("TextChannels")
			local channel = channels and channels:FindFirstChild("RBXGeneral")
			if not channel then
				local bar = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
				channel = bar and bar.TargetTextChannel
			end
			if channel then channel:SendAsync("ez") end
		else
			local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
			local say = events and events:FindFirstChild("SayMessageRequest")
			if say then say:FireServer("ez", "All") end
		end
	end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "EzButton"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(64, 64)
button.Position = UDim2.new(1, -90, 0.35, 0)
button.BackgroundColor3 = Color3.new(1, 1, 1)
button.BorderSizePixel = 0
button.Text = ""
button.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = button

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(109, 40, 217))
gradient.Rotation = 90
gradient.Parent = button

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(168, 85, 247)
stroke.Thickness = 2
stroke.Parent = button

-- label separado: o gradiente do botão também pintaria o texto
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Font = Enum.Font.GothamBold
label.Text = "ez"
label.TextColor3 = Color3.new(1, 1, 1)
label.TextSize = 22
label.Parent = button

-- arrastar (acima de 10 px conta como arrasto e não envia)
local activeInput, dragStart, startX, startY
local moved = false

button.InputBegan:Connect(function(input)
	local kind = input.UserInputType
	if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
	local screen, pos = gui.AbsoluteSize, button.Position
	activeInput, dragStart, moved = input, input.Position, false
	startX = pos.X.Scale * screen.X + pos.X.Offset
	startY = pos.Y.Scale * screen.Y + pos.Y.Offset
end)

local changed = UIS.InputChanged:Connect(function(input)
	if not activeInput then return end
	-- no toque só vale o mesmo dedo (o do analógico não arrasta o botão)
	local mouse = activeInput.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement
	if input ~= activeInput and not mouse then return end

	local delta = input.Position - dragStart
	if delta.Magnitude > 10 then moved = true end
	if not moved then return end

	local screen, size = gui.AbsoluteSize, button.AbsoluteSize
	button.Position = UDim2.fromOffset(
		math.clamp(startX + delta.X, 0, screen.X - size.X),
		math.clamp(startY + delta.Y, 0, screen.Y - size.Y)
	)
end)

local ended = UIS.InputEnded:Connect(function(input)
	if not activeInput then return end
	local mouse = activeInput.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseButton1
	if input == activeInput or mouse then activeInput = nil end
end)

button.Activated:Connect(function()
	if not moved then sendEz() end
end)

genv.EzButtonStop = function()
	changed:Disconnect()
	ended:Disconnect()
	gui:Destroy()
end
