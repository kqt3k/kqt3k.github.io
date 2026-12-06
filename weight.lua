local Players = game:GetService("Players")
local AvatarEditorService = game:GetService("AvatarEditorService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer or Players:GetPlayers()[1] or Players.PlayerAdded:Wait()

-- 1. Создаем основное окно GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MassSimulatorGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 420, 0, 430)
frame.Position = UDim2.new(0.5, -210, 0.5, -215)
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

-- Таблица результатов
local resultBox = Instance.new("TextLabel")
resultBox.Size = UDim2.new(1, -20, 0, 155)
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
local pad1 = Instance.new("UIPadding", resultBox)
pad1.PaddingLeft = UDim.new(0, 8)
pad1.PaddingTop = UDim.new(0, 8)

-- Окно ввода со ссылками (появляется после подсчета)
local linksBox = Instance.new("TextBox")
linksBox.Size = UDim2.new(1, -20, 0, 145)
linksBox.Position = UDim2.new(0, 10, 0, 228)
linksBox.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
linksBox.TextColor3 = Color3.fromRGB(120, 220, 255)
linksBox.Font = Enum.Font.Code
linksBox.TextSize = 11
linksBox.TextXAlignment = Enum.TextXAlignment.Left
linksBox.TextYAlignment = Enum.TextYAlignment.Top
linksBox.MultiLine = true
linksBox.ClearTextOnFocus = false
linksBox.TextEditable = true
linksBox.Text = "Ссылки появятся здесь после завершения проверки..."
linksBox.Parent = frame
Instance.new("UICorner", linksBox).CornerRadius = UDim.new(0, 6)
local pad2 = Instance.new("UIPadding", linksBox)
pad2.PaddingLeft = UDim.new(0, 8)
pad2.PaddingTop = UDim.new(0, 8)

-- Кнопка "Надеть сет"
local applyBtn = Instance.new("TextButton")
applyBtn.Size = UDim2.new(0.38, -10, 0, 34)
applyBtn.Position = UDim2.new(0, 10, 1, -44)
applyBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
applyBtn.Text = "Надеть сет"
applyBtn.TextColor3 = Color3.new(1, 1, 1)
applyBtn.Font = Enum.Font.GothamBold
applyBtn.TextSize = 12
applyBtn.Visible = false
applyBtn.Parent = frame
Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 6)

-- Кнопка "Скопировать ссылки"
local copyBtn = Instance.new("TextButton")
copyBtn.Size = UDim2.new(0.38, -10, 0, 34)
copyBtn.Position = UDim2.new(0.38, 5, 1, -44)
copyBtn.BackgroundColor3 = Color3.fromRGB(45, 115, 210)
copyBtn.Text = "Копировать ссылки"
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 12
copyBtn.Visible = false
copyBtn.Parent = frame
Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 6)

-- Кнопка "Закрыть"
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0.24, -10, 0, 34)
closeBtn.Position = UDim2.new(0.76, 5, 1, -44)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeBtn.Text = "Закрыть"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function() screenGui:Destroy() end)

-- 2. Категории R15
local ORDER = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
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
	local totalWeight = 0
	for _, key in ipairs(ORDER) do
		local c = CATEGORIES[key]
		totalWeight += c.Mass
		table.insert(lines, string.format("%-10s: %.2f | %s", c.Label, c.Mass, c.Name))
	end
	table.insert(lines, "-----------------------------------------")
	table.insert(lines, string.format("ОБЩИЙ ВЕС СБОРКИ: %.2f", totalWeight))
	resultBox.Text = table.concat(lines, "\n")
end

local function buildLinksText()
	local linkLines = {}
	for _, key in ipairs(ORDER) do
		local c = CATEGORIES[key]
		if c.Id > 0 then
			table.insert(linkLines, string.format("%s (%s): https://roblox.com", c.Label, c.Name, c.Id))
		else
			table.insert(linkLines, string.format("%s: Стандартное тело", c.Label))
		end
	end
	return table.concat(linkLines, "\n")
end

-- 3. Основной цикл проверки
task.spawn(function()
	if RunService:IsServer() then
		statusLabel.Text = "⚠️ Запущено на Server: нужен Client!"
		resultBox.Text = "AvatarEditorService работает только на клиенте."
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

	statusLabel.Text = "✅ Готово! Ссылки сформированы ниже:"
	linksBox.Text = buildLinksText()
	applyBtn.Visible = true
	copyBtn.Visible = true
end)

-- 4. Кнопка копирования в буфер обмена
copyBtn.MouseButton1Click:Connect(function()
	local textToCopy = linksBox.Text
	-- Выделяем весь текст в TextBox на случай ручного копирования
	linksBox:CaptureFocus()
	linksBox.SelectionStart = 1
	linksBox.CursorPosition = #textToCopy + 1

	-- Пробуем автоматическое копирование через функцию среды (setclipboard / toclipboard)
	local clipFunc = setclipboard or toclipboard or (Clipboard and Clipboard.set)
	if clipFunc then
		pcall(clipFunc, textToCopy)
		copyBtn.Text = "Скопировано! ✅"
		task.delay(2, function()
			if copyBtn then copyBtn.Text = "Копировать ссылки" end
		end)
	else
		statusLabel.Text = "📋 Текст выделен — нажми «Копировать»!"
	end
end)

-- 5. Применение сета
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
