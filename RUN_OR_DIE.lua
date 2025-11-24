-- Roblox LocalScript - RAW (Completado: Auto Obby + Minimizar + Movible + Respawn Fix)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local guiName = "ToolsGUI_Raw"

-- Ajustes iniciales
local defaultSpeed = 16
local defaultJump = 50
local noclipActive = false
local velocidadDeseada = defaultSpeed
local noclipConn

-- Función para mover el frame (PC + Móvil)
local function makeMovable(frame)
    local dragging = false
    local dragStart = Vector2.new()
    local startPos = UDim2.new()

    local function inputBegan(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end

    local function inputChanged(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end

    local function inputEnded(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end

    frame.InputBegan:Connect(inputBegan)
    frame.InputChanged:Connect(inputChanged)
    frame.InputEnded:Connect(inputEnded)
end

-- Noclip
local function enableNoclip(char)
    if noclipConn then noclipConn:Disconnect() noclipConn=nil end
    noclipConn = RunService.Stepped:Connect(function()
        if noclipActive and char and char.Parent then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
end

local function disableNoclip(char)
    if noclipConn then noclipConn:Disconnect() noclipConn=nil end
    if char and char.Parent then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                pcall(function() part.CanCollide = true end)
            end
        end
    end
end

-- Aplicar velocidad que no se resetea
local function applySpeed(num)
    velocidadDeseada = num
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = num
            hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                if hum.WalkSpeed ~= velocidadDeseada then
                    hum.WalkSpeed = velocidadDeseada
                end
            end)
        end
    end
end

-- Aplicar salto que no se resetea
local function applyJump(num)
    defaultJump = num
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.JumpPower = num
            hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
                if hum.JumpPower ~= defaultJump then
                    hum.JumpPower = defaultJump
                end
            end)
        end
    end
end

-- Crear GUI
local function createGui()
    local existing = player:FindFirstChildOfClass("PlayerGui") and player.PlayerGui:FindFirstChild(guiName)
    if existing then existing:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = guiName
    screenGui.ResetOnSpawn = false
    screenGui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 180)
    frame.Position = UDim2.new(0.02, 0, 0.2, 0)
    frame.BackgroundTransparency = 0.15
    frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
    frame.BorderSizePixel = 0
    frame.Parent = screenGui

    makeMovable(frame)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1,0,0,28)
    title.Position = UDim2.new(0,0,0,0)
    title.BackgroundTransparency = 1
    title.Text = "RUN OR DIE"
    title.TextColor3 = Color3.new(1,1,1)
    title.Font = Enum.Font.SourceSansBold
    title.TextSize = 18
    title.Parent = frame

    -- Botón minimizar
    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Size = UDim2.new(0, 24, 0, 24)
    minimizeBtn.Position = UDim2.new(1, -28, 0, 4)
    minimizeBtn.Text = "-"
    minimizeBtn.Font = Enum.Font.SourceSansBold
    minimizeBtn.TextSize = 18
    minimizeBtn.BackgroundColor3 = Color3.fromRGB(50,50,50)
    minimizeBtn.TextColor3 = Color3.new(1,1,1)
    minimizeBtn.Parent = frame

    local isMinimized = false
    local fullSize = frame.Size
    local minimizedSize = UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 28)

    minimizeBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        if isMinimized then
            frame.Size = minimizedSize
            for _, child in pairs(frame:GetChildren()) do
                if child ~= title and child ~= minimizeBtn then
                    child.Visible = false
                end
            end
        else
            frame.Size = fullSize
            for _, child in pairs(frame:GetChildren()) do
                child.Visible = true
            end
        end
    end)

    -- Speed
    local speedLabel = Instance.new("TextLabel")
    speedLabel.Size = UDim2.new(0,120,0,24)
    speedLabel.Position = UDim2.new(0,8,0,36)
    speedLabel.BackgroundTransparency = 1
    speedLabel.Text = "Velocidad:"
    speedLabel.TextColor3 = Color3.new(1,1,1)
    speedLabel.Font = Enum.Font.SourceSans
    speedLabel.TextSize = 14
    speedLabel.TextXAlignment = Enum.TextXAlignment.Left
    speedLabel.Parent = frame

    local speedBox = Instance.new("TextBox")
    speedBox.Size = UDim2.new(0,100,0,24)
    speedBox.Position = UDim2.new(0,140,0,36)
    speedBox.PlaceholderText = tostring(defaultSpeed)
    speedBox.ClearTextOnFocus = false
    speedBox.Text = ""
    speedBox.Parent = frame

    local speedBtn = Instance.new("TextButton")
    speedBtn.Size = UDim2.new(0,60,0,24)
    speedBtn.Position = UDim2.new(0,210,0,36)
    speedBtn.Text = "Aplicar"
    speedBtn.Parent = frame

    -- Jump
    local jumpLabel = Instance.new("TextLabel")
    jumpLabel.Size = UDim2.new(0,120,0,24)
    jumpLabel.Position = UDim2.new(0,8,0,68)
    jumpLabel.BackgroundTransparency = 1
    jumpLabel.Text = "Salto (JumpPower):"
    jumpLabel.TextColor3 = Color3.new(1,1,1)
    jumpLabel.Font = Enum.Font.SourceSans
    jumpLabel.TextSize = 14
    jumpLabel.TextXAlignment = Enum.TextXAlignment.Left
    jumpLabel.Parent = frame

    local jumpBox = Instance.new("TextBox")
    jumpBox.Size = UDim2.new(0,100,0,24)
    jumpBox.Position = UDim2.new(0,140,0,68)
    jumpBox.PlaceholderText = tostring(defaultJump)
    jumpBox.ClearTextOnFocus = false
    jumpBox.Text = ""
    jumpBox.Parent = frame

    local jumpBtn = Instance.new("TextButton")
    jumpBtn.Size = UDim2.new(0,60,0,24)
    jumpBtn.Position = UDim2.new(0,210,0,68)
    jumpBtn.Text = "Aplicar"
    jumpBtn.Parent = frame

    -- Noclip
    local noclipBtn = Instance.new("TextButton")
    noclipBtn.Size = UDim2.new(0,120,0,28)
    noclipBtn.Position = UDim2.new(0,8,0,108)
    noclipBtn.Text = "Noclip: OFF"
    noclipBtn.Parent = frame

    -- Auto Obby
    local autoObbyBtn = Instance.new("TextButton")
    autoObbyBtn.Size = UDim2.new(0,120,0,28)
    autoObbyBtn.Position = UDim2.new(0,8,0,140)
    autoObbyBtn.Text = "Auto Obby"
    autoObbyBtn.Parent = frame

    -- Status
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1,-16,0,18)
    status.Position = UDim2.new(0,8,1,-26)
    status.BackgroundTransparency = 1
    status.Text = "Listo"
    status.TextColor3 = Color3.new(1,1,1)
    status.TextSize = 12
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Parent = frame

    -- Conexiones
    speedBtn.MouseButton1Click:Connect(function()
        local text = speedBox.Text ~= "" and speedBox.Text or speedBox.PlaceholderText
        applySpeed(tonumber(text) or defaultSpeed)
        status.Text = "Velocidad: "..(tonumber(text) or defaultSpeed)
    end)

    jumpBtn.MouseButton1Click:Connect(function()
        local text = jumpBox.Text ~= "" and jumpBox.Text or jumpBox.PlaceholderText
        applyJump(tonumber(text) or defaultJump)
        status.Text = "JumpPower: "..(tonumber(text) or defaultJump)
    end)

    noclipBtn.MouseButton1Click:Connect(function()
        noclipActive = not noclipActive
        if noclipActive then
            noclipBtn.Text = "Noclip: ON"
            enableNoclip(player.Character)
            status.Text = "Noclip activado"
        else
            noclipBtn.Text = "Noclip: OFF"
            disableNoclip(player.Character)
            status.Text = "Noclip desactivado"
        end
    end)

    autoObbyBtn.MouseButton1Click:Connect(function()
        local char = player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            local points = {
                Vector3.new(458, 120, 107),
                Vector3.new(477, 134, 204),
                Vector3.new(401, 99, 588)
            }
            for _, point in ipairs(points) do
                hrp.CFrame = CFrame.new(point)
                wait(1)
            end
            status.Text = "Auto Obby completado"
        end
    end)

    -- Reconstruir noclip y reaplicar velocidad/salto al respawnear
    player.CharacterAdded:Connect(function(char)
        local hum = char:WaitForChild("Humanoid")
        hum.WalkSpeed = velocidadDeseada
        hum.JumpPower = defaultJump

        -- Mantener velocidad y salto
        hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if hum.WalkSpeed ~= velocidadDeseada then
                hum.WalkSpeed = velocidadDeseada
            end
        end)
        hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
            if hum.JumpPower ~= defaultJump then
                hum.JumpPower = defaultJump
            end
        end)

        -- Activar noclip si estaba activo
        if noclipActive then
            enableNoclip(char)
        end
    end)

    return screenGui
end

-- Crear GUI inicial
createGui()
