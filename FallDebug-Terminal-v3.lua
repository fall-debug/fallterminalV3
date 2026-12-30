--[[
    ====================================================================
    FALL-DEBUG TERMINAL v3.0 — CRIMSON GOLD EDITION
    Author  : fall-debug
    Platform: Roblox Mobile & PC (100% Keyless)
    Prefix  : / (Bisa via Command Bar UI maupun Chat Roblox)
    ====================================================================
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Bersihkan UI lama jika script dijalankan ulang
local guiParent = pcall(function() return CoreGui.Name end) and CoreGui or LocalPlayer:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("FallDebugTerminalV3") then
    guiParent.FallDebugTerminalV3:Destroy()
end

-- Palet Warna Crimson Gold
local THEME = {
    BgDark      = Color3.fromRGB(16, 8, 11),
    BgPanel     = Color3.fromRGB(26, 12, 17),
    BgCard      = Color3.fromRGB(38, 16, 23),
    Crimson     = Color3.fromRGB(168, 24, 48),
    CrimsonDark = Color3.fromRGB(110, 14, 30),
    Gold        = Color3.fromRGB(245, 197, 66),
    GoldDim     = Color3.fromRGB(184, 142, 38),
    TextMain    = Color3.fromRGB(250, 244, 235),
    TextMuted   = Color3.fromRGB(185, 165, 160),
    Success     = Color3.fromRGB(95, 225, 145),
    Warning     = Color3.fromRGB(255, 185, 70),
    Danger      = Color3.fromRGB(255, 85, 95)
}

-- State Fitur
local State = {
    AntiFling = false,
    AntiVoid  = false,
    AntiSit   = false,
    Noclip    = false,
    Fly       = false,
    ESP       = false,
    FlySpeed  = 55,
    OrbitTarget = nil,
    LastSafeCFrame = nil
}

-- Helper Fungsi Karakter
local function getChar()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

local function findPlayer(query)
    if not query or query == "" then return nil end
    query = query:lower()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if plr.Name:lower():sub(1, #query) == query or plr.DisplayName:lower():sub(1, #query) == query then
                return plr
            end
        end
    end
    return nil
end

-- ====================================================================
-- PEMBUATAN UI CRIMSON GOLD
-- ====================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FallDebugTerminalV3"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

-- Floating Toggle Button (Draggable untuk Mobile)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "FloatingToggle"
ToggleBtn.Size = UDim2.new(0, 52, 0, 52)
ToggleBtn.Position = UDim2.new(0, 16, 0.35, 0)
ToggleBtn.BackgroundColor3 = THEME.BgDark
ToggleBtn.Text = "FD\nv3"
ToggleBtn.Font = Enum.Font.GothamBlack
ToggleBtn.TextSize = 14
ToggleBtn.TextColor3 = THEME.Gold
ToggleBtn.AutoButtonColor = true
ToggleBtn.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(1, 0)
ToggleCorner.Parent = ToggleBtn

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = THEME.Gold
ToggleStroke.Thickness = 2
ToggleStroke.Parent = ToggleBtn

-- Main Terminal Window
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainTerminal"
MainFrame.Size = UDim2.new(0, 410, 0, 295)
MainFrame.Position = UDim2.new(0.5, -205, 0.5, -147)
MainFrame.BackgroundColor3 = THEME.BgDark
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = THEME.GoldDim
MainStroke.Thickness = 1.8
MainStroke.Parent = MainFrame

-- Fungsi Drag Universal (Support Touch Mobile & Mouse PC)
local function makeDraggable(dragHandle, targetFrame)
    local dragging, dragInput, dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            targetFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(ToggleBtn, ToggleBtn)

-- Header Bar
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = THEME.CrimsonDark
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local HeaderFix = Instance.new("Frame")
HeaderFix.Size = UDim2.new(1, 0, 0, 12)
HeaderFix.Position = UDim2.new(0, 0, 1, -12)
HeaderFix.BackgroundColor3 = THEME.CrimsonDark
HeaderFix.BorderSizePixel = 0
HeaderFix.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -80, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "⚡ FALL-DEBUG TERMINAL v3  |  CRIMSON GOLD"
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 12
TitleLabel.TextColor3 = THEME.Gold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 24)
MinBtn.Position = UDim2.new(1, -66, 0.5, -12)
MinBtn.BackgroundColor3 = THEME.BgDark
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 12
MinBtn.TextColor3 = THEME.Gold
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 24)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -12)
CloseBtn.BackgroundColor3 = THEME.Crimson
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = THEME.TextMain
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

makeDraggable(Header, MainFrame)

-- Quick Macro Horizontal Bar
local MacroScroll = Instance.new("ScrollingFrame")
MacroScroll.Size = UDim2.new(1, -16, 0, 34)
MacroScroll.Position = UDim2.new(0, 8, 0, 44)
MacroScroll.BackgroundColor3 = THEME.BgPanel
MacroScroll.BorderSizePixel = 0
MacroScroll.ScrollBarThickness = 2
MacroScroll.ScrollBarImageColor3 = THEME.Gold
MacroScroll.CanvasSize = UDim2.new(0, 760, 0, 0)
MacroScroll.Parent = MainFrame
Instance.new("UICorner", MacroScroll).CornerRadius = UDim.new(0, 8)

local MacroLayout = Instance.new("UIListLayout")
MacroLayout.FillDirection = Enum.FillDirection.Horizontal
MacroLayout.VerticalAlignment = Enum.VerticalAlignment.Center
MacroLayout.Padding = UDim.new(0, 6)
MacroLayout.Parent = MacroScroll

local MacroPad = Instance.new("UIPadding")
MacroPad.PaddingLeft = UDim.new(0, 6)
MacroPad.PaddingRight = UDim.new(0, 6)
MacroPad.Parent = MacroScroll

-- Console Output Log Area
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Size = UDim2.new(1, -16, 1, -130)
LogScroll.Position = UDim2.new(0, 8, 0, 84)
LogScroll.BackgroundColor3 = THEME.BgPanel
LogScroll.BorderSizePixel = 0
LogScroll.ScrollBarThickness = 3
LogScroll.ScrollBarImageColor3 = THEME.GoldDim
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.Parent = MainFrame
Instance.new("UICorner", LogScroll).CornerRadius = UDim.new(0, 8)

local LogStroke = Instance.new("UIStroke")
LogStroke.Color = Color3.fromRGB(65, 25, 35)
LogStroke.Thickness = 1
LogStroke.Parent = LogScroll

local LogLayout = Instance.new("UIListLayout")
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder
LogLayout.Padding = UDim.new(0, 4)
LogLayout.Parent = LogScroll

local LogPad = Instance.new("UIPadding")
LogPad.PaddingTop = UDim.new(0, 6)
LogPad.PaddingBottom = UDim.new(0, 6)
LogPad.PaddingLeft = UDim.new(0, 8)
LogPad.PaddingRight = UDim.new(0, 8)
LogPad.Parent = LogScroll

-- Command Input Bar
local InputFrame = Instance.new("Frame")
InputFrame.Size = UDim2.new(1, -16, 0, 34)
InputFrame.Position = UDim2.new(0, 8, 1, -40)
InputFrame.BackgroundColor3 = THEME.BgCard
InputFrame.BorderSizePixel = 0
InputFrame.Parent = MainFrame
Instance.new("UICorner", InputFrame).CornerRadius = UDim.new(0, 8)

local InputStroke = Instance.new("UIStroke")
InputStroke.Color = THEME.GoldDim
InputStroke.Thickness = 1.2
InputStroke.Parent = InputFrame

local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -76, 1, 0)
CmdBox.Position = UDim2.new(0, 10, 0, 0)
CmdBox.BackgroundTransparency = 1
CmdBox.PlaceholderText = "Ketik /help atau klik tombol di atas..."
CmdBox.PlaceholderColor3 = THEME.TextMuted
CmdBox.Text = ""
CmdBox.Font = Enum.Font.Code
CmdBox.TextSize = 13
CmdBox.TextColor3 = THEME.TextMain
CmdBox.TextXAlignment = Enum.TextXAlignment.Left
CmdBox.ClearTextOnFocus = false
CmdBox.Parent = InputFrame

local RunBtn = Instance.new("TextButton")
RunBtn.Size = UDim2.new(0, 62, 0, 26)
RunBtn.Position = UDim2.new(1, -66, 0.5, -13)
RunBtn.BackgroundColor3 = THEME.Gold
RunBtn.Text = "RUN"
RunBtn.Font = Enum.Font.GothamBlack
RunBtn.TextSize = 12
RunBtn.TextColor3 = THEME.BgDark
RunBtn.Parent = InputFrame
Instance.new("UICorner", RunBtn).CornerRadius = UDim.new(0, 6)

-- Fungsi Print ke Terminal
local logCount = 0
local function addLog(msg, color)
    logCount += 1
    local lbl = Instance.new("TextLabel")
    lbl.LayoutOrder = logCount
    lbl.Size = UDim2.new(1, 0, 0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundTransparency = 1
    lbl.Text = "> " .. msg
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 12
    lbl.TextColor3 = color or THEME.TextMain
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = LogScroll

    task.defer(function()
        LogScroll.CanvasPosition = Vector2.new(0, LogScroll.AbsoluteCanvasSize.Y)
    end)
end

-- ====================================================================
-- LOGIKA FITUR UTAMA (PROTECTION, MOVEMENT, UTILITY)
-- ====================================================================

-- 1. Loop Utama (Anti-Fling V3, Anti-Void, Anti-Sit, Noclip, Orbit)
RunService.Heartbeat:Connect(function()
    local char, hum, root = getChar()
    if not char or not hum or not root then return end

    -- Simpan posisi aman jika di darat & kecepatan normal
    if hum.FloorMaterial ~= Enum.Material.Air and root.AssemblyLinearVelocity.Magnitude < 65 then
        State.LastSafeCFrame = root.CFrame
    end

    -- Anti-Fling V3: Meredam dorongan ekstrem dari flinger
    if State.AntiFling then
        if root.AssemblyLinearVelocity.Magnitude > 95 and not State.Fly then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if State.LastSafeCFrame then
                root.CFrame = State.LastSafeCFrame
            end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end
    end

    -- Anti-Void
    if State.AntiVoid and root.Position.Y < -60 then
        root.AssemblyLinearVelocity = Vector3.zero
        if State.LastSafeCFrame then
            root.CFrame = State.LastSafeCFrame + Vector3.new(0, 4, 0)
        else
            root.CFrame = CFrame.new(0, 50, 0)
        end
        addLog("[Anti-Void] Diselamatkan dari jurang!", THEME.Gold)
    end

    -- Anti-Sit
    if State.AntiSit and hum.Sit then
        hum.Sit = false
    end

    -- Orbit Target
    if State.OrbitTarget and State.OrbitTarget.Character then
        local tRoot = State.OrbitTarget.Character:FindFirstChild("HumanoidRootPart")
        if tRoot then
            local angle = tick() * 4
            local offset = Vector3.new(math.cos(angle) * 6, 1.5, math.sin(angle) * 6)
            root.CFrame = CFrame.new(tRoot.Position + offset, tRoot.Position)
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end
end)

RunService.Stepped:Connect(function()
    if State.Noclip then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- 2. Sistem Fly Ramah Mobile
local flyBG, flyBV
local function toggleFly(forceState)
    if forceState ~= nil then State.Fly = forceState else State.Fly = not State.Fly end
    local char, hum, root = getChar()

    if State.Fly and root and hum then
        hum.PlatformStand = true
        flyBG = Instance.new("BodyGyro")
        flyBG.P = 9e4
        flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        flyBG.CFrame = root.CFrame
        flyBG.Parent = root

        flyBV = Instance.new("BodyVelocity")
        flyBV.Velocity = Vector3.zero
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Parent = root

        task.spawn(function()
            while State.Fly and root and root.Parent do
                local moveDir = hum.MoveDirection
                local camCF = Camera.CFrame
                if moveDir.Magnitude > 0 then
                    local forward = camCF.LookVector
                    local right = camCF.RightVector
                    local flatForward = Vector3.new(forward.X, 0, forward.Z).Unit
                    local flatRight = Vector3.new(right.X, 0, right.Z).Unit
                    local fAmt = moveDir:Dot(flatForward)
                    local rAmt = moveDir:Dot(flatRight)
                    flyBV.Velocity = (camCF.LookVector * fAmt + camCF.RightVector * rAmt) * State.FlySpeed
                else
                    flyBV.Velocity = Vector3.zero
                end
                flyBG.CFrame = camCF
                RunService.RenderStepped:Wait()
            end
        end)
        addLog("Fly AKTIF (Gunakan analog jalan untuk terbang).", THEME.Success)
    else
        State.Fly = false
        if flyBG then flyBG:Destroy() flyBG = nil end
        if flyBV then flyBV:Destroy() flyBV = nil end
        if hum then hum.PlatformStand = false end
        addLog("Fly NONAKTIF.", THEME.Warning)
    end
end

-- 3. Sistem ESP Crimson Gold
local function clearESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and plr.Character:FindFirstChild("FD_GoldESP") then
            plr.Character.FD_GoldESP:Destroy()
        end
    end
end

local function applyESP(plr)
    if plr == LocalPlayer or not State.ESP then return end
    local function addHighlight(char)
        if not State.ESP or not char then return end
        if char:FindFirstChild("FD_GoldESP") then char.FD_GoldESP:Destroy() end
        local hl = Instance.new("Highlight")
        hl.Name = "FD_GoldESP"
        hl.FillColor = THEME.Crimson
        hl.OutlineColor = THEME.Gold
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0
        hl.Parent = char
    end
    if plr.Character then addHighlight(plr.Character) end
    plr.CharacterAdded:Connect(addHighlight)
end

-- 4. FPS Booster Mobile
local function runFPSBoost()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
            obj.Reflectance = 0
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            obj.Transparency = 1
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
            obj.Enabled = false
        end
    end
    addLog("FPS Booster diterapkan! Efek berat & bayangan dimatikan.", THEME.Gold)
end

-- ====================================================================
-- COMMAND PROCESSOR
-- ====================================================================
local function executeCommand(rawText)
    if not rawText or rawText:match("^%s*$") then return end
    local clean = rawText:gsub("^/", "")
    local args = {}
    for word in clean:gmatch("%S+") do
        table.insert(args, word)
    end
    if #args == 0 then return end

    local cmd = args[1]:lower()
    local arg1 = args[2]

    if cmd == "help" then
        addLog("=== DAFTAR PERINTAH CRIMSON GOLD v3 ===", THEME.Gold)
        addLog("/protect | /antivoid | /antisit | /allguard", THEME.TextMain)
        addLog("/fly | /noclip | /speed [angka] | /jump [angka]", THEME.TextMain)
        addLog("/esp | /goto [nama] | /view [nama] | /unview", THEME.TextMain)
        addLog("/orbit [nama] | /unorbit | /fpsboost | /rejoin | /clear", THEME.TextMain)

    elseif cmd == "protect" or cmd == "antifling" then
        State.AntiFling = not State.AntiFling
        addLog("Anti-Fling V3: " .. (State.AntiFling and "AKTIF" or "NONAKTIF"), State.AntiFling and THEME.Success or THEME.Warning)

    elseif cmd == "antivoid" then
        State.AntiVoid = not State.AntiVoid
        addLog("Anti-Void Guard: " .. (State.AntiVoid and "AKTIF" or "NONAKTIF"), State.AntiVoid and THEME.Success or THEME.Warning)

    elseif cmd == "antisit" then
        State.AntiSit = not State.AntiSit
        addLog("Anti-Sit Guard: " .. (State.AntiSit and "AKTIF" or "NONAKTIF"), State.AntiSit and THEME.Success or THEME.Warning)

    elseif cmd == "allguard" then
        State.AntiFling = true
        State.AntiVoid = true
        State.AntiSit = true
        addLog("ALL GUARD AKTIF (Anti-Fling + Anti-Void + Anti-Sit)!", THEME.Gold)

    elseif cmd == "fly" then
        toggleFly()

    elseif cmd == "noclip" then
        State.Noclip = not State.Noclip
        addLog("Noclip: " .. (State.Noclip and "AKTIF" or "NONAKTIF"), State.Noclip and THEME.Success or THEME.Warning)

    elseif cmd == "speed" or cmd == "ws" then
        local val = tonumber(arg1) or 50
        local _, hum = getChar()
        if hum then
            hum.WalkSpeed = val
            addLog("WalkSpeed diatur ke: " .. val, THEME.Success)
        end

    elseif cmd == "jump" or cmd == "jp" then
        local val = tonumber(arg1) or 90
        local _, hum = getChar()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = val
            addLog("JumpPower diatur ke: " .. val, THEME.Success)
        end

    elseif cmd == "esp" then
        State.ESP = not State.ESP
        if State.ESP then
            for _, p in ipairs(Players:GetPlayers()) do applyESP(p) end
            addLog("Crimson Gold ESP: AKTIF", THEME.Success)
        else
            clearESP()
            addLog("Crimson Gold ESP: NONAKTIF", THEME.Warning)
        end

    elseif cmd == "goto" or cmd == "tp" then
        local target = findPlayer(arg1)
        local _, _, root = getChar()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and root then
            root.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 2, 3)
            addLog("Teleport ke " .. target.DisplayName, THEME.Success)
        else
            addLog("Pemain tidak ditemukan. Contoh: /goto budi", THEME.Danger)
        end

    elseif cmd == "view" or cmd == "spectate" then
        local target = findPlayer(arg1)
        if target and target.Character and target.Character:FindFirstChildOfClass("Humanoid") then
            Camera.CameraSubject = target.Character:FindFirstChildOfClass("Humanoid")
            addLog("Memantau kamera: " .. target.DisplayName .. " (/unview untuk kembali)", THEME.Gold)
        else
            addLog("Pemain tidak ditemukan.", THEME.Danger)
        end

    elseif cmd == "unview" then
        local _, hum = getChar()
        if hum then Camera.CameraSubject = hum end
        addLog("Kamera kembali ke karakter sendiri.", THEME.Success)

    elseif cmd == "orbit" then
        local target = findPlayer(arg1)
        if target then
            State.OrbitTarget = target
            addLog("Mengorbit " .. target.DisplayName .. " (/unorbit untuk stop)", THEME.Gold)
        else
            addLog("Pemain tidak ditemukan.", THEME.Danger)
        end

    elseif cmd == "unorbit" then
        State.OrbitTarget = nil
        addLog("Orbit dihentikan.", THEME.Warning)

    elseif cmd == "fpsboost" then
        runFPSBoost()

    elseif cmd == "rejoin" then
        addLog("Menghubungkan ulang ke server...", THEME.Gold)
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)

    elseif cmd == "clear" then
        for _, child in ipairs(LogScroll:GetChildren()) do
            if child:IsA("TextLabel") then child:Destroy() end
        end
        addLog("Terminal dibersihkan.", THEME.Gold)

    else
        addLog("Perintah '" .. cmd .. "' tidak dikenal. Ketik /help", THEME.Danger)
    end
end

-- Tombol Quick Macro di Atas Terminal
local macros = {
    { Label = "🛡️ AllGuard", Cmd = "/allguard" },
    { Label = "🦅 Fly",      Cmd = "/fly" },
    { Label = "👻 Noclip",   Cmd = "/noclip" },
    { Label = "⚡ Speed 60", Cmd = "/speed 60" },
    { Label = "👁️ ESP",      Cmd = "/esp" },
    { Label = "🚀 FPS+",     Cmd = "/fpsboost" },
    { Label = "🔄 Rejoin",   Cmd = "/rejoin" },
    { Label = "🧹 Clear",    Cmd = "/clear" }
}

for _, item in ipairs(macros) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 88, 0, 24)
    btn.BackgroundColor3 = THEME.BgCard
    btn.Text = item.Label
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = THEME.Gold
    btn.Parent = MacroScroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local st = Instance.new("UIStroke")
    st.Color = THEME.Crimson
    st.Thickness = 1
    st.Parent = btn

    btn.MouseButton1Click:Connect(function()
        executeCommand(item.Cmd)
    end)
end

-- Event Input UI & Chat
RunBtn.MouseButton1Click:Connect(function()
    local text = CmdBox.Text
    CmdBox.Text = ""
    executeCommand(text)
end)

CmdBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local text = CmdBox.Text
        CmdBox.Text = ""
        executeCommand(text)
    end
end)

LocalPlayer.Chatted:Connect(function(msg)
    if msg:sub(1, 1) == "/" then
        executeCommand(msg)
    end
end)

Players.PlayerAdded:Connect(function(plr)
    if State.ESP then applyESP(plr) end
end)

-- Event Minimize & Close
ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

CloseBtn.MouseButton1Click:Connect(function()
    toggleFly(false)
    State.OrbitTarget = nil
    clearESP()
    ScreenGui:Destroy()
end)

-- Pesan Awal
addLog("FallDebug Terminal v3 [Crimson Gold] berhasil dimuat!", THEME.Gold)
addLog("Ketik /help atau tekan tombol Quick Macro di atas.", THEME.TextMuted)
