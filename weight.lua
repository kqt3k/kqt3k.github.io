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
st.Text = "Scanning..."

local rb = Instance.new("TextLabel", f)
rb.Size = UDim2.new(1, -20, 0, 155)
rb.Position = UDim2.new(0, 10, 0, 40)
rb.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
rb.TextColor3 = Color3.new(1, 1, 1)
rb.Font = Enum.Font.Code
rb.TextSize = 12
rb.TextXAlignment = Enum.TextXAlignment.Left
rb.TextYAlignment = Enum.TextYAlignment.Top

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
local ORD = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
local CAT = {
    Head = {L = "Head", M = 0, N = "-", B = 0, A = 0},
    Torso = {L = "Torso", M = 0, N = "-", B = 0, A = 0},
    LeftArm = {L = "LeftArm", M = 0, N = "-", B = 0, A = 0},
    RightArm = {L = "RightArm", M = 0, N = "-", B = 0, A = 0},
    LeftLeg = {L = "LeftLeg", M = 0, N = "-", B = 0, A = 0},
    RightLeg = {L = "RightLeg", M = 0, N = "-", B = 0, A = 0}
}

local function upd()
    local t, tot = {}, 0
    for _, k in ipairs(ORD) do
        local c = CAT[k]
        tot += c.M
        table.insert(t, string.format("%-8s: %.2f | %s", c.L, c.M, c.N))
    end
    table.insert(t, "----------------------------")
    table.insert(t, string.format("TOTAL   : %.2f", tot))
    rb.Text = table.concat(t, "\n")
end

local function massOf(inst)
    local m = 0
    for _, v in ipairs(inst:GetDescendants()) do
        if v:IsA("BasePart") then
            v.Massless = false
            m += v:GetMass()
        end
    end
    return m
end

local function catOf(n)
    if n == "Head" then return "Head"
    elseif n == "UpperTorso" or n == "LowerTorso" then return "Torso"
    elseif n:find("LeftUpperArm") or n:find("LeftLowerArm") or n:find("LeftHand") then return "LeftArm"
    elseif n:find("RightUpperArm") or n:find("RightLowerArm") or n:find("RightHand") then return "RightArm"
    elseif n:find("LeftUpperLeg") or n:find("LeftLowerLeg") or n:find("LeftFoot") then return "LeftLeg"
    elseif n:find("RightUpperLeg") or n:find("RightLowerLeg") or n:find("RightFoot") then return "RightLeg"
    end
end
task.spawn(function()
    local prot = "https:" .. "//"
    local host = "inventory." .. "roproxy." .. "com"
    local cur = ""
    local list = {}

    while true do
        local q = prot .. host .. "/v1/users/" .. p.UserId .. "/bundles?limit=100"
        if cur ~= "" then q = q .. "&cursor=" .. cur end
        local ok, res = pcall(function() return H:GetAsync(q) end)
        if not ok then
            st.Text = "HTTP Error: enable HttpService"
            return
        end
        local d = H:JSONDecode(res)
        if d and d.data then
            for _, b in ipairs(d.data) do table.insert(list, b) end
        end
        if d and d.nextPageCursor then cur = d.nextPageCursor else break end
    end

    st.Text = "Found bundles: " .. #list
    upd()
    _G.BundleList = list
end)
task.spawn(function()
    while not _G.BundleList do task.wait(0.2) end
    local list = _G.BundleList
    local dom = "www." .. "roblox." .. "com"

    for i, b in ipairs(list) do
        local okD, det = pcall(function() return A:GetBundleDetailsAsync(b.id) end)
        if okD and det and det.Items then
            local curM = {Head = 0, Torso = 0, LeftArm = 0, RightArm = 0, LeftLeg = 0, RightLeg = 0}
            local curA = {Head = 0, Torso = 0, LeftArm = 0, RightArm = 0, LeftLeg = 0, RightLeg = 0}
            for _, it in ipairs(det.Items) do
                if it.Type == "Asset" then
                    local okM, mod = pcall(function() return I:LoadAsset(it.Id) end)
                    if okM and mod then
                        local r15 = mod:FindFirstChild("R15ArtistIntent") or mod:FindFirstChild("R15")
                        if r15 then
                            for _, fPart in ipairs(r15:GetChildren()) do
                                local c = catOf(fPart.Name)
                                if c then
                                    curM[c] += massOf(fPart)
                                    curA[c] = it.Id
                                end
                            end
                        end
                        mod:Destroy()
                    end
                end
            end
            for k, val in pairs(curM) do
                if val > CAT[k].M then
                    CAT[k].M = val
                    CAT[k].N = b.name
                    CAT[k].B = b.id
                    CAT[k].A = curA[k]
                    upd()
                end
            end
        end
        st.Text = string.format("Checked %d / %d", i, #list)
        task.wait(0.1)
    end
    _G.ScanDone = dom
end)
task.spawn(function()
    while not _G.ScanDone do task.wait(0.2) end
    local dom = _G.ScanDone
    local out = {}
    for _, k in ipairs(ORD) do
        local c = CAT[k]
        if c.B > 0 then
            table.insert(out, c.L .. " (" .. c.N .. "): https://" .. dom .. "/bundles/" .. c.B)
        else
            table.insert(out, c.L .. ": Default")
        end
    end
    lb.Text = table.concat(out, "\n")
    st.Text = "Done! Copy links below:"
    ab.Visible = true
end)

ab.MouseButton1Click:Connect(function()
    local ch = p.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local d = hum:GetAppliedDescription()
    for _, k in ipairs(ORD) do
        if CAT[k].A > 0 then d[k] = CAT[k].A end
    end
    pcall(function() hum:ApplyDescription(d) end)
    st.Text = "Equipped!"
end)
