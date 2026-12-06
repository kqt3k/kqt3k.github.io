local Players = game:GetService("Players")
local AvatarEditorService = game:GetService("AvatarEditorService")
local RunService = game:GetService("RunService")

-- Автоматически определяем игрока (работает и на Client, и на Server)
local player = Players.LocalPlayer or Players:GetPlayers()[1] or Players.PlayerAdded:Wait()

-- 1. Создаем GUI Симулятора веса
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MassSimulatorGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 400, 0, 300)
frame.Position = UDim2.new(0.5, -200, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 34)
title.Position = UDim2.new(0, 10, 0, 5)
title.BackgroundTransparency = 1
title.Text = "⚖️ СИМУЛЯТОР ВЕСА ИНВЕНТАРЯ"
title.TextColor3 = Color3.fromRGB(255, 215, 0)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 22)
statusLabel.Position = UDim2.new(0, 10, 0, 38)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Инициализация..."
statusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 12
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = frame

local resultBox = Instance.new("TextLabel")
resultBox.Size = UDim2.new(1, -20, 0, 180)
resultBox.Position = UDim2.new(0, 10, 0, 65)
resultBox.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
resultBox.TextColor3 = Color3.fromRGB(240, 240, 240)
resultBox.Font = Enum.Font.Code
resultBox.TextSize = 12
resultBox.TextXAlignment = Enum.TextXAlignment.Left
resultBox.TextYAlignment = Enum.TextYAlignment.Top
resultBox.Text = "Ожидание данных..."
resultBox.Parent = frame
Instance.new("UICorner", resultBox).CornerRadius = UDim.new(0, 6)
local pad = Instance.new("UIPadding", resultBox)
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingTop = UDim.new(0, 8)

local applyBtn = Instance.new("TextButton")
applyBtn.Size = UDim2.new(0.65, -15, 0, 34)
applyBtn.Position = UDim2.new(0, 10, 1, -44)
applyBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
applyBtn.Text = "Надеть самый тяжелый сет"
applyBtn.TextColor3 = Color3.new(1, 1, 1)
applyBtn.Font = Enum.Font.GothamBold
applyBtn.TextSize = 13
applyBtn.Visible = false
applyBtn.Parent = frame
Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0.35, -15, 0, 34)
closeBtn.Position = UDim2.new(0.65, 5, 1, -44)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeBtn.Text = "Закрыть"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function() screenGui:Destroy() end)

-- 2. Категории R15
local CATEGORIES = {
	Head = { Label = "Голова", Mass = 0, Name = "Стандарт", Id = 0, Parts = {"Head"} },
	Torso = { Label = "Торс", Mass = 0, Name = "Стандарт", Id = 0, Parts = {"UpperTorso", "LowerTorso"} },
	LeftArm = { Label = "РукаЛево", Mass = 0, Name = "Стандарт", Id = 0, Parts = {"LeftUpperArm", "LeftLowerArm", "LeftHand"} },
	RightArm = { Label = "РукаПраво", Mass = 0, Name = "Стандарт", Id = 0, Parts = {"RightUpperArm", "RightLowerArm", "RightHand"} },
	LeftLeg = { Label = "НогаЛево", Mass = 0, Name = "Стандарт", Id = 0, Parts = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"} },
	RightLeg = { Label = "НогаПраво", Mass = 0, Name = "Стандарт", Id = 0, Parts = {"RightUpperLeg", "RightLowerLeg", "RightFoot"} }
}

local TYPE_TO_CAT = {
	Head = "Head", DynamicHead = "Head",
	Torso = "Torso",
	LeftArm = "LeftArm", RightArm = "RightArm",
	LeftLeg = "LeftLeg", RightLeg = "RightLeg"
}

local function updateDisplay()
	local lines = {}
	local order = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
	local totalWeight = 0
	for _, key in ipairs(order) do
		local c = CATEGORIES[key]
		totalWeight += c.Mass
		table.insert(lines, string.format("%-10s: %.2f | %s", c.Label, c.Mass, c.Name))
	end
	table.insert(lines, "---------------------------------------")
	table.insert(lines, string.format("ОБЩИЙ ВЕС СБОРКИ: %.2f", totalWeight))
	resultBox.Text = table.concat(lines, "\n")
end

-- 3. Основной цикл проверки
task.spawn(function()
	if RunService:IsServer() then
		statusLabel.Text = "⚠️ Запущено на Server: AvatarEditorService требует Client!"
		resultBox.Text = "Переключи консоль на Client или запусти через клиентский скрипт,\nчтобы разрешить доступ к личному инвентарю."
		return
	end

	statusLabel.Text = "Запрос разрешения на чтение инвентаря..."
	AvatarEditorService:PromptAllowInventoryReadAccess()
	local promptRes = AvatarEditorService.PromptAllowInventoryReadAccessCompleted:Wait()

	if promptRes ~= Enum.AvatarPromptResult.Success then
		statusLabel.Text = "❌ Доступ к инвентарю отклонен!"
		return
	end

	statusLabel.Text = "📦 Читаем инвентарь и бандлы..."
	local assetTypes = {
		Enum.AvatarAssetType.Head, Enum.AvatarAssetType.DynamicHead,
		Enum.AvatarAssetType.Torso,
		Enum.AvatarAssetType.LeftArm, Enum.AvatarAssetType.RightArm,
		Enum.AvatarAssetType.LeftLeg, Enum.AvatarAssetType.RightLeg
	}

	local ok, pages = pcall(function()
		return AvatarEditorService:GetInventory(assetTypes)
	end)

	if not ok or not pages then
		statusLabel.Text = "❌ Ошибка чтения инвентаря."
		return
	end

	local items = {}
	while true do
		for _, item in ipairs(pages:GetCurrentPage()) do
			table.insert(items, item)
		end
		if pages.IsFinished then break end
		pages:AdvanceToNextPageAsync()
	end

	statusLabel.Text = string.format("⚖️ Взвешиваем %d предметов...", #items)
	updateDisplay()

	for i, item in ipairs(items) do
		local catKey = TYPE_TO_CAT[item.AssetType.Name]
		if catKey then
			local desc = Instance.new("HumanoidDescription")
			desc[catKey] = item.AssetId

			local rigOk, dummy = pcall(function()
				return Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
			end)

			if rigOk and dummy then
				local mass = 0
				for _, partName in ipairs(CATEGORIES[catKey].Parts) do
					local part = dummy:FindFirstChild(partName)
					if part and part:IsA("BasePart") then
						part.Massless = false
						mass += part:GetMass()
					end
				end

				if mass > CATEGORIES[catKey].Mass then
					CATEGORIES[catKey].Mass = mass
					CATEGORIES[catKey].Name = item.Name
					CATEGORIES[catKey].Id = item.AssetId
					updateDisplay()
				end
				dummy:Destroy()
			end
			desc:Destroy()
		end
		statusLabel.Text = string.format("⚖️ Проверено %d из %d...", i, #items)
		task.wait(0.05)
	end

	statusLabel.Text = "✅ Готово! Найдены самые тяжелые части:"
	applyBtn.Visible = true
end)

-- 4. Применение сета
applyBtn.MouseButton1Click:Connect(function()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	local currentDesc = hum:GetAppliedDescription()
	for catKey, data in pairs(CATEGORIES) do
		if data.Id > 0 then
			currentDesc[catKey] = data.Id
		end
	end
	pcall(function()
		hum:ApplyDescriptionClientServer(currentDesc)
	end)
	statusLabel.Text = "💪 Самый тяжелый сет применен!"
end)
