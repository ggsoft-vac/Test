-- COOLKID MERGED v3.1 (SIT ON CHAIR, NO SKY)
local P = game:GetService("Players").LocalPlayer
local M = P:GetMouse()
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local WS = game:GetService("Workspace")

local S = {
    fly = false, noclip = false, esp = false, infJump = false,
    speed = 16, jump = 50, flyVel = nil, gyro = nil, highlights = {}
}

local function BuildGUI()
    local sg = Instance.new("ScreenGui")
    sg.Name = "CoolKidMergeV3_1"
    sg.Parent = P:WaitForChild("PlayerGui")
    sg.ResetOnSpawn = false

    local m = Instance.new("Frame")
    m.Size = UDim2.new(0, 480, 0, 420)
    m.Position = UDim2.new(0.5, -240, 0.5, -210)
    m.BackgroundColor3 = Color3.fromRGB(10, 10, 18)
    m.BackgroundTransparency = 0.15
    m.BorderSizePixel = 0
    m.Active = true
    m.Draggable = true
    m.Parent = sg

    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(0, 255, 255)
    st.Thickness = 2
    st.Parent = m
    Instance.new("UICorner").CornerRadius = UDim.new(0, 8)

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 0, 30)
    t.BackgroundTransparency = 1
    t.Text = "▶ COOLKID CHAIR ◀"
    t.TextColor3 = Color3.fromRGB(0, 255, 255)
    t.TextScaled = true
    t.Font = Enum.Font.GothamBold
    t.Parent = m

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 28, 0, 28)
    close.Position = UDim2.new(1, -34, 0, 1)
    close.BackgroundColor3 = Color3.fromRGB(220, 20, 20)
    close.Text = "✕"
    close.TextColor3 = Color3.new(1,1,1)
    close.TextScaled = true
    close.Font = Enum.Font.GothamBold
    close.Parent = m
    close.MouseButton1Click:Connect(sg.Destroy, sg)

    local tabs = {"Player", "Misc", "Teleports"}
    local tabBtns = {}
    local tf = Instance.new("Frame")
    tf.Size = UDim2.new(1, 0, 0, 35)
    tf.Position = UDim2.new(0, 0, 0, 30)
    tf.BackgroundTransparency = 1
    tf.Parent = m

    local ct = Instance.new("Frame")
    ct.Size = UDim2.new(1, -10, 1, -75)
    ct.Position = UDim2.new(0, 5, 0, 70)
    ct.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
    ct.BackgroundTransparency = 0.2
    ct.BorderSizePixel = 0
    ct.Parent = m
    Instance.new("UICorner").CornerRadius = UDim.new(0, 6)

    local function Cl()
        for _,v in pairs(ct:GetChildren()) do
            if v:IsA("Frame") or v:IsA("TextButton") or v:IsA("ScrollingFrame") then v:Destroy() end
        end
    end

    local function B(p, txt, y, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.9, 0, 0, 34)
        b.Position = UDim2.new(0.05, 0, 0, y)
        b.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
        b.Text = txt
        b.TextColor3 = Color3.new(1,1,1)
        b.TextScaled = true
        b.Font = Enum.Font.GothamSemibold
        b.BorderSizePixel = 0
        b.Parent = p
        Instance.new("UICorner").CornerRadius = UDim.new(0, 5)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local function Sl(p, txt, y, min, max, def, cb)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0.9, 0, 0, 45)
        f.Position = UDim2.new(0.05, 0, 0, y)
        f.BackgroundTransparency = 1
        f.Parent = p

        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(0.5, 0, 0.5, 0)
        l.BackgroundTransparency = 1
        l.Text = txt..": "..def
        l.TextColor3 = Color3.fromRGB(210,210,210)
        l.TextScaled = true
        l.Font = Enum.Font.GothamMedium
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = f

        local sl = Instance.new("TextButton")
        sl.Size = UDim2.new(0.4, 0, 0.5, 0)
        sl.Position = UDim2.new(0.5, 10, 0.25, 0)
        sl.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
        sl.Text = ""
        sl.BorderSizePixel = 0
        sl.Parent = f
        local sc = Instance.new("UICorner")
        sc.CornerRadius = UDim.new(0, 8)
        sc.Parent = sl

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((def-min)/(max-min), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
        fill.BorderSizePixel = 0
        fill.Parent = sl
        Instance.new("UICorner").CornerRadius = UDim.new(0, 8)

        local drag = false
        sl.MouseButton1Down:Connect(function() drag = true end)
        sl.MouseButton1Up:Connect(function() drag = false end)
        sl.MouseLeave:Connect(function() drag = false end)
        sl.MouseMoved:Connect(function()
            if drag then
                local x = (M.X - sl.AbsolutePosition.X) / sl.AbsoluteSize.X
                local val = math.clamp(x, 0, 1)
                local res = math.round(min + (max - min) * val)
                fill.Size = UDim2.new(val, 0, 1, 0)
                l.Text = txt..": "..res
                cb(res)
            end
        end)
        return f
    end

    -- === CHAIR ===
    local function FindNearestSeat()
        local char = P.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        local nearest, dist = nil, math.huge
        for _, obj in pairs(WS:GetDescendants()) do
            if obj:IsA("Seat") or obj:IsA("VehicleSeat") then
                local d = (obj.Position - hrp.Position).Magnitude
                if d < dist then dist = d; nearest = obj end
            end
        end
        return nearest
    end

    local function SitOnNearest()
        local char = P.Character
        if not char then return end
        local hum = char:FindFirstChild("Humanoid")
        if not hum then return end
        local seat = FindNearestSeat()
        if seat then
            hum.Sit = true
            hum.SeatPart = seat
        else
            print("სკამი ვერ მოიძებნა")
        end
    end

    -- === UPDATE ===
    local function Up(tab)
        Cl()
        if tab == "Player" then
            local y = 8
            Sl(ct, "WalkSpeed", y, 0, 120, 16, function(v) S.speed=v; if P.Character and P.Character:FindFirstChild("Humanoid") then P.Character.Humanoid.WalkSpeed=v end end)
            y = y+55
            Sl(ct, "JumpPower", y, 0, 400, 50, function(v) S.jump=v; if P.Character and P.Character:FindFirstChild("Humanoid") then P.Character.Humanoid.JumpPower=v end end)
            y = y+55
            B(ct, "Reset", y, function() if P.Character then P.Character:BreakJoints() end end)
            y = y+45
            B(ct, "Fly (Toggle)", y, function()
                S.fly = not S.fly
                local hrp = P.Character and P.Character:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if S.fly then
                    S.flyVel = Instance.new("BodyVelocity"); S.flyVel.MaxForce = Vector3.new(1e6,1e6,1e6); S.flyVel.Velocity = Vector3.new(0,0,0); S.flyVel.Parent = hrp
                    S.gyro = Instance.new("BodyGyro"); S.gyro.MaxTorque = Vector3.new(1e6,1e6,1e6); S.gyro.P = 1e6; S.gyro.D = 500; S.gyro.Parent = hrp
                else
                    for _,v in pairs(hrp:GetChildren()) do if v:IsA("BodyVelocity") or v:IsA("BodyGyro") then v:Destroy() end end
                end
            end)
            y = y+45
            B(ct, "Noclip (Toggle)", y, function()
                S.noclip = not S.noclip
                if not S.noclip then
                    local c = P.Character
                    if c then for _,v in pairs(c:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = true end end end
                end
            end)
        elseif tab == "Misc" then
            local y = 8
            B(ct, "ESP (Toggle)", y, function()
                S.esp = not S.esp
                for _,v in pairs(S.highlights) do v:Destroy() end; S.highlights = {}
                if S.esp then
                    for _,p in pairs(game:GetService("Players"):GetPlayers()) do if p ~= P then local h=Instance.new("Highlight"); h.FillColor=Color3.fromRGB(255,0,80); h.FillTransparency=0.3; h.OutlineColor=Color3.fromRGB(0,255,255); h.Parent=p.Character or p; S.highlights[p]=h end end
                    game:GetService("Players").PlayerAdded:Connect(function(p) if S.esp then local h=Instance.new("Highlight"); h.FillColor=Color3.fromRGB(255,0,80); h.FillTransparency=0.3; h.OutlineColor=Color3.fromRGB(0,255,255); h.Parent=p.Character or p; S.highlights[p]=h end end)
                end
            end)
            y = y+45
            B(ct, "Kill All", y, function() for _,p in pairs(game:GetService("Players"):GetPlayers()) do if p~=P and p.Character and p.Character:FindFirstChild("Humanoid") then p.Character.Humanoid.Health=0 end end end)
            y = y+45
            B(ct, "Inf Jump (Toggle)", y, function() S.infJump = not S.infJump end)
        elseif tab == "Teleports" then
            local y = 8
            B(ct, "Sit on Chair (შეხე სკამი)", y, function() SitOnNearest() end)
            y = y+45
            B(ct, "To Random Player", y, function()
                local list={}; for _,p in pairs(game:GetService("Players"):GetPlayers()) do if p~=P and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then table.insert(list,p) end end
                if #list>0 then local t=list[math.random(1,#list)]; local c=P.Character; if c and c:FindFirstChild("HumanoidRootPart") and t.Character then c.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0) end end
            end)
            y = y+45
            B(ct, "Bring All to Me", y, function()
                local c=P.Character; if not c or not c:FindFirstChild("HumanoidRootPart") then return end
                local pos=c.HumanoidRootPart.Position
                for _,p in pairs(game:GetService("Players"):GetPlayers()) do if p~=P and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then p.Character.HumanoidRootPart.CFrame = CFrame.new(pos + Vector3.new(math.random(-5,5),2,math.random(-5,5))) end end
            end)
        end
    end

    for i,name in ipairs(tabs) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.33, -2, 1, -4)
        b.Position = UDim2.new((i-1)*0.33 + 0.005, 0, 0, 2)
        b.BackgroundColor3 = Color3.fromRGB(30,30,40)
        b.Text = name
        b.TextColor3 = Color3.fromRGB(200,200,200)
        b.TextScaled = true
        b.Font = Enum.Font.GothamSemibold
        b.BorderSizePixel = 0
        b.Parent = tf
        Instance.new("UICorner").CornerRadius = UDim.new(0, 4)
        tabBtns[name] = b
        b.MouseButton1Click:Connect(function()
            for _,v in pairs(tabBtns) do v.BackgroundColor3 = Color3.fromRGB(30,30,40); v.TextColor3 = Color3.fromRGB(200,200,200) end
            b.BackgroundColor3 = Color3.fromRGB(0,180,200); b.TextColor3 = Color3.new(1,1,1)
            Up(name)
        end)
    end
    tabBtns["Player"].BackgroundColor3 = Color3.fromRGB(0,180,200); tabBtns["Player"].TextColor3 = Color3.new(1,1,1)
    Up("Player")
end

pcall(BuildGUI)

-- FLY CONTROL
R.Heartbeat:Connect(function()
    if S.fly and P.Character and P.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = P.Character.HumanoidRootPart
        local vel = Vector3.new(0,0,0)
        local f = hrp.CFrame.LookVector; local r = hrp.CFrame.RightVector; local u = hrp.CFrame.UpVector
        if U:IsKeyDown(Enum.KeyCode.W) then vel = vel + f*50 end
        if U:IsKeyDown(Enum.KeyCode.S) then vel = vel - f*50 end
        if U:IsKeyDown(Enum.KeyCode.A) then vel = vel - r*50 end
        if U:IsKeyDown(Enum.KeyCode.D) then vel = vel + r*50 end
        if U:IsKeyDown(Enum.KeyCode.Space) then vel = vel + u*50 end
        if U:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - u*50 end
        if S.flyVel then S.flyVel.Velocity = vel end
    end
end)

-- NOCLIP
R.Stepped:Connect(function()
    if S.noclip and P.Character then
        for _,v in pairs(P.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end
end)

-- INF JUMP
U.JumpRequest:Connect(function()
    if S.infJump and P.Character and P.Character:FindFirstChild("Humanoid") then
        P.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- RESPAWN RESET
P.CharacterAdded:Connect(function(c)
    c:WaitForChild("Humanoid").WalkSpeed = S.speed
    c:WaitForChild("Humanoid").JumpPower = S.jump
end)
