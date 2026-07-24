--[[
    Ryzen Hub — Ultimate Brookhaven Troll Script
    Рабочий GUI, мощные тролл-функции, кик игрока.
    Совместимость: Synapse X, Krnl, Script-Ware, Fluxus, Hydrogen
--]]

-- Инициализация
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

-- Настройки
local Settings = {
    ESP_Enabled = false,
    ESP_Tracers = false,
    Aimbot_Enabled = false,
    Player_Freeze = false,
    Fly_Enabled = false,
    Fly_Speed = 50,
    Noclip = false,
    LoopKill_Enabled = false,
    CrashLoop = false
}

-- Список игроков для GUI
local SelectedPlayer = nil

-- ========================
--  ФУНКЦИИ ТРОЛЛИНГА
-- ========================

-- Убить игрока (урон через Humanoid)
local function KillPlayer(plr)
    if plr and plr.Character then
        local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health > 0 then
            humanoid.Health = 0
        end
    end
end

-- Заморозить игрока
local function FreezePlayer(plr)
    if plr and plr.Character then
        local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 0
            humanoid.JumpPower = 0
        end
    end
end

-- Разморозить
local function ThawPlayer(plr)
    if plr and plr.Character then
        local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
            humanoid.JumpPower = 50
        end
    end
end

-- Телепорт к игроку
local function TeleportTo(plr)
    if plr and plr.Character and LocalPlayer.Character then
        local targetRoot = plr.Character:FindFirstChild("HumanoidRootPart")
        local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot and myRoot then
            myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 2, 0)
        end
    end
end

-- Привести игрока к себе
local function BringPlayer(plr)
    if plr and plr.Character and LocalPlayer.Character then
        local targetRoot = plr.Character:FindFirstChild("HumanoidRootPart")
        local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot and myRoot then
            targetRoot.CFrame = myRoot.CFrame * CFrame.new(0, 2, 0)
        end
    end
end

-- Отбросить игрока (флинг)
local function FlingPlayer(plr)
    if plr and plr.Character then
        local root = plr.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.Velocity = Vector3.new(math.random(-3000,3000), math.random(1000,5000), math.random(-3000,3000))
        end
    end
end

-- Краш клиента игрока (спам объектами)
local function CrashClient(plr)
    if plr then
        local playerGui = plr:FindFirstChild("PlayerGui")
        if playerGui then
            for i = 1, 100 do
                local sg = Instance.new("ScreenGui")
                sg.Parent = playerGui
                local f = Instance.new("Frame")
                f.Size = UDim2.new(0, 100, 0, 100)
                f.BackgroundColor3 = Color3.new(math.random(), math.random(), math.random())
                f.Parent = sg
            end
        end
        -- Звуковой спам
        local char = plr.Character
        if char and char:FindFirstChild("Head") then
            local sound = Instance.new("Sound")
            sound.SoundId = "rbxassetid://9120386436" -- громкий звук
            sound.Volume = 10
            sound.Parent = char.Head
            sound:Play()
        end
    end
end

-- КИК ИГРОКА (обходные методы)
local function KickPlayer(plr)
    if not plr or plr == LocalPlayer then return end
    
    -- Метод 1: поиск RemoteEvent / RemoteFunction для кика
    local success = false
    for _, remote in ipairs(ReplicatedStorage:GetDescendants()) do
        if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
            if remote.Name == "Kick" or remote.Name == "KickPlayer" or remote.Name == "RemovePlayer" then
                pcall(function()
                    if remote:IsA("RemoteEvent") then
                        remote:FireServer(plr)
                    else
                        remote:InvokeServer(plr)
                    end
                    success = true
                end)
                if success then break end
            end
        end
    end
    
    -- Метод 2: попытка прямого Kick (может сработать в некоторых эксплойтах)
    if not success then
        pcall(function()
            plr:Kick("Вы были изгнаны Ryzen Hub")
            success = true
        end)
    end
    
    -- Метод 3: краш клиента до такой степени, что сервер сам кикает
    if not success then
        task.spawn(function()
            for i = 1, 10 do
                CrashClient(plr)
                task.wait(0.2)
            end
        end)
    end
end

-- Кикнуть всех игроков
local function KickAll()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            KickPlayer(plr)
        end
    end
end

-- Лаг сервера (создание множества объектов)
local function LagServer()
    local parts = {}
    for i = 1, 150 do
        local p = Instance.new("Part")
        p.Size = Vector3.new(1, 1, 1)
        p.Position = Vector3.new(math.random(-50, 50), 10, math.random(-50, 50))
        p.Anchored = true
        p.Parent = Workspace
        table.insert(parts, p)
    end
    task.wait(5)
    for _, p in ipairs(parts) do
        p:Destroy()
    end
end

-- Флинг всех игроков
local function FlingAll()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            FlingPlayer(plr)
        end
    end
end

-- Ноклип для себя
local function ToggleNoclip()
    if Settings.Noclip then
        RunService.Stepped:Connect(function()
            if Settings.Noclip and LocalPlayer.Character then
                for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end
end

-- Полёт
local function ToggleFly()
    if Settings.Fly_Enabled then
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local root = char.HumanoidRootPart
        local bv = Instance.new("BodyVelocity")
        bv.Velocity = Vector3.new()
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Parent = root
        local bg = Instance.new("BodyGyro")
        bg.CFrame = root.CFrame
        bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bg.Parent = root
        
        local keys = {}
        UserInputService.InputBegan:Connect(function(input)
            if input.KeyCode == Enum.KeyCode.W then keys.w = true
            elseif input.KeyCode == Enum.KeyCode.S then keys.s = true
            elseif input.KeyCode == Enum.KeyCode.A then keys.a = true
            elseif input.KeyCode == Enum.KeyCode.D then keys.d = true
            elseif input.KeyCode == Enum.KeyCode.Space then keys.space = true
            elseif input.KeyCode == Enum.KeyCode.LeftShift then keys.shift = true
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.KeyCode == Enum.KeyCode.W then keys.w = false
            elseif input.KeyCode == Enum.KeyCode.S then keys.s = false
            elseif input.KeyCode == Enum.KeyCode.A then keys.a = false
            elseif input.KeyCode == Enum.KeyCode.D then keys.d = false
            elseif input.KeyCode == Enum.KeyCode.Space then keys.space = false
            elseif input.KeyCode == Enum.KeyCode.LeftShift then keys.shift = false
            end
        end)
        RunService.RenderStepped:Connect(function()
            if not Settings.Fly_Enabled then
                bv:Destroy()
                bg:Destroy()
                return
            end
            local vel = Vector3.new()
            if keys.w then vel += Camera.CFrame.LookVector * Settings.Fly_Speed end
            if keys.s then vel -= Camera.CFrame.LookVector * Settings.Fly_Speed end
            if keys.a then vel -= Camera.CFrame.RightVector * Settings.Fly_Speed end
            if keys.d then vel += Camera.CFrame.RightVector * Settings.Fly_Speed end
            if keys.space then vel += Vector3.new(0, Settings.Fly_Speed, 0) end
            if keys.shift then vel -= Vector3.new(0, Settings.Fly_Speed, 0) end
            bv.Velocity = vel
            bg.CFrame = Camera.CFrame
        end)
    end
end

-- ========================
--  GUI (Тёмный, кибер-стиль)
-- ========================
local function CreateGUI()
    local RyzenHub = Instance.new("ScreenGui")
    RyzenHub.Name = "RyzenHub"
    RyzenHub.Parent = CoreGui or LocalPlayer.PlayerGui
    RyzenHub.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    RyzenHub.ResetOnSpawn = false

    -- Главное окно
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 580, 0, 390)
    Main.Position = UDim2.new(0.5, -290, 0.5, -195)
    Main.BackgroundColor3 = Color3.fromRGB(15, 15, 18) -- #0F0F12
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Parent = RyzenHub

    -- Заголовок
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 36)
    TitleBar.BackgroundColor3 = Color3.fromRGB(26, 26, 30) -- #1A1A1E
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = Main

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(0, 120, 1, 0)
    Title.Position = UDim2.new(0, 10, 0, 0)
    Title.Text = "Ryzen Hub"
    Title.TextColor3 = Color3.fromRGB(170, 204, 255) -- #AACCFF
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 18
    Title.BackgroundTransparency = 1
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TitleBar

    -- Кнопка закрытия
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 28, 0, 28)
    CloseBtn.Position = UDim2.new(1, -36, 0, 4)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.new(1, 1, 1)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 16
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Parent = TitleBar
    CloseBtn.MouseButton1Click:Connect(function()
        RyzenHub:Destroy()
    end)

    -- Вкладки слева
    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(0, 120, 1, -36)
    TabBar.Position = UDim2.new(0, 0, 0, 36)
    TabBar.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    TabBar.BorderSizePixel = 0
    TabBar.Parent = Main

    local TabContent = Instance.new("Frame")
    TabContent.Size = UDim2.new(1, -120, 1, -36)
    TabContent.Position = UDim2.new(0, 120, 0, 36)
    TabContent.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
    TabContent.BorderSizePixel = 0
    TabContent.Parent = Main

    local Tabs = {}
    local currentTab = nil

    local function AddTab(name)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -16, 0, 32)
        btn.Position = UDim2.new(0, 8, 0, 8 + (#Tabs * 38))
        btn.Text = name
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 14
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Parent = TabBar

        local page = Instance.new("Frame")
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.Parent = TabContent

        local tab = { Button = btn, Page = page, Elements = {} }
        table.insert(Tabs, tab)

        btn.MouseButton1Click:Connect(function()
            if currentTab then
                currentTab.Page.Visible = false
                currentTab.Button.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
            end
            page.Visible = true
            btn.BackgroundColor3 = Color3.fromRGB(85, 102, 255) -- #5566FF
            currentTab = tab
        end)

        -- Активация первой вкладки
        if #Tabs == 1 then
            page.Visible = true
            btn.BackgroundColor3 = Color3.fromRGB(85, 102, 255)
            currentTab = tab
        end

        -- API для добавления элементов
        local function AddToggle(text, default, callback)
            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, -24, 0, 36)
            holder.Position = UDim2.new(0, 12, 0, #tab.Elements * 42 + 12)
            holder.BackgroundTransparency = 1
            holder.Parent = page

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -40, 1, 0)
            label.Text = text
            label.TextColor3 = Color3.fromRGB(200, 200, 200)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 14
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = holder

            local button = Instance.new("TextButton")
            button.Size = UDim2.new(0, 32, 0, 16)
            button.Position = UDim2.new(1, -32, 0.5, -8)
            button.Text = ""
            button.BackgroundColor3 = default and Color3.fromRGB(85, 102, 255) or Color3.fromRGB(70, 70, 70)
            button.BorderSizePixel = 0
            button.Parent = holder

            local active = default
            button.MouseButton1Click:Connect(function()
                active = not active
                button.BackgroundColor3 = active and Color3.fromRGB(85, 102, 255) or Color3.fromRGB(70, 70, 70)
                callback(active)
            end)

            table.insert(tab.Elements, holder)
        end

        local function AddButton(text, callback)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -24, 0, 32)
            btn.Position = UDim2.new(0, 12, 0, #tab.Elements * 42 + 12)
            btn.Text = text
            btn.BackgroundColor3 = Color3.fromRGB(85, 102, 255)
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 14
            btn.BorderSizePixel = 0
            btn.Parent = page
            btn.MouseButton1Click:Connect(callback)
            table.insert(tab.Elements, btn)
        end

        local function AddDropdown(text, items, default, callback)
            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, -24, 0, 36)
            holder.Position = UDim2.new(0, 12, 0, #tab.Elements * 42 + 12)
            holder.BackgroundTransparency = 1
            holder.Parent = page

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0, 80, 1, 0)
            label.Text = text
            label.TextColor3 = Color3.fromRGB(200, 200, 200)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 14
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = holder

            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0, 140, 1, 0)
            btn.Position = UDim2.new(0, 90, 0, 0)
            btn.Text = default or items[1]
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 14
            btn.BorderSizePixel = 0
            btn.Parent = holder

            local list = Instance.new("Frame")
            list.Size = UDim2.new(0, 140, 0, #items * 28)
            list.Position = UDim2.new(0, 90, 1, 4)
            list.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
            list.BorderSizePixel = 0
            list.Visible = false
            list.Parent = holder

            for i, item in ipairs(items) do
                local option = Instance.new("TextButton")
                option.Size = UDim2.new(1, 0, 0, 26)
                option.Position = UDim2.new(0, 0, 0, (i - 1) * 27)
                option.Text = item
                option.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
                option.TextColor3 = Color3.new(1, 1, 1)
                option.Font = Enum.Font.Gotham
                option.TextSize = 14
                option.BorderSizePixel = 0
                option.Parent = list
                option.MouseButton1Click:Connect(function()
                    btn.Text = item
                    list.Visible = false
                    callback(item)
                end)
            end

            btn.MouseButton1Click:Connect(function()
                list.Visible = not list.Visible
            end)

            table.insert(tab.Elements, holder)
        end

        return {
            AddToggle = AddToggle,
            AddButton = AddButton,
            AddDropdown = AddDropdown,
        }
    end

        -- =========== ВКЛАДКИ ===========
    local PlayerTab = AddTab("Player")
    local TrollTab = AddTab("Troll")
    local ServerTab = AddTab("Server")
    local EspTab = AddTab("ESP")
    local TeleTab = AddTab("Teleport")

    -- Player Tab
    local playerList = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(playerList, plr.Name)
        end
    end
    PlayerTab.AddDropdown("Target", playerList, playerList[1] or "None", function(name)
        SelectedPlayer = Players:FindFirstChild(name)
    end)

    PlayerTab.AddButton("Kill", function()
        KillPlayer(SelectedPlayer)
    end)
    PlayerTab.AddButton("Freeze", function()
        FreezePlayer(SelectedPlayer)
    end)
    PlayerTab.AddButton("Thaw", function()
        ThawPlayer(SelectedPlayer)
    end)
    PlayerTab.AddToggle("Loop Kill", false, function(val)
        Settings.LoopKill_Enabled = val
        if val and SelectedPlayer then
            task.spawn(function()
                while Settings.LoopKill_Enabled and SelectedPlayer and SelectedPlayer.Parent do
                    KillPlayer(SelectedPlayer)
                    task.wait(0.3)
                end
            end)
        end
    end)
    PlayerTab.AddButton("Crash", function()
        CrashClient(SelectedPlayer)
    end)
    PlayerTab.AddButton("KICK", function()
        KickPlayer(SelectedPlayer)
    end)
    PlayerTab.AddButton("Bring", function()
        BringPlayer(SelectedPlayer)
    end)
    PlayerTab.AddButton("Teleport To", function()
        TeleportTo(SelectedPlayer)
    end)

    -- Troll Tab
    TrollTab.AddButton("Fling All", FlingAll)
    TrollTab.AddToggle("Noclip", false, function(val)
        Settings.Noclip = val
        if val then ToggleNoclip() end
    end)
    TrollTab.AddToggle("Fly", false, function(val)
        Settings.Fly_Enabled = val
        if val then ToggleFly() end
    end)
    TrollTab.AddButton("God Mode", function()
        local char = LocalPlayer.Character
        if char then
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid:GetPropertyChangedSignal("Health"):Connect(function()
                    if humanoid.Health < humanoid.MaxHealth then
                        humanoid.Health = humanoid.MaxHealth
                    end
                end)
            end
        end
    end)
    TrollTab.AddButton("Spin All", function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local root = plr.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    root.AngularVelocity = Vector3.new(0, 50, 0)
                end
            end
        end
    end)

    -- Server Tab
    ServerTab.AddButton("Lag Server", LagServer)
    ServerTab.AddButton("Kick All", KickAll)
    ServerTab.AddButton("Crash Server", function()
        -- Спамим событиями, если найдём
        local remotes = ReplicatedStorage:GetDescendants()
        for _, r in ipairs(remotes) do
            if r:IsA("RemoteEvent") then
                for i = 1, 50 do
                    r:FireServer()
                end
            end
        end
    end)

    -- ESP Tab
    local espObjects = {}
    local function EnableESP()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if not espObjects[plr] then
                    local hl = Instance.new("Highlight")
                    hl.FillTransparency = 1
                    hl.OutlineColor = Color3.new(1, 1, 1)
                    hl.Adornee = plr.Character
                    hl.Parent = plr.Character
                    espObjects[plr] = hl
                end
            end
        end
    end
    local function DisableESP()
        for _, hl in pairs(espObjects) do
            hl:Destroy()
        end
        table.clear(espObjects)
    end

    EspTab.AddToggle("Enable ESP", false, function(val)
        Settings.ESP_Enabled = val
        if val then
            EnableESP()
        else
            DisableESP()
        end
    end)
    EspTab.AddToggle("Tracers", false, function(val)
        Settings.ESP_Tracers = val
        if val then
            -- tracer line через Beam, можно добавить
        end
    end)

    -- Teleport Tab
    TeleTab.AddButton("To Spawn", function()
        local spawn = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChild("Spawn")
        if spawn and LocalPlayer.Character then
            LocalPlayer.Character.HumanoidRootPart.CFrame = spawn.CFrame + Vector3.new(0, 3, 0)
        end
    end)

    -- Drag окна
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
        end
    end)
    TitleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    TitleBar.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Запуск
CreateGUI()
print("Ryzen Hub успешно запущен!")
```
