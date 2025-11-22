local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local PlayersService = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = PlayersService.LocalPlayer
local playerGUI = LocalPlayer:WaitForChild("PlayerGui")

local function Create(ClassName, Props)
	local object = Instance.new(ClassName)
	for key, value in pairs(Props or {}) do
		object[key] = value
	end
	return object
end

-- // ==================== -- // CONFIG -- // ==================== // --
local FOLLOW_DISTANCE = 17         -- How far behind the target the player should follow
local VERTICAL_OFFSET = 1          -- Vertical height offset relative to the target
local FOLLOW_SPEED = 12            -- How fast the player follows the target
local RETURN_TWEEN_TIME = 0.25     -- Tween time for returning to default position
local RETURN_DISTANCE = 500        -- Distance at which the player will return
local HEALTH_LOW = 0.3             -- Health threshold to trigger retreat/fly up
local HEALTH_RECOVER = 0.5         -- Health threshold to stop retreat and follow again
local SAFE_TELE_DIST = 1000 	   -- Maximum safe distance to teleport to another player
local SAFE_PART_HEIGHT = 300       -- Height to place the safe part when retreating
local SAFE_PART_SIZE = Vector3.new(10,0.5,10) -- Size of the safe part

-- [ SCREEN GUI ] --
local ScreenGui = Create("ScreenGui", {ResetOnSpawn = false, Parent = playerGUI})

-- [ BAR FRAME ] --
local Bar = Create("Frame", {BackgroundColor3 = Color3.new(1,1,1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BorderSizePixel = 0, Size = UDim2.new(0.235,0,0.098,0), ZIndex = 10, Parent = ScreenGui})
-- Frame
local Background = Create("Frame", {BackgroundColor3 = Color3.new(0.0588235, 0.0588235, 0.0588235), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 3.2, 0), Transparency = 0.5, Visible = false, BorderSizePixel = 0, Size = UDim2.new(1,0,4,0), ZIndex = 10, Parent = Bar})
local FrameTE = Create("Frame", {BackgroundColor3 = Color3.new(0.00392157, 0.0235294, 0.117647), AnchorPoint = Vector2.new(0.5, 0.5), Transparency = 0.6, Visible = false, BorderSizePixel = 0, Position = UDim2.new(1.309,0,2.448,0),  Size = UDim2.new(0.55,0,2.558,0), ZIndex = 10, Parent = Bar})

-- [ OPEN _ BACKGROUND ] --
local Open = Create("TextButton", {Text ="+", Font = Enum.Font.SourceSans, TextTransparency = 0.3, BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), TextSize = 30, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.884, 0, 0.5, 0), BorderSizePixel = 0, Size = UDim2.new(0.227,0,1,0), ZIndex = 11, Parent = Bar})

-- // UIGradient // --
-- Bar
Create("UIGradient", {Parent = Bar, Rotation = -90, Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.fromRGB(107, 0, 2)), ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 13, 16))}, Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}})
Create("UICorner", {CornerRadius = UDim.new(0, 2), Parent = Bar})
Create("UIStroke", {Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderOffset = UDim.new(0,2), Thickness = 1.5, Transparency = 0.5, Parent = Bar})
-- Background
Create("UICorner", {CornerRadius = UDim.new(0, 2), Parent = Background})
Create("UIStroke", {Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderOffset = UDim.new(0,1), Thickness = 1.5, Transparency = 0.5, Parent = Background})
-- FrameTE
Create("UIStroke", {Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderOffset = UDim.new(0,0), Thickness = 1, Transparency = 0.7, Parent = FrameTE})

-- [ BUTTON ] --
local Refresh = Create("ImageButton", {Image = "rbxassetid://6433106861", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1.291, 0, 0.8, 0), Size = UDim2.new(0.456,0,0.392,0), ZIndex = 10, Parent = FrameTE})
local Teleport = Create("ImageButton", { Image = "rbxassetid://8763582315", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.764, 0, 1.346, 0), Size = UDim2.new(0.456,0,0.392,0), ZIndex = 10, Parent = FrameTE})
local Lock = Create("TextButton", {Text ="Lock", BackgroundColor3 = Color3.new(1, 0, 0), TextColor3 = Color3.new(1, 1, 1), TextScaled = true, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.227, 0, 1.346, 0), Size = UDim2.new(0.456,0,0.392,0), ZIndex = 10, Parent = FrameTE})
local SelectedLabel = Create("TextLabel", {Text ="", BackgroundTransparency = 0.5, TextScaled = true, BackgroundColor3 = Color3.new(0, 0, 0), TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5,0,-0.2,0), Size = UDim2.new(1.001,0,0.238,0), BorderSizePixel = 0, ZIndex = 10, Parent = FrameTE})
-- BUTTON IN BACKGROUND
local TELEPORT = Create("TextButton", {Text ="Teleport", Font = Enum.Font.Fantasy, Size = UDim2.new(1,0,0.5,0), BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), TextColor3 = Color3.new(1, 1, 1), TextScaled = true, ZIndex = 11, Parent = Background})
local PART = Create("TextButton", {Text ="PART", Font = Enum.Font.Fantasy, Size = UDim2.new(1,0,0.5,0), BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), TextColor3 = Color3.new(1, 1, 1), TextScaled = true, ZIndex = 11, Parent = Background})

-- [ UIListLayout ] --
local layout = Create("UIListLayout", {Padding = UDim.new(0,1), FillDirection = Enum.FillDirection.Vertical, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Parent = Background})

-- [ ScrollingFrame ] --
local scrollFrame  = Create("ScrollingFrame", {Size = UDim2.new(0.948, 0, 0.943, 0), Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundTransparency = 1, ScrollBarThickness = 4, ZIndex = 11, Parent = FrameTE})
local layoutH = Create("UIListLayout", {Padding = UDim.new(0,2), FillDirection = Enum.FillDirection.Vertical, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Top, Parent = scrollFrame})
layoutH:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	Scrolling.CanvasSize = UDim2.new(0, 0, 0, layoutH.AbsoluteContentSize.Y + 5)
end)

-- SOUND BUTTON
local AllSound = {
	[TELEPORT] = {SoundId = "rbxassetid://6678806964", Cooldown = 0.5},
	[PART]     = {SoundId = "rbxassetid://6678806964", Cooldown = 2},
	[Teleport] = {SoundId = "rbxassetid://5066021887", Cooldown = 0.3},
	[Refresh]  = {SoundId = "rbxassetid://75594243553477", Cooldown = 1.3}
}

local buttonCooldowns = {}

local function PlayButtonSound(button)

	if buttonCooldowns[button] then return end
	buttonCooldowns[button] = true

	local data = AllSound[button]
	if data and data.SoundId then
		local snd = Instance.new("Sound")
		snd.SoundId = data.SoundId
		snd.Volume = 1
		snd.Parent = ScreenGui
		snd:Play()
		snd.Ended:Connect(function()
			snd:Destroy()
		end)
	end

	task.delay(data.Cooldown, function()
		buttonCooldowns[button] = nil
	end)
end

for btn, _ in pairs(AllSound) do
	btn.MouseButton1Click:Connect(function()
		PlayButtonSound(btn)
	end)
end

-- [ Animate Button Refresh ] --
local canClick = true
local cooldown = 1.3 -- 1.3 seconds

Refresh.MouseButton1Click:Connect(function()
	if not canClick then return end
	canClick = false

	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear)
	local tween = TweenService:Create(Refresh, tweenInfo, {Rotation = Refresh.Rotation + 360})
	tween:Play()

	task.delay(cooldown, function()
		canClick = true
	end)
end)
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
Open.MouseButton1Click:Connect(function()
	Background.Visible = not Background.Visible

	if Background.Visible then
		Open.Text = "-"
	else
		Open.Text = "+"
	end
end)

TELEPORT.MouseButton1Click:Connect(function() -- TELEPORT
	FrameTE.Visible = not FrameTE.Visible
end)

local dragging = false
local dragInput, dragStart, startPos

local function update(input)
	local delta = input.Position - dragStart
	Bar.Position = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
end

Bar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or
		input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Bar.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

Bar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or
		input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		update(input)
	end
end)

-- // PART Button: Khôi phục màu và text sau khi hoàn thành cooldown
local existingPart
local partCooldownFlag = false
local partCooldownTime = 2
local partDefaultColor = PART.BackgroundColor3
local partDefaultText = PART.Text

PART.MouseButton1Click:Connect(function()
	if partCooldownFlag then return end
	local player = game.Players.LocalPlayer
	local char = player.Character
	if char and char:FindFirstChild("HumanoidRootPart") then
		if existingPart then existingPart:Destroy() end
		local root = char.HumanoidRootPart
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local part = Instance.new("Part")
		part.Size = Vector3.new(50, 1, 50)
		part.Anchored = true
		part.Transparency = 0.9
		part.CastShadow = false
		part.Color = Color3.new(0, 0, 0)
		part.Position = root.Position - Vector3.new(0, humanoid.HipHeight + part.Size.Y / 2, 0)
		part.Parent = workspace
		existingPart = part
	end
	-- Cooldown
	partCooldownFlag = true
	PART.BackgroundColor3 = Color3.fromRGB(130, 0, 2)
	for i = partCooldownTime, 1, -1 do
		PART.Text = i .. "s"
		task.wait(1)
	end
	PART.BackgroundColor3 = partDefaultColor
	PART.Text = partDefaultText
	partCooldownFlag = false
end)

--//=========================
--// STATE
--//=========================
local IsLocked = false
local IsRetreating = false
local PrevCFrame = nil
local SafePart = nil
local LockedPlayer = nil
local originalColor = Lock.BackgroundColor3
local lockedColor = Color3.fromRGB(0,130,0)

--//=========================
--// HELPERS
--//=========================
local function safeDestroy(part)
	if part and part.Parent then
		pcall(function() part:Destroy() end)
	end
end

local function playerIsAlive(plr)
	if not plr then return false end
	if not plr.Character then return false end
	local hum = plr.Character:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0
end

-- ==========================
-- MANAGING TARGET CONNECTIONS
-- ==========================
local targetCharacterConn = nil
local targetHumanoidDiedConn = nil

local function clearTargetConnections()
	if targetCharacterConn then
		pcall(function() targetCharacterConn:Disconnect() end)
		targetCharacterConn = nil
	end
	if targetHumanoidDiedConn then
		pcall(function() targetHumanoidDiedConn:Disconnect() end)
		targetHumanoidDiedConn = nil
	end
end

-- Toggle lock
Lock.MouseButton1Click:Connect(function()
	if not LockedPlayer then return end
	-- If target dead, do not enable lock; instead auto-off
	if not playerIsAlive(LockedPlayer) then
		IsLocked = false
		Lock.Text = "Lock: OFF"
		Lock.BackgroundColor3 = originalColor
		safeDestroy(SafePart)
		SafePart = nil
		return
	end

	IsLocked = not IsLocked
	Lock.Text = "Lock: " .. (IsLocked and "ON" or "OFF")
	Lock.BackgroundColor3 = IsLocked and Color3.fromRGB(0, 130, 0) or originalColor

	local myChar = LocalPlayer.Character
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
	if myHum then
		myHum.PlatformStand = IsLocked
	end

	-- Cleanup safe part when unlocking + reset velocity
	if not IsLocked and SafePart then
		safeDestroy(SafePart)
		SafePart = nil
		local myChar = LocalPlayer.Character
		local root = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
	end
end)

-- When the local player respawns, re-apply PlatformStand if lock is still active
LocalPlayer.CharacterAdded:Connect(function(char)
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end
	if IsLocked and LockedPlayer and playerIsAlive(LockedPlayer) then
		task.delay(0.3, function()
			if hum and hum.Parent then
				hum.PlatformStand = true
			end
		end)
	else
		task.delay(0.15, function()
			if hum and hum.Parent then
				hum.PlatformStand = false
			end
		end)
	end
end)

PlayersService.PlayerRemoving:Connect(function(plr)
	if LockedPlayer == plr then
		IsLocked = false
		Lock.Text = "Lock: OFF"
		Lock.BackgroundColor3 = originalColor
		safeDestroy(SafePart)
		SafePart = nil
	end
end)

-- ==========================
-- BIND TARGET CHARACTER
-- ==========================
local function bindTargetCharacter(plr)
	clearTargetConnections()
	if not plr then return end

	local function onCharacter(char)
		if targetHumanoidDiedConn then
			pcall(function() targetHumanoidDiedConn:Disconnect() end)
			targetHumanoidDiedConn = nil
		end

		local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
		if not hum then return end

		targetHumanoidDiedConn = hum.Died:Connect(function()
			if IsLocked and LockedPlayer == plr then
				IsLocked = false
				Lock.Text = "Lock : OFF"
				Lock.BackgroundColor3 = originalColor

				local myChar = LocalPlayer.Character
				local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
				if myHum then
					pcall(function()
						myHum.PlatformStand = false
						task.delay(0.1, function()
							if myHum and myHum.Parent then
								myHum.PlatformStand = false
							end
						end)

						local root = myChar:FindFirstChild("HumanoidRootPart")
						if root then
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
						end
					end)
				end

				safeDestroy(SafePart)
				SafePart = nil
				LockedPlayer = nil
				SelectedLabel.Text = "Selected: None"
				clearTargetConnections()
			end
		end)
	end

	targetCharacterConn = plr.CharacterAdded:Connect(function(newChar)
		onCharacter(newChar)
	end)

	if plr.Character then
		onCharacter(plr.Character)
	end
end

-- compute behind
local function computeBehindPosition(rootPart)
	local rootCFrame = rootPart.CFrame
	local forwardDirection = rootCFrame.LookVector
	return Vector3.new(rootPart.Position.X, rootPart.Position.Y + VERTICAL_OFFSET, rootPart.Position.Z) - forwardDirection * FOLLOW_DISTANCE
end

-- Teleport Button
Teleport.MouseButton1Click:Connect(function()
	if LockedPlayer and LockedPlayer.Character then
		local targetCharacter = LockedPlayer.Character
		local myCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		local myHumanoidRootPart = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")

		if targetCharacter and myHumanoidRootPart then
			local targetHead = targetCharacter:FindFirstChild("Head")
			local teleportPosition = targetHead 
				and (targetHead.Position + Vector3.new(0, 2, 0)) 
				or (targetCharacter:FindFirstChild("HumanoidRootPart") and targetCharacter.HumanoidRootPart.Position + Vector3.new(0, 3, 0))

			if teleportPosition then
				myHumanoidRootPart.CFrame = CFrame.new(teleportPosition)
			end
		end
	end
end)

-- FOLLOW
RunService.RenderStepped:Connect(function(dt)
	if IsLocked and (not LockedPlayer or not playerIsAlive(LockedPlayer)) then
		IsLocked = false
		Lock.Text = "Lock : OFF"
		Lock.BackgroundColor3 = originalColor
		safeDestroy(SafePart)
		SafePart = nil
		clearTargetConnections()
		LockedPlayer = nil
		SelectedLabel.Text = "Selected: None"
		return
	end

	if IsLocked and LockedPlayer and LockedPlayer.Character and not IsRetreating then
		local targetRoot = LockedPlayer.Character:FindFirstChild("HumanoidRootPart")
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

		if targetRoot and myRoot then
			local newPos = myRoot.Position:Lerp(
				computeBehindPosition(targetRoot),
				math.clamp(FOLLOW_SPEED * dt, 0, 1)
			)
			myRoot.CFrame = CFrame.lookAt(newPos, targetRoot.Position)
			myRoot.AssemblyLinearVelocity = Vector3.zero
			myRoot.AssemblyAngularVelocity = Vector3.zero
		end
	end
end)

RunService.Heartbeat:Connect(function()
	local MyChar = LocalPlayer.Character
	if not MyChar then return end
	local hum = MyChar:FindFirstChildOfClass("Humanoid")
	local root = MyChar:FindFirstChild("HumanoidRootPart")
	if not (hum and root) or not LockedPlayer or not LockedPlayer.Character then return end
	if not IsLocked then return end

	local HealthRatio = hum.Health / hum.MaxHealth
	local TargetRoot = LockedPlayer.Character:FindFirstChild("HumanoidRootPart")

	if HealthRatio <= HEALTH_LOW then
		IsRetreating = true

		local riseSpeed = 200
		root.CFrame = root.CFrame + Vector3.new(0, riseSpeed, 0)

	elseif IsRetreating and HealthRatio >= HEALTH_RECOVER then
		IsRetreating = false

		if TargetRoot then
			local behindPos = TargetRoot.Position - TargetRoot.CFrame.LookVector * FOLLOW_DISTANCE
			behindPos = behindPos + Vector3.new(0, VERTICAL_OFFSET, 0)

			root.CFrame = CFrame.new(behindPos, TargetRoot.Position)
		end
	end
end)

-- ==========================
-- UPDATE PLAYER LIST
-- ==========================
local function UpdatePlayerList()
	for _, childObject in ipairs(scrollFrame:GetChildren()) do
		if childObject:IsA("TextButton") then
			childObject:Destroy()
		end
	end
	local allPlayers = PlayersService:GetPlayers()
	if #allPlayers <= 1 then
		Create("TextButton", {
			Size = UDim2.new(1, -5, 0, 40),
			Text = "No other players online",
			TextScaled = true,
			TextColor3 = Color3.new(1,1,1),
			BackgroundTransparency = 1,
			ZIndex = 11,
			Parent = scrollFrame
		})
		return
	end
	for _, playerInstance in ipairs(allPlayers) do
		if playerInstance ~= LocalPlayer then
			local playerButton = Create("TextButton", {
				Size = UDim2.new(1, -5, 0, 40),
				Text = playerInstance.Name,
				TextScaled = true,
				TextColor3 = Color3.new(0.7, 0.7, 0.7),
				Font = Enum.Font.Arcade,
				BackgroundColor3 = Color3.fromRGB(40, 40, 40),
				BorderSizePixel = 0,
				ZIndex = 11,
				Parent = scrollFrame
			})
			Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = playerButton})

			playerButton.MouseButton1Click:Connect(function()
				LockedPlayer = playerInstance
				SelectedLabel.Text = playerInstance.Name
				bindTargetCharacter(LockedPlayer)
			end)
		end
	end
end

Refresh.MouseButton1Click:Connect(UpdatePlayerList)
UpdatePlayerList()

PlayersService.PlayerRemoving:Connect(function(plr)
	if plr == LocalPlayer and SafePart then
		safeDestroy(SafePart)
	end
end)

RunService.RenderStepped:Connect(function()
	if not IsLocked then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.PlatformStand then
			hum.PlatformStand = false
		end
	end
end)