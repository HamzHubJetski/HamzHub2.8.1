--// HAMZHUB v2.8
repeat task.wait() until game:IsLoaded()

-- SERVICES
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- PLAYER
local LP = Players.LocalPlayer
local Char = LP.Character or LP.CharacterAdded:Wait()
local Hum = Char:WaitForChild("Humanoid")
local HRP = Char:WaitForChild("HumanoidRootPart")

-- REJOIN SAFE
LP.CharacterAdded:Connect(function(c)
    Char = c
    Hum = c:WaitForChild("Humanoid")
    HRP = c:WaitForChild("HumanoidRootPart")
end)

--================ UI =================--
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "HamzHubV28"

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 440, 0, 330)
Main.Position = UDim2.new(0.5, -220, 0.5, -165)
Main.BackgroundColor3 = Color3.fromRGB(28,28,28)
Main.Active, Main.Draggable = true, true

local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1,0,0,40)
Title.Text = "HAMZHUB • BLOX FRUIT v2.8"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16

local MinBtn = Instance.new("TextButton", Main)
MinBtn.Size = UDim2.new(0,40,0,40)
MinBtn.Position = UDim2.new(1,-45,0,0)
MinBtn.Text = "-"
MinBtn.TextSize = 24
MinBtn.BackgroundTransparency = 1
MinBtn.TextColor3 = Color3.new(1,1,1)

local Mini = Instance.new("ImageButton", ScreenGui)
Mini.Size = UDim2.new(0,50,0,50)
Mini.Position = UDim2.new(0,20,0.6,0)
Mini.Image = "rbxassetid://1507949215"
Mini.BackgroundTransparency = 1
Mini.Visible = false
Mini.Active, Mini.Draggable = true, true

MinBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    Mini.Visible = true
end)
Mini.MouseButton1Click:Connect(function()
    Main.Visible = true
    Mini.Visible = false
end)

--================ TOGGLES =================--
local AutoFarm, FastAttack, AutoQuest = false, false, false

local function NewBtn(txt, y)
    local b = Instance.new("TextButton", Main)
    b.Size = UDim2.new(0,200,0,40)
    b.Position = UDim2.new(0,20,0,y)
    b.Text = txt
    b.BackgroundColor3 = Color3.fromRGB(60,60,60)
    b.TextColor3 = Color3.new(1,1,1)
    return b
end

local FarmBtn = NewBtn("AUTO FARM : OFF", 60)
local FastBtn = NewBtn("FAST ATTACK : OFF", 110)
local QuestBtn = NewBtn("AUTO QUEST : OFF", 160)

FarmBtn.MouseButton1Click:Connect(function()
    AutoFarm = not AutoFarm
    FarmBtn.Text = AutoFarm and "AUTO FARM : ON" or "AUTO FARM : OFF"
end)
FastBtn.MouseButton1Click:Connect(function()
    FastAttack = not FastAttack
    FastBtn.Text = FastAttack and "FAST ATTACK : ON" or "FAST ATTACK : OFF"
end)
QuestBtn.MouseButton1Click:Connect(function()
    AutoQuest = not AutoQuest
    QuestBtn.Text = AutoQuest and "AUTO QUEST : ON" or "AUTO QUEST : OFF"
end)

--================ CORE LOGIC =================--
local function EquipWeapon()
    for _,v in pairs(LP.Backpack:GetChildren()) do
        if v:IsA("Tool") then
            Hum:EquipTool(v)
            return
        end
    end
end

local function GetNearestNPC()
    local nearest, dist = nil, math.huge
    if not workspace:FindFirstChild("Enemies") then return nil end
    for _,npc in pairs(workspace.Enemies:GetChildren()) do
        if npc:FindFirstChild("HumanoidRootPart")
        and npc:FindFirstChild("Humanoid")
        and npc.Humanoid.Health > 0 then
            local d = (HRP.Position - npc.HumanoidRootPart.Position).Magnitude
            if d < dist then
                dist = d
                nearest = npc
            end
        end
    end
    return nearest
end

-- AUTO FARM LOOP (AMAN)
task.spawn(function()
    while task.wait(0.1) do
        if AutoFarm then
            pcall(function()
                local npc = GetNearestNPC()
                if npc then
                    EquipWeapon()
                    HRP.CFrame = npc.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
                    VirtualUser:Button1Down(Vector2.new(0,0))
                    VirtualUser:Button1Up(Vector2.new(0,0))
                end
            end)
        end
    end
end)

-- FAST ATTACK
RunService.Heartbeat:Connect(function()
    if FastAttack then
        VirtualUser:Button1Down(Vector2.new(0,0))
        VirtualUser:Button1Up(Vector2.new(0,0))
    end
end)

--================ AUTO QUEST (BASIC SAFE) =================--
local function TryQuest()
    if RS:FindFirstChild("Remotes") then
        local rem = RS.Remotes:FindFirstChild("CommF_")
        if rem then
            rem:InvokeServer("StartQuest","BanditQuest1",1)
        end
    end
end

task.spawn(function()
    while task.wait(5) do
        if AutoQuest then
            pcall(TryQuest)
        end
    end
end)

--================ AUTO SPIN / STORE (SAFE STRUCTURE) =================--
local function TrySpin()
    if RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("CommF_") then
        RS.Remotes.CommF_:InvokeServer("Cousin","Buy")
    end
end

local function TryStore()
    if RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("CommF_") then
        RS.Remotes.CommF_:InvokeServer("StoreFruit")
    end
end

--================ ANTI AFK =================--
LP.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)
