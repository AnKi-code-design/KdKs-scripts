-- KdKs-armoredcars server: persist the auto-applied max armour level for owned vehicles

local armoredHashes = {}
for model in pairs(Config.ArmoredModels) do
    armoredHashes[joaat(model)] = true
end

local function trimPlate(plate)
    return plate and (plate:gsub('^%s+', ''):gsub('%s+$', '')) or nil
end

RegisterNetEvent('kdks_armoredcars:save', function(netId, level)
    local src = source
    if type(netId) ~= 'number' then return end

    local veh = NetworkGetEntityFromNetworkId(netId)
    if not veh or veh == 0 or not DoesEntityExist(veh) or GetEntityType(veh) ~= 2 then return end

    if not armoredHashes[GetEntityModel(veh)] then
        print(('^1[KdKs-armoredcars] suspicious save from %s: vehicle is not an armoured model^7'):format(GetPlayerName(src) or src))
        return
    end

    if GetPedInVehicleSeat(veh, -1) ~= GetPlayerPed(src) then return end
    if type(level) ~= 'number' or level ~= math.floor(level) or level < 0 or level > 10 then return end

    local plate = trimPlate(GetVehicleNumberPlateText(veh))
    local row = plate and MySQL.single.await('SELECT plate, vehicle FROM owned_vehicles WHERE TRIM(plate) = ? LIMIT 1', { plate })
    if not row then return end

    local props = row.vehicle and json.decode(row.vehicle) or {}
    if type(props) ~= 'table' then props = {} end
    if props.modArmor == level then return end
    props.modArmor = level

    MySQL.update.await('UPDATE owned_vehicles SET vehicle = ? WHERE plate = ?', { json.encode(props), row.plate })
end)
