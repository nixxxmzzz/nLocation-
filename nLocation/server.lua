ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)


local function BuyVehicle(playerId, price, spawnEvent, vehicleModel)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return end

    local cash = xPlayer.getMoney()

    if cash >= price then
        xPlayer.removeMoney(price)

        TriggerClientEvent(spawnEvent, playerId, vehicleModel)
        TriggerClientEvent('notifVehicleSpawned', playerId)
    else
        TriggerClientEvent('notifNoCash', playerId)
    end
end

----------Voiture

RegisterNetEvent('buyPanto')
AddEventHandler('buyPanto', function()
    BuyVehicle(source, 150, 'spawnVehicle', 'panto')
    --TriggerClientEvent('notifVehicleSpawned', playerId)
end)

RegisterNetEvent('buyFaggio')
AddEventHandler('buyFaggio', function()
    BuyVehicle(source, 85, 'spawnVehicle', 'faggio')
    --TriggerClientEvent('notifVehicleSpawned', playerId)
end)

RegisterNetEvent('buyBlista')
AddEventHandler('buyBlista', function()
    BuyVehicle(source, 210, 'spawnVehicle', 'blista')
    --TriggerClientEvent('notifVehicleSpawned', playerId)
end)

RegisterNetEvent('buyOppressor')
AddEventHandler('buyOppressor', function()
    BuyVehicle(source, 10000000, 'spawnVehicle', 'oppressor2')
    --TriggerClientEvent('notifVehicleSpawned', playerId)
end)


----------Bateau

RegisterNetEvent('buySeashark')
AddEventHandler('buySeashark', function()
    BuyVehicle(source, 500, 'spawnVehicle', 'Seashark')
    --TriggerClientEvent('notifVehicleSpawned', playerId)
end)

RegisterNetEvent('buymarquis')
AddEventHandler('buymarquis', function()
    BuyVehicle(source, 2000, 'spawnVehicle', 'marquis')
    --TriggerClientEvent('notifVehicleSpawned', playerId)
end)

RegisterNetEvent('buySuntrap')
AddEventHandler('buySuntrap', function()
    BuyVehicle(source, 1750, 'spawnVehicle', 'Suntrap')
    --TriggerClientEvent('notifVehicleSpawned', playerId)
end)

RegisterNetEvent('buySubmersible')
AddEventHandler('buySubmersible', function()
    BuyVehicle(source, 1000000, 'spawnVehicle', 'Submersible')
    --TriggerClientEvent('notifVehicleSpawned', playerId)
end)


----------Avion