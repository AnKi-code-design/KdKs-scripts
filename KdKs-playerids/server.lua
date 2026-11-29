-- sz-playerids | ESX server side
local staffMode = {}   -- [src] = true
local lastCoords = {} -- [src] = vec3 (the ped is already gone inside playerDropped)

local function isStaff(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end
    local group = xPlayer.getGroup()
    for i = 1, #Config.StaffGroups do
        if Config.StaffGroups[i] == group then return true end
    end
    return IsPlayerAceAllowed(src, 'command.' .. Config.StaffCommand)
end

local function isPoliceJob(job)
    for i = 1, #Config.PoliceJobs do
        if Config.PoliceJobs[i] == job then return true end
    end
    return false
end

-- GlobalState used by the client HUD (PlayerCount, PlayerPing, PlayerJobsCount, ServerDateTime)
CreateThread(function()
    while true do
        local players = GetPlayers()
        local pings = {}
        for _, id in ipairs(players) do
            pings[tonumber(id)] = GetPlayerPing(id)
            local ped = GetPlayerPed(id)
            if ped and ped ~= 0 then lastCoords[tonumber(id)] = GetEntityCoords(ped) end
        end

        local jobs = { police = 0, ambulance = 0 }
        for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
            local job = xPlayer.job.name
            if isPoliceJob(job) then
                jobs.police = jobs.police + 1
            elseif jobs[job] ~= nil then
                jobs[job] = jobs[job] + 1
            end
        end

        GlobalState.PlayerCount = #players
        GlobalState.PlayerPing = pings
        GlobalState.PlayerJobsCount = jobs
        GlobalState.ServerDateTime = os.date('%d/%m/%Y %H:%M')

        Wait(5000)
    end
end)

-- Staff mode
local function setStaffMode(src, enabled)
    staffMode[src] = enabled or nil
    TriggerClientEvent('sz-playerids:updateStaffMode', -1, src, enabled)
end
exports('setStaffMode', setStaffMode)
exports('isStaffMode', function(src) return staffMode[src] == true end)

RegisterCommand(Config.StaffCommand, function(src)
    if src == 0 or not isStaff(src) then return end
    setStaffMode(src, not staffMode[src])
    TriggerClientEvent('ox_lib:notify', src, {
        description = staffMode[src] and 'Staff mode enabled' or 'Staff mode disabled',
        type = 'inform',
    })
end, false)

RegisterNetEvent('sz-playerids:requestStaffData', function()
    TriggerClientEvent('sz-playerids:syncStaffData', source, staffMode)
end)

AddEventHandler('playerDropped', function(reason)
    local src = source

    if staffMode[src] then setStaffMode(src, false) end

    if Config.BroadcastPlayerLeft and GetResourceState('sz-combat') ~= 'started' then
        local coords = lastCoords[src]
        if coords then
            local data = { playerId = src, reason = reason, coords = coords }
            for _, id in ipairs(GetPlayers()) do
                local target = tonumber(id)
                local targetPed = GetPlayerPed(target)
                if targetPed and targetPed ~= 0 and #(GetEntityCoords(targetPed) - coords) <= Config.PlayerLeftRadius then
                    TriggerClientEvent('sz-combat:client:playerLeft', target, data)
                end
            end
        end
    end

    lastCoords[src] = nil
end)
