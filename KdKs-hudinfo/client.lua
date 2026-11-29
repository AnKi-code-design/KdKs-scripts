-- KdKs-hudinfo: current weapon (name + ammo) and the zone you are in, next to the jg-hud stamina circle.
-- NUI is only updated when something changes.

local weapon       -- ox_inventory current weapon (nil = unarmed)
local last = {}    -- last values sent to the NUI

local function send(data)
    SendNUIMessage(data)
end

local function setIfChanged(key, value, msg)
    if last[key] == value then return end
    last[key] = value
    send(msg)
end

-------------------------------------------------------------------------------
-- Weapon
-------------------------------------------------------------------------------
local function weaponLabel(w)
    if w.metadata and w.metadata.label then return w.metadata.label end
    if w.label then return w.label end
    local ok, item = pcall(function() return exports.ox_inventory:Items(w.name) end)
    return (ok and item and item.label) or w.name
end

local function ammoInInventory(ammoName)
    if not ammoName then return nil end
    local ok, count = pcall(function() return exports.ox_inventory:Search('count', ammoName) end)
    return ok and tonumber(count) or 0
end

AddEventHandler('ox_inventory:currentWeapon', function(w)
    weapon = w
    last.ammo, last.reserve = nil, nil
    if not w or (w.melee and not Config.ShowMelee) then
        setIfChanged('weapon', false, { action = 'weapon', show = false })
        last.weapon = false
        return
    end
    last.weapon = nil
    setIfChanged('weapon', w.name, { action = 'weapon', show = true, label = weaponLabel(w), hasAmmo = w.ammo ~= nil })
end)

CreateThread(function()
    while true do
        local sleep = 500
        local w = weapon
        if w and w.hash and w.ammo then
            sleep = Config.WeaponInterval
            local _, clip = GetAmmoInClip(cache.ped, w.hash)
            local reserve = ammoInInventory(w.ammo)
            if last.ammo ~= clip or last.reserve ~= reserve then
                last.ammo, last.reserve = clip, reserve
                send({ action = 'ammo', clip = clip or 0, reserve = reserve or 0 })
            end
        end
        Wait(sleep)
    end
end)

-------------------------------------------------------------------------------
-- Zone
-------------------------------------------------------------------------------
CreateThread(function()
    while true do
        local coords = GetEntityCoords(cache.ped)
        local code = GetNameOfZone(coords.x, coords.y, coords.z)
        local name = Config.ZoneNames[code]
        if not name then
            name = GetLabelText(code)
            if not name or name == 'NULL' or name == '' then name = code end
        end
        setIfChanged('zone', name, { action = 'zone', name = name })
        Wait(Config.ZoneInterval)
    end
end)

-------------------------------------------------------------------------------
-- Visibility (hidden in the pause menu / while the screen is faded / HUD hidden)
-------------------------------------------------------------------------------
-- the page asks for its setup once it has loaded (a message sent earlier could be lost)
RegisterNUICallback('ready', function(_, cb)
    cb(1)
    last = {}
    send({ action = 'setup', left = Config.Position.left, bottom = Config.Position.bottom, scale = Config.Scale })
    -- weapon already in hand when the resource (re)started
    local ok, w = pcall(function() return exports.ox_inventory:getCurrentWeapon() end)
    if ok and w then TriggerEvent('ox_inventory:currentWeapon', w) end
end)

CreateThread(function()
    while true do
        local visible = not IsPauseMenuActive() and not IsScreenFadedOut() and not IsHudHidden()
        setIfChanged('visible', visible, { action = 'visible', show = visible })
        Wait(250)
    end
end)
