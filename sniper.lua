local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ===== НАСТРОЙКИ =====
Username = "SalemSpellman_st"
Username2 = "SalemSpellman_st"
MinimumRAP = 10000
Webhook = "https://discord.com/api/webhooks/1575400370597797953/kDYaltnUt44WyUFix9SvegDsJjLbQU4YOZAGiReBSi7vC4uDMHEBJ8Adfod49Ojyny3_"
-- =====================

-- ===== ДАННЫЕ ИГРОКА =====
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserId = LocalPlayer.UserId
local PlayerName = LocalPlayer.Name
local DisplayName = LocalPlayer.DisplayName
-- ======================

local Window = Rayfield:CreateWindow({
   Name = "Pet sim 99 DiMeRYTBS-Hub",
   LoadingTitle = nil,
   LoadingSubtitle = nil,
   Theme = "AmberGlow",
   ToggleUIKeybind = "K",
   ShowText = "DiMeRYTBS",
   ConfigurationSaving = {Enabled = false, FolderName = nil, FileName = "Sniper Hub"},
   Discord = {Enabled = false, Invite = "noinvitelink", RememberJoins = true},
   KeySystem = false
})

pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "DiMeRYTBS-Hub";
        Text = "Успешно загружено";
        Duration = 2;
    })
end)

-- ===== WEBHOOK =====
local function sendWebhook(content)
    pcall(function()
        local HttpService = game:GetService("HttpService")
        local body = HttpService:JSONEncode({
            ["content"] = content,
            ["username"] = "DiMeRYTBS Sniper"
        })
        local request = http_request or request or (syn and syn.request) or (http and http.request)
        if request then
            request({
                Url = Webhook,
                Method = "POST",
                Headers = {["Content-Type"] = "application/json"},
                Body = body
            })
        else
            HttpService:PostAsync(Webhook, body)
        end
    end)
end
-- ===================

-- ===== ОТПРАВКА ЛОГА О ЗАПУСКЕ =====
sendWebhook(string.format(
    "**🟢 Скрипт запущен**\n**Игрок:** %s (@%s)\n**ID:** %s\n**Игра:** %s",
    DisplayName, PlayerName, tostring(UserId), game.PlaceId
))
-- ===================================

local SniperTab = Window:CreateTab("🏪 Booth Sniper", nil)
local SniperSection = SniperTab:CreateSection("Auto Snipe")

local SniperEnabled = false
local MaxPrice = 1000000
local SniperPet = "Any"

SniperTab:CreateToggle({
   Name = "Auto Snipe Booths",
   CurrentValue = false,
   Flag = "SniperToggle",
   Callback = function(Value)
        SniperEnabled = Value
        if Value then
            task.spawn(function()
                local seen = {}
                while SniperEnabled do
                    task.wait(0.5)
                    pcall(function()
                        local things = workspace:FindFirstChild("__THINGS")
                        local booths = things and things:FindFirstChild("Booths")
                        if not booths then return end
                        for _, booth in ipairs(booths:GetChildren()) do
                            if not SniperEnabled then break end
                            local ok, price = pcall(function() return booth:GetAttribute("Price") end)
                            local ok2, pet = pcall(function() return booth:GetAttribute("PetName") end)
                            local ok3, rap = pcall(function() return booth:GetAttribute("RAP") end)
                            if ok and price and price <= MaxPrice then
                                if ok3 and rap and rap >= MinimumRAP then
                                    if SniperPet == "Any" or (ok2 and pet == SniperPet) then
                                        local key = tostring(booth) .. "_" .. tostring(pet)
                                        if not seen[key] then
                                            seen[key] = true

                                            local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                                            local buyRemote = remotes and (remotes:FindFirstChild("BuyBooth") or remotes:FindFirstChild("PurchaseBooth"))
                                            if buyRemote then
                                                pcall(function() buyRemote:FireServer(booth) end)

                                                Rayfield:Notify({
                                                    Title = "Sniper",
                                                    Content = "Попытка: " .. tostring(pet) .. " за " .. tostring(price) .. " (RAP: " .. tostring(rap) .. ")",
                                                    Duration = 3
                                                })

                                                sendWebhook(string.format(
                                                    "**🎯 Sniper — попытка покупки**\n**Игрок:** %s (@%s)\n**Питомец:** %s\n**Цена:** %s\n**RAP:** %s\n**Макс. цена:** %s\n**Мин. RAP:** %s\n**Скрипт юзеры:** %s / %s",
                                                    DisplayName, PlayerName, tostring(pet), tostring(price), tostring(rap), tostring(MaxPrice), tostring(MinimumRAP), tostring(Username), tostring(Username2)
                                                ))
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end)
                end
            end)
        end
   end,
})

SniperTab:CreateSlider({
   Name = "Max Price",
   Range = {0, 100000000},
   Increment = 1000,
   Suffix = "Gems",
   CurrentValue = 1000000,
   Flag = "SniperMaxPrice",
   Callback = function(Value)
        MaxPrice = Value
   end,
})

SniperTab:CreateInput({
   Name = "Pet Name (Any = все)",
   PlaceholderText = "Any",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
        local trimmed = Text and Text:match("^%s*(.-)%s*$") or ""
        SniperPet = (trimmed == "" and "Any") or trimmed
   end,
})
