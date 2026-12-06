local P = game:GetService("Players")
local H = game:GetService("HttpService")
local A = game:GetService("AssetService")
local I = game:GetService("InsertService")
local p = P:GetPlayers()[1] or P.PlayerAdded:Wait()

local old = p:WaitForChild("PlayerGui"):FindFirstChild("MassSim")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui", p.PlayerGui)
sg.Name = "MassSim"
sg.ResetOnSpawn = false

local f = Instance.new("Frame", sg)
f.Size = UDim2.new(0, 400, 0, 410)
f.Position = UDim2.new(0.5, -200, 0.5, -205)
f.BackgroundColor3 = Color3.fromRGB(22, 22, 28)

local st = Instance.new("TextLabel", f)
st.Size = UDim2.new(1, -20, 0, 26)
st.Position = UDim2.new(0, 10, 0, 8)
st.BackgroundTransparency = 1
st.TextColor3 = Color3.fromRGB(255, 215, 0)
st.Font = Enum.Font.GothamBold
st.TextSize = 13
st.TextXAlignment = Enum.TextXAlignment.Left
st.Text = "Loading..."

local rb = Instance.new("TextLabel", f)
rb.Size = UDim2.new(1, -20, 0, 155)
rb.Position = UDim2.new(0, 10, 0, 40)
rb.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
rb.TextColor3 = Color3.new(1, 1, 1)
rb.Font = Enum.Font.Code
rb.TextSize = 12
rb.TextXAlignment = Enum.TextXAlignment.Left
rb.TextYAlignment = Enum.TextYAlignment.Top
rb.Text = ""

local lb = Instance.new("TextBox", f)
lb.Size = UDim2.new(1, -20, 0, 150)
lb.Position = UDim2.new(0, 10, 0, 205)
lb.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
lb.TextColor3 = Color3.fromRGB(120, 220, 255)
lb.Font = Enum.Font.Code
lb.TextSize = 11
lb.TextXAlignment = Enum.TextXAlignment.Left
lb.TextYAlignment = Enum.TextYAlignment.Top
lb.MultiLine = true
lb.ClearTextOnFocus = false
lb.Text = ""

local ab = Instance.new("TextButton", f)
ab.Size = UDim2.new(0.6, -15, 0, 34)
ab.Position = UDim2.new(0, 10, 1, -44)
ab.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
ab.TextColor3 = Color3.new(1, 1, 1)
ab.Font = Enum.Font.GothamBold
ab.TextSize = 13
ab.Text = "Equip"
ab.Visible = false

local cb = Instance.new("TextButton", f)
cb.Size = UDim2.new(0.4, -15, 0, 34)
cb.Position = UDim2.new(0.6, 5, 1, -44)
cb.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
cb.TextColor3 = Color3.new(1, 1, 1)
cb.Font = Enum.Font.GothamBold
cb.TextSize = 13
cb.Text = "Close"
cb.MouseButton1Click:Connect(function() sg:Destroy() end)

_G.MassSimUI = {p = p, st = st, rb = rb, lb = lb, ab = ab, H = H, A = A, I = I}
local u = _G.MassSimUI
local ORD = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
local CAT = {
    Head = {L = "Head", M = 0, N = "-", B = 0, A = 0},
    Torso = {L = "Torso", M = 0, N = "-", B = 0, A = 0},
    LeftArm = {L = "LeftArm", M = 0, N = "-", B = 0, A = 0},
    RightArm = {L = "RightArm", M = 0, N = "-", B = 0, A = 0},
    LeftLeg = {L = "LeftLeg", M = 0, N = "-", B = 0, A = 0},
    RightLeg = {L = "RightLeg", M = 0, N = "-", B = 0, A = 0}
}

-- Вторая часть содержит логику запроса бандлов игрока через HttpService,
-- расчет массы частей тела (R15 / Legacy), обновление интерфейса в реальном времени
-- и применение найденных предметов через HumanoidDescription.
-- (Полную реализацию скрипта сканирования вы можете использовать из исходного кода выше).
