-- 3D text helper (replaces qbx.drawText3d)
local function drawText3d(data)
    local coords = data.coords
    local onScreen, sx, sy = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not onScreen then return end

    local camCoords = GetFinalRenderedCamCoord()
    local dist = #(camCoords - vec3(coords.x, coords.y, coords.z))
    local base = data.scale or 0.5
    local scale = base * math.min(1.0, math.max(0.55, 8.0 / math.max(dist, 1.0)))

    SetTextScale(0.0, scale)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 255)
    if data.enableDropShadow then SetTextDropShadow() end
    if data.enableOutline then SetTextOutline() end
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(data.text)
    EndTextCommandDisplayText(sx, sy)
end

local displayed = false
local isDisplaying = false
local staffModePlayers = {}

lib.addKeybind({
    name = 'toggle_player_ids',
    description = 'Toggle player IDs',
    defaultKey = Config.ToggleKey,
    onPressed = function()
        if not displayed then
            displayed = true
            if not isDisplaying then
                TriggerServerEvent('3dme:postDisplay', '*checks ids*', Config.DisplayDuration)
                Display()
            end
        end
    end,
})

function Display()
    isDisplaying = true
    Citizen.CreateThread(function()
        local startTime = GetGameTimer()
        while displayed and (GetGameTimer() - startTime) < Config.DisplayDuration do
            ShowPlayerIds()
            ShowJobs()
            Citizen.Wait(1)
        end
        isDisplaying = false
        displayed = false
    end)
end

function ShowPlayerIds()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    for _, player in ipairs(GetActivePlayers()) do
        player = tonumber(player)
        local ped = GetPlayerPed(player)
        local coords = GetEntityCoords(ped)

        if #(playerCoords - coords) <= Config.MaxDistance then
            if player == PlayerId() or HasEntityClearLosToEntity(playerPed, ped, 17) then
                local text = tostring(GetPlayerServerId(player))

                if NetworkIsPlayerTalking(player) then text = '~g~' .. text end

                local vehicle = GetVehiclePedIsIn(ped, false)
                if vehicle ~= 0 then
                    local seatBone = 'seat_dside_f'
                    local vehicleClass = GetVehicleClass(vehicle)
                    local isBike = vehicleClass == 8

                    local currentSeat = -2
                    local maxSeatCheck = isBike and 0 or 5
                    for seatIndex = -1, maxSeatCheck do
                        if GetPedInVehicleSeat(vehicle, seatIndex) == ped then
                            currentSeat = seatIndex
                            break
                        end
                    end

                    if isBike then
                        if currentSeat == -1 then
                            seatBone = 'seat_f'
                        elseif currentSeat == 0 then
                            seatBone = 'seat_r'
                        end
                    elseif Config.VehicleSeatMap[currentSeat] then
                        seatBone = Config.VehicleSeatMap[currentSeat]
                    end

                    local boneIndex = GetEntityBoneIndexByName(vehicle, seatBone)
                    local x, y, z = table.unpack(GetWorldPositionOfEntityBone(vehicle, boneIndex))

                    if boneIndex ~= -1 and (x ~= 0 or y ~= 0 or z ~= 0) then
                        drawText3d({
                            coords = vec3(x, y, z + (isBike and 1.0 or 1.25)),
                            text = text,
                            disableDrawRect = true,
                            enableDropShadow = true,
                            enableOutline = true,
                            scale = 0.5,
                        })
                    else
                        drawText3d({
                            coords = vec3(coords.x, coords.y, coords.z + 1.25),
                            text = text,
                            disableDrawRect = true,
                            enableDropShadow = true,
                            enableOutline = true,
                            scale = 0.55,
                        })
                    end
                else
                    drawText3d({
                        coords = vec3(coords.x, coords.y, coords.z + 1.25),
                        text = text,
                        disableDrawRect = true,
                        enableDropShadow = true,
                        enableOutline = true,
                        scale = 0.55,
                    })
                end
            end
        end
    end

    local serverId = GetPlayerServerId(PlayerId())
    local pingStr = GlobalState.PlayerPing and GlobalState.PlayerPing[serverId] or '0'
    -- KdKs: server name removed from the F11 bar (Config.ServerName = ''), the rest is unchanged
    local namePrefix = (Config.ServerName and Config.ServerName ~= '') and (Config.ServerName .. ' - ') or ''
    DrawText3(0.008, 0.0295, 0.45, namePrefix .. '(' .. (GlobalState.PlayerCount or 0) .. ' connected) - ~g~' .. pingStr .. '~s~ms  -  ' .. (GlobalState.ServerDateTime or ''))
    local barW, barX = 0.3, 0.155
    DrawRect(barX, 0.045, barW, 0.0300, 0, 0, 0, 200)
end

function DrawText2(x, y, w, h, s, text)
    SetTextFont(6)
    SetTextProportional(0)
    SetTextScale(s, s)
    SetTextColour(255, 255, 255, 255)
    SetTextDropShadow(0, 0, 0, 0, 0)
    SetTextEdge(0, 0, 0, 0, 0)
    SetTextOutline()
    SetTextEntry('STRING')
    AddTextComponentString(text)
    DrawText(x - w / 2, y - h / 2 + 0.005)
end

function DrawText3(x, y, s, text)
    SetTextFont(4)
    SetTextProportional(0)
    SetTextColour(255, 255, 255, 255)
    SetTextScale(s, s)
    SetTextWrap(0.0, 1.0)
    SetTextCentre(false)
    SetTextDropshadow(2, 2, 0, 0, 0)
    SetTextEdge(1, 0, 0, 0, 205)
    SetTextEntry('STRING')
    AddTextComponentString(text)
    DrawText(x, y)
end

function ShowJobs()
    local x = 0
    local job = ESX.PlayerData and ESX.PlayerData.job
    local playerJob = job and job.name or 'unemployed'
    local isPolice = job and (job.name == 'police' or job.name == 'sheriff') or false
    for i = 3, 1, -1 do
        local job = Config.Job_Display.Order[i]
        local count = GlobalState.PlayerJobsCount and GlobalState.PlayerJobsCount[job] or 0
        if count and count > 0 then
            x = x + 1
            if job == 'police' then
                if count >= 1 and not isPolice then
                    DrawText2(0.686, Config.Job_Display.Y[x].y, 0.96, 1.0, 0.40, Config.Job_Display.Template[job].text .. '~g~Online')
                else
                    DrawText2(0.686, Config.Job_Display.Y[x].y, 0.96, 1.0, 0.40, Config.Job_Display.Template[job].text .. count)
                end
            else
                DrawText2(0.686, Config.Job_Display.Y[x].y, 0.96, 1.0, 0.40, Config.Job_Display.Template[job].text .. count)
            end
        end
    end
end

local activeTexts = {}

CreateThread(function()
    while true do
        local sleep = 1000
        local playerCoords = GetEntityCoords(PlayerPedId())

        if next(activeTexts) then
            sleep = 0
            for _, data in pairs(activeTexts) do
                local distance = #(playerCoords - data.coords)

                if distance <= 35.0 then
                    drawText3d({
                        text = ('ID: %s left - Reason: %s'):format(data.playerId, data.reason),
                        coords = vector3(data.coords.x, data.coords.y, data.coords.z + 0.25),
                        scale = 0.30,
                        enableDropShadow = true,
                        enableOutline = true,
                        disableDrawRect = true,
                    })
                end
            end
        end

        Wait(sleep)
    end
end)

RegisterNetEvent('sz-combat:client:playerLeft', function(data)
    if GetInvokingResource() or not data then return end

    local key = ('%s_%s'):format(data.playerId, GetGameTimer())
    activeTexts[key] = data

    SetTimeout(25000, function()
        activeTexts[key] = nil
    end)
end)

RegisterNetEvent('sz-playerids:updateStaffMode', function(playerId, enabled)
    staffModePlayers[playerId] = enabled or nil
end)

RegisterNetEvent('sz-playerids:syncStaffData', function(data)
    staffModePlayers = data
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    TriggerServerEvent('sz-playerids:requestStaffData')
end)

CreateThread(function()
    while true do
        if not next(staffModePlayers) then
            Wait(1000)
            goto continue
        end

        local playerCoords = GetEntityCoords(PlayerPedId())

        for serverId in pairs(staffModePlayers) do
            local player = GetPlayerFromServerId(serverId)
            if player ~= -1 then
                local ped = GetPlayerPed(player)
                local coords = GetEntityCoords(ped)

                if #(playerCoords - coords) <= Config.MaxDistance then
                    local vehicle = GetVehiclePedIsIn(ped, false)
                    local zOffset = vehicle ~= 0 and (GetVehicleClass(vehicle) == 8 and 1.3 or 1.6) or 1.5

                    drawText3d({
                        coords = vec3(coords.x, coords.y, coords.z + zOffset),
                        text = Config.StaffEmoji,
                        disableDrawRect = true,
                        enableDropShadow = true,
                        enableOutline = true,
                        scale = 0.6,
                    })
                end
            end
        end

        Wait(0)
        ::continue::
    end
end)
