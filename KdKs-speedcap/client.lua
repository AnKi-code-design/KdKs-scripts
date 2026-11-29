-- KdKs-speedcap: limits the vehicle the player is driving to Config.MaxSpeedKmh.
-- Applied once when the player becomes the driver (the driver's client controls the vehicle).
-- It is NOT re-applied in a loop, so scripts that briefly hold a vehicle with their own max speed
-- (e.g. the oxlyn-mechanickit dyno) keep working. Zero idle cost: no thread runs while on foot.

local maxSpeed = Config.MaxSpeedKmh / 3.6 -- km/h -> m/s (natives use m/s)

local function capCurrentVehicle()
    local veh = cache.vehicle
    if not veh or veh == 0 or not DoesEntityExist(veh) then return end
    if GetPedInVehicleSeat(veh, -1) ~= cache.ped then return end
    if Config.IgnoredClasses[GetVehicleClass(veh)] then return end
    SetEntityMaxSpeed(veh, maxSpeed)
end

-- got into a vehicle (seat is known a moment later)
lib.onCache('vehicle', function(veh)
    if veh then SetTimeout(250, capCurrentVehicle) end
end)

-- moved into the driver seat of the vehicle we are already in
lib.onCache('seat', function(seat)
    if seat == -1 then SetTimeout(0, capCurrentVehicle) end
end)

-- resource (re)started while already driving
CreateThread(function()
    Wait(1000)
    capCurrentVehicle()
end)
