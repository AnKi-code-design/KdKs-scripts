-- KdKs-policegarage client: one ped + blip + store zone per fleet garage (garages come from the
-- server in GlobalState.kdksFleetGarages, so admins can add / move them in-game).
local textShown = false
local busy = false

-- model hash -> true for every configured fleet vehicle
local fleetHashes = {}
for _, cat in ipairs(Config.Categories) do
    for _, v in ipairs(cat.vehicles) do
        fleetHashes[joaat(v.model)] = true
    end
end

local function notify(msg, kind)
    lib.notify({ title = 'Fleet Garage', description = msg, type = kind or 'inform' })
end

local function getJob()
    local data = ESX.GetPlayerData()
    return data and data.job
end

local function isFleetJob()
    local job = getJob()
    return job and Config.Jobs[job.name] ~= nil -- police or EMS
end

local reasons = {
    job = 'Only on-duty police / EMS can use the fleet garage.',
    grade = 'Your rank cannot take this vehicle.',
    far = 'You are too far away.',
    cooldown = 'Wait a moment before taking another vehicle.',
    limit = ('You already have %d fleet vehicles out.'):format(Config.MaxActivePerPlayer),
    nospot = 'All parking spots are blocked.',
    nospots = 'This garage has no spawn spots yet (admin: /fleetgarage spot <id>).',
    nogarage = 'This garage does not exist any more.',
    model = 'This vehicle is not available.',
    fail = 'The vehicle could not be spawned.',
    notpolice = 'That is not a PD / EMS fleet vehicle.',
    occupied = 'Someone else is inside that vehicle.',
    novehicle = 'No fleet vehicle nearby.',
}

-------------------------------------------------------------------------------
-- Spawn
-------------------------------------------------------------------------------
local function spawnVehicle(garageId, model)
    if busy then return end
    busy = true

    local netId, result = lib.callback.await('kdks_pdgarage:spawn', false, garageId, model)
    busy = false

    if not netId then
        return notify(reasons[result] or 'Something went wrong.', 'error')
    end

    local found, veh = pcall(lib.waitFor, function()
        if NetworkDoesNetworkIdExist(netId) then
            local entity = NetToVeh(netId)
            if entity ~= 0 and DoesEntityExist(entity) then return entity end
        end
    end, nil, 5000)

    if found and veh then
        SetVehicleDirtLevel(veh, 0.0)
        SetVehRadioStation(veh, 'OFF')
    end

    notify(('Vehicle ready: %s'):format(result), 'success')
end

local function openGarageMenu(garage)
    if not isFleetJob() then return notify(reasons.job, 'error') end
    local job = getJob()
    local grade = job.grade or 0
    local jobName = job.name

    local categories = {}
    for ci, cat in ipairs(Config.Categories) do
        if (cat.job or 'police') == jobName then -- only your own job's vehicles
            local options = {}
            for _, v in ipairs(cat.vehicles) do
                if IsModelInCdimage(joaat(v.model)) and IsModelAVehicle(joaat(v.model)) then
                    local minGrade = v.grade or 0
                    local locked = grade < minGrade
                    options[#options + 1] = {
                        title = v.label,
                        description = locked and ('Requires grade %d'):format(minGrade) or v.model,
                        icon = v.type == 'bike' and 'motorcycle' or 'car',
                        disabled = locked,
                        onSelect = function()
                            CreateThread(function() spawnVehicle(garage.id, v.model) end)
                        end,
                    }
                end
            end

            if #options > 0 then
                local id = ('kdks_pdgarage_cat_%d'):format(ci)
                lib.registerContext({ id = id, title = cat.label, menu = 'kdks_pdgarage_main', options = options })
                categories[#categories + 1] = {
                    title = cat.label,
                    description = ('%d vehicles'):format(#options),
                    icon = 'folder',
                    menu = id,
                    arrow = true,
                }
            end
        end
    end

    if #categories == 0 then return notify('No vehicles for your job are installed.', 'error') end

    local jobCfg = Config.Jobs[jobName]
    lib.registerContext({
        id = 'kdks_pdgarage_main',
        title = ('%s - %s'):format(garage.label or garage.id, (jobCfg and jobCfg.label) or 'Fleet'),
        options = categories,
    })
    lib.showContext('kdks_pdgarage_main')
end

-------------------------------------------------------------------------------
-- Store
-------------------------------------------------------------------------------
local function findVehicleToStore()
    local veh = cache.vehicle
    if veh and fleetHashes[GetEntityModel(veh)] then return veh end

    local coords = GetEntityCoords(cache.ped)
    local closest = lib.getClosestVehicle(coords, 10.0, true)
    if closest and fleetHashes[GetEntityModel(closest)] then return closest end
end

local function storeVehicle()
    if busy then return end
    if not isFleetJob() then return notify(reasons.job, 'error') end

    local veh = findVehicleToStore()
    if not veh then return notify(reasons.novehicle, 'error') end

    busy = true
    local ok, reason = lib.callback.await('kdks_pdgarage:store', false, VehToNet(veh))
    busy = false

    if ok then
        notify('Vehicle stored.', 'success')
    else
        notify(reasons[reason] or 'Could not store the vehicle.', 'error')
    end
end

local function hideText()
    if textShown then
        lib.hideTextUI()
        textShown = false
    end
end

-------------------------------------------------------------------------------
-- Garages: ped (only while nearby) + blip + in-vehicle store zone
-------------------------------------------------------------------------------
local built = {} -- list of { pedPoint, storePoint, blip, ped }

local function deletePed(entry)
    if entry.ped and DoesEntityExist(entry.ped) then
        exports.ox_target:removeLocalEntity(entry.ped, { 'kdks_pdgarage_open', 'kdks_pdgarage_store' })
        DeleteEntity(entry.ped)
    end
    entry.ped = nil
end

local function createPed(entry, garage)
    if entry.ped and DoesEntityExist(entry.ped) then return end
    local c = garage.ped
    local model = lib.requestModel(Config.PedModel)
    local ped = CreatePed(4, model, c.x, c.y, c.z - 1.0, c.w, false, false)
    SetModelAsNoLongerNeeded(model)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanRagdoll(ped, false)
    if Config.PedScenario then
        TaskStartScenarioInPlace(ped, Config.PedScenario, 0, true)
    end
    entry.ped = ped

    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'kdks_pdgarage_open',
            icon = 'fas fa-car',
            label = 'Fleet Garage (PD / EMS)',
            distance = Config.InteractDistance,
            -- always visible; the menu (and the server) refuse anyone who is not on-duty police / EMS
            canInteract = function() return not cache.vehicle end,
            onSelect = function() openGarageMenu(garage) end,
        },
        {
            name = 'kdks_pdgarage_store',
            icon = 'fas fa-square-parking',
            label = 'Store vehicle',
            distance = Config.InteractDistance,
            canInteract = function() return not cache.vehicle end,
            onSelect = function() CreateThread(storeVehicle) end,
        },
    })
end

local function clearGarages()
    hideText()
    for _, entry in ipairs(built) do
        deletePed(entry)
        if entry.pedPoint then entry.pedPoint:remove() end
        if entry.storePoint then entry.storePoint:remove() end
        if entry.blip and DoesBlipExist(entry.blip) then RemoveBlip(entry.blip) end
    end
    built = {}
end

local function buildGarages(list)
    clearGarages()
    if type(list) ~= 'table' then return end

    for _, garage in ipairs(list) do
        local entry = {}
        local pedPos = vec3(garage.ped.x, garage.ped.y, garage.ped.z)

        entry.pedPoint = lib.points.new({
            coords = pedPos,
            distance = 60.0,
            onEnter = function() createPed(entry, garage) end,
            onExit = function() deletePed(entry) end,
        })

        -- store zone: around the ped, covering its spawn spots
        local radius = 15.0
        for _, s in ipairs(garage.spots or {}) do
            radius = math.max(radius, #(vec3(s.x, s.y, s.z) - pedPos) + 6.0)
        end
        radius = math.min(radius, Config.StoreRadius)

        entry.storePoint = lib.points.new({
            coords = pedPos,
            distance = radius,
            onExit = hideText,
            nearby = function()
                local veh = cache.vehicle
                if veh and cache.seat == -1 and fleetHashes[GetEntityModel(veh)] and isFleetJob() then
                    if not textShown then
                        lib.showTextUI(('[%s] Store fleet vehicle'):format(Config.StoreKey.label), { icon = 'square-parking' })
                        textShown = true
                    end
                    if IsControlJustReleased(0, Config.StoreKey.control) then
                        CreateThread(storeVehicle)
                    end
                elseif textShown then
                    hideText()
                end
            end,
        })

        if Config.Blip.enabled then
            local blip = AddBlipForCoord(pedPos.x, pedPos.y, pedPos.z)
            SetBlipSprite(blip, Config.Blip.sprite)
            SetBlipColour(blip, Config.Blip.colour)
            SetBlipScale(blip, Config.Blip.scale)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(garage.label or 'Fleet Garage')
            EndTextCommandSetBlipName(blip)
            entry.blip = blip
        end

        built[#built + 1] = entry
    end
end

-- garages change when an admin uses /fleetgarage
AddStateBagChangeHandler('kdksFleetGarages', 'global', function(_, _, value)
    buildGarages(value)
end)

CreateThread(function()
    -- wait for the server to publish the garages (resource start)
    local tries = 0
    while GlobalState.kdksFleetGarages == nil and tries < 50 do
        Wait(200)
        tries = tries + 1
    end
    buildGarages(GlobalState.kdksFleetGarages)
end)

TriggerEvent('chat:addSuggestion', '/fleetgarage', 'Admin: place PD/EMS fleet garages', {
    { name = 'action', help = 'create | spot | clearspots | move | delete | list' },
    { name = 'id', help = 'garage id, e.g. mrpd, sandy, paleto' },
    { name = 'label', help = '(create) name shown on the map' },
})

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    clearGarages()
end)
