-- KdKs-armoredcars: auto max armour (mod 16) for armoured models

local armoredHashes = {}
for model in pairs(Config.ArmoredModels) do
    armoredHashes[joaat(model)] = true
end

local function applyArmor(veh)
    if not veh or not DoesEntityExist(veh) then return end
    if not armoredHashes[GetEntityModel(veh)] then return end

    -- wait until we are the driver and own the entity
    local tries = 0
    while (GetPedInVehicleSeat(veh, -1) ~= cache.ped or not NetworkHasControlOfEntity(veh)) and tries < 20 do
        Wait(100)
        tries = tries + 1
        if not DoesEntityExist(veh) or cache.vehicle ~= veh then return end
    end
    if GetPedInVehicleSeat(veh, -1) ~= cache.ped or not NetworkHasControlOfEntity(veh) then return end

    SetVehicleModKit(veh, 0)
    local count = GetNumVehicleMods(veh, 16)
    if count <= 0 then
        if Config.Debug then print(('[KdKs-armoredcars] model %s has no armour mods in its modkit'):format(GetEntityModel(veh))) end
    else
        local maxLevel = count - 1
        if GetVehicleMod(veh, 16) ~= maxLevel then
            SetVehicleMod(veh, 16, maxLevel, false)
            TriggerServerEvent('kdks_armoredcars:save', VehToNet(veh), maxLevel)
        end
    end

    if Config.BulletproofTires then
        SetVehicleTyresCanBurst(veh, false)
    end
end

lib.onCache('vehicle', function(veh)
    if veh then
        CreateThread(function()
            Wait(500)
            applyArmor(veh)
        end)
    end
end)

-- resource restarted while already sitting in one
CreateThread(function()
    Wait(2000)
    if cache.vehicle then applyArmor(cache.vehicle) end
end)
