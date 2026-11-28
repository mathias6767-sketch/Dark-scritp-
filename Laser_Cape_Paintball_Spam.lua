--[[
    LASER CAPE + PAINTBALL SPAM
    Extraido del sistema Amateuz_top.
    - Un interruptor controla ambos sistemas.
    - Solo activa la herramienta que ya tienes equipada.
    - No equipa herramientas automaticamente.
    - LOCK bloquea el movimiento del panel.
]]

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Evitar duplicados al ejecutar el script otra vez
local oldGui = PlayerGui:FindFirstChild("LaserPaintballSpam独立")
if oldGui then
    oldGui:Destroy()
end

local spamEnabled = false
local panelLocked = false
local spamConnection = nil

local gui = Instance.new("ScreenGui")
gui.Name = "LaserPaintballSpam独立"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
gui.Parent = PlayerGui

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(230, 132)
panel.Position = UDim2.new(0.5, -115, 0.5, -66)
panel.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 10)
panelCorner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 20, 147)
stroke.Thickness = 1.5
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.fromOffset(8, 5)
title.BackgroundTransparency = 1
title.Text = "LASER + PAINTBALL SPAM"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.fromOffset(10, 36)
status.BackgroundTransparency = 1
status.Text = "SPAM: OFF"
status.TextColor3 = Color3.fromRGB(180, 180, 190)
status.TextSize = 12
status.Font = Enum.Font.Gotham
status.Parent = panel

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0.56, -8, 0, 34)
toggle.Position = UDim2.fromOffset(10, 65)
toggle.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
toggle.Text = "ACTIVATE"
toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
toggle.TextSize = 12
toggle.Font = Enum.Font.GothamBold
toggle.AutoButtonColor = true
toggle.Parent = panel

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 7)
toggleCorner.Parent = toggle

local lockButton = Instance.new("TextButton")
lockButton.Size = UDim2.new(0.36, -2, 0, 34)
lockButton.Position = UDim2.new(0.64, -2, 0, 65)
lockButton.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
lockButton.Text = "UNLOCK"
lockButton.TextColor3 = Color3.fromRGB(255, 255, 255)
lockButton.TextSize = 11
lockButton.Font = Enum.Font.GothamBold
lockButton.AutoButtonColor = true
lockButton.Parent = panel

local lockCorner = Instance.new("UICorner")
lockCorner.CornerRadius = UDim.new(0, 7)
lockCorner.Parent = lockButton

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -16, 0, 18)
hint.Position = UDim2.fromOffset(8, 108)
hint.BackgroundTransparency = 1
hint.Text = "Equipa Laser Cape o Paintball Gun"
hint.TextColor3 = Color3.fromRGB(155, 155, 165)
hint.TextSize = 10
hint.Font = Enum.Font.Gotham
hint.Parent = panel

local function stopSpam()
    spamEnabled = false
    if spamConnection then
        spamConnection:Disconnect()
        spamConnection = nil
    end
    status.Text = "SPAM: OFF"
    status.TextColor3 = Color3.fromRGB(180, 180, 190)
    toggle.Text = "ACTIVATE"
    toggle.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
end

local function startSpam()
    if spamConnection then return end

    spamEnabled = true
    status.Text = "SPAM: ON"
    status.TextColor3 = Color3.fromRGB(60, 220, 110)
    toggle.Text = "DEACTIVATE"
    toggle.BackgroundColor3 = Color3.fromRGB(35, 125, 70)

    spamConnection = RunService.Heartbeat:Connect(function()
        if not spamEnabled then return end

        local character = LocalPlayer.Character
        if not character then return end

        local tool = character:FindFirstChildOfClass("Tool")
        if not tool then return end

        if tool.Name == "Laser Cape" or tool.Name == "Paintball Gun" then
            pcall(function()
                tool:Activate()
            end)
        end
    end)
end

toggle.MouseButton1Click:Connect(function()
    if spamEnabled then
        stopSpam()
    else
        startSpam()
    end
end)

lockButton.MouseButton1Click:Connect(function()
    panelLocked = not panelLocked
    lockButton.Text = panelLocked and "LOCKED" or "UNLOCK"
    lockButton.BackgroundColor3 = panelLocked
        and Color3.fromRGB(145, 55, 55)
        or Color3.fromRGB(45, 45, 55)
end)

-- Arrastrar el panel solo cuando esta desbloqueado
local dragging = false
local dragInput = nil
local dragStart = nil
local startPosition = nil

local function updateDrag(input)
    local delta = input.Position - dragStart
    panel.Position = UDim2.new(
        startPosition.X.Scale,
        startPosition.X.Offset + delta.X,
        startPosition.Y.Scale,
        startPosition.Y.Offset + delta.Y
    )
end

panel.InputBegan:Connect(function(input)
    if panelLocked then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

panel.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and not panelLocked and input == dragInput then
        updateDrag(input)
    end
end)

gui.Destroying:Connect(function()
    stopSpam()
end)
