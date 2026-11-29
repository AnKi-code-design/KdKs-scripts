-- KdKs-policegarage server: PD + EMS fleet garages (any number, placed in-game by admins).
-- Job / distance / cooldown / free-spot checks, server-side spawn + delete.
local RESOURCE = GetCurrentResourceName()
local SAVE_FILE = 'data/garages.json'

local vehicleByModel = {}   -- model(lower) -> cfg (cfg.job = category job)
local fleetHashes = {}      -- hash -> true
for _, cat in ipairs(Config.Categories) do
    for _, v in ipairs(cat.vehicles) do
        v.job = cat.job or 'police'           -- every vehicle belongs to its category's job
        vehicleByModel[v.model:lower()] = v
        fleetHashes[joaat(v.model)] = true
    end
end

local cooldowns = {}  -- [src] = os.time()
local active = {}     -- [src] = { [entity] = true }
local garages = {}    -- list of { id, label, ped = {x,y,z,w}, spots = { {x,y,z,w}, ... } }

-------------------------------------------------------------------------------
-- Garage storage (data/garages.json, created from Config.Garages the first time)
-------------------------------------------------------------------------------
local function v4(v) return { x = v.x + 0.0, y = v.y + 0.0, z = v.z + 0.0, w = (v.w or 0.0) + 0.0 } end

local function round(n) return math.floor(n * 10000 + 0.5) / 10000 end

local function saveGarages()
    local out = {}
    for i, g in ipairs(garages) do
        local spots = {}
        for j, s in ipairs(g.spots) do spots[j] = { x = round(s.x), y = round(s.y), z = round(s.z), w = round(s.w) } end
        out[i] = { id = g.id, label = g.label, ped = { x = round(g.ped.x), y = round(g.ped.y), z = round(g.ped.z), w = round(g.ped.w) }, spots = spots }
    end
    SaveResourceFile(RESOURCE, SAVE_FILE, json.encode(out, { indent = true }), -1)
end

local function publish()
    GlobalState.kdksFleetGarages = garages
end

local function loadGarages()
    local raw = LoadResourceFile(RESOURCE, SAVE_FILE)
    local data = raw and raw ~= '' and json.decode(raw)

    garages = {}
    if type(data) == 'table' and #data > 0 then
        for _, g in ipairs(data) do
            if type(g.id) == 'string' and type(g.ped) == 'table' then
                local spots = {}
                for _, s in ipairs(g.spots or {}) do spots[#spots + 1] = v4(s) end
                garages[#garages + 1] = { id = g.id, label = g.label or g.id, ped = v4(g.ped), spots = spots }
            end
        end
    else
        for _, g in ipairs(Config.Garages) do
            local spots = {}
            for _, s in ipairs(g.spots or {}) do spots[#spots + 1] = v4(s) end
            garages[#garages + 1] = { id = g.id, label = g.label or g.id, ped = v4(g.ped), spots = spots }
        end
        saveGarages()
    end

    publish()
    print(('[KdKs-policegarage] %d fleet garage(s) loaded'):format(#garages))
end

local function findGarage(id)
    for i, g in ipairs(garages) do
        if g.id == id then return g, i end
    end
end

local function pedPos(g) return vec3(g.ped.x, g.ped.y, g.ped.z) end

local function nearestGarage(coords, maxDist)
    local best, bestDist
    for _, g in ipairs(garages) do
        local d = #(coords - pedPos(g))
        if d <= maxDist and (not bestDist or d < bestDist) then best, bestDist = g, d end
    end
    return best
end

-------------------------------------------------------------------------------
-- Helpers
-------------------------------------------------------------------------------
local function logSuspicious(src, event, reason)
    local xPlayer = ESX.GetPlayerFromId(src)
    print(('^1[KdKs-policegarage] suspicious %s from %s (%s): %s^7'):format(
        event, GetPlayerName(src) or '?', xPlayer and xPlayer.identifier or '?', reason))
end

-- police OR ems (any job listed in Config.Jobs)
local function getFleetPlayer(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.job or not Config.Jobs[xPlayer.job.name] then return nil end
    return xPlayer
end

local function countActive(src)
    local list = active[src]
    if not list then return 0 end
    local n = 0
    for entity in pairs(list) do
        if DoesEntityExist(entity) then n = n + 1 else list[entity] = nil end
    end
    return n
end

local function trimPlate(plate)
    return plate and (plate:gsub('^%s+', ''):gsub('%s+$', '')) or ''
end

local function plateInUse(plate)
    local vehicles = GetAllVehicles()
    for i = 1, #vehicles do
        if trimPlate(GetVehicleNumberPlateText(vehicles[i])) == plate then return true end
    end
    return false
end

local function newPlate(prefix)
    prefix = prefix or 'LSPD'
    for _ = 1, 50 do
        local plate = ('%s%03d'):format(prefix, math.random(0, 999))
        if not plateInUse(plate) then return plate end
    end
    return ('%s%03d'):format(prefix, math.random(0, 999))
end

local function spotIsFree(spot)
    local pos = vec3(spot.x, spot.y, spot.z)
    local r = Config.SpotClearRadius

    local vehicles = GetAllVehicles()
    for i = 1, #vehicles do
        if #(GetEntityCoords(vehicles[i]) - pos) < r then return false end
    end

    local peds = GetAllPeds()
    for i = 1, #peds do
        if #(GetEntityCoords(peds[i]) - pos) < 1.5 then return false end
    end

    return true
end

local function findFreeSpot(garage)
    for _, spot in ipairs(garage.spots) do
        if spotIsFree(spot) then return spot end
    end
end

-------------------------------------------------------------------------------
-- Spawn
-------------------------------------------------------------------------------
lib.callback.register('kdks_pdgarage:spawn', function(src, garageId, model)
    local xPlayer = getFleetPlayer(src)
    if not xPlayer then
        logSuspicious(src, 'spawn', 'not police / ems')
        return nil, 'job'
    end

    local garage = type(garageId) == 'string' and findGarage(garageId)
    if not garage then return nil, 'nogarage' end

    local ped = GetPlayerPed(src)
    if #(GetEntityCoords(ped) - pedPos(garage)) > Config.ServerMaxDistance then
        logSuspicious(src, 'spawn', ('too far from garage ped %s'):format(garage.id))
        return nil, 'far'
    end

    local cfg = type(model) == 'string' and vehicleByModel[model:lower()]
    if not cfg then
        logSuspicious(src, 'spawn', ('model not in fleet list: %s'):format(tostring(model)))
        return nil, 'model'
    end

    -- police can only take police vehicles, EMS only EMS vehicles
    if cfg.job ~= xPlayer.job.name then
        logSuspicious(src, 'spawn', ('job %s tried to take %s vehicle %s'):format(xPlayer.job.name, cfg.job, cfg.model))
        return nil, 'job'
    end

    if (xPlayer.job.grade or 0) < (cfg.grade or 0) then return nil, 'grade' end

    local now = os.time()
    if cooldowns[src] and now - cooldowns[src] < Config.SpawnCooldown then return nil, 'cooldown' end

    if countActive(src) >= Config.MaxActivePerPlayer then return nil, 'limit' end

    if #garage.spots == 0 then return nil, 'nospots' end
    local spot = findFreeSpot(garage)
    if not spot then return nil, 'nospot' end

    cooldowns[src] = now

    local entity = CreateVehicleServerSetter(joaat(cfg.model), cfg.type or 'automobile', spot.x, spot.y, spot.z, spot.w)

    local waited = 0
    while (not entity or entity == 0 or not DoesEntityExist(entity)) and waited < 5000 do
        Wait(50)
        waited = waited + 50
    end
    if not entity or entity == 0 or not DoesEntityExist(entity) then return nil, 'fail' end

    local plate = newPlate(Config.Jobs[cfg.job] and Config.Jobs[cfg.job].platePrefix)
    SetVehicleNumberPlateText(entity, plate)
    SetVehicleDoorsLocked(entity, 1)

    local state = Entity(entity).state
    state:set('fuel', 100.0, true)
    state:set('pdFleet', xPlayer.identifier, true)

    active[src] = active[src] or {}
    active[src][entity] = true

    local netId = NetworkGetNetworkIdFromEntity(entity)

    local keysOk, err = pcall(function()
        return exports.qbx_vehiclekeys:GiveKeys(src, plate, true)
    end)
    if not keysOk then print(('[KdKs-policegarage] GiveKeys failed: %s'):format(err)) end

    if Config.WarpIntoVehicle then
        local tries = 0
        while GetVehiclePedIsIn(ped, false) ~= entity and tries < 20 do
            SetPedIntoVehicle(ped, entity, -1)
            Wait(100)
            tries = tries + 1
        end
    end

    print(('[KdKs-policegarage] %s (%s) took %s [%s] at %s'):format(GetPlayerName(src), xPlayer.identifier, cfg.model, plate, garage.id))
    return netId, plate
end)

-------------------------------------------------------------------------------
-- Store
-------------------------------------------------------------------------------
lib.callback.register('kdks_pdgarage:store', function(src, netId)
    local xPlayer = getFleetPlayer(src)
    if not xPlayer then
        logSuspicious(src, 'store', 'not police / ems')
        return false, 'job'
    end

    if type(netId) ~= 'number' then return false, 'novehicle' end
    local veh = NetworkGetEntityFromNetworkId(netId)
    if not veh or veh == 0 or not DoesEntityExist(veh) or GetEntityType(veh) ~= 2 then return false, 'novehicle' end

    if not fleetHashes[GetEntityModel(veh)] then
        logSuspicious(src, 'store', 'tried to store a non-fleet vehicle')
        return false, 'notpolice'
    end

    local ped = GetPlayerPed(src)
    local vehCoords = GetEntityCoords(veh)
    if not nearestGarage(vehCoords, Config.StoreRadius) then return false, 'far' end
    if #(GetEntityCoords(ped) - vehCoords) > 10.0 then
        logSuspicious(src, 'store', 'officer too far from vehicle')
        return false, 'far'
    end

    -- refuse if another player is inside
    for seat = -1, 6 do
        local occupant = GetPedInVehicleSeat(veh, seat)
        if occupant ~= 0 and occupant ~= ped and IsPedAPlayer(occupant) then
            return false, 'occupied'
        end
    end

    local plate = trimPlate(GetVehicleNumberPlateText(veh))
    pcall(function() exports.qbx_vehiclekeys:RemoveKeys(src, plate, true) end)

    for _, list in pairs(active) do list[veh] = nil end
    DeleteEntity(veh)

    print(('[KdKs-policegarage] %s (%s) stored [%s]'):format(GetPlayerName(src), xPlayer.identifier, plate))
    return true
end)

-------------------------------------------------------------------------------
-- Admin commands: /fleetgarage <create|spot|clearspots|move|delete|list> [id] [label]
-------------------------------------------------------------------------------
local function isAdmin(src)
    if src == 0 then return true end
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and Config.AdminGroups[xPlayer.getGroup()] == true
end

local function reply(src, msg, kind)
    if src == 0 then return print('[KdKs-policegarage] ' .. msg) end
    TriggerClientEvent('ox_lib:notify', src, { title = 'Fleet Garage', description = msg, type = kind or 'inform' })
end

local function playerPosition(src, preferVehicle)
    local ped = GetPlayerPed(src)
    local veh = preferVehicle and GetVehiclePedIsIn(ped, false) or 0
    local ent = veh ~= 0 and veh or ped
    local c = GetEntityCoords(ent)
    return { x = c.x, y = c.y, z = c.z, w = GetEntityHeading(ent) }
end

local function validId(id)
    return type(id) == 'string' and id:match('^[%w_%-]+$') and #id <= 32
end

RegisterCommand('fleetgarage', function(src, args)
    if not isAdmin(src) then return reply(src, 'You are not allowed to do this.', 'error') end

    local action = args[1] and args[1]:lower()
    local id = args[2] and args[2]:lower()

    if action == 'list' then
        if #garages == 0 then return reply(src, 'No fleet garages.') end
        local parts = {}
        for _, g in ipairs(garages) do parts[#parts + 1] = ('%s (%d spots)'):format(g.id, #g.spots) end
        return reply(src, table.concat(parts, ', '))
    end

    if src == 0 then return reply(src, 'Use this command in game (it uses your position).') end
    if not validId(id) then
        return reply(src, 'Usage: /fleetgarage <create|spot|clearspots|move|delete|list> <id> [label]', 'error')
    end

    local garage = findGarage(id)

    if action == 'create' then
        if garage then return reply(src, ('Garage "%s" already exists.'):format(id), 'error') end
        local label = #args > 2 and table.concat(args, ' ', 3) or id
        garages[#garages + 1] = { id = id, label = label:sub(1, 50), ped = playerPosition(src, false), spots = {} }
        saveGarages(); publish()
        return reply(src, ('Garage "%s" created here. Now add spawn spots with /fleetgarage spot %s'):format(id, id), 'success')
    end

    if not garage then return reply(src, ('No garage "%s". See /fleetgarage list'):format(id), 'error') end

    if action == 'spot' then
        garage.spots[#garage.spots + 1] = playerPosition(src, true)
        saveGarages(); publish()
        return reply(src, ('Spawn spot %d added to "%s".'):format(#garage.spots, id), 'success')
    elseif action == 'clearspots' then
        garage.spots = {}
        saveGarages(); publish()
        return reply(src, ('All spawn spots of "%s" removed.'):format(id), 'success')
    elseif action == 'move' then
        garage.ped = playerPosition(src, false)
        saveGarages(); publish()
        return reply(src, ('Ped of "%s" moved here.'):format(id), 'success')
    elseif action == 'delete' then
        local _, index = findGarage(id)
        table.remove(garages, index)
        saveGarages(); publish()
        return reply(src, ('Garage "%s" deleted.'):format(id), 'success')
    end

    reply(src, 'Usage: /fleetgarage <create|spot|clearspots|move|delete|list> <id> [label]', 'error')
end, false)

AddEventHandler('playerDropped', function()
    local src = source
    cooldowns[src] = nil
    active[src] = nil
end)

CreateThread(loadGarages)
