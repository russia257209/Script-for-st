--[[
    Metaforce (VaisHub Complete) v1.3 + Автоматическая подготовка (Мгновенная прогулка) + Автоматический фарм (Враги/Туалеты) + Автоматическая атака, связанная с агрессией + Автоматический сброс/Режим Бога + Автоматическое нажатие кнопок (Q, R, T, Y, U, F, G, H, Z, X, C, V, B)
]]

-- [ИЗОЛЯЦИЯ СЕССИИ И СБРОС СТАРЫХ ФУНКЦИЙ ПРИ ПЕРЕЗАПУСКЕ]
local env = (type(getgenv) == "function" and getgenv()) or _G
env.MetaforceResetToken = (tonumber(env.MetaforceResetToken) или 0) + 1
local currentSessionToken = env.MetaforceResetToken

if type(env.MetaforceSessionCleanup) == "function" then
    pcall(env.MetaforceSessionCleanup)
конец

local sessionConnections = {}
локальная функция trackConnection(conn)
    если conn then
        table.insert(sessionConnections, conn)
    конец
    return conn
конец

env.AutoFarmTurn = false
env.AutoAttackTurn = false
env.AutoReadyTurn = false
env.AutoKeysMasterTurn = false
env.AutoVoteTurn = false
env.OthersEspActive = false
env.MobEspActive = false
env.MeEspActive = false
env.AutoResetEnabled = false
env.NoClipEnabled = false
env.FlightEnabled = false

если env.VaisAntiAfkConnection тогда
    pcall(function() env.VaisAntiAfkConnection:Disconnect() end)
    env.VaisAntiAfkConnection = nil
конец

env.MetaforceSessionCleanup = function()
    for _, conn in ipairs(sessionConnections) do
        pcall(function()
            Если conn и conn.Connected, то
                conn:Disconnect()
            конец
        конец)
    конец
    table.clear(sessionConnections)
конец

-- [Положения]
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
локальный RunService = игра:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")

локальный игрок = Игроки.ЛокальныйИгрок
local guiName = "VaisHubComplete"

-- [ОЧИСТКА]
for _, oldGui in ipairs(CoreGui:GetChildren()) do
    if oldGui.Name == guiName or oldGui.Name == "ExactCenteredBar" or oldGui.Name == "CleanMiniBar" or oldGui.Name == "ExactBottomBar" or oldGui.Name == "VaisLoadingScreenTransparent" then
        oldGui:Destroy()
    конец
конец

-- ==========================================
-- [ЭКРАН ЗАГРУЗКИ]
-- ==========================================
local LoadingGui = Instance.new("ScreenGui")
LoadingGui.Name = "VaisLoadingScreenTransparent"
LoadingGui.Parent = CoreGui
LoadingGui.ResetOnSpawn = false
LoadingGui.IgnoreGuiInset = true
LoadingGui.DisplayOrder = 9999

local LoadBackground = Instance.new("Frame")
LoadBackground.Size = UDim2.new(1, 0, 1, 0)
LoadBackground.BackgroundTransparency = 1
LoadBackground.BorderSizePixel = 0
LoadBackground.Parent = LoadingGui

local LoadCard = Instance.new("Frame")
LoadCard.Size = UDim2.new(0, 360, 0, 130)
LoadCard.AnchorPoint = Vector2.new(0.5, 0.5)
LoadCard.Position = UDim2.new(0.5, 0, 0.5, 0)
LoadCard.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
LoadCard.BackgroundTransparency = 0.15
LoadCard.BorderSizePixel = 0
LoadCard.Parent = LoadBackground

local loadCardCorner = Instance.new("UICorner")
loadCardCorner.CornerRadius = UDim.new(0, 12)
loadCardCorner.Parent = LoadCard

local loadCardStroke = Instance.new("UIStroke")
loadCardStroke.Color = Color3.fromRGB(45, 45, 45)
loadCardStroke.Thickness = 1.2
loadCardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
loadCardStroke.Parent = LoadCard

local LoadTitleLabel = Instance.new("TextLabel")
LoadTitleLabel.Size = UDim2.new(1, -32, 0, 24)
LoadTitleLabel.Position = UDim2.new(0, 16, 0, 16)
LoadTitleLabel.BackgroundTransparency = 1
LoadTitleLabel.Text = "ИНИЦИАЛИЗАЦИЯ METAFORCE"
LoadTitleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
LoadTitleLabel.TextSize = 14
LoadTitleLabel.Font = Enum.Font.GothamBold
LoadTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
LoadTitleLabel.Parent = LoadCard

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -32, 0, 18)
StatusLabel.Position = UDim2.new(0, 16, 0, 42)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Подключение..."
Метка Статуса.ТекстЦвет3 = Цвет3.fromRGB(150, 150, 150)
StatusLabel.TextSize = 12
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = LoadCard

local BarBg = Instance.new("Frame")
BarBg.Size = UDim2.new(1, -32, 0, 6)
BarBg.Position = UDim2.new(0, 16, 1, -26)
BarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
BarBg.BorderSizePixel = 0
BarBg.Parent = LoadCard

local barBgCorner = Instance.new("UICorner")
barBgCorner.CornerRadius = UDim.new(1, 0)
barBgCorner.Parent = BarBg

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.Position = UDim2.new(0, 0, 0, 0)
BarFill.BackgroundColor3 = Color3.fromRGB(0, 205, 185)
BarFill.BorderSizePixel = 0
BarFill.Parent = BarBg

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = BarFill

локальная функция setStage(progressVal, statusText)
    StatusLabel.Text = statusText
    TweenService:Create(BarFill, TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
        Размер = UDim2.new(progressVal, 0, 1, 0)
    }):Play()
конец

setStage(0.15, "Проверка игровых сервисов...")
pcall(function() local _ = Players.LocalPlayer end)
task.wait(0.25)

setStage(0.40, "Ожидание персонажа...")
local char = player.Character or player.CharacterAdded:Wait()
local _ = char:WaitForChild("Humanoid", 5)
task.wait(0.25)

setStage(0.70, "Предварительная загрузка ресурсов...")
pcall(function()
    локальные ресурсы = рабочая область:Получить детей()
    если #активов > 0, то
        ContentProvider:PreloadAsync({assets[1]})
    конец
конец)
task.wait(0.3)

setStage(0.90, "Инициализация Metaforce...")
task.wait(0.3)

setStage(1.00, "Загрузка прошла успешно!")
task.wait(0.4)

local fadeInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
TweenService:Create(LoadCard, fadeInfo, {BackgroundTransparency = 1}):Play()
TweenService:Create(loadCardStroke, fadeInfo, {Transparency = 1}):Play()
TweenService:Create(LoadTitleLabel, fadeInfo, {TextTransparency = 1}):Play()
TweenService:Create(StatusLabel, fadeInfo, {TextTransparency = 1}):Play()
TweenService:Create(BarBg, fadeInfo, {BackgroundTransparency = 1}):Play()
TweenService:Create(BarFill, fadeInfo, {BackgroundTransparency = 1}):Play()
task.wait(0.5)
LoadingGui:Destroy()


-- ==========================================
-- [ГЛАВНЫЙ КОНТЕЙНЕР ЧИТА]
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = guiName
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

локальная функция isSessionActive()
    return env.MetaforceResetToken == currentSessionToken and ScreenGui.Parent ~= nil
конец

местные полеты = false
local flightSpeed ​​= 100
local currentWalkSpeed ​​= 16
локальный текущий JumpPower = 50
local currentFOV = 70
локальные клавиши = {W = ложь, S = ложь, A = ложь, D = ложь, Пробел = ложь, LeftControl = ложь}
local bv, bg
local sliderDraggingActive = false

_G.NoClipEnabled = false
_G.FlightEnabled = false

local noclipConnection
local flightStrokeRef, noclipStrokeRef

-- [СОСТОЯНИЕ АВТОСБРОС / БЕСМЕРТИЕ ПРИ ОЧЕНЬ МАЛОМ HP]
local autoResetEnabled = false
локальный низкий порог HP = 3
local spawnGraceUntil = 0
local resetDebounce = false
местное здравоохранение = нулевое

локальная функция armSpawnGrace(duration)
    spawnGraceUntil = os.clock() + (duration or 1.2)
конец

локальная функция isLowHealth(hum)
    if not hum or hum.Health <= 0 then return false end
    local effectiveThreshold = lowHpThreshold
    если hum.MaxHealth > 0, то
        effectiveThreshold = math.max(lowHpThreshold, math.floor(hum.MaxHealth * 0.03))
    конец
    return hum.Health <= effectiveThreshold
конец

локальная функция triggerCharacterReset(hum)
    Если resetDebounce или hum или hum.Health <= 0, то вернуть end
    resetDebounce = true
    pcall(function()
        hum.Health = 0
    конец)
    task.delay(1.5, function())
        resetDebounce = false
    конец)
конец

локальная функция bindHumanoidHealthWatch(character)
    если healthConn, то
        healthConn:Disconnect()
        healthConn = nil
    конец
    armSpawnGrace(1.2)

    local hum = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
    если не гул то вернуть конец

    healthConn = trackConnection(hum.HealthChanged:Connect(function(_)
        Если isSessionActive() не активен или autoResetEnabled не включен, то вернуться.
        if os.clock() < spawnGraceUntil then return end
        если isLowHealth(hum) тогда
            triggerCharacterReset(hum)
        конец
    конец))
конец

если player.Character, то
    bindHumanoidHealthWatch(player.Character)
конец

-- [ПЕРЕРЕМЕННЫЕ ДЛЯ АВТОГОЛОСОВАНИЯ]
local autoVoteTurn = false
local selectedVoteMode = "Normal"
local voteModesList = {
    "Нормальный", "Трудный", "Экстремальный", "Безумный", "Кошмар",
    "BossRush", "ThunderStorm", "Zombie", "ZombieV2", "Christmas",
    "Ад", "Тёмное измерение", "Астро", "АстроV2", "Боевая броняАкт1",
    "Soundwave", "Halloween"
}

-- цикл автоголосования
task.spawn(function())
    while isSessionActive() do
        task.wait(0.01)
        если autoVoteTurn и selectedVoteMode ~= "", то
            pcall(function()
                local play = player.PlayerGui:FindFirstChild("Play")
                если играть тогда
                    local voteScreen = play:FindFirstChild("VoteScreen")
                    Если voteScreen и voteScreen.Visible, то
                        локальное событие = ReplicatedStorage:FindFirstChild("Vote")
                        если событие то
                            событие: FireServer(selectedVoteMode)
                        конец
                    конец
                конец
            конец)
        конец
    конец
конец)

-- [ФУНКЦИИ АВТО-ФАРМА, АВТО-АТАКИ, АВТО-ГОТОВНОСТИ И АВТО-КНОПКИ]
local autoFarmTurn = false
local autoAttackTurn = false
local autoReadyTurn = false
local cachedReadyZone = nil
local farmDelay = 0.2
local enemyDetectedTime = 0
local waitingForFarm = false
local isAggroed = false
local attackDebounce = false
local attackCooldown = 0.22
local readyGoalPos = nil
local lastMoveIssueTime = 0

локальный autoKeysMasterTurn = ложь
local keyOrder = {"Q", "R", "T", "Y", "U", "F", "G", "H", "Z", "X", "C", "V", "B"}
local keyConfigs = {
    Q = { keyCode = Enum.KeyCode.Q, enabled = false, delay = 1.0, lastPress = 0 },
    R = { keyCode = Enum.KeyCode.R, enabled = false, delay = 1.0, lastPress = 0 },
    T = { keyCode = Enum.KeyCode.T, enabled = false, delay = 1.0, lastPress = 0 },
    Y = { keyCode = Enum.KeyCode.Y, enabled = false, delay = 1.0, lastPress = 0 },
    U = { keyCode = Enum.KeyCode.U, enabled = false, delay = 1.0, lastPress = 0 },
    F = { keyCode = Enum.KeyCode.F, enabled = false, delay = 1.0, lastPress = 0 },
    G = { keyCode = Enum.KeyCode.G, enabled = false, delay = 1.0, lastPress = 0 },
    H = { keyCode = Enum.KeyCode.H, enabled = false, delay = 1.0, lastPress = 0 },
    Z = { keyCode = Enum.KeyCode.Z, enabled = false, delay = 1.0, lastPress = 0 },
    X = { keyCode = Enum.KeyCode.X, enabled = false, delay = 1.0, lastPress = 0 },
    C = { keyCode = Enum.KeyCode.C, enabled = false, delay = 1.0, lastPress = 0 },
    V = { keyCode = Enum.KeyCode.V, enabled = false, delay = 1.0, lastPress = 0 },
    B = { keyCode = Enum.KeyCode.B, enabled = false, delay = 1.0, lastPress = 0 },
}

локальная функция pressKeyCode(keyCode)
    pcall(function()
        VIM:SendKeyEvent(true, keyCode, false, game)
        task.wait(0.03)
        VIM:SendKeyEvent(false, keyCode, false, game)
    конец)
конец

task.spawn(function())
    while isSessionActive() do
        task.wait(0.05)
        если autoKeysMasterTurn тогда
            local now = os.clock()
            for _, kName in ipairs(keyOrder) do
                local cfg = keyConfigs[kName]
                if cfg and cfg.enabled and (now - cfg.lastPress) >= cfg.delay then
                    cfg.lastPress = now
                    pressKeyCode(cfg.keyCode)
                конец
            конец
        конец
    конец
конец)

локальная функция findReadyZone()
    local maps = workspace:FindFirstChild("Maps") or workspace:FindFirstChild("Map")
    local targetFolder = maps or workspace
    for _, v in ipairs(targetFolder:GetChildren()) do
        если v:IsA("BasePart") и (v.Name:lower():find("ready") или v.Name:lower():find("zone")) тогда
            return v
        конец
    конец
    for _, v in ipairs(workspace:GetDescendants()) do
        если v:IsA("BasePart") и (v.Name:lower():find("ready") или v.Name:lower():find("zone")) тогда
            return v
        конец
    конец
    возвращает nil
конец

локальная функция pickReadyGoal(zonePart)
    если не zonePart, то вернуть nil.
    локальный угол = math.random() * math.pi * 2
    локальное смещение = math.random() * 2.5
    return zonePart.Position + Vector3.new(math.cos(angle) * offset, 0, math.sin(angle) * offset)
конец

локальная функция stepAutoReadyWalk()
    если не autoReadyTurn, то
        readyGoalPos = nil
        return
    конец
    if not cachedReadyZone or not cachedReadyZone:IsDescendantOf(workspace) then
        cachedReadyZone = findReadyZone()
        readyGoalPos = nil
    конец
    if not cachedReadyZone or not cachedReadyZone:IsDescendantOf(workspace) then return end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return end

    local zoneDist = (cachedReadyZone.Position - hrp.Position).Magnitude
    если zoneDist > 250, то вернуть end

    Если readyGoalPos не > 12 или (readyGoalPos - cachedReadyZone.Position).Magnitude не равно 12, то
        readyGoalPos = pickReadyGoal(cachedReadyZone)
    конец

    Если readyGoalPos и ​​(readyGoalPos - hrp.Position).Magnitude > 2.5, то
        local now = os.clock()
        если now - lastMoveIssueTime >= 0.25 тогда
            lastMoveIssueTime = now
            hum:MoveTo(readyGoalPos)
        конец
    конец
конец

-- Логика Авто-Фарма + Авто-Атака + лёгкий Auto Ready
trackConnection(RunService.Heartbeat:Connect(function())
    if not isSessionActive() then return end
    isAggroed = false

    if autoFarmTurn and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid") and player.Character.Humanoid.Health > 0 then
        локальное t = нулевое
        local liv = workspace:FindFirstChild("Living")
        если жив, то
            for _, m in pairs(liv:GetChildren()) do
                если m:FindFirstChild("Humanoid") и m.Humanoid.Health > 0 и m:FindFirstChild("AI") тогда
                    t = m
                    перерыв
                конец
            конец
        конец

        если t и t:FindFirstChild("HumanoidRootPart") тогда
            isAggroed = true
            если не waitingForFarm, то
                waitingForFarm = true
                enemyDetectedTime = tick()
            конец
            if tick() - enemyDetectedTime >= farmDelay then
                player.Character.HumanoidRootPart.CFrame = t.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4)
            конец
        иначе
            waitingForFarm = false
        конец
    иначе
        waitingForFarm = false
    конец

    если autoAttackTurn и autoFarmTurn, isAggroed и not attackDebounce, то
        attackDebounce = true
        pcall(function()
            VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            task.wait(0.03)
            VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        конец)
        task.delay(attackCooldown, function())
            attackDebounce = false
        конец)
    конец

    если autoReadyTurn тогда
        stepAutoReadyWalk()
    конец
конец))

task.spawn(function())
    while isSessionActive() do
        task.wait(2)
        если autoReadyTurn и (not cachedReadyZone or not cachedReadyZone:IsDescendantOf(workspace)) тогда
            cachedReadyZone = findReadyZone()
        конец
    конец
конец)

-- [ОПТИМИЗИРОВАННЫЙ ESP БЕЗ ЛАГОВ]
local othersEspActive = false
local meEspActive = false
local mobEspActive = false
local otherHighlights = {}
local otherConnections = {}
local mobHighlights = {}
local myHighlight = nil

локальная функция applyHighlight(target, outlineColor, fillColor, fillTransparency)
    если не является целевым объектом или не является целевым родительским объектом, то вернуть нулевое значение.
    local existing = target:FindFirstChild("MetaforceCustomHighlight")
    если существует и существует:IsA("Highlight") тогда
        existing.Adornee = target
        existing.OutlineColor = outlineColor
        existing.FillColor = fillColor or outlineColor
        existing.FillTransparency = fillTransparency или 1
        existing.OutlineTransparency = 0
        existing.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        вернуть существующий
    конец

    local hl = Instance.new("Highlight")
    hl.Name = "MetaforceCustomHighlight"
    hl.Adornee = target
    hl.OutlineColor = outlineColor
    hl.FillColor = fillColor или outlineColor
    hl.FillTransparency = fillTransparency или 1
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = target
    return hl
конец

локальная функция clearMobEsp()
    for model, hl in pairs(mobHighlights) do
        если hl и hl.Parent тогда
            hl:Destroy()
        elseif model and model.Parent then
            local extra = model:FindFirstChild("MetaforceCustomHighlight")
            if extra then extra:Destroy() end
        конец
        mobHighlights[model] = nil
    конец
конец

локальная функция isMobModel(obj)
    if not obj:IsA("Model") or obj == player.Character or Players:GetPlayerFromCharacter(obj) then
        return false
    конец
    local hum = obj:FindFirstChildOfClass("Humanoid")
    Если hum или hum.Health <= 0, то
        return false
    конец
    если obj:FindFirstChild("AI") тогда
        вернуть true
    конец
    local lowerName = obj.Name:lower()
    return lowerName:find("skibidi") or lowerName:find("mob") or lowerName:find("enemy") or lowerName:find("toilet")
конец

локальная функция refreshMobEsp()
    если не mobEspActive, то
        clearMobEsp()
        return
    конец

    local activeModels = {}
    local living = workspace:FindFirstChild("Living")
    local scanRoots = living and {living} or {workspace}

    for _, root in ipairs(scanRoots) do
        for _, obj in ipairs(root:GetDescendants()) do
            если isMobModel(obj) тогда
                activeModels[obj] = true
                if not mobHighlights[obj] or not mobHighlights[obj].Parent then
                    mobHighlights[obj] = applyHighlight(obj, Color3.fromRGB(255, 50, 50), Color3.fromRGB(255, 0, 0), 0.7)
                конец
            конец
        конец
    конец

    for model, hl in pairs(mobHighlights) do
        если не activeModels[model] или не model.Parent тогда
            if hl and hl.Parent then hl:Destroy() end
            mobHighlights[model] = nil
        конец
    конец
конец

локальная функция clearOthersEsp()
    for p, conn in pairs(otherConnections) do
        if conn then conn:Disconnect() end
        otherConnections[p] = nil
    конец
    for p, h in pairs(otherHighlights) do
        if h and h.Parent then h:Destroy() end
        otherHighlights[p] = nil
    конец
конец

локальная функция updateOthersEsp()
    clearOthersEsp()
    if not othersEspActive then return end

    for _, p in ipairs(Players:GetPlayers()) do
        если p ≠ игрок, то
            если p.Character, то
                otherHighlights[p] = applyHighlight(p.Character, Color3.fromRGB(0, 255, 220))
            конец
            otherConnections[p] = trackConnection(p.CharacterAdded:Connect(function(newChar)
                если othersEspActive и isSessionActive(), то
                    task.wait(0.2)
                    если othersEspActive и isSessionActive() и p.Character == newChar тогда
                        otherHighlights[p] = applyHighlight(newChar, Color3.fromRGB(0, 255, 220))
                    конец
                конец
            конец))
        конец
    конец
конец

trackConnection(Players.PlayerAdded:Connect(function(p)
    если p ~= player и othersEspActive и isSessionActive() тогда
        if otherConnections[p] then otherConnections[p]:Disconnect() end
        otherConnections[p] = trackConnection(p.CharacterAdded:Connect(function(newChar)
            если othersEspActive и isSessionActive(), то
                task.wait(0.2)
                если othersEspActive и isSessionActive() и p.Character == newChar тогда
                    otherHighlights[p] = applyHighlight(newChar, Color3.fromRGB(0, 255, 220))
                конец
            конец
        конец))
        если p.Character, то
            otherHighlights[p] = applyHighlight(p.Character, Color3.fromRGB(0, 255, 220))
        конец
    конец
конец))

trackConnection(Players.PlayerRemoving:Connect(function(p)
    если otherConnections[p] тогда
        otherConnections[p]:Disconnect()
        otherConnections[p] = nil
    конец
    если otherHighlights[p] тогда
        if otherHighlights[p].Parent then otherHighlights[p]:Destroy() end
        otherHighlights[p] = nil
    конец
конец))

локальная функция updateMeEsp(state)
    meEspActive = состояние
    local char = player.Character
    если meEspActive и char тогда
        myHighlight = applyHighlight(char, Color3.fromRGB(255, 100, 255))
    иначе
        если myHighlight и myHighlight.Parent тогда
            myHighlight:Destroy()
        конец
        если символ, то
            local extra = char:FindFirstChild("MetaforceCustomHighlight")
            if extra then extra:Destroy() end
        конец
        myHighlight = nil
    конец
конец

task.spawn(function())
    while isSessionActive() do
        если mobEspActive тогда
            refreshMobEsp()
            task.wait(2)
        иначе
            clearMobEsp()
            task.wait(0.5)
        конец
    конец
конец)

локальная функция updateFlightState(enable, strokeObj, defaultColor)
    flying = enable
    _G.FlightEnabled = включить
    env.FlightEnabled = enable
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    если включено, то
        если strokeObj тогда
            TweenService:Create(strokeObj, TweenInfo.new(0.2), {Thickness = 2.5, Color = Color3.fromRGB(255, 255, 255)}):Play()
        конец
        если hrp и hum, то
            hum.PlatformStand = true
            bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(0, 0, 0)
            bv.Parent = hrp
            
            bg = Instance.new("BodyGyro")
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.P = 9000
            bg.Parent = hrp
        конец
    иначе
        если strokeObj тогда
            TweenService:Create(strokeObj, TweenInfo.new(0.2), {Thickness = 1.1, Color = defaultColor}):Play()
        конец
        if hum then hum.PlatformStand = false end
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    конец
конец

trackConnection(RunService.RenderStepped:Connect(function())
    if not isSessionActive() then return end
    Если летит персонаж игрока, то
        local char = player.Character
        local hrp = char:FindFirstChild("HumanoidRootPart")
        локальная камера = рабочая область.ТекущаяКамера
        если hrp и cam, то
            local moveDir = Vector3.new(0, 0, 0)
            if keys.W then moveDir = moveDir + cam.CFrame.LookVector end
            if keys.S then moveDir = moveDir - cam.CFrame.LookVector end
            if keys.A then moveDir = moveDir - cam.CFrame.RightVector end
            если key.D, то moveDir = moveDir + cam.CFrame.RightVector end
            if keys.Space then moveDir = moveDir + Vector3.new(0, 1, 0) end
            if keys.LeftControl then moveDir = moveDir - Vector3.new(0, 1, 0) end
            
            если moveDir.Magnitude > 0, то
                bv.Velocity = moveDir.Unit * flightSpeed
            иначе
                bv.Velocity = cam.CFrame.LookVector * (flightSpeed ​​* 0.5) + Vector3.new(0, 0.1, 0)
            конец
            bg.CFrame = cam.CFrame
        конец
    конец
конец))

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if not isSessionActive() then return end
    если не GP, то
        if input.KeyCode == Enum.KeyCode.W then keys.W = true end
        if input.KeyCode == Enum.KeyCode.S then keys.S = true end
        if input.KeyCode == Enum.KeyCode.A then keys.A = true end
        if input.KeyCode == Enum.KeyCode.D then keys.D = true end
        if input.KeyCode == Enum.KeyCode.Space then keys.Space = true end
        if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = true end
    конец
конец))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if not isSessionActive() then return end
    if input.KeyCode == Enum.KeyCode.W then keys.W = false end
    if input.KeyCode == Enum.KeyCode.S then keys.S = false end
    if input.KeyCode == Enum.KeyCode.A then keys.A = false end
    if input.KeyCode == Enum.KeyCode.D then keys.D = false end
    if input.KeyCode == Enum.KeyCode.Space then keys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = false end
конец))

trackConnection(Players.LocalPlayer.CharacterAdded:Connect(function(char)
    if not isSessionActive() then return end
    readyGoalPos = nil
    isAggroed = false
    bindHumanoidHealthWatch(char)

    task.wait(0.6)
    local hum = char:WaitForChild("Humanoid", 5)
    если hum then
        hum.WalkSpeed ​​= currentWalkSpeed
        hum.UseJumpPower = true
        hum.JumpPower = currentJumpPower
    конец

    если workspace.CurrentCamera тогда
        workspace.CurrentCamera.FieldOfView = currentFOV
    конец

    если _G.NoClipEnabled тогда
        if noclipConnection then noclipConnection:Disconnect() end
        noclipConnection = trackConnection(RunService.Stepped:Connect(function())
            local c = player.Character
            если c, то
                for _, part in ipairs(c:GetDescendants()) do
                    если part:IsA("BasePart") тогда
                        part.CanCollide = false
                    конец
                конец
            конец
        конец))
    конец
    
    если _G.FlightEnabled тогда
        updateFlightState(true, flightStrokeRef, Color3.fromRGB(0, 170, 255))
    конец

    если meEspActive тогда
        updateMeEsp(true)
    конец
конец))

trackConnection(RunService.Stepped:Connect(function())
    if not isSessionActive() then return end
    local char = player.Character
    если символ, то
        local hum = char:FindFirstChildOfClass("Humanoid")
        если hum then
            если currentWalkSpeed ​​> 16 и hum.WalkSpeed ​​< currentWalkSpeed ​​тогда
                hum.WalkSpeed ​​= currentWalkSpeed
            конец
            если currentJumpPower > 50, то
                hum.UseJumpPower = true
                если hum.JumpPower ≤ currentJumpPower тогда
                    hum.JumpPower = currentJumpPower
                конец
            конец

            if autoResetEnabled and os.clock() >= spawnGraceUntil and isLowHealth(hum) then
                triggerCharacterReset(hum)
            конец
        конец
    конец
    Если workspace.CurrentCamera и workspace.CurrentCamera.FieldOfView ~= currentFOV, то
        workspace.CurrentCamera.FieldOfView = currentFOV
    конец
конец))

ScreenGui.Destroying:Connect(function())
    flying = false
    _G.FlightEnabled = false
    _G.NoClipEnabled = false
    if bv then bv:Destroy() end
    if bg then bg:Destroy() end
    clearMobEsp()
    clearOthersEsp()
    updateMeEsp(false)
конец)

local MainBar = Instance.new("Frame")
MainBar.Name = "MainBar"
MainBar.AnchorPoint = Vector2.new(0.5, 1)
MainBar.Size = UDim2.new(0, 420, 0, 46)
MainBar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainBar.BorderSizePixel = 0
MainBar.Active = true
MainBar.Parent = ScreenGui

local isPanelHidden = false

локальная функция updatePanelLayout()
    локальная камера = рабочая область.ТекущаяКамера
    local viewportSize = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    
    если viewportSize.X < 450 тогда
        MainBar.Size = UDim2.new(0, math.min(viewportSize.X - 20, 420), 0, 46)
    иначе
        MainBar.Size = UDim2.new(0, 420, 0, 46)
    конец

    local visPos = UDim2.new(0.5, 0, 1, -16)
    local hidPos = UDim2.new(0.5, 0, 1, 48)
    
    return visPos, hidPos
конец

local visPos, hidPos = updatePanelLayout()
MainBar.Position = visPos

если workspace.CurrentCamera тогда
    trackConnection(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function())
        visPos, hidPos = updatePanelLayout()
        если isPanelHidden, то
            MainBar.Position = visPos
        иначе
            MainBar.Position = hidPos
        конец
    конец))
конец

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainBar

local MainBarStroke = Instance.new("UIStroke")
MainBarStroke.Color = Color3.fromRGB(45, 45, 45)
MainBarStroke.Thickness = 1.2
MainBarStroke.Parent = MainBar

localToggleButton = Instance.new("ImageButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Size = UDim2.new(0, 32, 0, 18)
ToggleButton.Position = UDim2.new(0.5, 0, 0, -14)
ToggleButton.AnchorPoint = Vector2.new(0.5, 1)
ToggleButton.BackgroundTransparency = 1
ToggleButton.Image = "rbxassetid://6034818372"
ToggleButton.ImageColor3 = Color3.fromRGB(220, 220, 220)
ToggleButton.Parent = MainBar

local BindButton = Instance.new("TextButton")
BindButton.Name = "BindButton"
BindButton.Size = UDim2.new(0, 26, 0, 26)
BindButton.Position = UDim2.new(1, -36, 0.5, -13)
BindButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
BindButton.Text = "⌨️"
BindButton.TextSize = 12
BindButton.TextColor3 = Color3.fromRGB(200, 200, 200)
BindButton.Parent = MainBar

local bindCorner = Instance.new("UICorner")
bindCorner.CornerRadius = UDim.new(0, 6)
bindCorner.Parent = BindButton

local bindStroke = Instance.new("UIStroke")
bindStroke.Color = Color3.fromRGB(60, 60, 60)
bindStroke.Thickness = 1.1
bindStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
bindStroke.Parent = BindButton

local customToggleKey = nil
local isWaitingForKey = false

localTimeLabel = Instance.new("TextLabel")
TimeLabel.Size = UDim2.new(0, 80, 1, 0)
TimeLabel.Position = UDim2.new(0, 16, 0, 0)
TimeLabel.BackgroundTransparency = 1
TimeLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
TimeLabel.TextSize = 15
TimeLabel.Font = Enum.Font.GothamBold
TimeLabel.TextXAlignment = Enum.TextXAlignment.Left
TimeLabel.Parent = MainBar

task.spawn(function())
    пока ScreenGui.Parent и isSessionActive() выполняют
        TimeLabel.Text = os.date("%H:%M")
        task.wait(1)
    конец
конец)

localButtonsHolder = Instance.new("Frame")
ButtonsHolder.Size = UDim2.new(0, 80, 1, 0)
ButtonsHolder.Position = UDim2.new(0.5, -40, 0, 0)
ButtonsHolder.BackgroundTransparency = 1
ButtonsHolder.Parent = MainBar

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.FillDirection = Enum.FillDirection.Horizontal
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.Parent = ButtonsHolder

локальная функция createButton(iconId, borderColor, gradColor, isThumbnail)
    local btn = Instance.new("ImageButton")
    btn.Size = UDim2.new(0, 34, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.Active = true
    btn.Parent = ButtonsHolder

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 35, 35)),
        ColorSequenceKeypoint.new(1, gradColor)
    })
    grad.Rotation = 90
    grad.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = borderColor
    stroke.Thickness = 1.2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    stroke.Parent = btn

    local icon = Instance.new("ImageLabel")
    icon.Size = UDim2.new(0, 22, 0, 22)
    icon.Position = UDim2.new(0.5, -11, 0.5, -11)
    icon.BackgroundTransparency = 1
    icon.Image = iconId
    icon.ImageColor3 = borderColor

    если isThumbnail, то
        icon.Size = UDim2.new(0, 26, 0, 26)
        icon.Position = UDim2.new(0.5, -13, 0.5, -13)
        icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
        local iconCorner = Instance.new("UICorner")
        iconCorner.CornerRadius = UDim.new(1, 0)
        iconCorner.Parent = icon
    конец
    
    icon.Parent = btn

    return btn, stroke
конец

локальный успех, thumbUrl = pcall(function())
    return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
конец)
local playerIcon = success и thumbUrl или "rbxassetid://6023426915"

local profileBaseColor = Color3.fromRGB(0, 205, 185)
local folderBaseColor = Color3.fromRGB(225, 125, 35)

local btnProfile, strokeProfile = createButton(playerIcon, profileBaseColor, Color3.fromRGB(0, 65, 60), true)
local btnFolder, strokeFolder = createButton("rbxassetid://6031302932", folderBaseColor, Color3.fromRGB(65, 30, 10), false)

local activeBinds = {}

-- [СИСТЕМА ТЕМ И ЯЗЫКОВ]
local currentTheme = "Black" -- "Black" | "Purple" | "Red" | "Green"
местный currentLang = "en" -- "en" | "ру"
local applyThemeAndLang = nil

local themeNames = {
    en = {
        Черный = "Черный",
        Фиолетовый = "Фиолетовый",
        Красный = "Красный",
        Зеленый = "Зеленый",
    },
    ru = {
        Черный = "Чёрная",
        Фиолетовый = "Фиолетовая",
        Красный = "Красный",
        Зеленый = "Зелёная",
    }
}

local langNames = {
    en = {
        en = "English",
        ru = "Русский",
    },
    ru = {
        en = "English",
        ru = "Русский",
    }
}

local langDict = {
    en = {
        Добро пожаловать! = "Спасибо за использование Metaforce\nИз-за комментариев я решил перезапустить обновление; я планирую вскоре добавить автоматический подбор предметов, хотя пока получается не очень хорошо\nНадеюсь, вам понравится им пользоваться :)",
        playerProps = "СВОЙСТВА ИГРОКА",
        playerActions = "Действия игрока",
        speedFmt = "%d скорость игрока",
        jumpFmt = "%d jump power",
        flightFmt = "%d скорость полета",
        fovFmt = "%d поле зрения",
        rejoin = "REJOIN",
        smallServer = "SMALLSERVER",
        autoFarm = "Автоматическая ферма",
        autoItemFarm = "Автоматическая ферма предметов (не работает)",
        autoAttack = "Автоматическая атака",
        autoReady = "Автоматическая готовность",
        autoKey = "Автоключ",
        autoKeyMasterOff = "Автоматическая клавиша: ВЫКЛ",
        autoKeyMasterOn = "Автоматическое нажатие клавиши: ВКЛ",
        keyOffSuffix = "OFF",
        keyOnSuffix = "ON",
        delayPrefix = "Задержка: %.1fs (0.1-30)",
        playerEsp = "Player ESP",
        mobEsp = "Mob ESP",
        meEsp = "Me ESP",
        autoVoteOff = "AUTO VOTE: OFF",
        autoVoteOn = "АВТО ГОЛОСОВАНИЕ: ВКЛ",
        antiAfk = "Anti-AFK",
        reset = "Сброс",
        themeLabel = "Тема",
        langLabel = "Язык",
        tabInfo = "Info",
        tabFarm = "Ферма",
        tabVisuals = "Visuals",
        tabVoting = "Голосование",
        tabSettings = "Настройки",
    },
    ru = {
        Welcome = "Спасибо, что используете Metaforce\nИз комментариев я решил заново начать обновление, я думаю скоро добавлю авто сборку предметов, но плохо получается\nНадеюсь вам удобно им пользоваться:)",
        playerProps = "СВОЙСТВА ИГРОКА",
        playerActions = "ДЕЙСТВИЯ ИГРОКА",
        SpeedFmt = "%d скорость игрока",
        jumpFmt = "%d сила прыжка",
        FlightFmt = "%d скорость полёта",
        fovFmt = "%d поле зрения",
        rejoin = "Перезайди",
        smallServer = "Маленький сервер",
        autoFarm = "АвтоФарм",
        autoItemFarm = "АвтоФарм Предметов (не работает)",
        autoAttack = "Авто Атака",
        autoReady = "Авто Готовность",
        autoKey = "Авто кнопка",
        autoKeyMasterOff = "Авто кнопка: ВЫКЛ",
        autoKeyMasterOn = "Авто кнопка: ВКЛ",
        keyOffSuffix = "ВЫКЛ",
        keyOnSuffix = "ВКЛ",
        layPrefix = "Задержка: %.1fс (0,1-30)",
        playerEsp = "Отображение Игроков",
        mobEsp = "Отображение Мобов",
        meEsp = "Отображение Себя",
        autoVoteOff = "АВТО ГОЛОСОВАНИЕ: ВЫКЛ",
        autoVoteOn = "АВТО ГОЛОСОВАНИЕ: ВКЛ",
        antiAfk = "Анти-АФК",
        reset = "Бесмертье",
        themeLabel = "Тема",
        langLabel = "Язык",
        tabInfo = "Информация",
        tabFarm = "Фарм",
        tabVisuals = "Отображение",
        tabVoting = "Выбор режимов",
        tabSettings = "Настройки",
    }
}

локальная функция getThemePalette(themeName)
    если themeName == "Purple", то
        return {
            mainBg = Color3.fromRGB(24, 14, 38),
            mainStroke = Color3.fromRGB(255, 255, 255),
            mainStrokeThick = 1.6,
            useAccentGrad = true,
            gradC0 = Color3.fromRGB(165, 65, 255),
            gradC1 = Color3.fromRGB(115, 35, 215),
            gradC2 = Color3.fromRGB(165, 65, 255),
            menuBg = Color3.fromRGB(24, 14, 38),
            menuStroke = Color3.fromRGB(155, 70, 245),
            modalBg = Color3.fromRGB(22, 13, 36),
            modalStroke = Color3.fromRGB(155, 70, 245),
            dividerBg = Color3.fromRGB(255, 255, 255),
            activeBg = Color3.fromRGB(125, 45, 225),
            activeStroke = Color3.fromRGB(195, 115, 255),
            offBg = Color3.fromRGB(28, 18, 42),
            offStroke = Color3.fromRGB(70, 40, 105),
            drawerBg = Color3.fromRGB(20, 12, 32),
            drawerStroke = Color3.fromRGB(115, 45, 195),
            slotBg = Color3.fromRGB(28, 17, 42),
            slotStroke = Color3.fromRGB(75, 42, 112),
            sliderBg = Color3.fromRGB(18, 11, 28),
            accentFill = Color3.fromRGB(160, 65, 255),
            dropdownBg = Color3.fromRGB(34, 20, 52),
            dropdownStroke = Color3.fromRGB(155, 70, 245),
            dropdownListBg = Color3.fromRGB(25, 15, 39),
        }
    elseif themeName == "Red" then
        return {
            mainBg = Color3.fromRGB(32, 12, 14),
            mainStroke = Color3.fromRGB(255, 110, 110),
            mainStrokeThick = 1.5,
            useAccentGrad = true,
            gradC0 = Color3.fromRGB(235, 55, 55),
            gradC1 = Color3.fromRGB(150, 20, 25),
            gradC2 = Color3.fromRGB(235, 55, 55),
            menuBg = Color3.fromRGB(32, 12, 14),
            menuStroke = Color3.fromRGB(220, 60, 60),
            modalBg = Color3.fromRGB(28, 11, 13),
            modalStroke = Color3.fromRGB(220, 60, 60),
            dividerBg = Color3.fromRGB(255, 110, 110),
            activeBg = Color3.fromRGB(190, 35, 45),
            activeStroke = Color3.fromRGB(255, 115, 115),
            offBg = Color3.fromRGB(38, 16, 19),
            offStroke = Color3.fromRGB(105, 35, 40),
            drawerBg = Color3.fromRGB(26, 11, 13),
            drawerStroke = Color3.fromRGB(175, 40, 45),
            slotBg = Color3.fromRGB(36, 15, 18),
            slotStroke = Color3.fromRGB(110, 38, 42),
            sliderBg = Color3.fromRGB(22, 9, 11),
            accentFill = Color3.fromRGB(220, 55, 65),
            dropdownBg = Color3.fromRGB(44, 18, 22),
            dropdownStroke = Color3.fromRGB(220, 60, 60),
            dropdownListBg = Color3.fromRGB(33, 13, 16),
        }
    elseif themeName == "Green" then
        return {
            mainBg = Color3.fromRGB(12, 28, 18),
            mainStroke = Color3.fromRGB(95, 240, 140),
            mainStrokeThick = 1.5,
            useAccentGrad = true,
            gradC0 = Color3.fromRGB(45, 205, 105),
            gradC1 = Color3.fromRGB(20, 120, 60),
            gradC2 = Color3.fromRGB(45, 205, 105),
            menuBg = Color3.fromRGB(12, 28, 18),
            menuStroke = Color3.fromRGB(50, 195, 100),
            modalBg = Color3.fromRGB(11, 25, 16),
            modalStroke = Color3.fromRGB(50, 195, 100),
            dividerBg = Color3.fromRGB(95, 240, 140),
            activeBg = Color3.fromRGB(30, 155, 80),
            activeStroke = Color3.fromRGB(110, 250, 150),
            offBg = Color3.fromRGB(16, 36, 23),
            offStroke = Color3.fromRGB(38, 95, 58),
            drawerBg = Color3.fromRGB(11, 24, 15),
            drawerStroke = Color3.fromRGB(42, 150, 78),
            slotBg = Color3.fromRGB(15, 34, 21),
            slotStroke = Color3.fromRGB(40, 100, 60),
            sliderBg = Color3.fromRGB(9, 20, 13),
            accentFill = Color3.fromRGB(45, 195, 100),
            dropdownBg = Color3.fromRGB(18, 42, 27),
            dropdownStroke = Color3.fromRGB(50, 195, 100),
            dropdownListBg = Color3.fromRGB(13, 29, 19),
        }
    иначе
        return {
            mainBg = Color3.fromRGB(15, 15, 15),
            mainStroke = Color3.fromRGB(45, 45, 45),
            mainStrokeThick = 1.2,
            useAccentGrad = false,
            gradC0 = Color3.fromRGB(165, 65, 255),
            gradC1 = Color3.fromRGB(115, 35, 215),
            gradC2 = Color3.fromRGB(165, 65, 255),
            menuBg = Color3.fromRGB(15, 15, 15),
            menuStroke = Color3.fromRGB(45, 45, 45),
            modalBg = Color3.fromRGB(15, 15, 15),
            modalStroke = Color3.fromRGB(45, 45, 45),
            dividerBg = Color3.fromRGB(45, 45, 45),
            activeBg = Color3.fromRGB(0, 120, 215),
            activeStroke = Color3.fromRGB(50, 200, 255),
            offBg = Color3.fromRGB(22, 22, 22),
            offStroke = Color3.fromRGB(40, 40, 40),
            drawerBg = Color3.fromRGB(18, 18, 18),
            drawerStroke = Color3.fromRGB(36, 36, 36),
            slotBg = Color3.fromRGB(22, 22, 22),
            slotStroke = Color3.fromRGB(38, 38, 38),
            sliderBg = Color3.fromRGB(14, 14, 14),
            accentFill = Color3.fromRGB(225, 125, 35),
            dropdownBg = Color3.fromRGB(22, 22, 22),
            dropdownStroke = Color3.fromRGB(60, 60, 60),
            dropdownListBg = Color3.fromRGB(19, 19, 19),
        }
    конец
конец

локальная функция createWideMenu()
    локальное меню = Instance.new("Frame")
    menu.Name = "WideMenu"
    menu.Size = UDim2.new(0, 420, 0, 0)
    menu.Position = UDim2.new(0.5, 0, 0, -12)
    menu.AnchorPoint = Vector2.new(0.5, 1)
    menu.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    menu.BorderSizePixel = 0
    menu.ClipsDescendants = true
    menu.Visible = false
    menu.Parent = MainBar

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = menu

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(45, 45, 45)
    stroke.Thickness = 1.2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    stroke.Parent = menu

    local titleHolder = Instance.new("Frame")
    titleHolder.Size = UDim2.new(1, -32, 0, 30)
    titleHolder.Position = UDim2.new(0, 16, 0, 14)
    titleHolder.BackgroundTransparency = 1
    titleHolder.Parent = menu

    local titleIcon = Instance.new("ImageLabel")
    titleIcon.Size = UDim2.new(0, 20, 0, 20)
    titleIcon.Position = UDim2.new(0, 0, 0.5, -10)
    titleIcon.BackgroundTransparency = 1
    titleIcon.Image = playerIcon
    titleIcon.ImageColor3 = Color3.fromRGB(240, 240, 240)
    titleIcon.Parent = titleHolder
    
    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(1, 0)
    iconCorner.Parent = titleIcon

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -30, 1, 0)
    titleLabel.Position = UDim2.new(0, 30, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = player.DisplayName
    titleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
    titleLabel.TextSize = 16
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = titleHolder

    local leftCol = Instance.new("Frame")
    leftCol.Size = UDim2.new(0, 185, 0, 130)
    leftCol.Position = UDim2.new(0, 16, 0, 52)
    leftCol.BackgroundTransparency = 1
    leftCol.Parent = меню

    local propTitle = Instance.new("TextLabel")
    propTitle.Size = UDim2.new(1, 0, 0, 15)
    propTitle.BackgroundTransparency = 1
    propTitle.Text = langDict[currentLang].playerProps
    propTitle.TextColor3 = Color3.fromRGB(130, 130, 130)
    propTitle.TextSize = 10
    propTitle.Font = Enum.Font.GothamBold
    propTitle.TextXAlignment = Enum.TextXAlignment.Left
    propTitle.Parent = leftCol

    local propList = Instance.new("UIListLayout")
    propList.FillDirection = Enum.FillDirection.Vertical
    propList.Padding = UDim.new(0, 6)
    propList.Parent = leftCol

    local sliderUpdaters = {}

    локальная функция createInteractiveSlider(fmtKey, minVal, maxVal, defaultVal, barColor, fillColor, strokeColor, callback)
        локальный элемент = Instance.new("Frame")
        item.Size = UDim2.new(1, 0, 0, 24)
        item.BackgroundColor3 = barColor
        item.BorderSizePixel = 0
        item.Active = true
        item.Parent = leftCol

        local cornerItem = Instance.new("UICorner")
        cornerItem.CornerRadius = UDim.new(0, 6)
        cornerItem.Parent = item

        local itemStroke = Instance.new("UIStroke")
        itemStroke.Color = strokeColor
        itemStroke.Thickness = 1.1
        itemStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        itemStroke.Parent = item

        local fill = Instance.new("Frame")
        local initPercent = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
        fill.Size = UDim2.new(initPercent, 0, 1, 0)
        fill.BackgroundColor3 = fillColor
        fill.BorderSizePixel = 0
        fill.Parent = item

        local cornerFill = Instance.new("UICorner")
        cornerFill.CornerRadius = UDim.new(0, 6)
        cornerFill.Parent = fill

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = string.format(langDict[currentLang][fmtKey], defaultVal)
        lbl.TextColor3 = Color3.fromRGB(230, 230, 230)
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 2
        lbl.Parent = item

        локальное значение = defaultVal
        локальное перетаскивание = false

        локальная функция refreshLabelText()
            lbl.Text = string.format(langDict[currentLang][fmtKey], value)
        конец

        table.insert(sliderUpdaters, refreshLabelText)

        локальная функция updateSlider(input)
            local sizeX = item.AbsoluteSize.X
            если sizeX <= 0, то вернуть конец
            local posRel = math.clamp((input.Position.X - item.AbsolutePosition.X) / sizeX, 0, 1)
            fill.Size = UDim2.new(posRel, 0, 1, 0)
            value = math.floor(minVal + (maxVal - minVal) * posRel)
            refreshLabelText()
            если callback then callback(value) end
        конец

        item.InputBegan:Connect(function(input)
            если input.UserInputType == Enum.UserInputType.MouseButton1 или input.UserInputType == Enum.UserInputType.Touch тогда
                dragging = true
                sliderDraggingActive = true
                updateSlider(input)
            конец
        конец)

        trackConnection(UserInputService.InputEnded:Connect(function(input)
            если input.UserInputType == Enum.UserInputType.MouseButton1 или input.UserInputType == Enum.UserInputType.Touch тогда
                Если перетаскивать, то
                    dragging = false
                    sliderDraggingActive = false
                конец
            конец
        конец))

        trackConnection(UserInputService.InputChanged:Connect(function(input)
            Если выполняется перетаскивание и (input.UserInputType == Enum.UserInputType.MouseMovement или input.UserInputType == Enum.UserInputType.Touch), то
                updateSlider(input)
            конец
        конец))
    конец

    createInteractiveSlider("speedFmt", 16, 200, 16, Color3.fromRGB(25, 60, 35), Color3.fromRGB(40, 120, 60), Color3.fromRGB(45, 105, 60), function(val)
        currentWalkSpeed ​​= val
        Если player.Character и player.Character:FindFirstChildOfClass("Humanoid"), то
            player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed ​​= val
        конец
    конец)

    createInteractiveSlider("jumpFmt", 50, 300, 50, Color3.fromRGB(25, 50, 75), Color3.fromRGB(40, 90, 140), Color3.fromRGB(45, 85, 125), function(val)
        currentJumpPower = val
        Если player.Character и player.Character:FindFirstChildOfClass("Humanoid"), то
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            hum.UseJumpPower = true
            hum.JumpPower = val
        конец
    конец)

    createInteractiveSlider("flightFmt", 1, 200, 100, Color3.fromRGB(70, 30, 30), Color3.fromRGB(140, 50, 50), Color3.fromRGB(115, 50, 50), function(val)
        flightSpeed ​​= val
    конец)

    createInteractiveSlider("fovFmt", 70, 120, 70, Color3.fromRGB(65, 60, 25), Color3.fromRGB(130, 120, 40), Color3.fromRGB(105, 95, 40), function(val)
        currentFOV = val
        если workspace.CurrentCamera тогда
            workspace.CurrentCamera.FieldOfView = val
        конец
    конец)

    local rightCol = Instance.new("Frame")
    rightCol.Size = UDim2.new(0, 185, 0, 130)
    rightCol.Position = UDim2.new(1, -201, 0, 52)
    rightCol.BackgroundTransparency = 1
    rightCol.Parent = меню

    local actTitle = Instance.new("TextLabel")
    actTitle.Size = UDim2.new(1, 0, 0, 15)
    actTitle.BackgroundTransparency = 1
    actTitle.Text = langDict[currentLang].playerActions
    actTitle.TextColor3 = Color3.fromRGB(130, 130, 130)
    actTitle.TextSize = 10
    actTitle.Font = Enum.Font.GothamBold
    actTitle.TextXAlignment = Enum.TextXAlignment.Left
    actTitle.Parent = rightCol

    local gridHolder = Instance.new("Frame")
    gridHolder.Size = UDim2.new(1, 0, 0, 72)
    gridHolder.Position = UDim2.new(0, 0, 0, 20)
    gridHolder.BackgroundTransparency = 1
    gridHolder.Parent = rightCol

    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.new(0, 34, 0, 30)
    gridLayout.CellPadding = UDim2.new(0, 6, 0, 6)
    gridLayout.FillDirection = Enum.FillDirection.Vertical
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Parent = gridHolder

    local orderCounter = 1
    локальная функция getNextOrder()
        локальный текущий = счетчик заказов
        orderCounter = orderCounter + 1
        возвращаем текущий
    конец

    локальная функция createActionEmoji(emojiText, strokeColor, iconColor, onClick)
        local btn = Instance.new("ImageButton")
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.LayoutOrder = getNextOrder()
        btn.Parent = gridHolder

        local cornerBtn = Instance.new("UICorner")
        cornerBtn.CornerRadius = UDim.new(0, 6)
        cornerBtn.Parent = btn

        local grad = Instance.new("UIGradient")
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 35, 35)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
        })
        grad.Rotation = 90
        grad.Parent = btn

        local stroke = Instance.new("UIStroke")
        stroke.Color = strokeColor
        stroke.Thickness = 1.1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        stroke.Parent = btn

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = emojiText
        lbl.TextColor3 = iconColor
        lbl.TextSize = 18
        lbl.Font = Enum.Font.GothamBold
        lbl.Parent = btn

        если onClick тогда
            btn.MouseButton1Click:Connect(function() onClick(btn, stroke) end)
        конец
        return btn, stroke
    конец

    локальная функция createActionBindButton(actionId, strokeColor, iconColor, onBindTriggered)
        local btn = Instance.new("ImageButton")
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.LayoutOrder = getNextOrder()
        btn.Parent = gridHolder

        local cornerBtn = Instance.new("UICorner")
        cornerBtn.CornerRadius = UDim.new(0, 6)
        cornerBtn.Parent = btn

        local grad = Instance.new("UIGradient")
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 35, 35)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
        })
        grad.Rotation = 90
        grad.Parent = btn

        local stroke = Instance.new("UIStroke")
        stroke.Color = strokeColor
        stroke.Thickness = 1.1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        stroke.Parent = btn

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "⌨️"
        lbl.TextColor3 = iconColor
        lbl.TextSize = 13
        lbl.Font = Enum.Font.GothamBold
        lbl.Parent = btn

        local isWaiting = false
        local currentAssignedKey = nil

        btn.MouseButton1Click:Connect(function()
            isWaiting = true
            lbl.Text = "..."
            stroke.Color = Color3.fromRGB(255, 200, 50)
            
            task.spawn(function())
                local startTime = tick()
                while isWaiting and (tick() - startTime < 5) do
                    task.wait(0.1)
                конец
                Если isWaiting, то
                    isWaiting = false
                    lbl.Text = currentAssignedKey and currentAssignedKey.Name:sub(1, 3) or "⌨️"
                    stroke.Color = strokeColor
                конец
            конец)
        конец)

        trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
            if not isSessionActive() then return end
            Если выполняется условие isWaiting и input.UserInputType == Enum.UserInputType.Keyboard, то
                isWaiting = false
                
                если actionId == "flight" и "flight", то
                    updateFlightState(false, flightStrokeRef, Color3.fromRGB(0, 170, 255))
                конец

                для ключа, вызов функции обратного вызова в парах (activeBinds) do
                    если callback == onBinTriggered тогда
                        activeBinds[key] = nil
                    конец
                конец

                currentAssignedKey = input.KeyCode
                activeBinds[currentAssignedKey] = onBindTriggered

                local shortName = input.KeyCode.Name:sub(1, 3)
                lbl.Text = shortName
                stroke.Color = strokeColor
                return
            конец
        конец))

        return btn, stroke
    конец

    локальная функция createSoonButton(strokeColor)
        local btn = Instance.new("Frame")
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.LayoutOrder = getNextOrder()
        btn.Parent = gridHolder

        local cornerBtn = Instance.new("UICorner")
        cornerBtn.CornerRadius = UDim.new(0, 6)
        cornerBtn.Parent = btn

        local grad = Instance.new("UIGradient")
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 15))
        })
        grad.Rotation = 90
        grad.Parent = btn

        local stroke = Instance.new("UIStroke")
        stroke.Color = strokeColor
        stroke.Thickness = 1.1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        stroke.Parent = btn

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "СКОРО"
        lbl.TextColor3 = Color3.fromRGB(120, 120, 120)
        lbl.TextSize = 9
        lbl.Font = Enum.Font.GothamBold
        lbl.Parent = btn

        return btn, stroke
    конец

    локальная функция toggleNoclip(strokeObj)
        _G.NoClipEnabled = not _G.NoClipEnabled
        env.NoClipEnabled = _G.NoClipEnabled
        если _G.NoClipEnabled тогда
            если strokeObj тогда
                TweenService:Create(strokeObj, TweenInfo.new(0.2), {Thickness = 2.5, Color = Color3.fromRGB(255, 255, 255)}):Play()
            конец
            noclipConnection = trackConnection(RunService.Stepped:Connect(function())
                if not isSessionActive() then return end
                local char = player.Character
                если символ, то
                    for _, part in ipairs(char:GetDescendants()) do
                        если part:IsA("BasePart") тогда
                            part.CanCollide = false
                        конец
                    конец
                конец
            конец))
        иначе
            если strokeObj тогда
                TweenService:Create(strokeObj, TweenInfo.new(0.2), {Thickness = 1.1, Color = Color3.fromRGB(50, 180, 80)}):Play()
            конец
            если noclipConnection, то
                noclipConnection:Disconnect()
                noclipConnection = nil
            конец
            
            local char = player.Character
            если символ, то
                for _, part in ipairs(char:GetDescendants()) do
                    если part:IsA("BasePart") тогда
                        если part.Name == "UpperTorso" или part.Name == "LowerTorso" или part.Name == "Torso", то
                            part.CanCollide = true
                        иначе
                            part.CanCollide = false
                        конец
                    конец
                конец
            конец
        конец
    конец

    trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
        if not isSessionActive() then return end
        if not gp and activeBinds[input.KeyCode] then
            activeBinds[input.KeyCode]()
        конец
    конец))

    flightStrokeRef = select(2, createActionEmoji("✈️", Color3.fromRGB(0, 170, 255), Color3.fromRGB(0, 170, 255), function(_, stroke)
        updateFlightState(not flying, stroke, Color3.fromRGB(0, 170, 255))
        flightStrokeRef = stroke
    конец))
    
    createActionBindButton("flight", Color3.fromRGB(0, 170, 255), Color3.fromRGB(0, 170, 255), function()
        updateFlightState(not flying, flightStrokeRef, Color3.fromRGB(0, 170, 255))
    конец)

    noclipStrokeRef = select(2, createActionEmoji("🌀", Color3.fromRGB(50, 180, 80), Color3.fromRGB(50, 180, 80), function(_, stroke)
        toggleNoclip(stroke)
        noclipStrokeRef = stroke
    конец))
    
    createActionBindButton("noclip", Color3.fromRGB(50, 180, 80), Color3.fromRGB(50, 180, 80), function()
        toggleNoclip(noclipStrokeRef)
    конец)

    createSoonButton(Color3.fromRGB(70, 70, 70))
    createSoonButton(Color3.fromRGB(70, 70, 70))
    createSoonButton(Color3.fromRGB(70, 70, 70))
    createSoonButton(Color3.fromRGB(70, 70, 70))

    local bottomActions = Instance.new("Frame")
    bottomActions.Size = UDim2.new(1, 0, 0, 28)
    bottomActions.Position = UDim2.new(0, 0, 1, -28)
    bottomActions.BackgroundTransparency = 1
    bottomActions.Parent = rightCol

    локальная функция createBottomButton(textKey, posXScale, strokeColor, onClick)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.48, 0, 1, 0)
        btn.Position = UDim2.new(posXScale, 0, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        btn.Text = langDict[currentLang][textKey]
        btn.TextColor3 = Color3.fromRGB(220, 220, 220)
        btn.TextSize = 10
        btn.Font = Enum.Font.GothamBold
        btn.TextWrapped = true
        btn.Parent = bottomActions

        local cornerBtn = Instance.new("UICorner")
        cornerBtn.CornerRadius = UDim.new(0, 6)
        cornerBtn.Parent = btn

        local stroke = Instance.new("UIStroke")
        stroke.Color = strokeColor
        stroke.Thickness = 1.1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        stroke.Parent = btn

        btn.MouseButton1Click:Connect(function()
            if onClick then onClick() end
        конец)

        return btn, function()
            btn.Text = langDict[currentLang][textKey]
        конец
    конец

    local _, refreshRejoinText = createBottomButton("rejoin", 0, Color3.fromRGB(200, 50, 50), function()
        local ts = game:GetService("TeleportService")
        ts:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
    конец)

    local _, refreshSmallServerText = createBottomButton("smallServer", 0.52, Color3.fromRGB(180, 130, 30), function()
        task.spawn(function())
            локальный успех, результат = pcall(function())
                local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
                return HttpService:JSONDecode(game:HttpGet(url))
            конец)

            если успех и результат и данные результата тогда
                for _, server in ipairs(result.data) do
                    если server.playing и server.maxPlayers и server.playing < server.maxPlayers и server.id ~= game.JobId тогда
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, player)
                        перерыв
                    конец
                конец
            иначе
                TeleportService:Teleport(game.PlaceId, player)
            конец
        конец)
    конец)

    локальная функция refreshWideMenuLang()
        propTitle.Text = langDict[currentLang].playerProps
        actTitle.Text = langDict[currentLang].playerActions
        for _, fn in ipairs(sliderUpdaters) do
            fn()
        конец
        refreshRejoinText()
        refreshSmallServerText()
    конец

    return menu, stroke, refreshWideMenuLang
конец

-- [ЦЕНТРАЛЬНОЕ МОДАЛЬНОЕ ОКНО СО ВКЛАДКАМИ]
local getModalTargetSize = function() return UDim2.new(0, 480, 0, 310) end
local applySidebarVisualState = nil

локальная функция createCenterModal()
    local isSidebarExpanded = false

    getModalTargetSize = function()
        return isSidebarExpanded and UDim2.new(0, 580, 0, 310) or UDim2.new(0, 480, 0, 310)
    конец

    local modal = Instance.new("Frame")
    modal.Name = "CenterModal"
    modal.Size = UDim2.new(0, 0, 0, 0)
    modal.Position = UDim2.new(0.5, 0, 0.5, 0)
    modal.AnchorPoint = Vector2.new(0.5, 0.5)
    modal.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    modal.BorderSizePixel = 0
    modal.ClipsDescendants = true
    modal.Visible = false
    modal.Active = true
    modal.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = modal

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(45, 45, 45)
    stroke.Thickness = 1.2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    stroke.Parent = модальное окно

    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 40)
    topBar.BackgroundTransparency = 1
    topBar.Parent = модальное окно

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(0, 200, 1, 0)
    titleLabel.Position = UDim2.new(0, 16, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "Metaforce"
    titleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
    titleLabel.TextSize = 16
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = topBar

    local versionLabel = Instance.new("TextLabel")
    versionLabel.Size = UDim2.new(0, 50, 1, 0)
    versionLabel.Position = UDim2.new(0, 102, 0, 1)
    versionLabel.BackgroundTransparency = 1
    versionLabel.Text = "1.3"
    versionLabel.TextColor3 = Color3.fromRGB(145, 145, 145)
    versionLabel.TextSize = 12
    versionLabel.Font = Enum.Font.GothamBold
    versionLabel.TextXAlignment = Enum.TextXAlignment.Left
    versionLabel.Parent = topBar

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, -24, 0, 2)
    divider.Position = UDim2.new(0, 12, 0, 40)
    divider.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    divider.BorderSizePixel = 0
    divider.Parent = modal

    local dividerGrad = Instance.new("UIGradient")
    dividerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 65, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(115, 35, 215)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 65, 255))
    })
    dividerGrad.Enabled = false
    dividerGrad.Parent = divider

    local sideMenu = Instance.new("Frame")
    sideMenu.Name = "SideMenu"
    sideMenu.Size = UDim2.new(0, 36, 1, -55)
    SideMenu.Position = UDim2.new(0, 12, 0, 48)
    sideMenu.BackgroundTransparency = 1
    sideMenu.ClipsDescendants = true
    sideMenu.Parent = модальное окно

    local sideLayout = Instance.new("UIListLayout")
    sideLayout.FillDirection = Enum.FillDirection.Vertical
    sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    sideLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    sideLayout.Padding = UDim.new(0, 8)
    sideLayout.Parent = sideMenu

    local contentContainer = Instance.new("Frame")
    contentContainer.Name = "ContentContainer"
    contentContainer.Size = UDim2.new(1, -65, 1, -55)
    contentContainer.Position = UDim2.new(0, 58, 0, 48)
    contentContainer.BackgroundTransparency = 1
    contentContainer.Parent = modal

    локальные вкладки = {}
    local activeTabName = "Info"

    локальная функция createTabContent(name)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundTransparency = 1
        frame.BorderSizePixel = 0
        frame.Visible = false
        frame.Parent = contentContainer
        
        tabs[name] = frame
        return frame
    конец

    local tabInfo = createTabContent("Info")
    local infoText = Instance.new("TextLabel")
    infoText.Size = UDim2.new(1, 0, 1, 0)
    infoText.Position = UDim2.new(0, 0, 0, 0)
    infoText.BackgroundTransparency = 1
    infoText.Text = langDict[currentLang].welcome
    infoText.TextColor3 = Color3.fromRGB(200, 200, 200)
    infoText.TextSize = 13
    infoText.Font = Enum.Font.GothamMedium
    infoText.TextWrapped = true
    infoText.TextXAlignment = Enum.TextXAlignment.Left
    infoText.TextYAlignment = Enum.TextYAlignment.Top
    infoText.Parent = tabInfo

    local tabFarm = createTabContent("Farm")
    local farmScroll = Instance.new("ScrollingFrame")
    farmScroll.Size = UDim2.new(1, 0, 1, 0)
    farmScroll.BackgroundTransparency = 1
    farmScroll.BorderSizePixel = 0
    farmScroll.ScrollBarThickness = 4
    farmScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    farmScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    farmScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    farmScroll.Parent = tabFarm

    local farmList = Instance.new("UIListLayout")
    farmList.FillDirection = Enum.FillDirection.Vertical
    farmList.SortOrder = Enum.SortOrder.LayoutOrder
    farmList.Padding = UDim.new(0, 8)
    farmList.Parent = farmScroll

    local farmPad = Instance.new("UIPadding")
    farmPad.PaddingBottom = UDim.new(0, 10)
    farmPad.Parent = farmScroll
    
    local farmOrder = 0
    локальная функция nextFarmOrder()
        farmOrder += 1
        return farmOrder
    конец

    local toggleRefs = {}

    локальная функция createToggle(parent, titleKey, callback, initialState, customOrder)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 32)
        btn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.LayoutOrder = customOrder or nextFarmOrder()
        btn.Parent = родительский элемент

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = btn

        local s = Instance.new("UIStroke")
        s.Color = Color3.fromRGB(40, 40, 40)
        Толщина = 1.1
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = btn

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -12, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = langDict[currentLang][titleKey] or titleKey
        lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
        lbl.TextSize = 12
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = btn

        локальное состояние = начальное состояние == true
        локальная функция applyVisualState(isOn, instant)
            local pal = getThemePalette(currentTheme)
            local dr = instant и 0 или 0.2
            если isOn, то
                TweenService:Create(btn, TweenInfo.new(dur), {BackgroundColor3 = pal.activeBg}):Play()
                TweenService:Create(s, TweenInfo.new(dur), {Thickness = 1.5, Color = pal.activeStroke}):Play()
                TweenService:Create(lbl, TweenInfo.new(dur), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
            иначе
                TweenService:Create(btn, TweenInfo.new(dur), {BackgroundColor3 = pal.offBg}):Play()
                TweenService:Create(s, TweenInfo.new(dur), {Thickness = 1.1, Color = pal.offStroke}):Play()
                TweenService:Create(lbl, TweenInfo.new(dur), {TextColor3 = Color3.fromRGB(200, 200, 200)}):Play()
            конец
        конец

        applyVisualState(state, true)

        btn.MouseButton1Click:Connect(function()
            штат = не штат
            applyVisualState(state, false)
            если callback then callback(state, lbl) end
        конец)

        table.insert(toggleRefs, {
            Кнопка = btn,
            Обводка = s,
            Метка = lbl,
            TitleKey = titleKey,
            GetState = function() return state end,
            RefreshVisual = function() applyVisualState(state, true) end
        })

        return btn, s, lbl
    конец

    createToggle(farmScroll, "autoFarm", function(v)
        autoFarmTurn = v
        env.AutoFarmTurn = v
        если не v, то
            waitingForFarm = false
            isAggroed = false
        конец
    конец)

    createToggle(farmScroll, "autoItemFarm", function(_)
    конец)

    createToggle(farmScroll, "autoAttack", function(v)
        autoAttackTurn = v
        env.AutoAttackTurn = v
    конец)

    createToggle(farmScroll, "autoReady", function(v)
        autoReadyTurn = v
        env.AutoReadyTurn = v
        readyGoalPos = nil
        если v, то
            cachedReadyZone = findReadyZone()
            stepAutoReadyWalk()
        конец
    конец)

    -- [РАСКРЫВАЕМЫЙ БЛОК AUTO KEY / АВТО КНОПКА ПРЯМО ПОД КНОПКОЙ ВНУТРИ ФЕРМА]
    local keysExpandOrder = nextFarmOrder()
    local keysDrawerOrder = nextFarmOrder()

    local keysDropdownOpen = false
    local keysExpandBtn = Instance.new("TextButton")
    keysExpandBtn.Size = UDim2.new(1, 0, 0, 32)
    keysExpandBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    keysExpandBtn.Text = ""
    keysExpandBtn.AutoButtonColor = false
    keysExpandBtn.LayoutOrder = keysExpandOrder
    keysExpandBtn.Parent = farmScroll

    local keysExpandCorner = Instance.new("UICorner")
    keysExpandCorner.CornerRadius = UDim.new(0, 6)
    keysExpandCorner.Parent = keysExpandBtn

    local keysExpandStroke = Instance.new("UIStroke")
    keysExpandStroke.Color = Color3.fromRGB(40, 40, 40)
    keysExpandStroke.Thickness = 1.1
    keysExpandStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    keysExpandStroke.Parent = keysExpandBtn

    local keysExpandLbl = Instance.new("TextLabel")
    keysExpandLbl.Size = UDim2.new(1, -36, 1, 0)
    keysExpandLbl.Position = UDim2.new(0, 12, 0, 0)
    keysExpandLbl.BackgroundTransparency = 1
    keysExpandLbl.Text = langDict[currentLang].autoKey
    keyExpandLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    keysExpandLbl.TextSize = 12
    keysExpandLbl.Font = Enum.Font.GothamMedium
    keysExpandLbl.TextXAlignment = Enum.TextXAlignment.Left
    keysExpandLbl.Parent = keysExpandBtn

    local keysArrowLbl = Instance.new("TextLabel")
    keysArrowLbl.Size = UDim2.new(0, 24, 1, 0)
    keysArrowLbl.Position = UDim2.new(1, -28, 0, 0)
    keysArrowLbl.BackgroundTransparency = 1
    keysArrowLbl.Text = "▼"
    keysArrowLbl.TextColor3 = Color3.fromRGB(160, 160, 160)
    keysArrowLbl.TextSize = 10
    keysArrowLbl.Font = Enum.Font.GothamBold
    keysArrowLbl.Parent = keysExpandBtn

    local keysDrawer = Instance.new("Frame")
    keysDrawer.Size = UDim2.new(1, 0, 0, 0)
    keysDrawer.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    keysDrawer.BorderSizePixel = 0
    keysDrawer.ClipsDescendants = true
    keysDrawer.Visible = false
    keysDrawer.LayoutOrder = keysDrawerOrder
    keysDrawer.Parent = farmScroll

    local keysDrawerCorner = Instance.new("UICorner")
    keysDrawerCorner.CornerRadius = UDim.new(0, 6)
    keysDrawerCorner.Parent = keysDrawer

    local keysDrawerStroke = Instance.new("UIStroke")
    keysDrawerStroke.Color = Color3.fromRGB(36, 36, 36)
    keysDrawerStroke.Thickness = 1
    keysDrawerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    keysDrawerStroke.Parent = keysDrawer

    local keysDrawerPad = Instance.new("UIPadding")
    keysDrawerPad.PaddingTop = UDim.new(0, 8)
    keysDrawerPad.PaddingBottom = UDim.new(0, 8)
    keysDrawerPad.PaddingLeft = UDim.new(0, 8)
    keysDrawerPad.PaddingRight = UDim.new(0, 8)
    keysDrawerPad.Parent = keysDrawer

    local keysDrawerList = Instance.new("UIListLayout")
    keysDrawerList.FillDirection = Enum.FillDirection.Vertical
    keysDrawerList.SortOrder = Enum.SortOrder.LayoutOrder
    keysDrawerList.Padding = UDim.new(0, 6)
    keysDrawerList.Parent = keysDrawer

    local drawerExpandedHeight = 32 + (#keyOrder * 78) + (#keyOrder * 6) + 16

    локальная функция refreshKeysExpandVisual(instant)
        local pal = getThemePalette(currentTheme)
        local dr = instant и 0 или 0.2
        если keysDropdownOpen тогда
            keysArrowLbl.Text = "▲"
            TweenService:Create(keysExpandBtn, TweenInfo.new(dur), {BackgroundColor3 = pal.activeBg}):Play()
            TweenService:Create(keysExpandStroke, TweenInfo.new(dur), {Thickness = 1.4, Color = pal.activeStroke}):Play()
            TweenService:Create(keysExpandLbl, TweenInfo.new(dur), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        иначе
            keysArrowLbl.Text = "▼"
            TweenService:Create(keysExpandBtn, TweenInfo.new(dur), {BackgroundColor3 = pal.offBg}):Play()
            TweenService:Create(keysExpandStroke, TweenInfo.new(dur), {Thickness = 1.1, Color = pal.offStroke}):Play()
            TweenService:Create(keysExpandLbl, TweenInfo.new(dur), {TextColor3 = Color3.fromRGB(200, 200, 200)}):Play()
        конец
    конец

    local masterKeyBtn = Instance.new("TextButton")
    masterKeyBtn.Size = UDim2.new(1, 0, 0, 32)
    masterKeyBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
    masterKeyBtn.Text = ""
    masterKeyBtn.AutoButtonColor = false
    masterKeyBtn.LayoutOrder = 1
    masterKeyBtn.Parent = keysDrawer

    local masterKeyCorner = Instance.new("UICorner")
    masterKeyCorner.CornerRadius = UDim.new(0, 6)
    masterKeyCorner.Parent = masterKeyBtn

    local masterKeyStroke = Instance.new("UIStroke")
    masterKeyStroke.Color = Color3.fromRGB(45, 45, 45)
    masterKeyStroke.Thickness = 1.1
    masterKeyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    masterKeyStroke.Parent = masterKeyBtn

    local masterKeyLbl = Instance.new("TextLabel")
    masterKeyLbl.Size = UDim2.new(1, -12, 1, 0)
    masterKeyLbl.Position = UDim2.new(0, 12, 0, 0)
    masterKeyLbl.BackgroundTransparency = 1
    masterKeyLbl.Text = langDict[currentLang].autoKeyMasterOff
    masterKeyLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
    masterKeyLbl.TextSize = 12
    masterKeyLbl.Font = Enum.Font.GothamBold
    masterKeyLbl.TextXAlignment = Enum.TextXAlignment.Left
    masterKeyLbl.Parent = masterKeyBtn

    локальная функция updateMasterKeyVisual(isOn)
        local pal = getThemePalette(currentTheme)
        local dict = langDict[currentLang]
        если isOn, то
            masterKeyBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 110)
            masterKeyStroke.Color = Color3.fromRGB(40, 220, 165)
            masterKeyLbl.Text = dict.autoKeyMasterOn
            masterKeyLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        иначе
            masterKeyBtn.BackgroundColor3 = pal.offBg
            masterKeyStroke.Color = pal.offStroke
            masterKeyLbl.Text = dict.autoKeyMasterOff
            masterKeyLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
        конец
    конец

    masterKeyBtn.MouseButton1Click:Connect(function()
        autoKeysMasterTurn = не autoKeysMasterTurn
        env.AutoKeysMasterTurn = autoKeysMasterTurn
        если autoKeysMasterTurn тогда
            local now = os.clock()
            for _, kName in ipairs(keyOrder) do
                keyConfigs[kName].lastPress = now - keyConfigs[kName].delay
            конец
        конец
        updateMasterKeyVisual(autoKeysMasterTurn)
    конец)

    local presetValues ​​= {1, 5, 10, 20, 30}
    local minDelay, maxDelay, stepDelay = 0.1, 30.0, 0.1
    local slotVisualUpdaters = {}

    for idx, kName in ipairs(keyOrder) do
        local cfg = keyConfigs[kName]

        local slotFrame = Instance.new("Frame")
        slotFrame.Size = UDim2.new(1, 0, 0, 78)
        slotFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        slotFrame.BorderSizePixel = 0
        slotFrame.Active = true
        slotFrame.LayoutOrder = idx + 1
        slotFrame.Parent = keysDrawer

        локальный slotCorner = Instance.new("UICorner")
        slotCorner.CornerRadius = UDim.new(0, 6)
        slotCorner.Parent = slotFrame

        local slotStroke = Instance.new("UIStroke")
        slotStroke.Color = Color3.fromRGB(38, 38, 38)
        slotStroke.Thickness = 1
        slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        slotStroke.Parent = slotFrame

        local kBtn = Instance.new("TextButton")
        kBtn.Size = UDim2.new(1, -12, 0, 22)
        kBtn.Position = UDim2.new(0, 6, 0, 5)
        kBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        kBtn.Text = kName .. " : OFF"
        kBtn.TextColor3 = Color3.fromRGB(205, 205, 205)
        kBtn.TextSize = 11
        kBtn.Font = Enum.Font.GothamBold
        kBtn.AutoButtonColor = false
        kBtn.Parent = slotFrame

        local kBtnCorner = Instance.new("UICorner")
        kBtnCorner.CornerRadius = UDim.new(0, 5)
        kBtnCorner.Parent = kBtn

        local kBtnStroke = Instance.new("UIStroke")
        kBtnStroke.Color = Color3.fromRGB(50, 50, 50)
        kBtnStroke.Thickness = 1
        kBtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        kBtnStroke.Parent = kBtn

        локальная функция refreshKeyBtnState()
            local pal = getThemePalette(currentTheme)
            local dict = langDict[currentLang]
            local suffix = cfg.enabled and dict.keyOnSuffix or dict.keyOffSuffix
            Если cfg.enabled, то
                kBtn.BackgroundColor3 = pal.activeBg
                kBtnStroke.Color = pal.activeStroke
                kBtn.Text = kName .. " : " .. суффикс
                kBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            иначе
                kBtn.BackgroundColor3 = pal.offBg
                kBtnStroke.Color = pal.offStroke
                kBtn.Text = kName .. " : " .. суффикс
                kBtn.TextColor3 = Color3.fromRGB(205, 205, 205)
            конец
        конец

        kBtn.MouseButton1Click:Connect(function()
            cfg.enabled = not cfg.enabled
            Если cfg.enabled, то
                cfg.lastPress = os.clock() - cfg.delay
            конец
            refreshKeyBtnState()
        конец)

        local sliderBg = Instance.new("Frame")
        sliderBg.Size = UDim2.new(1, -12, 0, 18)
        sliderBg.Position = UDim2.new(0, 6, 0, 31)
        sliderBg.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        sliderBg.BorderSizePixel = 0
        sliderBg.Active = true
        sliderBg.Parent = slotFrame

        local sliderBgCorner = Instance.new("UICorner")
        sliderBgCorner.CornerRadius = UDim.new(0, 5)
        sliderBgCorner.Parent = sliderBg

        local sliderBgStroke = Instance.new("UIStroke")
        sliderBgStroke.Color = Color3.fromRGB(42, 42, 42)
        sliderBgStroke.Thickness = 1
        sliderBgStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        sliderBgStroke.Parent = sliderBg

        local sliderFill = Instance.new("Frame")
        sliderFill.BackgroundColor3 = Color3.fromRGB(225, 125, 35)
        sliderFill.BorderSizePixel = 0
        sliderFill.Parent = sliderBg

        local sliderFillCorner = Instance.new("UICorner")
        sliderFillCorner.CornerRadius = UDim.new(0, 5)
        sliderFillCorner.Parent = sliderFill

        local sliderLbl = Instance.new("TextLabel")
        sliderLbl.Size = UDim2.new(1, -12, 1, 0)
        sliderLbl.Position = UDim2.new(0, 6, 0, 0)
        sliderLbl.BackgroundTransparency = 1
        слайдерLbl.TextColor3 = Color3.fromRGB(235, 235, 235)
        sliderLbl.TextSize = 10
        sliderLbl.Font = Enum.Font.GothamMedium
        sliderLbl.TextXAlignment = Enum.TextXAlignment.Left
        sliderLbl.ZIndex = 2
        sliderLbl.Parent = sliderBg

        local presetRow = Instance.new("Frame")
        presetRow.Size = UDim2.new(1, -12, 0, 18)
        presetRow.Position = UDim2.new(0, 6, 0, 53)
        presetRow.BackgroundTransparency = 1
        presetRow.Parent = slotFrame

        local presetLayout = Instance.new("UIListLayout")
        presetLayout.FillDirection = Enum.FillDirection.Horizontal
        presetLayout.Padding = UDim.new(0, 4)
        presetLayout.Parent = presetRow

        local presetBtns = {}

        локальная функция setDelayValue(newVal)
            local pal = getThemePalette(currentTheme)
            local snapped = math.clamp(math.floor((newVal / stepDelay) + 0.5) * stepDelay, minDelay, maxDelay)
            cfg.delay = snapped
            локальное соотношение = (привязанность - минимальная задержка) / (максимальная задержка - минимальная задержка)
            sliderFill.Size = UDim2.new(ratio, 0, 1, 0)
            sliderLbl.Text = string.format(langDict[currentLang].delayPrefix, snapped)

            for pVal, pBtn in pairs(presetBtns) do
                если math.abs(snapped - pVal) < 0.01 тогда
                    pBtn.BackgroundColor3 = pal.accentFill
                    pBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                иначе
                    pBtn.BackgroundColor3 = pal.offBg
                    pBtn.TextColor3 = Color3.fromRGB(190, 190, 190)
                конец
            конец
        конец

        for _, pVal in ipairs(presetValues) do
            local pBtn = Instance.new("TextButton")
            pBtn.Size = UDim2.new(0.2, -3.2, 1, 0)
            pBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
            pBtn.Text = tostring(pVal)
            pBtn.TextColor3 = Color3.fromRGB(190, 190, 190)
            pBtn.TextSize = 10
            pBtn.Font = Enum.Font.GothamBold
            pBtn.AutoButtonColor = false
            pBtn.Parent = presetRow

            local pCorner = Instance.new("UICorner")
            pCorner.CornerRadius = UDim.new(0, 4)
            pCorner.Parent = pBtn

            presetBtns[pVal] = pBtn

            pBtn.MouseButton1Click:Connect(function()
                setDelayValue(pVal)
            конец)
        конец

        setDelayValue(cfg.delay)

        table.insert(slotVisualUpdaters, function())
            local pal = getThemePalette(currentTheme)
            slotFrame.BackgroundColor3 = pal.slotBg
            slotStroke.Color = pal.slotStroke
            sliderBg.BackgroundColor3 = pal.sliderBg
            sliderFill.BackgroundColor3 = pal.accentFill
            refreshKeyBtnState()
            setDelayValue(cfg.delay)
        конец)

        local draggingDelay = false
        локальная функция applyDelayFromInput(input)
            if sliderBg.AbsoluteSize.X <= 0 then return end
            local rel = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
            local rawVal = minDelay + (maxDelay - minDelay) * rel
            setDelayValue(rawVal)
        конец

        sliderBg.InputBegan:Connect(function(input)
            если input.UserInputType == Enum.UserInputType.MouseButton1 или input.UserInputType == Enum.UserInputType.Touch тогда
                draggingDelay = true
                sliderDraggingActive = true
                applyDelayFromInput(input)
            конец
        конец)

        trackConnection(UserInputService.InputEnded:Connect(function(input)
            если input.UserInputType == Enum.UserInputType.MouseButton1 или input.UserInputType == Enum.UserInputType.Touch тогда
                Если draggingDelay, то
                    draggingDelay = false
                    sliderDraggingActive = false
                конец
            конец
        конец))

        trackConnection(UserInputService.InputChanged:Connect(function(input)
            Если draggingDelay и (input.UserInputType == Enum.UserInputType.MouseMovement или input.UserInputType == Enum.UserInputType.Touch), то
                applyDelayFromInput(input)
            конец
        конец))
    конец

    keysExpandBtn.MouseButton1Click:Connect(function()
        keysDropdownOpen = not keysDropdownOpen
        refreshKeysExpandVisual(false)
        если keysDropdownOpen тогда
            keysDrawer.Visible = true
            TweenService:Create(keysDrawer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Размер = UDim2.new(1, 0, 0, drawerExpandedHeight)
            }):Play()
        иначе
            local closeTween = TweenService:Create(keysDrawer, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Размер = UDim2.new(1, 0, 0, 0)
            })
            closeTween:Play()
            closeTween.Completed:Connect(function()
                if not keysDropdownOpen then
                    keysDrawer.Visible = false
                конец
            конец)
        конец
    конец)

    local tabVisuals = createTabContent("Visuals")
    local visualsScroll = Instance.new("ScrollingFrame")
    visualsScroll.Size = UDim2.new(1, 0, 1, 0)
    visualsScroll.BackgroundTransparency = 1
    visualsScroll.BorderSizePixel = 0
    visualsScroll.ScrollBarThickness = 4
    visualsScroll.CanvasSize = UDim2.new(0, 0, 0, 120)
    visualsScroll.Parent = tabVisuals

    local visualsList = Instance.new("UIListLayout")
    visualsList.FillDirection = Enum.FillDirection.Vertical
    visualsList.Padding = UDim.new(0, 6)
    visualsList.Parent = visualsScroll
    
    createToggle(visualsScroll, "playerEsp", function(v)
        othersEspActive = v
        env.OthersEspActive = v
        updateOthersEsp()
    конец)

    createToggle(visualsScroll, "mobEsp", function(v)
        mobEspActive = v
        env.MobEspActive = v
        refreshMobEsp()
    конец)

    createToggle(visualsScroll, "meEsp", function(v)
        env.MeEspActive = v
        updateMeEsp(v)
    конец)

    -- [ВКЛАДКА ГОЛОСОВАНИЯ / ВЫБОР РЕЖИМОВ]
    local tabVoting = createTabContent("Voting")
    
    local voteToggleBtn, _, voteToggleLbl = createToggle(tabVoting, "autoVoteOff", function(v, lblObj)
        autoVoteTurn = v
        env.AutoVoteTurn = v
        local targetLbl = lblObj or voteToggleLbl
        если targetLbl, то
            targetLbl.Text = autoVoteTurn и langDict[currentLang].autoVoteOn или langDict[currentLang].autoVoteOff
        конец
    конец)
    voteToggleBtn.Size = UDim2.new(1, 0, 0, 32)
    voteToggleBtn.Position = UDim2.new(0, 0, 0, 0)

    local modesScroll = Instance.new("ScrollingFrame")
    modesScroll.Size = UDim2.new(1, 0, 1, -40)
    modesScroll.Position = UDim2.new(0, 0, 0, 40)
    modesScroll.BackgroundTransparency = 1
    modesScroll.BorderSizePixel = 0
    modesScroll.ScrollBarThickness = 4
    modesScroll.CanvasSize = UDim2.new(0, 0, 0, #voteModesList * 36)
    modesScroll.Parent = tabVoting

    local modesListLayout = Instance.new("UIListLayout")
    modesListLayout.FillDirection = Enum.FillDirection.Vertical
    modesListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    modesListLayout.Padding = UDim.new(0, 6)
    modesListLayout.Parent = modesScroll

    local voteButtonsMap = {}

    локальная функция refreshVoteButtonsVisual()
        local pal = getThemePalette(currentTheme)
        for mName, data in pairs(voteButtonsMap) do
            local isSel = (mName == selectedVoteMode)
            data.Button.BackgroundColor3 = isSel and pal.activeBg or pal.offBg
            data.Button.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
            data.Stroke.Color = isSel and pal.activeStroke or pal.offStroke
        конец
    конец

    for i, mode in ipairs(voteModesList) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 30)
        b.BackgroundColor3 = (selectedVoteMode == mode) and Color3.fromRGB(0, 120, 215) or Color3.fromRGB(22, 22, 22)
        b.Text = "🗳️ " .. mode
        b.TextColor3 = (selectedVoteMode == mode) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        b.Font = Enum.Font.GothamMedium
        b.TextSize = 12
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.LayoutOrder = i
        b.Parent = modesScroll

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b

        local s = Instance.new("UIStroke")
        s.Color = (selectedVoteMode == mode) and Color3.fromRGB(50, 200, 255) or Color3.fromRGB(40, 40, 40)
        Толщина = 1.1
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = b

        voteButtonsMap[mode] = {Button = b, Stroke = s}

        b.MouseButton1Click:Connect(function()
            selectedVoteMode = режим
            refreshVoteButtonsVisual()
        конец)
    конец

    -- [НАСТРОЙКИ ВКЛАДКИ: ВЫПАДАЮЩИЕ МЕНЮ ТЕМЫ И ЯЗЫКА]
    local tabSettings = createTabContent("Settings")
    local settingsScroll = Instance.new("ScrollingFrame")
    settingsScroll.Size = UDim2.new(1, 0, 1, 0)
    settingsScroll.BackgroundTransparency = 1
    settingsScroll.BorderSizePixel = 0
    settingsScroll.ScrollBarThickness = 4
    settingsScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    settingsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    settingsScroll.Parent = tabSettings

    local settingsList = Instance.new("UIListLayout")
    settingsList.FillDirection = Enum.FillDirection.Vertical
    settingsList.SortOrder = Enum.SortOrder.LayoutOrder
    settingsList.Padding = UDim.new(0, 8)
    settingsList.Parent = settingsScroll

    local settingsPad = Instance.new("UIPadding")
    settingsPad.PaddingBottom = UDim.new(0, 12)
    settingsPad.Parent = settingsScroll

    createToggle(settingsScroll, "antiAfk", function(v)
        если v, то
            если env.VaisAntiAfkConnection тогда
                env.VaisAntiAfkConnection:Disconnect()
            конец
            local vu = game:GetService("VirtualUser")
            env.VaisAntiAfkConnection = trackConnection(player.Idled:Connect(function())
                if not isSessionActive() then return end
                vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                task.wait(1)
                vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            конец))
        иначе
            если env.VaisAntiAfkConnection тогда
                env.VaisAntiAfkConnection:Disconnect()
                env.VaisAntiAfkConnection = nil
            конец
        конец
    конец, false, 1)

    createToggle(settingsScroll, "reset", function(v)
        autoResetEnabled = v
        env.AutoResetEnabled = v
        если v, то
            armSpawnGrace(1.2)
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and os.clock() >= spawnGraceUntil and isLowHealth(hum) then
                triggerCharacterReset(hum)
            конец
        конец
    end, false, 2)

    локальная функция createDropdownMenu(optionsList, getCurrentId, getOptionLabel, getHeaderLabel, onSelectOption, orderIdx)
        local isOpen = false
        local rowHeight = 28
        local expandedHeight = 32 + (#optionsList * (rowHeight + 4)) + 10

        локальный контейнер = Instance.new("Frame")
        container.Size = UDim2.new(1, 0, 0, 32)
        container.BackgroundTransparency = 1
        container.ClipsDescendants = false
        container.LayoutOrder = orderIdx
        container.Parent = settingsScroll

        local headerBtn = Instance.new("TextButton")
        headerBtn.Size = UDim2.new(1, 0, 0, 32)
        headerBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        headerBtn.Text = ""
        headerBtn.AutoButtonColor = false
        headerBtn.Parent = container

        local hCorner = Instance.new("UICorner")
        hCorner.CornerRadius = UDim.new(0, 6)
        hCorner.Parent = headerBtn

        локальный hStroke = Instance.new("UIStroke")
        hStroke.Color = Color3.fromRGB(60, 60, 60)
        hStroke.Thickness = 1.1
        hStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        hStroke.Parent = headerBtn

        local hLbl = Instance.new("TextLabel")
        hLbl.Size = UDim2.new(1, -34, 1, 0)
        hLbl.Position = UDim2.new(0, 12, 0, 0)
        hLbl.BackgroundTransparency = 1
        hLbl.Text = ""
        hLbl.TextColor3 = Цвет3.fromRGB(235, 235, 235)
        hLbl.TextSize = 12
        hLbl.Font = Enum.Font.GothamBold
        hLbl.TextXAlignment = Enum.TextXAlignment.Left
        hLbl.Parent = headerBtn

        local arrowLbl = Instance.new("TextLabel")
        arrowLbl.Size = UDim2.new(0, 24, 1, 0)
        arrowLbl.Position = UDim2.new(1, -28, 0, 0)
        arrowLbl.BackgroundTransparency = 1
        arrowLbl.Text = "▼"
        стрелкаLbl.TextColor3 = Color3.fromRGB(180, 180, 180)
        arrowLbl.TextSize = 10
        arrowLbl.Font = Enum.Font.GothamBold
        arrowLbl.Parent = headerBtn

        local listFrame = Instance.new("Frame")
        listFrame.Size = UDim2.new(1, 0, 0, 0)
        listFrame.Position = UDim2.new(0, 0, 0, 36)
        listFrame.BackgroundColor3 = Color3.fromRGB(19, 19, 19)
        listFrame.BorderSizePixel = 0
        listFrame.ClipsDescendants = true
        listFrame.Visible = false
        listFrame.ZIndex = 5
        listFrame.Parent = container

        local lCorner = Instance.new("UICorner")
        lCorner.CornerRadius = UDim.new(0, 6)
        lCorner.Parent = listFrame

        local lStroke = Instance.new("UIStroke")
        lStroke.Color = Color3.fromRGB(60, 60, 60)
        lStroke.Thickness = 1
        lStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        lStroke.Parent = listFrame

        local lPad = Instance.new("UIPadding")
        lPad.PaddingTop = UDim.new(0, 5)
        lPad.PaddingBottom = UDim.new(0, 5)
        lPad.PaddingLeft = UDim.new(0, 6)
        lPad.PaddingRight = UDim.new(0, 6)
        lPad.Parent = listFrame

        local lLayout = Instance.new("UIListLayout")
        lLayout.FillDirection = Enum.FillDirection.Vertical
        lLayout.Padding = UDim.new(0, 4)
        lLayout.Parent = listFrame

        local optionButtons = {}

        for _, optId in ipairs(optionsList) do
            local optBtn = Instance.new("TextButton")
            optBtn.Size = UDim2.new(1, 0, 0, rowHeight)
            optBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
            optBtn.Text = ""
            optBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
            optBtn.TextSize = 11
            optBtn.Font = Enum.Font.GothamBold
            optBtn.AutoButtonColor = false
            optBtn.ZIndex = 6
            optBtn.Parent = listFrame

            local oCorner = Instance.new("UICorner")
            oCorner.CornerRadius = UDim.new(0, 5)
            oCorner.Parent = optBtn

            локальный oStroke = Instance.new("UIStroke")
            oStroke.Color = Color3.fromRGB(50, 50, 50)
            oStroke.Thickness = 1
            oStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            oStroke.Parent = optBtn

            optionButtons[optId] = {Btn = optBtn, Stroke = oStroke}

            optBtn.MouseButton1Click:Connect(function()
                onSelectOption(optId)
                isOpen = false
                arrowLbl.Text = "▼"
                listFrame.Visible = false
                listFrame.Size = UDim2.new(1, 0, 0, 0)
                container.Size = UDim2.new(1, 0, 0, 32)
            конец)
        конец

        headerBtn.MouseButton1Click:Connect(function()
            isOpen = not isOpen
            Если isOpen, то
                arrowLbl.Text = "▲"
                listFrame.Visible = true
                container.Size = UDim2.new(1, 0, 0, expandedHeight)
                TweenService:Create(listFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Размер = UDim2.new(1, 0, 0, expandedHeight - 36)
                }):Play()
            иначе
                arrowLbl.Text = "▼"
                container.Size = UDim2.new(1, 0, 0, 32)
                local tw = TweenService:Create(listFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Размер = UDim2.new(1, 0, 0, 0)
                })
                tw:Play()
                tw.Completed:Connect(function()
                    если isOpen, то
                        listFrame.Visible = false
                    конец
                конец)
            конец
        конец)

        локальная функция refreshVisual()
            local pal = getThemePalette(currentTheme)
            local activeId = getCurrentId()
            hLbl.Text = getHeaderLabel() .. ": " .. getOptionLabel(activeId)
            headerBtn.BackgroundColor3 = pal.dropdownBg
            hStroke.Color = pal.dropdownStroke
            listFrame.BackgroundColor3 = pal.dropdownListBg
            lStroke.Color = pal.dropdownStroke

            для optId данные в парах (optionButtons) делают
                локальный isSel = (optId == activeId)
                data.Btn.Text = getOptionLabel(optId)
                data.Btn.BackgroundColor3 = isSel and pal.activeBg or pal.offBg
                data.Btn.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(215, 215, 215)
                data.Stroke.Color = isSel and pal.activeStroke or pal.offStroke
            конец
        конец

        return refreshVisual
    конец

    local refreshThemeDropdown = createDropdownMenu(
        {"Черный", "Фиолетовый", "Красный", "Зеленый"},
        function() return currentTheme end,
        function(optId) return themeNames[currentLang][optId] or optId end,
        function() return langDict[currentLang].themeLabel end,
        function(optId)
            currentTheme = optId
            если applyThemeAndLang then
                applyThemeAndLang()
            конец
        конец,
        3
    )

    local refreshLangDropdown = createDropdownMenu(
        {"en", "ru"},
        function() return currentLang end,
        function(optId) return langNames[currentLang][optId] or optId end,
        function() возвращает langDict[currentLang].langLabel end,
        function(optId)
            currentLang = optId
            если applyThemeAndLang then
                applyThemeAndLang()
            конец
        конец,
        4
    )

    local allSideButtons = {}

    локальная функция refreshSideButtonsVisual()
        local pal = getThemePalette(currentTheme)
        for _, item in ipairs(allSideButtons) do
            local isAct = (item.TabName == activeTabName)
            item.Button.BackgroundColor3 = isAct and pal.activeBg or pal.offBg
            item.IconLabel.TextColor3 = isAct and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 190)
            item.TitleLabel.TextColor3 = isAct and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 190)
            item.Stroke.Color = isAct and pal.activeStroke or pal.offStroke
            если item.LabelKey и langDict[currentLang][item.LabelKey] тогда
                item.TitleLabel.Text = langDict[currentLang][item.LabelKey]
            конец
        конец
    конец

    локальная функция createSideTab(iconSymbol, isHighlighted, targetTabName, labelKey)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 32, 0, 32)
        btn.BackgroundColor3 = isHighlighted and Color3.fromRGB(0, 162, 232) or Color3.fromRGB(22, 22, 22)
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ClipsDescendants = true
        btn.Parent = sideMenu

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn

        local btnStroke = Instance.new("UIStroke")
        btnStroke.Color = isHighlighted and Color3.fromRGB(50, 200, 255) or Color3.fromRGB(35, 35, 35)
        btnStroke.Thickness = 1.1
        btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        btnStroke.Parent = btn

        local iconLbl = Instance.new("TextLabel")
        iconLbl.Size = UDim2.new(0, 32, 1, 0)
        iconLbl.Position = UDim2.new(0, 0, 0, 0)
        iconLbl.BackgroundTransparency = 1
        iconLbl.Text = iconSymbol
        iconLbl.TextColor3 = isHighlighted and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 190)
        iconLbl.TextSize = 14
        iconLbl.Font = Enum.Font.GothamBold
        iconLbl.Parent = btn

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(0, 95, 1, 0)
        titleLbl.Position = UDim2.new(0, 34, 0, 0)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = langDict[currentLang][labelKey] or targetTabName
        titleLbl.TextColor3 = isHighlighted and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 190)
        titleLbl.TextSize = 11
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.TextTransparency = 1
        titleLbl.Parent = btn

        table.insert(allSideButtons, {
            Кнопка = btn,
            Stroke = btnStroke,
            IconLabel = iconLbl,
            TitleLabel = titleLbl,
            TabName = targetTabName,
            LabelKey = labelKey
        })

        btn.MouseButton1Click:Connect(function()
            activeTabName = targetTabName
            refreshSideButtonsVisual()
            для имени, рамки в парах (вкладки) сделайте
                frame.Visible = (name == targetTabName)
            конец
        конец)

        кнопка возврата
    конец

    createSideTab("ℹ️", true, "Info", "tabInfo")
    createSideTab("⚔️", false, "Farm", "tabFarm")
    createSideTab("👁️", false, "Visuals", "tabVisuals")
    createSideTab("🗳️", false, "Голосование", "tabVoting")
    createSideTab("⚙️", false, "Settings", "tabSettings")

    local expandBtn = Instance.new("TextButton")
    expandBtn.Name = "ExpandButton"
    expandBtn.Size = UDim2.new(0, 32, 0, 32)
    expandBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    expandBtn.Text = "▶"
    expandBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
    expandBtn.TextSize = 12
    expandBtn.Font = Enum.Font.GothamBold
    expandBtn.AutoButtonColor = false
    expandBtn.Parent = sideMenu

    local expandCorner = Instance.new("UICorner")
    expandCorner.CornerRadius = UDim.new(0, 6)
    expandCorner.Parent = expandBtn

    local expandStroke = Instance.new("UIStroke")
    expandStroke.Color = Color3.fromRGB(35, 35, 35)
    expandStroke.Thickness = 1.1
    expandStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    expandStroke.Parent = expandBtn

    applySidebarVisualState = function(instant)
        local tweenInfo = instant and TweenInfo.new(0) or TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

        Если isSidebarExpanded, то
            expandBtn.Text = "◀"
            Если modal.Visible, то
                TweenService:Create(modal, tweenInfo, {Size = UDim2.new(0, 580, 0, 310)}):Play()
            конец
            TweenService:Create(sideMenu, tweenInfo, {Size = UDim2.new(0, 132, 1, -55)}):Play()
            TweenService:Create(contentContainer, tweenInfo, {
                Размер = UDim2.new(1, -157, 1, -55),
                Position = UDim2.new(0, 150, 0, 48)
            }):Play()

            for _, item in ipairs(allSideButtons) do
                TweenService:Create(item.Button, tweenInfo, {Size = UDim2.new(1, 0, 0, 32)}):Play()
                TweenService:Create(item.TitleLabel, tweenInfo, {TextTransparency = 0}):Play()
            конец
            TweenService:Create(expandBtn, tweenInfo, {Size = UDim2.new(1, 0, 0, 32)}):Play()
        иначе
            expandBtn.Text = "▶"
            Если modal.Visible, то
                TweenService:Create(modal, tweenInfo, {Size = UDim2.new(0, 480, 0, 310)}):Play()
            конец
            TweenService:Create(sideMenu, tweenInfo, {Size = UDim2.new(0, 36, 1, -55)}):Play()
            TweenService:Create(contentContainer, tweenInfo, {
                Размер = UDim2.new(1, -65, 1, -55),
                Position = UDim2.new(0, 58, 0, 48)
            }):Play()

            for _, item in ipairs(allSideButtons) do
                TweenService:Create(item.Button, tweenInfo, {Size = UDim2.new(0, 32, 0, 32)}):Play()
                TweenService:Create(item.TitleLabel, tweenInfo, {TextTransparency = 1}):Play()
            конец
            TweenService:Create(expandBtn, tweenInfo, {Size = UDim2.new(0, 32, 0, 32)}):Play()
        конец
    конец

    expandBtn.MouseButton1Click:Connect(function()
        isSidebarExpanded = not isSidebarExpanded
        applySidebarVisualState(false)
    конец)

    tabs["Info"].Visible = true

    локальное перетаскивание, dragInput, dragStart, startPos

    modal.InputBegan:Connect(function(input)
        if sliderDraggingActive then return end
        если input.UserInputType == Enum.UserInputType.MouseButton1 или input.UserInputType == Enum.UserInputType.Touch тогда
            dragging = true
            dragStart = input.Position
            startPos = modal.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                конец
            конец)
        конец
    конец)

    modal.InputChanged:Connect(function(input)
        Если input.UserInputType == Enum.UserInputType.MouseMovement или input.UserInputType == Enum.UserInputType.Touch, то
            dragInput = input
        конец
    конец)

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        Если sliderDraggingActive, то
            dragging = false
            return
        конец
        Если input == dragInput и выполняется перетаскивание, то
            local delta = input.Position - dragStart
            modal.AnchorPoint = Vector2.new(0.5, 0.5)
            modal.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        конец
    конец))

    return modal, stroke, {
        divider = divider,
        dividerGrad = dividerGrad,
        infoText = infoText,
        keysExpandLbl = keysExpandLbl,
        keysDrawer = keysDrawer,
        keysDrawerStroke = keysDrawerStroke,
        refreshKeysExpandVisual = refreshKeysExpandVisual,
        refreshThemeDropdown = refreshThemeDropdown,
        refreshLangDropdown = refreshLangDropdown,
        toggleRefs = toggleRefs,
        voteToggleLbl = voteToggleLbl,
        refreshVoteButtonsVisual = refreshVoteButtonsVisual,
        refreshSideButtonsVisual = refreshSideButtonsVisual,
        slotVisualUpdaters = slotVisualUpdaters,
        updateMasterKeyVisual = updateMasterKeyVisual,
        expandBtn = expandBtn,
        expandStroke = expandStroke
    }
конец

local profileMenu, profileStroke, refreshWideMenuLang = createWideMenu()
local folderModal, folderStroke, uiRefs = createCenterModal()

local bottomBarAccentGrad = Instance.new("UIGradient")
bottomBarAccentGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 65, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(115, 35, 215)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 65, 255))
})
bottomBarAccentGrad.Enabled = false
bottomBarAccentGrad.Parent = MainBarStroke

applyThemeAndLang = function()
    local pal = getThemePalette(currentTheme)
    local dict = langDict[currentLang]

    MainBar.BackgroundColor3 = pal.mainBg
    MainBarStroke.Color = pal.mainStroke
    MainBarStroke.Thickness = pal.mainStrokeThick

    bottomBarAccentGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, pal.gradC0),
        ColorSequenceKeypoint.new(0.5, pal.gradC1),
        ColorSequenceKeypoint.new(1, pal.gradC2)
    })
    bottomBarAccentGrad.Enabled = pal.useAccentGrad

    profileMenu.BackgroundColor3 = pal.menuBg
    profileStroke.Color = pal.menuStroke

    folderModal.BackgroundColor3 = pal.modalBg
    folderStroke.Color = pal.modalStroke

    uiRefs.divider.BackgroundColor3 = pal.dividerBg
    uiRefs.dividerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, pal.gradC0),
        ColorSequenceKeypoint.new(0.5, pal.gradC1),
        ColorSequenceKeypoint.new(1, pal.gradC2)
    })
    uiRefs.dividerGrad.Enabled = pal.useAccentGrad

    uiRefs.keysDrawer.BackgroundColor3 = pal.drawerBg
    uiRefs.keysDrawerStroke.Color = pal.drawerStroke
    uiRefs.expandBtn.BackgroundColor3 = pal.offBg
    uiRefs.expandStroke.Color = pal.offStroke

    uiRefs.infoText.Text = dict.welcome
    uiRefs.keysExpandLbl.Text = dict.autoKey
    uiRefs.refreshKeysExpandVisual(true)

    for _, tRef in ipairs(uiRefs.toggleRefs) do
        если tRef.TitleKey == "autoVoteOff", то
            tRef.Label.Text = autoVoteTurn and dict.autoVoteOn or dict.autoVoteOff
        иначе
            tRef.Label.Text = dict[tRef.TitleKey] or tRef.Label.Text
        конец
        tRef.RefreshVisual()
    конец

    uiRefs.refreshThemeDropdown()
    uiRefs.refreshLangDropdown()
    uiRefs.refreshVoteButtonsVisual()
    uiRefs.refreshSideButtonsVisual()
    uiRefs.updateMasterKeyVisual(autoKeysMasterTurn)
    for _, fn in ipairs(uiRefs.slotVisualUpdaters) do
        fn()
    конец

    Если refreshWideMenuLang, то
        refreshWideMenuLang()
    конец
конец

applyThemeAndLang()

local wasProfileOpenedBeforeHide = false
local wasFolderOpenedBeforeHide = false

локальная функция openWideMenu(instant)
    wasProfileOpenedBeforeHide = true
    profileMenu.Visible = true
    Если мгновенно, то
        profileMenu.Size = UDim2.new(0, 420, 0, 200)
        strokeProfile.Thickness = 2.5
        strokeProfile.Color = Color3.fromRGB(255, 255, 255)
    иначе
        profileMenu.Size = UDim2.new(0, 420, 0, 0)
        TweenService:Create(strokeProfile, TweenInfo.new(0.2), {Thickness = 2.5, Color = Color3.fromRGB(255, 255, 255)}):Play()
        TweenService:Create(profileMenu, TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, 420, 0, 200)}):Play()
    конец
конец

локальная функция closeWideMenu(instant, keepState)
    если не использовать keepState, то
        wasProfileOpenedBeforeHide = false
    конец
    Если мгновенно, то
        profileMenu.Size = UDim2.new(0, 420, 0, 0)
        profileMenu.Visible = false
        strokeProfile.Thickness = 1.2
        strokeProfile.Color = profileBaseColor
    иначе
        TweenService:Create(strokeProfile, TweenInfo.new(0.2), {Thickness = 1.2, Color = profileBaseColor}):Play()
        TweenService:Create(profileMenu, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, 420, 0, 0)}):Play()
        task.wait(0.25)
        profileMenu.Visible = false
    конец
конец

локальная функция openCenterModal(instant)
    wasFolderOpenedBeforeHide = true
    folderModal.AnchorPoint = Vector2.new(0.5, 0.5)
    folderModal.Position = UDim2.new(0.5, 0, 0.5, 0)
    folderModal.Visible = true
    если applySidebarVisualState тогда
        applySidebarVisualState(true)
    конец
    local targetSize = getModalTargetSize()
    Если мгновенно, то
        folderModal.Size = targetSize
        strokeFolder.Thickness = 2.5
        strokeFolder.Color = Color3.fromRGB(255, 255, 255)
    иначе
        folderModal.Size = UDim2.new(0, 0, 0, 0)
        TweenService:Create(strokeFolder, TweenInfo.new(0.2), {Thickness = 2.5, Color = Color3.fromRGB(255, 255, 255)}):Play()
        TweenService:Create(folderModal, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = targetSize}):Play()
    конец
конец

локальная функция closeCenterModal(instant, keepState)
    если не использовать keepState, то
        wasFolderOpenedBeforeHide = false
    конец
    Если мгновенно, то
        folderModal.Size = UDim2.new(0, 0, 0, 0)
        folderModal.Visible = false
        strokeFolder.Thickness = 1.2
        strokeFolder.Color = folderBaseColor
    иначе
        TweenService:Create(strokeFolder, TweenInfo.new(0.2), {Thickness = 1.2, Color = folderBaseColor}):Play()
        TweenService:Create(folderModal, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)}):Play()
        task.wait(0.25)
        folderModal.Visible = false
    конец
конец

btnProfile.MouseButton1Click:Connect(function()
    Если profileMenu.Visible, то
        closeWideMenu(false, false)
    иначе
        openWideMenu(false)
    конец
конец)

btnFolder.MouseButton1Click:Connect(function()
    Если folderModal.Visible, то
        closeCenterModal(false, false)
    иначе
        openCenterModal(false)
    конец
конец)

локальная функция executeToggleAction()
    isPanelHidden = not isPanelHidden
    visPos, hidPos = updatePanelLayout()
    local targetPos = isPanelHidden and hidPos or visPos
    local targetRotation = isPanelHidden and 180 or 0
    local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
    
    TweenService:Create(MainBar, tweenInfo, {Position = targetPos}):Play()
    TweenService:Create(ToggleButton, tweenInfo, {Rotation = targetRotation}):Play()
    
    Если isPanelHidden, то
        if profileMenu.Visible then closeWideMenu(true, true) end
        if folderModal.Visible then closeCenterModal(true, true) end
    иначе
        task.wait(0.05)
        если былоProfileOpenedBeforeHide, то openWideMenu(false) end
        if wasFolderOpenedBeforeHide then openCenterModal(false) end
    конец
конец

ToggleButton.MouseButton1Click:Connect(executeToggleAction)

BindButton.MouseButton1Click:Connect(function()
    isWaitingForKey = true
    BindButton.Text = "..."
    bindStroke.Color = Color3.fromRGB(255, 200, 50)
    
    task.spawn(function())
        local startTime = tick()
        while isWaitingForKey and (tick() - startTime < 5) do
            task.wait(0.1)
        конец
        Если isWaitingForKey, то
            isWaitingForKey = false
            BindButton.Text = customToggleKey and customToggleKey.Name:sub(1, 3) or "⌨️"
            bindStroke.Color = Color3.fromRGB(60, 60, 60)
        конец
    конец)
конец)

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if not isSessionActive() then return end
    Если isWaitingForKey и input.UserInputType == Enum.UserInputType.Keyboard, то
        customToggleKey = input.KeyCode
        isWaitingForKey = false
        BindButton.Text = customToggleKey.Name:sub(1, 3)
        bindStroke.Color = Color3.fromRGB(50, 200, 100)
        return
    конец
    
    Если gp и customToggleKey не равны, а input.KeyCode == customToggleKey, то
        executeToggleAction()
    конец
конец))