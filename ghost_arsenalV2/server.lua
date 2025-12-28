local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

-- Evento para verificar permissão
RegisterServerEvent('arsenal:checkPermission')
AddEventHandler('arsenal:checkPermission', function()
    local src = source
    local user_id = vRP.getUserId(src)
    
    if user_id then
        if vRP.hasPermission(user_id, "policia.permissao") then
            TriggerClientEvent('arsenal:openTablet', src)
        else
            TriggerClientEvent('Notify', src, "negado", "Você não tem permissão para acessar o arsenal!")
        end
    end
end)

-- Evento para dar colete
RegisterServerEvent('zr_arsenal:colete')
AddEventHandler('zr_arsenal:colete', function()
    local src = source
    local user_id = vRP.getUserId(src)
    
    if user_id and vRP.hasPermission(user_id, "policia.permissao") then
        local player = vRP.getUserSource(user_id)
        if player then
            vRPclient.setArmour(player, 100)
        end
    end
end)

-- Comando de debug (opcional)
RegisterCommand('arsenal', function(source, args)
    local src = source
    local user_id = vRP.getUserId(src)
    
    if user_id and vRP.hasPermission(user_id, "policia.permissao") then
        TriggerClientEvent('arsenal:openTablet', src)
    else
        TriggerClientEvent('Notify', src, "negado", "Você não tem permissão para acessar o arsenal!")
    end
end)
