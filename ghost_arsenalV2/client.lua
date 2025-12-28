local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
client = {}
Tunnel.bindInterface("_arsenal",client)

-- Configurações
local showTextUI = false
local isTabletOpen = false
local checkDistance = 2.0 -- Raio de 2 metros

-- Coordenadas dos arsenais
local arsenalCoords = {
    vector3(457.09, -996.76, 35.06),
    vector3(1836.99, 3682.68, 38.93),
    vector3(-381.17, -1028.24, -1.99),
    vector3(-1216.19, -2278.02, 14.57),
    vector3(-1191.71, -1729.18, 4.58),
    vector3(-1469.98, -989.7, 7.72),
    vector3(474.39, -1148.66, 29.94),
    vector3(283.88, -325.35, 45.28),
    vector3(-509.68, -112.65, 39.46),
    vector3(1034.77, -236.05, 71.49),
    vector3(1155.24, 749.9, 154.36),
    vector3(1448.34, 3549.68, 40.47),
    vector3(2605.07, 5342.35, 47.6),
    vector3(1076.52, -191.24, 71.71)
}

-- Função para verificar se está perto de um arsenal
function IsNearArsenal()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    for _, coord in pairs(arsenalCoords) do
        local distance = #(playerCoords - coord)
        if distance <= checkDistance then
            return true
        end
    end
    
    return false
end

-- Thread principal para verificar distância
Citizen.CreateThread(function()
    while true do
        local wait = 1000
        
        if IsNearArsenal() and not isTabletOpen then
            wait = 0
            
            if not showTextUI then
                showTextUI = true
                SendNUIMessage({ type = 'showTextUI' })
            end
            
            -- Verificar tecla E
            if IsControlJustPressed(0, 38) then -- Tecla E
                TriggerServerEvent('arsenal:checkPermission')
            end
        else
            if showTextUI then
                showTextUI = false
                SendNUIMessage({ type = 'hideTextUI' })
            end
        end
        
        Wait(wait)
    end
end)

-- Função para abrir o tablet
function OpenTablet()
    isTabletOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ type = 'showTablet' })
    
    -- Esconder cursor do jogo
    SetCursorLocation(0.5, 0.5)
end

-- Função para fechar o tablet
function CloseTablet()
    isTabletOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'hideTablet' })
end

-- Evento para verificar permissão
RegisterNetEvent('arsenal:openTablet')
AddEventHandler('arsenal:openTablet', function()
    OpenTablet()
end)

-- Callbacks NUI
RegisterNUICallback('NUIFocusOff', function(data, cb)
    CloseTablet()
    cb('ok')
end)

-- Callbacks para equipar armas
RegisterNUICallback('m4a1', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_CARBINERIFLE"), 200, false, true)
    cb('ok')
end)

RegisterNUICallback('m4a4', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_SPECIALCARBINE"), 200, false, true)
    cb('ok')
end)

RegisterNUICallback('mp5', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_SMG"), 200, false, true)
    cb('ok')
end)

RegisterNUICallback('mpx', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_COMBATPDW"), 200, false, true)
    cb('ok')
end)

RegisterNUICallback('shot45', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_PUMPSHOTGUN_MK2"), 100, false, true)
    cb('ok')
end)

RegisterNUICallback('fiveseven', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_PISTOL_MK2"), 250, false, true)
    cb('ok')
end)

RegisterNUICallback('glock18', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_COMBATPISTOL"), 250, false, true)
    cb('ok')
end)

RegisterNUICallback('KITBASICO', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_NIGHTSTICK"), 0, false, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_KNIFE"), 0, false, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_STUNGUN"), 0, false, true)
    GiveWeaponToPed(ped, GetHashKey("WEAPON_FLASHLIGHT"), 0, false, true)
    SetPedArmour(ped, 100)
    cb('ok')
end)

RegisterNUICallback('Taser', function(data, cb)
    local ped = PlayerPedId()
    GiveWeaponToPed(ped, GetHashKey("WEAPON_STUNGUN"), 0, false, true)
    cb('ok')
end)

RegisterNUICallback('Lanterna', function(data, cb)
    local ped = PlayerPedId()
    GiveWeaponToPed(ped, GetHashKey("WEAPON_FLASHLIGHT"), 0, false, true)
    cb('ok')
end)

RegisterNUICallback('KCT', function(data, cb)
    local ped = PlayerPedId()
    GiveWeaponToPed(ped, GetHashKey("WEAPON_NIGHTSTICK"), 0, false, true)
    cb('ok')
end)

RegisterNUICallback('Faca', function(data, cb)
    local ped = PlayerPedId()
    GiveWeaponToPed(ped, GetHashKey("WEAPON_KNIFE"), 0, false, true)
    cb('ok')
end)

RegisterNUICallback('colete', function(data, cb)
    local ped = PlayerPedId()
    SetPedArmour(ped, 100)
    cb('ok')
end)

RegisterNUICallback('Limpar', function(data, cb)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    SetPedArmour(ped, 0)
    cb('ok')
end)

-- Export para outras scripts
function client.GetTabletStatus()
    return isTabletOpen
end

function client.SetTabletStatus(status)
    isTabletOpen = status
    if status then
        OpenTablet()
    else
        CloseTablet()
    end
end