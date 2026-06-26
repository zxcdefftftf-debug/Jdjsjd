-- ZEBIN HUB | MODERN PRO UI (Key: SERIY-290)
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Anti-Cheat/Kick Hook
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    local args = {...}
    if getnamecallmethod() == "FireServer" and (tostring(args[1]) == "Kick" or tostring(args[1]) == "Ban") then return nil end
    return oldNamecall(self, ...)
end)
setreadonly(mt, true)

-- GUI Elements
local ScreenGui = Instance.new("ScreenGui", CoreGui)
local MainFrame = Instance.new("Frame", ScreenGui); MainFrame.Size = UDim2.new(0, 250, 0, 400); MainFrame.Position = UDim2.new(0.5, -125, 0.5, -200); MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30); MainFrame.Visible = false; MainFrame.Active = true; MainFrame.Draggable = true 
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

-- Theme & Settings
local Theme = {Dark = true}
local AimbotFOV = {Value = 150}

local function CreateBtn(name, y, callback)
    local btn = Instance.new("TextButton", MainFrame); btn.Size = UDim2.new(0, 220, 0, 40); btn.Position = UDim2.new(0, 15, 0, y); btn.Text = name; btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50); btn.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- UI Setup
local Toggles = {ESP = false, Aimbot = false, GodMode = false, InfAmmo = false, WallBang = false}
CreateBtn("ESP", 20, function() Toggles.ESP = not Toggles.ESP end)
CreateBtn("Aimbot", 70, function() Toggles.Aimbot = not Toggles.Aimbot end)
CreateBtn("GodMode", 120, function() Toggles.GodMode = not Toggles.GodMode end)
CreateBtn("InfAmmo", 170, function() Toggles.InfAmmo = not Toggles.InfAmmo end)
CreateBtn("WallBang", 220, function() Toggles.WallBang = not Toggles.WallBang end)

-- FOV Slider Mockup
local FOVLabel = Instance.new("TextLabel", MainFrame); FOVLabel.Size = UDim2.new(0, 220, 0, 30); FOVLabel.Position = UDim2.new(0, 15, 0, 270); FOVLabel.Text = "FOV: 150"; FOVLabel.BackgroundTransparency = 1; FOVLabel.TextColor3 = Color3.new(1,1,1)
-- Смена темы
CreateBtn("Theme: Dark/Light", 320, function()
    Theme.Dark = not Theme.Dark
    MainFrame.BackgroundColor3 = Theme.Dark and Color3.fromRGB(30,30,30) or Color3.fromRGB(240,240,240)
end)

-- Logic
local LoginFrame = Instance.new("Frame", ScreenGui); LoginFrame.Size = UDim2.new(0, 200, 0, 100); LoginFrame.Position = UDim2.new(0.5, -100, 0.5, -50); LoginFrame.BackgroundColor3 = Color3.fromRGB(20,20,20)
local Input = Instance.new("TextBox", LoginFrame); Input.Size = UDim2.new(0, 180, 0, 40); Input.Position = UDim2.new(0, 10, 0, 10); Input.PlaceholderText = "Введите ключ"
local CheckBtn = Instance.new("TextButton", LoginFrame); CheckBtn.Size = UDim2.new(0, 180, 0, 30); CheckBtn.Position = UDim2.new(0, 10, 0, 60); CheckBtn.Text = "Войти"
CheckBtn.MouseButton1Click:Connect(function() if Input.Text == "SERIY-290" then LoginFrame:Destroy(); MainFrame.Visible = true end end)

RunService.RenderStepped:Connect(function()
    if not MainFrame.Visible then return end
    if Toggles.GodMode and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.new(0, 50, 0) end
    if Toggles.InfAmmo then for _, t in pairs(LocalPlayer.Character:GetChildren()) do if t:IsA("Tool") and t:FindFirstChild("Ammo") then t.Ammo.Value = 999 end end end
    if Toggles.WallBang then for _, p in pairs(workspace:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
    if Toggles.ESP then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and not p.Character:FindFirstChild("ESPHighlight") then
                local hl = Instance.new("Highlight", p.Character); hl.Name = "ESPHighlight"; hl.FillColor = Color3.fromRGB(255,0,0)
            end
        end
    else
        for _, p in pairs(Players:GetPlayers()) do if p.Character and p.Character:FindFirstChild("ESPHighlight") then p.Character.ESPHighlight:Destroy() end end
    end
    if Toggles.Aimbot and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local closest, min = nil, 150 -- Использует заданный FOV
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                local pos, vis = Camera:WorldToViewportPoint(p.Character.Head.Position)
                local dist = (Vector2.new(pos.X, pos.Y) - Camera.ViewportSize/2).Magnitude
                if vis and dist < min then closest = p.Character.Head; min = dist end
            end
        end
        if closest then Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Position) end
    end
end)
