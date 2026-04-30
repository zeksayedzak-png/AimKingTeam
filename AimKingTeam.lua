--[[
    SHARP V12 - THE SMART PREDATOR (ULTRA AGGRESSIVE + TEAM AWARE)
    - X-Ray: للأعداء فقط (أحمر دائم).
    - Aimbot: سرعة صاروخية (Snap) مع تمييز الفرق.
    - Logic: لا يرمي على أصدقائك، ويركز على الأعداء الظاهرين فقط.
]]--

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- الحالات والاعدادات
local isEnabled = false
local uiLocked = false
local uiHidden = false
local circleSize = 60

-- ==================== 1. نظام تمييز الفرق الذكي ====================
local function isEnemy(plr)
    if not plr or plr == LocalPlayer then return false end
    if plr.Team ~= nil and LocalPlayer.Team ~= nil then
        return plr.Team ~= LocalPlayer.Team
    end
    return true -- إذا لم يكن هناك نظام فرق (FFA) يعتبر الكل أعداء
end

-- ==================== 2. نظام X-RAY (للأعداء فقط) ====================
local function applyXray(char)
    if not char then return end
    task.wait(0.5)
    
    local player = Players:GetPlayerFromCharacter(char)
    if not isEnemy(player) then 
        local old = char:FindFirstChild("SharpXray")
        if old then old:Destroy() end
        return 
    end

    local highlight = char:FindFirstChild("SharpXray")
    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = "SharpXray"
        highlight.Parent = char
    end
    
    highlight.FillColor = Color3.fromRGB(255, 0, 0) -- أحمر للأعداء
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.4 
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
end

local function updateXrayLoop()
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character then applyXray(player.Character) end
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(char)
        task.wait(1)
        applyXray(char)
    end)
end)

task.spawn(function()
    while task.wait(3) do updateXrayLoop() end -- تحديث دوري للتأكد من الفرق
end)

-- ==================== 3. واجهة التشغيل (الزر المربع) ====================
local pGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
pGui.Name = "SharpPowerUI"
pGui.ResetOnSpawn = false

local pBtn = Instance.new("TextButton", pGui)
pBtn.Size = UDim2.new(0, 40, 0, 40)
pBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
pBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
pBtn.Text = "OFF"
pBtn.TextColor3 = Color3.new(1, 1, 1)
pBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 5)
local pStroke = Instance.new("UIStroke", pBtn)
pStroke.Thickness = 2
pStroke.Color = Color3.new(1, 1, 1)

-- ==================== 4. واجهة الدائرة (Crosshair) ====================
local cGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
cGui.Name = "SharpCrosshairUI"
cGui.ResetOnSpawn = false

local cFrame = Instance.new("Frame", cGui)
cFrame.Size = UDim2.new(0, circleSize, 0, circleSize)
cFrame.Position = UDim2.new(0.5, -circleSize/2, 0.5, -circleSize/2)
cFrame.BackgroundTransparency = 1

local ring = Instance.new("Frame", cFrame)
ring.Size = UDim2.new(1, 0, 1, 0)
ring.BackgroundTransparency = 1
local rStroke = Instance.new("UIStroke", ring)
rStroke.Color = Color3.new(1, 1, 1)
rStroke.Thickness = 1
Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)

local dot = Instance.new("Frame", cFrame)
dot.Size = UDim2.new(0, 4, 0, 4)
dot.Position = UDim2.new(0.5, -2, 0.5, -2)
dot.BackgroundColor3 = Color3.new(1, 0, 0)
Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

local btns = Instance.new("Frame", cFrame)
btns.Size = UDim2.new(0, 80, 0, 20)
btns.Position = UDim2.new(0.5, -40, 1, 10)
btns.BackgroundTransparency = 1

local lBtn = Instance.new("TextButton", btns)
lBtn.Size = UDim2.new(0, 38, 1, 0)
lBtn.Text = "Lock"
lBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
lBtn.TextColor3 = Color3.new(1, 1, 1)
lBtn.TextSize = 10

local hBtn = Instance.new("TextButton", btns)
hBtn.Size = UDim2.new(0, 38, 1, 0)
hBtn.Position = UDim2.new(0, 42, 0, 0)
hBtn.Text = "Hide"
hBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
hBtn.TextColor3 = Color3.new(1, 1, 1)
hBtn.TextSize = 10

-- ==================== وظائف الحركة (Drag) ====================
local function makeDraggable(obj, lockable)
    local dragging, startInput, startPos
    obj.InputBegan:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            if lockable and uiLocked then return end
            dragging = true
            startInput = input.Position
            startPos = obj.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    obj.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

makeDraggable(pBtn, false)
makeDraggable(cFrame, true)

-- ==================== التحكم بالأزرار ====================
pBtn.MouseButton1Click:Connect(function()
    isEnabled = not isEnabled
    pBtn.Text = isEnabled and "ON" or "OFF"
    pBtn.BackgroundColor3 = isEnabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

lBtn.MouseButton1Click:Connect(function()
    uiLocked = not uiLocked
    lBtn.Text = uiLocked and "Unlock" or "Lock"
end)

hBtn.MouseButton1Click:Connect(function()
    uiHidden = not uiHidden
    ring.Visible = not uiHidden
    dot.Visible = not uiHidden
    btns.Visible = not uiHidden
end)

-- ==================== محرك القنص الذكي (Targeting Engine) ====================
local function isVisible(part)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {LocalPlayer.Character, part.Parent}
    params.FilterType = Enum.RaycastFilterType.Exclude
    local result = workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, params)
    return result == nil
end

local function findBestEnemy()
    local center = cFrame.AbsolutePosition + Vector2.new(circleSize/2, circleSize/2)
    local target = nil
    local minDist = circleSize * 2 -- نطاق البحث حول الدائرة

    for _, p in pairs(Players:GetPlayers()) do
        if isEnemy(p) and p.Character and p.Character:FindFirstChild("Head") then
            local head = p.Character.Head
            local hum = p.Character:FindFirstChild("Humanoid")
            
            if hum and hum.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen and isVisible(head) then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist < minDist then
                        minDist = dist
                        target = head
                    end
                end
            end
        end
    end
    return target
end

RunService.RenderStepped:Connect(function()
    if not isEnabled then return end
    
    local target = findBestEnemy()
    if target then
        -- السرعة الصاروخية (Instant Snap)
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        dot.BackgroundColor3 = Color3.fromRGB(0, 255, 0) -- أخضر عند القفل
    else
        dot.BackgroundColor3 = Color3.fromRGB(255, 0, 0) -- أحمر عند البحث
    end
end)

print("SHARP V12 - SMART PREDATOR LOADED")
