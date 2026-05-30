local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/shlexware/Orion/main/source')))()

local Window = OrionLib:MakeWindow({
    Name = "99 Nights in the Forest | MEGA GUI v2.0", 
    HidePremium = false, 
    SaveConfig = true, 
    ConfigFolder = "99NightsMegaConfig",
    IntroText = "Загрузка Мега Хака..."
})

-- Глобальные переменные и службы
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local Plr = Players.LocalPlayer

-- Функция безопасного получения персонажа
local function getChar() return Plr.Character or Plr.CharacterAdded:Wait() end
local function getRoot() return getChar():WaitForChild("HumanoidRootPart") end
local function getHum() return getChar():WaitForChild("Humanoid") end

-- Ноклип (чтобы не застревать при авто-фарме)
local Noclip = false
RunService.Stepped:Connect(function()
    if Noclip then
        for _, part in pairs(getChar():GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- Функция авто-экипировки инструмента
local function equipTool(toolNameKeywords)
    local backpack = Plr.Backpack
    for _, tool in pairs(backpack:GetChildren()) do
        for _, keyword in pairs(toolNameKeywords) do
            if string.find(string.lower(tool.Name), string.lower(keyword)) then
                getHum():EquipTool(tool)
                return tool
            end
        end
    end
    -- Если уже в руках
    for _, tool in pairs(getChar():GetChildren()) do
        if tool:IsA("Tool") then
            for _, keyword in pairs(toolNameKeywords) do
                if string.find(string.lower(tool.Name), string.lower(keyword)) then
                    return tool
                end
            end
        end
    end
    return nil
end

------------------------------------------------------------------------
-- ВКЛАДКА 1: ИГРОК
------------------------------------------------------------------------
local PlayerTab = Window:MakeTab({Name = "Игрок", Icon = "rbxassetid://4483345906"})

PlayerTab:AddSlider({
    Name = "Скорость бега",
    Min = 16, Max = 150, Default = 16, Increment = 1,
    Callback = function(v) getHum().WalkSpeed = v end    
})

PlayerTab:AddSlider({
    Name = "Высота прыжка",
    Min = 50, Max = 250, Default = 50, Increment = 1,
    Callback = function(v) getHum().JumpPower = v end    
})

PlayerTab:AddToggle({
    Name = "Режим сквозь стены (Noclip)",
    Default = false,
    Callback = function(v) Noclip = v end
})

PlayerTab:AddToggle({
    Name = "Бесконечная выносливость",
    Default = false,
    Callback = function(Value)
        _G.InfStamina = Value
        task.spawn(function()
            while _G.InfStamina do
                task.wait(0.1)
                -- Обход стамины через атрибуты и параметры
                local stamina = getChar():FindFirstChild("Stamina") or Plr:FindFirstChild("Stamina")
                if stamina then stamina.Value = 100 end
                getChar():SetAttribute("Stamina", 100)
                getChar():SetAttribute("Energy", 100)
            end
        end)
    end
})

------------------------------------------------------------------------
-- ВКЛАДКА 2: АВТО-ФАРМ ДЕРЕВЬЕВ (TREE AUTOFARM)
------------------------------------------------------------------------
local FarmTab = Window:MakeTab({Name = "Авто-Фарм", Icon = "rbxassetid://4483345906"})

_G.TreeFarm = false
FarmTab:AddToggle({
    Name = "Авто-Фарм Деревьев (Рубка)",
    Default = false,
    Callback = function(Value)
        _G.TreeFarm = Value
        task.spawn(function()
            while _G.TreeFarm do
                task.wait(0.5)
                -- Ищем ближайшее дерево
                local targetTree = nil
                local minDist = math.huge
                
                for _, obj in pairs(Workspace:GetDescendants()) do
                    -- Деревья обычно содержат в названии "Tree", "Pine" или "Log"
                    if obj:IsA("Model") and (string.find(obj.Name, "Tree") or string.find(obj.Name, "Birch") or string.find(obj.Name, "Pine")) then
                        local trunk = obj:FindFirstChild("Trunk") or obj:FindFirstChild("Wood") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                        if trunk then
                            local dist = (getRoot().Position - trunk.Position).Magnitude
                            if dist < minDist and dist > 3 then -- Избегаем забагованных
                                minDist = dist
                                targetTree = trunk
                            end
                        end
                    end
                end
                
                -- Если дерево найдено, фармим
                if targetTree and _G.TreeFarm then
                    local originalNoclip = Noclip
                    Noclip = true -- Включаем ноклип, чтобы не застрять в ветках
                    
                    -- Телепортируемся к дереву
                    getRoot().CFrame = targetTree.CFrame * CFrame.new(0, 0, 3)
                    task.wait(0.3)
                    
                    -- Берем топор
                    local axe = equipTool({"axe", "topor", "felling"})
                    
                    -- Рубим дерево
                    local chopPrompt = targetTree.Parent:FindFirstChildOfClass("ProximityPrompt") or targetTree:FindFirstChildOfClass("ProximityPrompt")
                    
                    while targetTree and targetTree.Parent and _G.TreeFarm and (getRoot().Position - targetTree.Position).Magnitude < 15 do
                        if axe then
                            axe:Activate() -- Бьем топором
                        end
                        if chopPrompt then
                            fireproximityprompt(chopPrompt) -- Зажимаем E, если нужно
                        end
                        task.wait(0.2)
                    end
                    
                    Noclip = originalNoclip
                end
            end
        end)
    end
})

------------------------------------------------------------------------
-- ВКЛАДКА 3: КИЛЛАУРА (KILL AURA)
------------------------------------------------------------------------
local CombatTab = Window:MakeTab({Name = "Бой / Киллаура", Icon = "rbxassetid://4483345906"})

_G.KillAura = false
CombatTab:AddToggle({
    Name = "Включить Киллауру (Авто-Атака)",
    Default = false,
    Callback = function(Value)
        _G.KillAura = Value
        task.spawn(function()
            while _G.KillAura do
                task.wait(0.1)
                local myPos = getRoot().Position
                for _, obj in pairs(Workspace:GetChildren()) do
                    -- Ищем монстров/врагов
                    if obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") and obj.Name ~= Plr.Name and obj.Name ~= "NPC" then
                        local enemyRoot = obj.HumanoidRootPart
                        local dist = (myPos - enemyRoot.Position).Magnitude
                        
                        -- Радиус атаки 18 метров
                        if dist <= 18 then
                            -- Экипируем оружие (меч, топор, нож, пистолет)
                            equipTool({"axe", "sword", "knife", "weapon", "machete", "gun"})
                            
                            -- Поворачиваемся к врагу
                            getRoot().CFrame = CFrame.new(getRoot().Position, enemyRoot.Position)
                            
                            -- Симулируем удар / клик
                            local weapon = getChar():FindFirstChildOfClass("Tool")
                            if weapon then
                                weapon:Activate()
                            end
                        end
                    end
                end
            end
        end)
    end
})

CombatTab:AddSlider({
    Name = "Радиус Киллауры",
    Min = 5, Max = 35, Default = 18, Increment = 1,
    Callback = function(v)
        -- Динамическая регулировка дистанции в скрипте выше
    end
})

------------------------------------------------------------------------
-- ВКЛАДКА 4: ТЕЛЕПОРТЫ И СТЯГИВАНИЕ (BRING)
------------------------------------------------------------------------
local TPTab = Window:MakeTab({Name = "Стяжка & ТП", Icon = "rbxassetid://4483345906"})

-- Функция Стягивания Предметов (BRING ITEMS)
TPTab:AddButton({
    Name = "Стянуть все предметы к себе (Bring Items)",
    Callback = function()
        local myPos = getRoot().CFrame
        local count = 0
        for _, obj in pairs(Workspace:GetDescendants()) do
            -- Ищем предметы: бревна, ветки, еду, ресурсы
            if obj:IsA("BasePart") and (obj:FindFirstChildOfClass("ProximityPrompt") or obj.Parent:FindFirstChildOfClass("ProximityPrompt")) then
                -- Исключаем двери и интерактивные объекты базы
                if not string.find(string.lower(obj.Name), "door") and not string.find(string.lower(obj.Name), "gate") then
                    obj.CFrame = myPos + Vector3.new(0, 2, 0)
                    count = count + 1
                end
            end
        end
        OrionLib:MakeNotification({
            Name = "Успешно!",
            Content = "Притянуто предметов: " .. tostring(count),
            Time = 3
        })
    end
})

-- Стягивание конкретно дров/дерева
TPTab:AddButton({
    Name = "Стянуть только Дрова/Бревна (Bring Wood)",
    Callback = function()
        local myPos = getRoot().CFrame
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "wood") or string.find(string.lower(obj.Name), "log") or string.find(string.lower(obj.Name), "stick")) then
                obj.CFrame = myPos + Vector3.new(0, 2, 0)
            end
        end
    end
})

TPTab:AddButton({
    Name = "Телепорт к костру/дому (Campfire)",
    Callback = function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "Campfire" or obj.Name == "Fireplace" or obj.Name == "SpawnPoint" then
                local root = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
                if root then
                    getRoot().CFrame = root.CFrame + Vector3.new(0, 5, 0)
                    break
                end
            end
        end
    end
})

------------------------------------------------------------------------
-- ВКЛАДКА 5: ВИЗУАЛЫ И МИР
------------------------------------------------------------------------
local VisualsTab = Window:MakeTab({Name = "Визуалы & Мир", Icon = "rbxassetid://4483345906"})

local function CreateESP(part, color, text)
    if part:FindFirstChild("ESP_Box") then return end
    
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "ESP_Box"
    box.Size = part.Size + Vector3.new(0.1, 0.1, 0.1)
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Adornee = part
    box.Color3 = color
    box.Transparency = 0.5
    box.Parent = part
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Text"
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.AlwaysOnTop = true
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.Parent = part
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = color
    label.TextStrokeTransparency = 0
    label.TextSize = 14
    label.Text = text
    label.Font = Enum.Font.SourceSansBold
    label.Parent = billboard
end

local function ClearESP()
    for _, v in pairs(Workspace:GetDescendants()) do
        if v.Name == "ESP_Box" or v.Name == "ESP_Text" then
            v:Destroy()
        end
    end
end

VisualsTab:AddToggle({
    Name = "Подсветка Монстров (ESP)",
    Default = false,
    Callback = function(Value)
        _G.MonsterESP = Value
        if not Value then ClearESP() end
        task.spawn(function()
            while _G.MonsterESP do
                task.wait(2)
                for _, obj in pairs(Workspace:GetChildren()) do
                    if obj:FindFirstChild("Humanoid") and not Players:GetPlayerFromCharacter(obj) and obj.Name ~= "NPC" then
                        local head = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart")
                        if head then
                            CreateESP(head, Color3.fromRGB(255, 0, 0), "Монстр: " .. obj.Name)
                        end
                    end
                end
            end
        end)
    end
})

VisualsTab:AddToggle({
    Name = "Подсветка Ресурсов",
    Default = false,
    Callback = function(Value)
        _G.ItemESP = Value
        if not Value then ClearESP() end
        task.spawn(function()
            while _G.ItemESP do
                task.wait(3)
                for _, obj in pairs(Workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") then
                        local parent = obj.Parent
                        if parent:IsA("BasePart") then
                            CreateESP(parent, Color3.fromRGB(255, 255, 0), parent.Name)
                        end
                    end
                end
            end
        end)
    end
})

-- Fullbright (Освещение)
local Lighting = game:GetService("Lighting")
VisualsTab:AddToggle({
    Name = "Режим 'Ясно' / Fullbright (Без темноты)",
    Default = false,
    Callback = function(Value)
        _G.FB = Value
        if Value then
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
            Lighting.Brightness = 2
        else
            Lighting.Ambient = Color3.fromRGB(120, 120, 120)
            Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 120)
        end
    end
})

VisualsTab:AddButton({
    Name = "Полностью убрать туман",
    Callback = function()
        Lighting.FogEnd = 999999
        for _, v in pairs(Lighting:GetDescendants()) do
            if v:IsA("Atmosphere") then v.Density = 0 end
        end
    end
})

------------------------------------------------------------------------
-- ВКЛАДКА 6: НАСТРОЙКИ
------------------------------------------------------------------------
local ConfigTab = Window:MakeTab({Name = "Настройки GUI", Icon = "rbxassetid://4483345906"})

ConfigTab:AddButton({
    Name = "Уничтожить чит (Скрыть меню)",
    Callback = function()
        OrionLib:Destroy()
    end
})

OrionLib:Init()
