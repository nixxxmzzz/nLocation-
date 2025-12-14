ESX = nil


CreateThread(function() 
    while ESX == nil do 
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end) 
        Wait(10)
    end 
end)

local location = false
local Bateau = false 

local previewVeh = nil
local lastPreviewModel = nil

function spawnCar(modelName, spawnType)

    local location = Config.SpawnLocation[spawnType]
    if not location then
        print("[SpawnCar] ERREUR : spawnType invalide -> " .. tostring(spawnType))
        return
    end

    local model = GetHashKey(modelName)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Citizen.Wait(0)
    end

    local coords = location.coords
    local heading = location.heading

    local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, heading, true, false)
    SetEntityAsMissionEntity(vehicle, true, true)
    SetVehicleNumberPlateText(vehicle, "LOCATION")
    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
end


RegisterNetEvent('spawnVehicle')
AddEventHandler('spawnVehicle', function(modelName)
    spawnCar(modelName)
end)



-- RegisterNetEvent('notifNoCash')
-- AddEventHandler('notifNoCash', function()
--     ESX.ShowAdvancedNotification("nLocation", "Transaction impossible", "Vente ~r~annulée~s~ : Fond ~r~insuffisant~s~ ou argent pas en format ~r~liquide~s~.", "CHAR_ARTHUR", 1)
    
--     local ped = PlayerPedId()
--     local veh = GetVehiclePedIsIn(ped, false)
--     if veh ~= 0 then
--         DeleteVehicle(veh)
--     end
-- end)



-- RegisterNetEvent('notifVehicleSpawned')
-- AddEventHandler('notifVehicleSpawned', function()
--     TriggerEvent('esx:showAdvancedNotification', "nLocation", "Transaction réussie", "Transaction ~g~effectuée~s~ ✅ : Votre véhicule est ~g~disponible~s~", "CHAR_ARTHUR", 1)
-- end)

local MenuLocation = RageUI.CreateMenu("Location", "nLocation")
MenuLocation.Closed = function() 
    location = false 
    DeleteVehiclePreview()
end


function openLocation()
    if location then
        location = false
    else
        location = true
        RageUI.Visible(MenuLocation, true)
        CreateThread(function()
            while location do
                Wait(1)
                RageUI.IsVisible(MenuLocation, function()

                RageUI.Separator("↓ ~o~Véhicules du catalogue~s~ ↓")
                    for k,v in pairs(Config.vehicle) do
                        RageUI.Button(v.VehicleName, v.desc, {RightLabel = v.price.."~g~$"}, true, {
                        onActive = function()
                        ShowVehiclePreview(v.spawn, Config.PreviewLocation.voiture)
                        end,

                        onSelected = function()
                        DeleteVehiclePreview()

                        -- On stocke le véhicule choisi
                        _G.pendingLocation = {
                            model = v.spawn,
                            spawnType = "voiture"
                        }

                        -- On ouvre le NUI de paiement
                        TriggerEvent("universalPayment:open", v.price)

                        RageUI.CloseAll()
                        location = false
                    end
                }
            )
                 end
                end, function() end)
            end
        end)
    end
end


local MenuBateau = RageUI.CreateMenu("Location", " ", 10, 80)
MenuBateau.Closed = function() 
    Bateau = false 
    DeleteVehiclePreview()
end

function openBateau()
    if Bateau then
        Bateau = false
    else
        Bateau = true
        RageUI.Visible(MenuBateau, true)
        CreateThread(function()
            while Bateau do
                Wait(1)
                RageUI.IsVisible(MenuBateau, function()

                RageUI.Separator("↓ ~o~Véhicules du catalogue~s~ ↓")
                    for k,v in pairs(Config.bateau) do
                        RageUI.Button(v.VehicleName, v.desc, {RightLabel = v.price.."~g~$"}, true, {
                        onActive = function()
                        ShowVehiclePreview(v.spawn, Config.PreviewLocation.bateau)
                        end,

                        onSelected = function()
                        DeleteVehiclePreview()
                        TriggerServerEvent(v.event)
                        spawnCar(v.spawn, "bateau")
                        RageUI.CloseAll()
                        Bateau = false
                        
                    end
                }
            )
                 end
                end, function() end)
            end
        end)
    end
end



function ShowVehiclePreview(modelName, previewPos)

    if lastPreviewModel == modelName then return end

    lastPreviewModel = modelName

    if previewVeh ~= nil then
        DeleteEntity(previewVeh)
        previewVeh = nil
    end

    local model = GetHashKey(modelName)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(5)
    end

    local coords = previewPos.coords
    local heading = previewPos.heading

    previewVeh = CreateVehicle(model, coords.x, coords.y, coords.z, heading, false, false)

    FreezeEntityPosition(previewVeh, true)
    SetEntityInvincible(previewVeh, true)
    SetVehicleEngineOn(previewVeh, false, false, true)
    SetVehicleDoorsLocked(previewVeh, 4)
    SetEntityAlpha(previewVeh, 150, false)
    SetVehicleDirtLevel(previewVeh, 0.0)
end

function DeleteVehiclePreview()
    if previewVeh ~= nil then
        DeleteEntity(previewVeh)
        previewVeh = nil
    end
    lastPreviewModel = nil
end


Citizen.CreateThread(function()
    while true do
        local pCoords2 = GetEntityCoords(PlayerPedId())
        local activerfps = false
        local dst = GetDistanceBetweenCoords(pCoords2, true)
        for _,v in pairs(Config.position) do
            if #(pCoords2 - v.position) < 1.0 then
                activerfps = true
                Visual.Subtitle("Appuyez sur ~g~[E]~s~ pour accéder à la location de véhicule")
            if location == false then
                if IsControlJustReleased(0, 38) then
                    openLocation()
                end
            end
            elseif #(pCoords2 - v.position) < 30 then
                activerfps = true
                DrawMarker(22, v.position, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 0, 255, 170, 1, 1, 2, 1, nil, nil, 0)
            end
        end
        if activerfps then
            Wait(1)
        else
            Wait(1500)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        local pCoords2 = GetEntityCoords(PlayerPedId())
        local activerfps = false

        for _,v in pairs(Config.positionbateau) do
            local pos = v.position

            if #(pCoords2 - pos) < 1.0 then
                activerfps = true
                Visual.Subtitle("Appuyez sur ~g~[E]~s~ pour accéder à la location de bateau")
                
                if not Bateau then
                    if IsControlJustReleased(0, 38) then
                        openBateau()
                    end
                end

            elseif #(pCoords2 - pos) < 30 then
                activerfps = true
                DrawMarker(22, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 0, 255, 170, 1, 1, 2, 1, nil, nil, 0)
            end
        end

        if activerfps then
            Wait(1)
        else
            Wait(1500)
        end
    end
end)


local coords = GetEntityCoords(PlayerPedId())
print(coords)


Blips = {}

Blips.Map = {
  {name = "Location de véhicule", color = 26, id = 225, pos = vector3(-1037.87, -2728.49, 20.05)}, 
  {name = "Location de bâteau", color = 26, id = 410, pos = vector3(-801.452942, -1513.531372, 1.595215)}, 
  {name = "Location d'avion", color = 26, id = 307, pos = vector3(1716.974609, 3270.022461, 41.151962)}, 
}


local AllBlips = {}

Citizen.CreateThread(function()
      Citizen.Wait(1000)
    for _,v in pairs(Blips.Map) do
        local blipMap = AddBlipForCoord(v.pos)
        SetBlipSprite(blipMap, v.id)
        SetBlipDisplay(blipMap, 4)
        SetBlipScale(blipMap, 0.8)
        SetBlipColour(blipMap, v.color)
        SetBlipAsShortRange(blipMap, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentSubstringPlayerName(v.name)
        EndTextCommandSetBlipName(blipMap)
        SetBlipPriority(blipMap, 5)
    end
end)



RegisterNetEvent("universalPayment:result")
AddEventHandler("universalPayment:result", function(success)
    if success and _G.pendingLocation then
        spawnCar(
            _G.pendingLocation.model,
            _G.pendingLocation.spawnType
        )

        ESX.ShowNotification("~g~Véhicule livré avec succès !")
    end

    _G.pendingLocation = nil
end)