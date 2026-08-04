-- ========== ТЕЛЕПОРТ НА СЕРВЕР С 1 ИГРОКОМ (300 СЕРВЕРОВ) ==========
-- Сканирует до 300 серверов и телепортирует туда, где только 1 игрок

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- ========== НАСТРОЙКИ ==========
local gameId = game.PlaceId
local maxServers = 300 -- МАКСИМУМ 300 СЕРВЕРОВ
local targetPlayerCount = 1 -- Ищем сервер с 1 игроком

-- ========== ПОИСК СЕРВЕРА С 1 ИГРОКОМ ==========
local function findServerWithOnePlayer()
    local cursor = nil
    local totalFetched = 0
    local bestServer = nil
    
    print("[ТЕЛЕПОРТ] Начинаю сканирование до", maxServers, "серверов...")
    print("[ТЕЛЕПОРТ] Ищу сервер с ровно 1 игроком")
    
    -- Сканируем страницы по 100 серверов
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
            print("[ТЕЛЕПОРТ] Ошибка получения серверов")
            break
        end
        
        local data = HttpService:JSONDecode(response.Body)
        local servers = data.data or {}
        
        -- Проверяем каждый сервер
        for _, server in pairs(servers) do
            local count = server.playing or 0
            
            -- Пропускаем текущий сервер
            if server.id ~= game.JobId then
                -- Если нашли сервер с ровно 1 игроком - сразу телепортируем
                if count == targetPlayerCount then
                    print("[ТЕЛЕПОРТ] Найден идеальный сервер с 1 игроком!")
                    return server
                end
                
                -- Запоминаем сервер с минимальным количеством игроков
                if not bestServer or count < (bestServer.playing or 999) then
                    bestServer = server
                end
            end
            
            totalFetched = totalFetched + 1
        end
        
        cursor = data.nextPageCursor
        
        if not cursor or #servers == 0 then
            break
        end
    end
    
    print("[ТЕЛЕПОРТ] Всего найдено серверов:", totalFetched)
    print("[ТЕЛЕПОРТ] Сервер с 1 игроком не найден")
    
    -- Если сервер с 1 игроком не найден, возвращаем самый пустой
    if bestServer then
        print("[ТЕЛЕПОРТ] Возвращаю самый пустой сервер с", bestServer.playing, "игроками")
        return bestServer
    end
    
    return nil
end

-- ========== ТЕЛЕПОРТАЦИЯ ==========
local function teleportToOnePlayer()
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
    button.Text = "⏳"
    button.BackgroundColor3 = Color3.fromRGB(0, 80, 0)
    button.BorderColor3 = Color3.fromRGB(0, 200, 0)
    
    spawn(function()
        local startTime = tick()
        local success = teleportToOnePlayer()
        local elapsed = math.floor((tick() - startTime) * 1000)
        
        if success then
            button.Text = "✅"
            button.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
            button.BorderColor3 = Color3.fromRGB(0, 255, 0)
            print("[ТЕЛЕПОРТ] Готово за", elapsed, "мс")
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

print("[ТЕЛЕПОРТ] Загружен. Сканирует 300 серверов.")
print("[ТЕЛЕПОРТ] Телепортирует на сервер с ровно 1 игроком.")
