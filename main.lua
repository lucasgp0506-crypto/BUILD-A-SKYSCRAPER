local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Window = WindUI:CreateWindow({
    Title = "BEYOND HUB 🌌",
    Author = "Loska", 
    Folder = "BeyondHub",
    Size = UDim2.fromOffset(520, 380),
    Theme = "Dark"
})

-- ========================================================
-- ⚙️ DISPARADORES DE REDE (REMOTE EVENTS)
-- ========================================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared", 3)
local Network = Shared and Shared:WaitForChild("Network", 3)
local Remotes = Network and Network:WaitForChild("Remotes", 3)

local Building = Remotes and Remotes:WaitForChild("Building", 3)
local PlayerData = Remotes and Remotes:WaitForChild("PlayerData", 3)
local Plot = Remotes and Remotes:WaitForChild("Plot", 3)

local BeginEvent = Building and Building:WaitForChild("Begin", 3)
local SuccessEvent = Building and Building:WaitForChild("Success", 3)
local UpgradeEvent = PlayerData and PlayerData:WaitForChild("UpgradeFloors", 3)
local RebirthEvent = PlayerData and PlayerData:WaitForChild("RequestRebirth", 3)
local CollectEvent = Plot and Plot:WaitForChild("Collect", 3)
local IndexClaimEvent = PlayerData and PlayerData:WaitForChild("IndexClaim", 3)

-- =========================
-- TAB PRINCIPAL
-- =========================
local Main = Window:Tab({
    Title = "Main",
    Icon = "home"
})

-- Status
Main:Paragraph({
    Title = "Status",
    Content = "Hub carregado com sucesso"
})

-- =========================
-- ESTADOS
-- =========================
local state = {
    autoFarm = false,
    autoCombo = false,
    autoUpgrade = false,
    autoRebirth = false,
    autoCollect = false,
    autoIndex = false
}

-- =========================
-- TOGGLES
-- =========================

local FarmToggle = Main:Toggle({
    Title = "Auto Farm",
    Default = false,
    Callback = function(v)
        state.autoFarm = v
    end
})

Main:Toggle({
    Title = "Auto Combo",
    Default = false,
    Callback = function(v)
        state.autoCombo = v
    end
})

Main:Toggle({
    Title = "Auto Upgrade",
    Default = false,
    Callback = function(v)
        state.autoUpgrade = v
    end
})

Main:Toggle({
    Title = "Auto Rebirth",
    Default = false,
    Callback = function(v)
        state.autoRebirth = v
    end
})

Main:Toggle({
    Title = "Auto Collect",
    Default = false,
    Callback = function(v)
        state.autoCollect = v
    end
})

local IndexToggle = Main:Toggle({
    Title = "Auto Index",
    Default = false,
    Callback = function(v)
        state.autoIndex = v
    end
})

-- ========================================================
-- MONITOR DE DESBLOQUEIO DE CAIXAS (DESATIVA AMBOS)
-- ========================================================
if BeginEvent then
    BeginEvent.OnClientEvent:Connect(function(...)
        -- Se o Auto Index OU o Auto Farm estiverem ligados quando uma nova caixa for detectada:
        if state.autoIndex or state.autoFarm then
            state.autoIndex = false
            state.autoFarm = false
            
            IndexToggle:SetValue(false)
            FarmToggle:SetValue(false)
            
            print("Sistemas Desativados: Nova caixa/slot detectado no Magnata!")
        end
    end)
end

-- ========================================================
-- LOOPS INDEPENDENTES OTIMIZADOS
-- ========================================================

-- Loops Separados do Auto Farm (Begin a cada 5s e Success a cada 0.1s)
task.spawn(function()
    while true do
        if state.autoFarm and BeginEvent then
            BeginEvent:FireServer()
            task.wait(5) -- Começa a construção a cada 5 segundos
        else
            task.wait(0.5)
        end
    end
end)

task.spawn(function()
    while true do
        if state.autoFarm and SuccessEvent then
            SuccessEvent:FireServer(0)
            task.wait(0.1) -- Registra o progresso continuamente
        else
            task.wait(0.5)
        end
    end
end)

-- Loop Auto Combo
task.spawn(function()
    while true do
        if state.autoCombo and SuccessEvent then
            SuccessEvent:FireServer(0)
            task.wait() 
        else
            task.wait(0.5)
        end
    end
end)

-- Loop Auto Upgrade
task.spawn(function()
    while true do
        if state.autoUpgrade and UpgradeEvent then
            UpgradeEvent:FireServer()
            task.wait()
        else
            task.wait(0.5)
        end
    end
end)

-- Loop Auto Rebirth
task.spawn(function()
    while true do
        if state.autoRebirth and RebirthEvent then
            RebirthEvent:FireServer()
            task.wait(0.5) 
        else
            task.wait(0.5)
        end
    end
end)

-- Loop Auto Collect
task.spawn(function()
    while true do
        if state.autoCollect and CollectEvent then
            for slot = 1, 8 do
                if not state.autoCollect then break end
                CollectEvent:FireServer(slot)
                task.wait(0.05)
            end
            task.wait(0.5)
        else
            task.wait(0.5)
        end
    end
end)

-- Loops Separados do Auto Index (Begin a cada 1.5s e Success/Claim rápidos)
task.spawn(function()
    while true do
        if state.autoIndex and BeginEvent then
            BeginEvent:FireServer()
            task.wait(1) -- Começa a construção a cada 1.5 segundos
        else
            task.wait(0.5)
        end
    end
end)

task.spawn(function()
    while true do
        if state.autoIndex and SuccessEvent and IndexClaimEvent then
            SuccessEvent:FireServer(0)
            
            local success, _ = pcall(function()
                return IndexClaimEvent:FireServer()
            end)
            
            if success then
                state.autoIndex = false
                IndexToggle:SetValue(false)
                print("Auto Index Desativado: Claim efetuado com sucesso!")
            end
            
            task.wait(0.1) -- Roda as tentativas de claim e pontos de forma rápida
        else
            task.wait(0.5)
        end
    end
end)
