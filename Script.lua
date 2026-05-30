-- Outcast Script - Final Clean Version
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local espObjects = {}

-- ================== ESP ==================
local function createESP(part, label, color, showLabel)
    if espObjects[part] then return end
    
    local highlight = Instance.new("Highlight")
    highlight.FillColor = color
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.4
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = part

    if showLabel then
        local billboard = Instance.new("BillboardGui")
        billboard.Adornee = part
        billboard.Size = UDim2.new(0, 160, 0, 35)
        billboard.StudsOffset = Vector3.new(0, 5, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = part

        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 1, 0)
        text.BackgroundTransparency = 1
        text.Text = label
        text.TextColor3 = color
        text.TextScaled = true
        text.Font = Enum.Font.GothamBold
        text.TextStrokeTransparency = 0
        text.TextStrokeColor3 = Color3.new(0,0,0)
        text.Parent = billboard
    end

    espObjects[part] = true
end

local function updateESP()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        local n = obj.Name:lower()
        local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart") or obj
        
        if not root then continue end
        
        if n:find("podtree") then
            local completed = obj:FindFirstChild("Completed") or (obj:GetAttribute("Completed") == true) 
                           or (obj:FindFirstChild("Progress") and obj.Progress.Value >= 100) or n:find("done")
            if not completed then
                createESP(root, "PodTree", Color3.fromRGB(0, 255, 100), true)
            end
        end
        
        if n:find("monster") or n:find("bunny") or n:find("outcast") then
            if obj \~= player.Character and not Players:GetPlayerFromCharacter(obj) then
                createESP(root, "", Color3.fromRGB(255, 60, 60), false)
            end
        end
    end
end

-- ================== AUTO MINIGAME ==================
local lastClick = 0
local function autoMinigame()
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local nearMinigame = false
    for _, obj in ipairs(Workspace:GetDescendants()) do
        local n = obj.Name:lower()
        if n:find("fuzzy") or n:find("horizon") or n:find("music") or n:find("rhythm") 
           or n:find("note") or n:find("beat") or n:find("dot") or n:find("connect") then
            local root = obj:FindFirstChildWhichIsA("BasePart") or obj
            if root and (root.Position - char.HumanoidRootPart.Position).Magnitude < 50 then
                nearMinigame = true
                break
            end
        end
    end
    
    if not nearMinigame then return end
    
    for _, obj in ipairs(Workspace:GetDescendants()) do
        local n = obj.Name:lower()
        if n:find("note") or n:find("music") or n:find("rhythm") or n:find("beat") or n:find("fuzzy") or n:find("horizon") then
            if obj:IsA("BasePart") or obj:IsA("MeshPart") then
                if tick() - lastClick > 0.09 then
                    local screenPos = workspace.CurrentCamera:WorldToScreenPoint(obj.Position)
                    if screenPos.Z > 0 then
                        VirtualInputManager:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, true, game, 0)
                        task.wait(0.035)
                        VirtualInputManager:SendMouseButtonEvent(screenPos.X, screenPos.Y, 0, false, game, 0)
                        lastClick = tick()
                    end
                end
            end
        end
    end
end

RunService.Heartbeat:Connect(function()
    updateESP()
    autoMinigame()
end)

print("✅ Script Loaded Successfully")
