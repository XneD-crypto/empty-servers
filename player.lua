-- ========== СУПЕР-БЫСТРЫЙ ТЕЛЕПОРТ (5000 СЕРВЕРОВ ЗА 5 СЕК) ==========
-- Сканирует 5000 серверов и телепортирует на сервер с 1 игроком

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- ========== НАСТРОЙКИ ==========
local gameId = game.PlaceId
local maxServers = 5000
local targetCount = 1

-- ========== МАССИВ ДЛЯ БЫСТРОГО СБОРА ==========
local serverCache = {}
local scanComplete = false

-- ========== БЫСТРОЕ СКАНИРОВАНИЕ ==========
local function fastScan()
    local cursor = nil
    local totalFetched = 0
    local startTime = tick()
    
    print("[ТЕЛЕПОРТ] Начинаю супер-быстрое сканирование 5000 серверов...")
    
    -- Очищаем кэш
    serverCache = {}
    
    while totalFetched < maxServers do
        local url = "https://games.roblox.com/v1/games/" .. gameId .. "/servers/Public?limit=100"
        if cursor then
            url = url .. "&cursor=" .. cursor
        end
        
        local success, response = pcall(function()
            return HttpService:RequestAsync({
                Url = url,
                Method = "GET"
            })
        end)
        
        if not success or not response.Success then
            break
        end
        
        local data = HttpService:JSONDecode(response.Body)
        local servers = data.data or {}
        
        if #servers == 0 then
            break
        end
        
        -- Быстро собираем все сервера в кэш
        for _, server in pairs(servers) do
            if server.id ~= game.JobId then
                table.insert(serverCache, server)
                totalFetched = totalFetched + 1
            end
        end
        
        cursor = data.nextPageCursor
        
        if not cursor then
            break
        end
        
        -- Если набрали 5000 - выходим
        if totalFetched >= maxServers then
            break
        end
        
        -- Минимальная задержка для защиты от бана API
        task.wait(0.01)
    end
    
    scanComplete = true
    local elapsed = math.floor((tick() - startTime) * 1000)
    print("[ТЕЛЕПОРТ] Собрано серверов:", #serverCache, "за", elapsed, "мс")
end

-- ========== ПОИСК СЕРВЕРА С 1 ИГРОКОМ ==========
local function findServerWithOnePlayer()
    local bestServer = nil
    local bestCount = math.huge
    
    -- Проверяем только если сканирование завершено
    if not scanComplete then
        return nil
    end
    
    print("[ТЕЛЕПОРТ] Поиск сервера с 1 игроком среди", #serverCache, "серверов...")
    
    for _, server in pairs(serverCache) do
        local count = server.playing or 0
        
        -- Если нашли сервер с 1 игроком - сразу возвращаем
        if count == targetCount then
            print("[ТЕЛЕПОРТ] Найден идеальный сервер с 1 игроком!")
            return server
        end
        
        -- Запоминаем самый пустой
        if count < bestCount then
            bestCount = count
            bestServer = server
        end
    end
    
    if bestServer then
        print("[ТЕЛЕПОРТ] Сервер с 1 игроком не найден. Возвращаю самый пустой с", bestCount, "игроками")
        return bestServer
    end
    
    return nil
end

-- ========== ПОЛНАЯ ТЕЛЕПОРТАЦИЯ ==========
local function teleportToBest()
    -- Запускаем сканирование
    fastScan()
    
    -- Ждём завершения сканирования
    while not scanComplete do
        task.wait(0.01)
    end
    
    -- Ищем сервер
    local target = findServerWithOnePlayer()
    
    if target then
        print("[ТЕЛЕПОРТ] Телепортируюсь на сервер с", target.playing, "игроками...")
        TeleportService:TeleportToPlaceInstance(gameId, target.id, player)
        return true
    else
        print("[ТЕЛЕПОРТ] Свободных серверов не найдено")
        return false
    end
end

-- ========== СОЗДАЁМ КНОПКУ 30x30 ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = player:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 30, 0, 30)
button.Position = UDim2.new(0, 15, 0.5, -15)
button.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
button.BackgroundTransparency = 0
button.Text = "🚀"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 18
button.Font = Enum.Font.GothamBold
button.BorderSizePixel = 2
button.BorderColor3 = Color3.fromRGB(100, 100, 150)
button.AutoButtonColor = false
button.Parent = ScreenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = button

-- ========== ЭФФЕКТ НАЖАТИЯ ==========
button.MouseButton1Down:Connect(function()
    button.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    button.Size = UDim2.new(0, 28, 0, 28)
end)

button.MouseButton1Up:Connect(function()
    button.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    button.Size = UDim2.new(0, 30, 0, 30)
end)

-- ========== ЛОГИКА КНОПКИ ==========
button.MouseButton1Click:Connect(function()
    -- Сбрасываем состояние
    scanComplete = false
    serverCache = {}
    
    button.Text = "⏳"
    button.BackgroundColor3 = Color3.fromRGB(0, 80, 0)
    button.BorderColor3 = Color3.fromRGB(0, 200, 0)
    
    spawn(function()
        local startTime = tick()
        local success = teleportToBest()
        local elapsed = math.floor((tick() - startTime) * 1000)
        
        if success then
            button.Text = "✅"
            button.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
            button.BorderColor3 = Color3.fromRGB(0, 255, 0)
            print("[ТЕЛЕПОРТ] Полный цикл за", elapsed, "мс")
        else
            button.Text = "❌"
            button.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
            button.BorderColor3 = Color3.fromRGB(255, 0, 0)
        end
        
        task.wait(2)
        button.Text = "🚀"
        button.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
        button.BorderColor3 = Color3.fromRGB(100, 100, 150)
    end)
end)

print("[ТЕЛЕПОРТ] Загружен. Сканирует 5000 серверов за ~5 секунд.")
print("[ТЕЛЕПОРТ] Телепортирует на сервер с 1 игроком после полного сканирования.")
